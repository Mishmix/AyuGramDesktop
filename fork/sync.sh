#!/bin/zsh
# What is new upstream for the fork: latest stable Telegram Desktop release and new AyuGram commits.
# Exit code: 0 = something to merge, 1 = up to date (usable as a watcher condition).
# Telegram tags live under tdesktop/vX.Y.Z: AyuGram tags its own releases with the same names (v7.2.9...) on
# different commits, so a bare vX.Y.Z is ambiguous. This script (re)configures the remotes that way.
# Usage: sync.sh [repo] [base=origin/dev]
set -euo pipefail
REPO=${1:-${0:A:h:h}}
BASE=${2:-origin/dev}
cd "$REPO"
git remote get-url ayugram >/dev/null 2>&1 || git remote add ayugram https://github.com/AyuGram/AyuGramDesktop.git
git remote get-url tdesktop >/dev/null 2>&1 || git remote add tdesktop https://github.com/telegramdesktop/tdesktop.git
git config --replace-all remote.tdesktop.fetch '+refs/heads/dev:refs/remotes/tdesktop/dev'
git config --add remote.tdesktop.fetch '+refs/tags/v*:refs/tags/tdesktop/v*'
git config remote.tdesktop.tagOpt --no-tags
git config remote.ayugram.tagOpt --no-tags
git fetch -q origin --no-recurse-submodules </dev/null
git fetch -q tdesktop --no-recurse-submodules </dev/null
git fetch -q ayugram --no-recurse-submodules </dev/null
TAG=tdesktop/$(gh api repos/telegramdesktop/tdesktop/releases/latest --jq .tag_name)
new=0
if git merge-base --is-ancestor "$TAG" "$BASE"; then
  echo "Telegram Desktop: $TAG already in $BASE"
else
  echo "Telegram Desktop: NEW $TAG, $(git rev-list --count "$BASE".."$TAG") commits to merge"; new=1
fi
N=$(git rev-list --count "$BASE"..ayugram/dev)
if [[ $N -gt 0 ]]; then
  echo "AyuGram: $N new commits"; git log --oneline --no-merges "$BASE"..ayugram/dev | head -20; new=1
else
  echo "AyuGram: nothing new"
fi
[[ $new -eq 1 ]]
