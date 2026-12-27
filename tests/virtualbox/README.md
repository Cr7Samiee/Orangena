# VirtualBox Acceptance Plan

- **Status:** In progress — Phase 1: VB-001, VB-002, and VB-003 passed (see [docs/testing.md](../../docs/testing.md))
- **Host requirement:** VirtualBox 7.2.x on the development host
- **Guest target:** x86-64, UEFI firmware
- **Scope:** No physical hardware, USB passthrough, bridged networking, raw disks, or host configuration changes

## Virtual machines

Run **one VM at a time** on the 16 GB host.

| Setting | `orangena-builder` | `orangena-test` |
|---|---|---|
| Role | Build packages, repositories, and ISO | Boot, install, and validate Orangena |
| Guest | Arch Linux | Orangena live/installed system |
| Firmware | Default | **UEFI enabled** |
| CPU | 4 vCPU | 4 vCPU |
| RAM | 6 GB | 6 GB |
| Disk | 50 GB VDI | 50 GB VDI |
| Graphics | Standard | VMSVGA, 128 MB VRAM, 3D acceleration enabled |
| Network | NAT | NAT |
| Shared folder / transfer | Output copied over SSH | ISO attached as virtual optical drive |

If shared folders are unreliable in the builder VM, use a separate virtual transfer disk. Do not switch to a physical USB device.

## Test cases

Status values: `Not run`, `Pass`, `Fail`, `Blocked`.

### Environment and toolchain

| ID | Test | Expected result | Status |
|---|---|---|---|
| VB-001 | Build an unmodified Archiso image in `orangena-builder` | ISO is produced without errors | Pass (2026-12-27) |
| VB-002 | Boot the unmodified image in `orangena-test` with UEFI enabled | Live environment reaches a usable shell or desktop | Pass (2026-12-27) |
| VB-003 | Record tool and package versions from both VMs | Versions are recorded in the phase notes and build manifest | Pass (2026-12-27) |

### Orangena 0.1 preview

| ID | Test | Expected result | Status |
|---|---|---|---|
| VB-010 | Boot the Orangena live ISO in UEFI mode | Orangena live Plasma desktop is reached | Not run |
| VB-011 | Verify network access through NAT | Package metadata can be fetched; no bridged adapter is used | Not run |
| VB-012 | Inspect the live desktop at 1080p and 4K | Theme, widgets, and dock are readable and correctly aligned | Not run |
| VB-013 | Boot with 3D acceleration disabled | Opaque/fallback surfaces remain usable; no essential function depends on blur | Not run |
| VB-020 | Start the graphical installer | Branding is correct; destructive actions require clear confirmation | Not run |
| VB-021 | Install Orangena to the 50 GB virtual disk | Installation completes without touching any physical disk | Not run |
| VB-022 | Remove the ISO and reboot the VM | Installed system boots from the virtual disk to SDDM and Plasma | Not run |
| VB-030 | Log in and exercise desktop features | Theme, widgets, dock, notes, weather, and media controls open without errors | Not run |
| VB-040 | Install a package and apply a system update | Transaction completes; pre-transaction snapshot is created | Not run |
| VB-041 | Simulate an update failure and roll back | System returns to the pre-update snapshot and boots correctly | Not run |
| VB-050 | Open Orangena AI with no model installed | Clear guidance is shown; no network model download starts automatically | Not run |
| VB-051 | Ask the assistant to propose a privileged action | Action is previewed, requires explicit confirmation, and is denied if unconfirmed | Not run |
| VB-060 | Restore a VirtualBox snapshot and boot again | VM returns to the recorded state; no host changes are required | Not run |

### Later fallback and stress cases

| ID | Test | Expected result | Status |
|---|---|---|---|
| VB-070 | Run the test VM with 4 GB RAM | Desktop and core apps remain usable; AI model feature explains limits | Not run |
| VB-071 | Upgrade from the previous preview image | Upgrade succeeds and rollback remains available | Not run |
| VB-072 | Reboot after forced power-off during an idle state | Filesystem and bootloader still boot to a recoverable state | Not run |

## Recording a result

For each run, record:

- Date and tester
- ISO filename, checksum, and build manifest
- VirtualBox version and VM settings that differ from the table above
- Exact steps and observed result
- Logs or screenshots kept outside Git (unless small and intentionally attached to an issue)
- For failures: the smallest reproducible sequence

## Known limits of this test environment

VirtualBox does not validate real Wi-Fi/Bluetooth hardware, GPU drivers, laptop power management, Secure Boot, or GPU acceleration for local AI. Passing every case here means **the build works in the supported VirtualBox configuration**, not that it is ready for physical hardware.
