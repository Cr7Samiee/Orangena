#!/usr/bin/env bash
set -euo pipefail

# Orangena Phase 3 Theme Installer
# Usage: ./scripts/install-theme.sh [--user | --system]

MODE="${1:---user}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [[ "$MODE" != "--user" && "$MODE" != "--system" ]]; then
    echo "Usage: $0 [--user | --system]"
    exit 1
fi

if [[ "$MODE" == "--system" && $EUID -ne 0 ]]; then
    echo "Error: --system requires root (run with sudo)."
    exit 1
fi

if [[ "$MODE" == "--user" ]]; then
    SHARE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}"
    CONF_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
else
    SHARE_DIR="/usr/share"
    CONF_DIR="/etc/xdg"
fi

echo "Installing Orangena theme in ${MODE} mode..."

mkdir -p \
    "$SHARE_DIR/color-schemes" \
    "$SHARE_DIR/plasma/look-and-feel/org.orangena.theme/contents/layouts" \
    "$SHARE_DIR/konsole" \
    "$SHARE_DIR/wallpapers/Orangena/contents/images" \
    "$CONF_DIR"

cp "$REPO_ROOT/desktop/theme/colors/orangena.colors" "$SHARE_DIR/color-schemes/orangena.colors"
cp "$REPO_ROOT/desktop/theme/metadata.desktop" "$SHARE_DIR/plasma/look-and-feel/org.orangena.theme/metadata.desktop"
cp "$REPO_ROOT/desktop/theme/plasma-layout.js" "$SHARE_DIR/plasma/look-and-feel/org.orangena.theme/contents/layouts/org.kde.plasma.desktop-layout.js"

# Konsole
cp "$REPO_ROOT/desktop/theme/konsole/Orangena.profile" "$SHARE_DIR/konsole/Orangena.profile"
cp "$REPO_ROOT/desktop/theme/konsole/OrangenaTerminal.colorscheme" "$SHARE_DIR/konsole/OrangenaTerminal.colorscheme"
cp "$REPO_ROOT/desktop/theme/konsole/konsole-custom.css" "$SHARE_DIR/konsole/konsole-custom.css"
cp "$REPO_ROOT/desktop/theme/konsole/orangena-fetch.sh" "$SHARE_DIR/konsole/orangena-fetch.sh"
chmod +x "$SHARE_DIR/konsole/orangena-fetch.sh"
cp "$REPO_ROOT/desktop/theme/konsole/orangena-shell.rc" "$SHARE_DIR/konsole/orangena-shell.rc"
cp "$REPO_ROOT/desktop/theme/konsole/konsolerc" "$CONF_DIR/konsolerc"

# Dolphin
cp "$REPO_ROOT/desktop/theme/dolphin/dolphinrc" "$CONF_DIR/dolphinrc"

# KWin Mac-style 3-dot Aurorae window decoration
mkdir -p "$SHARE_DIR/aurorae/themes/Orangena"
cp "$REPO_ROOT/desktop/theme/kwin/aurorae/Orangena/"* "$SHARE_DIR/aurorae/themes/Orangena/"
cp "$REPO_ROOT/desktop/theme/kwin/kwinrc" "$CONF_DIR/kwinrc"

# Wallpapers (default + full collection for Plasma Settings)
cp "$REPO_ROOT/desktop/theme/wallpaper/metadata.desktop" "$SHARE_DIR/wallpapers/Orangena/metadata.desktop"
if [[ -f "$REPO_ROOT/desktop/theme/wallpaper/contents/images/1920x1080.png" ]]; then
    cp "$REPO_ROOT/desktop/theme/wallpaper/contents/images/1920x1080.png" \
        "$SHARE_DIR/wallpapers/Orangena/contents/images/1920x1080.png"
fi
for wp in Orangena-Amber-Dunes Orangena-Obsidian-Waves Orangena-Porcelain-Light Orangena-Solar-Rings; do
    mkdir -p "$SHARE_DIR/wallpapers/$wp/contents/images"
    cp "$REPO_ROOT/desktop/theme/wallpapers/$wp/metadata.json" "$SHARE_DIR/wallpapers/$wp/metadata.json"
    cp "$REPO_ROOT/desktop/theme/wallpapers/$wp/contents/images/1920x1080.jpeg" \
        "$SHARE_DIR/wallpapers/$wp/contents/images/1920x1080.jpeg"
done

# Plasmoids
for p in orangena-island orangena-dock orangena-overview; do
    id="org.orangena.${p#orangena-}"
    dest="$SHARE_DIR/plasma/plasmoids/$id"
    mkdir -p "$dest/contents/ui"
    cp "$REPO_ROOT/desktop/plasmoids/$p/metadata.desktop" "$dest/metadata.desktop"
    cp "$REPO_ROOT/desktop/plasmoids/$p/metadata.json" "$dest/metadata.json"
    cp "$REPO_ROOT/desktop/plasmoids/$p/contents/ui/main.qml" "$dest/contents/ui/main.qml"
done

echo "Done! Installed color scheme, Konsole/Dolphin configs, wallpaper, and 3 plasmoids."
