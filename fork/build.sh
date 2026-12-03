#!/bin/zsh
# Build the AyuGram fork (Release, arm64) against /Volumes/T7/AyuGramDev/Libraries.
# Usage: build.sh [repo-dir]   -> prints the path of the built AyuGram.app on success.
# Incremental: re-running after a merge only recompiles what changed.
set -euo pipefail
REPO=${1:-${0:A:h:h}}
ROOT=${REPO:h}
[[ -f $ROOT/Libraries/.prepare-done ]] || { echo "Libraries are not built: run fork/build-libs.sh"; exit 1; }
cd "$REPO/Telegram"
# Official desktop api_id/hash, same as AyuGram releases (docs/api_credentials.md): keeps existing sessions valid.
./configure.sh \
  -D CMAKE_CONFIGURATION_TYPES=Release \
  -D CMAKE_OSX_ARCHITECTURES=arm64 \
  -D CMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED=NO \
  -D TDESKTOP_API_ID=2040 \
  -D TDESKTOP_API_HASH=b18441a1ff607e10a989891a5462e627 \
  -D DESKTOP_APP_DISABLE_AUTOUPDATE=ON \
  -D DESKTOP_APP_DISABLE_CRASH_REPORTS=ON </dev/null
cmake --build "$REPO/out" --config Release --parallel </dev/null
APP="$REPO/out/Release/AyuGram.app"
[[ -d "$APP" ]] || { echo "build finished but $APP is missing"; exit 1; }
echo "BUILT $APP $(defaults read "$APP/Contents/Info" CFBundleShortVersionString)"
