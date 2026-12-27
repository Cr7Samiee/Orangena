<div align="center">

# Orangena

**Explore. Create. Innovate.**

An independent, Arch-based Linux distribution for modern x86-64 PCs, built around KDE Plasma, privacy-first AI, intelligent system monitoring, and built-in recovery.

[Status](#project-status) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Branding](docs/branding.md) · [Testing](docs/testing.md) · [Contributing](docs/contributing.md)

</div>

> [!IMPORTANT]
> **Orangena is in pre-alpha planning.** There is no installable Orangena ISO yet. An **unmodified Archiso test ISO** has been built and booted in UEFI mode inside VirtualBox to validate the build pipeline. Future builds are developed and tested **only inside VirtualBox**. No physical hardware, dual-boot setup, or host operating system changes are part of the current scope.

## What is Orangena?

Orangena is a desktop Linux distribution that combines the reliability and package ecosystem of Arch Linux with a distinctive, focused desktop experience:

- **KDE Plasma** as the desktop foundation, shaped with an original orange-on-charcoal glass design.
- **Archiso** for building bootable live and installation media.
- **Pacman and a small signed `[orangena]` repository** for package management.
- **Local-first AI** through the optional Orangena AI assistant.
- **ML-assisted system monitoring** that explains anomalies instead of silently changing the system.
- **Snapshots and a recovery center** designed in from the beginning.
- **No telemetry by default.**

Orangena is not a fork of Arch Linux and is not a new operating system. It is a downstream distribution that consumes Arch's packages and tooling, keeps upstream compatibility wherever possible, and maintains its own branding, configuration, and original applications.

## Project status

| Area | Status |
|---|---|
| Architecture | Drafted in [docs/architecture.md](docs/architecture.md) |
| Repository scaffold | Complete |
| Working name | **Orangena** (trademark and domain clearance pending) |
| Branding | Concept selected; final vector assets pending |
| Archiso live ISO | Unmodified Archiso test ISO built and UEFI-booted in VirtualBox; branded Orangena ISO not started |
| Installer | Not started |
| Desktop theme and widgets | Not started |
| Original applications | Not started |
| VirtualBox validation | Phase 1 in progress — VB-001, VB-002, VB-003 passed |

## Current scope

**In scope for the first technical preview:**

- x86-64 PCs using UEFI firmware
- Building and testing entirely inside VirtualBox on the development host
- A live Plasma desktop and an installer that produces a bootable virtual disk
- A small signed `[orangena]` repository for packages, configuration, and original software
- Package updates and snapshot rollback tests inside the virtual machine

**Explicitly out of scope for now:**

- Physical hardware installation or dual-boot experiments
- Wi-Fi, Bluetooth, audio, or GPU driver certification on real machines
- Secure Boot support
- ARM boards and single-board computers
- Offline installation
- Public release media

See [ADR 0002](docs/decisions/0002-virtualbox-first-validation.md) for the VirtualBox-first decision.

## Brand identity

| Element | Direction |
|---|---|
| Distribution name | **Orangena** |
| AI assistant | **Orangena AI** |
| Tagline | **Explore. Create. Innovate.** |
| Primary colour | Orange |
| Secondary colour | Amber |
| Background | Dark charcoal |
| Interface style | Minimalist orange glassmorphism |
| Symbol | Orbital **O** with a leaf |
| Boot mark | White orbital **O** on dark charcoal |

The selected logo concepts and exploratory desktop, file explorer, and terminal mockups are stored in [`branding/reference/`](branding/reference/) — see the [UI reference notes](branding/reference/ui/README.md). They are design references only; production artwork requires vector masters, transparent exports, and the **Orangena** wordmark, and production interfaces must replace legacy placeholder names with **Orangena**. See [docs/branding.md](docs/branding.md).

## Architecture at a glance

```text
Official Arch repositories ─┐
                            ├─► Signed [orangena] repository ─► Archiso live ISO ─► Installer
Orangena packages/apps ─────┘        branding, config, apps                         │
                                                                                   ▼
                                                                    Installed system on virtual disk
                                                                    Btrfs + optional LUKS2 + Snapper
                                                                                   │
                  KDE Plasma 6 (Wayland) / SDDM / KWin                             │
                       ├── Orangena theme, widgets, dock                           │
                       ├── Original applications (Qt 6 + Kirigami/QML)             │
                       ├── User services (AI, monitoring, privacy, development) ◄──┘
                       └── Small privileged broker ──► polkit ──► pacman / snapper / firewall
```

Key architectural rules:

1. **Upstream first.** Use Archiso, pacman, Archinstall, and KDE Plasma as upstream components. Do not fork a core component unless a maintained patch is justified.
2. **Packages, not ISO overlays.** Everything needed by the installed system is delivered through packages. The Archiso `airootfs` contains only live-media glue.
3. **One privileged broker.** Applications never receive a generic root shell. Privileged actions are named operations guarded by polkit.
4. **Local-first AI.** Models and metrics stay on the machine unless the user explicitly opts in to a cloud provider.
5. **Recovery is a design requirement.** The default filesystem and boot layout must support tested snapshots and rollback.
6. **VirtualBox is the current proving ground.** Nothing is claimed for physical hardware until it is tested there.

Read the full [technical architecture](docs/architecture.md).

## Repository layout

```text
.
├── README.md                  Project overview (this file)
├── docs/                      Architecture, roadmap, branding, decisions
├── distro/                    Archiso profiles, installer, packages, repository, config
├── desktop/                   Plasma theme, SDDM, widgets, and original applications
├── branding/                  Reference concepts and final brand assets
├── scripts/                   Build, signing, repository, and VM automation
└── tests/                     Unit, integration, and VirtualBox acceptance tests
```

| Directory | Purpose |
|---|---|
| [`docs/`](docs/README.md) | Architecture, roadmap, brand guidelines, contributing guide, and architecture decision records |
| [`distro/`](distro/README.md) | Everything needed to build the distribution: Archiso profile, installer configuration, package recipes, repository metadata |
| [`desktop/`](desktop/README.md) | KDE Plasma customisation and the six original applications |
| [`branding/`](branding/README.md) | Approved reference concepts and, later, production logo and wallpaper assets |
| [`scripts/`](scripts/README.md) | Reproducible automation for packages, repositories, ISO builds, and virtual machines |
| [`tests/`](tests/README.md) | Test strategy and the VirtualBox acceptance suite |

### Source layout details

- `distro/archiso/` — custom Archiso profile
- `distro/installer/` — Calamares configuration and shared post-install setup
- `distro/packages/` — Arch package recipes (`PKGBUILD` files)
- `distro/repo/` — repository configuration and signing policy
- `distro/config/` — system configuration files delivered to installed systems
- `desktop/theme/` — Plasma global theme, colour schemes, icons, wallpapers
- `desktop/sddm/` — login screen theme
- `desktop/plasmoids/` — first-party QML widgets and panel layouts
- `desktop/apps/` — one directory per original application

## Planned applications

| Application | Directory | Purpose |
|---|---|---|
| Orangena AI Assistant | `desktop/apps/orangena-assistant/` | Local-first assistant with typed, user-confirmed actions |
| ML System Monitor | `desktop/apps/orangena-monitor/` | Resource monitoring with explainable anomaly detection |
| Smart Application Manager | `desktop/apps/orangena-app-manager/` | Package management with pre-transaction snapshots |
| Developer Environment Manager | `desktop/apps/orangena-devenv/` | User-level, reproducible project environments |
| Privacy Dashboard | `desktop/apps/orangena-privacy/` | Clear view and control of app and system permissions |
| System Recovery Center | `desktop/apps/orangena-recovery/` | Snapshot, rollback, and repair workflows |

The Recovery Center is planned as the first application because it validates the storage, snapshot, and boot architecture.

## Roadmap

| Phase | Focus |
|---|---|
| 0 | Architecture, naming, and repository foundation |
| 1 | Research and VirtualBox build environment |
| 2 | First Orangena ISO and installer — **0.1 technical preview** |
| 3 | Desktop theme, widgets, and accessibility fallback |
| 4 | Original applications, released one at a time |
| 5 | Orangena AI integration |
| 6 | ML-powered system monitoring |
| 7 | Hardening and expanded virtual-machine testing |
| 8 | Public release preparation |

See [docs/roadmap.md](docs/roadmap.md) for the detailed checklist and exit criteria.

## Getting started

Orangena is documentation-first at this stage. To understand or review the project, start with:

1. [Architecture](docs/architecture.md) — how the pieces fit together.
2. [Roadmap](docs/roadmap.md) — what is being built and in what order.
3. [VirtualBox acceptance plan](tests/virtualbox/README.md) — how the first builds will be validated.
4. [Testing record](docs/testing.md) — dated results from the build and test VMs.
5. [Contributing guide](docs/contributing.md) — scope guardrails and workflow.

Build instructions will be added as the Phase 1/2 commands stabilise. The current development host has **VirtualBox 7.2.14** on Windows; `orangena-builder` and `orangena-test` exist and have completed the unmodified Archiso build and UEFI boot.

## Upstream projects

Orangena would not exist without the work of these communities:

- [Arch Linux](https://archlinux.org/), [Archiso](https://gitlab.archlinux.org/archlinux/archiso), and the official Arch packaging projects
- [Pacman](https://gitlab.archlinux.org/pacman/pacman) and libalpm
- [Archinstall](https://github.com/archlinux/archinstall)
- [KDE Plasma](https://kde.org/plasma-desktop/), KDE Frameworks, and Kirigami

Each upstream component remains under its own license and copyright. Refer to the upstream projects for their license texts and source code.

## Name and trademark notice

**Orangena** is currently a working name. Trademark and domain availability have not been confirmed. The name **OrangePi** used in early design files is a historical working name only and is not used as the public product name.

Orangena is an independent project. It is **not affiliated with, sponsored by, or endorsed by** the Arch Linux project, KDE, or Orange Pi. Arch Linux and KDE are trademarks of their respective owners.

## License

The project license has not been finalized. A final license will be chosen and added before the first public release; third-party components and reference artwork remain subject to their own terms.
