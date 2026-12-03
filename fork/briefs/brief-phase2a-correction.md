# Task: correct phase 1 of the AyuGram x Telegram Desktop v7.4.7 merge (phase 2a, still no build)

Same repo, same rules on where to work as phase 1: `/Volumes/T7/AyuGramDev/AyuGramDesktop`, branch
`codex/merge-7.4.7` (your HEAD 7229fc9317). No worktrees on the internal disk, no pushes, do not touch
`tdesktop-up`, `Libraries` (still building), the owner's data, or run any binary. Your phase 1 notes:
`/Volumes/T7/AyuGramDev/notes/merge-7.4.7.md`.

## What was wrong
The phase 1 brief said: never introduce changes to auth-key / tdata / MTProto session handling, network endpoints,
URLs "from any source". That rule was meant ONLY for code borrowed from the untrusted third-party forks
(`ref-*` remotes). Official upstream code — the `tdesktop` tag `v7.4.7` and the desktop-app submodules it pins — is
trusted and is the source of truth. You applied the rule to upstream, so the branch keeps the 7.2.9 storage and
MTProto layers inside a 7.4.7 app and disables Wallet/TON/widget storage. The owner wants the full new Telegram
release: upstream behavior must be complete, with AyuGram features on top.

## Required
1. Run `/Volumes/T7/AyuGramDev/tools/upstream-deviation-check.sh v7.4.7 dev HEAD`. It lists files that differ from
   v7.4.7 although AyuGram never changed them before the merge (storage, mtproto, wallet, tgw, on-chain gift boxes,
   main_domain, main_app_config, download_manager_mtproto). Restore each to v7.4.7 exactly
   (`git checkout v7.4.7 -- <file>`), unless an AyuGram feature genuinely needs a hook there; then keep only that
   hook, on top of the upstream file, and justify it in the notes (do not edit `notes/deviation-allow.txt`; the lead
   reviews and allow-lists).
2. Remove every Wallet / TON / TON Connect / Toncenter / widget gate you added in files AyuGram did change
   (e.g. the `walletAvailable()` wrappers in `api/api_updates.cpp`, menu/settings entries, startup paths). Restore the
   `ton` URL scheme upstream added to `Telegram/Telegram.plist` (keep AyuGram's branding/icons there).
   Check with `git diff v7.4.7 HEAD` grepping wallet|Wallet|ton|Ton|tgw|widget|Widget|walletAvailable: every remaining
   hunk must be an AyuGram feature that existed at `dev`.
3. Account storage: accept upstream's `key_data` migration (wallet-aware trailer) and upstream passcode code as is.
   Drop adapters that only existed to keep the 7.2.9 layout. Rollback to 7.2.9 is done from the backup the install
   script takes before the first launch, not by format compatibility.
4. MTProto session lifecycle (parked auth, reconnect, idle-session retirement, key binder): upstream as is. Where
   AyuGram's own code at `dev` hooked into files AyuGram changed (e.g. ghost-mode request filtering), keep those hooks
   on top of the upstream code.
5. Ayu code that calls storage/MTProto/wallet APIs that changed upstream: adapt the Ayu code to the upstream APIs,
   never the other way round.
6. Keep: updater disabled (AyuGram policy, the owner updates only from this fork); everything else from phase 1 that
   is an AyuGram feature port.
7. Static checks as in phase 1 (no markers, CMake lists, Ayu symbols exist). Commit with a clear message, e.g.
   "fix: restore upstream 7.4.7 storage, MTProto and wallet code". Update `notes/merge-7.4.7.md` (sections
   "Account storage, updates and network scope" and the runtime checklist) to match.

## Done when
`upstream-deviation-check.sh v7.4.7 dev HEAD` prints OK (or fails only on files you justified in the notes), and
the grep in step 2 shows only AyuGram features. Final answer: new HEAD SHA, what was restored, any file you kept
deviating and why, Ayu call sites adapted to upstream APIs.
