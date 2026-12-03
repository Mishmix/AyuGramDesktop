#!/bin/zsh
# Local build of Telegram Desktop third-party Libraries (Qt, ffmpeg, webrtc...) with this repo's prepare.py
# (AyuGram never changes it, so it equals upstream's). Output: <repo>/../Libraries and ../ThirdParty, ~35 GB peak.
# Finished stages are cached; retries resume. Re-run after merging a Telegram release whose prepare.py changed.
# Run detached from the disk it builds on: zsh -c "$(cat fork/build-libs.sh)" build-libs <repo>
REPO=${1:-${0:A:h:h}}
ROOT=${REPO:h}
start=$(date +%s)
for try in 1 2 3; do
  cd "$ROOT" || exit 1
  rm -f "$ROOT/Libraries/.prepare-done" "$ROOT/Libraries/.prepare-failed"
  if "$REPO/Telegram/build/prepare/mac.sh" silent </dev/null >> "$ROOT/build-libs.log" 2>&1; then
    touch "$ROOT/Libraries/.prepare-done"; echo "PREPARE_OK try=$try $(( ($(date +%s)-start)/60 )) min"; exit 0
  fi
  echo "PREPARE_TRY_FAILED try=$try $(grep -E '\]: FAILED$' "$ROOT/build-libs.log" | tail -1)"; sleep 60
done
touch "$ROOT/Libraries/.prepare-failed"; echo "PREPARE_FAILED"; exit 1
