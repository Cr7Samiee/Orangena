#!/usr/bin/env bash
set -euo pipefail

# Orangena Automated Package + ISO Builder (run inside orangena-builder VM)
# Usage: ./scripts/build-iso.sh

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOCAL_REPO="${ORANGENA_REPO_DIR:-$HOME/repo/orangena}"
WORK_DIR="${ORANGENA_WORK_DIR:-$HOME/archiso-work}"
OUT_DIR="${ORANGENA_OUT_DIR:-$HOME/out}"
RELENG_DIR="/usr/share/archiso/configs/releng"
PROFILE_DIR="$WORK_DIR/orangena-profile"

echo "=== 1. Building Orangena packages ==="
mkdir -p "$LOCAL_REPO"

PKG_DIRS=(
    "desktop/shared"
    "desktop/theme"
    "desktop/sddm"
    "desktop/plasmoids/orangena-island"
    "desktop/plasmoids/orangena-dock"
    "desktop/plasmoids/orangena-clock"
    "desktop/plasmoids/orangena-start"
    "desktop/plasmoids/orangena-overview"
    "desktop/apps/orangena-assistant"
    "desktop/apps/orangena-launcher"
    "desktop/apps/orangena-recovery"
    "desktop/apps/orangena-installer"
)

for dir in "${PKG_DIRS[@]}"; do
    echo "-> Building $dir"
    (
        cd "$REPO_ROOT/$dir"
        makepkg -df --noconfirm
        cp -f ./*.pkg.tar.zst "$LOCAL_REPO/"
    )
done

echo "=== 2. Updating [orangena] repository database ==="
repo-add "$LOCAL_REPO/orangena.db.tar.gz" "$LOCAL_REPO"/*.pkg.tar.zst

echo "=== 3. Preparing Archiso profile ==="
if [ -d "$WORK_DIR" ]; then
    sudo umount -Rl "$WORK_DIR/work/x86_64/airootfs/proc" "$WORK_DIR/work/x86_64/airootfs" 2>/dev/null || true
    sudo rm -rf "$WORK_DIR" 2>/dev/null || true
    if [ -d "$WORK_DIR" ]; then
        WORK_DIR="${WORK_DIR}-$(date +%s)"
        PROFILE_DIR="$WORK_DIR/orangena-profile"
        echo "Using fresh work dir: $WORK_DIR"
    fi
fi
mkdir -p "$WORK_DIR" "$OUT_DIR"
cp -r "$RELENG_DIR" "$PROFILE_DIR"

# Merge Orangena package list + Orangena custom packages (and remove conflicting -nox guest pkg)
sed -i '/^virtualbox-guest-utils-nox$/d' "$PROFILE_DIR/packages.x86_64"
cat "$REPO_ROOT/distro/archiso/profile/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"
for pkg in orangena-qml-components orangena-theme orangena-sddm orangena-plasmoid-island orangena-plasmoid-dock orangena-plasmoid-clock orangena-plasmoid-start orangena-plasmoid-overview orangena-assistant orangena-launcher orangena-recovery orangena-installer; do
    echo "$pkg" >> "$PROFILE_DIR/packages.x86_64"
done

# Register local [orangena] repo in profile pacman.conf
if ! grep -q '^\[orangena\]' "$PROFILE_DIR/pacman.conf"; then
    cat >> "$PROFILE_DIR/pacman.conf" <<EOF

[orangena]
SigLevel = Optional TrustAll
Server = file://$LOCAL_REPO
EOF
fi

# Remove installed-system duplicates from airootfs — these must come from packages,
# not from the live-media overlay (distro/README.md rule #1).
rm -f "$REPO_ROOT/distro/archiso/profile/airootfs/etc/skel/.config/kdeglobals"
rm -f "$REPO_ROOT/distro/archiso/profile/airootfs/etc/skel/.config/autostart/orangena-apply-theme.desktop"
rm -f "$REPO_ROOT/distro/archiso/profile/airootfs/etc/sddm.conf.d/orangena.conf"

# Copy airootfs overlays and boot branding (GRUB + Plymouth)
cp -a "$REPO_ROOT/distro/archiso/profile/airootfs/." "$PROFILE_DIR/airootfs/"

# Remove releng tty1 autologin so it does not conflict with SDDM
rm -f "$PROFILE_DIR/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"

# Inject 'plymouth' hook after 'udev' while preserving archiso live-boot hooks
MKINIT_ARCHISO="$PROFILE_DIR/airootfs/etc/mkinitcpio.conf.d/archiso.conf"
if [ -f "$MKINIT_ARCHISO" ]; then
    if ! grep -q '\bplymouth\b' "$MKINIT_ARCHISO"; then
        sed -i 's/\budev\b/udev plymouth/' "$MKINIT_ARCHISO"
    fi
elif [ -f "$PROFILE_DIR/airootfs/etc/mkinitcpio.conf" ]; then
    if ! grep -q '\bplymouth\b' "$PROFILE_DIR/airootfs/etc/mkinitcpio.conf"; then
        sed -i 's/\budev\b/udev plymouth/' "$PROFILE_DIR/airootfs/etc/mkinitcpio.conf"
    fi
fi

# Create live user 'orangena' (password: orangena) with sudo access for SDDM/Plasma
if ! grep -q '^orangena:' "$PROFILE_DIR/airootfs/etc/passwd" 2>/dev/null; then
    echo 'orangena:x:1000:1000:Orangena Live User:/home/orangena:/bin/bash' >> "$PROFILE_DIR/airootfs/etc/passwd"
fi
if ! grep -q '^orangena:' "$PROFILE_DIR/airootfs/etc/group" 2>/dev/null; then
    echo 'orangena:x:1000:' >> "$PROFILE_DIR/airootfs/etc/group"
fi
for grp in wheel video audio input storage; do
    if grep -q "^${grp}:" "$PROFILE_DIR/airootfs/etc/group" 2>/dev/null; then
        sed -i "/^${grp}:/ { /orangena/! s/\$/orangena/; s/:orangena$/:orangena/; s/\([^:]\)orangena$/\1,orangena/ }" "$PROFILE_DIR/airootfs/etc/group"
    fi
done
if ! grep -q '^orangena:' "$PROFILE_DIR/airootfs/etc/shadow" 2>/dev/null; then
    ORANGENA_HASH="$(openssl passwd -6 'orangena')"
    echo "orangena:${ORANGENA_HASH}:19800:0:99999:7:::" >> "$PROFILE_DIR/airootfs/etc/shadow"
fi
if [ -f "$PROFILE_DIR/airootfs/etc/gshadow" ] && ! grep -q '^orangena:' "$PROFILE_DIR/airootfs/etc/gshadow" 2>/dev/null; then
    echo 'orangena:!::' >> "$PROFILE_DIR/airootfs/etc/gshadow"
fi
mkdir -p "$PROFILE_DIR/airootfs/home/orangena/.config/autostart" "$PROFILE_DIR/airootfs/etc/sudoers.d"
cat > "$PROFILE_DIR/airootfs/home/orangena/.config/autostart/orangena-apply-theme.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Apply Orangena Theme
Exec=sh -c 'if [ ! -f "$HOME/.config/.orangena-themed" ]; then plasma-apply-lookandfeel --resetLayout -a org.orangena.theme && touch "$HOME/.config/.orangena-themed"; fi'
OnlyShowIn=KDE;
X-KDE-autostart-phase=1
EOF
cat > "$PROFILE_DIR/airootfs/etc/sudoers.d/orangena" <<'EOF'
orangena ALL=(ALL:ALL) NOPASSWD: ALL
%wheel ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 0440 "$PROFILE_DIR/airootfs/etc/sudoers.d/orangena"
if [ -f "$PROFILE_DIR/profiledef.sh" ] && ! grep -q '"/home/orangena"' "$PROFILE_DIR/profiledef.sh"; then
    sed -i 's|^file_permissions=(|file_permissions=(\n  ["/home/orangena"]="1000:1000:0750"\n  ["/home/orangena/.config"]="1000:1000:0750"\n  ["/home/orangena/.config/autostart"]="1000:1000:0750"\n  ["/etc/sudoers.d/orangena"]="0:0:0440"|' "$PROFILE_DIR/profiledef.sh"
fi

# Ensure UEFI systemd-boot entries include Plymouth splash + nomodeset for VirtualBox/Hyper-V compatibility
for entry in "$PROFILE_DIR"/efiboot/loader/entries/*.conf; do
    if [ -f "$entry" ]; then
        if ! grep -q '\bsplash\b' "$entry"; then
            sed -i '/^options / s/$/ quiet splash loglevel=3 vt.global_cursor_default=0/' "$entry"
        fi
        if ! grep -q '\bnomodeset\b' "$entry"; then
            sed -i '/^options / s/$/ nomodeset/' "$entry"
        fi
    fi
done

# Copy Plymouth theme to installed system location
mkdir -p "$PROFILE_DIR/airootfs/usr/share/plymouth/themes"
cp -r "$REPO_ROOT/distro/plymouth/orangena" "$PROFILE_DIR/airootfs/usr/share/plymouth/themes/"

# Copy GRUB theme to boot partition (for ISO's own GRUB menu)
mkdir -p "$PROFILE_DIR/grub/themes" "$PROFILE_DIR/efiboot/loader/grub/themes"
cp -r "$REPO_ROOT/distro/grub/orangena-theme" "$PROFILE_DIR/grub/themes/" 2>/dev/null || true
cp -r "$REPO_ROOT/distro/grub/orangena-theme" "$PROFILE_DIR/efiboot/loader/grub/themes/" 2>/dev/null || true

# Also copy to airootfs for installed system
mkdir -p "$PROFILE_DIR/airootfs/boot/grub/themes"
cp -r "$REPO_ROOT/distro/grub/orangena-theme" "$PROFILE_DIR/airootfs/boot/grub/themes/"

# Copy custom GRUB configuration with correct paths
mkdir -p "$PROFILE_DIR/grub"
cp "$REPO_ROOT/distro/archiso/profile/grub/grub.cfg" "$PROFILE_DIR/grub/"

# Embed the built [orangena] repository into the live ISO so that
# the live session and archinstall can resolve Orangena packages.
# The target system's pacman.conf is cleaned up by post-install custom commands.
mkdir -p "$PROFILE_DIR/airootfs/opt/orangena/repo"
cp -f "$LOCAL_REPO"/*.pkg.tar.zst "$PROFILE_DIR/airootfs/opt/orangena/repo/"
cp -f "$LOCAL_REPO"/orangena.db* "$PROFILE_DIR/airootfs/opt/orangena/repo/" 2>/dev/null || true
cp -f "$LOCAL_REPO"/orangena.files* "$PROFILE_DIR/airootfs/opt/orangena/repo/" 2>/dev/null || true

# Live ISO pacman.conf must point at the embedded repo (file:///opt/orangena/repo),
# not at the builder's $LOCAL_REPO which does not exist inside the ISO.
cat > "$PROFILE_DIR/airootfs/etc/pacman.conf" <<'EOF'
[options]
HoldPkg     = pacman glibc
Architecture = auto
Color
ILoveCandy
ParallelDownloads = 5

[core]
Include = /etc/pacman.d/mirrorlist

[extra]
Include = /etc/pacman.d/mirrorlist

[orangena]
SigLevel = Optional TrustAll
Server = file:///opt/orangena/repo
EOF

# Ensure output ISO is named orangena-0.1-x86_64.iso
if [ -f "$PROFILE_DIR/profiledef.sh" ]; then
    sed -i 's/^iso_name=.*/iso_name="orangena"/' "$PROFILE_DIR/profiledef.sh"
    sed -i 's/^iso_version=.*/iso_version="0.1"/' "$PROFILE_DIR/profiledef.sh"
fi

echo "=== 4. Building ISO with mkarchiso ==="
sudo mkarchiso -v -w "$WORK_DIR/work" -o "$OUT_DIR" "$PROFILE_DIR"

echo "=== 5. Generating SHA-256 checksum ==="
(cd "$OUT_DIR" && sha256sum *.iso > orangena-0.1-x86_64.iso.sha256)
ls -lh "$OUT_DIR"
