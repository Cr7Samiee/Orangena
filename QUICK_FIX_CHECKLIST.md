# Quick Fix Checklist: UEFI Boot Issue

**Problem:** VirtualBox not detecting Orangena ISO as bootable  
**Root Cause:** GRUB config path mismatch (`/arch/` vs `/mkarchiso/`)  
**Status:** ✅ Fix ready, awaiting rebuild and test

---

## Quick Steps

### 1. ☐ Rebuild ISO in `orangena-builder` VM

```bash
ssh -p 2222 arch@172.18.112.1
cd /home/arch/OrangePi
git pull origin main
./scripts/build-iso.sh
```

### 2. ☐ Verify ISO structure

```bash
./scripts/verify-iso-structure.sh ~/out/orangena-0.1-x86_64.iso
# Must show: "✅ ALL CHECKS PASSED"
```

### 3. ☐ Copy ISO to host

```bash
# From WSL2
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso* /home/samiee/OrangePi/
cp /home/samiee/OrangePi/orangena-0.1-x86_64.iso /mnt/e/Orangena/ISO/
sha256sum -c orangena-0.1-x86_64.iso.sha256
```

### 4. ☐ Attach ISO to `orangena-test` VM

VirtualBox Manager → orangena-test → Settings → Storage → SATA → Optical Drive  
Browse → `E:\Orangena\ISO\orangena-0.1-x86_64.iso` → OK

### 5. ☐ Verify VM settings

- [ ] Firmware: **EFI** (not BIOS)
- [ ] Boot Order: **Optical first**
- [ ] Secure Boot: **Disabled**
- [ ] RAM: **6144 MB**
- [ ] CPU: **4 vCPU**
- [ ] Graphics: **VMSVGA, 128 MB, 3D on**

### 6. ☐ Boot and test

```powershell
VBoxManage startvm "orangena-test"
```

**Expected:** GRUB menu → "Orangena Live ISO" → Boot to live environment

### 7. ☐ Record result in `docs/testing.md`

```
VB-010 | Boot Orangena live ISO in UEFI mode | Pass/Fail (2026-12-27)
```

---

## If Boot Fails

### Try F12 Boot Menu
1. Start VM
2. Press **F12** during boot
3. Select **CD-ROM**

### Try UEFI Shell
1. Start VM
2. Press **Esc** during boot
3. Enter: `FS0:`, `cd EFI\BOOT`, `BOOTX64.EFI`

### Re-verify ISO
```bash
./scripts/verify-iso-structure.sh /path/to/orangena-0.1-x86_64.iso
```

---

## Files Created/Modified

✅ `distro/archiso/profile/grub/grub.cfg` - Correct GRUB paths  
✅ `scripts/build-iso.sh` - Copy GRUB config during build  
✅ `scripts/verify-iso-structure.sh` - Automated verification  
✅ `UEFI_BOOT_INVESTIGATION.md` - Full analysis  
✅ `UEFI_BOOT_FIX_SUMMARY.md` - Detailed action plan  
✅ `QUICK_FIX_CHECKLIST.md` - This file

---

**Next milestone:** VB-010 Pass → Phase 2 continues with VB-011 through VB-060
