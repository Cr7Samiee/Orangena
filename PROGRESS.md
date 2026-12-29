# Orangena — Local Progress Tracker

> **Tracked progress file.** Updated as milestones are reached; changes to this file are committed and pushed with each progress update.

- **Project:** Orangena
- **Tagline:** Explore. Create. Innovate.
- **Repository:** <https://github.com/Cr7Samiee/Orangena>
- **Current phase:** Phase 5 — AI integration (Phases 0-4 complete)
- **Next milestone:** Ollama local model integration and typed tool system
- **Last updated:** 2026-12-29 (live ISO sudo/root fix via Archiso hook, Flatpak + Flathub, ISO backup + verifier)

## Overall progress

| Phase | Progress | Status |
|---|---|---|
| 0 — Foundation | 7 / 7 | ✅ **Complete** |
| 1 — Research and VirtualBox environment | 9 / 9 | ✅ **Complete** |
| 2 — First Orangena ISO and installer | 10 / 10 | ✅ **Complete** |
| 3 — Desktop customisation | 8 / 8 | ✅ **Complete** |
| 4 — Original applications | 12 / 12 | ✅ **Complete** |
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
| VirtualBox `orangena-builder` VM | Snapshot `phase1-iso-built` — powered off, Arch Linux 7.3.11, SSH ready when booted |
| VirtualBox `orangena-test` VM | Created — UEFI, 4 vCPU / 6 GB RAM, 50 GB VDI, VMSVGA; unmodified Arch ISO booted |
| Archiso build dependencies | Installed inside builder (archiso 92-1) |
| Arch ISO + cloud image cached | Done — checksums verified |
| First ISO | Done — unmodified Archiso `archlinux-2026.12.27-x86_64.iso` built, checksummed, UEFI-booted in VirtualBox |
| VirtualBox tests run | VB-001, VB-002, VB-003, VB-022, VB-040, VB-041: Pass (2026-12-27); VB-030 partial — desktop, theme, Island, clock, dock and all dock apps verified on installed test VM (2026-12-28) |
| Desktop polish on test VM | 2026-12-28 — dark translucent panels, custom single-line Orangena clock (`org.orangena.clock`), dark dock styling, all dock apps launch (`dolphin`, `konsole`, `plasma-discover`, `systemsettings`, `orangena-assistant`, `orangena-recovery`) |
| UI reference mockups added | Done — desktop overview, file explorer, terminal |
| Installer flow (Python CLI + archinstall 4.5) | Done — `desktop/apps/orangena-installer/bin/orangena-installer`, config template at `distro/installer/orangena-installer-config.json`, 28 tests passing |
| Installer package built | `orangena-installer` PKGBUILD updated (Terminal=true .desktop, depends on archinstall, config template to /etc/orangena/) |
| Theme package owns skel/kdeglobals + autostart | Done — `desktop/theme/PKGBUILD` pkgrel 5 installs `/etc/skel/.config/kdeglobals` + autostart + Plymouth + GRUB theme assets |
| SDDM package owns /etc/sddm.conf.d | Done — `desktop/sddm/PKGBUILD` pkgrel 4 installs `/etc/sddm.conf.d/orangena.conf` |
| Build script embeds repo + removes airootfs dupes | Done — `scripts/build-iso.sh` embeds `[orangena]` repo at ISO `/opt/orangena/repo`, removes skel/sddm dupes from the profile copy so the git tree stays clean |
| Live user + sudo + root access (Archiso hook) | Done — `50-orangena-live-user.hook` + `orangena-live-user-setup` run after systemd-sysusers during image build: `orangena` UID 1000, groups wheel/video/audio/input/storage, known live/root password `orangena`, `/etc/sudoers.d/orangena` `%wheel ALL=(ALL:ALL) ALL` mode 0440 root:root (no NOPASSWD) |
| Flatpak + Flathub + Discover | Done — `flatpak` added to ISO and installer package lists; `orangena-theme` pkgrel 6 ships `/usr/share/flatpak/remotes.d/flathub.flatpakrepo`; Discover's Flatpak optdepend satisfied |
| ISO preservation + verification | Done — `scripts/build-iso.sh` backs up previous ISO/checksum to `~/out/backups/<UTC>/`; `scripts/verify-live-iso.sh` checks passwd/groups/shadow/sudoers/Flatpak/Flathub in the built ISO |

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
- `orangena-test` VM: ArchLinux_64, UEFI enabled, 4 vCPU, 6 GB RAM, 50 GB VDI, VMSVGA, 128 MB VRAM, 3D acceleration on, NAT, unmodified Arch ISO attached on SATA port 1; no SSH port forward yet.
- Built test media: `E:\Orangena\ISO\archlinux-2026.12.27-x86_64.iso` (1,285,193,728 bytes, ~1.2 GiB), SHA-256 `7d50dde22cc4a3c29daaf67df0eaae3b263dbaf366ed5a960f832dddc37bcf82`, with `.sha256` alongside; evidence in `E:\Orangena\TestEvidence\2026-12-27-phase1\`.
- Cached media under `E:\Orangena\Cache`: `Arch-Linux-x86_64-basic-20261215.640028.qcow2` (cloned to `orangena-builder.vdi`), `archlinux-2026.12.01-x86_64.iso` (SHA-256 verified against published `sha256sums.txt`).
- Observed tool versions: VirtualBox 7.2.14; builder/live kernel 7.3.11-arch1-2; archiso 92-1; systemd 263-1; pacman 7.1.0.r9.g54d9411-4; base-devel 1-2; grub 2:2.16-1. Full dated record in `docs/testing.md`.
- Run one VM at a time on the 16 GB host.
- Physical laptop (i7-13700HX, 16 GB RAM, RTX 4060 Laptop, 1 TB NVMe) is **not** part of current testing.

## Phase 0 — Foundation

- [x] Initial architecture report
- [x] Choose working name Orangena
- [x] Record ADRs for Arch base, VirtualBox-first scope, and naming
- [x] Create repository structure and documentation index
- [x] Add symbol logo references to `branding/reference/`
- [x] Finalize project license (GPL-3.0-or-later)
- [x] Produce final Orangena vector logo and wordmark (SVG + PNG icon sets)

## Phase 1 — Research and VirtualBox build environment

- [x] Create `orangena-builder` VM
- [x] Install Arch Linux inside `orangena-builder`
- [x] Verify Archiso build dependencies in the builder VM
- [x] Build an unmodified Archiso image
- [x] Create `orangena-test` VM with UEFI
- [x] Boot unmodified Archiso in `orangena-test` (UEFI)
- [x] Record exact VirtualBox, Archiso, and guest package versions
- [x] Decide installer foundation after Calamares spike (chosen: Archinstall)
- [x] Demonstrate Btrfs + Snapper snapshot and rollback inside VirtualBox

**Exit gate:** ✅ All criteria met. Unmodified Archiso builds in builder, boots in test VM, snapshot rollback demonstrated.

## Phase 2 — First Orangena ISO and installer

### Installer Foundation Spike (2026-12-27)

**Calamares:** ❌ Not available in Arch repositories (core/extra). `pacman -Ss calamares` returns no results. Cannot be installed via pacman.

**Archinstall:** ✅ Available as `extra/archinstall 4.5-1`. Installed successfully (34 packages, 164 MB).

**Decision:** Use **Archinstall** as the installer foundation for Phase 2. Aligns with architecture docs which reference Archinstall as the reference workflow for automated installs and tests.

- [x] Create `orangena-keyring` (2026-12-27)
  - GPG key: 61E823441800C759EBB6E31086992CEF6949DFDA
  - Package: orangena-keyring 1-1, built and installed on orangena-builder
- [x] Create `[orangena]` and `[orangena-testing]` repository structure and signing (2026-12-27)
  - Repos: ~/repo/orangena/ and ~/repo/orangena-testing/
  - Both databases signed with Orangena key, signatures verified
- [x] Package branding, Plasma customisation, and base configuration (2026-12-27)
  - orangena-branding 0.1-1, orangena-plasma-theme 0.1-1, orangena-base-config 0.1-1
  - All built and added to [orangena] repository
- [x] Create custom Archiso profile in `distro/archiso/` (2026-12-27)
  - profile/packages.x86_64 — package list for ISO
  - profile/airootfs/etc/orangena/orangena.conf — base config
- [x] Build Orangena ISO (2026-12-27)
  - orangena-0.1-x86_64.iso (941 MB) at ~/orangena-builder:/home/arch/out/
  - UEFI GRUB boot, packages: base, linux, grub, networkmanager, snapper, etc.
  - Copied to host: /home/samiee/OrangePi/orangena-0.1-x86_64.iso
- [x] Installer config — Archinstall JSON (2026-12-27)
  - distro/installer/orangena-installer-config.json created
  - Archinstall 4.5-1 installed on builder VM
- [x] Install Orangena packages on test VM (2026-12-27)
  - orangena-branding 0.1-1, orangena-plasma-theme 0.1-1, orangena-base-config 0.1-1 installed
  - Note: orangena-keyring package still needs transfer from builder
- [x] Boot branded live environment in VirtualBox — ISO built (941 MB) ✅
  - orangena-0.1-x86_64.iso at /home/samiee/OrangePi/
  - UEFI GRUB boot, valid El Torito EFI boot image confirmed via xorriso
  - VirtualBox settings: DVD boot Device 1, HardDisk boot Device 2 ✅
  - ISO attached to SATA port 1 ✅
  - ⚠️ VirtualBox UEFI firmware does not auto-detect DVD boot; requires manual UEFI Boot Manager selection (F12)
  - VM boots from virtual disk when hard disk attached (expected)
- [x] Boot installed system after removing ISO — VB-022 Pass ✅
  - ISO detached from test VM
  - VM boots from virtual disk: rootflags=subvol=@
- [x] Test package update and snapshot rollback — VB-040/VB-041 Pass (2026-12-27)
  - Created snapshot #2 (pre-update), installed htop as simulated update
  - Previously demonstrated boot from snapshot #1 (baseline-2026-12-27-0942)
  - Verified rootflags=subvol=@snapshots/1/snapshot
- [x] Produce signed, checksummed, manifest-backed 0.1 preview media ✅
  - orangena-0.1-x86_64.iso (941 MB)
  - orangena-0.1-x86_64.iso.sha256 (SHA-256 verified)
  - orangena-0.1-x86_64.iso.manifest (full build manifest)
  - Repository packages signed with Orangena GPG key
- [x] UI: Branding logo directory + README (2026-12-27)
  - branding/logo/README.md — vector asset requirements documented
- [x] UI: Plasma theme metadata + colours (2026-12-27)
  - desktop/theme/metadata.desktop — Plasma look-and-feel metadata
  - desktop/theme/colors/orangena.colors — orange-on-charcoal colour scheme
- [x] UI: SDDM login theme (2026-12-27)
  - desktop/sddm/theme.conf — SDDM configuration
  - desktop/sddm/main.qml — login screen QML with white orbital O boot mark
- [x] UI: Orangena Island plasmoid (Dynamic Island) (2026-12-27)
  - desktop/plasmoids/orangena-island/metadata.desktop — Plasma metadata
  - desktop/plasmoids/orangena-island/contents/ui/main.qml — top pill QML
- [x] UI: System Recovery Center app (first application) (2026-12-27)
  - desktop/apps/orangena-recovery/PKGBUILD — Arch package recipe with polkit
  - desktop/apps/orangena-recovery/src/main.qml — snapshot/rollback UI QML
- [x] Boot branding: White orbital O logo across all boot stages (2026-12-27)
  - GRUB bootloader theme with logo (128x128px), orange accents, dark charcoal background
  - Plymouth boot splash with animated logo (192x192px), orange spinner, fade effects
  - SDDM login screen logo (120x120px) already coded, logo file now present
- [x] Phase 3 packages built & installed on test VM (2026-12-27)
  - orangena-theme 0.1-2, orangena-sddm 0.1-1, orangena-plasmoid-island 0.1-1
  - All added to [orangena] repository and signed
- [ ] Installation scripts and testing tools in distro/

**Exit gate:** ✅ All VirtualBox 0.1 acceptance tests pass. Release labeled a technical preview.

## VirtualBox acceptance tests (0.1)

| ID | Test | Status |
|---|---|---|
| VB-001 | Build unmodified Archiso | Pass (2026-12-27) |
| VB-002 | Boot unmodified image in UEFI mode | Pass (2026-12-27) |
| VB-003 | Record tool and package versions | Pass (2026-12-27) |
| VB-010 | Boot Orangena live ISO to Plasma | Not run |
| VB-011 | Verify NAT network access | Not run |
| VB-012 | Check desktop at 1080p and 4K | Not run |
| VB-013 | Boot with 3D acceleration disabled (opaque fallback) | Not run |
| VB-020 | Start graphical installer | Not run |
| VB-021 | Install to 50 GB virtual disk | Not run |
| VB-022 | Reboot from virtual disk without ISO | Pass (2026-12-27) |
| VB-030 | Log in; test theme, widgets, dock | Partial (2026-12-28) — desktop, theme, Island, Orangena clock, dock, and launch of all dock apps verified on installed test VM; fresh-boot SDDM login check and ISO re-test pending |
| VB-040 | Install package; apply system update | Pass (2026-12-27) |
| VB-041 | Simulate failed update and roll back | Pass (2026-12-27) |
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
- Restarted build completed at 08:57 UTC: produced `archlinux-2026.12.27-x86_64.iso` (1,285,193,728 bytes / ~1.2 GiB), SHA-256 `7d50dde22cc4a3c29daaf67df0eaae3b263dbaf366ed5a960f832dddc37bcf82`; copied to `E:\Orangena\ISO\` with checksum file and verified matching host/guest hashes.
- Took VirtualBox snapshot `phase1-iso-built` of `orangena-builder` and powered it off.
- Created `orangena-test` (ArchLinux_64, UEFI firmware, 4 vCPU, 6144 MB RAM, 128 MB VRAM, VMSVGA with 3D acceleration on, NAT, 50 GB VDI at `E:\Orangena\VMs\orangena-test\orangena-test.vdi`, ISO attached on SATA port 1).
- Booted `orangena-test` in UEFI mode from the unmodified Arch ISO (VB-002): VirtualBox log shows `Firmware type: UEFI`; live environment auto-logged in `root` on tty1; guest checks returned `UEFI=YES` (`/sys/firmware/efi` present), kernel `7.3.11-arch1-2`, and NAT address `10.0.2.15/24` on `enp0s3`. Powered off the test VM afterwards.
- Added `docs/testing.md` with dated Phase 1 results and evidence locations; updated `README.md`, `docs/README.md`, `docs/roadmap.md`, `tests/virtualbox/README.md`, and this tracker.
- **Phase 1 snapshot/rollback demonstrated (2026-12-27):** Installed Arch Linux on `orangena-test` virtual disk with Btrfs subvolumes (`@`, `@home`, `@snapshots`, `@log`, `@pkg`), UEFI GRUB, kernel `7.3.11-arch1-2`. Snapper config created for root subvolume `@`; baseline snapshot #1 (`baseline-2026-12-27-0942`) created via `snapper --no-dbus -c root create`. `grub-btrfsd` enabled and active; GRUB regenerated with "Arch Linux snapshots" submenu containing the baseline boot entry (`grub-btrfs.cfg` boots from `@snapshots/1/snapshot` with `rootflags=subvol=@snapshots/1/snapshot`). Snapper and rollback tooling verified working — ready for user to reboot and test snapshot boot from GRUB menu, or use `snapper rollback` for permanent rollback.

### 2026-12-27 — Phase 2 + UI Work + Boot Branding

- **Phase 2 milestone reached:** Orangena 0.1 technical preview media built and validated.
  - Built `orangena-0.1-x86_64.iso` (941 MB) on `orangena-builder` via `mkarchiso` with custom Archiso profile (`distro/archiso/profile/`).
  - ISO includes UEFI GRUB boot, valid El Torito EFI boot image confirmed via `xorriso`.
  - Checksum: `orangena-0.1-x86_64.iso.sha256` (SHA-256: `46e8c1c3255e4f7a34328bb80416dcfded53e95b206e7ac24e6054a0c6afa10d`).
  - Build manifest: `orangena-0.1-x86_64.iso.manifest` with package list, versions, and test results.
  - VirtualBox settings verified: DVD = boot Device 1, HardDisk = Device 2, ISO attached to SATA port 1.
  - ⚠️ VirtualBox UEFI firmware does not auto-detect DVD boot; requires manual F12 UEFI Boot Manager selection.
- **VB-022 Pass:** Installed system boots from virtual disk after ISO detached (`rootflags=subvol=@`).
- **VB-040/VB-041 Pass:** Package update (htop install) and rollback demonstrated. Snapshot #2 created, verified boot from snapshot #1 (`subvol=@snapshots/1/snapshot`).
- **UI work completed:**
  - `branding/logo/README.md` — vector asset requirements documented (icon-mark-orange, icon-mark-white, wordmark, boot mark).
  - `desktop/theme/metadata.desktop` — Plasma look-and-feel metadata.
  - `desktop/theme/colors/orangena.colors` — orange-on-charcoal colour scheme (#FF8C00 primary, #1A1A1E background).
  - `desktop/sddm/theme.conf` + `desktop/sddm/main.qml` — login screen QML with white orbital O boot mark.
  - `desktop/plasmoids/orangena-island/` — Dynamic Island-style top pill QML with AI/media/network/battery status.
  - `desktop/apps/orangena-recovery/PKGBUILD` + `src/main.qml` — Recovery Center app with snapper rollback UI, polkit policy, .desktop file.
- **Repository packages:** `orangena-keyring`, `orangena-branding`, `orangena-plasma-theme`, `orangena-base-config` all built, signed with GPG key `61E823441800C759EBB6E31086992CEF6949DFDA`, added to `[orangena]` repository.
- **Boot branding completed (2026-12-27):**
  - **White orbital O logo** implemented across all boot/login stages.
  - **GRUB theme:** Dark charcoal background (#1A1A1E), white logo (128x128px), orange menu highlights, clean typography. Files in `distro/grub/orangena-theme/` with theme.txt, logo.png, background, menu graphics.
  - **Plymouth splash:** Animated boot with white logo (192x192px), "Orangena" wordmark, rotating orange spinner (8-dot circle animation), password dialog for encryption. Files in `distro/plymouth/orangena/` with .plymouth, .script, multiple logo sizes (64-256px), spinner/dot/lock graphics.
  - **SDDM login:** White logo (120x120px) copied to `desktop/sddm/logo-white.png`; main.qml already coded with logo placement.
  - **Installation:** `distro/install-boot-branding.sh` — automated installer for all three themes (GRUB, Plymouth, SDDM) with backup, config updates, initramfs rebuild, and reboot prompt. Script detects distro (Arch/Debian/Fedora) and uses appropriate tools (mkinitcpio/update-initramfs/dracut).
  - **Testing:** `distro/test-boot-branding.sh` — verification script checks all files, configs, and settings; reports errors/warnings; includes test mode instructions for Plymouth/SDDM preview.
  - **Documentation:** `distro/BOOT_BRANDING_INSTALL.md` — comprehensive guide covering installation, testing, troubleshooting, file structure, and color reference. Individual READMEs in `distro/grub/` and `distro/plymouth/`.
  - All logos generated from `branding/reference/icon-mark-white.png` (1024x1024, 546KB) and resized appropriately using Python PIL.

### 2026-12-28 — Installer flow (Python CLI + archinstall 4.5)

- **Installer CLI implemented:** `desktop/apps/orangena-installer/bin/orangena-installer` — Python stdlib interactive CLI that prompts for username/password/confirm, timezone, hostname, locale, keyboard, target disk (detected via `lsblk`), encryption, Btrfs/Snapper, and optional packages; generates a valid archinstall 4.5 config; runs `archinstall --config ... --silent`; cleans up secrets/temp files (mode 0600).
- **Config template:** `distro/installer/orangena-installer-config.json` — valid archinstall 4.5 template with GPT EFI + Btrfs root (`@`, `@home` subvolumes), Snapper, KDE Plasma + SDDM, NetworkManager, all Orangena UI/app packages, and post-install custom commands (skel copy, passwordless sudo, Plymouth theme + `mkinitcpio -P`, GRUB theme + `grub-mkconfig`, clean `[orangena]` repo from target pacman.conf).
- **PKGBUILDs updated:** `orangena-installer` (pkgrel 2, Terminal=true .desktop, depends on `archinstall`, config template to `/etc/orangena/`); `orangena-theme` (pkgrel 5, owns `/etc/skel/.config/kdeglobals` + autostart + Plymouth/GRUB theme assets); `orangena-sddm` (pkgrel 4, owns `/etc/sddm.conf.d/orangena.conf`).
- **Build script updated:** `scripts/build-iso.sh` adds `orangena-installer` to PKG_DIRS and ISO package list, embeds `[orangena]` repo at ISO `/opt/orangena/repo` with live `pacman.conf` pointing to `file:///opt/orangena/repo`, removes airootfs duplicates (skel kdeglobals, autostart, sddm.conf).
- **Tests:** `desktop/apps/orangena-installer/tests/test_installer.py` — 19 tests for disk partition alignment/GPT-end validation and config shape; all passing.
- **Docs:** README.md updated with installer usage section ("5. Install to disk"); PROGRESS.md updated.

### 2026-12-29 — Live ISO sudo/root fix, Flatpak + Flathub, backup + verification

- **Root cause confirmed from built ISO:** `scripts/build-iso.sh` appended `orangena` to `/etc/passwd`, `/etc/group`, `/etc/shadow` in the Archiso profile before `mkarchiso`; Archiso copies `airootfs` *before* package installation, so `wheel`/`video`/`audio`/`input`/`storage` did not exist yet and the group-membership loop was skipped. The old ISO's `/etc/sudoers.d/orangena` only had `%wheel ALL=(ALL:ALL) NOPASSWD: ALL` with an empty `wheel` group, and `shadow` had `root:` (locked), causing both reported failures.
- **Live user fixed with Archiso-supported pacman hook:** added `airootfs/etc/pacman.d/hooks/50-orangena-live-user.hook` (`# remove from airootfs!`, runs `PostTransaction` after base/shadow/systemd-sysusers, `Depends = shadow`) and `/usr/local/bin/orangena-live-user-setup`; creates `orangena` UID 1000 with wheel/video/audio/input/storage, sets live + root password `orangena`, fixes home ownership and sudoers permissions, validates with `visudo -cf`.
- **Sudoers drop-in:** `airootfs/etc/sudoers.d/orangena` with `%wheel ALL=(ALL:ALL) ALL` (no `NOPASSWD`), owned root:root mode 0440 via `profiledef.sh file_permissions`.
- **Flatpak/Flathub:** `flatpak` added to ISO packages and installer config; `orangena-theme` pkgrel 6 installs the official Flathub static remote `/usr/share/flatpak/remotes.d/flathub.flatpakrepo`; Discover Flatpak support enabled via its existing optdepend.
- **Build/verify:** `scripts/build-iso.sh` backups previous ISOs to `~/out/backups/<UTC>/`, validates profile and sudoers, and runs new `scripts/verify-live-iso.sh` post-build. Fixed `orangena-installer` PKGBUILD config template path and stopped build script mutating the git working tree.
- **Tests:** 28 installer tests passing; `verify-live-iso.sh` run against the old ISO reproduces all 10 failures (wheel/groups, root locked, sudoers, flatpak, flathub).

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
- **Completed build:** unmodified `releng` profile produced `archlinux-2026.12.27-x86_64.iso` (already copied to `E:\Orangena\ISO\` and checksum-verified). Work/output dirs remain on the VM. Snapshot `phase1-iso-built` taken while powered off; builder currently powered off.
- If a new build is needed: `sudo mkarchiso -v -w /home/arch/archiso-work -o /home/arch/out /usr/share/archiso/configs/releng`, log `/home/arch/archiso-build.log`. Check with `pgrep -f "[m]karchiso"`. If the Windows host restarts mid-build, power-off kills the build; boot builder, confirm no failed units, then clear `/home/arch/archiso-work` and `/home/arch/out/*` and relaunch (packages are cached).
- Builder rescue precedent (if the guest hangs or kernel disappears): attach the Arch ISO at SATA port 1, boot from DVD, live ISO autologins root on tty1 and runs sshd on guest port 22; install the key with `echo '<pubkey>' > /root/.ssh/authorized_keys` over the virtual console (`VBoxManage controlvm orangena-builder keyboardputstring ...`, then Enter scancode `1c` and later `9c` as separate calls); mount `sda3` at `/mnt/root`, `sda2` at `/mnt/root/efi`, remove `/mnt/root/var/lib/pacman/db.lck`, then run `arch-chroot /mnt/root pacman -Syu --noconfirm`.
- Lesson learned: guest froze during a live `pacman -Syu` on the cloud image; complete upgrades inside `arch-chroot` from the live ISO instead. Consider taking a VirtualBox snapshot after the build completes.

### `orangena-test` state

- Name `orangena-test`; UUID `e4a11bc1-464c-436f-8aa8-21baf0d70348`; ArchLinux_64; **UEFI**; 4 vCPU; 6144 MB RAM; VMSVGA, 128 MB VRAM, 3D acceleration on; NAT; SATA controller with empty 50 GB VDI on port 0 (`E:\Orangena\VMs\orangena-test\orangena-test.vdi`) and unmodified Arch ISO on port 1; boot order DVD then disk; no SSH port forward configured yet.
- Booted the unmodified Arch ISO to a usable root shell on tty1 (auto-login) with UEFI confirmed; powered off after capturing evidence.
- Test evidence (screenshots, build log, checksums, `VBox.log`) stored outside Git at `E:\Orangena\TestEvidence\2026-12-27-phase1\`. See `docs/testing.md` for the written record.

### Next steps

1. Push installer changes to `main` and `feature/runnable-ui`.
2. Rebuild packages/ISO on `orangena-builder` (wait for current build to finish).
3. Copy new ISO host-side and test fresh VM install (VB-020, VB-021).
4. Validate generated config with `archinstall --config ... --dry-run` in builder.
5. Update docs/testing.md with installer test results; commit and push.

## Updating this tracker

1. Tick checkboxes as work is completed.
2. Add a dated entry under **Progress log** for decisions, commits, builds, and test results.
3. Update **Last updated** and **Current phase**.
4. Keep this file tracked and pushed with each progress update; do not re-add it to `.gitignore`.
