#!/bin/zsh
# Download the prebuilt Libraries + ThirdParty that CI exported (workflow input export_libs) and unpack them next to
# the repo, so a local build skips the 2h prepare.py stage. CI builds them under /Users/Shared/AyuBuild, and the
# CMake configs inside carry that absolute path: the repo must live at /Users/Shared/AyuBuild/AyuGramDesktop
# (or ROOT must be a symlink to wherever the files really are, e.g. an external disk).
# Usage: [LIBROOT=/Volumes/X/AyuBuild] fetch-libs.sh [run-id]
#   run-id default: newest run with an AyuBuild-libs-ARM64-<prepare hash> artifact.
#   LIBROOT: keep the ~10 GB physically on another disk; <repo>/../Libraries and ThirdParty become symlinks to it.
set -euo pipefail
REPO_GH=Mishmix/AyuGramDesktop
REPO=${0:A:h:h}
ROOT=${REPO:h}
[[ "$ROOT" == /Users/Shared/AyuBuild ]] || echo "warning: repo is not at /Users/Shared/AyuBuild/AyuGramDesktop; Qt/ffmpeg cmake configs point there"
HASH=$(shasum -a 256 "$REPO/Telegram/build/prepare/prepare.py" | cut -c1-16)
NAME=AyuBuild-libs-ARM64-$HASH
RUN=${1:-$(gh api "repos/$REPO_GH/actions/artifacts?name=$NAME&per_page=1" --jq '.artifacts[0].workflow_run.id // empty')}
[[ -n "$RUN" ]] || { echo "no $NAME artifact: dispatch 'Fork macOS build' with export_libs=true"; exit 1; }
LIBROOT=${LIBROOT:-$ROOT}
mkdir -p "$LIBROOT"
FREE=$(df -g "$LIBROOT" | awk 'NR==2 {print $4}')
(( FREE >= 30 )) || { echo "only ${FREE} GB free on $LIBROOT; need ~30 GB (libs 10 + archive 10 + build 10)"; exit 1; }
if [[ "$LIBROOT" != "$ROOT" ]]; then
  for d in Libraries ThirdParty; do
    [[ -e "$ROOT/$d" && ! -L "$ROOT/$d" ]] && { echo "$ROOT/$d is a real folder; move it away first"; exit 1; }
    ln -sfn "$LIBROOT/$d" "$ROOT/$d"
  done
fi
T=$LIBROOT/.libs-download
mkdir -p "$T"
TMPDIR="$T" gh run download "$RUN" -R "$REPO_GH" -n "$NAME" -D "$T"   # gh stages the zip in TMPDIR
cd "$LIBROOT"
gtar --zstd -xf "$T"/AyuBuild-libs-*.tar.zst
find "$T" -mindepth 1 -delete; rmdir "$T"
touch "$LIBROOT/Libraries/.prepare-done"
du -sh "$LIBROOT/Libraries" "$LIBROOT/ThirdParty"
echo "LIBS_READY $NAME from run $RUN"
