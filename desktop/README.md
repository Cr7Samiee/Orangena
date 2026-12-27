# Desktop

This directory contains the KDE Plasma customisation and the original Orangena applications.

| Path | Purpose | Status |
|---|---|---|
| [`theme/`](theme/) | Plasma global theme, colour schemes, icons, cursors, decorations, wallpapers | Empty — Phase 3 |
| [`sddm/`](sddm/) | Login screen theme using the white orbital O on dark charcoal | Empty — Phase 3 |
| [`plasmoids/`](plasmoids/) | First-party QML widgets, dock/panel layout, and dashboard components | Empty — Phase 3 |
| [`apps/`](apps/) | Original applications, one directory and package per application | Empty — Phase 4 |

## Application directories

| Directory | Application |
|---|---|
| [`apps/orangena-recovery/`](apps/orangena-recovery/) | System Recovery Center (planned first application) |
| [`apps/orangena-app-manager/`](apps/orangena-app-manager/) | Smart Application Manager |
| [`apps/orangena-privacy/`](apps/orangena-privacy/) | Privacy Dashboard |
| [`apps/orangena-devenv/`](apps/orangena-devenv/) | Developer Environment Manager |
| [`apps/orangena-monitor/`](apps/orangena-monitor/) | ML System Monitor |
| [`apps/orangena-assistant/`](apps/orangena-assistant/) | Orangena AI Assistant |

## Shared rules

- UI is built with Qt 6, Kirigami, and QML using the shared Orangena design tokens.
- Applications do not call a generic root command interface. Privileged operations go through named polkit-protected actions.
- AI-originated actions are always previewed and confirmed by the user.
- Glass effects require an opaque fallback and must not be necessary for usability.
- Every application is packaged as an `orangena-*` package before it is included in the ISO.

See [the architecture](../docs/architecture.md) and [branding guidelines](../docs/branding.md).
