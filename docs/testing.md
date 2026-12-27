# Testing and Validation

Orangena is validated **only inside VirtualBox** during the early phases. No physical hardware, USB boot, raw disks, bridged networking, or host boot/firmware changes are used. See [ADR 0002](decisions/0002-virtualbox-first-validation.md) and the full [VirtualBox acceptance plan](../tests/virtualbox/README.md).

Status values: `Pass`, `Fail`, `Blocked`, `Not run`.

## Test runs

### 2026-12-27 — Phase 1: unmodified Archiso build and UEFI boot

**Scope:** Prove that the VirtualBox build pipeline works before adding any Orangena branding or packages.

**Host and tools**

| Item | Version / setting |
|---|---|
| VirtualBox | 7.2.14 on Windows host |
| Workspace | WSL2 Ubuntu 26.04.1 at `/home/samiee/OrangePi` |
| VMs run | One at a time; host has 16 GB RAM |

**Virtual machines**

| Setting | `orangena-builder` | `orangena-test` |
|---|---|---|
| Guest | Arch Linux | Unmodified Archiso live environment |
| Firmware | BIOS | **UEFI** |
| CPU / RAM | 4 vCPU / 6144 MB | 4 vCPU / 6144 MB |
| Disk | 50 GB VDI (cloned from official cloud image) | 50 GB VDI (empty) |
| Graphics | VMSVGA | VMSVGA, 128 MB VRAM, 3D acceleration on |
| Network | NAT | NAT |
| Boot device | Disk | ISO attached on SATA port 1 |

**Built artifact**

| Field | Value |
|---|---|
| Filename | `archlinux-2026.12.27-x86_64.iso` |
| Size | 1,285,193,728 bytes (~1.20 GiB) |
| SHA-256 | `7d50dde22cc4a3c29daaf67df0eaae3b263dbaf366ed5a960f832dddc37bcf82` |
| Location | `E:\Orangena\ISO\` (checksum file alongside) |
| Build command | `mkarchiso -v -w /home/arch/archiso-work -o /home/arch/out /usr/share/archiso/configs/releng` |
| Profile | Unmodified upstream Archiso `releng` |

The first build attempt was interrupted by an unexpected Windows host restart at ~08:25 UTC. The builder VM booted cleanly afterwards, the work directory was cleared, and the build was restarted from scratch at ~08:30 UTC. It completed successfully at ~08:57 UTC. The builder was then snapshotted (`phase1-iso-built`) and powered off.

**Recorded versions (VB-003)**

| Component | Version |
|---|---|
| VirtualBox | 7.2.14 |
| Archiso | 92-1 |
| Guest kernel (`linux`) | 7.3.11.arch1-2 |
| systemd | 263-1 |
| pacman | 7.1.0.r9.g54d9411-4 |
| GRUB | 2:2.16-1 |
| Live guest kernel (booted test ISO) | 7.3.11-arch1-2 |

**Results**

| ID | Result | Observed evidence |
|---|---|---|
| VB-001 | **Pass** | `mkarchiso` exited after writing `archlinux-2026.12.27-x86_64.iso`; ISO copied to `E:\Orangena\ISO\` and SHA-256 matched between guest and host. |
| VB-002 | **Pass** | `orangena-test` booted the ISO with UEFI firmware. VirtualBox log reports `Firmware type: UEFI`; the guest reached `archiso login: root (automatic login)` on tty1 with a usable root shell. Guest commands returned `UEFI=YES` (from `/sys/firmware/efi`) and kernel `7.3.11-arch1-2`. |
| VB-003 | **Pass** | Versions above recorded from the builder and live test guest. |

**Network observation:** The live guest obtained `10.0.2.15/24` on `enp0s3` through VirtualBox NAT. This confirms NAT connectivity at the interface level; package-metadata access will be checked with the branded ISO under VB-011.

**Not yet tested**

- Graphical installer choice (Calamares spike) — pending.
- Btrfs + Snapper snapshot and rollback in VirtualBox — pending.
- Orangena-branded ISO, Plasma desktop, SDDM, wallpaper, and installer — Phase 2+.
- The unmodified Archiso live environment is console-only by design; it does not validate the Orangena desktop theme or Plasma.

**Evidence:** Screenshots, builder build log, checksums, and the test VM's `VBox.log` are kept outside Git at `E:\Orangena\TestEvidence\2026-12-27-phase1\`.
