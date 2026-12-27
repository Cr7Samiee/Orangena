# Orangena Technical Architecture

- **Status:** Draft for implementation
- **Last updated:** 2026-12-27
- **Scope:** Pre-alpha architecture. No installable image exists yet.

## 1. Purpose

Orangena is an independent, Arch-based Linux distribution for modern x86-64 PCs. It pairs KDE Plasma with an original orange-on-charcoal glass design, original desktop applications, local-first AI, and recovery built on system snapshots.

The project is a **thin downstream distribution**, not a fork of Arch Linux and not a new operating system.

### Goals

- Stay compatible with Arch's packaging, repositories, and tooling.
- Deliver the installed system through packages rather than ISO-only overlays.
- Make recovery and rollback part of the default installation.
- Keep AI, monitoring, and permissions local and transparent by default.
- Validate every early release inside VirtualBox before touching physical hardware.

### Non-goals for the first preview

- ARM or single-board-computer support
- Secure Boot
- Legacy BIOS as a primary target
- Offline installation
- Real-hardware driver certification
- Bundling large AI models by default
- AUR integration in the default application manager

## 2. Upstream foundations

| Component | License | Use in Orangena |
|---|---|---|
| Arch Linux official repositories | Per-package licenses | Base system and third-party software |
| Archiso | GPL-3.0-or-later | Build the live/install ISO from a maintained profile |
| Pacman / libalpm | GPL | Package transactions and local package database |
| Archinstall | GPL-3.0 | Reference workflow and automated installs for tests; do not fork for branding |
| Devtools / makepkg | GPL | Build custom packages in a clean chroot |
| Arch Linux keyring | GPL | Trust for official Arch packages |
| KDE Plasma 6 and Frameworks | GPL / LGPL and other compatible licenses | Desktop environment and application UI toolkit |

Arch's primary development happens on Arch GitLab; the GitHub organization is largely a read-only mirror. Fork only when a patch must be maintained, and prefer sending fixes upstream first.

## 3. System overview

```text
Official Arch repositories ─┐
                            ├─► Signed [orangena] repository ─► Archiso live ISO ─► Installer
Orangena packages/apps ─────┘      branding, config, apps                          │
                                                                                  ▼
                                                                   Installed system on disk
                                                                   Btrfs + optional LUKS2 + Snapper
                                                                                  │
                         KDE Plasma 6 (Wayland) / SDDM / KWin                     │
                              ├── Orangena theme, widgets, dock                   │
                              ├── Original applications (Qt 6 + Kirigami/QML)     │
                              ├── User services (AI, monitor, privacy, dev) ◄─────┘
                              └── Small privileged broker ──► polkit ──► pacman / snapper / firewall
```

### 3.1 Build and package flow

1. Package recipes live in `distro/packages/`.
2. Packages are built in a clean Arch chroot with `makepkg`/Devtools, signed, and added to the `[orangena]` repository.
3. Archiso downloads packages from official repositories and the signed `[orangena]` repository into the live image.
4. ISO builds use a pinned package snapshot so a rebuild does not silently pick up newer packages. The snapshot manifest is archived with the build.
5. Installed systems use the rolling Arch repositories plus `[orangena]`.

### 3.2 Live and installed system must not drift

Files under an Archiso profile's `airootfs/` exist only in the live environment. Any configuration needed by the installed system must be delivered by:

- a package in `[orangena]`,
- an installer configuration module, or
- a first-boot service owned by an Orangena package.

`airootfs/` is reserved for live-boot requirements such as the live user, autologin, and live-only services.

### 3.3 Repository policy

- Official Arch packages are not shadowed without a documented reason.
- Orangena packages use the `orangena-` prefix where practical.
- `[orangena-testing]` is used before promotion to `[orangena]`.
- A pre-transaction snapshot is taken before package changes when the system uses the supported Btrfs layout.
- Custom packages are rebuilt when upstream library transitions affect them.
- The official Arch keyring stays in use; a separate `orangena-keyring` package provides the trust anchor for the project repository.

## 4. Installer and storage

### 4.1 Installer strategy

- **Automated tests:** upstream Archinstall with a versioned JSON configuration. This is fast for validating the package set and install automation.
- **Public graphical installer (proposed):** Calamares with Orangena branding and a shared post-install module. Confirm this choice in the Phase 1/2 spike.
- **Supported path:** one official graphical installer per release. Archinstall remains available for automated testing and advanced use.

Installation requires network access in early releases.

### 4.2 Default storage layout (proposed, to be validated)

| Item | Plan |
|---|---|
| Partition table | GPT |
| Firmware | UEFI |
| EFI system partition | FAT32, mounted at `/efi` or `/boot` as chosen by the installer |
| Root filesystem | Btrfs with subvolumes for root, home, snapshots, logs, and package cache |
| Encryption | Optional LUKS2 |
| Swap | zram by default; optional swap for hibernation |
| Snapshots | Snapper, with a pre-transaction snapshot before package operations |
| Boot | GRUB with snapshot boot entries (via grub-btrfs or equivalent) |

A root rollback does not restore `/home` by default. The Recovery Center must explain this clearly. Snapshots are not backups and do not protect against disk failure.

## 5. Desktop

- KDE Plasma 6 on Wayland as the default session; SDDM as the display manager.
- The interface is implemented as a theme, configuration, QML extensions, and native Plasmoids, not a patched Plasma codebase.
- A shared design-token library defines colour, spacing, radius, blur, and typography for widgets and applications.
- Glass effects use KWin blur and translucent QML surfaces. An opaque high-contrast fallback is required whenever effects are disabled or unavailable.

### 5.1 Desktop feature mapping

| Feature | Planned implementation |
|---|---|
| Orange glass theme | Plasma global theme, colour scheme, decorations, icons, wallpapers |
| Floating widgets | First-party QML Plasmoids using shared design tokens |
| Top status / quick-settings pill | First-party QML panel widget with compact AI, media, network, and battery status; production label must be Orangena |
| Overview dashboard | First-party QML cards for weather, calendar, notes, reminders, recent files, and media; local data only |
| Minimal dock | Floating Plasma panel layout; avoid a separate dock if Plasma's panel can meet the design |
| Smart calendar | Local calendar/events view, optional CalDAV through existing KDE facilities |
| Weather | Configurable weather provider with local caching |
| Notes and reminders | Local storage with export; no cloud account required |
| File explorer | Dolphin/Kirigami configured with the Orangena palette, Places sidebar, and grid/list views; no core fork |
| Terminal | Konsole with an Orangena colour scheme/profile and compact session header; no core fork |
| Media controls | MPRIS integration |
| AI assistant | `desktop/apps/orangena-assistant/` |
| System monitor | `desktop/apps/orangena-monitor/` |

Visual direction for the top pill, overview cards, dock, file explorer, and terminal is captured in [`branding/reference/ui/`](../branding/reference/ui/README.md). Those mockups use legacy placeholder labels and must be adapted to **Orangena** naming, real system data, and the opaque fallback.

## 6. Original applications

All applications use Qt 6, Kirigami/QML, and the shared Orangena design system. Each remains a separate package and process.

| Application | Runtime | Responsibility and boundaries |
|---|---|---|
| Orangena AI Assistant | QML + Python orchestration + optional Ollama | Local-first chat and typed tools. Never exposes a raw shell. Destructive actions require explicit user confirmation and a polkit check where privileged |
| ML System Monitor | QML + Rust collector/inference; Python/scikit-learn for offline training | Read-only metrics collection with bounded storage. Detects anomalies and explains contributing signals; never kills processes automatically |
| Smart Application Manager | QML + package helper | Plans and applies package operations through pacman; optional Flatpak. No AUR by default. One component owns transaction serialization; snapshot before changes |
| Developer Environment Manager | QML + service | User-level project environments using containers and per-user toolchains. Does not modify system Python or require root for normal use |
| Privacy Dashboard | QML + isolated service | Displays and changes Flatpak permissions, firewall rules, and portal-related settings through existing APIs. No invented privacy score |
| System Recovery Center | QML + small privileged helper | Snapshot, rollback, package repair, and boot-health workflows. States when live-media repair is still required |

## 7. Security and privilege model

- **No generic privileged command interface.** The privileged broker exposes named operations with polkit actions and audit logging.
- **Least privilege.** User-facing services run as the user. Root helpers do only the specific task they own.
- **AI is untrusted output.** Text from models, web content, weather data, and files is untrusted input. Tool calls are validated against typed schemas and authorized by the user, not by the model.
- **No telemetry.** Orangena sends no usage data by default. Any future diagnostics or cloud feature must be opt-in and explained in plain language.
- **Signed packages and media.** Project packages and release media are signed. Keys are kept out of the repository.
- **Threat model focus:** prompt injection through model output, malicious package content, compromised update channels, local privilege escalation through the helper, and unsafe update/rollback behaviour.
- **Secure Boot:** not supported in the first preview. No documentation may imply otherwise.

## 8. Validation strategy

### Current target: VirtualBox

All Phase 1 and Phase 2 work is developed and validated inside VirtualBox on the Windows host. The host operating system and physical disks are not modified.

Two virtual machines are planned and should run one at a time on the 16 GB host:

| VM | Purpose | Baseline |
|---|---|---|
| `orangena-builder` | Arch build environment, package builds, ISO builds | 4 vCPU, 6 GB RAM, 50 GB disk, NAT, shared output folder |
| `orangena-test` | Live boot, installation, and acceptance tests | UEFI, 4 vCPU, 6 GB RAM, 50 GB disk, VMSVGA 128 MB VRAM, 3D acceleration on, NAT |

The detailed acceptance cases live in [`tests/virtualbox/README.md`](../tests/virtualbox/README.md).

VirtualBox cannot validate real GPU acceleration, Wi-Fi/Bluetooth drivers, Secure Boot, or local AI performance. Those remain unclaimed until a later hardware-validation phase is approved.

## 9. Repository mapping

| Path | Contents |
|---|---|
| `docs/` | Architecture, roadmap, branding, contributing, ADRs |
| `distro/archiso/` | Archiso profile |
| `distro/installer/` | Installer configuration and shared post-install module |
| `distro/packages/` | Package recipes for branding, configuration, and apps |
| `distro/repo/` | Repository configuration and signing policy |
| `distro/config/` | System configuration delivered to installed systems |
| `desktop/theme/` | Plasma global theme and visual assets |
| `desktop/sddm/` | Login screen theme |
| `desktop/plasmoids/` | First-party QML widgets and panel layouts |
| `desktop/apps/` | One directory per original application |
| `branding/` | Reference concepts and final brand assets |
| `scripts/` | Build, signing, repository, and VM automation |
| `tests/` | Unit, integration, and VirtualBox acceptance tests |

## 10. Risks and open questions

| Risk or question | Current response |
|---|---|
| Name conflict or trademark issue | Use Orangena as a working name; complete clearance before public release |
| Rolling updates break custom packages | Build in clean chroots, test in `[orangena-testing]`, rebuild on library transitions, run update simulations in VirtualBox |
| VirtualBox graphics are weak for glass effects | Keep an opaque/software-rendering fallback; do not tune the design only for VirtualBox |
| Calamares vs. another installer | Validate in a Phase 1/2 spike; ship only one supported graphical installer |
| Snapshot boot depends on GRUB/Btrfs tooling | Prove snapshot creation and rollback in VirtualBox before promising Recovery Center features |
| AI safety and privacy | Typed tools, explicit confirmation, local default, redacted prompts, audit log |
| Project scope is large | Release the distribution first, then applications one at a time; 1.0 does not need every planned application |

## 11. References

- Arch Linux: <https://archlinux.org/>
- Archiso documentation: <https://wiki.archlinux.org/title/Archiso>
- Archinstall: <https://github.com/archlinux/archinstall>
- Arch Linux trademark policy: <https://terms.archlinux.org/docs/trademark-policy/>
- KDE Plasma: <https://kde.org/plasma-desktop/>
- Ollama: <https://ollama.com/>
