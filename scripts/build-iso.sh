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
    "desktop/theme"
    "desktop/sddm"
    "desktop/plasmoids/orangena-island"
    "desktop/plasmoids/orangena-dock"
    "desktop/plasmoids/orangena-overview"
    "desktop/apps/orangena-assistant"
    "desktop/apps/orangena-recovery"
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
sudo rm -rf "$WORK_DIR"
mkdir -p "$WORK_DIR" "$OUT_DIR"
cp -r "$RELENG_DIR" "$PROFILE_DIR"

# Merge Orangena package list + Orangena custom packages (and remove conflicting -nox guest pkg)
sed -i '/^virtualbox-guest-utils-nox$/d' "$PROFILE_DIR/packages.x86_64"
cat "$REPO_ROOT/distro/archiso/profile/packages.x86_64" >> "$PROFILE_DIR/packages.x86_64"
for pkg in orangena-theme orangena-sddm orangena-plasmoid-island orangena-plasmoid-dock orangena-plasmoid-overview orangena-assistant orangena-recovery; do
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

# Copy airootfs overlays and boot branding (GRUB + Plymouth)
cp -a "$REPO_ROOT/distro/archiso/profile/airootfs/." "$PROFILE_DIR/airootfs/"
mkdir -p "$PROFILE_DIR/airootfs/boot/grub/themes" "$PROFILE_DIR/airootfs/usr/share/plymouth/themes"
cp -r "$REPO_ROOT/distro/grub/orangena-theme" "$PROFILE_DIR/airootfs/boot/grub/themes/"
cp -r "$REPO_ROOT/distro/plymouth/orangena" "$PROFILE_DIR/airootfs/usr/share/plymouth/themes/"

# Enable SDDM and NetworkManager in live ISO
mkdir -p "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants"
ln -sf /usr/lib/systemd/system/NetworkManager.service \
    "$PROFILE_DIR/airootfs/etc/systemd/system/multi-user.target.wants/NetworkManager.service"
ln -sf /usr/lib/systemd/system/sddm.service \
    "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service"

echo "=== 4. Building ISO with mkarchiso ==="
sudo mkarchiso -v -w "$WORK_DIR/work" -o "$OUT_DIR" "$PROFILE_DIR"

echo "=== 5. Generating SHA-256 checksum ==="
(cd "$OUT_DIR" && sha256sum *.iso > orangena-0.1-x86_64.iso.sha256)
ls -lh "$OUT_DIR"
