#!/bin/zsh
# Watcher condition (pult-watch --cmd): exit 0 + one line when a stable Telegram Desktop release is not in the fork yet
# (not the version on dev and no <prefix>/merge-<version> branch on origin); exit 1 = nothing to do; other = check failed.
# Uses only the GitHub API, so it works with the T7 disk unplugged.
t=$(gh api repos/telegramdesktop/tdesktop/releases/latest --jq .tag_name 2>/dev/null) || exit 2
[[ $t == v[0-9]* ]] || exit 2
v=${t#v}
v=${v%.0}   # Telegram's AppVersionStr drops a trailing .0 (tag v7.5.0 = "7.5")
dev=$(gh api 'repos/Mishmix/AyuGramDesktop/contents/Telegram/SourceFiles/core/version.h?ref=dev' --jq .content 2>/dev/null \
  | base64 -d | sed -n 's/.*AppVersionStr = "\(.*\)".*/\1/p')
[[ -n $dev ]] || exit 2
branches=$(gh api 'repos/Mishmix/AyuGramDesktop/branches?per_page=100' --jq '.[].name' 2>/dev/null) || exit 2
if [[ $v == $dev ]] || print -r -- "$branches" | grep -qE "(^|/)merge-${${t#v}//./\\.}\$"; then
  echo "Telegram Desktop $t: already in the fork (dev $dev)"; exit 1
fi
echo "Telegram Desktop $t released, fork dev is $dev"; exit 0
