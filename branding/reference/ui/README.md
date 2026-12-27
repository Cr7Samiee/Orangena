# UI Reference Concepts

These 1280 × 1024 screenshots are exploratory interface mockups produced in an external design tool. They are kept as **visual direction references only** — not production assets and not implementation code.

| File | What to borrow |
|---|---|
| [`desktop-overview.png`](desktop-overview.png) | Centered top status/quick-settings pill, floating translucent overview cards (weather, calendar, notes, reminders, recent files, media), bottom floating dock, dark charcoal background with warm orange edge glow |
| [`file-explorer.png`](file-explorer.png) | Places/Devices sidebar, breadcrumb path, grid/list toggle, rounded file cards, orange selection state, status bar |
| [`terminal.png`](terminal.png) | Dark terminal panel with session tabs, compact system-info header, orange prompt accents, centered window layout |

## Important caveats

- The mockups contain **legacy placeholder labels** such as “OrangeBar”, “OrangePI”, and “Oracle”-style terminal details. These are not approved names or claims. Production interfaces must use **Orangena** and **Orangena AI** and real system data.
- The mockups show glass effects. Production widgets and applications must provide an opaque/software-rendering fallback and must not depend on blur for usability.
- These are not Plasma/QML code. We will recreate the direction with the Orangena global theme, QML Plasmoids/apps, and configuration of upstream apps such as Dolphin and Konsole, without forking core KDE components unnecessarily.
- The design-tool HTML sources were not copied into the repository: they contain placeholder content and hard-coded example data. Only the screenshots are kept as references.

See [the brand guidelines](../../../docs/branding.md) for colour tokens, glassmorphism rules, and the production checklist.
