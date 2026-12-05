# AyuGram Desktop 7.5.1 — merge notes (lead, 2026-12-05, started by the Pult release watcher)

Branch `merge-7.5.1` = `dev` (7.5.0) + tag v7.5.1 (56 upstream commits, 227 files). Done by the lead without Codex.
lib_ui: Mishmix/lib_ui `merge-7.5.1` (1 upstream commit 8d99d980 "radial blobs geometry", no conflicts) -> 75d144b9.
lib_webrtc, lib_webview, cmake take the tag pins. Upstream removed the cmark-gfm and MicroTeX submodules
(Markdown now via Rust `tmarkdown`, math via `tmath`): dropped from `.gitmodules`, lib_icu entry kept.
Gate `upstream-deviation-check.sh tdesktop/v7.5.1 HEAD^1 HEAD`: OK.

## Conflict resolutions (16)
- Deleted repo metadata (.agents skill, canary/mac_packaged/win7-gate workflows, snap): stay deleted.
- winrc + version.h: AyuGram branding, 7.5.1 (`AppVersion` 7005001, `AppVersionStr` "7.5.1").
- `auto hq = PainterHighQualityEnabler(p)` style change vs `AyuUserpic::PaintShape` (data_folder, multi_select,
  history_view_poll): AyuGram shape kept, upstream style taken.
- main_window: upstream replaced `applyTitle` with virtual `setDialogTitle(text, thread)`; title stays "AyuGram".
- history_view_document: upstream moved view-once voice expiry out of the document link into
  `ShowTTLMediaLayerWidget` (6d11f0fa02). Took upstream; AyuGram's keep-on-save lives in
  `HistoryItem::clearMediaAsExpired`, which the new path still calls, so deleted-message saving is unaffected.
- voice record bar: AyuGram `confirmSend` box wraps upstream's new send (`prepareSendAnimation()` replaces
  grab/setSendAnimationCache, `peekTTLState` + `outdated` callback); `_showAnimation.animating()` guard added
  to the early return.

## Libraries
prepare.py: new stages `tmath`, `tmarkdown`, both linked into `tdesktop_rust`. The Rust
`MACOSX_DEPLOYMENT_TARGET=11.0` line survived. `fork/build-libs.sh` on T7: PREPARE_OK in 2 min (only new stages).

## Build + smoke test (2026-12-05)
- `fork/build-resilient.sh` on T7: BUILD_OK first try, 18 min incremental, AyuGram 7.5.1, only system dylibs.
- Test copy /Users/Shared/AyuBuild/test/AyuGram.app (stripped, ad-hoc, 343 MB), run on empty
  `-workdir /Users/Shared/AyuBuild/test/workdir-7.5.1` next to the owner's 7.5.0 for 3 min: alive, 0.3% CPU,
  ~500 MB RSS, `ayu_settings.json` + `ayudata.db` created, no new crash report; log error only the known
  `background.jpg` lookup. Install: `fork/install.sh /Users/Shared/AyuBuild/test/AyuGram.app` (owner present).
- Not installed: `fork/install.sh` closes the owner's AyuGram; install only on the owner's word.
