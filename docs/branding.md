# Orangena Brand Guidelines

- **Status:** Working draft
- **Name status:** **Orangena** is a working name pending trademark and domain clearance

## 1. Name and voice

| Item | Usage |
|---|---|
| Distribution | **Orangena** |
| AI assistant | **Orangena AI** |
| Tagline | **Explore. Create. Innovate.** |
| Packages and commands | `orangena-*`, `[orangena]` |
| Avoid | “OrangenaAI” as the name of the whole distribution; public use of the legacy “OrangePi” branding |

Orangena should sound clear, calm, and capable. Product text should explain what a feature does, what data it uses, and how to undo it. AI features must never be described as infallible or as a replacement for backups.

## 2. Visual direction

- **Primary:** Orange
- **Secondary:** Amber
- **Background:** Dark charcoal
- **Interface style:** Minimalist orange glassmorphism
- **Symbol:** A simple orbital **O** with a leaf, chosen from the original concept set
- **Boot screen:** White orbital O, symbol only, on dark charcoal
- **Primary mark:** Orange-gradient orbital O on a dark background

The mark is intended to stay recognisable at small sizes. The wordmark for production must read **Orangena**.

### Reference concepts

The following files in [`branding/reference/`](../branding/reference/) are design references, not production assets:

- `icon-mark-orange.png` — orange-gradient orbital O with leaf
- `icon-mark-white.png` — white orbital O with leaf, selected for the boot screen

These files are 1024 × 1024 raster PNGs with opaque black backgrounds. They must not be used directly as final boot, login, or application icons.

Legacy wordmark concepts that read “OrangePI” are intentionally not included in the repository. They may be used only as internal layout references until a new **Orangena** wordmark is produced.

### UI reference concepts

Exploratory interface mockups are stored in [`branding/reference/ui/`](../branding/reference/ui/) with [usage notes](../branding/reference/ui/README.md):

- `desktop-overview.png` — centered top status pill, floating glass overview cards (weather, calendar, notes, reminders, recent files, media), bottom floating dock
- `file-explorer.png` — Places/Devices sidebar, breadcrumb path, grid/list toggle, rounded file cards, orange selection state
- `terminal.png` — dark terminal panel with session tabs, compact system-info header, orange prompt accents

These are **layout and style references only**. The mockups contain legacy placeholder text (“OrangeBar”, “OrangePI”) and hard-coded sample data; production interfaces must use **Orangena** / **Orangena AI**, real system data, and an opaque fallback whenever glass effects are unavailable. The design-tool HTML sources are not included.

## 3. Colour tokens

The following are initial working values for review. Final values must be checked for contrast and consistency across Plasma, SDDM, QML widgets, and applications.

| Token | Working value | Use |
|---|---|---|
| `orange-500` | `#FF6B1A` | Primary brand colour, active states, key accents |
| `amber-400` | `#FFB23E` | Highlights, gradients, secondary accents |
| `charcoal-950` | `#121212` | Main background |
| `charcoal-900` | `#1B1917` | Raised dark surfaces |
| `text-primary` | `#F5F1EA` | Primary text on dark surfaces |
| `text-muted` | `#B8AFA5` | Secondary text on dark surfaces |

Rules:

- Do not use orange for long passages of body text.
- Never rely on colour alone to communicate state; pair it with text, iconography, or shape.
- Maintain readable contrast for normal text, focus indicators, and controls.
- Glass surfaces must remain legible when blur is unavailable.

## 4. Glassmorphism rules

- Use blur and translucency for panels, docks, popups, and widget backgrounds — not behind dense body text.
- Prefer dark translucent surfaces with a subtle light border over bright, fully transparent panels.
- Provide an **opaque fallback** whenever effects are disabled, the compositor cannot blur, or the user enables reduced transparency.
- Respect reduced-motion settings. Do not make essential functions depend on animation.
- Test at 100%, 125%, 150%, and 200% display scaling.

## 5. Logo usage

- Keep clear space around the mark equal to at least the width of the leaf at small sizes and the orbital ring at large sizes.
- Do not stretch, rotate, recolour outside the approved palette, or place the mark on a busy background.
- Use the white mark on dark charcoal and the orange mark where colour is appropriate.
- Use the symbol alone for the boot screen and application icon.
- Use the approved **Orangena** lockup only after final vector artwork exists.
- Do not use Arch Linux, KDE, or Orange Pi logos in Orangena branding.

## 6. Production asset checklist

When the branding phase begins, `branding/logo/` should contain at minimum:

- [ ] `orangena-mark-orange.svg`
- [ ] `orangena-mark-white.svg`
- [ ] `orangena-mark-mono.svg`
- [ ] `orangena-wordmark.svg`
- [ ] `orangena-lockup-vertical.svg`
- [ ] `orangena-lockup-horizontal.svg`
- [ ] `orangena-ai-lockup.svg`
- [ ] Transparent PNG exports for application icons (16 px to 1024 px)
- [ ] Boot splash source at 1920 × 1080 and a scalable master
- [ ] A short asset provenance and license record

Artwork licensing must be finalized before public release. Fonts used in the wordmark must have a redistributable license.
