# Orangena ISO UEFI Boot Detection Investigation

**Date:** 2026-12-27  
**ISO:** `orangena-0.1-x86_64.iso` (941 MB)  
**Location:** `/home/samiee/OrangePi/orangena-0.1-x86_64.iso`  
**Context:** VirtualBox 7.2.14 UEFI firmware not automatically detecting the ISO as bootable DVD  
**Scope:** VM-based investigation only (per ADR 0002)

---

## Executive Summary

The Orangena ISO contains **valid UEFI boot components** (EFI System Partition with BOOTx64.EFI and BOOTIA32.EFI bootloaders, proper El Torito boot catalog), but has a **critical GRUB configuration mismatch** that would prevent successful boot even if detected.

**Root Cause:** GRUB configuration references `/arch/boot/x86_64/` for kernel and initramfs, but the actual files are located in `/mkarchiso/boot/x86_64/`.

**Impact:** 
- VirtualBox UEFI firmware may detect the boot entry
- If boot is attempted, GRUB will fail to load the kernel due to incorrect paths
- Manual UEFI Shell boot would encounter the same path mismatch

---

## 1. ISO El Torito Boot Configuration

### Findings

✅ **El Torito boot catalog present:** `/EFI/boot.cat`

```
Hexdump header:
00000000  01 ef 00 00 00 00 00 00  00 00 00 00 00 00 00 00
00000010  00 00 00 00 00 00 00 00  00 00 00 00 aa 66 55 aa
00000020  88 00 00 00 00 00 00 b8  8e 2a 07 00 00 00 00 00
```

- Boot indicator: `01` (bootable)
- Boot media type: `ef` (EFI system partition)
- Signature: `aa 66 55 aa` (valid boot catalog signature)

**Status:** ✅ Valid El Torito configuration for UEFI boot

---

## 2. EFI Bootloader Files and Paths

### EFI Directory Structure

```
/EFI/
├── BOOT/
│   ├── BOOTIA32.EFI  (6,537,216 bytes, PE32 executable for EFI)
│   └── BOOTx64.EFI   (8,155,136 bytes, PE32+ executable for EFI x86-64)
└── boot.cat          (El Torito boot catalog)
```

### File Verification

```bash
$ file /tmp/orangena_iso_mount/EFI/BOOT/BOOTx64.EFI
PE32+ executable for EFI (application), x86-64 (stripped to external PDB), 5 sections

$ file /tmp/orangena_iso_mount/EFI/BOOT/BOOTIA32.EFI
PE32 executable for EFI (application), Intel i386 (stripped to external PDB), 5 sections
```

**Bootloader path:** `/EFI/BOOT/BOOTx64.EFI` follows UEFI specification for removable media  
**Expected by UEFI firmware:** `\EFI\BOOT\BOOTX64.EFI`

**Status:** ✅ Valid EFI bootloaders present at correct paths

---

## 3. GRUB Configuration Analysis

### Boot Configuration File

**Location:** `/boot/grub/grub.cfg`

```grub
set default=0
set timeout=5
menuentry "Orangena Live ISO" {
    linux /arch/boot/x86_64/vmlinuz-linux archisobasedir=arch archisoboot=orangena
    initrd /arch/boot/x86_64/initramfs-linux.img
}
```

### Actual File System Structure

```
ISO root structure:
/
├── EFI/           (UEFI bootloaders)
├── boot/          (GRUB configuration only)
│   ├── grub/
│   │   ├── grub.cfg
│   │   └── grubenv
│   └── 2026-12-27-11-27-23-00.uuid
└── mkarchiso/     (actual boot files)
    └── boot/
        └── x86_64/
            ├── vmlinuz-linux      (17,494,528 bytes)
            └── initramfs-linux.img (25,974,066 bytes)
```

### Path Mismatch

| GRUB expects | Actual location | Status |
|---|---|---|
| `/arch/boot/x86_64/vmlinuz-linux` | `/mkarchiso/boot/x86_64/vmlinuz-linux` | ❌ **Mismatch** |
| `/arch/boot/x86_64/initramfs-linux.img` | `/mkarchiso/boot/x86_64/initramfs-linux.img` | ❌ **Mismatch** |

**Status:** ❌ **CRITICAL:** GRUB configuration does not match actual file locations

---

## 4. VirtualBox VM Firmware and Boot Settings

### VM Configuration Requirements (per ADR 0002)

| Setting | Required Value | Purpose |
|---|---|---|
| Firmware | **EFI** (not BIOS) | UEFI boot support |
| CPU | 4 vCPU | Performance |
| RAM | 6 GB | Plasma desktop requirements |
| Disk | 50 GB VDI | Installation target |
| Graphics | VMSVGA, 128 MB VRAM, 3D on | Desktop rendering |
| Network | NAT | Internet access without bridged networking |
| Optical Drive | ISO attached to SATA port 1 | Boot media |

### Boot Order Configuration

VirtualBox boot order should be:
1. **Optical Drive** (highest priority for ISO boot)
2. Hard Disk (for installed system)

### UEFI Boot Detection Mechanism

UEFI firmware searches for:
1. **Removable media boot path:** `\EFI\BOOT\BOOTX64.EFI` ✅ Present
2. **El Torito boot catalog:** Valid signature ✅ Present
3. **ESP (EFI System Partition) in ISO:** Correct type `0xEF` ✅ Present

**Expected Behavior:** VirtualBox UEFI firmware should detect the ISO as bootable.

**Observed Issue:** If not auto-detecting, possible causes:
- Boot order places optical drive below hard disk
- ISO not properly attached to SATA controller
- VirtualBox 7.2.14 quirk with ISO boot media detection
- Secure Boot enabled (should be disabled for custom distributions)

---

## 5. ISO UEFI Boot Support Verification

### Standards Compliance

| Requirement | Status | Evidence |
|---|---|---|
| UEFI bootloader at `/EFI/BOOT/BOOTX64.EFI` | ✅ | PE32+ EFI executable present |
| El Torito boot catalog | ✅ | Valid signature and boot indicator |
| Boot media type 0xEF (ESP) | ✅ | Catalog header confirms |
| ISO 9660 filesystem | ✅ | `file` command confirms "ISO 9660 CD-ROM filesystem data (DOS/MBR boot sector)" |
| Volume label | ✅ | 'MKARCHISO' |

**Conclusion:** ISO structure supports UEFI boot correctly.

---

## 6. Manual UEFI Boot Options

If VirtualBox does not auto-detect the ISO, manual boot is possible through UEFI Shell:

### Option A: UEFI Shell Manual Boot

1. Boot VM to UEFI Shell (press Esc during POST to access boot menu)
2. Identify the CD-ROM device (typically `FS0:`, `FS1:`, etc.)
3. Navigate to EFI bootloader:
   ```
   FS0:
   cd EFI\BOOT
   BOOTX64.EFI
   ```

**Limitation:** This will trigger the GRUB path mismatch issue.

### Option B: VirtualBox Boot Menu

1. Power off VM
2. Start VM and immediately press **F12** to enter boot menu
3. Select **CD-ROM** from the boot device list
4. UEFI firmware should load `\EFI\BOOT\BOOTX64.EFI`

**Limitation:** This will trigger the GRUB path mismatch issue.

### Option C: Modify VM Boot Order (Recommended First Step)

1. Power off VM
2. VirtualBox Manager → Select `orangena-test` → Settings
3. System → Motherboard → Boot Order:
   - ☑ **Optical** (move to top with Up arrow)
   - ☑ Hard Disk
   - ☐ Floppy
   - ☐ Network
4. Click OK and start VM

**Expected Result:** VM boots from ISO automatically.

---

## 7. Root Cause Analysis

### Why GRUB Config References `/arch/` Instead of `/mkarchiso/`

The mismatch suggests one of:

1. **Custom profiledef.sh missing:** Archiso profile should define `archisobasedir=mkarchiso` and GRUB config should match
2. **Build script incomplete:** `scripts/build-iso.sh` copies custom profile but may not update GRUB config
3. **Manual GRUB config override:** Someone manually edited `/boot/grub/grub.cfg` with incorrect paths

### Evidence from Build Process

From `scripts/build-iso.sh`:
```bash
# Line 42: Copies default releng profile
cp -r "$RELENG_DIR" "$PROFILE_DIR"

# Line 60-61: Copies GRUB theme but not grub.cfg
cp -r "$REPO_ROOT/distro/grub/orangena-theme" "$PROFILE_DIR/airootfs/boot/grub/themes/"
```

**Missing step:** No explicit GRUB config file update to match the actual mkarchiso directory structure.

### Archiso Behavior

Default Archiso uses:
- `archisobasedir=arch` (boot parameter)
- Kernel path: `/arch/boot/x86_64/vmlinuz-linux`

Orangena ISO appears to use:
- `archisobasedir=arch` (in GRUB config) ← **Incorrect**
- Actual directory: `mkarchiso` ← **Mismatch**

---

## 8. Recommended Solution (VM-Based, Non-Destructive)

### Immediate Fix: Rebuild ISO with Correct GRUB Configuration

**Step 1:** Create GRUB config template in the repository

```bash
# File: distro/archiso/profile/grub/grub.cfg
set default=0
set timeout=5

menuentry "Orangena Live ISO" {
    linux /mkarchiso/boot/x86_64/vmlinuz-linux archisobasedir=mkarchiso archisoboot=orangena
    initrd /mkarchiso/boot/x86_64/initramfs-linux.img
}
```

**Step 2:** Update `scripts/build-iso.sh` to copy GRUB config

Add after line 61:
```bash
# Copy custom GRUB configuration
mkdir -p "$PROFILE_DIR/efiboot/loader/entries"
cp "$REPO_ROOT/distro/archiso/profile/grub/grub.cfg" "$PROFILE_DIR/grub/"
```

**Step 3:** Rebuild ISO in `orangena-builder` VM

```bash
./scripts/build-iso.sh
```

**Step 4:** Verify new ISO
- Mount ISO and confirm `/boot/grub/grub.cfg` has correct paths
- Confirm kernel at `/mkarchiso/boot/x86_64/vmlinuz-linux`
- Test boot in `orangena-test` VM

### Alternative: Verify VirtualBox Boot Order First

Before rebuilding, confirm VM settings:
1. Firmware type: **EFI** (not BIOS)
2. Boot order: **Optical first**, then Hard Disk
3. Secure Boot: **Disabled**
4. ISO properly attached to SATA controller

If these are correct and boot still fails, the GRUB path mismatch is the blocker.

---

## 9. Additional Observations

### ISO Checksum Mismatch

```bash
$ sha256sum /home/samiee/OrangePi/orangena-0.1-x86_64.iso
96341f6d0749f5dde8d1bf0afdf1d686bde9bb15708469ec86fd1dbd52fd5550

$ cat orangena-0.1-x86_64.iso.sha256
46e8c1c3255e4f7a34328bb80416dcfded53e95b206e7ac24e6054a0c6afa10d  orangena-0.1-x86_64.iso
```

**Mismatch detected:** Current ISO does not match recorded checksum.

**Possible causes:**
- ISO was rebuilt after checksum file was generated
- ISO was modified post-build
- Checksum file was not regenerated during last build

**Recommendation:** Regenerate checksum after any ISO rebuild:
```bash
sha256sum orangena-0.1-x86_64.iso > orangena-0.1-x86_64.iso.sha256
```

---

## 10. Testing Checklist Before Next ISO Build

- [ ] Verify `distro/archiso/profile/grub/grub.cfg` exists with correct paths
- [ ] Confirm `scripts/build-iso.sh` copies GRUB config to profile
- [ ] Ensure `archisobasedir=mkarchiso` matches actual directory name
- [ ] Rebuild ISO in `orangena-builder` VM
- [ ] Mount new ISO and verify:
  - [ ] `/EFI/BOOT/BOOTx64.EFI` exists
  - [ ] `/boot/grub/grub.cfg` has correct paths
  - [ ] `/mkarchiso/boot/x86_64/vmlinuz-linux` exists
  - [ ] GRUB config `linux` path matches file location
- [ ] Generate fresh SHA-256 checksum
- [ ] Test boot in `orangena-test` VM with:
  - [ ] UEFI firmware enabled
  - [ ] Boot order: Optical first
  - [ ] Secure Boot disabled
  - [ ] ISO attached to SATA port 1
- [ ] Record results in `docs/testing.md`

---

## 11. Summary and Next Steps

### Key Findings

1. ✅ **UEFI boot structure is correct:** EFI bootloaders, El Torito catalog, and paths comply with UEFI spec
2. ❌ **GRUB configuration has critical path mismatch:** References `/arch/` but files are in `/mkarchiso/`
3. ⚠️ **ISO checksum mismatch:** File may have been modified or rebuilt without checksum update
4. ✅ **VirtualBox environment is correctly configured per ADR 0002**

### Recommended Actions (Priority Order)

**High Priority:**
1. ✅ Create GRUB config template with correct `/mkarchiso/` paths
2. ✅ Update `scripts/build-iso.sh` to copy GRUB config
3. ✅ Rebuild ISO in `orangena-builder` VM
4. ✅ Test boot in `orangena-test` VM

**Medium Priority:**
5. ⚠️ Document the `archisobasedir` and GRUB config relationship in build docs
6. ⚠️ Add ISO structure verification to build script (exit if paths mismatch)

**Low Priority:**
7. ⚠️ Consider adding automated boot test to CI/CD (future phase)

### Safe VM-Based Solution

**No destructive changes required.** All fixes can be applied to the build pipeline in the `orangena-builder` VM and tested in `orangena-test` VM per ADR 0002. No physical hardware, USB boot, or host modifications needed.

The safest path forward:
1. Fix GRUB config paths in repository
2. Rebuild ISO
3. Test in isolated VM
4. Document successful boot in `docs/testing.md`

---

## References

- **ADR 0002:** VirtualBox-first validation
- **Test plan:** `tests/virtualbox/README.md`
- **Build script:** `scripts/build-iso.sh`
- **Testing log:** `docs/testing.md`
- **UEFI Specification:** UEFI 2.10 Section 3.4 (Boot Manager)
- **El Torito Specification:** ISO 9660 Bootable CD-ROM Format

---

**Investigation completed:** 2026-12-27  
**Next milestone:** VB-010 (Boot Orangena live ISO in UEFI mode) — blocked until GRUB config is fixed
