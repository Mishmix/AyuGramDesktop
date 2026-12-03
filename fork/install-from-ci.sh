#!/bin/zsh
# Download the newest successful CI build of the fork (GitHub Actions "Fork macOS build") and install it with
# install.sh (local re-sign, data + app backup). Needs no T7 and no local toolchain.
# Usage: install-from-ci.sh [branch=dev] [--no-launch]
set -euo pipefail
REPO=Mishmix/AyuGramDesktop
BRANCH=${1:-dev}
HERE=${0:A:h}
RUN=$(gh run list -R $REPO --workflow "Fork macOS build" --branch "$BRANCH" --status success --limit 1 \
  --json databaseId,headSha,createdAt -q '.[0] | "\(.databaseId) \(.headSha[0:10]) \(.createdAt)"')
[[ -n "$RUN" ]] || { echo "no successful CI build on $BRANCH"; exit 1; }
echo "CI build: $RUN"
W=$(mktemp -d)
gh run download ${RUN%% *} -R $REPO -n AyuGram-macos-arm64 -D "$W"
ditto -x -k "$W/AyuGram-macos-arm64.zip" "$W/app"
"$HERE/install.sh" "$W/app/AyuGram.app" "${2:-}"
rm -rf "${W:?}"
