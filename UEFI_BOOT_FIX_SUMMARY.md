# Orangena ISO UEFI Boot Fix Summary

**Date:** 2026-12-27  
**Status:** ✅ Root cause identified, fix prepared and ready for testing  
**Next Step:** Rebuild ISO in `orangena-builder` VM and test in `orangena-test` VM

---

## Problem Statement

VirtualBox UEFI firmware is not automatically detecting the Orangena ISO (`orangena-0.1-x86_64.iso`) as a bootable DVD.

---

## Root Cause

**GRUB configuration path mismatch:**
- GRUB expects: `/arch/boot/x86_64/vmlinuz-linux` and `/arch/boot/x86_64/initramfs-linux.img`
- Actual location: `/mkarchiso/boot/x86_64/vmlinuz-linux` and `/mkarchiso/boot/x86_64/initramfs-linux.img`
- `archisobasedir=arch` parameter points to non-existent `/arch/` directory

**Impact:**
- UEFI firmware can detect the boot entry (EFI bootloaders are valid)
- Boot attempt loads GRUB successfully
- GRUB fails to load kernel due to incorrect file paths
- System cannot boot to live environment

---

## Verification Results

Automated verification script confirms the issue:

```bash
$ ./scripts/verify-iso-structure.sh /home/samiee/OrangePi/orangena-0.1-x86_64.iso

✅ BOOTx64.EFI found (7.8M)
✅ BOOTIA32.EFI found (6.3M)
✅ El Torito boot catalog found
✅ Kernel found at /mkarchiso/boot/x86_64/vmlinuz-linux
✅ Initramfs found at /mkarchiso/boot/x86_64/initramfs-linux.img
✅ GRUB config found at /boot/grub/grub.cfg

❌ GRUB kernel path MISMATCH
   Expected: /mkarchiso/boot/x86_64/vmlinuz-linux
   GRUB config references different path

❌ Directory /arch/ MISSING
   This will cause boot failure!
```

---

## Solution Implemented

### 1. Created Correct GRUB Configuration

**File:** `distro/archiso/profile/grub/grub.cfg`

Key fixes:
- Changed kernel path: `/arch/` → `/mkarchiso/`
- Changed `archisobasedir=arch` → `archisobasedir=mkarchiso`
- Added fallback boot entries (nomodeset, console-only)
- Added theme support for future branding

### 2. Updated Build Script

**File:** `scripts/build-iso.sh`

Added line 63:
```bash
# Copy custom GRUB configuration with correct paths
cp "$REPO_ROOT/distro/archiso/profile/grub/grub.cfg" "$PROFILE_DIR/grub/"
```

This ensures the corrected GRUB config is copied into the ISO during build.

### 3. Created Verification Script

**File:** `scripts/verify-iso-structure.sh`

Automated checks:
- ✅ UEFI bootloader files present
- ✅ El Torito boot catalog valid
- ✅ Kernel and initramfs location detected
- ✅ GRUB config paths match actual file locations
- ✅ `archisobasedir` directory exists
- ✅ Comprehensive summary with actionable fixes

---

## Next Steps (Execute in Order)

### Step 1: Rebuild ISO in `orangena-builder` VM

```bash
# SSH into builder VM
ssh -p 2222 arch@172.18.112.1

# Navigate to workspace (mounted via shared folder or cloned repo)
cd /home/arch/OrangePi

# Pull latest changes (if repo is cloned in VM)
git pull origin main

# Run build script
./scripts/build-iso.sh

# Verify ISO structure
./scripts/verify-iso-structure.sh ~/out/orangena-0.1-x86_64.iso

# Expected result: "✅ ALL CHECKS PASSED"
```

### Step 2: Transfer ISO to Host

```bash
# On host (WSL2), fetch ISO from builder VM
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso.sha256 /home/samiee/OrangePi/

# Copy to Windows test evidence directory
cp /home/samiee/OrangePi/orangena-0.1-x86_64.iso /mnt/e/Orangena/ISO/
cp /home/samiee/OrangePi/orangena-0.1-x86_64.iso.sha256 /mnt/e/Orangena/ISO/

# Verify checksum matches
sha256sum -c orangena-0.1-x86_64.iso.sha256
```

### Step 3: Attach ISO to `orangena-test` VM

```powershell
# In Windows PowerShell or VirtualBox Manager GUI
# Option A: CLI
VBoxManage storageattach "orangena-test" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium "E:\Orangena\ISO\orangena-0.1-x86_64.iso"

# Option B: GUI
# 1. VirtualBox Manager → orangena-test → Settings
# 2. Storage → SATA Controller → Select optical drive
# 3. Choose disk image: E:\Orangena\ISO\orangena-0.1-x86_64.iso
# 4. Click OK
```

### Step 4: Verify VirtualBox VM Settings

Before starting VM, confirm:
- **Firmware:** EFI (not BIOS)
- **Boot Order:** Optical first, then Hard Disk
- **Secure Boot:** Disabled
- **CPU:** 4 vCPU
- **RAM:** 6144 MB (6 GB)
- **Graphics:** VMSVGA, 128 MB VRAM, 3D acceleration enabled

### Step 5: Boot and Test

```bash
# Start VM
VBoxManage startvm "orangena-test"

# Expected behavior:
# 1. VirtualBox UEFI firmware detects ISO as bootable
# 2. GRUB menu appears with "Orangena Live ISO" entry
# 3. Kernel loads successfully
# 4. Initramfs loads
# 5. System boots to Plasma desktop or console (depending on configuration)

# If GRUB menu doesn't appear automatically, press F12 during boot and select CD-ROM
```

### Step 6: Record Results

```bash
# In docs/testing.md, record:
# - Date and time
# - ISO filename and checksum
# - VM settings
# - Boot success/failure
# - Screenshots/logs (save to E:\Orangena\TestEvidence\)

# Update test case VB-010 status
VB-010 | Boot the Orangena live ISO in UEFI mode | [Pass/Fail] (YYYY-MM-DD)
```

---

## Fallback Options (If Automatic Boot Still Fails)

### Option A: Manual UEFI Shell Boot

1. Start VM and press **Esc** during POST to enter UEFI Shell
2. List filesystems: `map -r`
3. Navigate to CD-ROM (usually `FS0:` or `FS1:`)
4. Execute bootloader:
   ```
   FS0:
   cd EFI\BOOT
   BOOTX64.EFI
   ```

### Option B: UEFI Boot Manager

1. Start VM and press **F12** during boot
2. Select **Boot Manager**
3. Choose **UEFI: CD/DVD Drive**
4. System should boot to GRUB

### Option C: Verify Boot Order in UEFI Firmware Settings

1. Start VM and press **Esc** during POST
2. Select **Boot Maintenance Manager**
3. Navigate to **Boot Options** → **Change Boot Order**
4. Move **UEFI: CD/DVD Drive** to top
5. Save and exit

---

## Success Criteria

✅ ISO verification script passes all checks  
✅ VirtualBox UEFI firmware detects ISO as bootable  
✅ GRUB menu appears without manual intervention  
✅ System boots to Orangena live environment  
✅ No kernel panic or missing file errors  

---

## Files Changed

| File | Status | Purpose |
|---|---|---|
| `distro/archiso/profile/grub/grub.cfg` | ✅ Created | Correct GRUB config with `/mkarchiso/` paths |
| `scripts/build-iso.sh` | ✅ Modified | Copy GRUB config during build |
| `scripts/verify-iso-structure.sh` | ✅ Created | Automated ISO structure verification |
| `UEFI_BOOT_INVESTIGATION.md` | ✅ Created | Detailed investigation findings |
| `UEFI_BOOT_FIX_SUMMARY.md` | ✅ Created | This file - action plan |

---

## Technical Details

### Why `/mkarchiso/` Instead of `/arch/`?

Archiso uses a configurable base directory for boot files. The default upstream Archiso profile uses `/arch/`, but the Orangena ISO build process creates `/mkarchiso/` directory structure. This is determined by:

1. `mkarchiso` command automatically creates the base directory
2. The directory name matches the ISO label (default: "MKARCHISO")
3. GRUB config and kernel parameters must reference this exact path

### UEFI Boot Chain

```
VirtualBox UEFI Firmware
    ↓
Detects El Torito boot catalog at /EFI/boot.cat
    ↓
Loads /EFI/BOOT/BOOTX64.EFI (GRUB EFI bootloader)
    ↓
GRUB reads /boot/grub/grub.cfg
    ↓
GRUB loads kernel from path in config: /mkarchiso/boot/x86_64/vmlinuz-linux
    ↓
Kernel loads initramfs: /mkarchiso/boot/x86_64/initramfs-linux.img
    ↓
Init system starts with archisobasedir=mkarchiso parameter
    ↓
System boots to live environment
```

### Boot Parameters Explained

| Parameter | Value | Purpose |
|---|---|---|
| `archisobasedir` | `mkarchiso` | Root directory for boot files and squashfs image |
| `archisoboot` | `orangena` | Custom boot label (optional, for branding) |
| `nomodeset` | (flag) | Fallback option: disable kernel mode setting for graphics |
| `systemd.unit` | `multi-user.target` | Boot to console instead of graphical desktop |

---

## Why This Happened

The original build likely:
1. Used default Archiso releng profile without custom GRUB config
2. mkarchiso automatically created `/mkarchiso/` directory
3. Default GRUB config template still referenced `/arch/` paths
4. No verification step caught the mismatch before testing

**Prevention:** The new verification script (`verify-iso-structure.sh`) will catch this issue in future builds.

---

## References

- **Full Investigation:** `UEFI_BOOT_INVESTIGATION.md`
- **ADR 0002:** VirtualBox-first validation (`docs/decisions/0002-virtualbox-first-validation.md`)
- **Test Plan:** `tests/virtualbox/README.md`
- **Build Script:** `scripts/build-iso.sh`
- **Testing Log:** `docs/testing.md`

---

**Fix Status:** ✅ Ready for testing  
**Estimated Time:** 30-45 minutes (build + test)  
**Risk Level:** Low (contained in VM, non-destructive, fully reversible)
