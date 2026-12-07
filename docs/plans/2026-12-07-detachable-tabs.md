<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Detachable File Tabs (Multiple Windows)

**Date:** 2026-12-07
**Status:** Proposed. Nothing implemented yet. All decisions in [section 9](#9-decisions) confirmed on 2026-12-07. Phase 1 can start now, on stable. Phase 2 is prototyped on Flutter's master channel in a branch that is never released, and merged once Flutter's multi-window API reaches the stable channel (see [section 3](#3-the-blocker-flutters-multi-window-api) and [section 5](#5-phases)).

## 1. Goal

A file tab can be dragged out of its window to become a new window of its own, so the user can place two or more files side by side, for example on two monitors. Each window has its own tab bar and can hold several tabs. Tabs can be moved between windows, and back.

Everything stays one Mapiah session: one open project, one project tree model, one clipboard, one settings store and one Therion run state, shared by all windows. A file is open in **at most one window at a time**: moving a tab moves its file, with its undo history, selection, zoom and edit mode intact, because the same `TH2FileEditController` or `THTextEditorController` keeps being used.

## 2. Where Mapiah is today

There is exactly one window and the tab state is global:

* `MPGeneralController` (`lib/src/controllers/mp_general_controller.dart`) holds `_openFileOrder` (the tab list) and `_activeTabIndex`, next to the registries of file controllers (`_t2hFileEditControllers`, `_textEditorControllers`). `addFileTab`, `removeFileTab`, `setActiveTab` and `reorderFileTabs` all act on that single list.
* `TH2FileTabsPage` (`lib/src/pages/th2_file_tabs_page.dart`) is the `home` of the only `MaterialApp`. It builds the app bar, the tab bar (`_buildDraggableTab`: a `Draggable<String>` wrapped in a `DragTarget<String>`, used only to reorder), the project tree sidebar and an `IndexedStack` of tab bodies. It also owns the keyboard shortcuts (`_withShortcuts`) and acts on "the active tab".
* About 176 references to `openFileOrder`/`activeTabIndex` in `lib/` and `test/`, in `MPGeneralController`, `THProjectController` (`:1729`, `:1799`), `THProjectTreeUIController`, `THProjectSearchController`, `THProjectTreeWidget`, `TH2ElementTreeRowWidget`, `TH2BrokenFileBodyWidget` and the tabs page.
* `MPLocator.mpNavigatorKey` is a single global `GlobalKey<NavigatorState>`, used in 16 places (`MPDialogAux`, `TH2FileEditController`, `TH2FileEditSplitMergeController`, the image insert configs) to show dialogs without a `BuildContext`.
* `TH2FileEditOverlayWindowController` inserts its overlay windows with `Overlay.of(context, rootOverlay: true)`: the root overlay of the one window.
* `MPWindowPlacementController` and `MPWindowManagerPlatform` (`window_manager` package) restore and save the placement of the one native window and intercept its close button to ask about unsaved files (`setCloseHandler`). The window title is set by `mpSetWindowTitleIfAvailable`.

## 3. The blocker: Flutter's multi-window API

The right foundation is Flutter's own multi-window support (flutter/flutter#30701): several native windows rendered by **one engine and one Dart isolate**, each window a `FlutterView` with its own widget subtree. All MobX controllers stay shared objects, so moving a tab is just moving a filename from one list to another.

It already exists in the SDK Mapiah uses (Flutter 3.50.2, stable), in `packages/flutter/lib/src/widgets/_window.dart`: `WindowController` (regular top-level window: `setTitle`, `setSize`, `activate`, `setMaximized`, `destroy`, a delegate with `onWindowCloseRequested`), the `Window` widget that renders a controller's view, and `runWidget` to start an app without assuming a single implicit view. Linux (GTK), macOS and Windows backends are all there. But:

* every API is `@internal` and throws `UnsupportedError` unless the `windowing` feature flag is on;
* the flag (`enable-windowing`) is **available only on the master channel**;
* the file header says not to use it in production, with breaking changes possible even in patch releases.

Mapiah ships from stable, so nothing that depends on this API is released until it is public on stable. Phase 1 is useful on its own and makes the later phases small.

### 3.1 How the master channel is used

Flutter is published in channels: **master** (every merged change, no release testing), **beta** (a monthly snapshot of master) and **stable** (a tested beta, about every three months). Mapiah's local SDK, CI (`.github/workflows/macos-tests.yml` and `windows-tests.yml`, pinned to stable 3.50.2) and release builds all use stable, and they stay on it.

Phase 2 is built and tried early on master, in a separate experimental branch:

* The branch, `feat_detachable_tabs_master_prototype`, starts from `main` after phase 1 is merged, in its own worktree.
* It is built with a separate Flutter SDK checkout on master, with `flutter config --enable-windowing` (or `FLUTTER_WINDOWING=true`), so the stable SDK used by every other worktree is untouched. This plan's status line records the master SDK revision the prototype was last tried with.
* It is **never merged into `main` and never released** while the API is master-only. Its purpose is to find out early whether the API covers what Mapiah needs (keyboard focus, dialogs and overlays in the right window, `window_manager` and the file picker with several windows, behavior on X11, Wayland, Windows and macOS), and to feed what is learned back into this plan and into phase 1's model if needed.
* It is rebased on `main` from time to time, and on newer master revisions when the API changes.
* When the API is public on stable and Mapiah moves to that stable release, the branch is cleaned up (feature flag checks removed, experimental imports replaced by the public ones), reviewed and merged as the real phase 2.

### 3.2 Alternatives considered and rejected

* **`desktop_multi_window` and similar plugins**: each window is a separate Flutter engine with its **own isolate**. Controllers can't be shared; the project, clipboard, settings, undo history and Therion state would have to be synchronized through message channels, and moving a tab would mean serializing a whole `TH2FileEditController`. Far more work than the feature itself, and it would be thrown away once the official API arrives.
* **Launching a second Mapiah process** (`mapiah --th2 file`) and closing the tab here: cheap, but the file loses its undo history, the two processes each have their own project tree, settings writes race, and nothing stops both processes from editing the same file. It gives "two Mapiah windows", not "a detached tab". Not recommended even as a stopgap.

## 4. Design

### 4.1 Windows as a model: `MPWorkspaceWindowController`

A new MobX controller, one per window, holds what is per-window today in `MPGeneralController`:

* `windowID` (an `int`; the main window is `mpMainWorkspaceWindowID`);
* `openFileOrder` (`ObservableList<String>`) and `activeTabIndex`;
* the window's own UI state that shouldn't be shared: sidebar collapsed/width and sidebar mode (project tree or project search), the tab scroll position.

`MPGeneralController` keeps everything per-file and per-session:

* the file controller registries (unchanged: a file has one controller no matter which window shows it);
* `ObservableList<MPWorkspaceWindowController> windows`, and `activeWindow` (the one that last had focus);
* `windowForFile(String filename)`, so the invariant "a file is in at most one window" is checked in one place;
* the operations, all `@action`:
  * `addFileTab(filename, {MPWorkspaceWindowController? window})`: if the file is already open in some window, activate that tab and focus that window (the same rule as today's "already open: just switch"); otherwise open it in `window ?? activeWindow`;
  * `removeFileTab(filename)`: finds its window;
  * `moveFileTab({filename, targetWindow, int? targetIndex})`: removes from the source window, inserts into the target, makes it active there, clears the outgoing tab's overlay windows;
  * `detachFileTab(filename)`: creates a new `MPWorkspaceWindowController`, moves the tab into it and asks the window host (4.3) to open a native window for it;
  * `closeWorkspaceWindow(window)`: see 4.5.

The current getters `openFileOrder` and `activeTabIndex` become `activeWindow.openFileOrder` / `activeWindow.activeTabIndex` during the transition, then their callers are migrated to say which window they mean. "All open tabs" users (the project tree marking open files at `THProjectTreeWidget:197`, `THProjectController:1799`, save-all, the unsaved check on exit) iterate over every window through a new `allOpenFiles` getter.

The project tree is shared, so `_syncProjectTreeSelectionToActiveTab` follows the **active window's** active tab: switching windows reselects the tree on that window's file.

### 4.2 The window UI: `MPWorkspaceWindowWidget`

`TH2FileTabsPage` is split:

* **`MPWorkspaceWindowWidget(window: MPWorkspaceWindowController)`**: app bar, tab bar, sidebar, `IndexedStack` of tab bodies and shortcuts, all reading from its own `window` instead of the global tab state. Every window, the main one included, is one of these.
* **The startup part** (`_runStartupFileActions`: command-line files, `--thconfig`, opening the project) stays with the main window only.

Each window gets its own `Navigator` (and therefore its own `Overlay`), because dialogs, the settings page, the properties page and the overlay windows must appear in the window where the user is working.

### 4.3 The window host: `MPWindowHost`

A thin interface between the model and the native windows, so the model is testable and the experimental API is touched in one file:

```dart
abstract interface class MPWindowHost {
  bool get supportsMultipleWindows;
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size});
  void setTitle(MPWorkspaceWindowController window, String title);
  void activate(MPWorkspaceWindowController window);
  void destroy(MPWorkspaceWindowController window);
}
```

* `MPSingleWindowHost` (phase 1, and the fallback whenever multi-window isn't available): `supportsMultipleWindows == false`; the detach actions are hidden.
* `MPFlutterWindowHost` (phase 2): one `WindowController` per workspace window, rendered by a root `ViewCollection` of `Window` widgets started with `runWidget`. Its delegate's `onWindowCloseRequested` calls `closeWorkspaceWindow`.
* A fake host in tests, recording calls.

`MPLocator` gets the host. `main.dart` picks `MPFlutterWindowHost` when the API is usable, else `MPSingleWindowHost`.

### 4.4 Context-free dialogs and overlays

The global `mpNavigatorKey` becomes "the navigator of the window that owns this file": each `MPWorkspaceWindowController` owns a `GlobalKey<NavigatorState>`, and `MPGeneralController.navigatorKeyForFile(filename)` returns its window's key (the active window's for dialogs not tied to a file). The 16 callers are migrated one by one; `TH2FileEditController` and its sub-controllers ask through their own filename. Overlay windows already take a `BuildContext` from the drawing area, so `rootOverlay: true` will find the right window's overlay once each window has its own `Navigator`; this needs a test, not a redesign. When a tab moves, its overlay windows are closed first (as on a tab switch today), so no `OverlayEntry` is left in the old window.

### 4.5 Window lifecycle

* **Closing a secondary window** with tabs closes its tabs, exactly as if the user closed each one: files with unsaved changes get the usual save/discard/cancel prompt, and _Cancel_ on any of them keeps the window open. To keep a file open, the user first brings its tab back to the main window (see 4.6).
* **Closing the last tab of a secondary window** closes that window. The main window stays open with no tabs, as today.
* **Closing the main window** quits Mapiah: the existing close handler runs, but its unsaved check now covers the files of **every** window, then all windows are destroyed.
* **Placement**: `MPWindowPlacementController` keeps restoring and saving the main window only. A new window opens at the dragged tab's drop point where the platform allows it (Windows, macOS, X11), with a default size taken from the source window; on Wayland the compositor places it. Secondary windows and their tabs are not restored at the next start (see [section 9](#9-decisions)).
* **Title**: each window's title is "<active file name> — Mapiah"; today's fixed app title stays on the main window when it has no tab.

### 4.6 User interaction

* **Drag out to detach**: dragging a tab and releasing it outside its window's bounds detaches it into a new window at the release point. The current `Draggable` reports the drop position in `onDragEnd`/`onDraggableCanceled`; a drop outside the view's rectangle triggers `detachFileTab`. A drop on the same tab bar keeps reordering as today.
* **Tab context menu** (right click on a tab, new): _Move to new window_, and _Move to window ▸_ listing the other windows by their title. This works everywhere, Wayland included, and is the keyboard- and accessibility-friendly path.
* **Bringing a tab back**: in a secondary window, the tab context menu starts with _Move to main window_, the quick way back before closing that window. _Move to window ▸_ lists the main window too.
* **Drag between windows** (drop a tab on another window's tab bar): Flutter's drag and drop doesn't cross views, and on Wayland global pointer positions aren't available to apps. Deferred to after the first release of the feature; the menu covers it.
* **Shortcut**: none for now (see [section 9](#9-decisions)).
* Global actions in the app bar of any window (open project, run Therion, settings, help, about) act on the shared session as today. _Save_, _Save as_ and the edit-mode toggle act on that window's active tab.

## 5. Phases

### Phase 1: per-window tab model, single window (can start now)

No visible change. Behind it, Mapiah gets ready for many windows:

1. Add `MPWorkspaceWindowController` and move `openFileOrder`, `activeTabIndex` and the per-window sidebar state into it. `MPGeneralController` gets `windows` (with one element), `activeWindow`, `windowForFile`, `allOpenFiles`, `moveFileTab`.
2. Migrate every user of `openFileOrder`/`activeTabIndex` to a specific window or to `allOpenFiles`; remove the old getters.
3. Split `TH2FileTabsPage` into `MPWorkspaceWindowWidget` plus the startup part.
4. Add `MPWindowHost` and `MPSingleWindowHost`; replace `mpNavigatorKey` with per-window navigator keys and `navigatorKeyForFile`.
5. Run `dart run build_runner build --delete-conflicting-outputs` after the MobX changes and commit the `.g.dart` files.

Tests (test first, per fix and per behavior):

* `MPWorkspaceWindowController`/`MPGeneralController` unit tests: open, close, reorder, `moveFileTab` between two model windows (the controller survives, undo history intact, active tab updated on both sides, overlay windows cleared), "already open elsewhere: activate that window", closing a window closes its tabs (an unsaved file prompts, and _Cancel_ keeps the window and its tabs), _Move to main window_, `allOpenFiles` and the unsaved check across windows.
* The existing tab and project tree tests keep passing after the migration, unchanged except for how they reach the tab list.

### Phase 2: real windows (prototyped on master, merged once the API is on stable)

Built in the master prototype branch (see [section 3.1](#31-how-the-master-channel-is-used)):

1. `MPFlutterWindowHost` on `WindowController`/`Window`; `main.dart` switches from `runApp` to `runWidget` with a `ViewCollection` of the windows. Check that `window_manager` (placement, close interception of the main window) still works with the main view under `runWidget`, or move those features to `WindowController` where it covers them.
2. Tab context menu: _Move to new window_, _Move to main window_ (secondary windows only), _Move to window ▸_.
3. Drag out to detach.
4. Window titles and activation (`activate` when `addFileTab` finds the file in another window).

Tests: widget tests with the fake host (detach creates a window and moves the tab; _Move to main window_ moves it back; closing a window closes its tabs), and a manual checklist on Linux X11, Linux Wayland, Windows and macOS: drag out, move back, close a secondary window, quit with unsaved files in a secondary window, dialogs and overlay windows appearing in the right window, keyboard focus and shortcuts in each window, copy in one window and paste in another.

### Phase 3: polish

* Drag a tab onto another window's tab bar, where the platform reports global positions (not Wayland).
* macOS: the app menu and window menu list every window.

### Phase 4: documentation and localization

* New strings (_Move to new window_, _Move to main window_, _Move to window_, …) in all `.arb` files, then `flutter gen-l10n`.
* Help pages (EN and PT) on detaching tabs and how closing windows behaves; keyboard shortcuts page if a shortcut is added.
* `CHANGELOG.md` entries: phase 1 under _Infrastructure maintenance_, phase 2 under _New features_ (a MINOR release).

## 6. Risks

* **The API changes before it is stable.** Contained by `MPWindowHost`: only `MPFlutterWindowHost` and `main.dart` touch it.
* **Plugins that assume one view.** `window_manager`, `screen_retriever`, `window_size` and `file_picker` talk to "the" native window. File pickers opened from a secondary window may be parented to the main one; to be checked in phase 2.
* **Focus.** Today `setActiveTab` and `addFileTab` call `requestFocus` on the incoming tab's focus node. With several windows, the focus node must belong to the window being activated, and `activeWindow` must follow native window focus.
* **Performance.** Each extra window is one more view to raster; two canvases with large scraps and images redraw independently. `triggerAllOpenTH2FilesRedraw` will redraw files in every window, which is correct.

## 7. Out of scope

* The same file open in two windows at once (two views of one file): that needs per-view zoom, selection and state machine, and is a separate feature.
* Splitting one window into panes side by side. It would reuse phase 1 (a pane is like a window without a native window) and could be planned later as an alternative for platforms or channels where multi-window isn't available.
* Detaching the project tree or the Therion output into their own windows.
* Restoring windows and tabs at the next start ("restore last session"), for the main window or secondary ones.

## 8. Files likely to change

* `lib/main.dart`
* `lib/src/auxiliary/mp_locator.dart`, `lib/src/auxiliary/mp_dialog_aux.dart`, `lib/src/auxiliary/mp_window_title.dart`
* `lib/src/controllers/mp_general_controller.dart` and new `lib/src/controllers/mp_workspace_window_controller.dart`
* new `lib/src/controllers/mp_window_host.dart` (interface and single-window host), later `mp_flutter_window_host.dart`
* `lib/src/controllers/mp_window_placement_controller.dart`
* `lib/src/controllers/th_project_controller.dart`, `th_project_tree_ui_controller.dart`, `th_project_search_controller.dart`
* `lib/src/controllers/th2_file_edit_controller.dart`, `th2_file_edit_split_merge_controller.dart`, `th2_file_edit_overlay_window_controller.dart`
* `lib/src/elements/mp_image_insert_config.dart`, `th_xtherion_image_insert_config.dart`
* `lib/src/pages/th2_file_tabs_page.dart` (split) and new `lib/src/widgets/mp_workspace_window_widget.dart`
* `lib/src/widgets/th_project_tree_widget.dart`, `th2_element_tree_row_widget.dart`, `th2_broken_file_body_widget.dart`, `mp_file_tab_widget.dart`
* `lib/l10n/*.arb`, `assets/help/*`, `CHANGELOG.md`

## 9. Decisions

All confirmed on 2026-12-07:

1. **Closing a secondary window that has tabs** (confirmed 2026-12-07): closes them, prompting for unsaved files. _Move to main window_ in the tab context menu brings a tab back first.
2. **Restoring secondary windows at the next start**: no. Mapiah doesn't restore the main window's tabs either; a general "restore last session" would be a separate feature.
3. **Keyboard shortcut for _Move to new window_**: none for now; dragging and the tab context menu cover it.
4. **Sidebar per window** (confirmed 2026-12-07): every window has its own sidebar, collapsible and resizable on its own, showing the shared project tree or project search.
5. **Master channel**: phase 1 on stable, merged normally. Phase 2 prototyped on master in a branch that is never released, merged once the API is on stable ([section 3.1](#31-how-the-master-channel-is-used)).
