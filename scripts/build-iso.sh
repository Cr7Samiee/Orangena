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

# qt6-multimedia is a virtual package with multiple providers (ffmpeg/gstreamer);
# pacman prompts interactively even with --noconfirm. Pin the ffmpeg provider.
sed -i 's/^qt6-multimedia$/qt6-multimedia-ffmpeg/' "$PROFILE_DIR/packages.x86_64"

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

# Remove installed-system duplicates from the profile copy — these must come from
# packages, not from the live-media overlay (distro/README.md rule #1).
# Operate only on $PROFILE_DIR so the git working tree is never mutated.
rm -f "$PROFILE_DIR/airootfs/etc/skel/.config/kdeglobals"
rm -f "$PROFILE_DIR/airootfs/etc/skel/.config/autostart/orangena-apply-theme.desktop"
rm -f "$PROFILE_DIR/airootfs/etc/sddm.conf.d/orangena.conf"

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

# Live user 'orangena' is created by the Archiso-supported pacman hook
# airootfs/etc/pacman.d/hooks/50-orangena-live-user.hook, which runs as a
# PostTransaction hook after base/shadow/systemd-sysusers have created the
# standard groups during package installation. The hook calls
# /usr/local/bin/orangena-live-user-setup to create the user with UID 1000,
# add it to wheel/video/audio/input/storage, set the live + root passwords
# and enforce the sudoers permissions.
#
# Do not append to /etc/passwd, /etc/group or /etc/shadow here: airootfs is
# copied *before* packages are installed, so those files do not yet contain
# wheel/video/etc. when this script runs.
mkdir -p "$PROFILE_DIR/airootfs/home/orangena/.config/autostart"
cat > "$PROFILE_DIR/airootfs/home/orangena/.config/autostart/orangena-apply-theme.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Apply Orangena Theme
Exec=sh -c 'if [ ! -f "$HOME/.config/.orangena-themed" ]; then plasma-apply-lookandfeel --resetLayout -a org.orangena.theme && touch "$HOME/.config/.orangena-themed"; fi'
OnlyShowIn=KDE;
X-KDE-autostart-phase=1
EOF

# Ensure static live-user assets have correct ownership/permissions inside the ISO.
if [ -f "$PROFILE_DIR/profiledef.sh" ] && ! grep -q '"/etc/sudoers.d/orangena"' "$PROFILE_DIR/profiledef.sh"; then
    sed -i 's|^file_permissions=(|file_permissions=(\n  ["/home/orangena"]="1000:1000:0750"\n  ["/home/orangena/.config"]="1000:1000:0750"\n  ["/home/orangena/.config/autostart"]="1000:1000:0750"\n  ["/etc/sudoers.d/orangena"]="0:0:0440"\n  ["/usr/local/bin/orangena-live-user-setup"]="0:0:0755"|' "$PROFILE_DIR/profiledef.sh"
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

echo "=== 4. Validating Archiso profile ==="
LIVE_SETUP="$PROFILE_DIR/airootfs/usr/local/bin/orangena-live-user-setup"
LIVE_HOOK="$PROFILE_DIR/airootfs/etc/pacman.d/hooks/50-orangena-live-user.hook"
LIVE_SUDOERS="$PROFILE_DIR/airootfs/etc/sudoers.d/orangena"
for required in "$LIVE_SETUP" "$LIVE_HOOK" "$LIVE_SUDOERS"; do
    if [ ! -f "$required" ]; then
        echo "ERROR: missing required live-media file: $required" >&2
        exit 1
    fi
done
sh -n "$LIVE_SETUP"
grep -q '^%wheel ALL=(ALL:ALL) ALL$' "$LIVE_SUDOERS"
if grep -q 'NOPASSWD' "$LIVE_SUDOERS"; then
    echo "ERROR: NOPASSWD rule found in live sudoers drop-in" >&2
    exit 1
fi
if command -v visudo >/dev/null 2>&1; then
    visudo -cf "$LIVE_SUDOERS"
else
    echo "WARNING: visudo not found; basic sudoers content checks only"
fi
grep -q '^Exec = /usr/local/bin/orangena-live-user-setup$' "$LIVE_HOOK"
grep -q '^Depends = shadow$' "$LIVE_HOOK"
grep -q '^Target = base$' "$LIVE_HOOK"
grep -q '^# remove from airootfs!' "$LIVE_HOOK"
grep -q '^flatpak$' "$PROFILE_DIR/packages.x86_64"
grep -q '^discover$' "$PROFILE_DIR/packages.x86_64"
if [ ! -f "$REPO_ROOT/desktop/theme/flatpak/flathub.flatpakrepo" ]; then
    echo "ERROR: Flathub remote file missing from orangena-theme source" >&2
    exit 1
fi
grep -q '^\[Flatpak Repo\]$' "$REPO_ROOT/desktop/theme/flatpak/flathub.flatpakrepo"
grep -q '^Url=https://dl.flathub.org/repo/$' "$REPO_ROOT/desktop/theme/flatpak/flathub.flatpakrepo"

# systemd: the live desktop target must reach the SDDM display manager.
if [ -L "$PROFILE_DIR/airootfs/etc/systemd/system/default.target" ]; then
    [ "$(readlink "$PROFILE_DIR/airootfs/etc/systemd/system/default.target")" = "/usr/lib/systemd/system/graphical.target" ] \
        || { echo "ERROR: default.target does not point to graphical.target" >&2; exit 1; }
fi
if [ -L "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service" ]; then
    [ "$(readlink "$PROFILE_DIR/airootfs/etc/systemd/system/display-manager.service")" = "/usr/lib/systemd/system/sddm.service" ] \
        || { echo "ERROR: display-manager.service does not point to sddm.service" >&2; exit 1; }
fi
echo "Profile validation passed."

echo "=== 5. Preserving previous ISO(s) ==="
BACKUP_DIR="$OUT_DIR/backups/$(date -u +%Y%m%dT%H%M%SZ)"
shopt -s nullglob
previous_iso=("$OUT_DIR"/orangena-*.iso "$OUT_DIR"/orangena-*.iso.sha256)
if [ ${#previous_iso[@]} -gt 0 ]; then
    mkdir -p "$BACKUP_DIR"
    mv "${previous_iso[@]}" "$BACKUP_DIR/"
    echo "Previous ISO(s) preserved in $BACKUP_DIR"
fi
shopt -u nullglob

echo "=== 6. Building ISO with mkarchiso ==="
# mkarchiso calls pacstrap, which prompts interactively for virtual package
# providers (iptables/iptables-legacy, jack2/pipewire-jack, etc.). Pipe answers
# so the build is fully non-interactive.
printf '1\n1\n1\n1\n1\n1\n1\n1\n' | sudo mkarchiso -v -w "$WORK_DIR/work" -o "$OUT_DIR" "$PROFILE_DIR"

echo "=== 7. Generating SHA-256 checksum ==="
(cd "$OUT_DIR" && sha256sum orangena-0.1-x86_64.iso > orangena-0.1-x86_64.iso.sha256)

echo "=== 8. Verifying live ISO configuration ==="
"$REPO_ROOT/scripts/verify-live-iso.sh" "$OUT_DIR/orangena-0.1-x86_64.iso"

ls -lh "$OUT_DIR"
