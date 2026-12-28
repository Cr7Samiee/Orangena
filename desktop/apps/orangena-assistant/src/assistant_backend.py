#!/usr/bin/env python3
"""Orangena AI Assistant backend: local-first Llama client (Ollama + llama.cpp),
typed allowlisted tools, confirmation-gated privileged proposals, prompt redaction,
audit logging, and a localhost HTTP bridge for the Kirigami UI.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile
import time
import urllib.error
import urllib.request
from dataclasses import dataclass, field
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional, Tuple


DEFAULT_OLLAMA_URL = os.environ.get("ORANGENA_OLLAMA_URL", "http://127.0.0.1:11434")
DEFAULT_LLAMA_CPP_URL = os.environ.get("ORANGENA_LLAMA_CPP_URL", "http://127.0.0.1:8080")
DEFAULT_BRIDGE_PORT = int(os.environ.get("ORANGENA_ASSISTANT_PORT", "11435"))
DEFAULT_AUDIT_LOG = Path.home() / ".local/share/orangena/assistant-audit.log"

ORANGENA_SYSTEM_PROMPT = (
    "You are Orangena AI, a helpful, concise, local-first assistant running on Orangena OS "
    "(an Arch-based KDE Plasma 6 Linux distribution with Btrfs/Snapper snapshots). "
    "Never invent command output. Keep answers clear and practical."
)

REDACTION_PATTERNS = [
    (re.compile(r"-----BEGIN [A-Z ]+ PRIVATE KEY-----[\s\S]*?-----END [A-Z ]+ PRIVATE KEY-----"), "[REDACTED_PRIVATE_KEY]"),
    (re.compile(r"(?i)(api[_-]?key|token|password|secret)\s*[:=]\s*['\"]?[^\s'\"]+['\"]?"), r"\1=[REDACTED]"),
    (re.compile(r"\bsk-[A-Za-z0-9]{16,}\b"), "[REDACTED_API_KEY]"),
]


def redact_sensitive(text: str) -> str:
    """Redact credentials, tokens, and private keys before any prompt transmission."""
    redacted = text
    for pattern, replacement in REDACTION_PATTERNS:
        redacted = pattern.sub(replacement, redacted)
    return redacted


@dataclass
class ToolProposal:
    """Represents a typed, allowlisted action that may require user confirmation."""

    tool_name: str
    summary: str
    command: List[str]
    requires_confirmation: bool
    approved: bool = False


@dataclass
class AssistantConfig:
    """Runtime policy configuration (local-first, cloud disabled by default)."""

    ollama_url: str = DEFAULT_OLLAMA_URL
    llama_cpp_url: str = DEFAULT_LLAMA_CPP_URL
    preferred_model: Optional[str] = None
    cloud_enabled: bool = False
    audit_log_path: Path = field(default_factory=lambda: DEFAULT_AUDIT_LOG)


class AssistantBackend:
    """Core Orangena AI policy engine, local Llama client, and tool dispatcher."""

    ALLOWLISTED_TOOLS = {
        "system_status",
        "disk_usage",
        "memory_status",
        "list_snapshots",
        "propose_snapshot",
        "open_app",
    }

    APP_ALIASES: Dict[str, Tuple[str, List[str]]] = {
        "konsole": ("Konsole", ["konsole"]),
        "terminal": ("Konsole", ["konsole"]),
        "dolphin": ("Dolphin Files", ["dolphin"]),
        "files": ("Dolphin Files", ["dolphin"]),
        "file manager": ("Dolphin Files", ["dolphin"]),
        "settings": ("System Settings", ["systemsettings"]),
        "system settings": ("System Settings", ["systemsettings"]),
        "systemsettings": ("System Settings", ["systemsettings"]),
        "discover": ("App Store (Discover)", ["plasma-discover"]),
        "app store": ("App Store (Discover)", ["plasma-discover"]),
        "software": ("App Store (Discover)", ["plasma-discover"]),
        "firefox": ("Firefox", ["firefox"]),
        "browser": ("Firefox", ["firefox"]),
        "recovery": ("Orangena Recovery Center", ["orangena-recovery"]),
        "monitor": ("Orangena Monitor", ["orangena-monitor"]),
        "privacy": ("Orangena Privacy", ["orangena-privacy"]),
        "installer": ("Orangena Installer", ["orangena-installer"]),
        "devenv": ("Orangena DevEnv", ["orangena-devenv"]),
        "app manager": ("Orangena App Manager", ["orangena-app-manager"]),
    }

    WAKE_PREFIX_RE = re.compile(
        r"^(?:(?:ok|hey|hi|hello)\s+)?orangena[\s,:-]+(?:please\s+)?",
        re.IGNORECASE,
    )
    OPEN_INTENT_RE = re.compile(
        r"^(?:please\s+)?(?:open|launch|start|run|enter|show)\s+(?:the\s+)?(.+?)(?:\s+app|\s+please)?[.!?]*$",
        re.IGNORECASE,
    )

    def __init__(self, config: Optional[AssistantConfig] = None) -> None:
        self.config = config or AssistantConfig()

    # ------------------------------------------------------------------ voice
    def tts_engine(self) -> Optional[str]:
        """Return available local text-to-speech executable, if any."""
        return shutil.which("espeak-ng") or shutil.which("espeak") or shutil.which("spd-say")

    def audio_player(self) -> Optional[str]:
        for name in ("pw-play", "paplay", "aplay"):
            path = shutil.which(name)
            if path:
                return path
        return None

    def whisper_engine(self) -> Optional[str]:
        return shutil.which("whisper-cli") or shutil.which("whisper")

    def microphone_recorder(self) -> Optional[str]:
        return shutil.which("pw-record") or shutil.which("arecord")

    def speak_text(self, text: str) -> Dict[str, Any]:
        """Speak a reply locally using espeak-ng / espeak / spd-say."""
        cleaned = re.sub(r"\s+", " ", str(text or "")).strip()
        if not cleaned:
            return {"ok": False, "message": "Nothing to speak."}
        if len(cleaned) > 1200:
            cleaned = cleaned[:1200].rsplit(" ", 1)[0] + "…"

        engine = self.tts_engine()
        if not engine:
            return {
                "ok": False,
                "message": "Speech output requires espeak-ng. Install it with: sudo pacman -S espeak-ng",
            }

        base = os.path.basename(engine)
        if base == "spd-say":
            subprocess.Popen(
                [engine, cleaned],
                start_new_session=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            return {"ok": True, "engine": base, "player": None, "message": "Speaking reply."}

        synth = shutil.which("espeak-ng") or engine
        wav_path = tempfile.mktemp(prefix="orangena-speak-", suffix=".wav")
        try:
            synth_proc = subprocess.run(
                [synth, "-v", "en-us", "-s", "175", "-w", wav_path, cleaned],
                capture_output=True,
                text=True,
                timeout=15,
                check=False,
            )
        except (OSError, subprocess.TimeoutExpired) as exc:
            return {"ok": False, "message": f"Speech synthesis failed: {exc}"}
        if synth_proc.returncode != 0 or not os.path.exists(wav_path):
            return {"ok": False, "message": f"Speech synthesis failed: {synth_proc.stderr.strip()}"}

        player = self.audio_player()
        if player:
            player_cmd = [player, wav_path]
            if os.path.basename(player) == "aplay":
                player_cmd = [player, "-q", wav_path]
            subprocess.Popen(
                player_cmd,
                start_new_session=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            return {
                "ok": True,
                "engine": os.path.basename(synth),
                "player": os.path.basename(player),
                "message": "Speaking reply.",
            }

        # No external player: espeak-ng can still output directly to the default audio device.
        subprocess.Popen(
            [synth, "-v", "en-us", "-s", "175", cleaned],
            start_new_session=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
        )
        return {"ok": True, "engine": os.path.basename(synth), "player": None, "message": "Speaking reply."}

    def listen_and_transcribe(self, duration_seconds: int = 5) -> Dict[str, Any]:
        """Record short local audio and transcribe offline with whisper-cli if available."""
        recorder = self.microphone_recorder()
        whisper_bin = self.whisper_engine()
        if not recorder:
            return {
                "ok": False,
                "transcript": "",
                "message": (
                    "No microphone recorder found (need pw-record or arecord). "
                    "You can still type commands like 'open konsole'."
                ),
            }
        if not whisper_bin:
            return {
                "ok": False,
                "transcript": "",
                "message": (
                    "Speech-to-text requires whisper-cli and a local Whisper model. "
                    "Set ORANGENA_WHISPER_MODEL to a ggml model file, or type your message."
                ),
            }

        model_path = os.environ.get("ORANGENA_WHISPER_MODEL", "")
        if not model_path or not os.path.isfile(model_path):
            return {
                "ok": False,
                "transcript": "",
                "message": (
                    "Local Whisper model not found. Set ORANGENA_WHISPER_MODEL to a ggml model "
                    "(for example ~/.local/share/orangena/models/ggml-tiny.en.bin), or type your message."
                ),
            }

        wav_path = tempfile.mktemp(prefix="orangena-listen-", suffix=".wav")
        try:
            if os.path.basename(recorder) == "arecord":
                subprocess.run(
                    [recorder, "-q", "-f", "S16_LE", "-r", "16000", "-c", "1", "-d", str(duration_seconds), wav_path],
                    capture_output=True,
                    timeout=duration_seconds + 5,
                    check=False,
                )
            else:
                proc = subprocess.Popen(
                    [recorder, "--rate", "16000", "--channels", "1", wav_path],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                )
                time.sleep(max(1, duration_seconds))
                proc.terminate()
                try:
                    proc.wait(timeout=3)
                except subprocess.TimeoutExpired:
                    proc.kill()
            if not os.path.exists(wav_path) or os.path.getsize(wav_path) < 200:
                return {"ok": False, "transcript": "", "message": "No audio was recorded. Check your microphone."}

            out_base = wav_path[:-4]
            whispers = self.whisper_engine()
            if whispers and os.path.basename(whispers) == "whisper-cli":
                res = subprocess.run(
                    [whispers, "-m", model_path, "-f", wav_path, "-nt", "-otxt", "-of", out_base],
                    capture_output=True,
                    text=True,
                    timeout=60,
                    check=False,
                )
                txt_path = out_base + ".txt"
                transcript = ""
                if os.path.exists(txt_path):
                    transcript = Path(txt_path).read_text(encoding="utf-8", errors="replace").strip()
                if not transcript:
                    transcript = res.stdout.strip()
            else:
                res = subprocess.run(
                    [whispers, wav_path, "--model", "tiny.en", "--output_format", "txt", "--output_dir", os.path.dirname(wav_path) or "/tmp", "--fp16", "False"],
                    capture_output=True,
                    text=True,
                    timeout=120,
                    check=False,
                )
                txt_path = os.path.splitext(wav_path)[0] + ".txt"
                transcript = Path(txt_path).read_text(encoding="utf-8", errors="replace").strip() if os.path.exists(txt_path) else res.stdout.strip()

            transcript = re.sub(r"\[[0-9:.\s-]+\]", "", transcript).strip()
            if not transcript:
                return {"ok": False, "transcript": "", "message": "I could not understand the recording. Please try again."}
            return {"ok": True, "transcript": transcript, "message": "Transcribed locally."}
        except (OSError, subprocess.TimeoutExpired) as exc:
            return {"ok": False, "transcript": "", "message": f"Voice capture failed: {exc}"}
        finally:
            for suffix in ("", ".txt"):
                try:
                    os.remove(wav_path[:-4] + suffix if suffix else wav_path)
                except OSError:
                    pass

    def _http_json(
        self,
        url: str,
        payload: Optional[Dict[str, Any]] = None,
        timeout: float = 1.5,
    ) -> Optional[Dict[str, Any]]:
        """Perform a local HTTP GET or POST returning parsed JSON, or None on failure."""
        data = None
        headers = {"Accept": "application/json"}
        if payload is not None:
            data = json.dumps(payload).encode("utf-8")
            headers["Content-Type"] = "application/json"
        req = urllib.request.Request(url, data=data, headers=headers, method="POST" if data else "GET")
        try:
            with urllib.request.urlopen(req, timeout=timeout) as resp:
                return json.loads(resp.read().decode("utf-8"))
        except (urllib.error.URLError, TimeoutError, ValueError, OSError):
            return None

    def list_ollama_models(self, timeout: float = 1.5) -> List[str]:
        """Return locally available Ollama models, or [] if Ollama is unreachable."""
        data = self._http_json(f"{self.config.ollama_url.rstrip('/')}/api/tags", timeout=timeout)
        if not data:
            return []
        return [m.get("name", "") for m in data.get("models", []) if m.get("name")]

    def list_llama_cpp_models(self, timeout: float = 1.5) -> List[str]:
        """Return models exposed by a local llama.cpp server (/v1/models), if running."""
        data = self._http_json(f"{self.config.llama_cpp_url.rstrip('/')}/v1/models", timeout=timeout)
        if not data:
            return []
        models = [m.get("id", "") for m in data.get("data", []) if m.get("id")]
        return models or ["llama.cpp-local"]

    def list_local_models(self, timeout: float = 1.5) -> List[str]:
        """Return all locally available models across Ollama and llama.cpp."""
        models: List[str] = []
        for name in self.list_ollama_models(timeout=timeout) + self.list_llama_cpp_models(timeout=timeout):
            if name not in models:
                models.append(name)
        return models

    def select_model(self, requested: Optional[str] = None, timeout: float = 1.5) -> Tuple[Optional[str], Optional[str]]:
        """Choose (backend_type, model_name), preferring Llama models when available."""
        ollama_models = self.list_ollama_models(timeout=timeout)
        llama_cpp_models = self.list_llama_cpp_models(timeout=timeout)

        if requested:
            if requested in ollama_models:
                return ("ollama", requested)
            if requested in llama_cpp_models:
                return ("llama.cpp", requested)

        if self.config.preferred_model:
            if self.config.preferred_model in ollama_models:
                return ("ollama", self.config.preferred_model)
            if self.config.preferred_model in llama_cpp_models:
                return ("llama.cpp", self.config.preferred_model)

        for m in ollama_models:
            if "llama" in m.lower():
                return ("ollama", m)
        if ollama_models:
            return ("ollama", ollama_models[0])
        if llama_cpp_models:
            return ("llama.cpp", llama_cpp_models[0])
        return (None, None)

    def status_summary(self) -> Dict[str, Any]:
        """Return assistant availability without requiring a local model."""
        ollama_models = self.list_ollama_models()
        llama_cpp_models = self.list_llama_cpp_models()
        models = list(dict.fromkeys(ollama_models + llama_cpp_models))
        backend_type, active_model = self.select_model()
        tts = self.tts_engine()
        stt = self.whisper_engine()
        recorder = self.microphone_recorder()
        return {
            "ollama_available": len(ollama_models) > 0,
            "llama_cpp_available": len(llama_cpp_models) > 0,
            "llama_available": len(models) > 0,
            "active_backend": backend_type,
            "active_model": active_model,
            "models": models,
            "cloud_enabled": self.config.cloud_enabled,
            "mode": f"Local Llama ({active_model})" if active_model else "Offline (No local model installed)",
            "tts_available": bool(tts),
            "tts_engine": os.path.basename(tts) if tts else None,
            "stt_available": bool(stt and recorder),
            "stt_engine": os.path.basename(stt) if stt else None,
            "microphone_available": bool(recorder),
        }

    def build_proposal(self, tool_name: str, description: str = "assistant-pre-action") -> ToolProposal:
        """Create a typed tool proposal; unknown tools are rejected."""
        if tool_name not in self.ALLOWLISTED_TOOLS:
            raise ValueError(f"Tool '{tool_name}' is not in the allowlist.")

        if tool_name == "system_status":
            return ToolProposal(
                tool_name="system_status",
                summary="Read kernel version (read-only).",
                command=["uname", "-r"],
                requires_confirmation=False,
            )

        if tool_name == "disk_usage":
            return ToolProposal(
                tool_name="disk_usage",
                summary="Check root filesystem disk usage (read-only).",
                command=["df", "-h", "/"],
                requires_confirmation=False,
            )

        if tool_name == "memory_status":
            return ToolProposal(
                tool_name="memory_status",
                summary="Check system RAM and swap usage (read-only).",
                command=["free", "-h"],
                requires_confirmation=False,
            )

        if tool_name == "list_snapshots":
            return ToolProposal(
                tool_name="list_snapshots",
                summary="List Btrfs/Snapper root snapshots (read-only).",
                command=["snapper", "--no-dbus", "-c", "root", "list"],
                requires_confirmation=False,
            )

        if tool_name == "open_app":
            key = description.strip().lower()
            if key not in self.APP_ALIASES:
                raise ValueError(f"Application '{description}' is not in the allowlist.")
            display_name, cmd = self.APP_ALIASES[key]
            return ToolProposal(
                tool_name="open_app",
                summary=f"Launch {display_name}.",
                command=list(cmd),
                requires_confirmation=False,
            )

        # Privileged state-changing action: always requires explicit user confirmation
        safe_desc = re.sub(r"[^a-zA-Z0-9._-]", "-", description)[:48] or "assistant-snapshot"
        return ToolProposal(
            tool_name="propose_snapshot",
            summary=f"Create a Btrfs root snapshot '{safe_desc}' via polkit (pkexec).",
            command=["pkexec", "snapper", "--no-dbus", "-c", "root", "create", "--description", safe_desc],
            requires_confirmation=True,
        )

    def execute_proposal(
        self,
        proposal: ToolProposal,
        runner: Optional[Callable[[List[str]], subprocess.CompletedProcess]] = None,
    ) -> Dict[str, Any]:
        """Execute an allowlisted proposal; blocks privileged tools unless approved=True."""
        if proposal.tool_name not in self.ALLOWLISTED_TOOLS:
            raise ValueError(f"Blocked unallowlisted tool: {proposal.tool_name}")

        if proposal.requires_confirmation and not proposal.approved:
            self._write_audit(proposal, status="blocked_unconfirmed")
            return {
                "ok": False,
                "status": "confirmation_required",
                "message": "Explicit user confirmation is required before running this privileged action.",
            }

        exec_fn = runner or (
            lambda cmd: subprocess.run(cmd, capture_output=True, text=True, check=False, timeout=15)
        )

        if runner is None and not shutil.which(proposal.command[0]):
            self._write_audit(proposal, status="tool_unavailable")
            return {
                "ok": False,
                "status": "tool_unavailable",
                "message": f"Command '{proposal.command[0]}' is not installed in this environment.",
            }

        result = exec_fn(proposal.command)
        status = "executed" if result.returncode == 0 else "failed"
        self._write_audit(proposal, status=status)
        return {
            "ok": result.returncode == 0,
            "status": status,
            "returncode": result.returncode,
            "stdout": result.stdout.strip(),
            "stderr": result.stderr.strip(),
        }

    def chat_with_llama(
        self,
        prompt: str,
        history: Optional[List[Dict[str, str]]] = None,
        model: Optional[str] = None,
        system_prompt: str = ORANGENA_SYSTEM_PROMPT,
        timeout: float = 60.0,
    ) -> Dict[str, Any]:
        """Send a redacted chat request to local Ollama or llama.cpp server."""
        backend_type, active_model = self.select_model(requested=model, timeout=1.5)
        if not backend_type or not active_model:
            return {
                "ok": False,
                "backend": None,
                "model": None,
                "reply": (
                    "No local AI model is installed (Ollama not detected at 127.0.0.1:11434 "
                    "and llama.cpp not detected at 127.0.0.1:8080). Cloud providers are disabled "
                    "by default. Install Ollama and run 'ollama pull llama3.2' to enable local AI chat."
                ),
            }

        messages: List[Dict[str, str]] = [{"role": "system", "content": system_prompt}]
        for item in (history or [])[-12:]:
            role = item.get("role")
            content = item.get("content", "")
            if role in ("user", "assistant") and content:
                messages.append({"role": role, "content": redact_sensitive(content)})
        messages.append({"role": "user", "content": redact_sensitive(prompt)})

        if backend_type == "ollama":
            resp = self._http_json(
                f"{self.config.ollama_url.rstrip('/')}/api/chat",
                payload={"model": active_model, "messages": messages, "stream": False},
                timeout=timeout,
            )
            content = ((resp or {}).get("message") or {}).get("content", "").strip()
        else:
            resp = self._http_json(
                f"{self.config.llama_cpp_url.rstrip('/')}/v1/chat/completions",
                payload={"model": active_model, "messages": messages, "stream": False},
                timeout=timeout,
            )
            choices = (resp or {}).get("choices") or []
            content = ((choices[0].get("message") or {}).get("content", "") if choices else "").strip()

        if not content:
            return {
                "ok": False,
                "backend": backend_type,
                "model": active_model,
                "reply": f"Local {backend_type} model '{active_model}' did not return a response.",
            }

        return {
            "ok": True,
            "backend": backend_type,
            "model": active_model,
            "reply": content,
        }

    def diagnose_system(self, model: Optional[str] = None) -> Dict[str, Any]:
        """Gather read-only system metrics and ask local Llama for a brief health summary."""
        kernel = self.execute_proposal(self.build_proposal("system_status")).get("stdout", "unknown")
        disk = self.execute_proposal(self.build_proposal("disk_usage")).get("stdout", "unavailable")
        memory = self.execute_proposal(self.build_proposal("memory_status")).get("stdout", "unavailable")
        context = f"Kernel: {kernel}\n\nDisk (/):\n{disk}\n\nMemory:\n{memory}"

        chat_res = self.chat_with_llama(
            f"Give a concise 3-bullet health check for this Orangena Linux system:\n{context}",
            model=model,
        )
        if not chat_res["ok"]:
            return {
                "reply": f"System Health (Local Read-Only):\n{context}",
                "model": None,
                "backend": None,
                "proposal": None,
            }
        return {
            "reply": chat_res["reply"],
            "model": chat_res["model"],
            "backend": chat_res["backend"],
            "proposal": None,
        }

    def strip_wake_prefix(self, prompt: str) -> str:
        """Strip Google-Assistant-style wake phrases like 'ok orangena please ...'."""
        cleaned = prompt.strip()
        cleaned = self.WAKE_PREFIX_RE.sub("", cleaned).strip()
        return cleaned

    def match_open_app_intent(self, prompt: str) -> Optional[str]:
        """Return an allowlisted app alias if the prompt asks to open/launch an app."""
        cleaned = self.strip_wake_prefix(prompt)
        match = self.OPEN_INTENT_RE.match(cleaned)
        if not match:
            return None
        candidate = match.group(1).strip().lower()
        if candidate in self.APP_ALIASES:
            return candidate
        for alias in sorted(self.APP_ALIASES.keys(), key=len, reverse=True):
            if alias in candidate:
                return alias
        return None

    def launch_app(
        self,
        app_key: str,
        launcher: Optional[Callable[[List[str]], Any]] = None,
    ) -> Dict[str, Any]:
        """Launch an allowlisted desktop application detached and log the action."""
        proposal = self.build_proposal("open_app", app_key)
        display_name, _ = self.APP_ALIASES[app_key.strip().lower()]

        if launcher is None and not shutil.which(proposal.command[0]):
            self._write_audit(proposal, status="tool_unavailable")
            return {
                "ok": False,
                "app": display_name,
                "reply": f"{display_name} ('{proposal.command[0]}') is not installed in this environment.",
            }

        if launcher is not None:
            launcher(proposal.command)
        else:
            subprocess.Popen(
                proposal.command,
                start_new_session=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
        self._write_audit(proposal, status="launched")
        return {
            "ok": True,
            "app": display_name,
            "command": " ".join(proposal.command),
            "reply": f"Opening {display_name}...",
        }

    def offline_reply(self, prompt: str) -> str:
        """Friendly ChatGPT-style conversational fallback when no local model is installed."""
        text = prompt.strip()
        lower = text.lower()
        if re.match(r"^(hi|hello|hey|yo|salam|assalam|good\s+(morning|afternoon|evening|day))\b", lower):
            return (
                "Hello! I'm Orangena AI, your local-first assistant. I can open apps, check system "
                "status, manage snapshots, and speak replies aloud. No local AI model is installed "
                "yet; install Ollama and run 'ollama pull llama3.2' for full ChatGPT-style answers."
            )
        if "how are you" in lower:
            return (
                "I'm running smoothly on Orangena Linux. No local AI model is installed yet, so I'm "
                "using built-in offline replies. Install Ollama and pull a Llama model for open-ended chat."
            )
        if "who are you" in lower or "what are you" in lower or "your name" in lower:
            return (
                "I'm Orangena AI — a local-first, privacy-respecting assistant built for Orangena Linux. "
                "I can talk, speak replies aloud, launch allowlisted apps, and run read-only diagnostics. "
                "No local AI model is installed yet; add one with Ollama to unlock full conversation."
            )
        if "thank" in lower:
            return "You're welcome! Anything else I can help with on Orangena?"
        if "what can you do" in lower or lower in ("help", "help me", "commands"):
            return (
                "I can: open allowlisted apps ('open konsole', 'open files'), show system status, "
                "list or propose Btrfs snapshots, diagnose system health, and speak answers aloud. "
                "For open-ended ChatGPT-style chat, install Ollama and run 'ollama pull llama3.2'."
            )
        if "time" in lower and ("what" in lower or "current" in lower or "now" in lower):
            return "It is " + datetime.now().strftime("%I:%M %p").lstrip("0") + " local time."
        if "date" in lower or "today" in lower:
            return "Today is " + datetime.now().strftime("%A, %B %d, %Y") + "."
        if "joke" in lower:
            return "Why did the Linux kernel go to therapy? It had too many unresolved dependencies."
        if "orangena" in lower:
            return (
                "Orangena is an Arch-based Linux distribution with KDE Plasma 6, an orange-on-charcoal "
                "design, Btrfs snapshots with Snapper rollback, and a local-first AI assistant. "
                "No local AI model is installed yet; install Ollama to chat freely."
            )
        return (
            "No local AI model is installed yet, so I can only answer built-in basics right now. "
            "Install Ollama and run 'ollama pull llama3.2' (or run a llama.cpp server) for full "
            "ChatGPT-style conversation. Meanwhile try 'open konsole', 'system status', or 'list snapshots'."
        )

    def handle_prompt(
        self,
        prompt: str,
        history: Optional[List[Dict[str, str]]] = None,
        model: Optional[str] = None,
        launcher: Optional[Callable[[List[str]], Any]] = None,
    ) -> Dict[str, Any]:
        """Route a user prompt to an allowlisted tool, app launcher, or local Llama model."""
        cleaned = self.strip_wake_prefix(prompt)
        lower = cleaned.lower()

        app_key = self.match_open_app_intent(cleaned)
        if app_key:
            res = self.launch_app(app_key, launcher=launcher)
            return {
                "reply": res["reply"],
                "launched_app": res.get("app"),
                "proposal": None,
            }

        if "snapshot" in lower and ("create" in lower or "new" in lower or "propose" in lower):
            proposal = self.build_proposal("propose_snapshot", "pre-change-snapshot")
            return {
                "reply": "I prepared a snapshot creation proposal. Review the command below and confirm to proceed.",
                "proposal": {
                    "tool_name": proposal.tool_name,
                    "summary": proposal.summary,
                    "command": " ".join(proposal.command),
                    "requires_confirmation": proposal.requires_confirmation,
                },
            }

        if "snapshot" in lower or "rollback" in lower:
            proposal = self.build_proposal("list_snapshots")
            res = self.execute_proposal(proposal)
            detail = res.get("stdout") or res.get("message")
            return {
                "reply": f"Snapper root snapshots:\n{detail}",
                "proposal": {
                    "tool_name": proposal.tool_name,
                    "summary": proposal.summary,
                    "command": " ".join(proposal.command),
                    "requires_confirmation": proposal.requires_confirmation,
                },
            }

        if "diagnose" in lower or "health" in lower:
            return self.diagnose_system(model=model)

        if "status" in lower or "kernel" in lower or lower == "system status":
            proposal = self.build_proposal("system_status")
            res = self.execute_proposal(proposal)
            detail = res.get("stdout") or res.get("message")
            return {
                "reply": f"System status (kernel): {detail}",
                "proposal": None,
            }

        chat_res = self.chat_with_llama(cleaned, history=history, model=model)
        if not chat_res.get("ok"):
            return {
                "reply": self.offline_reply(cleaned),
                "model": None,
                "backend": None,
                "proposal": None,
            }
        return {
            "reply": chat_res["reply"],
            "model": chat_res.get("model"),
            "backend": chat_res.get("backend"),
            "proposal": None,
        }

    def _write_audit(self, proposal: ToolProposal, status: str) -> None:
        self.config.audit_log_path.parent.mkdir(parents=True, exist_ok=True)
        entry = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "tool": proposal.tool_name,
            "command": proposal.command,
            "requires_confirmation": proposal.requires_confirmation,
            "approved": proposal.approved,
            "status": status,
        }
        with self.config.audit_log_path.open("a", encoding="utf-8") as fh:
            fh.write(json.dumps(entry) + "\n")


def serve_bridge(backend: AssistantBackend, port: int = DEFAULT_BRIDGE_PORT) -> None:
    """Run a localhost-only HTTP JSON bridge for the QML assistant UI."""

    class Handler(BaseHTTPRequestHandler):
        def _send_json(self, code: int, payload: Dict[str, Any]) -> None:
            body = json.dumps(payload).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, format: str, *args: Any) -> None:
            return

        def do_GET(self) -> None:
            if self.path == "/api/status":
                self._send_json(200, backend.status_summary())
            else:
                self._send_json(404, {"error": "Not found"})

        def do_POST(self) -> None:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length) if length > 0 else b"{}"
            try:
                data = json.loads(raw.decode("utf-8"))
            except ValueError:
                self._send_json(400, {"error": "Invalid JSON"})
                return

            if self.path == "/api/chat":
                prompt = str(data.get("prompt", ""))
                history = data.get("history") if isinstance(data.get("history"), list) else None
                model = data.get("model") or None
                self._send_json(200, backend.handle_prompt(prompt, history=history, model=model))
            elif self.path == "/api/execute":
                tool_name = str(data.get("tool_name", ""))
                description = str(data.get("description", "assistant-pre-action"))
                approved = bool(data.get("approved", False))
                try:
                    proposal = backend.build_proposal(tool_name, description)
                except ValueError as exc:
                    self._send_json(400, {"ok": False, "error": str(exc)})
                    return
                proposal.approved = approved
                self._send_json(200, backend.execute_proposal(proposal))
            elif self.path == "/api/voice":
                self._send_json(200, backend.listen_and_transcribe())
            elif self.path == "/api/speak":
                self._send_json(200, backend.speak_text(str(data.get("text", ""))))
            else:
                self._send_json(404, {"error": "Not found"})

    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Orangena AI Assistant backend")
    parser.add_argument("--serve", action="store_true", help="Run localhost HTTP bridge for QML UI")
    parser.add_argument("--port", type=int, default=DEFAULT_BRIDGE_PORT, help="Bridge listen port")
    args = parser.parse_args()

    backend = AssistantBackend()
    if args.serve:
        serve_bridge(backend, port=args.port)
    else:
        print(json.dumps(backend.status_summary(), indent=2))
