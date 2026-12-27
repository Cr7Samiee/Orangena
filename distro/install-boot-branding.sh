#!/bin/bash
# Orangena Boot Branding Installation Script
# Installs GRUB theme, Plymouth splash, and SDDM login theme

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

echo -e "${ORANGE}╔════════════════════════════════════════╗${NC}"
echo -e "${ORANGE}║   Orangena Boot Branding Installer    ║${NC}"
echo -e "${ORANGE}╚════════════════════════════════════════╝${NC}"
echo ""

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}✗ This script must be run as root or with sudo${NC}"
    exit 1
fi

# Verify source files exist
echo -e "${ORANGE}→${NC} Checking source files..."

if [ ! -d "$SCRIPT_DIR/grub/orangena-theme" ]; then
    echo -e "${RED}✗ GRUB theme not found at $SCRIPT_DIR/grub/orangena-theme${NC}"
    exit 1
fi

if [ ! -d "$SCRIPT_DIR/plymouth/orangena" ]; then
    echo -e "${RED}✗ Plymouth theme not found at $SCRIPT_DIR/plymouth/orangena${NC}"
    exit 1
fi

if [ ! -f "$PROJECT_ROOT/desktop/sddm/main.qml" ]; then
    echo -e "${RED}✗ SDDM theme not found at $PROJECT_ROOT/desktop/sddm/${NC}"
    exit 1
fi

echo -e "${GREEN}✓ All source files found${NC}"
echo ""

# 1. Install GRUB Theme
echo -e "${ORANGE}→${NC} Installing GRUB theme..."

mkdir -p /boot/grub/themes
cp -r "$SCRIPT_DIR/grub/orangena-theme" /boot/grub/themes/

# Backup GRUB config
if [ -f /etc/default/grub ]; then
    cp /etc/default/grub /etc/default/grub.backup.$(date +%Y%m%d-%H%M%S)
    echo -e "  ${GREEN}✓ Backed up /etc/default/grub${NC}"
fi

# Update or add GRUB theme settings
if grep -q "^GRUB_THEME=" /etc/default/grub; then
    sed -i 's|^GRUB_THEME=.*|GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"|' /etc/default/grub
else
    echo 'GRUB_THEME="/boot/grub/themes/orangena-theme/theme.txt"' >> /etc/default/grub
fi

if grep -q "^GRUB_GFXMODE=" /etc/default/grub; then
    sed -i 's|^GRUB_GFXMODE=.*|GRUB_GFXMODE=1024x768|' /etc/default/grub
else
    echo 'GRUB_GFXMODE=1024x768' >> /etc/default/grub
fi

if grep -q "^GRUB_GFXPAYLOAD_LINUX=" /etc/default/grub; then
    sed -i 's|^GRUB_GFXPAYLOAD_LINUX=.*|GRUB_GFXPAYLOAD_LINUX=keep|' /etc/default/grub
else
    echo 'GRUB_GFXPAYLOAD_LINUX=keep' >> /etc/default/grub
fi

if ! grep -q "^GRUB_TERMINAL_OUTPUT=" /etc/default/grub; then
    echo 'GRUB_TERMINAL_OUTPUT="gfxterm"' >> /etc/default/grub
fi

# Regenerate GRUB config
if [ -f /boot/grub/grub.cfg ]; then
    grub-mkconfig -o /boot/grub/grub.cfg > /dev/null 2>&1
    echo -e "${GREEN}✓ GRUB theme installed and configured${NC}"
else
    echo -e "${ORANGE}⚠ GRUB config not found, skipping regeneration${NC}"
fi

echo ""

# 2. Install Plymouth Theme
echo -e "${ORANGE}→${NC} Installing Plymouth theme..."

if command -v plymouth &> /dev/null; then
    cp -r "$SCRIPT_DIR/plymouth/orangena" /usr/share/plymouth/themes/
    
    plymouth-set-default-theme orangena
    
    # Rebuild initramfs
    if command -v mkinitcpio &> /dev/null; then
        echo -e "  ${ORANGE}→ Rebuilding initramfs (this may take a moment)...${NC}"
        mkinitcpio -P > /dev/null 2>&1
        echo -e "${GREEN}✓ Plymouth theme installed (Arch/Manjaro)${NC}"
    elif command -v update-initramfs &> /dev/null; then
        echo -e "  ${ORANGE}→ Rebuilding initramfs (this may take a moment)...${NC}"
        update-initramfs -u > /dev/null 2>&1
        echo -e "${GREEN}✓ Plymouth theme installed (Debian/Ubuntu)${NC}"
    elif command -v dracut &> /dev/null; then
        echo -e "  ${ORANGE}→ Rebuilding initramfs (this may take a moment)...${NC}"
        dracut -f > /dev/null 2>&1
        echo -e "${GREEN}✓ Plymouth theme installed (Fedora)${NC}"
    else
        echo -e "${ORANGE}⚠ Could not detect initramfs tool, please rebuild manually${NC}"
    fi
    
    # Ensure kernel parameters include quiet splash
    if grep -q "GRUB_CMDLINE_LINUX_DEFAULT" /etc/default/grub; then
        if ! grep "GRUB_CMDLINE_LINUX_DEFAULT" /etc/default/grub | grep -q "quiet"; then
            sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="\(.*\)"/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash \1"/' /etc/default/grub
            grub-mkconfig -o /boot/grub/grub.cfg > /dev/null 2>&1
            echo -e "  ${GREEN}✓ Added 'quiet splash' to kernel parameters${NC}"
        fi
    fi
else
    echo -e "${ORANGE}⚠ Plymouth not found, skipping Plymouth installation${NC}"
fi

echo ""

# 3. Install SDDM Theme
echo -e "${ORANGE}→${NC} Installing SDDM theme..."

if command -v sddm &> /dev/null; then
    mkdir -p /usr/share/sddm/themes/orangena
    cp "$PROJECT_ROOT/desktop/sddm/"* /usr/share/sddm/themes/orangena/
    
    # Configure SDDM
    if [ ! -f /etc/sddm.conf ]; then
        cat > /etc/sddm.conf << EOF
[Theme]
Current=orangena
CursorTheme=breeze_cursor
EOF
        echo -e "${GREEN}✓ Created /etc/sddm.conf${NC}"
    else
        # Backup existing config
        cp /etc/sddm.conf /etc/sddm.conf.backup.$(date +%Y%m%d-%H%M%S)
        
        # Update theme setting
        if grep -q "^\[Theme\]" /etc/sddm.conf; then
            if grep -q "^Current=" /etc/sddm.conf; then
                sed -i 's/^Current=.*/Current=orangena/' /etc/sddm.conf
            else
                sed -i '/^\[Theme\]/a Current=orangena' /etc/sddm.conf
            fi
        else
            cat >> /etc/sddm.conf << EOF

[Theme]
Current=orangena
EOF
        fi
        echo -e "${GREEN}✓ Updated /etc/sddm.conf${NC}"
    fi
    
    echo -e "${GREEN}✓ SDDM theme installed and configured${NC}"
else
    echo -e "${ORANGE}⚠ SDDM not found, skipping SDDM installation${NC}"
fi

echo ""
echo -e "${GREEN}╔════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║     Installation Complete! 🍊          ║${NC}"
echo -e "${GREEN}╚════════════════════════════════════════╝${NC}"
echo ""
echo "The white orbital O logo will now appear at:"
echo -e "  ${ORANGE}●${NC} GRUB bootloader menu"
echo -e "  ${ORANGE}●${NC} Plymouth boot splash"
echo -e "  ${ORANGE}●${NC} SDDM login screen"
echo ""
echo -e "${ORANGE}→${NC} Reboot to see the changes: ${GREEN}sudo reboot${NC}"
echo ""

# Offer to reboot
read -p "Would you like to reboot now? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${ORANGE}→${NC} Rebooting..."
    reboot
else
    echo -e "${GREEN}✓${NC} Installation complete. Reboot when ready."
fi
