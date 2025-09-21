#!/usr/bin/env bash
set -euo pipefail

# candidate profile directories
CANDIDATES=(
  "$HOME/tor-browser/Browser/TorBrowser/Data/Browser/profile.default"
  "$HOME/.local/share/torbrowser/tbb/x86_64/tor-browser/Browser/TorBrowser/Data/Browser/profile.default"
  "$HOME/.var/app/org.torproject.torbrowser/data/torbrowser/Browser/TorBrowser/Data/Browser/profile.default"
)

TARGET=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --path)
      TARGET="$2"; shift 2 ;;
    *)
      echo "Unknown argument: $1"; exit 2 ;;
  esac
done

if [[ -z "${TARGET}" ]]; then
  for d in "${CANDIDATES[@]}"; do
    if [[ -d "$d" ]]; then
      TARGET="$d"
      break
    fi
  done
fi

if [[ -z "${TARGET}" ]]; then
  echo "!! Could not find Tor profile directory automatically."
  echo "   Pass --path \"/full/path/to/profile.default\""
  exit 1
fi

USERJS="$TARGET/user.js"

ts() { date +"%Y%m%d-%H%M%S"; }

echo "[*] Using profile: $TARGET"

if [[ -f "$USERJS" ]]; then
  cp -f "$USERJS" "$USERJS.BAK.$(ts)"
  echo "[+] Backup created: $USERJS.BAK.$(ts)"
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cp -f "$SCRIPT_DIR/user.js.TORcustom" "$USERJS"
chmod 600 "$USERJS"

echo "[✓] Installed Tor IP leak patches user.js to $USERJS"
echo "[i] Restart Tor Browser to apply settings."
