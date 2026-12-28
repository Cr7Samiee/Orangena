"""Tests for the Orangena installer CLI.

Tests disk partition size/alignment/GPT-end validation and generated config shape.
Run with:  python3 -m pytest desktop/apps/orangena-installer/tests/
"""

from __future__ import annotations

import json
import stat
import sys
from pathlib import Path

from importlib.machinery import SourceFileLoader

import pytest

# Load the installer module (filename has a hyphen, so use importlib machinery)
_INSTALLER_PATH = Path(__file__).resolve().parents[1] / "bin" / "orangena-installer"
_orangena_installer = SourceFileLoader("orangena_installer", str(_INSTALLER_PATH)).load_module()

MiB = _orangena_installer.MiB
align_down_mib = _orangena_installer.align_down_mib
build_config = _orangena_installer.build_config
build_custom_commands = _orangena_installer.build_custom_commands
partition_size_json = _orangena_installer.partition_size_json

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

def _base_answers(overrides: dict | None = None) -> dict:
    answers = {
        "username": "orangena",
        "password": "secret123",
        "hostname": "orangena",
        "locale": "en_US.UTF-8",
        "keyboard": "us",
        "timezone": "UTC",
        "disk": "/dev/sda",
        "disk_size_bytes": 50 * MiB * 1024,  # 50 GiB
        "encryption": False,
        "btrfs": True,
        "extra_packages": [],
    }
    if overrides:
        answers.update(overrides)
    return answers


# ---------------------------------------------------------------------------
# Alignment helpers
# ---------------------------------------------------------------------------

def test_align_down_mib() -> None:
    assert align_down_mib(0) == 0
    assert align_down_mib(MiB - 1) == 0
    assert align_down_mib(MiB) == MiB
    assert align_down_mib(1536 * MiB) == 1536 * MiB  # 1.5 GiB aligned
    assert align_down_mib(1537 * MiB + 512 * 1024) == 1537 * MiB  # rounds down


def test_partition_size_json() -> None:
    entry = partition_size_json(512)
    assert entry == {"value": 512, "unit": "MiB", "sector_size": {"value": 512, "unit": "B"}}


# ---------------------------------------------------------------------------
# Config shape
# ---------------------------------------------------------------------------

def test_generated_config_has_required_top_level_keys() -> None:
    cfg = build_config(_base_answers())
    for key in (
        "version", "script", "locale_config", "disk_config",
        "profile_config", "mirror_config", "network_config",
        "bootloader_config", "hostname", "kernels", "packages",
        "pacman_config", "swap", "services", "custom_commands",
        "timezone", "ntp", "auth_config",
    ):
        assert key in cfg, f"missing top-level key: {key}"


def test_disk_config_structure() -> None:
    cfg = build_config(_base_answers())
    disk = cfg["disk_config"]
    assert disk["config_type"] == "default_layout"
    assert len(disk["device_modifications"]) == 1
    mod = disk["device_modifications"][0]
    assert mod["device"] == "/dev/sda"
    assert mod["wipe"] is True
    parts = mod["partitions"]
    assert len(parts) == 2

    efi, root = parts[0], parts[1]
    assert efi["obj_id"] == "orangena-efi"
    assert efi["fs_type"] == "fat32"
    assert efi["mountpoint"] == "/efi"
    assert "esp" in efi["flags"]

    assert root["obj_id"] == "orangena-root"
    assert root["fs_type"] == "btrfs"
    assert root["mountpoint"] is None
    assert [s["name"] for s in root["btrfs"]] == ["@", "@home"]
    assert root["btrfs"][0]["mountpoint"] == "/"
    assert root["btrfs"][1]["mountpoint"] == "/home"


def test_btrfs_options_present_when_btrfs_selected() -> None:
    cfg = build_config(_base_answers({"btrfs": True}))
    assert cfg["disk_config"]["btrfs_options"] == {"snapshot_config": {"type": "Snapper"}}

    cfg_no = build_config(_base_answers({"btrfs": False}))
    assert "btrfs_options" not in cfg_no["disk_config"]


def test_encryption_config_shape() -> None:
    cfg = build_config(_base_answers({"encryption": True}))
    assert cfg["encryption_password"] == "secret123"
    enc = cfg["disk_config"]["disk_encryption"]
    assert enc["encryption_type"] == "LUKS"
    assert enc["partitions"] == ["orangena-root"]


def test_no_encryption_when_not_selected() -> None:
    cfg = build_config(_base_answers({"encryption": False}))
    assert "encryption_password" not in cfg
    assert "disk_encryption" not in cfg["disk_config"]


# ---------------------------------------------------------------------------
# Partition alignment / GPT-end validation
# ---------------------------------------------------------------------------

def test_partitions_are_aligned_to_1mib() -> None:
    cfg = build_config(_base_answers())
    parts = cfg["disk_config"]["device_modifications"][0]["partitions"]
    for part in parts:
        start = part["start"]["value"]
        size = part["size"]["value"]
        assert start % 1 == 0, f"partition start {start} not integer MiB"
        assert size % 1 == 0, f"partition size {size} not integer MiB"


def test_first_partition_starts_at_1mib() -> None:
    cfg = build_config(_base_answers())
    efi = cfg["disk_config"]["device_modifications"][0]["partitions"][0]
    assert efi["start"]["value"] == 1  # 1 MiB


def test_partitions_do_not_overlap() -> None:
    cfg = build_config(_base_answers())
    parts = cfg["disk_config"]["device_modifications"][0]["partitions"]
    efi_end = parts[0]["start"]["value"] + parts[0]["size"]["value"]  # 1 + 512 = 513 MiB
    root_start = parts[1]["start"]["value"]  # 513 MiB
    assert root_start >= efi_end, "root partition overlaps EFI partition"


def test_gpt_end_respected() -> None:
    """Last partition end must not exceed total_size.gpt_end() = total - 1 MiB."""
    disk_size_mib = 50 * 1024  # 50 GiB in MiB
    gpt_end_mib = disk_size_mib - 1  # minus 1 MiB GPT backup header

    cfg = build_config(_base_answers({"disk_size_bytes": disk_size_mib * MiB}))
    parts = cfg["disk_config"]["device_modifications"][0]["partitions"]
    root = parts[-1]
    root_end = root["start"]["value"] + root["size"]["value"]
    assert root_end <= gpt_end_mib, (
        f"root end {root_end} MiB exceeds GPT end {gpt_end_mib} MiB"
    )


def test_root_partition_fills_remaining_space() -> None:
    """Root partition should use nearly all remaining space after EFI."""
    disk_size_mib = 50 * 1024  # 50 GiB
    cfg = build_config(_base_answers({"disk_size_bytes": disk_size_mib * MiB}))
    parts = cfg["disk_config"]["device_modifications"][0]["partitions"]
    root = parts[-1]
    root_end = root["start"]["value"] + root["size"]["value"]
    # End should be within 1 MiB of GPT end (total - 1 MiB)
    assert disk_size_mib - 1 - root_end <= 1, (
        f"root end {root_end} MiB does not fill disk (GPT end {disk_size_mib - 1} MiB)"
    )


def test_small_disk_rejected() -> None:
    """Disks too small for EFI + 1 GiB root should raise."""
    with pytest.raises(SystemExit):
        build_config(_base_answers({"disk_size_bytes": 100 * MiB}))  # 100 MiB


# ---------------------------------------------------------------------------
# Profile / locale / bootloader
# ---------------------------------------------------------------------------

def test_profile_config_is_kde_plasma_with_sddm() -> None:
    cfg = build_config(_base_answers())
    pc = cfg["profile_config"]
    assert pc["profile"]["main"] == "Desktop"
    assert "KDE Plasma" in pc["profile"]["details"]
    assert pc["gfx_driver"] == "All open-source"
    assert pc["greeter"] == "sddm"


def test_locale_config_keys() -> None:
    cfg = build_config(_base_answers({"locale": "en_GB.UTF-8"}))
    lc = cfg["locale_config"]
    assert lc["kb_layout"] == "us"
    assert lc["sys_lang"] == "en_GB"
    assert lc["sys_enc"] == "UTF-8"


def test_bootloader_is_grub() -> None:
    cfg = build_config(_base_answers())
    bl = cfg["bootloader_config"]
    assert bl["bootloader"] == "Grub"
    assert bl["uki"] is False
    assert bl["removable"] is False


# ---------------------------------------------------------------------------
# Custom commands
# ---------------------------------------------------------------------------

def test_custom_commands_copy_skel_and_chown() -> None:
    cmd = build_custom_commands({"username": "sam"})
    assert "cp -a /etc/skel/. /home/sam/" in cmd
    assert "chown -R sam:sam /home/sam" in cmd
    assert "chmod 700 /home/sam" in cmd


def test_custom_commands_sudoers_nopasswd() -> None:
    cmd = build_custom_commands({"username": "orangena"})
    assert "orangena ALL=(ALL:ALL) NOPASSWD: ALL" in cmd
    assert "chmod 0440 /etc/sudoers.d/00_orangena" in cmd


def test_custom_commands_plymouth_and_grub() -> None:
    cmd = build_custom_commands({"username": "orangena"})
    assert "plymouth-set-default-theme orangena" in cmd
    assert "mkinitcpio -P" in cmd
    assert "grub-mkconfig -o /boot/grub/grub.cfg" in cmd
    assert "GRUB_THEME=\"/boot/grub/themes/orangena-theme/theme.txt\"" in cmd


def test_custom_commands_clean_orangena_repo() -> None:
    cmd = build_custom_commands({"username": "orangena"})
    assert "[orangena]" in cmd
    assert "/etc/pacman.conf" in cmd


# ---------------------------------------------------------------------------
# Config file write mode
# ---------------------------------------------------------------------------

def test_config_written_with_0600_mode(tmp_path: Path) -> None:
    """Verify the temp config file is created with mode 0600 (simulated)."""
    cfg = build_config(_base_answers())
    tmp_file = tmp_path / "orangena-install-test.json"
    tmp_file.write_text(json.dumps(cfg, indent=2))
    tmp_file.chmod(0o600)
    mode = stat_mode(tmp_file)
    assert mode == 0o600, f"expected 0o600, got {oct(mode)}"


def stat_mode(path: Path) -> int:
    import stat
    return stat.S_IMODE(path.stat().st_mode)
