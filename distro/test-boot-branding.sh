#!/bin/bash
# Orangena Boot Branding Test Script
# Verifies that all boot branding components are properly installed

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
ORANGE='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${ORANGE}╔════════════════════════════════════════╗${NC}"
echo -e "${ORANGE}║   Orangena Boot Branding Test         ║${NC}"
echo -e "${ORANGE}╚════════════════════════════════════════╝${NC}"
echo ""

ERRORS=0
WARNINGS=0

# Test function
test_file() {
    local file=$1
    local description=$2
    
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $description"
        echo -e "  ${BLUE}→${NC} $file"
    else
        echo -e "${RED}✗${NC} $description"
        echo -e "  ${RED}→${NC} Missing: $file"
        ((ERRORS++))
    fi
}

test_config() {
    local file=$1
    local pattern=$2
    local description=$3
    
    if [ -f "$file" ]; then
        if grep -q "$pattern" "$file"; then
            echo -e "${GREEN}✓${NC} $description"
        else
            echo -e "${ORANGE}⚠${NC} $description"
            echo -e "  ${ORANGE}→${NC} Pattern not found in $file: $pattern"
            ((WARNINGS++))
        fi
    else
        echo -e "${RED}✗${NC} $description"
        echo -e "  ${RED}→${NC} Config file not found: $file"
        ((ERRORS++))
    fi
}

# 1. GRUB Theme Tests
echo -e "${ORANGE}═══ GRUB Bootloader Theme ═══${NC}"
echo ""

test_file "/boot/grub/themes/orangena-theme/theme.txt" "GRUB theme configuration"
test_file "/boot/grub/themes/orangena-theme/logo.png" "GRUB logo (128x128)"
test_file "/boot/grub/themes/orangena-theme/background.png" "GRUB background"
test_config "/etc/default/grub" "GRUB_THEME.*orangena-theme" "GRUB theme configured"
test_config "/etc/default/grub" "GRUB_GFXMODE" "GRUB graphics mode set"

if [ -f "/boot/grub/grub.cfg" ]; then
    if grep -q "orangena-theme" "/boot/grub/grub.cfg"; then
        echo -e "${GREEN}✓${NC} GRUB config references theme"
    else
        echo -e "${ORANGE}⚠${NC} GRUB config may need regeneration"
        echo -e "  ${ORANGE}→${NC} Run: sudo grub-mkconfig -o /boot/grub/grub.cfg"
        ((WARNINGS++))
    fi
fi

echo ""

# 2. Plymouth Theme Tests
echo -e "${ORANGE}═══ Plymouth Boot Splash ═══${NC}"
echo ""

if command -v plymouth &> /dev/null; then
    test_file "/usr/share/plymouth/themes/orangena/orangena.plymouth" "Plymouth theme metadata"
    test_file "/usr/share/plymouth/themes/orangena/orangena.script" "Plymouth animation script"
    test_file "/usr/share/plymouth/themes/orangena/logo.png" "Plymouth logo (192x192)"
    test_file "/usr/share/plymouth/themes/orangena/spinner.png" "Plymouth spinner"
    
    # Check if theme is set as default
    CURRENT_THEME=$(plymouth-set-default-theme 2>/dev/null)
    if [ "$CURRENT_THEME" = "orangena" ]; then
        echo -e "${GREEN}✓${NC} Plymouth default theme is 'orangena'"
    else
        echo -e "${ORANGE}⚠${NC} Plymouth default theme is '$CURRENT_THEME' (expected 'orangena')"
        echo -e "  ${ORANGE}→${NC} Run: sudo plymouth-set-default-theme orangena"
        ((WARNINGS++))
    fi
    
    # Check kernel parameters
    test_config "/etc/default/grub" "quiet.*splash\|splash.*quiet" "Kernel parameters include 'quiet splash'"
    
else
    echo -e "${ORANGE}⚠${NC} Plymouth not installed on this system"
    ((WARNINGS++))
fi

echo ""

# 3. SDDM Theme Tests
echo -e "${ORANGE}═══ SDDM Login Screen ═══${NC}"
echo ""

if command -v sddm &> /dev/null; then
    test_file "/usr/share/sddm/themes/orangena/main.qml" "SDDM theme QML"
    test_file "/usr/share/sddm/themes/orangena/theme.conf" "SDDM theme config"
    test_file "/usr/share/sddm/themes/orangena/logo-white.png" "SDDM logo (120x120)"
    
    test_config "/etc/sddm.conf" "Current=orangena" "SDDM theme configured"
    
    # Test if sddm-greeter can be tested
    if command -v sddm-greeter &> /dev/null; then
        echo -e "${BLUE}ℹ${NC} You can test SDDM theme with:"
        echo -e "  ${BLUE}→${NC} sddm-greeter --test-mode --theme /usr/share/sddm/themes/orangena"
    fi
    
else
    echo -e "${ORANGE}⚠${NC} SDDM not installed on this system"
    ((WARNINGS++))
fi

echo ""

# 4. Source Files Check
echo -e "${ORANGE}═══ Source Files ═══${NC}"
echo ""

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

test_file "$PROJECT_ROOT/branding/reference/icon-mark-white.png" "Original white logo (1024x1024)"
test_file "$PROJECT_ROOT/desktop/sddm/logo-white.png" "SDDM logo source (120x120)"
test_file "$SCRIPT_DIR/grub/orangena-theme/logo.png" "GRUB logo source (128x128)"
test_file "$SCRIPT_DIR/plymouth/orangena/logo.png" "Plymouth logo source (192x192)"

echo ""

# Summary
echo -e "${ORANGE}╔════════════════════════════════════════╗${NC}"
echo -e "${ORANGE}║            Test Summary                ║${NC}"
echo -e "${ORANGE}╚════════════════════════════════════════╝${NC}"
echo ""

if [ $ERRORS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ All tests passed!${NC}"
    echo ""
    echo "The white orbital O logo is configured for:"
    echo -e "  ${ORANGE}●${NC} GRUB bootloader menu"
    echo -e "  ${ORANGE}●${NC} Plymouth boot splash"
    echo -e "  ${ORANGE}●${NC} SDDM login screen"
    echo ""
    echo -e "${GREEN}→${NC} Reboot to see the boot branding in action!"
elif [ $ERRORS -eq 0 ]; then
    echo -e "${ORANGE}⚠ Tests completed with $WARNINGS warning(s)${NC}"
    echo ""
    echo "Some components may need manual configuration."
    echo "Review the warnings above for details."
else
    echo -e "${RED}✗ Tests completed with $ERRORS error(s) and $WARNINGS warning(s)${NC}"
    echo ""
    echo "Boot branding is not fully installed."
    echo -e "${ORANGE}→${NC} Run the installation script: sudo ./install-boot-branding.sh"
fi

echo ""
exit $ERRORS
