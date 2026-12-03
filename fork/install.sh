#!/bin/zsh
# Install a self-built AyuGram.app into /Applications, keeping accounts and macOS permissions.
# Same signing scheme as ~/Soft/ayugram-update.sh: local identity "SuperWhisper Local Signing" + name-based
# designated requirement, so TCC grants (mic, camera, FDA) survive every rebuild.
# Usage: install.sh [path/to/AyuGram.app] [--no-launch]
# Rollback: quit AyuGram, move the app and data from the printed backup folder back.
set -euo pipefail
NAME="SuperWhisper Local Signing"
BID="one.ayugram.AyuGramDesktop"
DST=/Applications/AyuGram.app
DATA=~/Library/Application\ Support/AyuGram\ Desktop
SRC=${1:-${0:A:h:h}/out/Release/AyuGram.app}
[[ -d "$SRC" ]] || { echo "no app at $SRC"; exit 1; }

ID=$(security find-identity -v -p codesigning | awk -v n="\"$NAME\"" '$0 ~ n {print $2; exit}')
[[ -n "$ID" ]] || { echo "no '$NAME' identity: run ~/Soft/SuperWhisperByMishmix/scripts/setup-signing.sh"; exit 1; }

W=$(mktemp -d)
ditto "$SRC" "$W/AyuGram.app"; xattr -cr "$W/AyuGram.app"
MAIN="$W/AyuGram.app/Contents/MacOS/AyuGram"
# Drop symbols from executables like upstream build.sh does (main binary 985 MB -> 295 MB); signing comes after.
find "$W/AyuGram.app/Contents" -type f -perm +111 -print0 | xargs -0 file | awk -F: '/Mach-O.*executable/ {print $1}' \
  | while IFS= read -r f; do strip "$f"; done
# Sign nested Mach-O code inside-out (deepest paths first), then the bundle with the stable requirement.
find "$W/AyuGram.app/Contents" -type f ! -path "$MAIN" \( -name "*.dylib" -o -perm +111 \) -print0 \
  | xargs -0 file | awk -F: '/Mach-O/ {print $1}' | awk '{print length, $0}' | sort -rn | cut -d' ' -f2- \
  | while IFS= read -r f; do codesign --force --sign "$ID" --timestamp=none "$f"; done
find "$W/AyuGram.app/Contents" -depth -type d \( -name "*.framework" -o -name "*.app" -o -name "*.xpc" \) \
  ! -path "$W/AyuGram.app" -print0 | xargs -0 -I{} codesign --force --sign "$ID" --timestamp=none "{}"
codesign --force --sign "$ID" --timestamp=none --identifier "$BID" \
  -r="designated => identifier \"$BID\" and certificate leaf[subject.CN] = \"$NAME\"" "$W/AyuGram.app"
codesign --verify --deep --strict "$W/AyuGram.app"

NEW=$(defaults read "$W/AyuGram.app/Contents/Info" CFBundleShortVersionString)
CUR=$(defaults read "$DST/Contents/Info" CFBundleShortVersionString 2>/dev/null || echo none)
B=~/Backups/AyuGram-$(date +%Y%m%d-%H%M); mkdir -p "$B"
osascript -e "tell application id \"$BID\" to quit" 2>/dev/null || true
for i in {1..60}; do pgrep -qf "$DST/Contents/MacOS" || break; sleep 1; done
pgrep -qf "$DST/Contents/MacOS" && { echo "AyuGram did not quit; aborting (nothing changed)"; exit 1; }
cp -cR "$DATA" "$B/"
[[ -d "$DST" ]] && mv "$DST" "$B/AyuGram-$CUR.app"
ditto "$W/AyuGram.app" "$DST"
rm -rf "${W:?}"
[[ "${2:-}" == "--no-launch" ]] || open -a "$DST"
echo "INSTALLED $CUR -> $NEW; backup (app + data): $B"
