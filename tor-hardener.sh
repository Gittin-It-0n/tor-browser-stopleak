#!/usr/bin/env bash
set -euo pipefail

# 1. Prevent root execution (protects profile permissions)
if [[ "$EUID" -eq 0 ]]; then
    echo "[!] ERROR: Do not run this script as root. It will break profile permissions."
    exit 1
fi

# 2. Candidate profile directories (expanded for modern Tor layouts)
CANDIDATES=(
    "$HOME/tor-browser/Browser/TorBrowser/Data/Browser/profile.default"
    "$HOME/.local/share/torbrowser/tbb/x86_64/tor-browser/Browser/TorBrowser/Data/Browser/profile.default"
    "$HOME/.var/app/org.torproject.torbrowser/data/torbrowser/Browser/TorBrowser/Data/Browser/profile.default"
)

TARGET=""
SOURCE_PREFS=""

# Parse arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --path)   TARGET="$2"; shift 2 ;;
        --source) SOURCE_PREFS="$2"; shift 2 ;;
        *)        echo "[!] Unknown argument: $1"; exit 2 ;;
    esac
done

# Auto-detect profile if not provided
if [[ -z "${TARGET}" ]]; then
    for d in "${CANDIDATES[@]}"; do
        if [[ -d "$d" ]]; then
            TARGET="$d"
            break
        fi
    done
fi

if [[ -z "${TARGET}" ]]; then
    echo "[!] Could not find Tor profile directory automatically."
    echo "    Pass --path \"/full/path/to/profile.default\""
    exit 1
fi

# Default source file is override.js.TORcustom in the same dir as the script
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [[ -z "${SOURCE_PREFS}" ]]; then
    SOURCE_PREFS="$SCRIPT_DIR/override.js.TORcustom"
fi

if [[ ! -f "$SOURCE_PREFS" ]]; then
    echo "[!] Source preferences file not found: $SOURCE_PREFS"
    exit 1
fi

# Target is override.js, NOT user.js (prevents Tor launcher overwrites)
TARGET_JS="$TARGET/override.js"
ts() { date +"%Y%m%d-%H%M%S"; }

echo "[*] Using profile: $TARGET"

# Backup existing override.js if it exists
if [[ -f "$TARGET_JS" ]]; then
    cp -f "$TARGET_JS" "$TARGET_JS.BAK.$(ts)"
    echo "[+] Backup created: $TARGET_JS.BAK.$(ts)"
fi

# Copy and secure permissions
cp -f "$SOURCE_PREFS" "$TARGET_JS"
chmod 600 "$TARGET_JS"

# Ensure ownership is strictly the current user (safety net)
chown "$(id -u):$(id -g)" "$TARGET_JS" 2>/dev/null || true

echo "[✓] Installed custom overrides to $TARGET_JS"
echo "[i] Restart Tor Browser to apply settings."
