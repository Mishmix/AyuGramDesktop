# AyuGram Desktop 7.4.7 — phase 2a handoff

`/Volumes/T7/AyuGramDev/AyuGramDesktop` · `codex/merge-7.4.7`

- HEAD `a3696b300d6a471a095edfdf712e98794811eb8f`
- Phase 1 HEAD `7229fc93176d88893adc5b3e012314777333afb5`
- Merge `5434cf5d602625a039d0cdc0e17068f69d0bcc75` from AyuGram dev `0f2a31bb420de98f331990432265b131b8d836b5` and Telegram Desktop 7.4.7 `85d55638476185e9af32aac888371ef9da06cfb9`
- lib_ui `3741734b2535028fc212d3b1e499db8c7c027c21`
- codegen `735a9a418b7bce092a42a85507f86d91e53e9db6`
- lib_tl `eb38efe1447ae02883f9619ec899b4fe21309b95`
- lib_icu `7e55ddbcda78145b1fdb55c1f07f39299fa263f6`

96 conflicts in the superproject, including the two gitlink conflicts, and 2 content conflicts inside lib_ui. Codegen merged cleanly. lib_ui and codegen both have local branches named `codex/merge-7.4.7`. lib_tl and lib_icu retain their dev pins. The four fork URLs point to Mishmix. All other direct pins match the upstream tag. Checked out 40 direct and 7 nested submodules at the pinned commits.

## Ayu hooks adapted to 7.4.7

Paths in this section are relative to `Telegram/SourceFiles/`.

- **Ghost mode.** Read policy remains in `data/data_histories.cpp:737`. Poll voting relooks up the live item before applying ghost read at `api/api_polls.cpp:352`. The local and server mark-read actions remain at `window/window_main_menu.cpp:777`. Story close restores temporary ghost state at `media/view/media_view_overlay_widget.cpp:9190`.
- **Send confirmation.** The shared gate at `history/view/controls/history_view_voice_record_bar.cpp:3399` covers immediate and preview voice/video while passing upstream source, trim and TTL. Caption restoration at `boxes/send_files_box.cpp:955` runs on true cancel. Archive and stash paths remain available. GIF confirmation at `chat_helpers/gifs_list_widget.cpp:554` is independent of upstream story selection.
- **Local premium.** `data/data_histories.cpp:89` and `history/history_item_helpers.cpp:1049` normalize plain quote emoji on the wire and in local placeholders while retaining the upstream rich quote and its offset.
- **Anti-recall and MessageShot.** `history/view/history_view_bottom_info.cpp:508` keeps deleted, edited and burnt markers with upstream full dates. `history/view/history_view_element.cpp:1730` applies one comments guard to paint, layout and hit testing. The Ayu edited/deleted history implements the new view-delegate method in `ayu/ui/message_history/history_inner.cpp`.
- **Profile and media.** Contact rows use the mutual badge in `boxes/contacts_box.cpp:56`. The hidden-media check moved into shared layout at `info/media/info_media_provider.cpp:511`. ID, copy and date actions use upstream blocks at `info/profile/info_profile_actions.cpp:1413`. The new saved-music pill subscribes to artwork and adaptive tint at `info/profile/info_profile_music_button.cpp:98`.
- **Settings and appearance.** Filter actions are wired at `info/info_wrap_widget.cpp:570`. Ayu redirects coexist with upstream option import at `settings/settings_experimental.cpp:152`. The removed translation heading is restored for `ayu/ui/settings/settings_general.cpp:37`. lib_ui keeps the monospaced preference at `ui/style/style_core_font.cpp:134` and the easing override at `ui/wrap/slide_wrap.cpp:68`.

## Hook inventory outside ayu/

| Metric | dev | HEAD |
| --- | ---: | ---: |
| Files with an Ayu include | 159 | 158 |
| Lines matching AyuSettings, ayu::, AyuFeatures or AyuState | 303 | 303 |

The include-file count loses the deleted saved-music strip and the retired settings-menu allowlist. The replacement saved-music pill adds an Ayu include. Ayu Filters provides its actions through the upstream virtual menu path.

The voice recorder drops two duplicate settings lookups into a shared send gate. The message view drops two duplicate shot checks into the shared element predicate, which adds one line. The GIF paint condition adds one line. Removing the music strip removes two settings references, and its replacement pill adds four.

## Account storage, updates and network scope

- The 39 files flagged by the deviation checker now match `v7.4.7` exactly. `storage_domain`, `storage_account` and `main_domain.cpp` use the tagged `key_data` migration, wallet-aware trailer and passcode implementation. The compatibility adapters for the 7.2.9 format were removed. To roll back, restore both the old app and the data snapshot that `tools/install.sh` takes before first launch.
- Auth keys, the key binder, parked auth, reconnect and idle-session retirement follow the tag. Both upload cleanup paths in `storage/file_upload.cpp` (`Uploader::stopSessions` and `Uploader::removeDcIndex`) call upstream `killSessionsByShift`. The AyuGram 200 ms upload interval remains. Static signature review found no required changes in `Telegram/SourceFiles/ayu/`.
- The tagged configuration, Wallet startup and menus, Toncenter transport, keyring, journal, TON Connect, on-chain gifts and persistent widget storage are in place. `api/api_updates.cpp` uses all five tagged Wallet update handlers and retains the AyuGram Ghost Mode online-status hook. macOS and the packaged Linux desktop entry register `ton` alongside `tg` and `tonsite`. AyuGram branding, icons, stable bundle ID, Debug suffix and data-name selection remain in place.
- The existing account and transport differences are `main_domain.h` for AyuGram account limits and `dedicated_file_loader.h` for larger download chunks and more in-flight requests. `localimageloader.cpp` retains image quality and local premium emoji normalization, `localstorage.cpp` retains Ayu settings persistence and the fork update prefix, and `storage_sparse_ids_list.cpp` retains the saved-deleted-messages range guard. These differences predate the merge.
- CMake and updater entry points still disable automatic checks and queued installs. The AyuGram release link remains available for manual updates. The correction used the official tag and existing fork code. The build remains for phase 2b. The lead runs the launch and live traffic checks.

## Static verification and limits

- The conflict index, diff check and tracked marker scans are clean in the superproject and all 47 submodule checkouts. The worktree is clean.
- 147 Ayu C/C++/ObjC and style files are present in the merged CMake source lists, including three styles in `Telegram/cmake/td_ui.cmake`. The upstream list audit excludes only `intro_start.cpp` and its header, which AyuGram direct sign-in intentionally omits.
- The production TL generator emitted layer 234 with Ayu's no-forward and restriction accessors at its unchanged lib_tl pin. The upstream pin is unchanged, the MTProto core schema is unchanged and 61 Ayu-referenced TL declarations matched. The generator emitted its existing Python invalid-escape warnings and exited successfully.
- The Ayu API review checked removed headers, generated language/style symbols, the new view delegate and changed signatures found in the call sites. Actual compile/link coverage and UI verification remain in phase 2.
- On the phase 2a commit, `upstream-deviation-check.sh v7.4.7 dev HEAD` returned `OK` with the existing allow-list. The keyword diff showed dev features such as TON gift filters, donations and the two Ayu message-footer layouts, plus retained fork packaging and repository cleanup. The removed Telegram-branded Linux metainfo listed TON as a capability. The packaged AyuGram desktop entry now registers the same `ton` scheme.
- Phase 2a rechecked the conflict index, marker scans, diff whitespace, 47 pinned submodules, all 147 Ayu CMake entries, layer 234 and the generated Ayu TL accessors. The macOS plist and Linux desktop schemes match the tag. Compile, link and runtime behavior remain unverified by request.

## Phase 2b result (2026-12-04, lead)

- Local Release arm64 build on the M3 Pro succeeded at 03:29 (Libraries via prepare.py on T7, app via
  `fork/build-resilient.sh`). Fixes needed: Rust stage `MACOSX_DEPLOYMENT_TARGET=11.0` (22f1430ef8, macOS 27 ld) and
  three compile errors in 76145a9997 (`AyuNoForwards` on the edit path, `MTPDbotInlineMessageWidget` arm in both
  `telegram_helpers.cpp` matchers, `data_chat_participant_status.h` before `window_session_controller_link_info.h`).
- Bundle: one.ayugram.AyuGramDesktop 7.4.7, arm64, only system dylibs, TelegramWidgetHelper present. Stripped
  binary 295 MB (unstripped 985 MB), app 334 MB.
- Smoke test on an empty `-workdir` next to the running 7.2.9: separate instance, Qt 6.12.0 on Metal, DB migration
  V1, RCManager list loaded, `ayu_settings.json` + `ayudata.db` created, 0.3% CPU idle after 6 min, no crash report.
  Only log error is `background.jpg` lookup, present in the 7.2.9 log too. Window screenshot not taken (no
  computer-use grant at night).
- Not yet done: real install over 7.2.9 (needs the owner's passcode) and items 1-7 below on a logged-in account.

## Phase 2 runtime checklist

1. First launch with isolated storage and test accounts. Check fresh sign-in, restart, account switch, logout, language change, reconnect during transfers, and cross-DC upload/download including reuse after an idle session retires. Confirm automatic update checks and queued installs stay disabled.
2. Take a pre-launch backup of a disposable 7.2.9 fixture. Open the fixture in 7.4.7 and check `key_data` migration, account list, local passcode unlock and rotation, auto-lock, restart, chats, local settings and deleted/edited history. Verify rollback to 7.2.9 using the pre-launch app and data backup. Use the install script's pre-launch backup for the real upgrade.
3. Toggle Ghost Mode per account from the menu and drawer. Verify read, typing, story view, interaction read, local Mark Read and confirmed server Mark Read across ordinary chats and forums.
4. Send plain and rich local-premium quotes. Try immediate and preview voice/round video, trimming, one-time media, scheduled send, caption cancel/stash, sticker send, drag and archive pack/unpack. Check GIF confirmation and story picker behavior.
5. Edit and delete text, media and albums from a second account. Open deleted/edited history and test markers, clipboard, MessageShot, hidden media and expiring media. Test profile IDs, music artwork and adaptive color, including fast profile switches and missing artwork.
6. Check filter actions, similar-channel visibility, settings links and experimental redirects, translation, streamer masking, fonts after restart, avatar/bubble rounding, tray and menu labels, and ordinary external-link confirmation.
7. With an eligible test account, check Wallet menu and settings, Wallet initialization and unlock, balance/history refresh, `ton://` and TON Connect prompts, and on-chain gift actions. Restart and verify persisted Wallet state and widget local storage.

## Conflict resolutions

- `.agents/shared/build-lock-recovery.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/shared/test-loop.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/continue/SKILL.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/continue/agents/openai.yaml` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/continue/references/consolidate-pending-tasks.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/continue/references/split-required-task.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/perform-task/SKILL.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/perform-task/references/phase-prompts.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/perform-task/references/pipeline.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/process-inbox/SKILL.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/process-inbox/scripts/workspace.py` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.agents/skills/process-inbox/scripts/workspace_test.py` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/ai-workflow-adapter.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/commands/continue.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/commands/crash-reports-process.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/commands/perform-task.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/commands/process-inbox.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.claude/scripts/crash_triage.py` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.github/workflows/canary-bot-api.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/canary.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/docker.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/linux.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/mac.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/mac_packaged.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/snap.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.github/workflows/win.yml` — Kept the dev workflow deletion to avoid enabling upstream CI or releases on the fork.
- `.grok/ai-workflow-adapter.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.grok/commands/continue.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `.grok/commands/process-inbox.md` — Kept the AyuGram dev cleanup of upstream agent instructions.
- `AGENTS.md` — Kept the AyuGram agent guide and its no-build instruction.
- `README.md` — Kept the AyuGram feature description and distribution instructions.
- `Telegram/Resources/winrc/Telegram.rc` — Bumped file/product versions to 7.4.7 while keeping AyuGram and Radolyn branding.
- `Telegram/Resources/winrc/Updater.rc` — Bumped updater resource version to 7.4.7 while keeping fork branding.
- `Telegram/SourceFiles/api/api_polls.cpp` — Kept the upstream poll styles and re-resolved the voted message before applying Ayu ghost read.
- `Telegram/SourceFiles/boxes/peer_list_controllers.cpp` — Kept upstream guarded topic picker and moved the Ayu badge and middle-click to the new contacts box.
- `Telegram/SourceFiles/boxes/peers/edit_peer_info_box.cpp` — Used upstream settings blocks and preserved the Ayu forward restriction state in fill/save.
- `Telegram/SourceFiles/boxes/send_files_box.cpp` — Combined upstream archive actions with sticker send, Ayu send hooks and caption restore on cancel.
- `Telegram/SourceFiles/boxes/send_files_box.h` — Kept upstream stash and Ayu caption-restoration callbacks.
- `Telegram/SourceFiles/boxes/share_box.cpp` — Kept upstream story repost timing and Ayu forwarding.
- `Telegram/SourceFiles/chat_helpers/gifs_list_widget.cpp` — Combined full-mode GIF confirmation and deferred refresh with upstream early story selection.
- `Telegram/SourceFiles/chat_helpers/gifs_list_widget.h` — Retained separate flags for Ayu confirmation and upstream early selection.
- `Telegram/SourceFiles/chat_helpers/tabbed_selector.cpp` — Configured GIF confirmation in full mode and early selection in stories.
- `Telegram/SourceFiles/config.h` — Kept AyuGram GUID and API configuration. Upstream removed v1 updater keys and updates are manual.
- `Telegram/SourceFiles/core/click_handler_types.cpp` — Adapted the Ayu skip-warning preference to upstream URL context and kept explicit fallback confirmation.
- `Telegram/SourceFiles/core/local_url_handlers.cpp` — Kept Ayu and Extera settings routes alongside upstream Premium routing.
- `Telegram/SourceFiles/core/update_checker.cpp` — Used the upstream updater interface, disabled checks and queued installs, kept the AyuGram manual release link.
- `Telegram/SourceFiles/core/version.h` — Set 7004007 and 7.4.7 while keeping AyuGram AppId, AppName and AppFile.
- `Telegram/SourceFiles/data/data_histories.cpp` — Normalized local-premium emoji on plain wire quotes while preserving rich quote fragments and offsets.
- `Telegram/SourceFiles/data/stickers/data_stickers.cpp` — Kept Ayu three-second notice and upstream sticker chunk size.
- `Telegram/SourceFiles/dialogs/dialogs_inner_widget.cpp` — Kept ID search row offsets and upstream keyboard deselection at the top.
- `Telegram/SourceFiles/dialogs/dialogs_row.cpp` — Stored upstream community badges and invalidated active-dependent Ayu avatar and TTL caches.
- `Telegram/SourceFiles/dialogs/ui/dialogs_suggestions.cpp` — Kept the Qt application dependency and Ayu story visibility settings.
- `Telegram/SourceFiles/history/history_item_helpers.cpp` — Normalized plain local-placeholder replies and kept rich quote payloads.
- `Telegram/SourceFiles/history/history_item_text.cpp` — Mapped shown summaries into the multipart clipboard API while preserving normal image slots.
- `Telegram/SourceFiles/history/history_widget.cpp` — Kept Ayu composer visibility and adapted to the upstream bot-menu widget. Guarded caption restoration.
- `Telegram/SourceFiles/history/view/controls/history_view_compose_controls.cpp` — Applied Ayu composer visibility and geometry to the new bot-menu widget.
- `Telegram/SourceFiles/history/view/controls/history_view_voice_record_bar.cpp` — Shared immediate and preview send confirmation, retaining upstream source, trimming and TTL.
- `Telegram/SourceFiles/history/view/history_view_bottom_info.cpp` — Combined Ayu deleted, edited and burnt marks, Zalgo handling and time formatting with full dates.
- `Telegram/SourceFiles/history/view/history_view_bottom_info.h` — Widened flags so FullDate and Ayu deleted and burnt flags are disjoint.
- `Telegram/SourceFiles/history/view/history_view_message.cpp` — Kept shot right-action suppression and used the shared comments predicate.
- `Telegram/SourceFiles/history/view/history_view_scheduled_section.cpp` — Kept attachment tracking and guarded draft text restoration on cancel.
- `Telegram/SourceFiles/history/view/history_view_service_message.cpp` — Kept Ayu timestamp next to the upstream Gram-transfer layout and selection.
- `Telegram/SourceFiles/history/view/media/history_view_document.cpp` — Used the upstream owned TTL-stop callback and kept expiring-media replay and shot guards.
- `Telegram/SourceFiles/history/view/media/history_view_gif.cpp` — Applied media-editor and Ayu shot guards for round-video dates.
- `Telegram/SourceFiles/history/view/media/history_view_theme_document.cpp` — Kept shot progress suppression, the upstream media-editor guard and Qt include.
- `Telegram/SourceFiles/info/info.style` — Retired replaced saved-music strip styles. The top-bar style owns thumbnail sizing.
- `Telegram/SourceFiles/info/info_wrap_widget.cpp` — Kept upstream self QR and restored filter add, exclude, shadow-ban and regex actions.
- `Telegram/SourceFiles/info/media/info_media_provider.cpp` — Moved the hidden-message check into shared profile and global media creation.
- `Telegram/SourceFiles/info/profile/info_profile_actions.cpp` — Ported peer, DC and forum IDs, copy and registration-date actions to upstream VerticalBlocks.
- `Telegram/SourceFiles/info/profile/info_profile_inner_widget.cpp` — Kept similar-channel visibility and routed saved music through the new top bar.
- `Telegram/SourceFiles/info/saved/info_saved_music_common.cpp` — Removed the deleted strip after porting its artwork and context menu to the pill.
- `Telegram/SourceFiles/info/saved/info_saved_music_common.h` — Kept MusicTag and removed the retired strip declaration.
- `Telegram/SourceFiles/intro/intro_start.cpp` — Kept AyuGram direct sign-in and removed the unlisted upstream welcome source.
- `Telegram/SourceFiles/intro/intro_widget.cpp` — Kept upstream dependencies used by direct sign-in and removed the obsolete intro start include.
- `Telegram/SourceFiles/iv/iv_controller.cpp` — Kept Ayu streamer-mode hooks and upstream Qt host handling.
- `Telegram/SourceFiles/media/player/media_player_dropdown.cpp` — Kept Ayu speed debounce and upstream boost timing.
- `Telegram/SourceFiles/media/view/media_view_overlay_widget.cpp` — Kept Ayu save behavior and story ghost-state restoration alongside upstream OS screenshot protection.
- `Telegram/SourceFiles/platform/mac/global_menu_mac.mm` — Kept AyuGram branding and Ghost Mode actions with upstream menu localization.
- `Telegram/SourceFiles/platform/mac/launcher_mac.mm` — Kept upstream macOS relaunch and update-failure fallback with updater disabled.
- `Telegram/SourceFiles/platform/mac/tray_mac.mm` — Kept Ayu tray settings and upstream macOS account icon visibility.
- `Telegram/SourceFiles/platform/mac/window_title_mac.mm` — Applied upstream title alignment to the AyuGram label.
- `Telegram/SourceFiles/settings/business/settings_shortcut_messages.cpp` — Kept attachment tracking and guarded caption restoration in quick replies.
- `Telegram/SourceFiles/settings/sections/settings_main.cpp` — Kept Ayu settings links and registration helpers alongside upstream includes.
- `Telegram/SourceFiles/settings/sections/settings_notifications.cpp` — Combined Ayu avatar rounding with upstream smooth intersecting clip.
- `Telegram/SourceFiles/settings/settings_common_session.cpp` — Removed the old fixed menu allowlist. Ayu Filters supplies actions through the upstream virtual menu.
- `Telegram/SourceFiles/settings/settings_experimental.cpp` — Kept Ayu option redirects and upstream import/export and description styling.
- `Telegram/SourceFiles/ui/chat/chat_style_radius.h` — Kept Ayu applied and preview radius APIs alongside the upstream corner enum.
- `Telegram/SourceFiles/window/window_filters_menu.cpp` — Kept upstream style dependencies and Ayu filter settings.
- `Telegram/SourceFiles/window/window_main_menu.cpp` — Kept local and server mark-read actions and the upstream gated menu slot.
- `Telegram/SourceFiles/window/window_session_controller.cpp` — Kept the hide-all-chats gate around upstream initial filter and section navigation.
- `Telegram/codegen` — Pinned the local submodule merge with upstream code generation and Ayu language/wide-style generation.
- `Telegram/lib_ui` — Pinned the local submodule merge with Ayu fonts, styles and streamer hooks.
- `docs/building-win.md` — Kept AyuGram Windows build instructions and toolset selection.
- `lib/xdg/com.ayugram.desktop.desktop` — Kept the AyuGram identity and restored the tagged `ton` scheme in phase 2a.
- `lib/xdg/org.telegram.desktop.metainfo.xml` — Kept the fork appstream identity and deletion of the upstream file.
- `snap/snapcraft.yaml` — Kept AyuGram's prior removal of upstream Snap packaging.

### Forked submodules

- Telegram/lib_ui/ui/style/style_core_font.cpp — Combined upstream font backend and Windows smoothing with the Ayu monospaced preference.
- Telegram/lib_ui/ui/wrap/slide_wrap.cpp — Applied the Ayu easing override to upstream guarded animation completion.
- Telegram/codegen merged without conflicts.
