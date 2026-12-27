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
- The Windows host restarted unexpectedly around 08:25 UTC, powering off the builder mid-build (during `mkinitcpio` live initramfs generation). After verifying the VM booted cleanly with no failed units, cleaned `archiso-work`/`out` and restarted the build from scratch at ~08:30 UTC (packages are cached on the builder, so this run should be faster).
- **Next action:** wait for the restarted unmodified Archiso build to finish, verify/copy the ISO to `E:\Orangena\ISO`, then create and boot `orangena-test` in UEFI mode. If the Windows host restarts again, expect the build to be interrupted and restart it from a clean work directory.

## Handoff / resume notes

Use these notes to continue from another session or model. Before stopping, update this file, commit, and push.

### Environment

- Repo workspace: `/home/samiee/OrangePi` (WSL2 Ubuntu). Remote: `https://github.com/Cr7Samiee/Orangena.git`, branch `main`.
- VirtualBox CLI: `/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe` (version **7.2.14**).
- Media cache: `/mnt/e/Orangena/Cache` (`E:\Orangena\Cache`) — verified `archlinux-2026.12.01-x86_64.iso` and `Arch-Linux-x86_64-basic-20261215.640028.qcow2`.
- Planned ISO output folder: `/mnt/e/Orangena/ISO` (`E:\Orangena\ISO`); VM files live under `/mnt/e/Orangena/VMs`.
- SSH key: `/home/samiee/.ssh/orangena_vm_ed25519`; builder user `arch` (passwordless sudo).
- NAT forward on builder: `172.18.112.1:2222` → guest port 22. The WSL host IP `172.18.112.1` is the bind address; if WSL gets a different IP, update the forward rule while the VM is off (`VBoxManage modifyvm orangena-builder --natpf1 ...`). Host key changes between live ISO and builder, so use `-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null` (or clean `[172.18.112.1]:2222` from a known_hosts file).
- Example: `ssh -i ~/.ssh/orangena_vm_ed25519 -p 2222 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null arch@172.18.112.1`
- Only **one VM running at a time** on the 16 GB host. No physical disks, USB passthrough, bridged networking, or host boot/firmware changes.
- VM state note: on Windows session end VirtualBox saves the running VM (`VMState="saved"`); restart with `VBoxManage startvm <name> --type headless` to resume it.

### `orangena-builder` state

- Name `orangena-builder`; ArchLinux_64; 4 vCPU; 6144 MB RAM; VMSVGA; BIOS; NAT; 50 GB VDI at `E:\Orangena\VMs\orangena-builder\orangena-builder.vdi` (cloned from the 2026-12-15 cloud image).
- Running Arch Linux kernel `7.3.11-arch1-2` (after chroot-completed `pacman -Syu`); installed `archiso 92-1`, `base-devel`, `git`, `grub`, `mtools`, `libisoburn`, `squashfs-tools`, `erofs-utils`, `dosfstools`, `e2fsprogs`, `arch-install-scripts`.
- ISO detached; boot order is disk only.
- **Active build:** `sudo mkarchiso -v -w /home/arch/archiso-work -o /home/arch/out /usr/share/archiso/configs/releng`, log `/home/arch/archiso-build.log`, PID file `/home/arch/archiso-build.pid`. Check with `pgrep -f "[m]karchiso"` and `tail /home/arch/archiso-build.log`; do not treat a non-zero `kill -0` as stopped (root process, non-root check returns EPERM) — use `pgrep`. If the Windows host restarts, the VM powers off and any running build is killed; boot the builder, confirm no failed units, then remove `/home/arch/archiso-work` and `/home/arch/out/*` and relaunch from scratch (downloads are cached on the builder).
- Builder rescue precedent (if the guest hangs or kernel disappears): attach the Arch ISO at SATA port 1, boot from DVD, live ISO autologins root on tty1 and runs sshd on guest port 22; install the key with `echo '<pubkey>' > /root/.ssh/authorized_keys` over the virtual console (`VBoxManage controlvm orangena-builder keyboardputstring ...`, then Enter scancode `1c` and later `9c` as separate calls); mount `sda3` at `/mnt/root`, `sda2` at `/mnt/root/efi`, remove `/mnt/root/var/lib/pacman/db.lck`, then run `arch-chroot /mnt/root pacman -Syu --noconfirm`.
- Lesson learned: guest froze during a live `pacman -Syu` on the cloud image; complete upgrades inside `arch-chroot` from the live ISO instead. Consider taking a VirtualBox snapshot after the build completes.

### Next steps

1. When `mkarchiso` finishes, verify exit status, list `/home/arch/out/` for the ISO and checksum, copy the ISO to `/mnt/e/Orangena/ISO/` (e.g. `scp` over SSH), verify its SHA-256, and record exact versions (VB-001/VB-003).
2. Power off or save `orangena-builder` before starting `orangena-test` (one VM at a time).
3. Create `orangena-test`: `ArchLinux_64`, UEFI firmware, 4 vCPU, 6144 MB RAM, 50 GB VDI, VMSVGA, 128 MB VRAM, 3D acceleration on, NAT, DVD attached to the unmodified Arch ISO. Boot in UEFI mode and confirm a usable live shell/desktop (VB-002).
4. Record results in `tests/virtualbox/README.md` status tables where appropriate, update this tracker, commit, and push after each milestone.
5. After Phase 1: proceed to Phase 2 (branded Archiso profile, signed `[orangena]` repo, installer). Phase 3 is where the Dynamic Island–style **Orangena Island**, floating overview cards, dock, and theme from `branding/reference/ui/` are implemented in QML/Plasma.

## Updating this tracker

1. Tick checkboxes as work is completed.
2. Add a dated entry under **Progress log** for decisions, commits, builds, and test results.
3. Update **Last updated** and **Current phase**.
4. Keep this file tracked and pushed with each progress update; do not re-add it to `.gitignore`.
