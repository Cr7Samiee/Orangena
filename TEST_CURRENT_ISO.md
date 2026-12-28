# Testing Current ISO Boot Behavior in VirtualBox

**Goal:** Confirm the boot failure with current ISO, understand exactly what error appears

## Current Status

✅ VM `orangena-test` is running with EFI firmware  
✅ Current (broken) ISO is attached at SATA-1-0  
✅ Boot order: DVD first, then HardDisk  
❌ GRUB config has path mismatch (`/arch/` vs `/mkarchiso/`)

## Test Procedure

### Step 1: Restart VM and observe boot behavior

```powershell
# From Windows PowerShell or Command Prompt
cd "C:\Program Files\Oracle\VirtualBox"
.\VBoxManage.exe controlvm orangena-test reset
```

**Expected behavior:**
1. UEFI firmware loads
2. Detects ISO at `\EFI\BOOT\BOOTX64.EFI`
3. Loads GRUB
4. GRUB menu appears: "Orangena Live ISO"
5. When selected: **Boot fails** with "file `/arch/boot/x86_64/vmlinuz-linux` not found"

### Step 2: Try manual UEFI Shell boot to confirm

If automatic boot shows GRUB error:

1. Reset VM again
2. During boot, press **Esc** to enter UEFI Shell
3. Execute:
   ```
   map -r
   FS1:
   ls
   cd EFI\BOOT
   BOOTX64.EFI
   ```

This manually loads GRUB and should show the same error.

### Step 3: Verify error message

Take screenshot or note the exact error. Expected:
```
error: file `/arch/boot/x86_64/vmlinuz-linux` not found
```

## Alternative: Check if VM is actually trying to boot from ISO

If GRUB doesn't appear at all, the issue might be boot order or ISO attachment.

```powershell
# Check current boot order
.\VBoxManage.exe showvminfo orangena-test | findstr "Boot Device"

# Verify ISO is attached
.\VBoxManage.exe showvminfo orangena-test | findstr "SATA-1-0"
```

Should show:
```
Boot Device 1:   DVD
"SATA-1-0"="\\wsl.localhost\Ubuntu\home\samiee\OrangePi\orangena-0.1-x86_64.iso"
```

## Once Boot Failure Confirmed

We have 3 options for testing the fix:

### Option A: Rebuild ISO in builder VM (Proper Method)
1. Set up SSH key for builder VM
2. Copy repository to builder VM
3. Run `./scripts/build-iso.sh`
4. Copy new ISO back
5. Test

**Time:** 30-45 minutes  
**Pros:** Follows proper workflow, documented process  
**Cons:** Need SSH setup first

### Option B: Use archiso in WSL2 (Quick Test)
1. Install archiso tools in WSL2
2. Build ISO directly from WSL2
3. Test immediately

**Time:** 20-30 minutes  
**Pros:** Fastest verification  
**Cons:** Different build environment than documented workflow

### Option C: Extract, fix, repack ISO manually
1. Extract ISO contents
2. Replace `/boot/grub/grub.cfg` with corrected version
3. Repack with xorriso
4. Test

**Time:** 15-20 minutes  
**Pros:** Minimal changes, quick  
**Cons:** Manual process, not repeatable

## Recommendation

1. **First:** Confirm boot failure with current ISO (5 minutes)
2. **Then:** Choose Option B or C for quick verification
3. **Finally:** Do Option A properly for documentation

This way we verify the fix works, then document the proper build process.

Would you like me to proceed with testing the current ISO first?
