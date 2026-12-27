# Orangena — Local Progress Tracker

> **Tracked progress file.** Updated as milestones are reached; changes to this file are committed and pushed with each progress update.

- **Project:** Orangena
- **Tagline:** Explore. Create. Innovate.
- **Repository:** <https://github.com/Cr7Samiee/Orangena>
- **Current phase:** Phase 1 — Research and VirtualBox build environment
- **Next milestone:** Unmodified Archiso boots in VirtualBox (UEFI)
- **Last updated:** 2026-12-27

## Overall progress

| Phase | Progress | Status |
|---|---|---|
| 0 — Foundation | 5 / 7 | In progress (core done) |
| 1 — Research and VirtualBox environment | 3 / 9 | In progress |
| 2 — First Orangena ISO and installer | 0 / 10 | Not started |
| 3 — Desktop customisation | 0 / 8 | Not started |
| 4 — Original applications | 0 / 12 | Not started |
| 5 — AI integration | 0 / 6 | Not started |
| 6 — ML-powered monitoring | 0 / 6 | Not started |
| 7 — Hardening and expanded testing | 0 / 8 | Not started |
| 8 — Public release | 0 / 6 | Not started |

## Current status at a glance

| Item | Status |
|---|---|
| Architecture documented | Done |
| Git repository initialized and pushed | Done |
| Working name | Orangena (clearance pending) |
| Branding references added | Done — two symbol-only concepts |
| Final vector logo and wordmark | Pending |
| License | Pending |
| VirtualBox `orangena-builder` VM | Running — Arch Linux 7.3.11, SSH ready |
| VirtualBox `orangena-test` VM | Not created |
| Archiso build dependencies | Installed inside builder (archiso 92-1) |
| Arch ISO + cloud image cached | Done — checksums verified |
| First ISO | Building unmodified Archiso releng test image |
| VirtualBox tests run | None |
| UI reference mockups added | Done — desktop overview, file explorer, terminal |

## Locked scope

- **Platform:** x86-64, UEFI first.
- **Validation:** VirtualBox only for now. No physical hardware experiments, no USB boot, no raw disks, no bridged networking, no host boot/firmware changes.
- **Base:** Official Arch Linux packages, Archiso, pacman, Archinstall as reference, KDE Plasma 6.
- **Distribution name:** Orangena.
- **Assistant name:** Orangena AI.
- **Boot mark:** White orbital O on dark charcoal.
- **App/primary mark:** Orange-gradient orbital O.
- **Package prefix:** `orangena-`; repository: `[orangena]`.
- **Release target:** 0.1 technical preview after Phase 2 passes the VirtualBox acceptance gate.

## Host and test environment

- Development workspace: `/home/samiee/OrangePi` (inside WSL2 Ubuntu 26.04.1).
- VirtualBox installed on the Windows host: **7.2.14**.
- Creating builder VM: Arch Linux, 4 vCPU, 6 GB RAM, 50 GB VDI disk, VMSVGA, NAT, SSH key auth (host NAT forward `172.18.112.1:2222` → guest port 22 while running); no shared folders needed yet (output can be fetched via SSH).
- Planned test VM: UEFI enabled, 4 vCPU, 6 GB RAM, 50 GB disk, VMSVGA, 128 MB VRAM, 3D acceleration on, NAT.
- Cached media under `E:\Orangena\Cache`: `Arch-Linux-x86_64-basic-20261215.640028.qcow2` (cloned to `orangena-builder.vdi`), `archlinux-2026.12.01-x86_64.iso` (SHA-256 verified against published `sha256sums.txt`).
- Observed tool versions: VirtualBox 7.2.14; builder kernel 7.3.11-arch1-2; archiso 92-1; systemd 263-1; pacman 7.1.0.r9; base-devel 1-2; grub 2:2.16-1; archiso 92-1.
- Run one VM at a time on the 16 GB host.
- Physical laptop (i7-13700HX, 16 GB RAM, RTX 4060 Laptop, 1 TB NVMe) is **not** part of current testing.

## Phase 0 — Foundation

- [x] Initial architecture report
- [x] Choose working name Orangena
- [x] Record ADRs for Arch base, VirtualBox-first scope, and naming
- [x] Create repository structure and documentation index
- [x] Add symbol logo references to `branding/reference/`
- [ ] Finalize project license
- [ ] Produce final Orangena vector logo and wordmark

## Phase 1 — Research and VirtualBox build environment (NEXT)

- [x] Create `orangena-builder` VM
- [x] Install Arch Linux inside `orangena-builder`
- [x] Verify Archiso build dependencies in the builder VM
- [ ] Build an unmodified Archiso image — started, in progress
- [ ] Create `orangena-test` VM with UEFI
- [ ] Boot unmodified Archiso in `orangena-test` (UEFI)
- [ ] Record exact VirtualBox, Archiso, and guest package versions
- [ ] Decide installer foundation after Calamares spike
- [ ] Demonstrate Btrfs + Snapper snapshot and rollback inside VirtualBox

**Exit gate:** Unmodified Archiso builds in the builder VM, boots in the test VM, and snapshot rollback is demonstrated. No physical hardware touched.

## Phase 2 — First Orangena ISO and installer

- [ ] Create `orangena-keyring`
- [ ] Create `[orangena]` and `[orangena-testing]` repository structure and signing
- [ ] Package branding, Plasma customisation, and base configuration
- [ ] Create custom Archiso profile in `distro/archiso/`
- [ ] Boot branded live environment in VirtualBox
- [ ] Configure installer with shared package list and post-install module
- [ ] Install Orangena to VirtualBox virtual disk
- [ ] Boot installed system after removing ISO
- [ ] Test package update and snapshot rollback
- [ ] Produce signed, checksummed, manifest-backed 0.1 preview media

**Exit gate:** All VirtualBox 0.1 acceptance tests pass. Release is labelled a technical preview.

## VirtualBox acceptance tests (0.1)

| ID | Test | Status |
|---|---|---|
| VB-001 | Build unmodified Archiso | Not run |
| VB-002 | Boot unmodified image in UEFI mode | Not run |
| VB-003 | Record tool and package versions | Not run |
| VB-010 | Boot Orangena live ISO to Plasma | Not run |
| VB-011 | Verify NAT network access | Not run |
| VB-012 | Check desktop at 1080p and 4K | Not run |
| VB-013 | Boot with 3D acceleration disabled (opaque fallback) | Not run |
| VB-020 | Start graphical installer | Not run |
| VB-021 | Install to 50 GB virtual disk | Not run |
| VB-022 | Reboot from virtual disk without ISO | Not run |
| VB-030 | Log in; test theme, widgets, dock | Not run |
| VB-040 | Install package; apply system update | Not run |
| VB-041 | Simulate failed update and roll back | Not run |
| VB-050 | Open assistant with no model | Not run |
| VB-051 | Assistant proposes privileged action; requires confirmation | Not run |
| VB-060 | Restore VirtualBox snapshot and reboot | Not run |

Full test definitions: `tests/virtualbox/README.md`

## Pending decisions

- [ ] Final project license (proposed direction: GPL-3.0-or-later for original code)
- [ ] Trademark and domain clearance for **Orangena**
- [ ] Final vector logo, wordmark, and font license
- [ ] Final colour token values after contrast review
- [ ] Installer choice: Calamares (proposed) vs alternative
- [ ] Confirm Btrfs subvolume layout, bootloader, and snapshot boot tooling
- [ ] Decide first application release after Recovery Center MVP

## Progress log

### 2026-12-27

- Completed architecture research and first technical architecture report.
- Selected **Orangena** as the working distribution name and **Orangena AI** as the assistant name.
- Locked initial target to x86-64 UEFI, validated only in VirtualBox.
- Located four logo concepts in local `Downloads`; chose the white orbital O for the boot screen and the orange-gradient mark for primary branding.
- Initialized the GitHub repository and gave it the documented directory structure.
- Pushed initial commit `76caa8d` — `docs: initialize Orangena repository structure` (37 files).
- Created local progress tracker; switched to tracked/pushed progress updates at user request.
- Downloaded official Arch cloud image (`Arch-Linux-x86_64-basic-20261215.qcow2`, SHA-256 verified) and Arch ISO (`archlinux-2026.12.01-x86_64.iso`, SHA-256 verified) to `E:\Orangena\Cache`.
- Created `orangena-builder` VM (ArchLinux_64, 4 vCPU, 6 GB RAM, VMSVGA, 50 GB VDI cloned from cloud image, NAT, SSH port forward) and booted Arch Linux using an Ed25519 SSH key for admin access.
- Rescued builder with the official Arch ISO: mounted `sda3` + `sda2`/`efi`, finished `pacman -Syu` inside `arch-chroot` (linux 7.3.11-arch1-2, initramfs regenerated), installed Archiso build dependencies, removed the ISO, and booted the fixed builder from its 50 GB VDI with SSH working.
- Added three exploratory UI mockups to `branding/reference/ui/` (desktop overview, file explorer, terminal) with notes that they contain legacy placeholder names and are visual direction only; updated branding, architecture, and README docs.
- Started an unmodified Archiso `releng` build in `orangena-builder` (`mkarchiso -v -w /home/arch/archiso-work -o /home/arch/out /usr/share/archiso/configs/releng`).
- **Next action:** finish the unmodified Archiso build, copy the ISO to `E:\Orangena\ISO`, then create and boot `orangena-test` in UEFI mode.

## Updating this tracker

1. Tick checkboxes as work is completed.
2. Add a dated entry under **Progress log** for decisions, commits, builds, and test results.
3. Update **Last updated** and **Current phase**.
4. Keep this file local; do not remove it from `.gitignore`.
