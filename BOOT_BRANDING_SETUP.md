# Orangena Boot Branding - Complete Setup Guide

**Goal:** Configure GRUB theme, Plymouth splash screen, and SDDM graphical login for the Orangena live ISO

---

## Current Status

✅ **Boot works** - System reaches console login (tty1)  
❌ **No GRUB theme** - Plain GRUB menu  
❌ **No Plymouth splash** - Shows kernel messages instead  
❌ **No SDDM/Plasma** - Console login instead of graphical desktop

---

## What Was Configured

### 1. GRUB Configuration (`distro/archiso/profile/grub/grub.cfg`)

✅ Fixed kernel/initramfs paths  
✅ Added theme loading  
✅ Added boot parameters: `quiet splash loglevel=3 vt.global_cursor_default=0`  
✅ Set graphics mode: `gfxmode=auto gfxpayload=keep`

### 2. Plymouth Configuration

**Files created:**
- `distro/archiso/profile/airootfs/etc/plymouth/plymouthd.conf` - Sets `Theme=orangena`
- `distro/archiso/profile/airootfs/etc/mkinitcpio.conf.d/orangena-plymouth.conf` - Adds `plymouth` hook

**Theme files:** Already in `distro/plymouth/orangena/`
- White orbital O logo (various sizes)
- Boot animation script
- Spinner and UI elements

### 3. SDDM Configuration

**File created:**
- `distro/archiso/profile/airootfs/etc/sddm.conf.d/orangena.conf` - Sets `Current=orangena`

**Systemd services enabled:**
- `sddm.service` → graphical login
- `NetworkManager.service` → network
- `default.target` → `graphical.target`

**Theme files:** In `desktop/sddm/`

### 4. Build Script Updates

**Updated:** `scripts/build-iso.sh`
- Copies Plymouth theme to `/usr/share/plymouth/themes/orangena`
- Copies GRUB theme to `/boot/grub/themes/orangena-theme`
- Copies GRUB config with correct paths and theme loading
- Copies all airootfs configuration files

---

## How Boot Should Work (After Rebuild)

```
1. UEFI Firmware
   ↓
2. GRUB Menu (with Orangena theme)
   - White orbital O logo
   - Dark charcoal background (#1A1A1E)
   - Orange accents (#FF8C00)
   - Menu: "Orangena Live ISO"
   ↓
3. Plymouth Boot Splash
   - White orbital O logo centered
   - Animated spinner
   - Hidden kernel messages (quiet splash)
   ↓
4. SDDM Login Screen
   - Orangena theme
   - White orbital O logo
   - Login fields
   ↓
5. KDE Plasma Desktop
   - Orangena theme applied
   - Wallpaper loaded
   - Widgets active
```

---

## Rebuild ISO with Branding

### Option A: In WSL2 (Quick Test - What We'll Do Now)

Since the builder VM needs SSH key setup, let's create a branded ISO directly:

```bash
cd /home/samiee/OrangePi

# Create a script to rebuild with branding
cat > /tmp/rebuild_with_branding.sh << 'ENDSCRIPT'
#!/bin/bash
set -euo pipefail

ORIG_ISO="/home/samiee/OrangePi/orangena-0.1-x86_64.iso"
NEW_ISO="/home/samiee/OrangePi/orangena-0.1-branded.iso"
EXTRACT_DIR="/tmp/orangena_branded_$$"
MOUNT_DIR="/tmp/orangena_mount_$$"

echo "=== Rebuilding ISO with Full Branding ==="

# Cleanup
cleanup() {
    sudo umount "$MOUNT_DIR" 2>/dev/null || true
    sudo rm -rf "$EXTRACT_DIR" "$MOUNT_DIR"
}
trap cleanup EXIT

# Extract ISO
mkdir -p "$MOUNT_DIR" "$EXTRACT_DIR"
sudo mount -o loop,ro "$ORIG_ISO" "$MOUNT_DIR"
sudo rsync -a "$MOUNT_DIR/" "$EXTRACT_DIR/"
sudo umount "$MOUNT_DIR"

# Apply all fixes
echo "1. Installing corrected GRUB config..."
sudo cp /home/samiee/OrangePi/distro/archiso/profile/grub/grub.cfg "$EXTRACT_DIR/boot/grub/"

echo "2. Installing GRUB theme..."
sudo mkdir -p "$EXTRACT_DIR/boot/grub/themes"
sudo cp -r /home/samiee/OrangePi/distro/grub/orangena-theme "$EXTRACT_DIR/boot/grub/themes/"

echo "3. Verifying Plymouth theme..."
if [ -d "$EXTRACT_DIR/usr/share/plymouth/themes/orangena" ]; then
    echo "   ✅ Plymouth theme already in ISO"
else
    echo "   ⚠️  Plymouth theme not in original ISO (need full rebuild)"
fi

echo "4. Verifying SDDM configuration..."
if [ -f "$EXTRACT_DIR/etc/sddm.conf.d/orangena.conf" ]; then
    echo "   ✅ SDDM config already in ISO"
else
    echo "   ⚠️  SDDM config not in original ISO (need full rebuild)"
fi

echo "5. Creating branded ISO..."
sudo xorriso -as mkisofs \
    -iso-level 3 \
    -full-iso9660-filenames \
    -volid "ORANGENA" \
    -eltorito-alt-boot \
    -e EFI/boot.cat \
    -no-emul-boot \
    -isohybrid-gpt-basdat \
    -output "$NEW_ISO" \
    "$EXTRACT_DIR"

if [ -f "$NEW_ISO" ]; then
    echo "✅ Branded ISO created: $NEW_ISO"
    ls -lh "$NEW_ISO"
    sha256sum "$NEW_ISO" > "${NEW_ISO}.sha256"
else
    echo "❌ ISO creation failed"
    exit 1
fi
ENDSCRIPT

chmod +x /tmp/rebuild_with_branding.sh
/tmp/rebuild_with_branding.sh
```

### Option B: Proper Rebuild in Builder VM (Recommended After Test)

1. Set up SSH key for builder VM
2. Copy/clone repository to builder
3. Run `./scripts/build-iso.sh`
4. Result: Fully branded ISO with all packages and configurations

---

## Why GRUB/Plymouth/SDDM Weren't Working

### Original ISO Had:

| Component | Expected | Actual | Result |
|-----------|----------|--------|--------|
| GRUB config | Themed, correct paths | Plain, wrong paths | ❌ Boot failed |
| GRUB theme | In `/boot/grub/themes/` | Not installed | ❌ Plain menu |
| Plymouth | Theme set to `orangena` | Not configured | ❌ Shows kernel log |
| SDDM | Enabled, themed | Not enabled | ❌ Console login |
| Plasma | Auto-start | Not triggered | ❌ No desktop |

### Fixed ISO Will Have:

| Component | Status |
|-----------|--------|
| GRUB config | ✅ Correct paths + theme loading |
| GRUB theme | ✅ Orangena theme at `/boot/grub/themes/orangena-theme/` |
| Plymouth | ✅ Configured in `/etc/plymouth/plymouthd.conf` |
| SDDM | ✅ Enabled + themed in `/etc/sddm.conf.d/orangena.conf` |
| Plasma | ✅ Starts via SDDM |

---

## Testing the Branded ISO

```bash
# 1. Create the branded ISO
/tmp/rebuild_with_branding.sh

# 2. Verify structure
/home/samiee/OrangePi/scripts/verify-iso-structure.sh /home/samiee/OrangePi/orangena-0.1-branded.iso

# 3. Attach to VM
VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
"$VBM" controlvm orangena-test poweroff
sleep 3
"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive --medium none
"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive \
    --medium "\\\\wsl.localhost\\Ubuntu\\home\\samiee\\OrangePi\\orangena-0.1-branded.iso"

# 4. Start VM and observe
"$VBM" startvm orangena-test
```

### What to Look For:

**✅ Success:**
- GRUB menu shows Orangena logo and theme
- Boot shows Plymouth splash (white orbital O)
- SDDM login screen appears with Orangena theme
- After login: Plasma desktop with Orangena theming

**⚠️ Partial Success:**
- GRUB works, but no Plymouth → Need full rebuild with Plymouth in initramfs
- GRUB + Plymouth work, but SDDM doesn't start → Check systemd service
- SDDM starts but no theme → Theme files missing or path wrong

**❌ Still Issues:**
- Same console login as before → Full rebuild needed with all packages

---

## Full Rebuild Requirements (For Complete Branding)

The quick fix above can apply GRUB theme, but for Plymouth and SDDM to work fully, we need:

1. **Plymouth in initramfs** - Requires `mkinitcpio` to run during ISO build
2. **SDDM theme files** - Must be in ISO's filesystem
3. **Proper service enablement** - Systemd links must be created

This requires running `mkarchiso` with the updated profile:

```bash
# In orangena-builder VM
cd /home/arch/OrangePi
./scripts/build-iso.sh
```

This will:
- Build all Orangena packages
- Create ISO with updated airootfs
- Run mkinitcpio with Plymouth hooks
- Enable SDDM properly
- Include all themes and configs

---

## Immediate Next Steps

**Choose one:**

### A) Quick GRUB Theme Test (5 minutes)
```bash
# Apply GRUB theme to existing ISO
/tmp/rebuild_with_branding.sh
# Test in VM
# See GRUB theme, but console login
```

### B) Full Proper Rebuild (30-45 minutes)
```bash
# Set up builder VM SSH
# Run build script
# Test complete branded experience
```

---

## Expected File Sizes

| ISO Version | Size | GRUB | Plymouth | SDDM | Plasma |
|-------------|------|------|----------|------|--------|
| Original | 941 MB | ❌ | ❌ | ❌ | ❌ |
| Path Fixed | 918 MB | ❌ | ❌ | ❌ | ❌ |
| GRUB Themed | ~920 MB | ✅ | ❌ | ❌ | ❌ |
| Fully Branded | ~950 MB | ✅ | ✅ | ✅ | ✅ |

---

## Configuration Files Summary

| File | Purpose | Location in ISO |
|------|---------|-----------------|
| `grub.cfg` | Boot menu config | `/boot/grub/grub.cfg` |
| `theme.txt` | GRUB theme | `/boot/grub/themes/orangena-theme/theme.txt` |
| `plymouthd.conf` | Plymouth config | `/etc/plymouth/plymouthd.conf` |
| `orangena.plymouth` | Plymouth theme | `/usr/share/plymouth/themes/orangena/orangena.plymouth` |
| `orangena.conf` | SDDM config | `/etc/sddm.conf.d/orangena.conf` |
| `theme.conf` | SDDM theme | `/usr/share/sddm/themes/orangena/theme.conf` |

---

## Troubleshooting

### GRUB Theme Not Showing
- Check: Does `/boot/grub/themes/orangena-theme/theme.txt` exist in ISO?
- Check: Does `grub.cfg` have `set theme=` line?
- Fix: Repack ISO with theme files

### Plymouth Not Animating
- Check: Is `plymouth` in initramfs hooks?
- Check: Does kernel have `quiet splash` parameters?
- Fix: Full rebuild with `mkinitcpio -P`

### SDDM Not Starting
- Check: Is `sddm.service` enabled in systemd?
- Check: Does `/etc/sddm.conf.d/orangena.conf` exist?
- Check: Are display drivers loaded?
- Fix: `systemctl enable sddm` or full rebuild

### Console Login Instead of Desktop
- Check: Default systemd target (`systemctl get-default`)
- Should be: `graphical.target`
- Fix: `systemctl set-default graphical.target`

---

Would you like me to:
1. **Quick test** - Apply GRUB theme to current ISO and test
2. **Full rebuild** - Set up builder VM and do complete branded rebuild
