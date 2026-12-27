# Boot Branding ISO Integration Checklist

This checklist ensures the boot branding themes are properly included in the Orangena ISO build.

## Pre-Build Checklist

### 1. Source Files Verification
- [ ] `branding/reference/icon-mark-white.png` exists (1024x1024, 546KB)
- [ ] `desktop/sddm/logo-white.png` exists (120x120, 8KB)
- [ ] `distro/grub/orangena-theme/` directory complete (8 files)
- [ ] `distro/plymouth/orangena/` directory complete (12 files)

### 2. Archiso Profile Updates

#### Add to `distro/archiso/profile/packages.x86_64`:
```
# Boot branding
grub
plymouth
sddm
```

#### Copy GRUB theme to airootfs:
```bash
mkdir -p distro/archiso/profile/airootfs/boot/grub/themes
cp -r distro/grub/orangena-theme distro/archiso/profile/airootfs/boot/grub/themes/
```

#### Copy Plymouth theme to airootfs:
```bash
mkdir -p distro/archiso/profile/airootfs/usr/share/plymouth/themes
cp -r distro/plymouth/orangena distro/archiso/profile/airootfs/usr/share/plymouth/themes/
```

#### Copy SDDM theme to airootfs:
```bash
mkdir -p distro/archiso/profile/airootfs/usr/share/sddm/themes
cp -r desktop/sddm distro/archiso/profile/airootfs/usr/share/sddm/themes/orangena
```

### 3. Configuration Files

#### Create `distro/archiso/profile/airootfs/etc/default/grub`:
```bash
GRUB_DEFAULT=0
GRUB_TIMEOUT=5
GRUB_DISTRIBUTOR="Orangena"
GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"
GRUB_CMDLINE_LINUX=""
GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"
GRUB_GFXMODE=1024x768
GRUB_GFXPAYLOAD_LINUX=keep
GRUB_TERMINAL_OUTPUT="gfxterm"
```

#### Create `distro/archiso/profile/airootfs/etc/sddm.conf`:
```ini
[Theme]
Current=orangena
CursorTheme=breeze_cursor

[General]
# Orangena configuration
```

#### Create `distro/archiso/profile/airootfs/etc/plymouth/plymouthd.conf`:
```ini
[Daemon]
Theme=orangena
ShowDelay=0
DeviceTimeout=5
```

### 4. Systemd Service Links

#### Enable Plymouth:
```bash
mkdir -p distro/archiso/profile/airootfs/etc/systemd/system/multi-user.target.wants
ln -sf /usr/lib/systemd/system/plymouth-quit.service \
       distro/archiso/profile/airootfs/etc/systemd/system/multi-user.target.wants/
ln -sf /usr/lib/systemd/system/plymouth-quit-wait.service \
       distro/archiso/profile/airootfs/etc/systemd/system/multi-user.target.wants/
```

### 5. Build Hooks

#### Create `distro/archiso/profile/airootfs/root/customize_airootfs.sh`:
```bash
#!/bin/bash

# Set Plymouth default theme
plymouth-set-default-theme orangena

# Regenerate GRUB config
grub-mkconfig -o /boot/grub/grub.cfg

# Rebuild initramfs with Plymouth
mkinitcpio -P
```

Make executable:
```bash
chmod +x distro/archiso/profile/airootfs/root/customize_airootfs.sh
```

---

## Build Process

### 1. Build ISO
```bash
cd orangena-builder
sudo mkarchiso -v -w ~/archiso-work -o ~/out ~/OrangePi/distro/archiso/profile
```

### 2. Post-Build Verification

Check ISO contains themes:
```bash
# Mount ISO
mkdir -p /tmp/orangena-iso
sudo mount -o loop ~/out/orangena-*.iso /tmp/orangena-iso

# Verify GRUB theme
ls -lh /tmp/orangena-iso/boot/grub/themes/orangena-theme/logo.png

# Check squashfs for Plymouth/SDDM (if accessible)
# This may require extracting the squashfs image

# Unmount
sudo umount /tmp/orangena-iso
```

---

## Testing in VirtualBox

### Test Cases

#### VB-050: GRUB Branding
- [ ] Boot orangena-test VM with new ISO
- [ ] Press any key at GRUB menu
- [ ] Verify white orbital O logo appears at top center
- [ ] Verify "Orangena" text below logo
- [ ] Verify orange highlight on selected menu item
- [ ] Verify dark charcoal background

**Expected:** GRUB shows branded menu with logo

#### VB-051: Plymouth Boot Animation
- [ ] Continue boot from GRUB
- [ ] Observe boot sequence
- [ ] Verify white orbital O logo appears centered
- [ ] Verify "Orangena" text below logo
- [ ] Verify orange spinner animation (rotating dots)
- [ ] Verify dark charcoal background
- [ ] Check boot messages at bottom (if any)

**Expected:** Smooth animated boot splash with logo

#### VB-052: SDDM Login Screen
- [ ] Wait for boot to complete
- [ ] SDDM login screen appears
- [ ] Verify white orbital O logo at top
- [ ] Verify "Orangena" text with tagline
- [ ] Verify glass-effect login card
- [ ] Verify orange borders and accents
- [ ] Verify dark charcoal background

**Expected:** Branded login screen with logo

#### VB-053: Resolution Testing
- [ ] Change VirtualBox display to 1920x1080
- [ ] Reboot and check all three stages
- [ ] Change to 2560x1440
- [ ] Reboot and check again
- [ ] Change to 3840x2160 (4K)
- [ ] Reboot and verify scaling

**Expected:** Logo and themes scale properly at all resolutions

#### VB-054: 3D Acceleration Off
- [ ] Disable 3D acceleration in VM settings
- [ ] Reboot
- [ ] Check GRUB (should be unaffected)
- [ ] Check Plymouth (should work)
- [ ] Check SDDM (may fall back to opaque)

**Expected:** Themes work without 3D acceleration

#### VB-055: Boot Time
- [ ] Time from GRUB selection to SDDM
- [ ] Record Plymouth animation duration
- [ ] Verify no delays or hangs

**Expected:** Smooth boot under 30 seconds

#### VB-056: Encrypted Disk (Optional)
- [ ] Install with LUKS encryption
- [ ] Reboot
- [ ] Verify Plymouth shows password prompt
- [ ] Check orange-bordered dialog box
- [ ] Enter password and continue boot

**Expected:** Encrypted password prompt is branded

---

## Post-Build Actions

### 1. Update Documentation
- [ ] Add screenshots to `branding/reference/`
- [ ] Update `README.md` with boot branding section
- [ ] Update `PHASE3_DELIVERABLES.md`
- [ ] Add test results to `docs/testing.md`

### 2. Update PROGRESS.md
- [ ] Mark boot branding as complete
- [ ] Add ISO integration details
- [ ] Record test results

### 3. Commit and Tag
```bash
git add .
git commit -m "feat: integrate boot branding into Orangena ISO"
git tag v0.1-boot-branded
git push origin main --tags
```

---

## Troubleshooting During Build

### GRUB Theme Not Included
**Symptom:** GRUB shows default theme  
**Fix:** Ensure theme copied to airootfs before mkarchiso

### Plymouth Not Animating
**Symptom:** Black screen or text boot  
**Fix:** Check plymouth-set-default-theme ran in customize_airootfs.sh

### SDDM Theme Missing
**Symptom:** Default SDDM theme loads  
**Fix:** Verify /etc/sddm.conf in airootfs has Current=orangena

### Logo Files Not Found
**Symptom:** Blank spaces where logo should be  
**Fix:** Verify logo.png files copied to all three theme directories

---

## Success Criteria

All must pass:
- ✅ GRUB displays white orbital O logo on boot menu
- ✅ Plymouth shows animated logo during boot
- ✅ SDDM displays logo on login screen
- ✅ All three use consistent Orangena colors
- ✅ Logos are sharp and correctly sized
- ✅ Boot completes without errors
- ✅ Themes work at multiple resolutions
- ✅ No regression in boot time

---

## File Manifest for ISO

Required files in ISO:
```
/boot/grub/themes/orangena-theme/
  ├── theme.txt
  ├── logo.png
  ├── background.png
  └── [other graphics]

/usr/share/plymouth/themes/orangena/
  ├── orangena.plymouth
  ├── orangena.script
  ├── logo.png
  ├── [other logos and graphics]

/usr/share/sddm/themes/orangena/
  ├── main.qml
  ├── theme.conf
  └── logo-white.png

/etc/default/grub (configured)
/etc/sddm.conf (configured)
/etc/plymouth/plymouthd.conf (configured)
```

---

## References

- Main guide: `distro/BOOT_BRANDING_INSTALL.md`
- Summary: `distro/BOOT_BRANDING_SUMMARY.md`
- Quick start: `distro/BOOT_BRANDING_QUICKSTART.md`
- Test script: `distro/test-boot-branding.sh`

---

**Last updated:** 2026-12-27  
**Status:** Ready for ISO integration
