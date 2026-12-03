# Mishmix/AyuGramDesktop — fork workflow

AyuGram Desktop + the newest Telegram Desktop release + owner patches, for macOS (Apple Silicon).
Owner: Mikhail. This folder is the fork's own tooling; AyuGram/Telegram never touch it, so it never conflicts.

## Sources and branches
- `ayugram` = AyuGram/AyuGramDesktop (`dev`) — features. `tdesktop` = telegramdesktop/tdesktop — release tags fetched
  as `tdesktop/vX.Y.Z` (AyuGram tags its releases with the same `vX.Y.Z` names on other commits; `fork/sync.sh`
  configures the remotes). Working copy: `/Users/Shared/AyuBuild/AyuGramDesktop` (internal disk).
- `origin` = Mishmix/AyuGramDesktop. Forked submodules: Mishmix/lib_ui, codegen, lib_tl, lib_icu (`.gitmodules`).
- `dev` — fork mainline. Upstream merges land via `codex/merge-<ver>` (or `merge/<ver>`) branches, own features via
  `mine/<feature>`; both merge into `dev` after review.
- Helper refs on origin `upstream/vX.Y.Z`, `ayugram/dev` exist so pushes of big upstream merges stay small: create
  them via API first (`gh api repos/Mishmix/AyuGramDesktop/git/refs -f ref=refs/heads/upstream/vX -f sha=<sha>`),
  a plain push of 2-3k upstream commits gets "remote hung up".

## Update to a new Telegram Desktop release (fast path)
1. `fork/sync.sh` — prints new stable tdesktop tag / new AyuGram commits (exit 0 = something to merge).
2. Branch from `dev`, `git merge tdesktop/vX.Y.Z`; in forked submodules merge the commit the tag pins (`upstream` remote =
   desktop-app/<name>). Point releases (7.4.6 -> 7.4.7) are usually conflict-free; big ones go to Codex
   (`codex-do -e ultra -f <brief>`; templates in `fork/briefs/`).
   Brief rule learned on 7.4.7: official upstream code is trusted and wins; only third-party forks are untrusted.
   Without that line Codex kept 7.2.9 storage/MTProto and disabled Wallet.
3. Gate: `fork/upstream-deviation-check.sh tdesktop/vX.Y.Z <base-before-merge> HEAD` must print OK. It lists files that differ from the tag
   although AyuGram never changed them = dropped/disabled upstream code. Real hook ports go to `deviation-allow.txt`.
4. Build: push the branch -> GitHub Actions "Fork macOS build" (`.github/workflows/fork-macos.yml`, free, libraries
   cached per prepare.py hash, ~6h first time, then much faster). Local alternative: `fork/build-libs.sh` once per
   prepare.py change, then `fork/build.sh` (needs ~55 GB: Libraries + out/).
5. Install: `fork/install-from-ci.sh [branch]` (or `fork/install.sh <path/AyuGram.app>` for a local build).
   Re-signs with the local "SuperWhisper Local Signing" identity + name-based designated requirement (TCC grants for
   mic/camera/FDA survive), backs up app + data to `~/Backups/AyuGram-<date>`, then launches.
6. Merge the branch into `dev`, push.

## Pull AyuGram features / other forks
- AyuGram: `git merge ayugram/dev` (they merge the same upstream tags, so conflicts are small if versions match).
- Other forks (64Gram, exteraGram, AyuGram forks...): cherry-pick only after reading the diff. The client holds the
  owner's auth keys for ~10 accounts: no new endpoints, telemetry, key/tdata handling from third parties.

## Runtime rules
- Never run a test build on a copy of the real tdata while the main AyuGram runs: same auth key from two clients =
  AUTH_KEY_DUPLICATED, the session dies. Test on `-workdir <dir>` with a fresh login, or with the main app quit.
- Real data has a local passcode: only the owner unlocks it. Rollback = quit, restore app + data from the backup.
- Data format moves forward with Telegram (7.4.x migrates key_data); going back to an older build needs the backup.

## Gotchas
- T7 USB drive drops off under sustained heavy writes (seen 4x on 2026-12-03, together with network): don't build
  there; use CI. brew `wget` must be linked (`brew link wget`) or prepare.py fails at the rust stage.
- DNS blips kill prepare.py mid-clone; stages are cached, re-run resumes.
