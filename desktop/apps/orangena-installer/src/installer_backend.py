#!/usr/bin/env python3
"""Orangena OS Graphical Installer backend.

Provides system inspection (disks, RAM, UEFI, timezones, locales, keymaps),
configuration validation, partition planning, archinstall config generation,
and a local HTTP+JSON bridge for the Kirigami/QML setup wizard.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from typing import Any, Callable, Dict, List, Optional, Tuple

DEFAULT_BRIDGE_PORT = 11437

CURATED_LOCALES = [
    "en_US.UTF-8",
    "en_GB.UTF-8",
    "ne_NP.UTF-8",
    "hi_IN.UTF-8",
    "de_DE.UTF-8",
    "fr_FR.UTF-8",
    "es_ES.UTF-8",
    "ja_JP.UTF-8",
    "zh_CN.UTF-8",
]

CURATED_KEYMAPS = [
    "us",
    "gb",
    "np",
    "in",
    "de",
    "fr",
    "es",
    "it",
    "jp",
    "br",
    "ca",
]

CURATED_TIMEZONES = [
    "UTC",
    "Asia/Kathmandu",
    "Asia/Kolkata",
    "Asia/Tokyo",
    "Asia/Singapore",
    "America/New_York",
    "America/Chicago",
    "America/Los_Angeles",
    "Europe/London",
    "Europe/Berlin",
    "Europe/Paris",
    "Australia/Sydney",
]

HOSTNAME_RE = re.compile(r"^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$")
USERNAME_RE = re.compile(r"^[a-z_][a-z0-9_-]{0,31}$")


def format_bytes(num_bytes: int) -> str:
    """Format byte count as human-readable GiB/MiB string."""
    if num_bytes <= 0:
        return "0 B"
    gib = num_bytes / (1024 ** 3)
    if gib >= 1.0:
        return f"{gib:.1f} GiB"
    mib = num_bytes / (1024 ** 2)
    return f"{mib:.0f} MiB"


def parse_lsblk_disks(raw_json: str) -> List[Dict[str, Any]]:
    """Parse `lsblk -J -b -d -o NAME,PATH,SIZE,MODEL,TRAN,TYPE,RO,RM` output."""
    if not raw_json.strip():
        return []
    try:
        data = json.loads(raw_json)
    except json.JSONDecodeError:
        return []

    disks: List[Dict[str, Any]] = []
    for dev in data.get("blockdevices", []):
        dev_type = str(dev.get("type", "")).lower()
        name = str(dev.get("name", ""))
        if dev_type in ("loop", "rom", "zram") or name.startswith(("loop", "sr", "zram")):
            continue
        if dev.get("ro") in (True, 1, "1"):
            continue
        size_bytes = int(dev.get("size") or 0)
        if size_bytes <= 0:
            continue
        path = str(dev.get("path") or f"/dev/{name}")
        model = str(dev.get("model") or "Virtual / Generic Disk").strip()
        tran = str(dev.get("tran") or "").upper()
        size_label = format_bytes(size_bytes)
        label = f"{path} — {size_label} ({model})"
        disks.append(
            {
                "name": name,
                "path": path,
                "size_bytes": size_bytes,
                "size_label": size_label,
                "model": model,
                "transport": tran,
                "removable": bool(dev.get("rm")),
                "label": label,
            }
        )
    return disks


def detect_ram_mb(meminfo_path: str = "/proc/meminfo") -> int:
    """Return total system RAM in MiB from /proc/meminfo."""
    try:
        with open(meminfo_path, "r", encoding="utf-8") as fh:
            for line in fh:
                if line.startswith("MemTotal:"):
                    parts = line.split()
                    if len(parts) >= 2:
                        kb = int(parts[1])
                        return max(512, kb // 1024)
    except OSError:
        pass
    return 4096


def validate_install_config(cfg: Dict[str, Any]) -> Dict[str, Any]:
    """Validate installer form fields and return {'ok': bool, 'errors': [...]}."""
    errors: List[str] = []

    disk = str(cfg.get("disk") or "").strip()
    if not disk.startswith("/dev/"):
        errors.append("Select a valid target disk (e.g. /dev/sda).")

    efi_size_mb = int(cfg.get("efi_size_mb") or 1024)
    if efi_size_mb < 256 or efi_size_mb > 4096:
        errors.append("EFI partition size must be between 256 MiB and 4096 MiB.")

    swap_mb = int(cfg.get("swap_mb") or 0)
    if swap_mb < 0 or swap_mb > 131072:
        errors.append("Memory (swap) partition size must be between 0 and 131072 MiB.")

    filesystem = str(cfg.get("filesystem") or "btrfs").lower()
    if filesystem not in ("btrfs", "ext4"):
        errors.append("Root filesystem must be 'btrfs' or 'ext4'.")

    timezone = str(cfg.get("timezone") or "").strip()
    if not timezone or "/" not in timezone and timezone != "UTC":
        errors.append("Select a valid timezone (e.g. UTC or Asia/Kathmandu).")

    locale = str(cfg.get("locale") or "").strip()
    if not locale:
        errors.append("Select a system locale.")

    keyboard = str(cfg.get("keyboard") or "").strip()
    if not keyboard:
        errors.append("Select a keyboard layout.")

    hostname = str(cfg.get("hostname") or "").strip()
    if not HOSTNAME_RE.match(hostname):
        errors.append("Hostname must be lowercase letters, numbers, or hyphens (e.g. orangena).")

    username = str(cfg.get("username") or "").strip()
    if not USERNAME_RE.match(username) or username == "root":
        errors.append("Username must start with a lowercase letter/underscore and cannot be 'root'.")

    password = str(cfg.get("password") or "")
    confirm_password = str(cfg.get("confirm_password") or "")
    if len(password) < 4:
        errors.append("User password must be at least 4 characters long.")
    elif password != confirm_password:
        errors.append("User passwords do not match.")

    use_same_root = bool(cfg.get("use_same_root_password", True))
    if not use_same_root:
        root_pw = str(cfg.get("root_password") or "")
        confirm_root_pw = str(cfg.get("confirm_root_password") or "")
        if len(root_pw) < 4:
            errors.append("Root password must be at least 4 characters long.")
        elif root_pw != confirm_root_pw:
            errors.append("Root passwords do not match.")

    if bool(cfg.get("encryption", False)):
        enc_pw = str(cfg.get("encryption_password") or "")
        confirm_enc_pw = str(cfg.get("confirm_encryption_password") or "")
        if len(enc_pw) < 4:
            errors.append("Disk encryption passphrase must be at least 4 characters long.")
        elif enc_pw != confirm_enc_pw:
            errors.append("Disk encryption passphrases do not match.")

    return {"ok": len(errors) == 0, "errors": errors}


def build_partition_plan(cfg: Dict[str, Any]) -> List[Dict[str, Any]]:
    """Build a human-readable partition layout summary."""
    efi_mb = int(cfg.get("efi_size_mb") or 1024)
    swap_mb = int(cfg.get("swap_mb") or 0)
    filesystem = str(cfg.get("filesystem") or "btrfs").lower()
    use_snapshots = bool(cfg.get("use_btrfs_snapshots", True)) and filesystem == "btrfs"
    encrypted = bool(cfg.get("encryption", False))

    plan: List[Dict[str, Any]] = [
        {
            "role": "EFI System Partition",
            "mountpoint": "/efi",
            "filesystem": "fat32",
            "size_mb": efi_mb,
            "size_label": f"{efi_mb} MiB",
            "encrypted": False,
        }
    ]
    if swap_mb > 0:
        plan.append(
            {
                "role": "Memory (Swap) Partition",
                "mountpoint": "swap",
                "filesystem": "linux-swap",
                "size_mb": swap_mb,
                "size_label": f"{swap_mb / 1024:.1f} GiB" if swap_mb >= 1024 else f"{swap_mb} MiB",
                "encrypted": encrypted,
            }
        )

    subvols = ["@", "@home", "@snapshots", "@var_log"] if use_snapshots else []
    plan.append(
        {
            "role": "Root System Partition",
            "mountpoint": "/",
            "filesystem": filesystem,
            "size_mb": 0,
            "size_label": "Remaining space",
            "encrypted": encrypted,
            "subvolumes": subvols,
        }
    )
    return plan


def build_archinstall_files(cfg: Dict[str, Any]) -> Tuple[Dict[str, Any], Dict[str, Any]]:
    """Generate (config_dict, creds_dict) for `archinstall --config ... --creds ... --silent`."""
    disk = str(cfg.get("disk") or "/dev/sda").strip()
    efi_mb = int(cfg.get("efi_size_mb") or 1024)
    swap_mb = int(cfg.get("swap_mb") or 0)
    filesystem = str(cfg.get("filesystem") or "btrfs").lower()
    use_snapshots = bool(cfg.get("use_btrfs_snapshots", True)) and filesystem == "btrfs"
    encrypted = bool(cfg.get("encryption", False))

    timezone = str(cfg.get("timezone") or "UTC").strip()
    locale = str(cfg.get("locale") or "en_US.UTF-8").strip()
    keyboard = str(cfg.get("keyboard") or "us").strip()
    hostname = str(cfg.get("hostname") or "orangena").strip()
    username = str(cfg.get("username") or "orangena").strip()
    password = str(cfg.get("password") or "")
    use_same_root = bool(cfg.get("use_same_root_password", True))
    root_pw = password if use_same_root else str(cfg.get("root_password") or "")
    enc_pw = str(cfg.get("encryption_password") or "")

    partitions: List[Dict[str, Any]] = [
        {
            "type": "primary",
            "start": {"value": 1, "unit": "MiB"},
            "size": {"value": efi_mb, "unit": "MiB"},
            "fs_type": "fat32",
            "mountpoint": "/efi",
            "flags": ["boot", "esp"],
        }
    ]

    next_start_mb = 1 + efi_mb
    if swap_mb > 0:
        partitions.append(
            {
                "type": "primary",
                "start": {"value": next_start_mb, "unit": "MiB"},
                "size": {"value": swap_mb, "unit": "MiB"},
                "fs_type": "linux-swap",
                "mountpoint": None,
                "flags": [],
            }
        )
        next_start_mb += swap_mb

    root_part: Dict[str, Any] = {
        "type": "primary",
        "start": {"value": next_start_mb, "unit": "MiB"},
        "size": {"value": 100, "unit": "%"},
        "fs_type": filesystem,
        "mountpoint": "/" if not use_snapshots else None,
        "flags": [],
    }
    if use_snapshots:
        root_part["btrfs"] = [
            {"name": "@", "mountpoint": "/"},
            {"name": "@home", "mountpoint": "/home"},
            {"name": "@snapshots", "mountpoint": "/.snapshots"},
            {"name": "@var_log", "mountpoint": "/var/log"},
        ]
    partitions.append(root_part)

    config_dict: Dict[str, Any] = {
        "archinstall-language": "English",
        "bootloader": "Grub",
        "config_version": "2.8.0",
        "disk_config": {
            "config_type": "manual_partitioning",
            "device_modifications": [
                {
                    "device": disk,
                    "wipe": True,
                    "partitions": partitions,
                }
            ],
        },
        "hostname": hostname,
        "kernels": ["linux"],
        "locale_config": {
            "kb_layout": keyboard,
            "sys_enc": "UTF-8",
            "sys_lang": locale,
        },
        "ntp": True,
        "packages": [
            "base",
            "base-devel",
            "btrfs-progs",
            "snapper",
            "grub-btrfs",
            "plasma-desktop",
            "sddm",
            "konsole",
            "dolphin",
            "networkmanager",
            "openssh",
            "vim",
            "git",
            "curl",
        ],
        "profile_config": {
            "profile": {
                "main": "Minimal",
            }
        },
        "services": [
            "NetworkManager",
            "sshd",
            "sddm",
            "grub-btrfsd",
            "snapper-timeline.timer",
            "snapper-cleanup.timer",
        ],
        "swap": swap_mb == 0,
        "timezone": timezone,
        "custom_commands": [
            "mkdir -p /etc/snapper/configs",
            "snapper --no-dbus -c root create-config / || true",
            "grub-mkconfig -o /boot/grub/grub.cfg",
        ],
    }

    if encrypted:
        config_dict["disk_config"]["disk_encryption"] = {
            "encryption_type": "luks2",
            "partitions": [disk],
        }

    creds_dict: Dict[str, Any] = {
        "!root-password": root_pw,
        "!users": [
            {
                "username": username,
                "!password": password,
                "sudo": True,
            }
        ],
    }
    if encrypted:
        creds_dict["!encryption-password"] = enc_pw

    return config_dict, creds_dict


class InstallerBackend:
    """Backend service for Orangena Graphical Installer."""

    def __init__(
        self,
        runner: Optional[Callable[[List[str]], subprocess.CompletedProcess]] = None,
        popen_factory: Optional[Callable[[List[str]], Any]] = None,
    ) -> None:
        self._runner = runner or (
            lambda cmd: subprocess.run(cmd, capture_output=True, text=True, check=False, timeout=15)
        )
        self._popen_factory = popen_factory or (
            lambda cmd: subprocess.Popen(
                cmd,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                bufsize=1,
            )
        )
        self._lock = threading.Lock()
        self._status: Dict[str, Any] = {
            "running": False,
            "finished": False,
            "ok": False,
            "stage": "Idle",
            "progress": 0,
            "log_lines": [],
            "error": "",
        }

    def list_disks(self) -> List[Dict[str, Any]]:
        if not shutil.which("lsblk") and self._runner is None:
            return []
        res = self._runner(
            ["lsblk", "-J", "-b", "-d", "-o", "NAME,PATH,SIZE,MODEL,TRAN,TYPE,RO,RM"]
        )
        if res.returncode != 0:
            return []
        return parse_lsblk_disks(res.stdout)

    def list_timezones(self) -> List[str]:
        res = self._runner(["timedatectl", "list-timezones"])
        if res.returncode == 0 and res.stdout.strip():
            zones = [line.strip() for line in res.stdout.splitlines() if line.strip()]
            return zones
        return list(CURATED_TIMEZONES)

    def list_locales(self) -> List[str]:
        locales = list(CURATED_LOCALES)
        if os.path.isfile("/etc/locale.gen"):
            try:
                with open("/etc/locale.gen", "r", encoding="utf-8", errors="ignore") as fh:
                    for line in fh:
                        cleaned = line.lstrip("#").strip()
                        if ".UTF-8" in cleaned:
                            loc = cleaned.split()[0]
                            if loc not in locales:
                                locales.append(loc)
            except OSError:
                pass
        return locales

    def list_keymaps(self) -> List[str]:
        keymaps = list(CURATED_KEYMAPS)
        res = self._runner(["localectl", "list-keymaps"])
        if res.returncode == 0 and res.stdout.strip():
            for line in res.stdout.splitlines():
                km = line.strip()
                if km and km not in keymaps:
                    keymaps.append(km)
        return keymaps

    def get_system_info(self) -> Dict[str, Any]:
        return {
            "disks": self.list_disks(),
            "ram_mb": detect_ram_mb(),
            "uefi": os.path.isdir("/sys/firmware/efi"),
            "timezones": self.list_timezones(),
            "locales": self.list_locales(),
            "keymaps": self.list_keymaps(),
        }

    def preview(self, cfg: Dict[str, Any]) -> Dict[str, Any]:
        validation = validate_install_config(cfg)
        plan = build_partition_plan(cfg)
        arch_cfg, _ = build_archinstall_files(cfg)
        return {
            "ok": validation["ok"],
            "errors": validation["errors"],
            "partition_plan": plan,
            "archinstall_config": arch_cfg,
        }

    def get_install_status(self) -> Dict[str, Any]:
        with self._lock:
            return dict(self._status, log_lines=list(self._status["log_lines"]))

    def _append_log(self, line: str, stage: Optional[str] = None, progress: Optional[int] = None) -> None:
        with self._lock:
            if line:
                self._status["log_lines"].append(line)
                if len(self._status["log_lines"]) > 400:
                    self._status["log_lines"] = self._status["log_lines"][-400:]
            if stage is not None:
                self._status["stage"] = stage
            if progress is not None:
                self._status["progress"] = progress

    def start_install(self, cfg: Dict[str, Any], synchronous: bool = False) -> Dict[str, Any]:
        if not bool(cfg.get("confirmed", False)):
            return {"ok": False, "error": "Installation confirmation is required."}

        validation = validate_install_config(cfg)
        if not validation["ok"]:
            return {"ok": False, "error": "; ".join(validation["errors"]), "errors": validation["errors"]}

        with self._lock:
            if self._status["running"]:
                return {"ok": False, "error": "An installation is already in progress."}
            self._status = {
                "running": True,
                "finished": False,
                "ok": False,
                "stage": "Preparing installation configuration...",
                "progress": 5,
                "log_lines": ["Preparing archinstall configuration and partition layout..."],
                "error": "",
            }

        arch_cfg, creds_cfg = build_archinstall_files(cfg)
        work_dir = tempfile.mkdtemp(prefix="orangena-install-")
        os.chmod(work_dir, 0o700)
        cfg_path = os.path.join(work_dir, "config.json")
        creds_path = os.path.join(work_dir, "creds.json")

        with open(cfg_path, "w", encoding="utf-8") as fh:
            json.dump(arch_cfg, fh, indent=2)
        os.chmod(cfg_path, 0o600)

        with open(creds_path, "w", encoding="utf-8") as fh:
            json.dump(creds_cfg, fh, indent=2)
        os.chmod(creds_path, 0o600)

        cmd = ["archinstall", "--config", cfg_path, "--creds", creds_path, "--silent"]
        if os.geteuid() != 0:
            if shutil.which("sudo"):
                cmd = ["sudo", "-n"] + cmd
            elif shutil.which("pkexec"):
                cmd = ["pkexec"] + cmd

        def _run() -> None:
            try:
                self._append_log(f"Running: {' '.join(cmd)}", stage="Partitioning & installing base system...", progress=15)
                proc = self._popen_factory(cmd)
                if proc.stdout is not None:
                    for raw_line in proc.stdout:
                        line = raw_line.rstrip("\n")
                        lower = line.lower()
                        stage = None
                        progress = None
                        if "partition" in lower or "format" in lower:
                            stage, progress = "Formatting partitions...", 25
                        elif "pacstrap" in lower or "installing packages" in lower:
                            stage, progress = "Installing Orangena packages...", 55
                        elif "grub" in lower or "bootloader" in lower:
                            stage, progress = "Installing GRUB bootloader...", 80
                        elif "user" in lower or "timezone" in lower:
                            stage, progress = "Configuring timezone & user account...", 90
                        self._append_log(line, stage=stage, progress=progress)

                rc = proc.wait()
                with self._lock:
                    self._status["running"] = False
                    self._status["finished"] = True
                    self._status["ok"] = rc == 0
                    if rc == 0:
                        self._status["stage"] = "Installation complete! You can now reboot."
                        self._status["progress"] = 100
                    else:
                        self._status["stage"] = "Installation failed"
                        self._status["error"] = f"archinstall exited with code {rc}"
            except Exception as exc:  # pragma: no cover - defensive fallback
                with self._lock:
                    self._status["running"] = False
                    self._status["finished"] = True
                    self._status["ok"] = False
                    self._status["stage"] = "Installation failed"
                    self._status["error"] = str(exc)
            finally:
                shutil.rmtree(work_dir, ignore_errors=True)

        if synchronous:
            _run()
        else:
            thread = threading.Thread(target=_run, daemon=True)
            thread.start()

        return {"ok": True, "started": True}

    def reboot_system(self) -> Dict[str, Any]:
        res = self._runner(["systemctl", "reboot"])
        return {"ok": res.returncode == 0, "stderr": res.stderr.strip()}


def serve_bridge(backend: InstallerBackend, port: int = DEFAULT_BRIDGE_PORT) -> None:
    """Start local HTTP+JSON bridge for the QML installer frontend."""

    class Handler(BaseHTTPRequestHandler):
        def _send_json(self, code: int, payload: Dict[str, Any]) -> None:
            body = json.dumps(payload).encode("utf-8")
            self.send_response(code)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def _read_json(self) -> Dict[str, Any]:
            length = int(self.headers.get("Content-Length", "0"))
            raw = self.rfile.read(length) if length > 0 else b"{}"
            return json.loads(raw.decode("utf-8"))

        def log_message(self, format: str, *args: Any) -> None:  # noqa: A002
            return

        def do_GET(self) -> None:  # noqa: N802
            if self.path == "/api/system-info":
                self._send_json(200, backend.get_system_info())
            elif self.path == "/api/install/status":
                self._send_json(200, backend.get_install_status())
            else:
                self._send_json(404, {"error": "Not found"})

        def do_POST(self) -> None:  # noqa: N802
            try:
                data = self._read_json()
            except Exception:
                self._send_json(400, {"ok": False, "error": "Invalid JSON body"})
                return

            if self.path == "/api/validate":
                self._send_json(200, validate_install_config(data))
            elif self.path == "/api/preview":
                self._send_json(200, backend.preview(data))
            elif self.path == "/api/install":
                self._send_json(200, backend.start_install(data))
            elif self.path == "/api/reboot":
                self._send_json(200, backend.reboot_system())
            else:
                self._send_json(404, {"error": "Not found"})

    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    server.serve_forever()


def main() -> None:
    parser = argparse.ArgumentParser(description="Orangena Installer Backend")
    parser.add_argument("--serve", action="store_true", help="Run HTTP+JSON bridge")
    parser.add_argument("--port", type=int, default=DEFAULT_BRIDGE_PORT)
    args = parser.parse_args()

    backend = InstallerBackend()
    if args.serve:
        serve_bridge(backend, port=args.port)
    else:
        print(json.dumps(backend.get_system_info(), indent=2))


if __name__ == "__main__":
    main()
