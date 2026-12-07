<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Detachable File Tabs (Multiple Windows)

**Date:** 2026-12-07
**Status:** Proposed. Nothing implemented yet. All decisions in [section 9](#9-decisions) confirmed on 2026-12-07. Phase 1 can start now. Phase 2 is a short test of Flutter's experimental multi-window code on stable Flutter; its result decides between real windows in a separate experimental build of Mapiah, released next to the regular one on every platform (phase 3A), and split panes in one window (phase 3B). See [section 3](#3-how-to-get-multiple-windows-on-stable-flutter) and [section 5](#5-phases).

## 1. Goal

A file tab can be dragged out of its window to become a new window of its own, so the user can place two or more files side by side, for example on two monitors. Each window has its own tab bar and can hold several tabs. Tabs can be moved between windows, and back.

Everything stays one Mapiah session: one open project, one project tree model, one clipboard, one settings store and one Therion run state, shared by all windows. A file is open in **at most one window at a time**: moving a tab moves its file, with its undo history, selection, zoom and edit mode intact, because the same `TH2FileEditController` or `THTextEditorController` keeps being used.

If real windows turn out not to be workable yet, the same model gives **split panes**: one window divided into side-by-side panes, each with its own tab bar, with the same behavior otherwise.

## 2. Where Mapiah is today

There is exactly one window and the tab state is global:

* `MPGeneralController` (`lib/src/controllers/mp_general_controller.dart`) holds `_openFileOrder` (the tab list) and `_activeTabIndex`, next to the registries of file controllers (`_t2hFileEditControllers`, `_textEditorControllers`). `addFileTab`, `removeFileTab`, `setActiveTab` and `reorderFileTabs` all act on that single list.
* `TH2FileTabsPage` (`lib/src/pages/th2_file_tabs_page.dart`) is the `home` of the only `MaterialApp`. It builds the app bar, the tab bar (`_buildDraggableTab`: a `Draggable<String>` wrapped in a `DragTarget<String>`, used only to reorder), the project tree sidebar and an `IndexedStack` of tab bodies. It also owns the keyboard shortcuts (`_withShortcuts`) and acts on "the active tab".
* About 176 references to `openFileOrder`/`activeTabIndex` in `lib/` and `test/`, in `MPGeneralController`, `THProjectController` (`:1729`, `:1799`), `THProjectTreeUIController`, `THProjectSearchController`, `THProjectTreeWidget`, `TH2ElementTreeRowWidget`, `TH2BrokenFileBodyWidget` and the tabs page.
* `MPLocator.mpNavigatorKey` is a single global `GlobalKey<NavigatorState>`, used in 16 places (`MPDialogAux`, `TH2FileEditController`, `TH2FileEditSplitMergeController`, the image insert configs) to show dialogs without a `BuildContext`.
* `TH2FileEditOverlayWindowController` inserts its overlay windows with `Overlay.of(context, rootOverlay: true)`: the root overlay of the one window.
* `MPWindowPlacementController` and `MPWindowManagerPlatform` (`window_manager` package) restore and save the placement of the one native window and intercept its close button to ask about unsaved files (`setCloseHandler`). The window title is set by `mpSetWindowTitleIfAvailable`.

## 3. How to get multiple windows on stable Flutter

### 3.1 Flutter's multi-window code

The right foundation is Flutter's own multi-window support (flutter/flutter#30701): several native windows rendered by **one engine and one Dart isolate**, each window a `FlutterView` with its own widget subtree. All MobX controllers stay shared objects, so moving a tab is just moving a filename from one list to another.

It already exists in the SDK Mapiah uses (Flutter 3.50.2, stable), in `packages/flutter/lib/src/widgets/_window.dart`: `WindowController` (regular top-level window: `setTitle`, `setSize`, `activate`, `setMaximized`, `destroy`, a delegate with `onWindowCloseRequested`), the `WindowManager`/`WindowEntry` widgets that render a list of windows, and `runWidget` to start an app without assuming a single implicit view. The backends are `_window_linux.dart` (GTK, through FFI), `_window_win32.dart` and `_window_macos.dart`. The SDK has a complete sample app, `examples/multiple_windows`.

Officially it is off limits: every API is `@internal`, throws `UnsupportedError` unless the `windowing` feature is enabled, the tool enables that feature only on the master channel (`flutter config --enable-windowing`), and the file header warns of breaking changes even in patch releases.

### 3.2 Turning it on in a stable build

The master-only part is just the switch:

* The check is `isWindowingEnabled` in `packages/flutter/lib/src/foundation/_features.dart`, a plain mutable top-level variable (`bool isWindowingEnabled = debugEnabledFeatureFlags.contains('windowing');`), not a constant. Mapiah can set it to `true` at startup, before creating any window, by importing that file (with `// ignore: implementation_imports` and `invalid_use_of_internal_member`, as `examples/multiple_windows` does).
* The official route, `--dart-define=FLUTTER_ENABLED_FEATURE_FLAGS=windowing`, is refused by `flutter_tools` on stable (`flutter_command.dart`: "used by the framework and cannot be set"), so the variable is the way in.
* The native side is already in the stable engine. On Linux, all six engine functions `_window_linux.dart` calls (`fl_view_get_id`, `fl_view_monitor_new`, `fl_view_new_for_engine`, `fl_view_new_sized_to_content`, `fl_view_set_background_color`, `fl_window_monitor_new`) are exported by the 3.50.2 `libflutter_linux_gtk.so`. On Windows, all 16 `InternalFlutterWindows_WindowManager_*` functions `_window_win32.dart` calls are exported by `flutter_windows.dll` (`windows-x64-release/windows-x64-flutter.zip`). On macOS, all 22 `InternalFlutter_Window*` functions `_window_macos.dart` calls are exported by the `FlutterMacOS` framework (`darwin-x64/FlutterMacOS.framework.zip`), in both its x86_64 and arm64 slices. All checked on 2026-12-07 against engine revision `243fd893673d44defeb76ee3f6d310a5f386b419`, the one Flutter 3.50.2 uses. In the engine source of that revision, these functions are built unconditionally (`shell/platform/windows/window_manager.cc`, `shell/platform/darwin/macos/framework/Source/FlutterWindowController.mm`) and nothing on the native side checks a windowing flag. Whether they work as Mapiah needs is what the phase 2 test finds out.

This gives real windows, in one session, built with stable Flutter. The costs, and how they are contained:

* **Unsupported API, may change with any Flutter upgrade.** Mapiah pins its Flutter version (local SDK and `.github/workflows/*-tests.yml` at 3.50.2), so a change can only appear when Mapiah upgrades Flutter, never in users' hands. Only `MPFlutterWindowHost` (4.3) and `main.dart` touch the API. A Flutter upgrade gets a checklist item (4.7).
* **Experimental code may have bugs** in focus, dialogs or plugins with several windows. It goes only into a **separate experimental build**, "Mapiah Multiwindow", chosen at compile time and released next to the regular build on every platform (4.7). The regular build doesn't contain the windowing code at all, so it is exactly as safe as today.
* When the API becomes public on stable, the import of `_features.dart` and the ignores go away, and multi-window moves into the regular build, ending the separate one.

### 3.3 The fallback: split panes

If phase 2 shows the experimental code isn't usable, the same model is shown as **panes** inside the one window: the main window's work area is divided into side-by-side panes, each with its own tab bar and tab bodies, separated by draggable dividers. This uses only supported Flutter features and works on every platform. Its limit is that it is one OS window, so using two monitors means stretching the window across both. If real windows work on some platforms and not others, panes can be used where they don't.

### 3.4 Alternatives considered and rejected

* **`desktop_multi_window` and similar plugins**: each window is a separate Flutter engine with its **own isolate**. Controllers can't be shared; the project, clipboard, settings, undo history and Therion state would have to be synchronized through message channels, and moving a tab would mean serializing a whole `TH2FileEditController`. Far more work than the feature itself.
* **Launching a second Mapiah process** (`mapiah --th2 file`) and closing the tab here: the file loses its undo history, the two processes each have their own project tree and clipboard, settings writes race, and nothing stops both processes from editing the same file. It gives "two Mapiah windows", not "a detached tab".
* **Releasing builds made with Flutter master**: every Flutter update could break the build, releases would be harder to rebuild exactly, and CI and packaging would all have to move off stable, for no gain over 3.2.

## 4. Design

### 4.1 Workspaces as a model: `MPWorkspaceWindowController`

A new MobX controller, one per window (or per pane, in the fallback), holds what is per-window today in `MPGeneralController`:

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
  * `detachFileTab(filename)`: creates a new `MPWorkspaceWindowController`, moves the tab into it and asks the window host (4.3) to show it;
  * `closeWorkspaceWindow(window)`: see 4.5.

The current getters `openFileOrder` and `activeTabIndex` become `activeWindow.openFileOrder` / `activeWindow.activeTabIndex` during the transition, then their callers are migrated to say which window they mean. "All open tabs" users (the project tree marking open files at `THProjectTreeWidget:197`, `THProjectController:1799`, save-all, the unsaved check on exit) iterate over every window through a new `allOpenFiles` getter.

The project tree is shared, so `_syncProjectTreeSelectionToActiveTab` follows the **active window's** active tab: switching windows reselects the tree on that window's file.

### 4.2 The window UI: `MPWorkspaceWindowWidget`

`TH2FileTabsPage` is split:

* **`MPWorkspaceWindowWidget(window: MPWorkspaceWindowController)`**: app bar, tab bar, sidebar, `IndexedStack` of tab bodies and shortcuts, all reading from its own `window` instead of the global tab state. Every window, the main one included, is one of these. In the pane fallback, a pane is the same widget without the app bar and sidebar, which stay in the main window.
* **The startup part** (`_runStartupFileActions`: command-line files, `--thconfig`, opening the project) stays with the main window only.

Each real window gets its own `Navigator` (and therefore its own `Overlay`), because dialogs, the settings page, the properties page and the overlay windows must appear in the window where the user is working. Panes share the main window's `Navigator`.

### 4.3 The window host: `MPWindowHost`

A thin interface between the model and whatever shows a workspace, so the model is testable and the experimental API is touched in one file:

```dart
abstract interface class MPWindowHost {
  bool get supportsMultipleWindows;
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size});
  void setTitle(MPWorkspaceWindowController window, String title);
  void activate(MPWorkspaceWindowController window);
  void destroy(MPWorkspaceWindowController window);
}
```

* `MPSingleWindowHost` (phase 1, and always in the regular build until phase 3B or the API is public): `supportsMultipleWindows == false`; the detach actions are hidden.
* `MPFlutterWindowHost` (phase 3A): one `WindowController` per workspace, rendered by a root `WindowManager` of `WindowEntry`s, started with `runWidget`, as in `examples/multiple_windows`. Its delegate's `onWindowCloseRequested` calls `closeWorkspaceWindow`. It is the only file, with `main.dart`, that imports `_window.dart` and `_features.dart`.
* `MPPaneWindowHost` (phase 3B): `openWindow` adds a pane to the main window, `destroy` removes it, `activate` focuses it, `setTitle` does nothing.
* A fake host in tests, recording calls.

`MPLocator` gets the host. `main.dart` picks it at startup: `MPFlutterWindowHost` in the experimental build (4.7), else `MPPaneWindowHost` once phase 3B exists, else `MPSingleWindowHost`.

### 4.4 Context-free dialogs and overlays

The global `mpNavigatorKey` becomes "the navigator of the window that owns this file": each `MPWorkspaceWindowController` has a `GlobalKey<NavigatorState>` (panes return the main window's), and `MPGeneralController.navigatorKeyForFile(filename)` returns its window's key (the active window's for dialogs not tied to a file). The 16 callers are migrated one by one; `TH2FileEditController` and its sub-controllers ask through their own filename. Overlay windows already take a `BuildContext` from the drawing area, so `rootOverlay: true` will find the right window's overlay once each window has its own `Navigator`; this needs a test, not a redesign. When a tab moves, its overlay windows are closed first (as on a tab switch today), so no `OverlayEntry` is left in the old window.

### 4.5 Window lifecycle

* **Closing a secondary window** (or pane) with tabs closes its tabs, exactly as if the user closed each one: files with unsaved changes get the usual save/discard/cancel prompt, and _Cancel_ on any of them keeps the window open. To keep a file open, the user first brings its tab back to the main window (see 4.6).
* **Closing the last tab of a secondary window** closes that window. The main window stays open with no tabs, as today.
* **Closing the main window** quits Mapiah: the existing close handler runs, but its unsaved check now covers the files of **every** window, then all windows are destroyed.
* **Placement**: `MPWindowPlacementController` keeps restoring and saving the main window only. A new window opens at the dragged tab's drop point where the platform allows it (Windows, macOS, X11), with a default size taken from the source window; on Wayland the compositor places it. Secondary windows and their tabs are not restored at the next start (see [section 9](#9-decisions)).
* **Title**: each window's title is "<active file name> — Mapiah"; today's fixed app title stays on the main window when it has no tab.

### 4.6 User interaction

* **Drag out to detach**: dragging a tab and releasing it outside its window's bounds detaches it into a new window at the release point. The current `Draggable` reports the drop position in `onDragEnd`/`onDraggableCanceled`; a drop outside the view's rectangle triggers `detachFileTab`. A drop on the same tab bar keeps reordering as today. With panes, dropping a tab on the right or bottom edge of the work area opens a new pane there, and dropping it on another pane's tab bar moves it (panes share one view, so Flutter's drag and drop works between them).
* **Tab context menu** (right click on a tab, new): _Move to new window_, and _Move to window ▸_ listing the other windows by their title. This works everywhere, Wayland included, and is the keyboard- and accessibility-friendly path.
* **Bringing a tab back**: in a secondary window, the tab context menu starts with _Move to main window_, the quick way back before closing that window. _Move to window ▸_ lists the main window too.
* **Drag between real windows** (drop a tab on another window's tab bar): Flutter's drag and drop doesn't cross views, and on Wayland global pointer positions aren't available to apps. Deferred to phase 4; the menu covers it.
* **Shortcut**: none for now (see [section 9](#9-decisions)).
* Global actions in the app bar of any window (open project, run Therion, settings, help, about) act on the shared session as today. _Save_, _Save as_ and the edit-mode toggle act on that window's active tab.

### 4.7 The experimental build, its releases and Flutter upgrades

**Build flag.** Like the AppImage's existing `--dart-define=isAppImage=true` (`lib/src/constants/mp_constants.dart`), the experimental build is chosen at compile time with `--dart-define=mapiahMultiWindow=true`, read as `const bool mpMultiWindowBuild = bool.fromEnvironment('mapiahMultiWindow')` in `mp_constants.dart`.

* `main.dart` does `if (mpMultiWindowBuild) { … }`: only then does it set `isWindowingEnabled = true` and start through `runWidget` and `MPFlutterWindowHost`. Otherwise it runs exactly today's path. Because the flag is a constant, the compiler drops the experimental branch from the regular build, so the regular build doesn't contain the windowing code at all.
* The experimental build always has multi-window on: there is no setting and no restart. If creating the main window fails, it logs the error, falls back to the single-window path and shows a notice.
* The experimental build shows that it is experimental: its window title and About dialog say "Mapiah Multiwindow (experimental)".

**Releases.** Each release workflow builds both versions, the experimental one as extra steps in the same job, after the regular one. Sequential steps reuse the job's setup and `flutter pub get`, and avoid two jobs racing to create the same GitHub release, which the upload steps create when it doesn't exist yet.

| Platform | Regular build (unchanged) | Experimental build |
|---|---|---|
| Linux (`.github/workflows/linux.yml`) | AppImage and Flatpak | A second AppImage, `Mapiah-multiwindow-<version>-linux-x86_64.AppImage`, built with both `isAppImage=true` and `mapiahMultiWindow=true`. No Flatpak: it would need a separate app ID and its own entry in the Flatpak repo, while an AppImage is one file that runs next to the regular version. |
| Windows (`.github/workflows/windows.yml`) | Inno Setup installer | A second installer from the same `packaging/windows/mapiah.iss`, given through `ISCC /D…` options its own `AppId`, `AppName` ("Mapiah Multiwindow"), install folder, Start menu entry and `OutputBaseFilename` (`Mapiah-multiwindow-v<version>-windows-x64`), so both versions can be installed at once. |
| macOS (`codemagic.yaml`; `.github/workflows/macos.yml` for manual test builds) | DMG | `Mapiah Multiwindow.app`, with its own bundle ID, in its own DMG (`Mapiah-multiwindow-<version>.dmg`), so it can sit next to the regular app in Applications. `scripts/verify_dmg.sh` checks both DMGs. |

* **Settings:** on Linux and Windows both versions read the same Mapiah settings, the saved main window placement included. On macOS, the different bundle ID gives the experimental build its own settings.
* **Tests:** the test suite runs once per platform, as today. The multi-window tests (the fake host tests and the compile-time API test below) also run with `--dart-define=mapiahMultiWindow=true`.
* **Costs:** each release job takes longer, which on macOS means more Codemagic build minutes, and each release has three more files. The release description says which file to choose and that the Multiwindow build is experimental.
* **Docs:** `release-targets.md` lists the experimental builds; `packaging/README.md` describes them in the release steps.

**Flutter upgrades.**

* `packaging/README.md` gets an item: after a Flutter upgrade, build the experimental version and run the phase 3A manual checklist before releasing. If the API changed and the fix isn't quick, that release ships without the experimental builds; the regular ones are unaffected.
* A test fails to compile if `isWindowingEnabled` or the API Mapiah uses disappears, so a Flutter upgrade that removes them is caught by `flutter analyze` and `flutter test`, not by users.

## 5. Phases

### Phase 1: per-window tab model, single window

No visible change. Needed by both 3A and 3B:

1. Add `MPWorkspaceWindowController` and move `openFileOrder`, `activeTabIndex` and the per-window sidebar state into it. `MPGeneralController` gets `windows` (with one element), `activeWindow`, `windowForFile`, `allOpenFiles`, `moveFileTab`.
2. Migrate every user of `openFileOrder`/`activeTabIndex` to a specific window or to `allOpenFiles`; remove the old getters.
3. Split `TH2FileTabsPage` into `MPWorkspaceWindowWidget` plus the startup part.
4. Add `MPWindowHost` and `MPSingleWindowHost`; replace `mpNavigatorKey` with per-window navigator keys and `navigatorKeyForFile`.
5. Run `dart run build_runner build --delete-conflicting-outputs` after the MobX changes and commit the `.g.dart` files.

Tests (test first, per fix and per behavior):

* `MPWorkspaceWindowController`/`MPGeneralController` unit tests: open, close, reorder, `moveFileTab` between two model windows (the controller survives, undo history intact, active tab updated on both sides, overlay windows cleared), "already open elsewhere: activate that window", closing a window closes its tabs (an unsaved file prompts, and _Cancel_ keeps the window and its tabs), _Move to main window_, `allOpenFiles` and the unsaved check across windows.
* The existing tab and project tree tests keep passing after the migration, unchanged except for how they reach the tab list.

### Phase 2: test the experimental windows on stable (one or two days)

Can run in parallel with phase 1, in its own throwaway branch (`test_multi_window_stable_spike`), never merged:

1. Build `examples/multiple_windows` from the stable SDK with `isWindowingEnabled = true` set in its `main`, on Linux X11 and Linux Wayland. Open, resize, close and reopen windows.
2. In a scratch copy of Mapiah, start through `runWidget` with a `WindowController` for the main window and open a second window holding a `TH2FileEditController`'s canvas. Check:
   * rendering and redraw of the canvas in both windows;
   * keyboard focus and Mapiah's shortcuts in each window;
   * a dialog, the settings page and an overlay window opening in the right window;
   * the file picker from the second window;
   * `window_manager`: does placement restore and close interception still work on the main window under `runWidget`, or must they move to `WindowController`?
   * closing the second window, and quitting from the main one.
3. Write the findings into this plan, with the Flutter version tested, and decide:
   * **Go** (Linux works, problems are fixable): phase 3A.
   * **No go**: phase 3B.

### Phase 3A: real windows, experimental (if phase 2 says go)

1. `MPFlutterWindowHost`, the `mapiahMultiWindow` build flag and the startup switch (4.3, 4.7). `window_manager` features adjusted as phase 2 found.
2. Tab context menu: _Move to new window_, _Move to main window_ (secondary windows only), _Move to window ▸_.
3. Drag out to detach.
4. Window titles and activation (`activate` when `addFileTab` finds the file in another window).
5. Repeat the phase 2 checks on Windows and macOS, on the experimental builds from the workflows' manual runs.
6. Release workflows (4.7): the experimental AppImage in `linux.yml`, the second installer in `windows.yml` and `mapiah.iss`, the second app and DMG in `codemagic.yaml` and `macos.yml`. A platform that fails step 5 gets no experimental build until fixed.

Tests: widget tests with the fake host (detach creates a window and moves the tab; _Move to main window_ moves it back; closing a window closes its tabs; without the build flag, the single-window host is used and the detach actions are hidden), and a manual checklist on Linux X11, Linux Wayland, Windows and macOS: drag out, move back, close a secondary window, quit with unsaved files in a secondary window, dialogs and overlay windows appearing in the right window, keyboard focus and shortcuts in each window, copy in one window and paste in another.

### Phase 3B: split panes (if phase 2 says no go, or for platforms that fail 3A)

1. `MPPaneWindowHost` and a pane layout in the main window: panes side by side, resizable dividers, each pane an `MPWorkspaceWindowWidget` without app bar or sidebar.
2. Tab context menu: _Move to new pane_, _Move to main pane_, _Move to pane ▸_.
3. Drag a tab to the work area's edge to open a pane; drag a tab between panes' tab bars.
4. Pane sizes kept while Mapiah runs.

Tests: widget tests of the pane layout (open, move, close a pane with unsaved files, dividers), with no manual multi-window checklist needed. Panes use only supported Flutter features, so they ship in the regular build, with no separate experimental build.

### Phase 4: polish

* Drag a tab onto another window's tab bar, where the platform reports global positions (not Wayland). Panes already have this.
* macOS: the app menu and window menu list every window.
* When the multi-window API becomes public on stable: drop the `_features.dart` import and the ignores, make multi-window part of the regular build, and remove the experimental builds from the release workflows.

### Phase 5: documentation and localization

* New strings (_Move to new window_, _Move to main window_, _Move to window_, the fallback notice, or the pane equivalents) in all `.arb` files, then `flutter gen-l10n`.
* Help pages (EN and PT) on detaching tabs (or panes), how closing windows behaves and, for 3A, that it needs the Multiwindow build.
* `CHANGELOG.md` entries: phase 1 under _Infrastructure maintenance_, phase 3A or 3B under _New features_ (a MINOR release).

## 6. Risks

* **The experimental code doesn't work well enough.** That is what phase 2 finds out, cheaply and before any user-facing work. Phase 3B is the fallback, and phase 1 serves both.
* **A Flutter upgrade breaks it.** Caught at upgrade time by the compile-time test and the checklist (4.7); it can only affect the experimental builds, and a release can ship without them.
* **Plugins that assume one view.** `window_manager`, `screen_retriever`, `window_size` and `file_picker` talk to "the" native window. File pickers opened from a secondary window may be parented to the main one; checked in phase 2.
* **Focus.** Today `setActiveTab` and `addFileTab` call `requestFocus` on the incoming tab's focus node. With several windows, the focus node must belong to the window being activated, and `activeWindow` must follow native window focus.
* **Performance.** Each extra window is one more view to raster; two canvases with large scraps and images redraw independently. `triggerAllOpenTH2FilesRedraw` will redraw files in every window, which is correct.

## 7. Out of scope

* The same file open in two windows or panes at once (two views of one file): that needs per-view zoom, selection and state machine, and is a separate feature.
* Detaching the project tree or the Therion output into their own windows.
* Restoring windows and tabs at the next start ("restore last session"), for the main window or secondary ones.

## 8. Files likely to change

* `lib/main.dart`
* `lib/src/auxiliary/mp_locator.dart`, `lib/src/auxiliary/mp_dialog_aux.dart`, `lib/src/auxiliary/mp_window_title.dart`
* `lib/src/controllers/mp_general_controller.dart` and new `lib/src/controllers/mp_workspace_window_controller.dart`
* new `lib/src/controllers/mp_window_host.dart` (interface and single-window host), later `mp_flutter_window_host.dart` (3A) or `mp_pane_window_host.dart` (3B)
* `lib/src/controllers/mp_window_placement_controller.dart`
* `lib/src/constants/mp_constants.dart` (`mpMultiWindowBuild`, 3A)
* `lib/src/controllers/th_project_controller.dart`, `th_project_tree_ui_controller.dart`, `th_project_search_controller.dart`
* `lib/src/controllers/th2_file_edit_controller.dart`, `th2_file_edit_split_merge_controller.dart`, `th2_file_edit_overlay_window_controller.dart`
* `lib/src/elements/mp_image_insert_config.dart`, `th_xtherion_image_insert_config.dart`
* `lib/src/pages/th2_file_tabs_page.dart` (split) and new `lib/src/widgets/mp_workspace_window_widget.dart`
* `lib/src/widgets/th_project_tree_widget.dart`, `th2_element_tree_row_widget.dart`, `th2_broken_file_body_widget.dart`, `mp_file_tab_widget.dart`
* `.github/workflows/linux.yml`, `windows.yml`, `macos.yml`, `codemagic.yaml`, `packaging/windows/mapiah.iss`, `scripts/verify_dmg.sh`, `packaging/README.md`, `release-targets.md` (3A)
* `lib/l10n/*.arb`, `assets/help/*`, `CHANGELOG.md`

## 9. Decisions

All confirmed on 2026-12-07:

1. **Closing a secondary window that has tabs**: closes them, prompting for unsaved files. _Move to main window_ in the tab context menu brings a tab back first.
2. **Restoring secondary windows at the next start**: no. Mapiah doesn't restore the main window's tabs either; a general "restore last session" would be a separate feature.
3. **Keyboard shortcut for _Move to new window_**: none for now; dragging and the tab context menu cover it.
4. **Sidebar per window**: every window has its own sidebar, collapsible and resizable on its own, showing the shared project tree or project search.
5. **How to get multiple windows now**: enable Flutter's experimental multi-window code in Mapiah's stable builds, after a short test (phase 2), in a separate experimental build (`--dart-define=mapiahMultiWindow=true`) released next to the regular one on Linux (AppImage), Windows (installer) and macOS (DMG); the regular build doesn't contain the windowing code. Split panes in one window are the fallback. Neither the master channel nor separate processes are used.
