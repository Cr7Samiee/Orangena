<div align="center">

# Orangena

**Explore. Create. Innovate.**

An independent, Arch-based Linux distribution for modern x86-64 PCs, built around KDE Plasma, privacy-first AI, intelligent system monitoring, and built-in recovery.

[Status](#project-status) · [Architecture](docs/architecture.md) · [Roadmap](docs/roadmap.md) · [Branding](docs/branding.md) · [Testing](docs/testing.md) · [Contributing](docs/contributing.md)

</div>

> [!IMPORTANT]
> **Orangena is in pre-alpha.** A branded **0.1 preview ISO** can be built locally with `scripts/build-iso.sh` and is tested in UEFI mode inside VirtualBox. The desktop, theme, icons, launcher, Island, clock, and dock are included and applied automatically on first login. Future builds are developed and tested **only inside VirtualBox**. No physical hardware, dual-boot setup, or host operating system changes are part of the current scope.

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
| Archiso live ISO | Branded Orangena 0.1 preview ISO builds and boots in UEFI VirtualBox |
| Installer | Archinstall flow used on the live ISO in VirtualBox |
| Desktop theme and widgets | Implemented — Orangena theme, icon theme, SDDM, Island, clock, centered dock, launcher Start button |
| Original applications | Orangena Launcher, AI Assistant, and Recovery Center (preview) |
| VirtualBox validation | Phase 1–3 preview validation in progress |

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

### 1. Build the ISO

ISOs are built inside the Arch-based `orangena-builder` VirtualBox VM:

```bash
ssh -i ~/.ssh/orangena_vm_ed25519 -p 2222 \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  arch@172.18.112.1

cd ~/Orangena
git checkout main
git pull origin main
./scripts/build-iso.sh
```

Wait for `[mkarchiso] INFO: Done!`. The new ISO is written to `/home/arch/out/orangena-0.1-x86_64.iso`; any previous ISO/checksum in `~/out` is preserved first under `~/out/backups/<UTC-timestamp>/`. The build validates the profile (`visudo -cf`, live-user hook, packages, systemd targets) and verifies the finished ISO with `scripts/verify-live-iso.sh` before succeeding.

> If the SSH IP changed after a WSL restart, check the Windows/WSL host gateway with `ip route` and use that address with port `2222`.

### 2. Copy the ISO to the host

From WSL/Ubuntu (not the SSH session):

```bash
scp -P 2222 -i ~/.ssh/orangena_vm_ed25519 \
  -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
  arch@172.18.112.1:/home/arch/out/orangena-0.1-x86_64.iso \
  /home/samiee/OrangePi/
```

### 3. Create the VirtualBox test VM

- Type: Linux → **Arch Linux (64-bit)**
- Memory: **6144 MB**, CPUs: **4**, Disk: **50 GB VDI** (dynamically allocated)
- **System → Motherboard:** enable **EFI**
- **Display:** VMSVGA, **128 MB VRAM**, enable **3D Acceleration**
- **Storage:** attach the new `orangena-0.1-x86_64.iso`
- **Network:** NAT
- Start the VM and press **F12** to boot from **UEFI DVD/ISO**

### 4. First boot

Log in to the live desktop or run Archinstall to install to disk. First login runs `orangena-apply-theme.desktop`, which applies the global theme, icon theme, panels, and wallpaper automatically.

The live ISO user is `orangena` (password `orangena`), created by the Archiso package-install hook `50-orangena-live-user.hook` with UID/GID 1000 and membership in `wheel`, `video`, `audio`, `input`, and `storage`. The sudoers drop-in is `/etc/sudoers.d/orangena` (mode `0440`, owned by `root:root`) and grants `%wheel ALL=(ALL:ALL) ALL` — `sudo` works with the live password, and no blanket `NOPASSWD` rules are installed. The live root account has the deliberately configured password `orangena` (`su -` works for administrative rescue).

**Flatpak + Flathub:** `flatpak` is included in the ISO and KDE Discover's Flatpak backend is enabled by it. The Flathub system remote is preconfigured offline via `/etc/flatpak/remotes.d/flathub.flatpakrepo` (installed by `orangena-theme`, taking precedence over the `flatpak` package's copy), so after boot `flatpak remotes` lists `flathub` and Discover can browse/install Flathub applications once online. For a fresh install, remove the ISO from the VM's optical drive before rebooting.

### 5. Install to disk (Orangena Installer)

On the live desktop, launch **Install Orangena** from the dock, desktop shortcut, or application menu. The installer is a terminal-based wizard (runs in Konsole) powered by [archinstall](https://github.com/archlinux/archinstall).

It will prompt you for:

- **Username** and **password** (the install target user gets passwordless `sudo`)
- **Hostname** (e.g. `orangena`)
- **Locale** and **keyboard layout**
- **Timezone**
- **Target disk** (detected via `lsblk`; all data on it will be wiped)
- **LUKS encryption** (optional, for the root partition)
- **Btrfs + Snapper** (enabled by default; enables snapshots and GRUB rollback)

After you confirm, the installer:

1. Generates a valid archinstall 4.5 config (1 MiB-aligned GPT partitions: 512 MiB EFI + Btrfs root with `@` and `@home` subvolumes)
2. Validates it with `archinstall --dry-run`
3. Runs `archinstall --config ... --silent` to perform the installation
4. Runs post-install commands: copies `/etc/skel` configs into the user's home, sets passwordless sudo, installs the Orangena Plymouth theme and rebuilds initramfs, installs the Orangena GRUB theme and regenerates `grub.cfg`, cleans the live-only `[orangena]` repo entry from target `pacman.conf`, and enables SDDM/NetworkManager/sshd

The config template lives at `/etc/orangena/installer-config.json` on the live ISO (installed by the `orangena-installer` package) and can be edited before running `archinstall` manually.

When installation finishes, remove the ISO and reboot into the new system. First login applies the Orangena theme, dock, Island, and branding automatically.

## Configuring Orangena

The desktop is **readymade on first login** — no System Settings changes are required. You should see:

- Top-left **Orangena clock** pill, top-center **Dynamic Island** pill, top-right **system tray**
- Centered floating **Orangena Dock** at the bottom: white orbital **O** Start button (opens the full-screen Orangena Launcher), quick apps (Dolphin, Konsole, Discover, Recovery Center, System Settings), and the orange **✦** AI Assistant button
- Orange-on-charcoal **Orangena** colour scheme, window decoration with medium buttons, and custom status icons for Wi-Fi, wired network, volume, battery, Bluetooth, notifications, brightness, and power profiles

### Apply the theme and layout manually

If you need to reapply everything (for example after changing configs):

```bash
rm -f ~/.config/.orangena-themed
plasma-apply-lookandfeel --resetLayout -a org.orangena.theme
kwriteconfig6 --file kdeglobals --group Icons --key Theme Orangena
```

Then log out and back in. To switch between the dark and light colour schemes directly:

```bash
plasma-apply-colorscheme Orangena       # dark orange-on-charcoal
plasma-apply-colorscheme OrangenaLight  # light theme
```

### Dynamic Island and media controls

The Island pill shows media from any **MPRIS2** player (Spotify, VLC, Firefox, etc.) and refreshes every 1.5 seconds. It uses `playerctl`, which is included in the ISO.

- Collapsed pill: shows `♪ Track Title` while playing
- Click the Island to expand it
- **Music** tab: album art placeholder, title, artist, play/pause, previous, next
- Other tabs: Alerts, AI, System, Downloads, Controls

#### Test with VLC (quickest)

```bash
sudo pacman -S --needed vlc playerctl
```

Open VLC, play any audio or video file, then click the Island. The title/artist appear and the Music tab buttons control playback.

#### Install Spotify (AUR)

Spotify is not in Arch's official repositories. Install it through an AUR helper on an installed system (or the live ISO):

```bash
sudo pacman -S --needed base-devel git playerctl

git clone https://aur.archlinux.org/yay.git
cd yay
makepkg -si
cd ~

yay -S spotify
```

Launch Spotify, log in, play a song, and click the Island.

#### Alternative: Spotify via Flatpak

Flatpak is preinstalled in the ISO and the Flathub remote is preconfigured system-wide, so on a fresh ISO boot or installed system you only need:

```bash
flatpak install flathub com.spotify.Client
```

### Project documentation

1. [Architecture](docs/architecture.md) — how the pieces fit together.
2. [Roadmap](docs/roadmap.md) — what is being built and in what order.
3. [VirtualBox acceptance plan](tests/virtualbox/README.md) — how the first builds will be validated.
4. [Testing record](docs/testing.md) — dated results from the build and test VMs.
5. [Contributing guide](docs/contributing.md) — scope guardrails and workflow.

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
