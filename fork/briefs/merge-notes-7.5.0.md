# AyuGram Desktop 7.5.0 — merge notes (lead, 2026-12-04)

Branch `merge-7.5.0` = `codex/merge-7.4.7` + tag v7.5.0 (284 upstream commits, 641 files). Done by the lead without
Codex. lib_ui: Mishmix/lib_ui `merge-7.5.0` (4 upstream commits, no conflicts). Other changed submodules
(lib_base, lib_webrtc, lib_webview, tgcalls, twidget, widget-sandbox, cmake) take the tag pins.
Gate `upstream-deviation-check.sh v7.5.0 merge-7.5.0^1 HEAD`: OK.

## Conflict resolutions (48 files)
- Repo metadata AyuGram deleted (.agents, .claude, upstream .github workflows, snap): stay deleted. AGENTS.md,
  README.md: AyuGram's. winrc + version.h: AyuGram branding, version 7.5.0 (`AppVersionStr` "7.5" like upstream).
- 7.5 adds a global "send silently by default" (`SendOptions::silent` is now `std::optional<bool>`,
  `sendSilent()`, `AddAlternateSendAction`). AyuGram ghost "send without sound" now feeds it:
  `ShouldSendSilent` = explicit choice, else ghost || global default; the send menu passes `silentByDefault=true`
  when ghost is on, so the alternate action reads "Just send" and sends with sound.
- Voice/round send: AyuGram confirmation box wraps upstream's new path (`voiceSendRefused()` checked before the box,
  `grabSendAnimationCache` + `applyListenTrimForResume` inside it). Key handling also ignores keys while
  `_settingsBox` or live dictation text handles them.
- Deleted messages: upstream `History::rememberDeletedMessage` (renamed `_unknownDeletedMessages`) is called in
  both branches; AyuGram still keeps savable deleted items (`processMessageDelete`) and removes Ayu-deleted ones locally.
- apiwrap: `sendMessage(…, finished, commandOnly)` keeps ghost scheduling + pseudo reply; forwarding exemption
  keeps `report(false)`; StartBot keeps `markAsOnline` + `report(true)`. Similar channels: Ayu collapse setting, and
  upstream skips loading them for news channels.
- data_channel.h: upstream `InNews = 1<<49` next to `AyuNoForwards = 1<<63`. Context menu: Ayu actions +
  `AddPostLinkAction(menu, request, list)`. Media viewer: AyuGram's "save anything" kept. Window title: upstream
  `hideChatName`/`applyTitle` with "AyuGram". Premium star: upstream StarParticles not created (AyuGram removed the
  animation). CMake: upstream test-harness webrtc link line + `ayugram::lib_icu` and the Ayu file list.

## Libraries
prepare.py changed: opus 1.5.2 -> 1.6.1 tarball (+DRED), dependent stages (cache_keys/opus), openal-soft, tg_owt,
tlottie/wallet-engine fetch v4, new `tinyasr` and `tinylid` (on-device dictation). Qt unchanged. The Rust
`MACOSX_DEPLOYMENT_TARGET=11.0` line survived the merge.

## Build fixes after the merge
- lib_ui c859158f "Replaced menu actions with row widgets" removed `ItemBase::action()`: AyuGram's
  `ActionWithSubText` (context menu) and `AccountAction`/`GlobalAction` (settings) lost their dummy QAction,
  as upstream did with its own items (b33f472ac1). Libraries for 7.5.0 rebuilt in 64 min.

## Build + smoke test (2026-12-04 05:13)
- Release arm64 built; AyuGram 7.5.0, only system dylibs. Stripped binary 316 MB, app 343 MB
  (copy at /Users/Shared/AyuBuild/test/AyuGram.app, ad-hoc signed).
- Empty `-workdir` run next to the owner's 7.2.9 for 5 min: alive, 0.3% CPU, ~500 MB RSS, Ayu settings + db created,
  no crash report; log errors only the known `background.jpg` lookup. No window screenshot (no screen grant at night).
- Not installed: `fork/install.sh` closes the owner's AyuGram and needs the passcode afterwards.

## Installed (2026-12-04 07:41, owner present)
- `fork/install.sh /Users/Shared/AyuBuild/test/AyuGram.app` from the internal mirror (T7 had dropped again):
  7.2.9 -> 7.5.0, backup `~/Backups/AyuGram-20261204-0741` (app 520 MB + data 849 MB). DR by name kept
  (`certificate leaf[subject.CN] = "SuperWhisper Local Signing"`); `spctl` says rejected, as for every local build.
- Pre-existing AyuGram bug, also in official 7.2.9: `ayu_lang.cpp` connected the Qt5 `error(...)` signal, which
  Qt 6 renamed to `errorOccurred` -> warning in log, `fetchError` never called. Fixed in the fork (next build).

## Live check after unlock (owner entered passcode 08:49, checked 11:46)
- Same 12 account key sets read as 7.2.9, connected to Telegram DCs, idle 0% CPU, ~145 MB RSS after 4 h, no crash report.
- Log errors are the same kinds as 7.2.9 (server 400s: CHANNEL_INVALID, PEER_ID_INVALID, COMMUNITY_ID_INVALID…).
- ayudata.db since install: DeletedMessage +136, EditedMessage +80 -> deleted/edited history saving works on 7.5.
- Not checked by hand yet: ghost mode UI, forwarding from noforwards chats, voice send confirmation.

## To verify at runtime (on top of the 7.4.7 checklist)
Ghost "send without sound" vs the new 7.5 silent default, voice send confirmation + trim, dictation, News section,
deleted-message saving in channels that appear in News.
