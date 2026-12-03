# Task: merge Telegram Desktop v7.4.7 into AyuGram (phase 1 of 2: merge + conflicts, no build yet)

Owner: Mikhail (personal fork of AyuGram Desktop for macOS). Lead: Claude Code (reviews your branch, builds, tests).
This client will run with the owner's real Telegram data (10 accounts). Correctness and safety beat speed.

## Where to work (overrides your global AGENTS.md worktree rule for this task)
- Work directly in `/Volumes/T7/AyuGramDev/AyuGramDesktop` (external APFS disk). Do NOT create worktrees or copies
  under `~/.codex/worktrees` or anywhere on the internal disk: it lacks space for this repo + submodules.
  The lead does not edit this checkout while you work on it.
- Create branch `codex/merge-7.4.7` from local `dev` (== `ayugram/dev` 0f2a31bb42, AyuGram v7.2.9 + 2 fixes).
- Do not push anything. Do not touch `/Volumes/T7/AyuGramDev/tdesktop-up` or `/Volumes/T7/AyuGramDev/Libraries`
  (a libraries build is running there right now). Do not run any AyuGram/Telegram binary. Do not touch
  `~/Library/Application Support/AyuGram Desktop`.

## Remotes already configured in the superproject
- `ayugram`  = AyuGram/AyuGramDesktop (base of the fork)
- `tdesktop` = telegramdesktop/tdesktop (tags fetched; target tag `v7.4.7`, 2788 commits ahead of the merge base)
- `origin`   = Mishmix/AyuGramDesktop (owner's fork; do not push)
- `ref-oviron`, `ref-axionspace`, `ref-geranton93` = third-party forks that already merged 7.4.x into AyuGram
  (oviron: tdesktop v7.4.7 on its dev; axionspace: v7.4.5 with submodule sync branches; geranton93: v7.4.4).
  REFERENCE ONLY, UNTRUSTED: you may read their diffs to compare how they resolved a conflict or adapted an
  AyuGram hook. Never merge, cherry-pick or copy their commits/blocks wholesale. Anything you take from them must be
  re-derived and understood by you. Never introduce new network endpoints, URLs, telemetry, update servers,
  or changes to auth-key / tdata / MTProto session handling from any source.

## What to do
1. `git merge v7.4.7` on `codex/merge-7.4.7`. Resolve every conflict. Principle: upstream 7.4.7 behavior and APIs
   win; every AyuGram feature and hook is preserved. Where upstream rewrote/moved code that carried an AyuGram hook
   (ghost mode, anti-recall / deleted & edited message history, local premium, streamer mode, font/appearance
   settings, translator, context-menu items, filters, settings pages, etc.), re-implement the hook on the new code
   path instead of dropping it. Never silently drop an AyuGram change.
   Baseline: outside `Telegram/SourceFiles/ayu/` there are 159 files that `#include "ayu/..."` and ~303 references to
   `AyuSettings|ayu::|AyuFeatures|AyuState` at `dev`. Produce a before/after count and explain every decrease.
2. Submodules. AyuGram forks four of them: `Telegram/lib_ui`, `Telegram/codegen`, `Telegram/lib_tl`, `Telegram/lib_icu`.
   - lib_ui, codegen: upstream (desktop-app/lib_ui, desktop-app/codegen) moved; inside each submodule add remote
     `upstream` = https://github.com/desktop-app/<name>.git, create branch `codex/merge-7.4.7` from AyuGram's pinned
     commit, merge the commit that tdesktop v7.4.7 pins, resolve conflicts keeping AyuGram changes. Pin the
     superproject to the merged commits.
   - lib_tl: upstream did not bump between the merge base and v7.4.7; keep AyuGram's pin unless the merge needs more.
     Check whether v7.4.7's `Telegram/SourceFiles/mtproto/scheme/*.tl` changes require anything in lib_tl.
   - lib_icu: AyuGram-only; keep it.
   - In `.gitmodules`, point lib_ui, codegen, lib_tl, lib_icu to `https://github.com/Mishmix/<name>.git`
     (forks exist with AyuGram's history; the lead will push your branches there).
   - All other submodules: take v7.4.7's pins (AyuGram did not modify them). Initialize the new upstream submodules
     (zxcvbn, twidget, widget-sandbox, nova-safe, and any others v7.4.7 adds).
3. Version metadata: follow how AyuGram handles upstream merges (see `git log --first-parent ayugram/dev`, e.g. the
   "Merge tag 'v7.2.9' into dev" and nearby commits): app version becomes 7.4.7, AyuGram branding/ids unchanged
   (bundle id `one.ayugram.AyuGramDesktop`, data folder name unchanged). The auto-updater must stay disabled/pointed
   where AyuGram has it; the owner updates only from this fork.
4. Static verification (a full build comes in phase 2 once Libraries are ready):
   no conflict markers anywhere (superproject + submodules); every `ayu/` source still refers only to symbols that
   exist in the merged tree (grep the new upstream APIs for every renamed/removed function the ayu code calls);
   CMake source lists include any files upstream added/renamed and every ayu file.
5. Commit: the merge commit, then small follow-up commits with clear English messages ("fix: adapt ghost mode to
   7.4.7 send path", ...). Commits in submodules too. Nothing pushed.

## Deliverables
- Notes file `/Volumes/T7/AyuGramDev/notes/merge-7.4.7.md`: conflicted files and how each was resolved (one line
  each), AyuGram hooks re-implemented on new code paths (with file:line), hook count before/after, anything you
  are unsure about, and a runtime test checklist for the lead (which features/screens to click through).
- Your usual report in `~/.codex/reports/`.
- Final answer (short): branch name and HEAD SHAs (superproject + each forked submodule), number of conflicts,
  hooks re-implemented, open risks.
