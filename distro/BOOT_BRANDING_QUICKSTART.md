# Boot Branding Quick Start

## One-Command Installation

```bash
cd /home/samiee/OrangePi
sudo ./distro/install-boot-branding.sh
```

This installs the white orbital O logo to:
- ✅ GRUB bootloader menu
- ✅ Plymouth boot animation
- ✅ SDDM login screen

Then **reboot** to see it in action.

---

## Manual Installation

### GRUB (Bootloader)

```bash
sudo cp -r distro/grub/orangena-theme /boot/grub/themes/
sudo nano /etc/default/grub
```

Add:
```
GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"
GRUB_GFXMODE=1024x768
GRUB_GFXPAYLOAD_LINUX=keep
```

Then:
```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

---

### Plymouth (Boot Splash)

```bash
sudo cp -r distro/plymouth/orangena /usr/share/plymouth/themes/
sudo plymouth-set-default-theme orangena
sudo mkinitcpio -P
```

Ensure kernel params in `/etc/default/grub`:
```
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
```

Test before reboot:
```bash
sudo plymouthd
sudo plymouth show-splash
# Wait 5-10 seconds
sudo plymouth quit
```

---

### SDDM (Login Screen)

```bash
sudo mkdir -p /usr/share/sddm/themes/orangena
sudo cp desktop/sddm/* /usr/share/sddm/themes/orangena/
sudo nano /etc/sddm.conf
```

Add:
```ini
[Theme]
Current=orangena
```

Test without logout:
```bash
sddm-greeter --test-mode --theme /usr/share/sddm/themes/orangena
```

---

## Verification

```bash
./distro/test-boot-branding.sh
```

Checks all files and configurations.

---

## Troubleshooting

**GRUB not showing theme:**
```bash
sudo grub-mkconfig -o /boot/grub/grub.cfg
```

**Plymouth not animating:**
```bash
sudo plymouth-set-default-theme orangena
sudo mkinitcpio -P
```

**SDDM not loading:**
```bash
cat /etc/sddm.conf | grep Current
sudo journalctl -u sddm
```

---

## File Locations

| Component | Logo File | Size |
|-----------|-----------|------|
| SDDM | `desktop/sddm/logo-white.png` | 120x120px |
| GRUB | `distro/grub/orangena-theme/logo.png` | 128x128px |
| Plymouth | `distro/plymouth/orangena/logo.png` | 192x192px |

All generated from: `branding/reference/icon-mark-white.png`

---

## Documentation

- **Full guide:** `distro/BOOT_BRANDING_INSTALL.md`
- **Summary:** `distro/BOOT_BRANDING_SUMMARY.md`
- **GRUB details:** `distro/grub/README.md`
- **Plymouth details:** `distro/plymouth/README.md`

---

## Colors

All themes use Orangena brand colors:
- Background: `#1A1A1E` (charcoal)
- Accent: `#FF8C00` (orange)
- Logo: White on dark
