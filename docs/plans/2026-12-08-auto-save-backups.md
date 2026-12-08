<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Auto Save Backups (Crash Recovery)

**Date:** 2026-12-08
**Status:** Proposed. All decisions in [section 3](#3-decisions) confirmed on 2026-12-08; decision 3 (where backups go) was changed by the user: first to the system's application support folder, then, on the same day, to each platform's proper folder for this kind of file (state data on Linux, Application Support on macOS, Local AppData on Windows). Checked against `main` at `9fe84539`. Closes the `TODO.md` item _Create auto save for backup reasons._

## 1. Goal

If Mapiah stops without the user saving (it crashes, it is killed, the computer loses power or the operating system crashes), the user loses at most a few minutes of work.

While the user edits, Mapiah regularly writes a **backup copy** of every file with unsaved changes to its own backup folder. It **never writes to the user's files**: saving them is still the user's decision. When Mapiah exits normally, it deletes the backups, since every change was saved or deliberately dropped (the unsaved-changes guard asks about each one). So backups found at startup mean the last session ended abnormally, and Mapiah offers to recover them.

This is not "auto save to the original file". That is out of scope (decision 10).

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Unsaved state of a `.th2` file | `TH2FileEditController.hasUnsavedChanges` (`th2_file_edit_controller.dart:642`) | Undo history, an unsaved broken-file baseline, or a dirty text session. Counts new unnamed files. |
| `.th2` file contents as Save writes them | `TH2FileEditController._encodedFileContents()` (`:3053`), `TH2FileWriter.toBytes` (`th2_file_writer.dart:763`) | Serializes the live model with the file's encoding and line ending. Synchronous, on the UI isolate. |
| `.th2` text mode buffer | `TH2TextEditController.content` / `isDirty` (`th2_text_edit_controller.dart:153`, `:221`) | The text being edited, which may not parse yet. |
| `thconfig`/`.th` text tabs | `THTextEditorController` (`THTextEditorBuffer.content`, `isDirty`) | The text being edited. |
| Writing a file | `TH2FileEditController._writeFile` (`:3659`) | `writeAsBytesSync(..., flush: true)` straight onto the target file. |
| Save results | `saveTH2File` / `saveAsTH2File` (`:3253`, `:3325`), `THTextEditorController.save` (`th_text_editor_controller.dart:464`) | Return statuses, so a hook can tell whether a save worked. |
| Unsaved-changes guard | `MPUnsavedChangesGuard` (`mp_unsaved_changes_guard.dart`) | Asks Save / Don't save / Cancel before closing tabs, reloading, opening or closing a project and quitting. |
| Quit | `MPWindowPlacementController.saveAndClose` / `handleExitRequest` (`mp_window_placement_controller.dart:374`, `:397`) | Asks the guard, saves the window placement, exits. |
| App folders | `MPDirectoryAux` (`mp_directory_aux.dart`) | `<Documents>/Mapiah/Config`, `<Documents>/Mapiah/Projects`, created on demand. Mapiah's own code doesn't use the platform's application data folders, but on Linux the settings already live in `~/.local/share/io.github.rsevero.mapiah/` (`$XDG_DATA_HOME` joined to `APPLICATION_ID` from `linux/CMakeLists.txt`): `shared_preferences`, which `MPSettingsController` uses, writes `shared_preferences.json` there. `xdg_directories` (with `stateHome`) is already in `pubspec.lock`, through `path_provider_linux`. |
| Settings | `MPSettingID`, `MPSettingType`, `MPSettingID.intRanges` (`controllers/types/mp_setting_type.dart`), settings page | `int` settings with a range check exist (`Main_RecentProjectsCount`). |

Mapiah keeps no copy of unsaved work anywhere today: a crash loses everything since the last save.

## 3. Decisions

All confirmed on 2026-12-08.

1. **What is backed up:** every open file whose changes would be lost:
   * `.th2` files with `hasUnsavedChanges`, on the canvas or in text mode, named or new. New unnamed files are included, since they have no copy on disk at all.
   * `thconfig`/`.th` text tabs with `isDirty`.
   * Tab-less `.th2` controllers kept by the project tree with unsaved changes (they are in `MPGeneralController`'s registry like the others).
2. **What a backup holds:** the text the user would get by saving:
   * `.th2` on the canvas: `TH2FileWriter.toBytes` on the live model, as Save writes it (same encoding, line ending and formatting options).
   * `.th2` in text mode with a dirty session, and broken `.th2` files being fixed: the session's text as it is, even if it doesn't parse. It is what the user typed, and recovery puts it back into the text editor, where its problems show.
   * `thconfig`/`.th`: the buffer's text.
3. **Where** (changed by the user on 2026-12-08): never next to the user's files (which are often in git repositories or synced folders), not in Documents (often synced to the cloud), and never in a cache folder (`~/.cache`, `~/Library/Caches`), which cleanup tools and the system may empty at any time while the backups are the last copy of the user's work. Each platform's own rules for application files decide the folder, given by a new `MPDirectoryAux.autosave()`:

   | Platform | Folder | Why |
   |---|---|---|
   | Linux | `$XDG_STATE_HOME/io.github.rsevero.mapiah/Autosave/`, by default `~/.local/state/io.github.rsevero.mapiah/Autosave/` | The XDG Base Directory spec puts in `$XDG_STATE_HOME` data that should persist between restarts but isn't important or portable enough for `$XDG_DATA_HOME`, such as the "current state of the application that can be reused on a restart (view, layout, open files, undo history…)". Crash-recovery backups are that: temporary and tied to this machine. Neovim keeps its swap and undo files there too. Under Flatpak 1.13 and later `XDG_STATE_HOME` points into the sandbox (`~/.var/app/io.github.rsevero.mapiah/.local/state`). |
   | macOS | `~/Library/Application Support/io.github.rsevero.mapiah/Autosave/` (inside the app's container when sandboxed) | Apple puts files an app creates and must keep in Application Support, not in Caches, which the system may purge. `~/Library/Autosave Information` belongs to Apple's `NSDocument` autosave, which Mapiah doesn't use. |
   | Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave\` | Microsoft keeps Roaming AppData (`%APPDATA%`, what `getApplicationSupportDirectory()` returns on Windows) for small settings that follow the user between machines; large or machine-specific data goes to Local AppData. Backups can be large and refer to this machine's paths and running process; roaming them could show them on another computer as a crashed session. |

   The application ID is `APPLICATION_ID` (`linux/CMakeLists.txt`) and `PRODUCT_BUNDLE_IDENTIFIER` (`macos/Runner/Configs/AppInfo.xcconfig`); the Windows subfolders are `CompanyName` and `ProductName` from `windows/runner/Runner.rc`, the same ones `path_provider_windows` uses under `%APPDATA%`.

   * Each running Mapiah gets its own **session folder**, `Autosave/<start time ms>-<pid>/`, so two Mapiah windows running at once never take each other's backups for a crashed session's.
   * Each backed-up file gets two files there: the content, `<n>.backup`, and its description, `<n>.json`: kind (`th2`, `th2Text`, `text`), original path (empty for new files), the tab's display name, the time of the backup, the original file's modification time and size when the file was opened or last saved, and the encoding. `<n>` is a counter the session hands out per file, so names never depend on the original path.
   * Each write goes to a temporary file in the same folder, flushed, then renamed over the old backup, so a power loss during the write leaves the previous backup whole.
4. **How Mapiah tells a crashed session from a running one:** the session folder holds `session.lock`, which the running Mapiah keeps open with an exclusive lock (`RandomAccessFile.lock(FileLock.exclusive)`) for its whole run. The operating system drops the lock when the process ends, however it ends. At startup, Mapiah tries to lock each other session's `session.lock` without waiting: if it gets the lock, that session is dead and its backups can be recovered; if not, another Mapiah is still running and its folder is left alone.
5. **When:** a new setting, _Auto save backup interval (minutes)_ (`Main_AutoSaveIntervalMinutes`, integer from 0 to 60, default **2**), in the Main section of Settings. 0 turns backups off. Every interval Mapiah backs up the files that changed since their last backup, and only those: each file keeps a change counter, so an idle Mapiah writes nothing.
   * The tick waits while a pointer gesture is in progress (moving elements, drawing a line, freehand drawing, panning), so serialization never stutters a drag; it runs right after the gesture ends.
   * Turning the setting to 0 deletes the current session's backups.
6. **When backups are deleted:**
   * A file is saved (Save or Save As): its backup is deleted, since the file on disk now holds the work.
   * A file stops having unsaved changes in any other way (undo back to the saved state, _Revert_, _Discard changes_, reload, or _Don't save_ in the guard followed by the close): its backup is deleted.
   * A tab is closed or a project is closed: the backups of the files it drops are deleted.
   * Normal exit: after the guard has let the quit go on, the whole session folder is deleted.
7. **Recovery at startup:** when dead sessions have backups, Mapiah shows a _Recover unsaved work_ dialog before opening anything else (the command line's file or project opens after it). It lists one row per backed-up file: its name, its folder (or _New file_), the time of the backup, and a warning when the original file changed on disk after the backup was taken (its modification time or size differ from those recorded) or no longer exists. Each row has _Recover_ and _Discard_ check marks: _Recover_ checked by default. Buttons: _Recover selected_, _Discard all_, and closing the dialog, which keeps everything to ask again at the next start.
   * Discarding deletes the backup. When a dead session has no backups left, its folder is deleted.
   * _Discard all_ asks for confirmation first, since it can't be undone.
8. **How a file is recovered:** recovered work comes back as **unsaved changes**, never written to the original file by itself. The user reviews it and then saves or drops it with the usual tools, and the guard protects it as it protects any unsaved change.
   * `.th2` with an existing original: Mapiah opens the original file in a tab, switches it to text mode and puts the backup's text into the text session, which is then dirty. Leaving text mode applies it to the canvas through the usual validation; text with problems stays in the text editor with its diagnostics. This reuses the TH2 text editing path, so recovery needs no new model-merging code.
   * `.th2` whose original is missing, or a new unnamed file: Mapiah opens a new unnamed `.th2` tab with the backup's text in text mode. Saving it asks for a name (Save As), suggesting the original name.
   * `thconfig`/`.th`: the file opens in its text tab (standalone, without opening the project) and the buffer gets the backup's text (`setContent`), so the tab is dirty. A missing original opens as a new unnamed text tab.
   * The recovered backup files stay in the dead session folder until the recovered tab is saved, discarded or closed; then they are deleted. If Mapiah crashes again before that, the current session's own backups of the same work (taken by the new session's timer) cover it, and the old backup is still there as well.
9. **Performance:** serializing a large `.th2` file runs on the UI isolate. Backups only run for changed files, at most once per interval, and never during a gesture. Writing is asynchronous (`writeAsBytes`, `flush: true`). If profiling shows visible stalls on large files, a later step can move the text serialization of text-mode buffers (plain strings) to an isolate; the model serialization can't move as easily.
10. **Out of scope:** writing automatically to the user's own files; keeping several generations of backups per file; backups of files that have no unsaved changes; restoring the open tabs, zoom and selection of the crashed session.

## 4. Steps

### 4.1 Settings and folder

* `MPSettingID.Main_AutoSaveIntervalMinutes`, `MPSettingType.int`, default `mpAutoSaveIntervalDefaultMinutes` (2), range `mpAutoSaveIntervalMinMinutes` (0) to `mpAutoSaveIntervalMaxMinutes` (60) in `MPSettingID.intRanges`, all constants in `mp_constants.dart`. Localized label _Auto save backup interval (minutes)_ / _Intervalo do backup automático (minutos)_ (`_localizedSettingName`), with a hint that 0 turns it off.
* `MPSettingsController.autoSaveIntervalMinutes`, clamped to the range.
* `mpAutosaveDirectory = 'Autosave'` in `mp_constants.dart`.
* `MPDirectoryAux.autosave()` (cached as `rootDirectory` is, and created with `create(recursive: true)` as `config()` is) picks the base folder per platform (decision 3):
  * **Linux:** `xdg_directories`' `stateHome` (handles `XDG_STATE_HOME` and the `~/.local/state` fallback) joined to the application ID. Add `xdg_directories` as a direct dependency in `pubspec.yaml` (it is already resolved, through `path_provider_linux`). The application ID comes from a constant `mpApplicationID = 'io.github.rsevero.mapiah'` in `mp_constants.dart`, with a test checking that it matches `APPLICATION_ID` in `linux/CMakeLists.txt`.
  * **macOS:** `getApplicationSupportDirectory()`, which already is `~/Library/Application Support/<bundle id>/`.
  * **Windows:** `getApplicationSupportDirectory()` gives `%APPDATA%\<company>\<product>\`; take its path relative to the `APPDATA` environment variable and join it to `LOCALAPPDATA`, so the company and product folders stay exactly those `path_provider_windows` uses. If either variable is missing or the path isn't under `APPDATA`, fall back to `getApplicationSupportDirectory()` and log it. `getApplicationCacheDirectory()` also lands in Local AppData on Windows, but it means "purgeable" on the other platforms, so it isn't used.
  * The platform choice lives in a pure function, `MPDirectoryAux.autosaveBaseFor({required String platform, required Map<String, String> environment, required String applicationSupportPath, required String home})`, so tests cover all three platforms on any machine.
* Tests override the folder (a `@visibleForTesting` setter), as other tests do for Documents.

### 4.2 Backup store (no Flutter, fully testable)

New `lib/src/auxiliary/mp_autosave_store.dart`, `MPAutosaveStore`, given the autosave root folder (tests pass a temp folder):

* `Future<MPAutosaveSession> openSession()`: creates `<start ms>-<pid>/`, opens and locks `session.lock`.
* `MPAutosaveSession.write(MPAutosaveEntry entry, Uint8List content)`: writes `<n>.backup.tmp` and `<n>.json.tmp`, flushes, renames content first, description second.
* `MPAutosaveSession.delete(int n)`, `deleteAll()` (closes the lock and removes the folder).
* `Future<List<MPAutosaveRecoverable>> findRecoverable()`: lists the other session folders whose lock can be taken, reads their descriptions, skips (and logs) entries whose JSON or content is missing or unreadable, and deletes session folders left empty. A folder without `session.lock` (a session that crashed while being created) counts as dead.
* `MPAutosaveEntry`: kind, original path, display name, encoding, line ending, original modification time and size, backup time; JSON round trip.

### 4.3 Autosave controller

New `lib/src/controllers/mp_autosave_controller.dart`, `MPAutosaveController`, registered in `MPLocator` as `mpAutosaveController`, started after `MPSettingsController.initialized`:

* Holds the `MPAutosaveSession` and a map from each file controller to its entry number and the change counter of its last backup.
* A `Timer.periodic` restarted whenever the interval setting changes; stopped at 0.
* On each tick: skips while `MPGeneralController` reports a gesture in progress (a new `isPointerGestureInProgress` flag set by the canvas listener on pointer down and cleared on pointer up / cancel), otherwise backs up every open file whose change counter moved since its last backup and that still has unsaved changes.
* **Change counters:** `TH2FileEditController.autosaveRevision` incremented in `updateUndoRedoStatus` (every executed, undone or redone command) and whenever the text session's content changes; `THTextEditorController.autosaveRevision` incremented in `setContent`. Plain ints, not MobX observables, so incrementing them triggers nothing.
* **Content:** `TH2FileEditController.autosaveContent()` returns the kind and bytes from decision 2 (canvas: `_encodedFileContents()`; dirty or broken text session: the session text encoded with the file's encoding). It returns null when serialization throws (for example `TH2UnsupportedLineEndingException`); the tick logs it and keeps the previous backup. `THTextEditorController.autosaveContent()` returns its buffer's text.
* **Cleanup hooks** (decision 6): a MobX `reaction` per file controller on `hasUnsavedChanges` / `isDirty` deletes the backup when it turns false (this covers save, undo back to saved, revert, discard and reload); `MPGeneralController.removeFileTab` and the disposal of tab-less controllers delete the backups of the controllers they dispose.
* **Exit:** `MPWindowPlacementController.saveAndClose` and `handleExitRequest` call `mpAutosaveController.endSession()` after the guard and before the window closes. It cancels the timer and deletes the session folder.
* Run `build_runner` in the worktree only if the controller ends up using MobX annotations; commit its `.g.dart`.

### 4.4 Recovery

* At startup, in `TH2FileTabsPage.initState`'s first post-frame callback, before the command line's file or project is opened: `findRecoverable()`; if not empty, show `MPAutosaveRecoveryDialog` (`lib/src/widgets/mp_autosave_recovery_dialog.dart`), with its buttons in `MPDialogBottomWidget`.
* Rows as in decision 7: file name, folder or _New file_, backup time (local time, short format), and the warnings _The file changed on disk after this backup_ / _The file no longer exists_.
* `MPAutosaveRecoveryAux.recover(MPAutosaveRecoverable item)`, per decision 8:
  * `.th2`: `MPGeneralController` opens the original (or a new file), then `TH2FileEditController.enterTextModeWithContent(String text)`, a new entry point into the text mode that opens the session with the file's current text as its baseline and the backup's text as its content, so _Discard changes_ goes back to the file on disk.
  * `thconfig`/`.th`: opens the standalone text tab, then `setContent(backupText)`.
  * Links the recovered controller to the backup so the cleanup hooks delete it when that tab is saved, discarded or closed.
* A recovery failure (unreadable backup, open fails) shows the error and keeps the backup for the next start.

### 4.5 Localization and help

* New `.arb` strings (EN and PT), then `flutter gen-l10n`: the setting label and hint; the dialog's title _Recover unsaved work_ / _Recuperar trabalho não salvo_, its explanation (_Mapiah didn't close normally. These files had unsaved changes._ / _O Mapiah não foi fechado normalmente. Estes arquivos tinham alterações não salvas._), _New file_, _Backup from {time}_, the two warnings, _Recover selected_, _Discard all_, and the _Discard all_ confirmation.
* Help pages `assets/help/{en,pt}/mp_settings_page_help.md`, Main section: **Auto save backup interval (minutes)** with its index entry: what is backed up, where, that the user's files are never written, 0 turns it off, default 2.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`: a _Crash recovery_ section: when the dialog appears, what _Recover_ does (the work comes back as unsaved changes, in text mode for `.th2` files) and how to keep it (save).
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail.

* **`MPAutosaveStore`** (temp folders): `write` then `findRecoverable` from a second store returns nothing while the first session's lock is held, and returns the entry after the session's lock is released without `deleteAll` (simulated crash); `deleteAll` leaves no folder; an interrupted write (`.tmp` left behind, rename never done) keeps the previous backup; missing or corrupt JSON entries are skipped; empty dead session folders are deleted; JSON round trip of `MPAutosaveEntry`.
  * The lock test must pass on Windows too (see "Test-Specific Rules" in `coding-guidelines.md`): open the lock from a second `RandomAccessFile` in the same process, or spawn a short `dart` process if Windows locks behave differently within one process.
* **Folder (`MPDirectoryAux.autosaveBaseFor`):** Linux with `XDG_STATE_HOME` set uses it; without it, `<home>/.local/state`; both joined to the application ID. macOS uses the application support path as given. Windows maps `<APPDATA>\Mapiah developers\Mapiah` to `<LOCALAPPDATA>\Mapiah developers\Mapiah`, and falls back to the application support path when `LOCALAPPDATA` is missing or the path isn't under `APPDATA`. `mpApplicationID` matches `APPLICATION_ID` in `linux/CMakeLists.txt`.
* **Setting:** default 2, clamped to 0–60; the settings page shows it in the Main section and rejects 61.
* **`MPAutosaveController`** with a fake timer (`fake_async`): a file with unsaved changes is backed up after one interval; an unchanged file isn't written again; a gesture in progress delays the backup until it ends; setting 0 stops the timer and deletes the backups; saving, undoing back to the saved state, _Discard changes_ and closing the tab each delete the backup; `endSession` removes the folder; a new unnamed file is backed up; a text-mode file with text that doesn't parse is backed up as text.
* **Content:** the canvas backup of a loaded `.th2` file with one command applied equals what `saveTH2File` then writes; a `thconfig` backup equals its buffer.
* **Recovery (widgets):** with a dead session holding a `.th2` and a `thconfig` backup, the dialog lists both; _Recover selected_ opens the `.th2` tab in text mode with the backup's text and dirty, and the `thconfig` tab dirty with the backup's text; leaving text mode applies it; _Discard all_ (confirmed) deletes the backups; closing the dialog keeps them; a changed original shows the warning; a missing original opens as a new file.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.4.0 (unreleased), **New features**, when implemented: "Mapiah keeps backup copies of files with unsaved changes, every 2 minutes by default, in an `Autosave` folder in the system's folder for application state (`~/.local/state` on Linux, Application Support on macOS, Local AppData on Windows), without touching the files themselves. If Mapiah crashes or the computer loses power, the next start offers to recover the unsaved work, which comes back as unsaved changes to review and save. The new _Auto save backup interval (minutes)_ setting in the Main section of Settings sets the interval; 0 turns backups off." A new feature that breaks nothing: MINOR, consistent with 1.4.0 (see Versioning in `AGENTS.md`).
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Stalls on large files:** serialization is synchronous on the UI isolate. Mitigated by changed-files-only, the interval and the gesture check (decision 9); measure on the largest test `.th2` files during implementation.
* **File locks on unusual file systems:** these folders are normally local, but a home folder on a network share may not support advisory locks. If locking throws, the controller logs it and treats the session as running (never offers its backups) rather than risk showing a running instance's files as crashed.
* **Flatpak and macOS sandbox:** both folders are inside each sandbox's own folder, which the app can always write; no new permission is needed. Check on the Flatpak build that `XDG_STATE_HOME` is set into the sandbox; with an older Flatpak that doesn't set it, `stateHome` falls back to `~/.local/state` relative to the sandbox's `HOME`, which is still writable.
* **Backups of private work:** they hold the same text as the user's files, in the same user's own application data; no new exposure.
* **Users can't find the backups by hand:** the folders are hidden on Linux and macOS. The help page names each platform's folder, for users who want to look at the backups without Mapiah.
* **Recovering over newer work:** if the user edited the original elsewhere after the crash, recovering puts the old backup into the text editor as unsaved changes. The changed-on-disk warning tells them, and _Discard changes_ returns to the file on disk.
