# Task: build the merged AyuGram 7.4.7 and fix every compile/link error (phase 2b)

Repo `/Volumes/T7/AyuGramDev/AyuGramDesktop`, branch `codex/merge-7.4.7` (after your phase 2a correction).
Same rules: work in place on the external disk, no worktrees on the internal disk, no pushes, do not touch the
owner's data (`~/Library/Application Support/AyuGram Desktop`) and do not launch the app — the lead runs it.
Notes so far: `/Volumes/T7/AyuGramDev/notes/merge-7.4.7.md`.

## Build
- Libraries are ready in `/Volumes/T7/AyuGramDev/Libraries` (built by upstream v7.4.7's prepare.py; do not rebuild
  or modify them; if you are convinced a library is missing or wrong, stop and report).
- Build command (incremental, prints `BUILT <path> <version>` on success):
  `/Volumes/T7/AyuGramDev/tools/build.sh` — runs `Telegram/configure.sh` (Release, arm64, official desktop api_id as in
  AyuGram docs, autoupdate and crash reports off) and `cmake --build out --config Release --parallel`.
  First build takes long (tens of minutes); run it so a command timeout does not kill it (e.g. in the background with
  output to `/Volumes/T7/AyuGramDev/notes/build.log`, then check the log), and re-run after each fix.

## Fixing errors — rules
- Upstream v7.4.7 code is the source of truth. Fix errors by adapting AyuGram code (`Telegram/SourceFiles/ayu/`, Ayu
  hooks, forked lib_ui/codegen/lib_tl) to upstream APIs. Do not revert or stub upstream features to make it build.
- Gate after every change set: `/Volumes/T7/AyuGramDev/tools/upstream-deviation-check.sh v7.4.7 dev HEAD` must stay
  OK (or list only files you justify in the notes; do not edit the allow-list).
- No warnings-as-errors games: if a warning is new in Ayu code, fix it properly; do not change compiler flags.
- Commit fixes in small logical commits with clear messages (superproject and submodules). No pushes.

## Done when
`tools/build.sh` prints `BUILT .../out/Release/AyuGram.app 7.4.7` and the deviation check is OK.
Then also check the bundle: `otool -L` on the main binary shows no references to /opt/homebrew or Libraries paths
(only system frameworks, @rpath/@executable_path), and list any helper executables/resources upstream 7.4.x added
to the app bundle (e.g. the widget helper) and whether they are present inside `AyuGram.app`.

Update `notes/merge-7.4.7.md` with a "Phase 2b build" section: errors fixed (one line each, file:line), anything
you could not fix. Final answer: HEAD SHAs (superproject + changed submodules), build result line, bundle check.
