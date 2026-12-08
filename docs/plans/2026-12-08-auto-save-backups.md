<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Auto Save Backups (Crash Recovery)

**Date:** 2026-12-08
**Status:** Proposed. All decisions in [section 3](#3-decisions) confirmed on 2026-12-08, decision 11 (recovery reopens the crashed session's project) after the checks of [section 4](#4-checks-against-the-code), extended on the same day so the project is always reopened first, `.th2` files included; decision 3 (where backups go) was changed by the user: first to the system's application support folder, then, on the same day, to each platform's proper folder for this kind of file (state data on Linux, Application Support on macOS, Local AppData on Windows). Checked against `main` at `9fe84539`. Closes the `TODO.md` item _Create auto save for backup reasons._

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
   * `thconfig`/`.th` files with unsaved text: every path in `THProjectController`'s pending content (`_pendingContent`, mirrored in `dirtyFilePaths`), with or without an open tab ([section 4](#4-checks-against-the-code), check 2).
   * Tab-less `.th2` controllers kept by the project tree with unsaved changes (they are in `MPGeneralController`'s registry like the others).
2. **What a backup holds:** the text the user would get by saving:
   * `.th2` on the canvas: `TH2FileWriter.toBytes` on the live model, as Save writes it (same encoding, line ending and formatting options).
   * `.th2` in text mode with a dirty session, and broken `.th2` files being fixed: the session's text as it is, even if it doesn't parse. It is what the user typed, and recovery puts it back into the text editor, where its problems show.
   * `thconfig`/`.th`: the project's pending content for the path.
3. **Where** (changed by the user on 2026-12-08): never next to the user's files (which are often in git repositories or synced folders), not in Documents (often synced to the cloud), and never in a cache folder (`~/.cache`, `~/Library/Caches`), which cleanup tools and the system may empty at any time while the backups are the last copy of the user's work. Each platform's own rules for application files decide the folder, given by a new `MPDirectoryAux.autosave()`:

   | Platform | Folder | Why |
   |---|---|---|
   | Linux | `$XDG_STATE_HOME/io.github.rsevero.mapiah/Autosave/`, by default `~/.local/state/io.github.rsevero.mapiah/Autosave/` | The XDG Base Directory spec puts in `$XDG_STATE_HOME` data that should persist between restarts but isn't important or portable enough for `$XDG_DATA_HOME`, such as the "current state of the application that can be reused on a restart (view, layout, open files, undo history…)". Crash-recovery backups are that: temporary and tied to this machine. Neovim keeps its swap and undo files there too. Under Flatpak 1.13 and later `XDG_STATE_HOME` points into the app's own data folder, named after the **Flatpak's** app ID, which isn't the binary's: the Flatpak from flatpak.mapiah.org (`packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml`) is `org.mapiah.mapiah`, so its backups go to `~/.var/app/org.mapiah.mapiah/.local/state/io.github.rsevero.mapiah/Autosave/`. |
   | macOS | `~/Library/Application Support/io.github.rsevero.mapiah/Autosave/` (inside the app's container when sandboxed) | Apple puts files an app creates and must keep in Application Support, not in Caches, which the system may purge. `~/Library/Autosave Information` belongs to Apple's `NSDocument` autosave, which Mapiah doesn't use. |
   | Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave\` | Microsoft keeps Roaming AppData (`%APPDATA%`, what `getApplicationSupportDirectory()` returns on Windows) for small settings that follow the user between machines; large or machine-specific data goes to Local AppData. Backups can be large and refer to this machine's paths and running process; roaming them could show them on another computer as a crashed session. |

   The application ID is `APPLICATION_ID` (`linux/CMakeLists.txt`) and `PRODUCT_BUNDLE_IDENTIFIER` (`macos/Runner/Configs/AppInfo.xcconfig`); the Windows subfolders are `CompanyName` and `ProductName` from `windows/runner/Runner.rc`, the same ones `path_provider_windows` uses under `%APPDATA%`.

   * Each running Mapiah gets its own **session folder**, `Autosave/<start time ms>-<pid>/`, so two Mapiah windows running at once never take each other's backups for a crashed session's.
   * Each backed-up file gets two files there: the content, `<n>.backup`, and its description, `<n>.json`: kind (`th2`, `th2Text`, `text`), original path (empty for new files), whether the file belongs to the session's project (decision 11), the tab's display name, the time of the backup, the original file's modification time and size when the file was opened or last saved, and the encoding. `<n>` is a counter the session hands out per file, so names never depend on the original path.
   * The session folder also holds `session.json`, with the root configuration file of the project open in that Mapiah (empty without one), rewritten whenever a project is opened, closed or replaced. Mapiah is single-project, so a session has at most one project.
   * Each write goes to a temporary file in the same folder, flushed, then renamed over the old backup, so a power loss during the write leaves the previous backup whole.
4. **How Mapiah tells a crashed session from a running one:** the session folder holds `session.lock`, which the running Mapiah keeps open with an exclusive lock (`RandomAccessFile.lock(FileLock.exclusive)`) for its whole run. The operating system drops the lock when the process ends, however it ends. At startup, Mapiah tries to lock each other session's `session.lock` without waiting: if it gets the lock, that session is dead and its backups can be recovered; if not, another Mapiah is still running and its folder is left alone. A Mapiah never probes its own session folder, and keeps the lock of a dead session it took until its recovery dialog is answered, so two Mapiah windows starting at once never recover the same backups ([section 4](#4-checks-against-the-code), check 4).
5. **When:** a new setting, _Auto save backup interval (minutes)_ (`Main_AutoSaveIntervalMinutes`, integer from 0 to 60, default **2**), in the Main section of Settings. 0 turns backups off. Every interval Mapiah backs up the files that changed since their last backup, and only those: each file keeps a change counter, so an idle Mapiah writes nothing.
   * The tick waits while a pointer gesture is in progress (moving elements, drawing a line, freehand drawing, panning), so serialization never stutters a drag; it runs right after the gesture ends.
   * Turning the setting to 0 deletes the current session's backups.
6. **When backups are deleted:**
   * A file is saved (Save or Save As): its backup is deleted, since the file on disk now holds the work.
   * A file stops having unsaved changes in any other way (undo back to the saved state, _Revert_, _Discard changes_, reload, or _Don't save_ in the guard followed by the close): its backup is deleted.
   * A tab is closed or a project is closed: the backups of the files it drops are deleted.
   * Normal exit: after the guard has let the quit go on, the whole session folder is deleted.
7. **Recovery at startup:** when dead sessions have backups, Mapiah shows a _Recover unsaved work_ dialog before opening anything else (the command line's file or project opens after it, decision 11). It groups the rows by session project: one group per project, named after its root file, and a group for files outside any project. Each row is one backed-up file: its name, its folder (or _New file_), the time of the backup, and a warning when the original file changed on disk after the backup was taken (its modification time or size differ from those recorded) or no longer exists. Each row has _Recover_ and _Discard_ check marks: _Recover_ checked by default for the first project group and the no-project group, unchecked for other project groups (only one project opens per start, decision 11). Buttons: _Recover selected_, _Discard all_, and closing the dialog, which keeps everything to ask again at the next start.
   * Discarding deletes the backup. When a dead session has no backups left, its folder is deleted.
   * _Discard all_ asks for confirmation first, since it can't be undone.
8. **How a file is recovered:** recovered work comes back as **unsaved changes**, never written to the original file by itself. The user reviews it and then saves or drops it with the usual tools, and the guard protects it as it protects any unsaved change.
   * `.th2` with an existing original: Mapiah opens the original file in a tab, switches it to text mode and puts the backup's text into the text session, which is then dirty. Leaving text mode applies it to the canvas through the usual validation; text with problems stays in the text editor with its diagnostics. This reuses the TH2 text editing path, so recovery needs no new model-merging code.
   * `.th2` whose original is missing, or a new unnamed file: Mapiah opens a new unnamed `.th2` tab with the backup's text in text mode. Saving it asks for a name (Save As), suggesting the original name.
   * `thconfig`/`.th`: always inside their project, see decision 11.
   * Files of the session's project, `.th2` included, are recovered only after that project is open (decision 11).
   * The recovered backup files stay in the dead session folder until the recovered tab is saved, discarded or closed; then they are deleted. If Mapiah crashes again before that, the current session's own backups of the same work (taken by the new session's timer) cover it, and the old backup is still there as well.
9. **Performance:** serializing a large `.th2` file runs on the UI isolate. Backups only run for changed files, at most once per interval, and never during a gesture. Writing is asynchronous (`writeAsBytes`, `flush: true`). If profiling shows visible stalls on large files, a later step can move the text serialization of text-mode buffers (plain strings) to an isolate; the model serialization can't move as easily.
10. **Out of scope:** writing automatically to the user's own files; keeping several generations of backups per file; backups of files that have no unsaved changes; restoring the open tabs, zoom and selection of the crashed session.
11. **Recovery reopens the crashed session's project first** (confirmed on 2026-12-08; replaces the first proposal, a standalone text tab for `thconfig`/`.th` files, which the code doesn't support: [section 4](#4-checks-against-the-code), check 2; extended the same day to every file of the project, since opening a project closes its open tabs: check 6):
   * **Always the project first.** If any row of a project group is recovered, Mapiah opens that project (`openProject(root, forceConfigShape: true)`) before recovering any file, and only then recovers the group's files into it: `.th2` files as decision 8 says, `thconfig`/`.th` files in their text tabs with the backup's text (`setContent`), so the tabs and the project are dirty and the usual Save and the guard apply. The user gets back the context they were working in: project tree, Therion runs, the project's unsaved-file tracking.
   * **Files outside any project** (standalone `.th2` files, new unnamed files) are recovered after the project opens, as decision 8 says.
   * **One project per start.** With several crashed sessions of different projects, only one project group can be recovered at a start; checking a row of a second project group unchecks the first group's rows, with a short note in the dialog. The other groups' backups stay for the next start, or the user picks _Save a copy as…_ for them.
   * **Recovery wins over the command line.** When the command line names a different project, the crashed session's project opens with its recovered work instead, and Mapiah shows a message that the command-line project wasn't opened (the user can open it from the recent projects list once the recovered work is saved). Opening the command-line project afterwards would only make the guard ask about the work just recovered. A command-line `.th2` file outside the project still opens after recovery.
   * **When the project can't be opened** (its root file is missing, or the open fails): its group's rows offer _Save a copy as…_ instead of _Recover_. The same goes for a `thconfig`/`.th` file that is no longer part of the opened project. A `.th2` file of that project is still recovered, as a standalone file, as decision 8 says.
   * _Save a copy as…_ writes the backup's text to a file the user picks (never over the original without the file dialog's own overwrite question) and then deletes the backup. Leaving a row unchecked keeps its backup for the next start.

## 4. Checks against the code

Done on 2026-12-08, against `main` at `5d86f7ca`, before splitting the work into phases. Each check says what it changed in this plan.

1. **Recovering a `.th2` file needs no new text-mode entry point.** `TH2FileEditController.enterTextMode()` (`th2_file_edit_controller.dart:2092`) opens a session whose baseline (`TH2TextEditController.installBaseline`, `th2_text_edit_controller.dart:245`) is the loaded file's text, raw for broken files (`_enterBrokenTextModeGated`). `TH2TextEditController.setContent` (`:313`) then puts any text in the buffer as a user edit: `isDirty` becomes true, idle validation runs and _Discard changes_ goes back to the baseline, the file on disk. So recovery is: register the controller (`MPGeneralController.getTH2FileEditController`, or `getTH2FileEditControllerForNewFile` for a new file), open its tab (`addFileTab`; `enterTextMode` returns early without an open tab), `await load()`, `await enterTextMode()`, then `setContent(backupText)`. `setContent` returns false while the buffer is locked (`isReadOnly`), so recovery checks the result and, if false, retries once after the gated operation ends. A file whose model can't be shown as text (`TH2UnsupportedLineEndingException`, a lone `\r`) doesn't enter text mode; recovery then reports it and offers _Save a copy as…_. **Changed:** step 5.4 drops `enterTextModeWithContent`.
2. **`thconfig`/`.th` text can't be recovered in a standalone tab.** Text tabs are opened only from the project tree (`th_project_tree_node_widget.dart:458`) and project search (`th_project_search_widget.dart:126`). A `THTextEditorController` not bound to a project accepts edits (`setContent`, `th_text_editor_controller.dart:332`) but its `save()` returns `unknownPath` (`:464`); only Save As would work. The unsaved text of project files lives in `THProjectController`: `registerTextContentChange` (`th_project_controller.dart:376`) stores it in `_pendingContent` through `_setPending`, which adds the path to `dirtyFilePaths`, and `_clearPending` (`:434`) removes it; `_currentRevision[path]` advances with every change. So pending content can exist without an open tab (multi-file replace edits through temporary controllers, `th_project_search_controller.dart:808`). **Changed:** decisions 1, 2 and 8, new decision 11, steps 5.3 and 5.4: text backups come from the project controller, keyed by path, with `_currentRevision` as their change counter and `dirtyFilePaths` as their cleanup signal.
3. **The gesture flag has a natural home.** `MPListenerWidget` (`lib/src/widgets/mp_listener_widget.dart`) receives every pointer down, move, up and cancel on the canvas and already tracks `isPrimaryButtonDragging`. It can count pressed pointers (down adds, up and cancel remove; trackpad pan/zoom start and end count too) and publish `MPGeneralController.isPointerGestureInProgress` while the count is above zero. Keyboard nudges aren't gestures: one nudge is one command. **Changed:** step 5.3 names the widget.
4. **File locks differ between platforms.** `RandomAccessFile.lock` uses `fcntl` record locks on Linux and macOS and `LockFileEx` on Windows. `fcntl` locks belong to the process: a second lock on the same file from the **same process** always succeeds, and closing **any** handle the process has on that file drops the process's lock on it. `LockFileEx` locks belong to the handle, so a second handle in the same process is refused. Consequences:
   * A Mapiah must never probe its own session folder (it would always "get" the lock on Linux and macOS) and must never open its own `session.lock` a second time, even to read it, since closing that handle would drop the lock.
   * The crash-detection test can't take the lock from a second `RandomAccessFile` in the test process on Linux and macOS. It needs a second process: a tiny Dart script under `test/auxiliary/` run with `Process.start(<dart executable>, [script, sessionDir])` that takes the lock, prints a ready line and waits; killing it simulates the crash. The store's liveness check sits behind a small interface (`MPAutosaveSessionProbe`), so every other store test uses a fake probe and stays in-process.
   * **Changed:** decision 4, step 5.2 and the tests.
5. **Settings plumbing is as expected.** `MPSettingID.intRanges` (`mp_setting_type.dart:116`) and the settings page's range message already exist for `Main_RecentProjectsCount`; the new interval setting follows it unchanged.
6. **Opening a project closes its open tabs.** `THProjectController.openProject` begins with `_beginProjectLifecycleTransition` (`th_project_controller.dart:291`, called from `openProject` at `:188`), which closes every tab whose file belongs to the incoming or outgoing project (`MPGeneralController.closeProjectFileTabs`) and disposes the tab-less project controllers (`disposeTablessTH2Controllers`). The unsaved-changes guard is asked by the callers before that, not inside it. A `.th2` file recovered before its project opens would be closed by that same opening, and with the guard skipped its recovered text would be lost. **Changed:** decision 11 opens the project before recovering any file, and step 5.4 enforces the order.

## 5. Steps

### 5.1 Settings and folder

* `MPSettingID.Main_AutoSaveIntervalMinutes`, `MPSettingType.int`, default `mpAutoSaveIntervalDefaultMinutes` (2), range `mpAutoSaveIntervalMinMinutes` (0) to `mpAutoSaveIntervalMaxMinutes` (60) in `MPSettingID.intRanges`, all constants in `mp_constants.dart`. Localized label _Auto save backup interval (minutes)_ / _Intervalo do backup automático (minutos)_ (`_localizedSettingName`), with a hint that 0 turns it off.
* `MPSettingsController.autoSaveIntervalMinutes`, clamped to the range.
* `mpAutosaveDirectory = 'Autosave'` in `mp_constants.dart`.
* `MPDirectoryAux.autosave()` (cached as `rootDirectory` is, and created with `create(recursive: true)` as `config()` is) picks the base folder per platform (decision 3):
  * **Linux:** `xdg_directories`' `stateHome` (handles `XDG_STATE_HOME` and the `~/.local/state` fallback) joined to the application ID. Add `xdg_directories` as a direct dependency in `pubspec.yaml` (it is already resolved, through `path_provider_linux`). The application ID comes from a constant `mpApplicationID = 'io.github.rsevero.mapiah'` in `mp_constants.dart`, with a test checking that it matches `APPLICATION_ID` in `linux/CMakeLists.txt`.
  * **macOS:** `getApplicationSupportDirectory()`, which already is `~/Library/Application Support/<bundle id>/`.
  * **Windows:** `getApplicationSupportDirectory()` gives `%APPDATA%\<company>\<product>\`; take its path relative to the `APPDATA` environment variable and join it to `LOCALAPPDATA`, so the company and product folders stay exactly those `path_provider_windows` uses. If either variable is missing or the path isn't under `APPDATA`, fall back to `getApplicationSupportDirectory()` and log it. `getApplicationCacheDirectory()` also lands in Local AppData on Windows, but it means "purgeable" on the other platforms, so it isn't used.
  * The platform choice lives in a pure function, `MPDirectoryAux.autosaveBaseFor({required String platform, required Map<String, String> environment, required String applicationSupportPath, required String home})`, so tests cover all three platforms on any machine.
* Tests override the folder (a `@visibleForTesting` setter), as other tests do for Documents.

### 5.2 Backup store (no Flutter, fully testable)

New `lib/src/auxiliary/mp_autosave_store.dart`, `MPAutosaveStore`, given the autosave root folder (tests pass a temp folder):

* `Future<MPAutosaveSession> openSession()`: creates `<start ms>-<pid>/`, opens and locks `session.lock`.
* `MPAutosaveSession.setProject(String? rootPath)`: rewrites `session.json` (temporary file, then rename). The autosave controller calls it from a `reaction` on `THProjectController`'s root path, so every way of opening, closing or replacing a project counts.
* `MPAutosaveSession.write(MPAutosaveEntry entry, Uint8List content)`: writes `<n>.backup.tmp` and `<n>.json.tmp`, flushes, renames content first, description second.
* `MPAutosaveSession.delete(int n)`, `deleteAll()` (closes the lock and removes the folder).
* `Future<List<MPAutosaveRecoverable>> findRecoverable()`: lists the other session folders (never its own) whose lock the `MPAutosaveSessionProbe` can take (check 4), keeps those locks until `releaseRecoverable()`, reads their `session.json` and descriptions, skips (and logs) entries whose JSON or content is missing or unreadable, and deletes session folders left empty. A folder without `session.lock` (a session that crashed while being created) counts as dead.
* `MPAutosaveSessionProbe`: `tryLock(File lockFile)` returning a held lock or null; the real one uses `RandomAccessFile.lock(FileLock.exclusive)` in non-blocking mode and treats a `FileSystemException` as "running".
* `MPAutosaveEntry`: kind, original path, whether it belongs to the session's project, display name, encoding, line ending, original modification time and size, backup time; JSON round trip.

### 5.3 Autosave controller

New `lib/src/controllers/mp_autosave_controller.dart`, `MPAutosaveController`, registered in `MPLocator` as `mpAutosaveController`, started after `MPSettingsController.initialized`:

* Holds the `MPAutosaveSession` and a map from each backed-up file (a TH2 controller, or a project text path) to its entry number and the change counter of its last backup.
* A `Timer.periodic` restarted whenever the interval setting changes; stopped at 0.
* On each tick: skips while `MPGeneralController` reports a gesture in progress (a new `isPointerGestureInProgress` flag, published by `MPListenerWidget` from its count of pressed pointers, check 3), otherwise backs up every open file whose change counter moved since its last backup and that still has unsaved changes.
* **Change counters:** `TH2FileEditController.autosaveRevision`, incremented in `updateUndoRedoStatus` (every executed, undone or redone command) and whenever the text session's content changes (`setContent`, through the owner). Project text files use `THProjectController`'s `_currentRevision[path]`, exposed read-only as `textRevisionOf(path)`. Plain ints, not MobX observables, so incrementing them triggers nothing.
* **Content:** `TH2FileEditController.autosaveContent()` returns the kind and bytes from decision 2 (canvas: `_encodedFileContents()`; dirty or broken text session: the session text encoded with the file's encoding). It returns null when serialization throws (for example `TH2UnsupportedLineEndingException`); the tick logs it and keeps the previous backup. Project text files: a new read-only `THProjectController.pendingTextContents` (an unmodifiable view of `_pendingContent`) gives each dirty path's text, together with the project's root path for the entry.
* **Cleanup hooks** (decision 6): a MobX `reaction` per TH2 controller on `hasUnsavedChanges` deletes its backup when it turns false (this covers save, undo back to saved, _Discard changes_ and reload); a `reaction` on `THProjectController.dirtyFilePaths` deletes the backup of a text path that leaves the set (save, _Revert_, project closed or reloaded; `.th2` paths in the set are ignored there, since their controllers have their own reaction). `MPGeneralController.removeFileTab` and the disposal of tab-less TH2 controllers delete the backups of the controllers they dispose.
* **Exit:** `MPWindowPlacementController.saveAndClose` and `handleExitRequest` call `mpAutosaveController.endSession()` after the guard and before the window closes. It cancels the timer and deletes the session folder.
* Run `build_runner` in the worktree only if the controller ends up using MobX annotations; commit its `.g.dart`.

### 5.4 Recovery

* At startup, in `TH2FileTabsPage.initState`'s first post-frame callback, before the command line's file or project is opened: `findRecoverable()`; if not empty, show `MPAutosaveRecoveryDialog` (`lib/src/widgets/mp_autosave_recovery_dialog.dart`), with its buttons in `MPDialogBottomWidget`.
* Rows as in decision 7: file name, folder or _New file_, backup time (local time, short format), and the warnings _The file changed on disk after this backup_ / _The file no longer exists_.
* `MPAutosaveRecoveryAux.recover(MPAutosaveRecoverable item)`, per decision 8:
  * `.th2`: as check 1 shows: register the controller (`getTH2FileEditController(filename: original)`, or `getTH2FileEditControllerForNewFile` for a new file or a missing original, with the backup's encoding), `addFileTab`, `await load()` for an existing original, `await enterTextMode()`, `setContent(backupText)` (retried once if the buffer was locked). No new text-mode entry point.
  * **Order** (decision 11, check 6): 1. if a project group has recovered rows, `await openProject(root, forceConfigShape: true)` and check that it opened (no `thProjectOpenFailed`, root not a `THMissingFileNode`); 2. that group's `.th2` files; 3. its `thconfig`/`.th` files; 4. the files outside any project. No file of the project is recovered before step 1 has finished.
  * `thconfig`/`.th`: for each recovered file still part of the opened project, `getTextEditorController(path)`, `addFileTab(path)`, wait for its load (`loadState == loaded`), then `setContent(backupText)`. Rows that can't be recovered in that project, and any row the user picks _Save a copy as…_ for, go through `FilePicker.saveFile` and write the backup's text with its encoding.
  * **Command line:** after recovery, a command-line `.th2` file opens as usual; a command-line project different from the recovered one is not opened, and Mapiah shows _The project given on the command line wasn't opened, so that the recovered work isn't lost._ (with its path). When nothing was recovered (dialog closed, or everything discarded), the command line opens as usual.
  * Links the recovered controller to the backup so the cleanup hooks delete it when that tab is saved, discarded or closed.
* A recovery failure (unreadable backup, open fails) shows the error and keeps the backup for the next start.

### 5.5 Localization and help

Each string and help entry lands in the phase that adds what it describes (5.6), never all at the end.

* New `.arb` strings (EN and PT), then `flutter gen-l10n`:
  * phase 2: the setting label and hint;
  * phase 3: the dialog's title _Recover unsaved work_ / _Recuperar trabalho não salvo_, its explanation (_Mapiah didn't close normally. These files had unsaved changes._ / _O Mapiah não foi fechado normalmente. Estes arquivos tinham alterações não salvas._), _New file_, _Backup from {time}_, the two warnings, _Recover selected_, _Save a copy as…_ / _Salvar uma cópia como…_, _Discard all_, the _Discard all_ confirmation, the messages for a row that can't be recovered in the opened project, the one-project-per-start note, and the command-line project message.
* Help pages `assets/help/{en,pt}/mp_settings_page_help.md`, Main section, phase 2: **Auto save backup interval (minutes)** with its index entry: what is backed up, each platform's folder (decision 3), that the user's files are never written, 0 turns it off, default 2.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, phase 3: a _Crash recovery_ section: when the dialog appears, what _Recover_ does (the work comes back as unsaved changes, in text mode for `.th2` files, after reopening their project for project files), one project per start, the command-line project being skipped, _Save a copy as…_, and how to keep the work (save).
* No keyboard shortcut changes.

### 5.6 Phases

Each phase is one commit (or more) with its tests, passes `flutter analyze` and the whole suite, and leaves Mapiah working. **Each phase also finishes its own documentation**: the `.arb` strings, help pages (EN and PT) and `CHANGELOG.md` entry for what it adds, and this plan's **Status** (which phases are done, and any difference from the plan). The last phase doesn't write the documentation; it checks the feature and its documentation as a whole and completes what the earlier phases missed.

| Phase | Steps | What the user sees after it | Its own documentation | Depends on |
|---|---|---|---|---|
| 1. Folder and store | 5.1 (folder only: `mpApplicationID`, `xdg_directories`, `MPDirectoryAux.autosave()`, `autosaveBaseFor`), 5.2 (`MPAutosaveStore`, `session.json`, `MPAutosaveSessionProbe`, the helper process for the lock test) | Nothing. | `CHANGELOG.md` **Infrastructure maintenance**: the folder helper and the backup store; plan status. | — |
| 2. Writing backups | 5.1 (the setting, its range and its settings page label), 5.3 (controller, change counters, the session's project through `setProject`, `pendingTextContents`, `textRevisionOf`, the gesture flag in `MPListenerWidget`, cleanup reactions, `endSession` on quit) | The new setting; backups appear in the Autosave folder while files have unsaved changes and disappear on save and on a normal quit. Nothing reads them yet, so a crash still needs a manual copy from the folder. | Setting strings; settings help page entry (EN/PT); `CHANGELOG.md` **New features**: the setting and the backups, with their folders (the entry says they are kept for crash recovery, and phase 3 adds the recovery to the same entry); plan status. | 1 |
| 3. Recovery | 5.4 (dialog grouped by project, reopening the session's project first, `.th2` recovery through `enterTextMode` + `setContent`, project text recovery, _Save a copy as…_, linking recovered files to their backups, order with the command line) | The feature: after a crash, the next start offers the work back. | Dialog strings; _Crash recovery_ section of the home help page (EN/PT); the `CHANGELOG.md` entry completed with the recovery, as in section 7; plan status. | 2 |
| 4. Check and complete | No new feature code. See the checklist below. | Only fixes the checks bring up. | Whatever the checks find missing. | 3 |

Phase 2 may be merged before phase 3 is ready: its backups are harmless, and having them on disk early lets phase 3 be tried on real backups.

**Phase 4 checklist** (fix anything it finds, in the same phase):

* **Behavior against the plan:** each decision of section 3 holds in the running app; every difference is either fixed or written into this plan's **Status** with its reason.
* **Manual checks per platform:** on Linux, macOS and Windows, and on the Flatpak (see the next item): the Autosave folder is where decision 3 says; a killed Mapiah (`kill -9`, Task Manager's _End task_) leaves backups and the next start offers them; a normal quit leaves none; two Mapiah windows open at once don't offer each other's backups; a large `.th2` file shows no stutter at the backup tick.
* **Flatpak:** on a Flatpak built from `packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml` at or after commit `87a44aed` (1.4.0), which gives the Flatpak `--filesystem=host` instead of `--filesystem=home`, so the check runs with the permissions users will have:
  * backups go to `~/.var/app/org.mapiah.mapiah/.local/state/io.github.rsevero.mapiah/Autosave/`, inside the sandbox's own data folder, and not to the host's `~/.local/state`, even though host access would allow writing there (`XDG_STATE_HOME` must still point into the sandbox);
  * a killed Flatpak Mapiah's backups are offered at its next start; a normal quit leaves none;
  * a native Mapiah and the Flatpak running at the same time don't see each other's sessions (separate folders). The help page says that a crash in one is recovered only by the same one;
  * recovery opens files and projects outside the home folder (a USB drive under `/run/media` or `/media`, a disk under `/mnt`), which only host access allows.
* **Documentation as a whole:** the help pages (EN and PT) say the same thing, match the final behavior and name the right folders; their index entries exist; the settings page help and the home help page point to each other where useful; every new string has its PT translation and no all-caps.
* **`CHANGELOG.md`:** the 1.4.0 entries from phases 1 to 3 read as one coherent user entry plus infrastructure entries, without repeating each other or describing intermediate states (such as phase 2's backups without recovery); the version is still right for the changes (see Versioning in `AGENTS.md`).
* **Tests:** the tests of section 6 all exist; the lock test passes on Windows (CI or a Windows machine).
* **Close out:** mark the `TODO.md` item done; set this plan's **Status** to implemented, with the test numbers and any differences.

## 6. Tests

Write each test first and see it fail.

* **`MPAutosaveStore`** (temp folders): `write` then `findRecoverable` from a second store returns nothing while the first session's lock is held, and returns the entry after the session's lock is released without `deleteAll` (simulated crash); `deleteAll` leaves no folder; an interrupted write (`.tmp` left behind, rename never done) keeps the previous backup; missing or corrupt JSON entries are skipped; empty dead session folders are deleted; JSON round trip of `MPAutosaveEntry`.
  * Every store test uses a fake `MPAutosaveSessionProbe`, except one crash-detection test per platform that runs the real probe against a helper process (check 4): the helper takes the lock and prints a ready line; while it runs, `findRecoverable` skips its folder; after it is killed, the folder is recoverable. On Windows the same test also passes with a second handle in the test process, but the helper process is used everywhere so the test means the same thing on every platform (see "Test-Specific Rules" in `coding-guidelines.md`). A test also checks that `findRecoverable` never lists the store's own session.
* **Folder (`MPDirectoryAux.autosaveBaseFor`):** Linux with `XDG_STATE_HOME` set uses it; without it, `<home>/.local/state`; both joined to the application ID. macOS uses the application support path as given. Windows maps `<APPDATA>\Mapiah developers\Mapiah` to `<LOCALAPPDATA>\Mapiah developers\Mapiah`, and falls back to the application support path when `LOCALAPPDATA` is missing or the path isn't under `APPDATA`. `mpApplicationID` matches `APPLICATION_ID` in `linux/CMakeLists.txt`.
* **Setting:** default 2, clamped to 0–60; the settings page shows it in the Main section and rejects 61.
* **`MPAutosaveController`** with a fake timer (`fake_async`): a file with unsaved changes is backed up after one interval; an unchanged file isn't written again; a gesture in progress delays the backup until it ends; setting 0 stops the timer and deletes the backups; saving, undoing back to the saved state, _Discard changes_ and closing the tab each delete the backup; `endSession` removes the folder; a new unnamed file is backed up; a text-mode file with text that doesn't parse is backed up as text.
* **Content:** the canvas backup of a loaded `.th2` file with one command applied equals what `saveTH2File` then writes; a `thconfig` backup equals the project's pending content for its path, also when its tab is closed.
* **Recovery (widgets):** with a dead session whose `session.json` names a temp project and which holds a backup of one of its `.th2` files and of its `thconfig`, plus a standalone `.th2` backup: the dialog shows a project group and a no-project group; _Recover selected_ opens the project **before** any file (a test hook records the order), then the project's `.th2` tab in text mode with the backup's text and dirty (_Discard changes_ brings back the file on disk), then the `thconfig` tab with the backup's text (the project reports the path dirty), then the standalone `.th2`; the recovered project tab is still open after the project has opened (the regression check 6 guards against); leaving text mode applies the `.th2` text; _Discard all_ (confirmed) deletes the backups; closing the dialog keeps them; a changed original shows the warning; a missing `.th2` original opens as a new file; with the project's root file missing, its `thconfig` row offers only _Save a copy as…_, which writes the text and deletes the backup, while its `.th2` row is recovered standalone; two dead sessions with different projects: checking a row of the second group unchecks the first; with a different command-line project, the recovered project opens, the command-line one doesn't, and the message shows; with nothing recovered, the command-line project opens.
* **Session project:** opening, closing and replacing a project rewrites `session.json`; `findRecoverable` returns each session's project.
* **Gesture flag:** `MPListenerWidget` reports a gesture from pointer down to pointer up, and from pointer down to cancel, and with two pointers until both are up.
* Run `flutter analyze` and the whole suite.

## 7. Documentation

Written phase by phase, as 5.6 says, and checked as a whole in phase 4.

* `CHANGELOG.md`, 1.4.0 (unreleased), **New features**, the entry as it reads once phase 3 is in: "Mapiah keeps backup copies of files with unsaved changes, every 2 minutes by default, in an `Autosave` folder in the system's folder for application state (`~/.local/state` on Linux, Application Support on macOS, Local AppData on Windows), without touching the files themselves. If Mapiah crashes or the computer loses power, the next start offers to recover the unsaved work, which comes back as unsaved changes to review and save. The new _Auto save backup interval (minutes)_ setting in the Main section of Settings sets the interval; 0 turns backups off." A new feature that breaks nothing: MINOR, consistent with 1.4.0 (see Versioning in `AGENTS.md`).
* `CHANGELOG.md`, **Infrastructure maintenance**: phase 1's folder helper and backup store, and the helper process used by the lock test.
* Mark the `TODO.md` item done (phase 4).
* This plan's **Status**: updated by every phase, set to implemented by phase 4.

## 8. Risks

* **Stalls on large files:** serialization is synchronous on the UI isolate. Mitigated by changed-files-only, the interval and the gesture check (decision 9); measure on the largest test `.th2` files during implementation.
* **File locks on unusual file systems:** these folders are normally local, but a home folder on a network share may not support advisory locks. If locking throws, the controller logs it and treats the session as running (never offers its backups) rather than risk showing a running instance's files as crashed.
* **Flatpak and macOS sandbox:** both folders are inside each sandbox's own folder, which the app can always write; no new permission is needed. The Flatpak has `--filesystem=host` (since `87a44aed`), so `HOME` is the real home folder: with a Flatpak older than 1.13, which doesn't set `XDG_STATE_HOME`, `stateHome` falls back to the host's `~/.local/state`, and the native and Flatpak Mapiah then share one Autosave folder. That is still safe, since the session locks work across the sandbox (same kernel), but each would offer the other's crashed backups. Phase 4 checks the folder on a current Flatpak.
* **Backups of private work:** they hold the same text as the user's files, in the same user's own application data; no new exposure.
* **Users can't find the backups by hand:** the folders are hidden on Linux and macOS. The help page names each platform's folder, for users who want to look at the backups without Mapiah.
* **Recovering over newer work:** if the user edited the original elsewhere after the crash, recovering puts the old backup into the text editor as unsaved changes. The changed-on-disk warning tells them, and _Discard changes_ returns to the file on disk.
