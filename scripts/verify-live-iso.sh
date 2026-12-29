#!/usr/bin/env bash
set -euo pipefail

# Verify the live-system account, sudo, Flatpak/Flathub and package contents
# of a built Orangena ISO without booting it.
# Usage: ./scripts/verify-live-iso.sh <path-to-iso>

ISO_PATH="${1:-$HOME/out/orangena-0.1-x86_64.iso}"
TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/orangena-iso-verify.XXXXXX")"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT

if [ ! -f "$ISO_PATH" ]; then
    echo "ERROR: ISO file not found: $ISO_PATH" >&2
    exit 1
fi
for tool in xorriso unsquashfs; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "ERROR: required tool '$tool' not found" >&2
        exit 1
    fi
done

echo "=== Orangena live ISO configuration verification ==="
echo "ISO: $ISO_PATH"

SFS_REL=""
for candidate in /arch/x86_64/airootfs.sfs /arch/airootfs.sfs; do
    if xorriso -osirrox on -indev "$ISO_PATH" -find "$candidate" 2>/dev/null | grep -qF "'$candidate'"; then
        SFS_REL="$candidate"
        break
    fi
done
if [ -z "$SFS_REL" ]; then
    echo "ERROR: airootfs.sfs not found in ISO" >&2
    exit 1
fi

xorriso -osirrox on -indev "$ISO_PATH" -extract "$SFS_REL" "$TMP_DIR/airootfs.sfs" >/dev/null 2>&1
SFS="$TMP_DIR/airootfs.sfs"

FAILURES=0
pass() { echo "PASS: $*"; }
fail() { echo "FAIL: $*"; FAILURES=$((FAILURES + 1)); }

entry_info() {
    local path="$1"
    { unsquashfs -ll "$SFS" "$path" 2>/dev/null || true; } \
        | awk -v p="squashfs-root/$path" '$NF == p { print; exit }'
}

file_exists() {
    local path="$1"
    [ -n "$(entry_info "$path")" ]
}

read_sfs() {
    local path="$1"
    unsquashfs -no-xattrs -cat "$SFS" "$path" 2>/dev/null
}

# --- Live user / groups / passwords -----------------------------------------
if read_sfs etc/passwd | grep -q '^orangena:x:1000:1000:'; then
    pass "live user 'orangena' exists with UID/GID 1000"
else
    fail "live user 'orangena' missing or has wrong UID/GID"
fi

for grp in wheel video audio input storage; do
    members="$(read_sfs etc/group | awk -F: -v g="$grp" '$1 == g { print $4; exit }')"
    case ",${members}," in
        *,orangena,*)
            pass "orangena is a member of group '$grp'"
            ;;
        *)
            fail "orangena is NOT a member of group '$grp' (members: '${members}')"
            ;;
    esac
done

for user in root orangena; do
    hash="$(read_sfs etc/shadow | awk -F: -v u="$user" '$1 == u { print $2; exit }')"
    case "$hash" in
        ''|'!'*|'*'*)
            fail "$user password is empty or locked"
            ;;
        *)
            pass "$user has a configured password hash"
            ;;
    esac
done

# --- sudoers ----------------------------------------------------------------
if file_exists etc/sudoers; then
    if read_sfs etc/sudoers | grep -q '^@includedir /etc/sudoers.d'; then
        pass "/etc/sudoers includes /etc/sudoers.d"
    else
        fail "/etc/sudoers does not include /etc/sudoers.d"
    fi
else
    fail "/etc/sudoers missing"
fi

if file_exists etc/sudoers.d/orangena; then
    sudoers="$(read_sfs etc/sudoers.d/orangena)"
    if printf '%s\n' "$sudoers" | grep -qx '%wheel ALL=(ALL:ALL) ALL'; then
        pass "sudoers drop-in contains '%wheel ALL=(ALL:ALL) ALL'"
    else
        fail "sudoers drop-in missing '%wheel ALL=(ALL:ALL) ALL'"
    fi
    if printf '%s\n' "$sudoers" | grep -q 'NOPASSWD'; then
        fail "sudoers drop-in contains a NOPASSWD rule"
    else
        pass "sudoers drop-in grants no blanket NOPASSWD access"
    fi
    info="$(entry_info etc/sudoers.d/orangena)"
    mode="$(printf '%s\n' "$info" | awk '{print $1}')"
    owner="$(printf '%s\n' "$info" | awk '{print $2}')"
    case "$mode" in
        -r--r-----) pass "sudoers drop-in mode is 0440" ;;
        *) fail "sudoers drop-in mode is '$mode' (expected -r--r----- / 0440)" ;;
    esac
    case "$owner" in
        root/root|0/0) pass "sudoers drop-in owned by root:root" ;;
        *) fail "sudoers drop-in owner is '$owner' (expected root:root)" ;;
    esac
else
    fail "/etc/sudoers.d/orangena missing"
fi

# The build-only pacman hook must be removed from the finished ISO.
if file_exists etc/pacman.d/hooks/50-orangena-live-user.hook; then
    fail "build-time live-user pacman hook still present in live ISO"
else
    pass "build-time live-user pacman hook was removed from live ISO"
fi

# --- Flatpak + Flathub + Discover -------------------------------------------
if file_exists usr/bin/flatpak; then
    pass "flatpak binary is installed"
else
    fail "flatpak binary missing"
fi

FLATHUB_PATH="usr/share/flatpak/remotes.d/flathub.flatpakrepo"
if file_exists "$FLATHUB_PATH"; then
    flatpakrepo="$(read_sfs "$FLATHUB_PATH")"
    if printf '%s\n' "$flatpakrepo" | grep -q '^\[Flatpak Repo\]'; then
        pass "Flathub static remote file is valid"
    else
        fail "Flathub static remote file is malformed"
    fi
    if printf '%s\n' "$flatpakrepo" | grep -q '^Url=https://dl.flathub.org/repo/$'; then
        pass "Flathub remote URL points to dl.flathub.org"
    else
        fail "Flathub remote URL is wrong"
    fi
else
    fail "$FLATHUB_PATH missing (Flathub remote not preconfigured)"
fi

if file_exists usr/bin/plasma-discover || file_exists usr/bin/discover; then
    pass "KDE Discover is installed"
else
    fail "KDE Discover missing"
fi

echo ""
if [ "$FAILURES" -eq 0 ]; then
    echo "=== ALL LIVE ISO CHECKS PASSED ==="
else
    echo "=== $FAILURES LIVE ISO CHECK(S) FAILED ==="
    exit 1
fi
