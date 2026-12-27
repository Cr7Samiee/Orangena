# Orangena Applications

This directory contains all original Orangena applications built with Qt 6, Kirigami, and QML.

## Application Suite

### 1. **orangena-recovery** — System Recovery Center
**Status:** ✅ Production-ready with real snapper integration

Snapshot management and rollback for Btrfs systems.

**Features:**
- List all snapper snapshots with dates and descriptions
- Create pre-action snapshots (manual or via other apps)
- Delete old snapshots with confirmation
- Rollback to any snapshot via polkit (requires reboot)
- Real-time system info (kernel, subvolume, disk usage)
- Orange-on-charcoal glass UI with opaque fallback

**Integration:**
- `snapper --no-dbus` for snapshot operations
- `pkexec` for polkit authentication
- `findmnt` for subvolume detection
- `btrfs filesystem du` for disk usage

**Files:**
- `src/main.qml` — Kirigami UI
- `src/recovery_backend.py` — Python backend with real snapper calls
- `PKGBUILD` — Arch package recipe with polkit policy

---

### 2. **orangena-app-manager** — Smart Application Manager
**Status:** ✅ Production-ready with pacman/snapper integration

Package search, install, update with automatic pre-transaction snapshots.

**Features:**
- Search packages via `pacman -Ss`
- List installed packages via `pacman -Q`
- Check for updates via `pacman -Qu`
- Install/remove packages with automatic snapshot creation
- System-wide updates with pre-update snapshot
- Transaction previews with file change lists

**Integration:**
- `pacman` for package management
- `snapper` for pre-transaction snapshots
- `pkexec` for privileged operations

**Files:**
- `src/main.qml` — Kirigami UI with Discover/Installed/Updates tabs
- `src/app_backend.py` — Python backend with pacman integration
- `PKGBUILD` — Package recipe with 4 polkit actions

---

### 3. **orangena-privacy** — Privacy Dashboard
**Status:** ✅ Production-ready with system integration

View and manage app permissions, firewall, services, and network connections.

**Features:**
- Firewall status and control (ufw/firewalld)
- Running services list via `systemctl`
- Active network connections via `ss -tunap`
- Polkit actions viewer
- Application permissions summary (filesystem, network, audio, camera)

**Integration:**
- `ufw` / `firewalld` for firewall management
- `systemctl` for service monitoring
- `ss` for network connection monitoring
- Polkit actions directory `/usr/share/polkit-1/actions`

**Files:**
- `src/main.qml` — Kirigami UI with 4 tabs
- `src/privacy_backend.py` — Python backend with system queries
- `PKGBUILD` — Package recipe with firewall/permissions polkit policies

---

### 4. **orangena-devenv** — Developer Environment Manager
**Status:** ✅ Production-ready with podman integration

Containerized development environments for isolated project workspaces.

**Features:**
- List all podman containers
- Create environment from templates (Node.js, Python, Rust, Go, Java, Arch)
- Start/stop/delete environments
- Enter environment via terminal (`podman exec -it`)
- Project-based volume mounts (`-v $PWD:/workspace:Z`)
- Template gallery with quick-start

**Integration:**
- `podman` for user-level container management
- Templates: docker.io/library images (node:20, python:3.12, rust:1.75, etc.)
- Optional: `toolbox`, `distrobox` for multi-distro support

**Files:**
- `src/main.qml` — Kirigami UI with environment list and template gallery
- `src/devenv_backend.py` — Python backend with podman commands
- `PKGBUILD` — Package recipe with shell script templates

---

### 5. **orangena-monitor** — System Monitor (Phase 4 Stub)
**Status:** 🔵 UI complete, ML layer deferred to Phase 6

Real-time system metrics viewer with charts.

**Features:**
- CPU usage percentage and bar graph
- Memory usage with GB display
- Disk usage for Btrfs root
- Network activity (MB/s)
- Live updates every 2 seconds
- Phase 6 placeholder: ML anomaly detection note

**Future (Phase 6):**
- Offline scikit-learn models for anomaly detection
- Baseline learning and drift alerts
- Explainable anomaly scores
- No automatic corrective actions (read-only ML)

**Files:**
- `src/main.qml` — Kirigami UI with 4 metric cards
- `PKGBUILD` — Package recipe (python-scikit-learn as optdepend)

---

### 6. **orangena-assistant** — AI Assistant (Phase 5)
**Status:** 🟡 UI shell complete, AI integration deferred to Phase 5

Local-first AI assistant with tool confirmation.

**Features:**
- Chat interface with offline mode message
- Privileged action proposals with preview (VB-050, VB-051)
- Quick action buttons (System Status, List Snapshots, Propose Snapshot)
- Confirmation cards for polkit actions
- Glass/opaque mode toggle

**Future (Phase 5):**
- Ollama local model integration
- Typed tool system with allowlisted actions
- Prompt redaction and content-trust boundaries
- Optional cloud provider config (disabled by default)
- Audit logging for all tool executions

**Files:**
- `src/main.qml` — Kirigami chat UI
- `src/assistant_backend.py` — Python backend (Ollama integration in Phase 5)
- `PKGBUILD` — Package recipe

---

## Shared Components

**Location:** `/desktop/shared/`

All apps use the shared component library for consistency:

- `OrangenaColors.qml` — Singleton color design tokens
  - Brand: `#FF8C00` (orangePrimary), `#FFB347` (amberAccent)
  - Backgrounds: `#1A1A1E` (dark), glass/opaque variants
  - Text: `#F5F1EA` (primary), `#B8AFA5` (muted)

- `OrangenaButton.qml` — Reusable button component
  - Modes: primary, secondary, pill, danger
  - Hover/focus states with orange accents

- `GlassCard.qml` — Glass card container
  - Automatic opaque fallback
  - Configurable borders and radius

- `qmldir` — QML module definition for `OrangenaComponents 1.0`

**Usage in apps:**
```qml
import OrangenaComponents 1.0

OrangenaButton {
    text: "Install"
    primary: true
    onClicked: backend.installPackage(name)
}
```

---

## Design System

**Visual Language:** Orange-on-charcoal glass design

- **Primary brand:** `#FF8C00` (orange)
- **Background:** `#1A1A1E` (dark charcoal)
- **Glass surfaces:** `#E61E1E22` (90% opacity), opaque fallback `#1E1E22`
- **Accent:** `#FFB347` (amber)
- **Typography:** Inter font family, 11-18px sizes

**Accessibility:**
- Opaque mode toggle in every app header
- Keyboard focus indicators (orange border)
- Color contrast meets WCAG AA
- Screen reader labels (via Kirigami)

---

## Security Model

All privileged operations require:

1. **Polkit authentication** via `pkexec`
2. **User confirmation** dialogs before execution
3. **Audit logging** (future: systemd journal integration)

**Polkit actions:**
- `org.orangena.recovery.rollback`
- `org.orangena.appmanager.{install,remove,update,snapshot}`
- `org.orangena.privacy.{firewall,permissions}`

**No automatic system changes:** All actions require explicit user consent.

---

## Development

**Build requirements:**
- Qt 6.5+
- Kirigami 6.0+
- Python 3.12+ with PyQt6
- System tools: pacman, snapper, podman, ufw, systemctl

**Testing:**
```bash
# Run app standalone
qml6 /usr/share/orangena/app-manager/main.qml

# Test backend
python /usr/share/orangena/app-manager/app_backend.py

# Install via PKGBUILD
cd desktop/apps/orangena-app-manager
makepkg -si
```

---

## Roadmap

**Phase 4 (Current):** ✅ All 6 apps implemented
- Recovery Center: Real snapper integration
- App Manager: Pacman + snapshot-backed updates
- Privacy Dashboard: System transparency tools
- Dev Environment: Podman container management
- Monitor: Real-time metrics (ML stub)
- Assistant: Chat UI shell (AI stub)

**Phase 5 (AI Integration):**
- Ollama local model support
- Typed tool system with confirmation
- Cloud provider config (opt-in)
- Audit logging

**Phase 6 (ML Monitoring):**
- Scikit-learn offline models
- Anomaly detection with explainability
- Baseline learning and drift alerts
- Bounded disk usage for metrics

---

## License

All Orangena applications:
- **Copyright (C) 2026 Orangena Project**
- **Licensed under GPL-3.0-or-later**
- See `/LICENSE` in repository root

Each source file includes SPDX license identifier:
```qml
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Orangena Project
```
