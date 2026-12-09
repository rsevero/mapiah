<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Detachable File Tabs Phase 1: Per-Window Tab Model — Implementation Plan

**Date:** 2026-12-09
**Status:** Proposed. Nothing implemented yet.

Phase 1 of [Detachable File Tabs](2026-12-07-detachable-tabs.md). It moves the tab state out of `MPGeneralController` into a per-window model, with exactly one window, so that phase 3A (real windows) only has to add windows and their UI. **Users see no change.** The design is in sections 4.1 to 4.5 of the parent plan; this document turns phase 1 into steps, names the code each step touches, and fixes the details the parent plan left open, including what the [phase 2 results](2026-12-07-detachable-tabs.md#phase-2-results) added.

## Contents

* [1. Starting point](#1-starting-point)
* [2. Decisions for this phase](#2-decisions-for-this-phase)
* [3. Steps](#3-steps)
* [4. Tests](#4-tests)
* [5. What is left for phase 3A](#5-what-is-left-for-phase-3a)
* [6. Files](#6-files)

## 1. Starting point

Checked on `main` at `6befca54`.

**Tab state** is in `MPGeneralController` (`lib/src/controllers/mp_general_controller.dart`): `_openFileOrder` and `_activeTabIndex` (both `@readonly`), and the operations `addFileTab`, `removeFileTab`, `setActiveTab`, `reorderFileTabs`, `closeProjectFileTabs`, `renameFileController`, `reset`, `hasOpenTab`, `isActiveTabLooseFile` and `_clearActiveTabOverlayWindows`. `addFileTab` and `setActiveTab` also call `requestFocus` on the incoming tab's focus node.

**Uses of `openFileOrder`/`activeTabIndex`** outside the controller, in `lib/`:

| File | Uses | What for | Becomes |
|---|---|---|---|
| `pages/th2_file_tabs_page.dart` | 63 | tab bar, tab bodies, save, overflow menu, focus | its window's state |
| `controllers/th_project_tree_ui_controller.dart` | 5 | `_activeTH2SelectionSnapshot` (`:241`), tree reset keeps expanded scraps of open files (`:553`) | `activeWindow`; `allOpenFiles` |
| `widgets/th2_broken_file_body_widget.dart` | 5 | "is this file the active tab" (`:233`) | the file's own window |
| `controllers/th_project_controller.dart` | 3 | `_syncSelectionToActiveTab` (`:1764`), open TH2 files after a project load (`:1862`) | `activeWindow`; `allOpenFiles` |
| `widgets/th_project_tree_widget.dart` | 2 | rows for open files outside the project (`:268`, `:318`) | `allOpenFiles` |
| `controllers/th_project_search_controller.dart` | 1 | open text tabs as search sources (`:317`) | `allOpenFiles` |

25 test files use them, 83 times in all; the most are in `t3943_th2_element_tree_widget_test.dart` (21).

**Callers of the tab operations** (`addFileTab`, `setActiveTab`, `removeFileTab`, `reorderFileTabs`), outside the controller: 16, in `mp_autosave_recovery.dart`, `mp_unsaved_changes_guard.dart`, `th2_file_edit_controller.dart`, `th_project_search_controller.dart`, `th_text_editor_controller.dart`, `th2_file_tabs_page.dart`, `mp_add_file_dialog_widget.dart`, `th2_element_tree_row_widget.dart`, `th_project_search_widget.dart` and `th_project_tree_node_widget.dart`.

**`unsavedFiles`** already scans the file controller registries, not the tabs, so it covers every window as it is; only its ordering of files outside the project reads `_openFileOrder`.

**The tabs page** (`TH2FileTabsPage`, 1435 lines) is the `home` of the only `MaterialApp`. It holds the startup actions (`_runStartupFileActions`, `_skipCommandLineProject`), the telemetry consent and update check, the about dialog, the app bar, the tab bar (`_buildDraggableTab`, `_tabScrollController`), the sidebar, the `IndexedStack` of tab bodies, the overflow menu, the shortcuts (`_withShortcuts`: `CallbackShortcuts` around `Focus(autofocus: true)`) and `_activeTabFocusReaction`, which focuses the active tab after each tab switch. 17 test files pump it.

**Sidebar state** is in `THProjectTreeUIController` (`isSidebarCollapsed`, `sidebarWidth`, `sidebarMode`, `setSidebarCollapsed`, `setSidebarWidth`, `showProjectSearch`, `showTree`). The width is saved in the settings, through `_sidebarWidthPersistTimer`. Outside tests, it is read in the tabs page, `THProjectTreeResizeDividerWidget`, `THProjectTreeWidget` and `THProjectSearchWidget`.

**`mpNavigatorKey`** (`MPLocator`, `:83`) is the `navigatorKey` of the `MaterialApp` (`main.dart:237`) and is read in 16 places:

| Where | Tied to |
|---|---|
| `MPDialogAux.showFilePickerErrorDialog`, `showUnhandledErrorDialog`, `checkForUpdates`, `_showUpdateDialog`, `_showUpdateCheckFailedDialog` (2), `showSnackBar` | the app |
| `MPDialogAux.showXVIParsingErrorsDialog`, `showSVGImportErrorsDialog`, `promptSVGImportSize` (each has a `BuildContext` argument, used when the key has none) | a file |
| `MPImageInsertConfig.getXVIFile`, `THXTherionImageInsertConfig.getXVIFile` (both get a `TH2FileEditController`) | a file |
| `TH2FileEditController._showUserMessage`, `TH2FileEditSplitMergeController._showSnackbar` | a file |
| `MPUnsavedChangesGuard.showSnackBar` | the app |
| `MPUnsavedChangesDialog.prompt` | a file (each question is about one file) |

**Close handling**: `main.dart:42` sets `MPWindowPlacementController.confirmClose` to `MPUnsavedChangesGuard.confirmDiscardAll`. It stays as it is in phase 1; phase 3A moves it to the main window's `WindowController`.

## 2. Decisions for this phase

These fill in what the parent plan left open. None changes its design.

1. **Window IDs**: `int`, from a counter in `MPGeneralController`; the main window is `mpMainWorkspaceWindowID = 0` (`mp_constants.dart`). The main window can't be closed or removed from `windows`.
2. **Focus leaves the controllers.** `addFileTab` and `setActiveTab` stop calling `requestFocus`. The window's widget focuses its active tab instead, from a reaction on its own window's `activeTabIndex` and `openFileOrder`, as `_activeTabFocusReaction` already does. That keeps the model free of UI, so it can be tested without widgets, and puts focus where phase 3A needs it: in the widget of the window being activated (the phase 2 results found keys acting on the wrong window, or one key late on macOS).
3. **Shortcuts are per window.** `_withShortcuts` moves into `MPWorkspaceWindowWidget` and acts on that widget's window, never on `activeWindow`. With one window this changes nothing.
4. **Sidebar state moves to `MPWorkspaceWindowController`** (section 9, decision 4, of the parent plan): `isSidebarCollapsed`, `sidebarWidth` and `sidebarMode`, with their setters. Only the main window loads and saves the width in the settings; a new window starts with the width of the window it came from and doesn't save it. The project search's query, options and results stay in `THProjectSearchController`, shared, as the project tree is.
5. **`TH2FileTabsPage` keeps its name** and becomes the main window's page: the startup actions, the telemetry consent and the update check, around an `MPWorkspaceWindowWidget` for the main window. The 17 tests that pump it keep working.
6. **No compatibility getters at the end.** Step 1 adds `openFileOrder`/`activeTabIndex` getters on `MPGeneralController` that forward to the main window, so the code keeps building; step 2 migrates every caller, tests included, and removes them.
7. **The order of `allOpenFiles`**: the main window's tabs, then each other window's, in the order the windows were created. It is what `unsavedFiles`, the project tree's rows for files outside the project and the project search use.
8. **Navigator keys**: each `MPWorkspaceWindowController` has its own `GlobalKey<NavigatorState>`. File-tied callers use `navigatorKeyForFile(filename)`, which falls back to the active window's key when the file has no tab; app-wide callers use `activeWindow.navigatorKey`. The three `MPDialogAux` methods with a `BuildContext` argument keep using it as the fallback, as today.
9. **The window title stays as today** in phase 1 (the app's name), set through the host. Titles that follow the active file come with phase 3A, since they are a visible change.
10. **`closeWorkspaceWindow` and `detachFileTab` are in the model already**, tested with a fake host. In the app they are unreachable until phase 3A: `MPSingleWindowHost.supportsMultipleWindows` is `false`, and nothing calls them.

## 3. Steps

One commit per step, each building and passing the tests. Step 1 and step 2 are the large ones; they touch the same lines, so they aren't split further.

### Step 1: `MPWorkspaceWindowController` and the window list

New `lib/src/controllers/mp_workspace_window_controller.dart`, a MobX store:

```dart
class MPWorkspaceWindowController = MPWorkspaceWindowControllerBase
    with _$MPWorkspaceWindowController;

abstract class MPWorkspaceWindowControllerBase with Store {
  MPWorkspaceWindowControllerBase({required this.windowID});

  final int windowID;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  @readonly
  ObservableList<String> _openFileOrder = ObservableList<String>();

  @readonly
  int _activeTabIndex = 0;

  /// The active tab's file, or `null` when the window has no tab.
  @computed
  String? get activeFilename => ...;

  bool get isMainWindow => windowID == mpMainWorkspaceWindowID;
}
```

The tab list operations move here as package-private `@action`s that only change this window's list (insert, remove, reorder, set active, rename); the rules that span windows and file controllers stay in `MPGeneralController`.

In `MPGeneralController`:

* `ObservableList<MPWorkspaceWindowController> _windows`, created with the main window; `mainWindow`; `@readonly MPWorkspaceWindowController _activeWindow`; `setActiveWindow(window)`.
* `MPWorkspaceWindowController? windowForFile(String filename)`: the window whose tabs hold the file, or `null`.
* `@computed List<String> allOpenFiles` (decision 7). `hasOpenTab` uses it.
* `addFileTab(String filename, {MPWorkspaceWindowController? window})`: if `windowForFile` finds the file, it activates that tab and sets that window active; otherwise it opens the file in `window ?? activeWindow`.
* `removeFileTab`, `setActiveTab` (gets an optional `window`, default `activeWindow`), `reorderFileTabs` (likewise), `renameFileController`, `closeProjectFileTabs`, `isActiveTabLooseFile`, `_clearActiveTabOverlayWindows` (per window) and `_syncProjectTreeSelectionToActiveTab` (only for the active window's active tab) act through `windowForFile` or the given window.
* `moveFileTab({required String filename, required MPWorkspaceWindowController targetWindow, int? targetIndex})`: clears the file's overlay windows, removes it from its window and inserts it in the target, active there. The file's controller isn't touched, so its undo history, selection, zoom and edit mode stay.
* `reset()` keeps only an empty main window, active.
* `openFileOrder` and `activeTabIndex` forward to `mainWindow`, for step 2 to remove.
* No `requestFocus` (decision 2): the tabs page's `_activeTabFocusReaction` already focuses the active tab after a switch. It now also reacts when the active tab's filename changes, which covers the case `addFileTab` handled by calling `requestFocus` itself (the file already active, so the index doesn't change).

New constant `mpMainWorkspaceWindowID` in `mp_constants.dart`. Run `dart run build_runner build --delete-conflicting-outputs` and commit the `.g.dart` files.

### Step 2: migrate the callers

Each use in the table of section 1 moves to what its last column says. The tabs page still reads the main window in this step (`mpGeneralController.mainWindow`); step 3 passes it the window instead. The 25 test files reach the tab list through `mainWindow` (or `activeWindow`, where the test is about the active window). Then the forwarding getters go.

`TH2BrokenFileBodyWidget._isActiveTab` becomes `windowForFile(controller.filename)?.activeFilename == controller.filename`.

### Step 3: sidebar state per window

`isSidebarCollapsed`, `sidebarWidth`, `sidebarMode` and their setters move from `THProjectTreeUIController` to `MPWorkspaceWindowController` (decision 4), with the persist timer for the main window. `showProjectSearch()` and `showTree()` take the window; the shortcut and the tree widget pass their own. `THProjectTreeResizeDividerWidget`, `THProjectTreeWidget` and `THProjectSearchWidget` get the window from step 4's `MPWorkspaceWindowScope` (in this step they use `mainWindow`). The 20 test files that read the sidebar state move with it.

### Step 4: split the tabs page

* New `lib/src/widgets/mp_workspace_window_widget.dart`: `MPWorkspaceWindowWidget({required MPWorkspaceWindowController window})` takes the app bar, tab bar, sidebar, tab bodies, overflow menu, `_withShortcuts`, `_closeOverlayWindowsOnClickOutsideDrawingArea` and the focus reaction from `TH2FileTabsPage`, reading `window` everywhere. It wraps its subtree in `MPWorkspaceWindowScope`, an `InheritedWidget` that lets the widgets below find their window (`MPWorkspaceWindowScope.of(context)`).
* `TH2FileTabsPage` keeps `initState`'s startup work (`_runStartupFileActions`, `_skipCommandLineProject`, telemetry consent, `checkForUpdates`) and builds `MPWorkspaceWindowWidget(window: mainWindow)` (decision 5).
* The about dialog moves to `MPDialogAux.showAboutDialog(context)`, since every window's overflow menu offers it.

### Step 5: the window host and the navigator keys

* New `lib/src/controllers/mp_window_host.dart` with `MPWindowHost` (section 4.3 of the parent plan) and `MPSingleWindowHost`: `supportsMultipleWindows` is `false`, `openWindow` and `destroy` throw `UnsupportedError`, `activate` does nothing, `setTitle` calls `mpSetWindowTitleIfAvailable`. `MPLocator` gets `mpWindowHost`, settable for tests; the tabs page's title call goes through it.
* `MPGeneralController.detachFileTab(filename)` creates a window, moves the tab into it and calls `mpWindowHost.openWindow`; `closeWorkspaceWindow(window)` closes the window's tabs, each through `MPUnsavedChangesGuard.closeFileTab`, as the tab close button does, stops at the first _Cancel_ with the window and its remaining tabs kept, and otherwise removes the window and calls `mpWindowHost.destroy`. Both return early, doing nothing, when `supportsMultipleWindows` is `false` (decision 10).
* `navigatorKeyForFile(String filename)` (decision 8). `mpNavigatorKey` goes: `main.dart` gives the `MaterialApp` `mainWindow.navigatorKey`, and each of the 16 uses in section 1 moves to `navigatorKeyForFile` (file-tied) or `activeWindow.navigatorKey` (app-wide). The 4 tests that use `mpNavigatorKey` follow.

## 4. Tests

Test first, per step. New files, numbered from `t4054`:

* **`t4054_mp_workspace_window_controller_test.dart`** (step 1): a new window has no tab; inserting, removing and reordering tabs keep `activeTabIndex` on the same file; `activeFilename` follows; removing the active last tab activates the one before it.
* **`t4055_mp_general_controller_windows_test.dart`** (step 1), with a second window created directly in the model:
  * `addFileTab` opens in the active window, or in the given one;
  * `addFileTab` of a file open in another window activates that tab and that window, and opens nothing;
  * `windowForFile`, `allOpenFiles` (decision 7) and `hasOpenTab` across windows;
  * `moveFileTab`: the file leaves the source and is active in the target, at `targetIndex` or the end; the source's active tab moves to a neighbor; the same `TH2FileEditController` instance, with its undo stack, selection and zoom; its overlay windows closed;
  * `removeFileTab`, `renameFileController` and `closeProjectFileTabs` find the file in either window;
  * `unsavedFiles` lists files from both windows, project files first, then the main window's other tabs, then the second window's;
  * `reset()` leaves one empty main window, active.
* **`t4056_mp_workspace_window_sidebar_test.dart`** (step 3): each window collapses, resizes and switches sidebar mode on its own; only the main window's width is saved; a new window starts with its source window's width.
* **`t4057_mp_workspace_window_widget_test.dart`** (step 4): with two model windows, a widget for the second shows only its tabs; its shortcuts (Ctrl+S, Ctrl+Z on a TH2 tab) act on its own active tab, not the main window's; switching tabs focuses the incoming tab's focus node.
* **`t4058_mp_window_host_test.dart`** (step 5), with a fake host that records calls:
  * `detachFileTab` creates a window, moves the tab into it and calls `openWindow`; with `MPSingleWindowHost` it does nothing;
  * `closeWorkspaceWindow` closes all tabs of a window with no unsaved file and calls `destroy`;
  * with an unsaved file, _Discard_ closes it and goes on, _Cancel_ keeps the window and its remaining tabs and doesn't call `destroy`;
  * the main window can't be closed this way;
  * moving a tab back to the main window with `moveFileTab` (what _Move to main window_ will call);
  * `navigatorKeyForFile` gives the key of the file's window, and the active window's for a file without a tab.

The existing tests keep passing, changed only in how they reach the tab list, the sidebar state and the navigator key.

## 5. What is left for phase 3A

Phase 1 ends with one window and nothing visible changed. Phase 3A then adds, on top of this model (parent plan, phase 3A):

* `MPFlutterWindowHost`, the `mapiahMultiWindow` build flag, `runWidget` and the runner changes;
* `activeWindow` following `WindowController.isActivated`, with each window's widget focusing its active tab when its window is activated (decision 2);
* close interception, title, size and maximized state on the main window's `WindowController`, instead of `window_manager`;
* the tab context menu, drag out to detach, and titles that follow the active file.

## 6. Files

* New: `lib/src/controllers/mp_workspace_window_controller.dart` (and its `.g.dart`), `lib/src/controllers/mp_window_host.dart`, `lib/src/widgets/mp_workspace_window_widget.dart`, the 5 test files above.
* Changed:
  * `lib/main.dart`, `lib/src/auxiliary/mp_locator.dart`, `lib/src/auxiliary/mp_dialog_aux.dart`, `lib/src/constants/mp_constants.dart`;
  * `lib/src/controllers/mp_general_controller.dart` (and its `.g.dart`), `th_project_controller.dart`, `th_project_tree_ui_controller.dart` (and its `.g.dart`), `th_project_search_controller.dart`, `th2_file_edit_controller.dart`, `th2_file_edit_split_merge_controller.dart`, `mp_unsaved_changes_guard.dart`;
  * `lib/src/elements/mp_image_insert_config.dart`, `th_xtherion_image_insert_config.dart`;
  * `lib/src/pages/th2_file_tabs_page.dart`;
  * `lib/src/widgets/th2_broken_file_body_widget.dart`, `th_project_tree_widget.dart`, `th_project_tree_resize_divider_widget.dart`, `th_project_search_widget.dart`, `mp_unsaved_changes_dialog.dart`;
  * the existing tests named in section 1 and step 3.
* `CHANGELOG.md`, under _Infrastructure maintenance_: no user-visible change.
