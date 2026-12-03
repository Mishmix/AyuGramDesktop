#!/bin/zsh
# What is new upstream for the fork: latest stable Telegram Desktop release and new AyuGram commits.
# Exit code: 0 = something to merge, 1 = up to date (usable as a Pult watcher condition).
set -euo pipefail
REPO=${1:-${0:A:h:h}}
cd "$REPO"
git fetch -q tdesktop --tags --no-recurse-submodules
git fetch -q ayugram --no-recurse-submodules
TAG=$(gh api repos/telegramdesktop/tdesktop/releases/latest --jq .tag_name)
new=0
if git merge-base --is-ancestor "$TAG" dev; then
  echo "Telegram Desktop: $TAG already in dev"
else
  echo "Telegram Desktop: NEW $TAG, $(git rev-list --count dev.."$TAG") commits to merge"; new=1
fi
N=$(git rev-list --count dev..ayugram/dev)
if [[ $N -gt 0 ]]; then
  echo "AyuGram: $N new commits"; git log --oneline --no-merges dev..ayugram/dev | head -20; new=1
else
  echo "AyuGram: nothing new"
fi
[[ $new -eq 1 ]]
