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
0. A daily Pult watcher (`pult-watch list`, "AyuGram: новый Telegram Desktop", condition `fork/release-watch.sh`
   run from the internal mirror) starts a fresh session with the update brief when a stable release is not on dev
   and has no `merge-<version>` branch yet. Name update branches `merge-X.Y.Z` (no CI trigger, watcher sees them).
1. `fork/sync.sh` — prints new stable tdesktop tag / new AyuGram commits (exit 0 = something to merge).
2. Branch from `dev`, `git merge tdesktop/vX.Y.Z`; in forked submodules merge the commit the tag pins (`upstream` remote =
   desktop-app/<name>). Point releases (7.4.6 -> 7.4.7) are usually conflict-free; big ones go to Codex
   (`codex-do -e ultra -f <brief>`; templates in `fork/briefs/`).
   Brief rule learned on 7.4.7: official upstream code is trusted and wins; only third-party forks are untrusted.
   Without that line Codex kept 7.2.9 storage/MTProto and disabled Wallet.
3. Gate: `fork/upstream-deviation-check.sh tdesktop/vX.Y.Z <base-before-merge> HEAD` must print OK. It lists files that differ from the tag
   although AyuGram never changed them = dropped/disabled upstream code. Real hook ports go to `deviation-allow.txt`.
4. Build locally (the working path): repo + Libraries + out live on T7 at `/Volumes/T7/AyuGramDev`
   (internal disk has <10 GB free). `fork/build-libs.sh` only when prepare.py changes (~1-2 h), then
   `fork/build-resilient.sh` in the background (wraps `fork/build.sh`, survives T7 dropping off USB; full app ~1 h,
   incremental minutes). CI (`.github/workflows/fork-macos.yml`) is kept for Debug compile checks only, see Gotchas.
5. Smoke test without touching the real client: copy the app, `strip` + `codesign -f -s -` it, run
   `<app>/Contents/MacOS/AyuGram -workdir <empty dir>`; expect log.txt without crashes, `ayu_settings.json` and
   `ayudata.db` in tdata, idle CPU. Then install: `fork/install.sh [path/AyuGram.app]` strips symbols (1 GB -> 334 MB),
   re-signs with the local "SuperWhisper Local Signing" identity + name-based designated requirement (TCC grants for
   mic/camera/FDA survive), backs up app + data to `~/Backups/AyuGram-<date>`, then launches. Closes the running AyuGram.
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
- T7 USB drive drops off under sustained heavy writes (seen 4x on 2026-12-03 on a USB 2.0 link): build there only via
  `fork/build-resilient.sh`, keep logs on the internal disk. brew `wget` must be linked (`brew link wget`) or prepare.py fails at the rust stage.
- DNS blips kill prepare.py mid-clone; stages are cached, re-run resumes.
- GitHub's free arm64 macOS runners (3 cores, 7 GB RAM, ~14 GB free disk) can't build the app: Libraries alone are
  ~10 GB, the Release compile stalled after 6 h. The workflow frees disk first, but the real path is a local build on
  the M3 Pro (Libraries ~1-2 h once, app ~1 h, incremental after). CI arm64 runners are often not acquired at US peak.
- macOS 27 + Xcode 27.2 ld: dylibs linked for macOS >= 12 can get a mis-aligned LINKEDIT string pool that dyld
  refuses ("can't find crate" for Rust proc-macros). The Rust stage in prepare.py exports
  MACOSX_DEPLOYMENT_TARGET=11.0 for that reason; re-apply after taking a new upstream prepare.py if it is lost.
- Owner's Mac may be on an iPhone hotspot (172.20.10.x): slow and metered. Prefer building over downloading
  the 10 GB libraries artifact. Samsung T7 on a flaky cable falls back to USB 2.0 (480 Mb/s) and drops under load.
