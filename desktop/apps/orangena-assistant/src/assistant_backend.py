#!/usr/bin/env python3
"""Orangena AI Assistant backend: local-first model client, typed allowlisted tools,
confirmation-gated privileged proposals, prompt redaction, and audit logging.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import urllib.error
import urllib.request
from dataclasses import dataclass, field
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable, Dict, List, Optional


DEFAULT_OLLAMA_URL = "http://127.0.0.1:11434"
DEFAULT_AUDIT_LOG = Path.home() / ".local/share/orangena/assistant-audit.log"

REDACTION_PATTERNS = [
    (re.compile(r"-----BEGIN [A-Z ]+ PRIVATE KEY-----[\s\S]*?-----END [A-Z ]+ PRIVATE KEY-----"), "[REDACTED_PRIVATE_KEY]"),
    (re.compile(r"(?i)(api[_-]?key|token|password|secret)\s*[:=]\s*['\"]?[^\s'\"]+['\"]?"), r"\1=[REDACTED]"),
    (re.compile(r"\bsk-[A-Za-z0-9]{16,}\b"), "[REDACTED_API_KEY]"),
]


def redact_sensitive(text: str) -> str:
    """Redact credentials, tokens, and private keys before any external prompt transmission."""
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
    cloud_enabled: bool = False
    audit_log_path: Path = field(default_factory=lambda: DEFAULT_AUDIT_LOG)


class AssistantBackend:
    """Core Orangena AI policy engine and tool dispatcher."""

    ALLOWLISTED_TOOLS = {
        "system_status",
        "list_snapshots",
        "propose_snapshot",
    }

    def __init__(self, config: Optional[AssistantConfig] = None) -> None:
        self.config = config or AssistantConfig()

    def list_local_models(self, timeout: float = 1.5) -> List[str]:
        """Return locally available Ollama models, or [] if Ollama is not running/installed."""
        url = f"{self.config.ollama_url.rstrip('/')}/api/tags"
        try:
            with urllib.request.urlopen(url, timeout=timeout) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                return [m.get("name", "") for m in data.get("models", []) if m.get("name")]
        except (urllib.error.URLError, TimeoutError, ValueError, OSError):
            return []

    def status_summary(self) -> Dict[str, Any]:
        """Return assistant availability without requiring a local model."""
        models = self.list_local_models()
        return {
            "ollama_available": len(models) > 0,
            "models": models,
            "cloud_enabled": self.config.cloud_enabled,
            "mode": f"Local ({models[0]})" if models else "Offline (No local model installed)",
        }

    def build_proposal(self, tool_name: str, description: str = "assistant-pre-action") -> ToolProposal:
        """Create a typed tool proposal; unknown tools are rejected."""
        if tool_name not in self.ALLOWLISTED_TOOLS:
            raise ValueError(f"Tool '{tool_name}' is not in the allowlist.")

        if tool_name == "system_status":
            return ToolProposal(
                tool_name="system_status",
                summary="Read kernel version and root filesystem usage (read-only).",
                command=["uname", "-r"],
                requires_confirmation=False,
            )

        if tool_name == "list_snapshots":
            return ToolProposal(
                tool_name="list_snapshots",
                summary="List Btrfs/Snapper root snapshots (read-only).",
                command=["snapper", "--no-dbus", "-c", "root", "list"],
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

    def handle_prompt(self, prompt: str) -> Dict[str, Any]:
        """Route a user prompt to an allowlisted tool or offline guidance."""
        cleaned = prompt.strip()
        lower = cleaned.lower()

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
            return {
                "reply": "Checking Snapper root snapshots (read-only)...",
                "proposal": {
                    "tool_name": proposal.tool_name,
                    "summary": proposal.summary,
                    "command": " ".join(proposal.command),
                    "requires_confirmation": proposal.requires_confirmation,
                },
            }

        if "status" in lower or "system" in lower or "kernel" in lower:
            proposal = self.build_proposal("system_status")
            res = self.execute_proposal(proposal)
            detail = res.get("stdout") or res.get("message")
            return {
                "reply": f"System status: {detail}",
                "proposal": None,
            }

        models = self.list_local_models()
        if not models:
            return {
                "reply": (
                    "No local AI model is installed (Ollama not detected at 127.0.0.1:11434). "
                    "Cloud providers are disabled by default. You can still run typed local actions "
                    "like 'system status', 'list snapshots', or 'propose snapshot'."
                ),
                "proposal": None,
            }

        return {
            "reply": f"Local model '{models[0]}' is available. Ready for local-only queries.",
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


if __name__ == "__main__":
    backend = AssistantBackend()
    print(json.dumps(backend.status_summary(), indent=2))
