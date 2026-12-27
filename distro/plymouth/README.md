# Orangena Plymouth Boot Splash

This directory contains the Plymouth boot splash theme featuring the white orbital O logo with an animated orange spinner.

## Installation

To install the Orangena Plymouth theme:

```bash
# Copy theme to Plymouth themes directory
sudo cp -r orangena /usr/share/plymouth/themes/

# Set as default Plymouth theme
sudo plymouth-set-default-theme orangena

# Rebuild initramfs to include the theme
sudo mkinitcpio -P
# Or on Debian/Ubuntu:
# sudo update-initramfs -u
```

## Theme Features

- **Dark charcoal background** (#1A1A1E) - smooth, solid color
- **White orbital O logo** (192x192px) centered on screen
- **Orangena wordmark** in white below the logo
- **Animated orange spinner** - rotating dots showing boot progress
- **Password prompt** - orange-accented dialog for disk encryption
- **Smooth fade transitions** for boot and shutdown

## Animation Details

The theme includes:
- **Rotating spinner**: 8 orange dots rotating in a circle
- **Opacity effects**: Dots fade in/out as they rotate
- **Progressive reveal**: Spinner speed adapts to boot progress
- **Password dialog**: Clean orange-bordered input box for LUKS/encryption

## Files

### Configuration
- `orangena.plymouth` - Plymouth theme metadata
- `orangena.script` - Main animation script

### Graphics
- `logo.png` - White orbital O logo (192x192px)
- `logo-*.png` - Additional logo sizes (64, 96, 128, 192, 256px)
- `spinner.png` - Rotating spinner graphic (48x48px)
- `dot.png` - Individual spinner dot (16x16px, orange)
- `lock.png` - Lock icon for password prompt (32x32px)
- `dialog-box.png` - Password dialog background (400x150px)

## Testing

Test the theme without rebooting:

```bash
# Preview the theme (requires root)
sudo plymouthd
sudo plymouth show-splash
# Wait a few seconds to see the animation
sudo plymouth quit
```

## Customization

The theme uses these Orangena brand colors:
- Background: #1A1A1E (charcoal)
- Spinner: #FF8C00 (orange)
- Text: #FFFFFF (white)
- Dialog background: #2A2A2E with orange border

## Troubleshooting

If the theme doesn't appear:
1. Verify theme is copied to `/usr/share/plymouth/themes/orangena/`
2. Check default theme: `plymouth-set-default-theme --list`
3. Rebuild initramfs: `sudo mkinitcpio -P`
4. Check Plymouth logs: `sudo journalctl -b | grep plymouth`
