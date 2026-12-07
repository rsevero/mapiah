<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Unsaved-Changes Guard

**Date:** 2026-12-07
**Status:** Phases 1 to 5 implemented on 2026-12-07, phase 1's step 4 (the save-failure message, added to phase 1 when messages moved into the phases) included. Only phase 4's manual checks on each platform (see its checklist) are left. All decisions in [section 8](#8-decisions) confirmed on 2026-12-07. Checked against `main` at `48d2288e` (v1.2.0). Section 4.1 corrected on 2026-12-07: `canSave` is built on `hasUnsavedChanges`, so widening `hasUnsavedChanges` alone would have enabled Save for broken files; `canSave` is now spelled out with its current value, and broken files keep counting only through their text session. Closes the `TODO.md` item _Create "unsaved-changes guard"_, and the gap the TH2 text editing plan left to a separate issue ([2026-09-25-th2-text-editing.md](2026-09-25-th2-text-editing.md), §2.5 and decision 7).

## 1. Goal

Mapiah never drops unsaved edits without asking. Whenever an action would throw away changes that aren't saved, Mapiah first asks the user to **Save**, **Don't save** or **Cancel**:

* **Save** saves the files, then goes on with the action. If any save fails or is cancelled (for example the Save As dialog of a new file), the action stops.
* **Don't save** goes on with the action, dropping the changes.
* **Cancel** (also Escape, or closing the dialog) stops the action; nothing changes.

It covers every kind of file Mapiah edits: `.th2` files on the canvas or in text mode, new unnamed `.th2` files, broken `.th2` files being fixed, and `thconfig`/`.th` text tabs.

## 2. Where Mapiah is today

Nothing asks. Each of these drops unsaved edits silently:

| Action | Where | What happens |
|---|---|---|
| Closing a `.th2` tab | `TH2FileEditController.close()` (`th2_file_edit_controller.dart:1725`) → `MPGeneralController.removeFileTab` | The controller is disposed. `shouldKeepTablessTH2Controller` (`mp_general_controller.dart:~236`) never keeps one with `hasUnsavedChanges`. |
| Closing a `thconfig`/`.th` tab | `THTextEditorController.close()` (`th_text_editor_controller.dart:835`) | Same: `removeFileTab` disposes the controller. |
| Quitting (window close button, Alt+F4, Cmd+Q) | `MPWindowPlacementController.saveAndClose` (`mp_window_placement_controller.dart:362`) | Saves the window placement and exits. `window_manager`'s `setPreventClose(true)` already intercepts the close, so there is a place to ask. |
| Reloading a `.th2` file | `MPGeneralController.reloadTH2File` (`:558`), from the tab's broken-file view (`th2_file_tabs_page.dart:898`) and the project tree's _Reload_ (`th_project_tree_row_context_menu_widget.dart:73`) | Replaces the controller with a fresh load from disk. |
| Opening another project | `MPDialogAux.pickProjectFile` (`mp_dialog_aux.dart:1140`), the "pick project and run Therion" flow (`:1265`, `launchProjectAndRun`) → `THProjectController.openProject` | `_beginProjectLifecycleTransition` (`th_project_controller.dart:284`) closes every project-owned tab (`closeProjectFileTabs`) and disposes every tab-less project controller (`disposeTablessTH2Controllers`), dirty or not. |
| Closing the project | `MPDialogAux.closeOpenProject` (`:1277`), from the overflow menu and the project tree → `closeProject` | Same. |
| Reloading the project | `THProjectController.reloadProject` (`:228`) | Same. No UI calls it today, but the guard covers it so a future caller can't bypass it. |

Explicit discard actions already exist and are **not** loss by accident: the text editor's _Revert_ (`THTextEditorController.revert`, `:748`) and the `.th2` text mode's _Discard changes_ (`TH2FileEditController.discardTextEdits`, `:2361`). See decision 4.

What exists to build on:

* `TH2FileEditController.hasUnsavedChanges` (`:618`): undo history, an unsaved broken-file baseline, or a dirty text session. **It misses new files**: it is built on `enableSaveButton`, which is false for `isNewFile`, so a new unnamed file with drawings reports no unsaved changes (4.1).
* `THTextEditorController.isDirty` (`:107`).
* `THProjectController.dirtyFilePaths` and `hasUnsavedChanges` (`:108`), which a reaction (`th2_file_edit_controller.dart:1216`) keeps in step with every TH2 controller's `canSave`, tab-less ones included. Only tests read `hasUnsavedChanges`.
* `THProjectController.saveAllModifiedFiles` (`:1645`), returning one `THProjectFileSaveResult` per file. Only tests call it.
* `saveTH2File()` and `saveAsTH2File()` return `TH2FileSaveStatus` (`saved`, `alreadySaved`, `cancelled`, `saveFailed`, `textHasProblems`, …); `THTextEditorController.save()` returns `THTextFileSaveResult`. So the guard can tell whether Save worked.
* `MPDialogBottomWidget` for dialog buttons.

## 3. Behavior

### 3.1 The dialog

Every question is about **one file**, shown with its tab active (3.2). Closing a tab or reloading a file with unsaved changes shows:

> **Save changes to "cave.th2"?**
> Your changes will be lost if you don't save them.
> [Don't save] [Cancel] [Save all] [**Save**]

* _Save_ is the default button (Enter).
* _Save all_ appears only when other files are still to be asked about after this one (3.2). With a single file, as on tab close and Reload, the dialog has _Don't save_, _Cancel_ and _Save_.
* For a new unnamed file, _Save_ opens the Save As dialog; cancelling it cancels the close.
* Reload uses the same dialog, so there is one pattern everywhere: _Save_ saves and then reloads (which then changes nothing), _Don't save_ reloads from disk, dropping the changes.
* A `.th2` file in text mode with text that has problems (`textHasProblems`) can't be saved: _Save_ then shows the existing problem report and the action stops.

### 3.2 Several files: one dialog per file, with its tab shown

Quitting, opening another project, closing the project and reloading it can drop several files at once. The guard asks about them **one at a time**, and before each question it shows the file:

* It **activates the file's tab**, so the user sees the drawing or text the question is about.
* If the file has **no tab** (a `.th2` file edited from the project tree, whose controller is kept tab-less), it **opens a tab** for it first. The tab reuses the existing controller, so it shows the unsaved edits.
* Then it asks with the dialog of 3.1:
  * _Save_ saves this file (new files get their Save As dialog) and goes on to the next file.
  * _Save all_ saves this file and **every remaining file**, without asking about them, then lets the action go on. Each remaining file's tab is activated (opened if needed) while it is saved, so a new file's Save As dialog, or a failure, shows the file it is about.
  * _Don't save_ leaves this file's changes to be dropped and goes on to the next file.
  * _Cancel_ stops the whole action at once: no other file is asked about, and the action doesn't happen.
* If a save fails, or a new file's Save As is cancelled, the guard stops as for _Cancel_, also in the middle of _Save all_, and the failure message names the file.
* Only when every file has been answered with _Save_ or _Don't save_, or saved by _Save all_, does the action go on.

Details:

* **Order**: the order the files appear in the project tree, files not in the project last:
  * Project files come first, in the order of a depth-first walk of the project tree from its root (`THProjectController.projectRootNode`), the order the tree shows them when every row is expanded. Collapsed rows and the tree's filter don't change it. A file that the project includes more than once is asked about once, at its first place.
  * Files not in the project come last, in the order of the tree's "Outside project" section, which lists them in tab order; new unnamed files are among them. Any other file the project tree doesn't show comes after those, in tab order.
* The tab bar scrolls to show the active tab.
* **What was already answered stays answered**: if the user cancels at the third file, the first two keep their outcome. Saved files stay saved. Files answered _Don't save_ keep their unsaved changes, since the action didn't happen and nothing was dropped.
* **Tabs opened by the guard stay open** when the action is cancelled, and the tab of the file the user stopped at stays active, so the user can deal with it. When the action goes on, they close with everything else: the project's tabs on a project action, all tabs on quit.
* The questions cover every file the action would drop, **with or without a tab**.
* For project actions, only the outgoing project's files are asked about; standalone tabs, which the project actions leave open, are not.

### 3.3 Quitting

* The guard runs before `saveAndClose` saves the window placement and exits. _Cancel_ keeps Mapiah open.
* It must cover every way to quit: the window's close button, Alt+F4, the window manager's close, and on macOS Cmd+Q and _Quit_ from the Dock. `window_manager`'s close interception covers the window close; Cmd+Q may reach Flutter through the app-exit request instead, which `AppLifecycleListener(onExitRequested:)` handles. Phase 4 checks each path on each platform and wires whichever is needed.
* A second close request while the dialog is open is ignored (`_isClosing` already guards `saveAndClose`).

## 4. Design

### 4.1 Counting unsaved changes correctly

Today (`th2_file_edit_controller.dart:612-624`):

```dart
bool get enableSaveButton =>
    !_isBroken && (_hasUndo || _hasUnsavedBaseline) && !_th2File.isNewFile;
bool get hasUnsavedChanges =>
    enableSaveButton || (_textEditController?.isDirty ?? false);
bool get canSave => hasUnsavedChanges && !_th2File.isNewFile;
```

So a new file's canvas edits never count (`enableSaveButton` is false for new files). But `hasUnsavedChanges` can't simply be widened, because other code reads it:

* **`canSave` is built on it.** It drives the Save button and Save shortcuts, `THProjectController.saveAllModifiedFiles` (`th_project_controller.dart:1583`), and the reaction (`:1216`) that keeps `THProjectController.dirtyFilePaths`, and so the tree's unsaved marks, in step.
* `shouldKeepTablessTH2Controller` (`mp_general_controller.dart:242`) and the Save As collision restore (`th2_file_edit_controller.dart:3431`, `:3443`) read it. A new file has no path, so it never reaches either; their behavior doesn't change.
* Tests assert today's values: `t3978_th2_text_mode_undo_steps_test.dart:107` (`hasUnsavedChanges == enableSaveButton` after leaving text mode) and `t3983_th2_text_mode_broken_file_save_test.dart:139` (`false` for a broken file with an unchanged text buffer).

**Broken files** must keep counting only through their text session. While a file is broken, its undo stack can hold a Properties encoding change made on the broken-file body (`_installBrokenFileBaseline`, `:3104`, drops it when the fix is installed). That change can't be saved: Save is disabled for a broken file outside text mode. Counting it would make the guard offer a _Save_ that can't work. Once the text fix is applied, `_isBroken` is false and `_hasUnsavedBaseline` is true, so the file counts through the normal path.

The new definitions:

```dart
/// Unchanged: Save needs a name and a file that isn't broken.
bool get enableSaveButton =>
    !_isBroken && (_hasUndo || _hasUnsavedBaseline) && !_th2File.isNewFile;

/// Unsaved edits that closing would lose, new files included.
bool get hasUnsavedChanges =>
    (!_isBroken && (_hasUndo || _hasUnsavedBaseline)) ||
    (_textEditController?.isDirty ?? false);

/// Unchanged value, now spelled out instead of built on hasUnsavedChanges.
bool get canSave =>
    enableSaveButton ||
    ((_textEditController?.isDirty ?? false) && !_th2File.isNewFile);
```

* `canSave` has exactly today's value for every file: today it is `(enableSaveButton || textDirty) && !isNewFile`, and `enableSaveButton` already implies `!isNewFile`. So the Save button, the shortcuts, Save All and the dirty marks don't change.
* For named files `hasUnsavedChanges` doesn't change either: the only difference from today is the dropped `!isNewFile`. Both test expectations above stay as they are.
* For new files, `hasUnsavedChanges` now counts canvas edits. A new file with an empty undo history (just created, nothing drawn) still has no unsaved changes, so closing it doesn't ask (decision 5).
* Undoing back to the saved state: `_hasUndo` stays true after undoing everything, so the file still counts as changed. Making "undone to the saved point" count as clean needs a saved-position marker in `MPUndoRedoController`, left out of this plan (see section 7).

### 4.2 The guard: `MPUnsavedChangesGuard`

A new class in `lib/src/controllers/mp_unsaved_changes_guard.dart`, available from `MPLocator`:

```dart
enum MPUnsavedChangesDecision { save, saveAll, discard, cancel }

typedef MPUnsavedChangesPrompt =
    Future<MPUnsavedChangesDecision> Function(
      MPUnsavedFile file, {
      required bool offerSaveAll,
    });

class MPUnsavedChangesGuard {
  /// Asks, one file at a time, about the unsaved files among [filenames],
  /// saving those the user chooses to save. Returns whether the caller
  /// may go on.
  Future<bool> confirmDiscard(Iterable<String> filenames);

  /// The same for every file with unsaved changes, with or without a tab.
  Future<bool> confirmDiscardAll();
}
```

* `MPUnsavedFile` holds the canonical filename, the display name (the tab's name, also for new files) and whether it is a TH2 or a text file.
* `MPGeneralController.unsavedFiles({Iterable<String>? among})` builds the list, in the order of 3.2, from both controller registries. The order comes from a new `THProjectController.projectFileOrder` (the canonical paths of a depth-first walk of `projectRootNode`, first occurrence only), followed by the outside-project files in tab order. The files are: TH2 controllers with `hasUnsavedChanges`, text editor controllers with `isDirty`. Tab-less TH2 controllers are in the registry, so they are found too. Text files always have a tab while they have unsaved changes, since closing a dirty text tab now asks.
* For each file, the guard:
  1. rechecks that it still has unsaved changes (something may have saved or closed it meanwhile) and skips it if not;
  2. calls `MPGeneralController.addFileTab(filename)`, which activates its tab or opens one, reusing the existing controller;
  3. waits for the next frame (`WidgetsBinding.instance.endOfFrame`), so the tab is on screen before the dialog appears;
  4. calls the prompt, with `offerSaveAll` true when files remain after this one;
  5. on _Save_, saves through the file's controller: `saveTH2File()` or, for new files, `saveAsTH2File()`; `THTextEditorController.save()` for text files. Any result other than `saved`/`alreadySaved` stops and returns `false`. On _Cancel_, returns `false`. On _Don't save_, goes on.
  6. on _Save all_, saves this file and then each remaining file, doing steps 1 to 3 for each before saving it, with the same stop on failure; then returns `true`.
* The prompt is injected: the app uses the dialog (4.3); tests pass a fake that returns chosen decisions and records the files it was asked about and which tab was active each time. No test needs to click a real dialog except the dialog's own widget test.
* While the guard is running, a second guarded action is refused (returns `false`), so two dialogs never stack.

### 4.3 The dialog: `MPUnsavedChangesDialog`

`lib/src/widgets/mp_unsaved_changes_dialog.dart`: the file's name, the explanation and the buttons in `MPDialogBottomWidget` (_Save all_ only when `offerSaveAll`), _Save_ focused, Escape for _Cancel_. It never covers the whole canvas, so the file behind it stays visible. Shown through `mpNavigatorKey`, since the guarded actions come from controllers without a `BuildContext`.

### 4.4 Wiring each action

Each loss path asks first, and the controller-level methods stay unguarded so internal callers and tests can still use them:

| Action | Change |
|---|---|
| Tab close (`MPFileTabWidget`'s close button, any close shortcut) | The tabs page's close handler calls `confirmDiscard([filename])`, then `close()`. |
| Reload `.th2` | `_reloadTH2File` in the tabs page and in the tree context menu call `confirmDiscard([filename])` first. |
| Open project, open project and run | `MPDialogAux.pickProjectFile` and `launchProjectAndRun` call `confirmDiscard(projectOwnedPaths)` **before** the file picker opens, so a cancelled guard doesn't waste a pick. |
| Close project | `MPDialogAux.closeOpenProject` calls `confirmDiscard(projectOwnedPaths)` first; it becomes `async`. |
| Reload project | A new `MPDialogAux.reloadOpenProject` with the guard, for any future UI caller. |
| Quit | `saveAndClose` gets a `confirmClose` callback, set in `main.dart` to `confirmDiscardAll()`; on `false` it resets `_isClosing` and returns without closing. |

`THProjectController` exposes its existing `_projectOwnedCanonicalPaths()` as a public `projectOwnedCanonicalPaths` for this.

## 5. Phases

Test first for every step (write the failing test, then the change).

**Each phase adds the messages it shows.** Every user-visible string a phase introduces goes into all `.arb` files in `lib/l10n/` in that phase, followed by `flutter gen-l10n`, and is read through `AppLocalizations`, never hardcoded and never all-caps. The phase also updates the help pages (EN and PT) for what it makes visible, and adds its `CHANGELOG.md` entry. Phase 5 only reviews that nothing was missed.

### Phase 1: counting and the guard

1. `hasUnsavedChanges` counts new files, and `canSave` is spelled out so its value doesn't change (4.1).
2. `MPGeneralController.unsavedFiles`, `MPUnsavedChangesGuard` with an injectable prompt (4.2).
3. Tests: `hasUnsavedChanges` is true for a new file with a drawing and false for an empty new file, while its `canSave` and `enableSaveButton` stay false; a new file in text mode with dirty text counts; a broken file with only a Properties encoding change on its undo stack doesn't count, and a broken file with a dirty text session does; for named files, `canSave` and `hasUnsavedChanges` keep their current values in each state (clean, canvas edit, text edit, after Save), so `dirtyFilePaths` doesn't change; the existing expectations in `t3978` and `t3983` pass unchanged; `unsavedFiles` finds tab-less dirty controllers and dirty text tabs; the guard with several files and each sequence of answers (all _Save_: all saved and `true`; _Save_ then _Don't save_: only the first saved and `true`; _Save all_ at the second of three files: the second and third saved without being asked about, `true`; _Save all_ with a failure at the third: stops, `false`; _Cancel_ at the second file: the first keeps its outcome, the third is never asked about, `false`; a failed save or a cancelled Save As: stops at it, `false`); files are asked about in project tree order (depth-first, ignoring collapsed rows and the filter, a file included twice asked about once), then outside-project files in tab order; before each question the file's tab is active, and a tab-less file gets a tab reusing its controller; tabs opened by the guard stay open after _Cancel_; a file saved meanwhile is skipped; a second call while one runs returns `false`.
4. **The save-failure message** (done). When a save started by the guard fails, the guard tells the user which file couldn't be saved and that the action was cancelled. Today `saveTH2File()` shows nothing for most failures, and a write error throws out of it, so the guard must also catch exceptions from any save, log them and treat them as a failure. A cancelled Save As is the user's own choice and shows no message; `textHasProblems` already shows the text problem report. New strings: the failure message, with the file's name (`unsavedChangesSaveFailedMessage`), shown as a snack bar through `mpNavigatorKey`, or through the guard's injected `showMessage` in tests. Tests: a save that throws stops the action, returns `false`, leaves `isRunning` false and shows the message naming the file; a cancelled Save As shows none.

### Phase 2: dialog, tab close and Reload

1. `MPUnsavedChangesDialog` (4.3) with its widget test (shows the file's name, _Save all_ only when offered, Enter saves, Escape cancels).
2. Tab close and both Reload entries (4.4).
3. Widget tests: closing a dirty tab asks, and each answer does what 3.1 says; closing a clean tab doesn't ask; Reload asks.
4. Messages: the dialog's title with the file's name, its explanation, and the buttons _Save_, _Save all_, _Don't save_ and _Cancel_.
5. Help pages: what happens to unsaved changes when closing a tab or reloading a file. `CHANGELOG.md`: a _New features_ entry, as the guard becomes visible here.

### Phase 3: project actions

1. Open, open and run, close and reload project (4.4).
2. Tests: each asks about the outgoing project's dirty files only, one at a time with each file's tab active, tab-less project files get a tab, standalone tabs are not listed, _Cancel_ leaves the project and its tabs as they were, and the picker isn't opened after _Cancel_.
3. Messages: any this phase needs beyond phase 2's dialog (none expected).
4. Help pages: that opening, closing or reloading a project asks about each of its unsaved files in turn, in project tree order, showing each file's tab, and offers _Save all_. `CHANGELOG.md` entry.

### Phase 4: quitting

1. `confirmClose` in `MPWindowPlacementController.saveAndClose` (4.4).
2. Check Cmd+Q and Dock _Quit_ on macOS, and the close paths on Windows, X11 and Wayland; add `AppLifecycleListener(onExitRequested:)` where the window close interception doesn't see them.
3. Tests: `saveAndClose` with the fake platform window: `confirmClose` returning `false` neither saves the placement nor exits, and a later close works; returning `true` behaves as today. Manual checklist per platform for the quit paths.
4. Messages: any this phase needs (none expected).
5. Help pages: that quitting asks about every unsaved file, project and standalone, in turn. `CHANGELOG.md` entry.

**How phase 4 was built.** Quitting reaches Mapiah in two ways, and both ask through the same state, so one quit asks once:

* the window's close request, through `window_manager`, handled by `MPWindowPlacementController.saveAndClose`;
* Flutter's app exit request (`System.requestAppExit`), handled by `MPWindowPlacementController.handleExitRequest` through an `AppLifecycleListener` created in `main.dart`. The engines send it on macOS for Cmd+Q and the Dock's _Quit_, on Windows when the last window gets `WM_CLOSE`, and on Linux from the Flutter view's `delete-event` handler.

While one of them asks, the other is ignored (close) or cancelled (exit request). Once the quit is confirmed, both let the closing go through without asking again, so the close and exit requests the closing itself causes don't ask twice or block it.

**Manual checklist for phase 4** (with a file with unsaved changes; each answer: _Cancel_ keeps Mapiah open and asks again on the next try; _Don't save_ quits; _Save_ saves, then quits; no second question appears; the window placement is saved on quit):

| Platform | Quit paths | Checked |
|---|---|---|
| Linux X11 | window close button, Alt+F4, the window manager's close | no |
| Linux Wayland | window close button, the compositor's close | no |
| Windows | window close button, Alt+F4, closing from the taskbar | no |
| macOS | window close button, Cmd+Q, the app menu's _Quit_, the Dock's _Quit_ | no |

### Phase 5: review for missing messages

A review only; it adds no feature. Anything missing that it finds is fixed here.

* Every user-visible string the guard shows (dialog, buttons, failure message, any notice) is in **all** `.arb` files in `lib/l10n/`, read through `AppLocalizations`, never hardcoded, never all-caps, and `flutter gen-l10n` has been run.
* Every path that can stop the action without the user's choice (a save failure, a write exception, a refused second guarded action) tells the user, or has a stated reason not to.
* The help pages (EN and PT) describe every guarded action: tab close, Reload, project open, close and reload, and quitting.
* `CHANGELOG.md` has an entry for every phase.

**What the review found** (2026-12-07):

* **Strings**: the five the guard shows (`unsavedChangesDialogTitle`, `unsavedChangesDialogMessage`, `unsavedChangesDialogDontSave`, `unsavedChangesDialogSaveAll`, `unsavedChangesSaveFailedMessage`) are in both `.arb` files, `intl_en.arb` and `intl_pt.arb`, and generated; _Save_ and _Cancel_ reuse `mpButtonSave` and `mpButtonCancel`. No guard code hardcodes user text.
* **Stops the user didn't choose**:
  * A failed save, a save that throws, `projectChanged` and `noOpenEditor` show the failure message naming the file. `textHasProblems` shows the existing problem report.
  * A second guarded action while one asks, and a quit while a question is open, are refused without a message: the open question is on screen, and answering it is what the user has to do.
  * The question can't be shown when there is no window (`mpNavigatorKey` has no context): the action is cancelled, with no one to tell. It was silent; it now logs a warning.
  * A quit question that throws keeps Mapiah open and is logged by the window controller's error handler: it can only come from a bug, and staying open loses nothing.
* **Help pages**: tab close and Reload are in the TH2 file edit help (_File tabs_, _Broken files_), project open and close and quitting in the home help, in EN and PT. Reloading the project has no UI entry, so there is nothing to describe. The TH2 file edit help's top bar list still described a _Back_ and a _Close_ button that no longer exist, both "without saving": both entries were removed in EN and PT.
* **CHANGELOG.md**: phase 1 under _Infrastructure maintenance_, phases 2 to 4 under _New features_, and the help fix under _Fixes_.

## 6. Risks

* **Async close handlers.** Tab close and project close are synchronous today; making them wait for a dialog means a tab could be closed by another path while the dialog is open. The guard rechecks the files after the dialog and the caller acts only on files still open.
* **Tests that close dirty tabs.** Existing tests that close a modified tab or switch projects with edits go through the controller methods, which stay unguarded, so they keep passing. Tests that drive the UI close button with edits need the fake prompt.
* **Project text tabs and pending content.** Closing a project text tab with `Don't save` must also drop its pending content in `THProjectController`, so the project's dirty mark goes away; to be checked in phase 2.

## 7. Out of scope

* Counting a file as clean after undoing back to its saved state (needs a saved-position marker in the undo stack).
* Autosave and crash recovery.
* Warning before _Run Therion_ about unsaved files (Therion reads what's on disk). Could reuse the guard later with a "Save before running?" variant.
* Confirming the explicit _Revert_ and _Discard changes_ actions, unless decision 4 says otherwise.

## 8. Decisions

All confirmed on 2026-12-07:

1. **Buttons**: _Save_ / _Don't save_ / _Cancel_, the desktop convention.
2. **Several files**: one dialog per file. Before each, the file's tab is activated, or opened if the file has none, so the user sees the file the question is about (3.2). The dialog also has _Save all_, which saves this file and every remaining one without asking. Files are asked about in the order they appear in the project tree; files not in the project come last.
3. **A failed save**: stops and cancels the action, as _Cancel_ does; files already answered keep their outcome.
4. **Explicit discard actions** (text editor _Revert_, `.th2` text mode _Discard changes_): no confirmation, since the user asked for it.
5. **New file with nothing drawn**: closes without asking.
