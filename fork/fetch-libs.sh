#!/bin/zsh
# Download the prebuilt Libraries + ThirdParty that CI exported (workflow input export_libs) and unpack them next to
# the repo, so a local build skips the 2h prepare.py stage. CI builds them under /Users/Shared/AyuBuild, and the
# CMake configs inside carry that absolute path: the repo must live at /Users/Shared/AyuBuild/AyuGramDesktop
# (or ROOT must be a symlink to wherever the files really are, e.g. an external disk).
# Usage: fetch-libs.sh [run-id]   (default: newest run that has an AyuBuild-libs-ARM64-<prepare hash> artifact)
set -euo pipefail
REPO_GH=Mishmix/AyuGramDesktop
REPO=${0:A:h:h}
ROOT=${REPO:h}
[[ "$ROOT" == /Users/Shared/AyuBuild ]] || echo "warning: repo is not at /Users/Shared/AyuBuild/AyuGramDesktop; Qt/ffmpeg cmake configs point there"
HASH=$(shasum -a 256 "$REPO/Telegram/build/prepare/prepare.py" | cut -c1-16)
NAME=AyuBuild-libs-ARM64-$HASH
RUN=${1:-$(gh api "repos/$REPO_GH/actions/artifacts?name=$NAME&per_page=1" --jq '.artifacts[0].workflow_run.id // empty')}
[[ -n "$RUN" ]] || { echo "no $NAME artifact: dispatch 'Fork macOS build' with export_libs=true"; exit 1; }
FREE=$(df -g "$ROOT" | awk 'NR==2 {print $4}')
(( FREE >= 25 )) || { echo "only ${FREE} GB free on $ROOT; need ~25 GB (libs 10 + archive 4 + build 10)"; exit 1; }
T=$ROOT/.libs-download
mkdir -p "$T"
gh run download "$RUN" -R "$REPO_GH" -n "$NAME" -D "$T"
cd "$ROOT"
gtar --zstd -xf "$T"/AyuBuild-libs-*.tar.zst
find "$T" -mindepth 1 -delete; rmdir "$T"
touch "$ROOT/Libraries/.prepare-done"
du -sh "$ROOT/Libraries" "$ROOT/ThirdParty"
echo "LIBS_READY $NAME from run $RUN"
