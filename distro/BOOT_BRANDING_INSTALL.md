# Orangena Boot Branding Installation Guide

This guide covers installing the white orbital O logo across all boot stages:
1. **GRUB Bootloader** - Shows logo at boot menu
2. **Plymouth Boot Splash** - Animated logo during system startup
3. **SDDM Login Screen** - Logo on the login screen

## Overview

The white orbital O logo (`icon-mark-white.png`) will appear:
- **GRUB**: When selecting boot options (white logo, 128x128px)
- **Plymouth**: During boot with animated orange spinner (white logo, 192x192px)
- **SDDM**: On the login screen (white logo, 120x120px)

All stages use the Orangena color scheme:
- Background: #1A1A1E (dark charcoal)
- Primary accent: #FF8C00 (orange)
- Text: #FFFFFF (white)

---

## 1. GRUB Bootloader Theme

### Installation

```bash
# Copy theme to GRUB themes directory
sudo mkdir -p /boot/grub/themes
sudo cp -r distro/grub/orangena-theme /boot/grub/themes/

# Edit GRUB configuration
sudo nano /etc/default/grub
```

Add or update these lines in `/etc/default/grub`:

```bash
GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"
GRUB_GFXMODE=1024x768
GRUB_GFXPAYLOAD_LINUX=keep
GRUB_TERMINAL_OUTPUT="gfxterm"
```

Regenerate GRUB configuration:

```bash
# Arch Linux / Manjaro
sudo grub-mkconfig -o /boot/grub/grub.cfg

# Debian / Ubuntu
sudo update-grub
```

### Files Installed
- `/boot/grub/themes/orangena-theme/theme.txt` - Theme configuration
- `/boot/grub/themes/orangena-theme/logo.png` - White orbital O (128x128px)
- `/boot/grub/themes/orangena-theme/background.png` - Dark charcoal background
- `/boot/grub/themes/orangena-theme/*.png` - Menu graphics

### Verification

Reboot and check the GRUB menu. You should see:
- Dark charcoal background
- White orbital O logo at top center
- "Orangena" text below logo
- Orange highlights on selected menu items

---

## 2. Plymouth Boot Splash

### Installation

```bash
# Copy theme to Plymouth themes directory
sudo cp -r distro/plymouth/orangena /usr/share/plymouth/themes/

# Set as default theme
sudo plymouth-set-default-theme orangena

# Rebuild initramfs to include the theme
# Arch Linux / Manjaro:
sudo mkinitcpio -P

# Debian / Ubuntu:
# sudo update-initramfs -u

# Fedora:
# sudo dracut -f
```

### Configure GRUB for Plymouth

Edit `/etc/default/grub` and ensure these kernel parameters are set:

```bash
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
```

Then regenerate GRUB config:

```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

### Files Installed
- `/usr/share/plymouth/themes/orangena/orangena.plymouth` - Theme metadata
- `/usr/share/plymouth/themes/orangena/orangena.script` - Animation script
- `/usr/share/plymouth/themes/orangena/logo.png` - White orbital O (192x192px)
- `/usr/share/plymouth/themes/orangena/*.png` - Animation graphics

### Testing Plymouth (Before Reboot)

```bash
# Preview the theme (requires root)
sudo plymouthd
sudo plymouth show-splash

# Wait 5-10 seconds to see the animation

# Close preview
sudo plymouth quit
```

### Verification

Reboot and during boot you should see:
- Dark charcoal background
- White orbital O logo centered on screen
- "Orangena" text below logo
- Animated orange spinner showing boot progress

---

## 3. SDDM Login Screen

### Installation

```bash
# Copy theme to SDDM themes directory
sudo mkdir -p /usr/share/sddm/themes/orangena
sudo cp desktop/sddm/* /usr/share/sddm/themes/orangena/

# Configure SDDM to use the theme
sudo nano /etc/sddm.conf
```

Add or update in `/etc/sddm.conf`:

```ini
[Theme]
Current=orangena
CursorTheme=breeze_cursor

[General]
# Optional: Set default session
# DefaultSession=plasma
```

If `/etc/sddm.conf` doesn't exist, create it with:

```ini
[Theme]
Current=orangena
```

### Files Installed
- `/usr/share/sddm/themes/orangena/main.qml` - Theme QML code
- `/usr/share/sddm/themes/orangena/theme.conf` - Theme configuration
- `/usr/share/sddm/themes/orangena/logo-white.png` - White orbital O (120x120px)

### Testing SDDM (Without Logout)

```bash
# Preview SDDM theme
sddm-greeter --test-mode --theme /usr/share/sddm/themes/orangena
```

### Verification

Log out or reboot. The SDDM login screen should show:
- Dark charcoal background
- White orbital O logo at top
- "Orangena" text with tagline
- Glass-effect login card with orange accents

---

## Complete Installation Script

For convenience, here's a script to install all three:

```bash
#!/bin/bash
# install-boot-branding.sh

set -e

echo "Installing Orangena boot branding..."

# 1. GRUB
echo "Installing GRUB theme..."
sudo mkdir -p /boot/grub/themes
sudo cp -r distro/grub/orangena-theme /boot/grub/themes/

# Backup GRUB config
sudo cp /etc/default/grub /etc/default/grub.backup

# Update GRUB config (append if not present)
if ! grep -q "GRUB_THEME=" /etc/default/grub; then
    echo 'GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"' | sudo tee -a /etc/default/grub
fi

if ! grep -q "GRUB_GFXMODE=" /etc/default/grub; then
    echo 'GRUB_GFXMODE=1024x768' | sudo tee -a /etc/default/grub
fi

sudo grub-mkconfig -o /boot/grub/grub.cfg

# 2. Plymouth
echo "Installing Plymouth theme..."
sudo cp -r distro/plymouth/orangena /usr/share/plymouth/themes/
sudo plymouth-set-default-theme orangena
sudo mkinitcpio -P

# 3. SDDM
echo "Installing SDDM theme..."
sudo mkdir -p /usr/share/sddm/themes/orangena
sudo cp desktop/sddm/* /usr/share/sddm/themes/orangena/

# Configure SDDM
if [ ! -f /etc/sddm.conf ]; then
    echo "[Theme]" | sudo tee /etc/sddm.conf
    echo "Current=orangena" | sudo tee -a /etc/sddm.conf
else
    sudo sed -i 's/^Current=.*/Current=orangena/' /etc/sddm.conf
fi

echo "✓ Boot branding installation complete!"
echo ""
echo "The white orbital O logo will now appear at:"
echo "  • GRUB bootloader menu"
echo "  • Plymouth boot splash"
echo "  • SDDM login screen"
echo ""
echo "Reboot to see the changes."
```

Save as `distro/install-boot-branding.sh` and run:

```bash
chmod +x distro/install-boot-branding.sh
./distro/install-boot-branding.sh
```

---

## Troubleshooting

### GRUB Theme Not Showing
1. Check theme path: `ls /boot/grub/themes/orangena-theme/theme.txt`
2. Verify GRUB config: `grep GRUB_THEME /etc/default/grub`
3. Regenerate config: `sudo grub-mkconfig -o /boot/grub/grub.cfg`
4. Check GRUB logs during boot

### Plymouth Not Appearing
1. Verify theme is set: `plymouth-set-default-theme --list`
2. Check initramfs was rebuilt: `sudo mkinitcpio -P`
3. Ensure kernel parameters: `grep "quiet splash" /etc/default/grub`
4. Check logs: `sudo journalctl -b | grep plymouth`

### SDDM Theme Not Loading
1. Check theme files: `ls /usr/share/sddm/themes/orangena/`
2. Verify config: `cat /etc/sddm.conf | grep Current`
3. Check SDDM logs: `sudo journalctl -u sddm`
4. Test theme: `sddm-greeter --test-mode --theme /usr/share/sddm/themes/orangena`

### Logo Files Missing
All logos are generated from the reference file:
- Source: `branding/reference/icon-mark-white.png`
- Generated files are in their respective directories
- Re-run the generation scripts if files are missing

---

## Color Reference

All themes use consistent Orangena brand colors:

| Element | Color | Usage |
|---------|-------|-------|
| Background | #1A1A1E | Main dark charcoal |
| Primary accent | #FF8C00 | Orange highlights, spinner |
| Secondary accent | #FFB347 | Light orange, taglines |
| Card background | #2A2A2E | Elevated surfaces |
| Text | #FFFFFF | Primary text, logo |
| Muted text | #CCCCCC | Secondary text |
| Borders | #FF8C00 | Orange accent borders |

---

## File Structure

```
distro/
├── grub/
│   ├── orangena-theme/
│   │   ├── theme.txt
│   │   ├── logo.png (128x128)
│   │   ├── background.png
│   │   └── *.png (menu graphics)
│   └── README.md
├── plymouth/
│   ├── orangena/
│   │   ├── orangena.plymouth
│   │   ├── orangena.script
│   │   ├── logo.png (192x192)
│   │   ├── logo-*.png (various sizes)
│   │   ├── spinner.png
│   │   ├── dot.png
│   │   └── dialog-box.png
│   └── README.md
├── install-boot-branding.sh
└── BOOT_BRANDING_INSTALL.md (this file)

desktop/
└── sddm/
    ├── main.qml
    ├── theme.conf
    └── logo-white.png (120x120)
```

---

## Next Steps

After installation:
1. **Test in VirtualBox** - Boot the ISO and verify all stages
2. **Take screenshots** - Document the boot sequence
3. **Update documentation** - Add screenshots to README
4. **Package for distribution** - Include themes in ISO build

For questions or issues, refer to the individual README files in each theme directory.
