# Task: make the merged AyuGram 7.4.7 build in CI — fix every compile/link error (phase 2b, CI loop)

Repo (internal disk): `/Users/Shared/AyuBuild/AyuGramDesktop`, branch `codex/merge-7.4.7` (tracks
`origin/codex/merge-7.4.7` on the owner's fork Mishmix/AyuGramDesktop). Previous notes:
`fork/briefs/merge-notes-7.4.7.md`; fork workflow: `fork/README.md`.

## Where and how (overrides your global AGENTS.md worktree rule for this task)
- Work directly in this checkout, no worktrees or copies: the internal disk is the owner's working disk (~30 GB free)
  and must stay that way. Do NOT build locally (a local build needs ~55 GB). The external T7 disk is unreliable:
  do not use it.
- Builds run on GitHub Actions, workflow "Fork macOS build" (`.github/workflows/fork-macos.yml`). You may push to
  `origin codex/merge-7.4.7` and to the `codex/merge-7.4.7` branches of the forked submodules (lib_ui, codegen,
  lib_tl, lib_icu — their remotes point to Mishmix forks). Never push anywhere else, never force-push.
- A push that changes build-relevant files starts a run on `macos-15` (arm64) automatically. If it fails with "The job
  was not acquired by Runner" (GitHub arm64 capacity), re-dispatch on the other arm64 image:
  `gh workflow run "Fork macOS build" -R Mishmix/AyuGramDesktop --ref codex/merge-7.4.7 -f runner=macos-26 -f export_libs=false`.
  Intel runners cannot build the libraries; don't use them.
  Libraries (Qt etc.) are cached per runner arch; app build takes ~1-2 h. Poll a run with
  `gh run view <id> -R Mishmix/AyuGramDesktop --json status,conclusion` every few minutes (not more often).
- Errors of a failed run: `gh run download <id> -R Mishmix/AyuGramDesktop -n compile-errors -D <tmp>` gives
  `compile-errors.txt` (grep of error lines) and the full `build.log`. Xcode is asked to continue after errors; if a
  run still stops at the first error, fix in batches anyway: read the log around each error, look for the same pattern
  across the codebase (`git grep`) and fix all occurrences before pushing.

## Fixing rules
- Official upstream code (`tdesktop/v7.4.7`, desktop-app submodules) is trusted and is the source of truth. Fix errors
  by adapting AyuGram code (`Telegram/SourceFiles/ayu/`, Ayu hooks, forked lib_ui/codegen/lib_tl) to upstream APIs.
  Never revert, stub or disable upstream features (storage, MTProto, Wallet, widgets...) to make it build.
- Gate before every push: `fork/upstream-deviation-check.sh tdesktop/v7.4.7 ayugram/dev HEAD` prints OK (or lists only
  files you justify in the notes; do not edit `fork/deviation-allow.txt`).
- Do not touch `.github/` or `fork/` scripts; do not change compiler flags or warnings settings.
- Small logical commits with clear English messages, superproject and submodules (push submodule commits before the
  superproject commit that pins them).

## Done when
A run on the branch is green and has the artifact `AyuGram-macos-ARM64` (or `-X64`, universal). Then:
- Append a "Phase 2b build" section to `fork/briefs/merge-notes-7.4.7.md`: each error fixed (one line, file:line), what
  you were unsure about; commit with `[skip ci]` in the message and push.
- Final answer (short): green run id + artifact name, HEAD SHAs (superproject + changed submodules), number of fix
  commits, anything left open.
If after 6 build iterations it is still red, stop and report the remaining errors and your diagnosis.
