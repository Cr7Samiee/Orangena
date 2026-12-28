#!/usr/bin/env bash
set -euo pipefail

# Orangena ISO Structure Verification Script
# Usage: ./scripts/verify-iso-structure.sh <path-to-iso>

ISO_PATH="${1:-$HOME/out/orangena-0.1-x86_64.iso}"
MOUNT_POINT="/tmp/orangena_iso_verify_$$"
EXIT_CODE=0

if [ ! -f "$ISO_PATH" ]; then
    echo "ERROR: ISO file not found: $ISO_PATH"
    exit 1
fi

echo "=== Orangena ISO Structure Verification ==="
echo "ISO: $ISO_PATH"
echo "Size: $(du -h "$ISO_PATH" | cut -f1)"
echo ""

# Create mount point and mount ISO
mkdir -p "$MOUNT_POINT"
echo "Mounting ISO..."
if ! sudo mount -o loop,ro "$ISO_PATH" "$MOUNT_POINT"; then
    echo "ERROR: Failed to mount ISO"
    exit 1
fi

# Cleanup function
cleanup() {
    echo "Unmounting..."
    sudo umount "$MOUNT_POINT" 2>/dev/null || true
    rmdir "$MOUNT_POINT" 2>/dev/null || true
}
trap cleanup EXIT

echo ""
echo "=== 1. Checking UEFI bootloader files ==="
if [ -f "$MOUNT_POINT/EFI/BOOT/BOOTx64.EFI" ]; then
    echo "✅ BOOTx64.EFI found ($(du -h "$MOUNT_POINT/EFI/BOOT/BOOTx64.EFI" | cut -f1))"
else
    echo "❌ BOOTx64.EFI MISSING"
    EXIT_CODE=1
fi

if [ -f "$MOUNT_POINT/EFI/BOOT/BOOTIA32.EFI" ]; then
    echo "✅ BOOTIA32.EFI found ($(du -h "$MOUNT_POINT/EFI/BOOT/BOOTIA32.EFI" | cut -f1))"
else
    echo "⚠️  BOOTIA32.EFI missing (optional for x86-64 only)"
fi

if [ -f "$MOUNT_POINT/EFI/boot.cat" ]; then
    echo "✅ El Torito boot catalog found"
else
    echo "❌ El Torito boot.cat MISSING"
    EXIT_CODE=1
fi

echo ""
echo "=== 2. Checking kernel and initramfs location ==="
KERNEL_PATH=""
INITRAMFS_PATH=""

# Check mkarchiso directory (expected)
if [ -f "$MOUNT_POINT/mkarchiso/boot/x86_64/vmlinuz-linux" ]; then
    KERNEL_PATH="mkarchiso/boot/x86_64"
    echo "✅ Kernel found at /$KERNEL_PATH/vmlinuz-linux"
elif [ -f "$MOUNT_POINT/arch/boot/x86_64/vmlinuz-linux" ]; then
    KERNEL_PATH="arch/boot/x86_64"
    echo "⚠️  Kernel found at /$KERNEL_PATH/vmlinuz-linux (non-standard)"
else
    echo "❌ Kernel NOT FOUND"
    EXIT_CODE=1
fi

if [ -f "$MOUNT_POINT/mkarchiso/boot/x86_64/initramfs-linux.img" ]; then
    INITRAMFS_PATH="mkarchiso/boot/x86_64"
    echo "✅ Initramfs found at /$INITRAMFS_PATH/initramfs-linux.img"
elif [ -f "$MOUNT_POINT/arch/boot/x86_64/initramfs-linux.img" ]; then
    INITRAMFS_PATH="arch/boot/x86_64"
    echo "⚠️  Initramfs found at /$INITRAMFS_PATH/initramfs-linux.img (non-standard)"
else
    echo "❌ Initramfs NOT FOUND"
    EXIT_CODE=1
fi

echo ""
echo "=== 3. Checking GRUB configuration ==="
if [ -f "$MOUNT_POINT/boot/grub/grub.cfg" ]; then
    echo "✅ GRUB config found at /boot/grub/grub.cfg"
    echo ""
    echo "--- GRUB Configuration ---"
    grep -E "linux|initrd" "$MOUNT_POINT/boot/grub/grub.cfg" | grep -v "^#" | head -10
    echo "--------------------------"
    echo ""
    
    # Verify paths match
    if [ -n "$KERNEL_PATH" ]; then
        if grep -q "linux /$KERNEL_PATH/vmlinuz-linux" "$MOUNT_POINT/boot/grub/grub.cfg"; then
            echo "✅ GRUB kernel path matches actual location"
        else
            echo "❌ GRUB kernel path MISMATCH"
            echo "   Expected: /$KERNEL_PATH/vmlinuz-linux"
            echo "   GRUB config references different path"
            EXIT_CODE=1
        fi
    fi
    
    if [ -n "$INITRAMFS_PATH" ]; then
        if grep -q "initrd /$INITRAMFS_PATH/initramfs-linux.img" "$MOUNT_POINT/boot/grub/grub.cfg"; then
            echo "✅ GRUB initramfs path matches actual location"
        else
            echo "❌ GRUB initramfs path MISMATCH"
            echo "   Expected: /$INITRAMFS_PATH/initramfs-linux.img"
            echo "   GRUB config references different path"
            EXIT_CODE=1
        fi
    fi
else
    echo "❌ GRUB config MISSING at /boot/grub/grub.cfg"
    EXIT_CODE=1
fi

echo ""
echo "=== 4. Checking archisobasedir parameter ==="
if [ -f "$MOUNT_POINT/boot/grub/grub.cfg" ]; then
    ARCHISO_BASEDIR=$(grep -oP 'archisobasedir=\K\w+' "$MOUNT_POINT/boot/grub/grub.cfg" | head -1)
    if [ -n "$ARCHISO_BASEDIR" ]; then
        echo "Found archisobasedir=$ARCHISO_BASEDIR"
        
        # Check if directory exists
        if [ -d "$MOUNT_POINT/$ARCHISO_BASEDIR" ]; then
            echo "✅ Directory /$ARCHISO_BASEDIR/ exists"
        else
            echo "❌ Directory /$ARCHISO_BASEDIR/ MISSING"
            echo "   This will cause boot failure!"
            EXIT_CODE=1
        fi
        
        # Verify it matches kernel location
        if [ "$ARCHISO_BASEDIR" = "$(dirname "$(dirname "$KERNEL_PATH")")" ]; then
            echo "✅ archisobasedir matches kernel location"
        else
            echo "⚠️  archisobasedir ($ARCHISO_BASEDIR) may not match kernel location ($KERNEL_PATH)"
        fi
    else
        echo "⚠️  archisobasedir parameter not found in GRUB config"
    fi
fi

echo ""
echo "=== 5. Summary ==="
if [ $EXIT_CODE -eq 0 ]; then
    echo "✅ ALL CHECKS PASSED - ISO should boot correctly"
else
    echo "❌ SOME CHECKS FAILED - ISO may not boot properly"
    echo ""
    echo "Common fixes:"
    echo "1. Ensure distro/archiso/profile/grub/grub.cfg has correct paths"
    echo "2. Rebuild ISO with: ./scripts/build-iso.sh"
    echo "3. Run this verification script again"
fi

exit $EXIT_CODE
