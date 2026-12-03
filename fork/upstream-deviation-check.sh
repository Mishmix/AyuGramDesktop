#!/bin/zsh
# Guard for upstream merges: where does the merged tree differ from the official Telegram Desktop tag
# WITHOUT AyuGram (or our fork) having changed that file before the merge?
# Such files are unexplained deviations from upstream (dropped/disabled upstream code) and must be justified
# (an AyuGram hook re-implemented on a new upstream file) or reverted to the tag.
# Usage: upstream-deviation-check.sh <upstream-tag> [base-branch=dev] [head=HEAD]
# Exit 0 = no unexplained deviations in source files; 1 = list printed.
set -euo pipefail
TAG=$1; BASE=${2:-dev}; HEADREF=${3:-HEAD}
cd "${REPO:-${0:A:h:h}}"
MB=$(git merge-base "$BASE" "$TAG")
T=$(mktemp -d)
git diff --name-only "$MB" "$BASE" | sort > "$T/ours"
git diff --name-only "$TAG" "$HEADREF" | sort > "$T/dev"
# Repo housekeeping AyuGram deletes on every merge (agent configs, upstream CI) is not code.
comm -13 "$T/ours" "$T/dev" | grep -vE '^(\.(agents|github|claude|grok)|fork)/' > "$T/unexplained" || true
# Allow-list: AyuGram hooks deliberately re-implemented on new upstream files (one path per line, # comments).
ALLOW=${ALLOW:-${0:A:h}/deviation-allow.txt}
[[ -f $ALLOW ]] && grep -vE '^\s*(#|$)' "$ALLOW" | sort > "$T/allow" || : > "$T/allow"
comm -23 "$T/unexplained" "$T/allow" > "$T/bad"
rm -f "$T/ours" "$T/dev" "$T/unexplained" "$T/allow"
if [[ -s "$T/bad" ]]; then
  echo "Unexplained deviations from $TAG (file: changed lines):"
  while read -r f; do echo "  $f: $(git diff --numstat "$TAG" "$HEADREF" -- "$f" | awk '{print $1+$2}')"; done < "$T/bad"
  rm -f "$T/bad"; rmdir "$T"; exit 1
fi
rm -f "$T/bad"; rmdir "$T"
echo "OK: every difference from $TAG is in a file AyuGram/fork changed, or allow-listed"
