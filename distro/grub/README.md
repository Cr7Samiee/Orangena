# Orangena GRUB Theme

This directory contains the GRUB bootloader theme featuring the white orbital O logo.

## Installation

To install the Orangena GRUB theme:

```bash
# Copy theme to GRUB themes directory
sudo cp -r orangena-theme /boot/grub/themes/

# Edit /etc/default/grub and add/update:
GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"
GRUB_GFXMODE=1024x768
GRUB_GFXPAYLOAD_LINUX=keep

# Regenerate GRUB configuration
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

## Theme Features

- **Dark charcoal background** (#1A1A1E) matching the Orangena color scheme
- **White orbital O logo** (128x128px) displayed at the top center
- **Orange accents** (#FF8C00) for selected menu items and progress bars
- **Clean typography** with the Orangena wordmark
- **Glass-effect menu items** with subtle transparency

## Files

- `theme.txt` - Main GRUB theme configuration
- `logo.png` - White orbital O logo (128x128px)
- `background.png` - Dark charcoal background (1024x768px)
- `selected_c.png` - Selected menu item highlight (orange)
- `menu_c.png` - Menu item background
- `progress_bar_c.png` - Progress bar background
- `progress_highlight_c.png` - Progress bar fill (orange)
- `terminal_box_c.png` - Terminal background

## Customization

The theme matches the Orangena brand colors:
- Background: #1A1A1E (charcoal)
- Primary accent: #FF8C00 (orange)
- Secondary accent: #FFB347 (light orange)
- Text: #FFFFFF (white)
- Muted text: #CCCCCC (light gray)
