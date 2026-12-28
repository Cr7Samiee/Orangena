#!/usr/bin/env python3
"""Unit tests for Orangena Installer backend (no real disk mutations)."""

import io
import json
import os
import subprocess
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "src"))

from installer_backend import (
    InstallerBackend,
    build_archinstall_files,
    build_partition_plan,
    parse_lsblk_disks,
    validate_install_config,
)


def _valid_cfg(**overrides):
    base = {
        "disk": "/dev/sda",
        "efi_size_mb": 1024,
        "swap_mb": 4096,
        "filesystem": "btrfs",
        "use_btrfs_snapshots": True,
        "encryption": False,
        "timezone": "Asia/Kathmandu",
        "locale": "en_US.UTF-8",
        "keyboard": "us",
        "hostname": "orangena",
        "username": "samiee",
        "password": "secret123",
        "confirm_password": "secret123",
        "use_same_root_password": True,
        "confirmed": True,
    }
    base.update(overrides)
    return base


class _FakeProc:
    def __init__(self, lines, returncode=0):
        self.stdout = io.StringIO("\n".join(lines) + "\n")
        self._rc = returncode

    def wait(self):
        return self._rc


def test_parse_lsblk_disks_filters_virtual_and_readonly():
    sample = json.dumps(
        {
            "blockdevices": [
                {"name": "loop0", "path": "/dev/loop0", "size": 104857600, "type": "loop", "ro": True},
                {"name": "sr0", "path": "/dev/sr0", "size": 2147483648, "type": "rom", "ro": True},
                {"name": "sda", "path": "/dev/sda", "size": 42949672960, "model": "VBOX HARDDISK", "tran": "sata", "type": "disk", "ro": False, "rm": False},
            ]
        }
    )
    disks = parse_lsblk_disks(sample)
    assert len(disks) == 1
    assert disks[0]["path"] == "/dev/sda"
    assert disks[0]["size_label"] == "40.0 GiB"
    assert "VBOX HARDDISK" in disks[0]["label"]


def test_validate_install_config_catches_bad_inputs():
    bad = _valid_cfg(
        disk="sda",
        hostname="Bad_Host!",
        username="root",
        password="abc",
        confirm_password="xyz",
        encryption=True,
        encryption_password="123",
        confirm_encryption_password="456",
    )
    res = validate_install_config(bad)
    assert res["ok"] is False
    assert len(res["errors"]) >= 5


def test_validate_install_config_accepts_valid_inputs():
    res = validate_install_config(_valid_cfg())
    assert res == {"ok": True, "errors": []}


def test_build_partition_plan_includes_efi_swap_and_btrfs_subvols():
    plan = build_partition_plan(_valid_cfg(efi_size_mb=512, swap_mb=4096))
    assert len(plan) == 3
    assert plan[0]["mountpoint"] == "/efi"
    assert plan[0]["size_mb"] == 512
    assert plan[1]["mountpoint"] == "swap"
    assert plan[1]["size_mb"] == 4096
    assert plan[2]["mountpoint"] == "/"
    assert plan[2]["filesystem"] == "btrfs"
    assert "@" in plan[2]["subvolumes"]
    assert "@snapshots" in plan[2]["subvolumes"]


def test_build_archinstall_files_with_luks2_and_swap():
    cfg, creds = build_archinstall_files(
        _valid_cfg(
            swap_mb=2048,
            encryption=True,
            encryption_password="luks-pass",
            confirm_encryption_password="luks-pass",
            use_same_root_password=False,
            root_password="root-pass",
            confirm_root_password="root-pass",
        )
    )
    assert cfg["timezone"] == "Asia/Kathmandu"
    assert cfg["hostname"] == "orangena"
    assert cfg["locale_config"]["sys_lang"] == "en_US.UTF-8"
    assert cfg["locale_config"]["kb_layout"] == "us"
    parts = cfg["disk_config"]["device_modifications"][0]["partitions"]
    assert [p["fs_type"] for p in parts] == ["fat32", "linux-swap", "btrfs"]
    assert cfg["disk_config"]["disk_encryption"]["encryption_type"] == "luks2"
    assert creds["!root-password"] == "root-pass"
    assert creds["!encryption-password"] == "luks-pass"
    assert creds["!users"][0]["username"] == "samiee"


def test_start_install_requires_confirmation():
    backend = InstallerBackend()
    res = backend.start_install(_valid_cfg(confirmed=False), synchronous=True)
    assert res["ok"] is False
    assert "confirmation" in res["error"].lower()


def test_start_install_runs_archinstall_and_tracks_progress():
    captured_cmds = []

    def fake_popen(cmd):
        captured_cmds.append(cmd)
        return _FakeProc(
            [
                "Partitioning /dev/sda...",
                "Installing packages via pacstrap...",
                "Installing GRUB bootloader...",
                "Configuring timezone and users...",
            ],
            returncode=0,
        )

    backend = InstallerBackend(
        runner=lambda cmd: subprocess.CompletedProcess(cmd, 0, "", ""),
        popen_factory=fake_popen,
    )
    res = backend.start_install(_valid_cfg(), synchronous=True)
    assert res["ok"] is True
    assert len(captured_cmds) == 1
    assert "archinstall" in captured_cmds[0]
    status = backend.get_install_status()
    assert status["finished"] is True
    assert status["ok"] is True
    assert status["progress"] == 100
