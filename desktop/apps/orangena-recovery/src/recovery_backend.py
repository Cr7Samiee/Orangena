#!/usr/bin/env python3
"""Orangena System Recovery Center backend: lists Btrfs/Snapper snapshots and
executes polkit-authenticated (pkexec) snapshot creation or rollback.
"""

from __future__ import annotations

import json
import shutil
import subprocess
from dataclasses import dataclass
from typing import Any, Callable, Dict, List, Optional


@dataclass
class SnapshotEntry:
    snapshot_id: int
    snap_type: str
    date: str
    description: str


def parse_snapper_list(raw_output: str) -> List[SnapshotEntry]:
    """Parse `snapper --no-dbus -c root list` table output into SnapshotEntry items."""
    entries: List[SnapshotEntry] = []
    for line in raw_output.splitlines():
        if "|" not in line or line.strip().startswith("#") or line.strip().startswith("-"):
            continue
        parts = [p.strip() for p in line.split("|")]
        if len(parts) < 7:
            continue
        try:
            snap_id = int(parts[0].rstrip("*"))
        except ValueError:
            continue
        entries.append(
            SnapshotEntry(
                snapshot_id=snap_id,
                snap_type=parts[1],
                date=parts[3],
                description=parts[6],
            )
        )
    return entries


class RecoveryBackend:
    """Snapper + polkit interface for System Recovery Center."""

    def __init__(
        self,
        runner: Optional[Callable[[List[str]], subprocess.CompletedProcess]] = None,
    ) -> None:
        self._runner = runner or (
            lambda cmd: subprocess.run(cmd, capture_output=True, text=True, check=False, timeout=20)
        )

    def list_snapshots(self) -> Dict[str, Any]:
        if not shutil.which("snapper") and self._runner is None:
            return {"ok": False, "snapshots": [], "error": "snapper not installed"}
        res = self._runner(["snapper", "--no-dbus", "-c", "root", "list"])
        if res.returncode != 0:
            return {"ok": False, "snapshots": [], "error": res.stderr.strip()}
        parsed = [vars(e) for e in parse_snapper_list(res.stdout)]
        return {"ok": True, "snapshots": parsed}

    def create_snapshot(self, description: str, confirmed: bool = False) -> Dict[str, Any]:
        if not confirmed:
            return {"ok": False, "status": "confirmation_required"}
        res = self._runner(
            ["pkexec", "snapper", "--no-dbus", "-c", "root", "create", "--description", description]
        )
        return {"ok": res.returncode == 0, "stdout": res.stdout.strip(), "stderr": res.stderr.strip()}

    def rollback_to(self, snapshot_id: int, confirmed: bool = False) -> Dict[str, Any]:
        if snapshot_id <= 0:
            raise ValueError("Cannot roll back to snapshot #0 (current running system).")
        if not confirmed:
            return {"ok": False, "status": "confirmation_required"}
        res = self._runner(
            ["pkexec", "snapper", "--no-dbus", "-c", "root", "rollback", str(snapshot_id)]
        )
        return {"ok": res.returncode == 0, "stdout": res.stdout.strip(), "stderr": res.stderr.strip()}


if __name__ == "__main__":
    print(json.dumps(RecoveryBackend().list_snapshots(), indent=2))
