<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Detachable File Tabs Phase 3A: Real Windows in the Multiwindow Build — Implementation Plan

**Date:** 2026-12-11
**Status:** In progress on the branch `feat_detachable_tabs_phase3a_step1_multiwindow_flavor`, not merged into `main` yet: step 1 implemented on 2026-12-13, steps 2 to 7 and 7A to 7F (overlay windows outside the main window) on 2026-12-16 (see [section 7](#7-implementation-notes)). Step 8, the manual checklist on every platform, passed on Windows on 2026-12-22, except `--ide_bridge`, not tested (see [its results](#results-on-windows)); macOS, Linux and the merge are left. `main` was merged into the branch on 2026-12-22. All decisions in [section 2](#2-decisions-for-this-phase) confirmed on 2026-12-11; decisions 1 and 6 change the parent plan, which is updated to match.

Phase 3A of [Detachable File Tabs](2026-12-07-detachable-tabs.md). [Phase 1](2026-12-09-detachable-tabs-phase1-per-window-tab-model.md) gave Mapiah a per-window tab model with one window; [phase 2](2026-12-07-detachable-tabs.md#phase-2-results) said go on Linux Wayland, macOS and Windows, with X11 left out. This phase shows the model's windows as real windows, in a separate experimental build, "Mapiah Multiwindow", released next to the regular one. **The regular build doesn't change.** The design is in sections 4.3 and 4.5 to 4.7 of the parent plan; this document turns phase 3A into steps, names the code each step touches, and settles what the parent plan and the phase 2 results left open.

## Contents

* [1. Starting point](#1-starting-point)
* [2. Decisions for this phase](#2-decisions-for-this-phase)
* [3. Steps](#3-steps)
* [4. Tests](#4-tests)
* [5. Risks and open questions](#5-risks-and-open-questions)
* [6. Files](#6-files)
* [7. Implementation notes](#7-implementation-notes)

## 1. Starting point

Checked on the branch `feat_detachable_tabs_phase1_window_model` at `11221007` (phase 1, merged with `main` at `5fabfff5`), with Flutter 3.50.2. Phase 3A starts once that branch is in `main`.

**The model (phase 1).**

* `MPWorkspaceWindowController` holds each window's tabs, active tab, sidebar, `navigatorKey` and `focusRequest`.
* `MPGeneralController` holds `windows`, `activeWindow`, `mainWindow` and `windowForFile`, and these operations:
  * `addFileTab(filename, {window})`;
  * `setActiveTab(index, {window})`;
  * `moveFileTab`;
  * `detachFileTab`;
  * `closeWorkspaceWindow`;
  * `setActiveWindow`;
  * `navigatorKeyForFile`.
* A window other than the main one closes when it loses its last tab, through `MPWindowHost.destroy`.
* `MPLocator.mpWindowHost` is `MPSingleWindowHost`, and the tabs page sets the title through `MPWindowHost.setTitle`.

**The UI.**

* `MPWorkspaceWindowWidget(window)` is one window's whole UI, under an `MPWorkspaceWindowScope`.
* `TH2FileTabsPage` builds the main window's widget and keeps the startup work.
* `MapiahApp` (`main.dart`) builds the only `MaterialApp`, with `mainWindow.navigatorKey`.

**The tab bar** (`MPWorkspaceWindowWidget._buildDraggableTab`): each tab is a `Draggable<String>` inside a `DragTarget<String>`, for reordering. Nothing yet handles a drop outside the tab bar, and tabs have no context menu.

**Startup and quit** (`main.dart`):
* `_initializeDesktopWindow` builds an `MPWindowPlacementController` over `MPWindowManagerPlatform` (`window_manager`), through the `MPPlatformWindow` interface.
* It sets `confirmClose` to `MPUnsavedChangesGuard.confirmDiscardAll` and `onQuitConfirmed` to `MPAutosaveController.endSession`.
* It adds an `AppLifecycleListener` for app exit requests.
* Then `runApp(MapiahApp(...))`.

**The SDK's API** (`packages/flutter/lib/src/widgets/_window.dart`, all `@internal`, guarded by `isWindowingEnabled` from `foundation/_features.dart`):

* `WindowController({required Size size, BoxConstraints? constraints, String? title, WindowControllerDelegate? delegate})`. It is a `ChangeNotifier`, with:
  * `rootView`, `contentSize`, `title`;
  * `isActivated`, `isMaximized`, `isMinimized`, `isFullscreen`;
  * `setSize`, `setConstraints`, `setTitle`, `activate`;
  * `setMaximized`, `setMinimized`, `setFullscreen`, `destroy`.

  It has no way to set or read a window's position.
* `WindowControllerDelegate` has `onWindowCloseRequested(controller)`, which destroys the window unless overridden, and `onWindowDestroyed()`.
* `Window(controller, child)` puts the child in the controller's view, under a `WindowScope`.
* `WindowManager`/`WindowRegistry`/`WindowEntry` keep a list of windows and render it as a `ViewCollection`.
* `runWidget(Widget)` starts an app without an implicit view.

**Build flavors** in Flutter 3.50.2:
* `flutter build linux|windows --flavor X` puts the build in `build/<platform>/x64/X/` and sets `FLUTTER_APP_FLAVOR` in CMake (`flutter_tools/lib/src/cmake.dart`).
* On macOS, `--flavor X` uses the Xcode scheme `X` and the build configurations `Debug-X`, `Release-X` and `Profile-X`.
* On every platform, Dart sees the flavor as the compile-time constant `appFlavor` (`package:flutter/services.dart`).
* `flutter test` also takes `--flavor`.

**What phase 2 found must change** (from [its results](2026-12-07-detachable-tabs.md#phase-2-results)):

* **Linux runner:** show the GTK window on the view's `first-frame` signal, not at once.
* **macOS runner:**
  * no window in `MainMenu.xib`;
  * `AppDelegate` starts a headless `FlutterEngine`;
  * plugins register on that engine.
* **Windows runner:** a headless `flutter::FlutterEngine` with plugins registered on it, instead of `FlutterWindow`.
* **Never call `window_size`.** Its Windows handler crashes without a view, so titles go through `WindowController.setTitle`.
* **`window_manager` doesn't reach the visible window.**
  * Close interception, title, size and maximized state move to the main window's `WindowController`.
  * Position can't be restored.
* **Focus must follow native window activation.** On macOS it lags one key behind.
* **Close every secondary window before quitting.** On macOS, a window left open while the engine shuts down crashes the app.
* **X11 crashes** at startup in the engine (GLX `BadAccess`), with no workaround.

## 2. Decisions for this phase

1. **The build switch is a flavor, `multiwindow`, not `--dart-define=mapiahMultiWindow=true`.**
   * This changes the parent plan (section 4.7 and decision 5 of its section 9).
   * The runners must differ between the two builds, and a `--dart-define` doesn't reach them, while a flavor reaches both sides:
     * **Linux and Windows:** CMake reads `FLUTTER_APP_FLAVOR`.
     * **macOS:** Xcode builds the `multiwindow` scheme with its own configurations.
     * **Dart:** reads `const bool mpMultiWindowBuild = appFlavor == 'multiwindow';` in `mp_constants.dart`. It is still a compile-time constant, so the regular build drops the windowing code, as the parent plan wants.
   * Flavored builds also go to their own folders, so both builds can be made in one checkout without cleaning.
   * The AppImage keeps its `--dart-define=isAppImage=true`.
2. **The native runners switch at compile time, on the flavor.**
   * **Linux and Windows:** CMake adds `MAPIAH_MULTI_WINDOW` as a compile definition when `FLUTTER_APP_FLAVOR` is `multiwindow`. `my_application.cc` and `main.cpp` use `#ifdef` to pick the phase 2 runner code.
   * **macOS:** the `multiwindow` configurations set:
     * the Swift condition `MAPIAH_MULTI_WINDOW`, so `AppDelegate` runs the headless engine;
     * `NSMainNibFile` through a build setting, to a copy of `MainMenu.xib` without the window;
     * their own `PRODUCT_NAME` ("Mapiah Multiwindow") and `PRODUCT_BUNDLE_IDENTIFIER` (`org.mapiah.mapiah.multiwindow`).

   The regular build's runners compile exactly as today.
3. **Windows are rendered from the model, not from the SDK's `WindowRegistry`.**
   * `MPMultiWindowRoot` observes `MPGeneralController.windows` and the host's `WindowController`s. It renders a `ViewCollection` of `Window` widgets keyed by `windowID`, one for each window the host has opened.
   * The model is the only list of windows, so the SDK's registry would be a second list to keep in step.
   * `MPFlutterWindowHost` and `MPMultiWindowRoot` are the only code importing `_window.dart` and `_features.dart`, with `main.dart`.
4. **Each window has its own `MaterialApp`**, as in the phase 2 spike, built by one shared function: the theme, localizations and `MaterialUiCompatibilityBridge` of today's `MapiahApp`.
   * The main window's `home` is `TH2FileTabsPage`; the others' is `MPWorkspaceWindowWidget(window)`.
   * Each `MaterialApp` uses its window's `navigatorKey`.
5. **The main window's placement goes through the existing `MPWindowPlacementController`.**
   * A new `MPWindowControllerPlatform` implements `MPPlatformWindow` over the main window's `WindowController`, and the Multiwindow build doesn't initialize `window_manager` on any platform.
   * Saved size and maximized state are restored; position isn't (`canSetPosition` is `false`).
   * The size is given to the `WindowController` when it is created. Maximizing follows with `setMaximized`.
   * The close handler is the main window delegate's `onWindowCloseRequested`.
6. **X11 runs the Multiwindow build as a single window.**
   * Phase 2 found X11 crashes in the engine. On Linux, when `WAYLAND_DISPLAY` is unset or `GDK_BACKEND` is `x11`, the Multiwindow build starts through `runApp` with `MPSingleWindowHost`, as the regular build does.
   * It shows a notice once per session: multiple windows need a Wayland session.
   * The flavor's Linux runner shows its window on the first frame, which works with `runApp` too.
   * This replaces the parent plan's fallback "if creating the main window fails". That fallback is possible only on Linux: the headless macOS and Windows runners have no implicit view to fall back to.
7. **Focus and activation.**
   * **Following the OS:** the host listens to each `WindowController`. When a window becomes activated, the host calls `setActiveWindow(window)` and `window.requestTabFocus()`. Focus switches on activation, not on the next key.
   * **Following a click:** when `addFileTab` or `setActiveTab` acts on a window other than the one the click came from, the model calls `MPWindowHost.activate` on the file's window. That is the confirmed rule: clicking a file in the tree, or a tab, activates and focuses the window that shows the file.
8. **Titles follow the active file only in the Multiwindow build.**
   * Each window is titled "<active file name> — Mapiah Multiwindow (experimental)", or "Mapiah Multiwindow (experimental)" with no tab.
   * The regular build keeps its fixed title, so it doesn't change. Phase 4 can bring file titles to it.
9. **A new window opens with its source window's size**, wherever the OS places it. `WindowController` can't set a position, so the parent plan's "at the drop point" isn't possible yet. Drag out still detaches.
10. **The new strings are added in this phase**: the three menu items, the X11 notice and the experimental title. They go into every `.arb` file at once, so the build never shows a missing string; phase 5 keeps the help pages.

## 3. Steps

Each step builds and passes `flutter analyze` and `flutter test` in both builds (`flutter test` and `flutter test --flavor multiwindow`). Each step is one commit.

### Step 1: the flavor, the runners and a single window through `runWidget`

* **Dart:** `mpMultiWindowBuild` in `mp_constants.dart`.
* **Linux** (`linux/CMakeLists.txt`, `linux/my_application.cc`): the compile definition, and under `#ifdef MAPIAH_MULTI_WINDOW` the `first-frame` show from the spike.
* **Windows** (`windows/CMakeLists.txt`, `windows/runner/CMakeLists.txt`, `windows/runner/main.cpp`): the compile definition, and under `#ifdef` the headless engine from the spike.
* **macOS** (`macos/Runner.xcodeproj`, a `multiwindow` scheme, `macos/Runner/Configs/`, `AppDelegate.swift`, `MainMenuMultiWindow.xib`, `Info.plist`): the configurations of decision 2. Under `#if MAPIAH_MULTI_WINDOW`, the spike's headless engine.
* **`main.dart`:**
  * `MapiahApp`'s `MaterialApp` moves into `buildMapiahMaterialApp({navigatorKey, home})` (decision 4).
  * When `mpMultiWindowBuild` is true and the session isn't X11 (decision 6), it:
    * sets `isWindowingEnabled = true`;
    * skips `_initializeDesktopWindow`;
    * creates the main window's `WindowController`, with a fixed size and title for now;
    * starts `runWidget(MPMultiWindowRoot())`.
  * The code for that path goes in `lib/src/multi_window/mp_multi_window_main.dart`.
* **`MPFlutterWindowHost`** (`lib/src/multi_window/mp_flutter_window_host.dart`), with the main window only:
  * `supportsMultipleWindows` is still `false` in this step, so nothing can detach.
  * `setTitle` calls `WindowController.setTitle`.
* **The X11 notice:** under X11 the Multiwindow build runs as a single window, with the notice.

**Check:** the Multiwindow build runs as one window on Linux Wayland, macOS and Windows, works as the regular build does, and doesn't call `window_size`. The regular build is unchanged.

### Step 2: secondary windows

* `MPFlutterWindowHost`:
  * **`openWindow`** creates the window's `WindowController`, with the given size or the active window's size, the title of decision 8, and a delegate:
    * `onWindowCloseRequested` calls `closeWorkspaceWindow(window)` and doesn't call `super`, so _Cancel_ keeps the window;
    * `onWindowDestroyed` forgets the controller.
  * **`destroy`** calls `WindowController.destroy`.
  * **`supportsMultipleWindows`** becomes `true`.
* `MPMultiWindowRoot` renders every opened window.
* **Temporary:** a debug-only action, _Move to new window_ in the overflow menu of debug builds, calls `detachFileTab`, until step 5 adds the menu.

**Check** by hand:
* the canvas, dialogs, overlay windows and the file picker work in the new window;
* closing the new window closes its tabs, asking about unsaved files;
* the main window keeps working.

### Step 3: the main window's placement, close and quit

* **`MPWindowControllerPlatform`** (decision 5):
  * `getBounds` returns `Offset.zero & contentSize`;
  * `setBounds` and `setSize` call `setSize`;
  * `maximize` and `unmaximize` call `setMaximized`;
  * `isMaximized` and `isFullScreen` read the controller;
  * `setPreventClose` does nothing, since the delegate always intercepts.
* **`setCloseHandler`** keeps the handler, and the main window's delegate calls it from `onWindowCloseRequested`.
* **`closeApplication`** destroys every secondary window, then the main one, then calls `ServicesBinding.exitApplication(AppExitType.required)`. The secondary windows go first because of the macOS crash.
* **`MPWindowPlacementController`** gets the new platform window when the Multiwindow build runs through `runWidget`. The saved size goes into the main `WindowController`'s constructor.
* **`AppLifecycleListener(onExitRequested: ...)`** stays, so Cmd+Q, the Dock and Alt+F4 still ask about unsaved files in every window.

**Check:**
* closing the main window with unsaved files in a secondary window asks about them, and _Cancel_ keeps everything;
* the main window's size and maximized state come back at the next start;
* no crash on quitting with secondary windows open, on any platform.

### Step 4: activation, focus and titles

* **Activation:** `MPFlutterWindowHost` listens to each `WindowController`. On `isActivated` turning true, it calls `setActiveWindow(window)` and `window.requestTabFocus()` (decision 7).
* **`MPGeneralController.addFileTab` and `setActiveTab`:**
  * They call `MPLocator().mpWindowHost.activate(window)` when the file's window isn't the active window.
  * `MPSingleWindowHost.activate` does nothing, so the regular build is unchanged.
* **Titles:** a MobX reaction per window, in `MPFlutterWindowHost`, sets the title of decision 8 from `activeFilename`.

**Check:**
* clicking a file in the main window's tree that is open in a secondary window brings that window to the front, with its tab focused;
* clicking into a window makes the next key act on that window's file. This matters on macOS, where the first key used to go to the old window.

### Step 5: the tab context menu

* **The menu** opens on a right click on a tab (`onSecondaryTapUp` on the tab's `GestureDetector` in `_buildDraggableTab`). It shows `MenuAnchor` or `showMenu` items:
  * **_Move to new window_:** `detachFileTab`. Disabled when the tab is the only one in a secondary window.
  * **_Move to main window_:** in secondary windows only. Calls `moveFileTab(targetWindow: mainWindow)`.
  * **_Move to window ▸_:** a submenu of the other windows, by title, when one of them is a secondary window: in the main window from the first secondary window on, in a secondary window with more than two windows. Calls `moveFileTab(targetWindow: ...)`.
* **With `MPSingleWindowHost`** (the regular build, and X11) no menu opens. A later feature can add items useful in one window.
* **The debug action of step 2** is removed.
* **The strings** go into every `.arb` file (decision 10), then `flutter gen-l10n`.

### Step 6: drag out to detach

* **Detecting the drop:** the tab's `Draggable` reports where it was released through `onDragEnd(DraggableDetails)` and `onDraggableCanceled`. A release outside the window's view (`View.of(context)`'s logical size, from the drop's global position) calls `detachFileTab`. A release on the tab bar keeps reordering as today.
* **Without multiple windows:** with `MPSingleWindowHost`, a release outside does nothing, as today.
* **Wayland:** releases outside the window must still be reported (see [section 5](#5-risks-and-open-questions)). If they aren't, drag out is left out on Wayland, and the menu covers it.

### Step 7: release workflows and docs

* **`linux.yml`:** after the regular AppImage, it runs:
  * `flutter build linux --release --flavor multiwindow --dart-define=isAppImage=true`;
  * a second `AppImageBuilder` recipe (`AppImageBuilder-multiwindow.yml`, from `build/linux/x64/multiwindow/release/bundle`), giving `Mapiah-multiwindow-<version>-linux-x86_64.AppImage`.

  No Flatpak.
* **`windows.yml`:** `flutter build windows --release --flavor multiwindow`. Then `ISCC` builds `mapiah.iss` a second time with `/D` options for:
  * the multiwindow build's folder;
  * `AppId`, `AppName` ("Mapiah Multiwindow"), `DefaultDirName`, `DefaultGroupName`;
  * `OutputBaseFilename` (`Mapiah-multiwindow-v<version>-windows-x64`).

  `mapiah.iss` reads them with `#ifndef` defaults, so today's command builds today's installer.
* **`codemagic.yaml` and `macos.yml`:** `flutter build macos --release --flavor multiwindow`. Its own DMG, `Mapiah-multiwindow-<version>-macOS-universal.dmg`, made with the shared `create_dmg` steps and checked with `scripts/verify_dmg.sh`.
* **Tests in CI:** `windows-tests.yml`, `macos-tests.yml`, `windows.yml`, `macos.yml` and `codemagic.yaml` also run `scripts/test_multiwindow.sh`, the tests that need `--flavor multiwindow`, after the full suite.
* **Docs:**
  * `release-targets.md` lists the Multiwindow builds.
  * `packaging/README.md` describes them in the release steps. It adds an item: after a Flutter upgrade, build the Multiwindow version and run the manual checklist ([section 4](#4-tests)) before releasing. If that fails, release without the Multiwindow files.
  * The release description says which file to pick and that the Multiwindow build is experimental.

### Steps 7A to 7F: overlay windows outside the window

`TODO.md`: "Overlay dialogs should be draggable outside the main Mapiah Window." Planned on 2026-12-16, at the user's request, between step 7 and step 8, so step 8's manual checklist covers them too. **Only the Multiwindow build, and only where it shows several windows** (Linux Wayland, Windows, macOS): the regular build and the X11 fallback keep today's overlay windows unchanged.

#### Where things stand

* **Mapiah's overlay windows** (`TH2FileEditOverlayWindowController`, `MPOverlayWindowFactory`, `MPOverlayWindowWidget`) are `OverlayEntry`s inserted into the root `Overlay` of the window showing the file (`rootOverlay: true`). An `MPOverlayWindowWidget` is a `Positioned` panel with a title, moved with a right-button drag on the title, clamped to the drawing area (`_clampPositionToBoundingBox`). So it can never leave the window: it isn't a window, only a widget drawn inside one.
* **Most of them close by themselves** (`autoDismissOverlayWindowTypes`: every type but `snapTargets` and `mainTH2FileEditWindow`): a click on the canvas, a tab switch, a tab moved to another window (`clearOverlayWindows`).
* **Flutter's multi-window API** has, besides `WindowController`, four kinds of child window (Flutter 3.50.3, `package:flutter/src/widgets/_window.dart`):
  * `SatelliteWindowController`: made for tool palettes. It opens next to an anchor in its parent, the user can move and resize it anywhere, and it keeps its offset when the parent moves; it is hidden while the parent is fullscreen or maximized, and destroyed with its parent. **Only implemented on Windows**: Linux and macOS throw `UnimplementedError('Satellite windows are not yet implemented …')`.
  * `DialogWindowController`, on all three platforms. With a `parent` it is modal to the parent, which is wrong for a tool panel. Without one it is **modeless**: a top-level window with a title bar the user drags anywhere, which can be minimized but not maximized, and whose own close button is disabled.
  * `PopupWindowController` and `TooltipWindowController`, on all three platforms: placed next to an anchor by a `WindowPositioner`, but the user can't move them, and a popup closes on an outside click. Not what the TODO item asks.
* **Positions:** as for the workspace windows (decision 2 of this plan), Dart can't place a top-level window or read where it is, and Wayland never allows it. Only the anchored kinds (satellite, popup, tooltip) open at a chosen place, relative to their parent.

#### The proposal

A **"pop out" button** in the overlay window's title moves that overlay window out of the drawing area into a window of its own (a "detached panel"); a **"put back" button** in the panel brings it back. Dragging the overlay past the window's edge can't do it: the new window can't be placed where the drag left the old one (see above).

* **Kind of window:** a satellite window on Windows, opened at the overlay's place; a modeless dialog window on Linux Wayland and macOS, wherever the system puts it. One `MPWindowHost` call hides the difference.
* **Same content, same rules:** the panel shows the same widgets as the overlay window, for the same file, without the `Positioned` and the right-drag (the system's title bar moves it). It closes when the overlay window would close (question 2).
* **Keys:** the panel's keys go to the same `onKeyDownEvent`/`onKeyUpEvent` handlers as in the overlay window; keys it doesn't handle go to the file's canvas handler, so the drawing shortcuts still work while the panel is the active window (question 4).

#### Questions, answered by the user on 2026-12-16

1. **Which overlay windows can pop out?** Answer: as proposed: the option panels, which stay open while the user works: `defaultOptions`, `commandOptions`, `scrapOptions`, `lineSegmentOptions`, `lineSegmentTypes`, `plaTypes`, `changeImage` and `snapTargets`. Not the quick pickers opened at the click (`multipleElementsClicked`, `multipleEndControlPointsClicked`) nor the second-level `optionChoices`, which open next to their panel when it is popped out (question 5).
2. **Does a popped-out panel still close by itself** (canvas click, tab switch)? Answer: yes, as today; "pinned" panels that stay open and follow the selection are a larger change, for later.
3. **Should Mapiah remember** that a type was popped out, so it opens popped out the next time? Answer: **no**: an overlay window always opens in the drawing area, and pops out only when asked. No setting.
4. **Keys in the panel:** answer: as proposed above (unhandled keys go to the canvas). The other choice, not taken, is to give the focus back to the workspace window after each click in the panel, which flickers the title bars.
5. **Second-level windows of a popped-out panel** (an option's choices, the point, line or area types, opened from a row of the panel; asked while doing step 7C): they open **with the panel**, never in the workspace window, next to the clicked row as they do in the drawing area today. Answer, after the choices below were explained: on Windows, a satellite window of the panel, anchored at the row, which the user can move; on macOS and Linux Wayland, a popup window (`PopupWindowController`, implemented on both), anchored at the row, which closes on a click outside it, as these windows close by themselves today. The open risk is typing in a popup (some second-level windows have text fields, such as altitude and author: Wayland gives popups the keyboard only through a grab): step 7C2 adds a popup to the test panel to check it, and a platform where typing fails shows the second-level window inside the panel's own window instead, to the right of its content, the panel's window growing to fit it and shrinking back when it closes. Rejected: opening it in the workspace window where the panel was (the user's first idea, dropped once its effect was clear), and a modeless dialog window, which Linux can't place next to the row.

#### Step 7A: check the window kinds by hand

A debug-only action in the Multiwindow build pops the default options window into a modeless dialog window (and, on Windows, into a satellite window), before any design depends on them. Its checks go into step 8's list, and the results into this plan:
* the window opens, draws the panel and updates when the options change (MobX observers in another view);
* its title bar moves it anywhere, another monitor included; its close button is disabled (modeless dialog);
* where it opens, on each platform, and whether it stays above the workspace window;
* what happens when its workspace window closes, is minimized or goes fullscreen;
* typing in a text field of the panel, and the focus when it closes.

If a platform fails, that platform keeps today's overlay windows (`supportsDetachedPanels` false there) and the next steps go on for the others.

#### Step 7B: panels in the window host

* `MPWindowHost` gets `supportsDetachedPanels` and `openPanel({required MPWorkspaceWindowController owner, required String title, required Size size, Rect? anchorRect, required WidgetBuilder builder, required VoidCallback onClosed})`, which returns an `MPPanelHandle` with `close()`. `MPSingleWindowHost`: `supportsDetachedPanels` is false, and `openPanel` throws.
* `MPFlutterWindowHost`: a `SatelliteWindowController` on Windows (parent: the owner's `WindowController`, positioned at `anchorRect` by a `WindowPositioner`), a modeless `DialogWindowController` elsewhere. `MPMultiWindowRoot` builds each panel with `SatelliteWindow` or `DialogWindow` around the shared `MPMaterialAppWidget` (theme, localizations, its own `Overlay`), as it does for the workspace windows.
* Closing the owner workspace window, or quitting, closes its panels first; a modeless dialog has no parent to take it along.
* Tests (`t4110`): the fake controllers record the panels; open, close, the owner closing, `onClosed`.

#### Step 7C: popping an overlay window out and back

* `TH2FileEditOverlayWindowController` keeps, per type, where its window is shown: in the drawing area (an `OverlayEntry`, as today) or popped out (an `MPPanelHandle`).
* `popOutOverlayWindow(type)` removes the `OverlayEntry` and opens a panel with the same content; `putBackOverlayWindow(type)` closes the panel and inserts the entry again at its last place. `_hideOverlayWindow`, `clearOverlayWindows`, a tab moved to another window and a file closed close the panel as they remove the entry.
* `MPOverlayWindowWidget` gets the content without its frame (a `MPOverlayWindowContentWidget`, or a flag), so the panel and the overlay window share it.
* Second-level windows opened from a popped-out panel are step 7C2's: until then they open in the drawing area at the fallback anchor (`screenBoundingBox.center`), since their row isn't in the workspace window.
* Tests: `t4114`, which step 7A started, with the fake host: pop out, put back, auto-dismiss, a tab moved, a file closed.

#### Step 7C2: second-level windows of a popped-out panel

Question 5:
* `MPWindowHost` gets `openSubPanel(parent: MPPanelHandle, anchorRect, builder, onClosed)`: a satellite window of the panel on Windows, a `PopupWindowController` of the panel on macOS and Linux, both anchored at `anchorRect` in the panel's coordinates (the clicked row's right edge, as today). `supportsSubPanels` is false on a platform where step 7A's popup check fails; there the panel shows the second-level window to the right of its content instead and its window grows to fit (`setSize`), shrinking back when it closes.
* The row's position: a popped-out panel's content knows it is in a panel (an inherited widget around it, also giving its `MPPanelHandle`), so `MPInteractionAux.getWidgetRectFromContext` measures the row within the panel, not against the drawing area, and the overlay window controller opens the second-level window as a sub-panel of that panel instead of an `OverlayEntry`.
* Its widget (an `MPOverlayWindowWidget`) shows without its frame's `Positioned`, as in a panel; it closes by itself as today (a canvas click, its panel or the opener's option closing), and a popup also closes on a click outside it.
* The test panel of step 7A gets _Test popup_, a popup with a text field next to its button, to check typing in a popup on each platform; its result decides `supportsSubPanels` per platform.
* Tests (`t4110`, `t4114`): sub-panels in the host, with fake popup and satellite controllers; second-level windows of a popped-out panel open as sub-panels, or inside the panel where sub-panels aren't supported.

#### Step 7D: the buttons

* A "pop out" icon button in `MPOverlayWindowWidget`'s title, for the types of question 1, shown only when `mpWindowHost.supportsDetachedPanels`; a "put back" button in the panel, which also stands in for the modeless dialog's disabled close button, with a "close" one next to it.
* New strings (tooltips: "Pop out to its own window", "Put back in the drawing area", "Close"), EN/PT, then `flutter gen-l10n`. Help pages (EN/PT): a short section in the Multiwindow build's part.
* Tests (`t4114`): the buttons show only with a host that supports panels, and only for those types.

#### Step 7E: keys

* Keys in a panel: its `onKeyDownEvent`/`onKeyUpEvent`, then the file's canvas handler for keys it didn't take (question 4); Escape closes it, as in the overlay window.
* Nothing is remembered (question 3): the next overlay window of the type opens in the drawing area.
* Tests (`t4114`): a drawing shortcut pressed in a panel acts on the file; Escape; after a popped-out panel closes, the next one opens in the drawing area.

#### Step 7F: notes and docs

* `CHANGELOG.md` (New features, for the Multiwindow build), this plan's implementation notes, `TODO.md`'s item marked done.
* Step 8's list gets the manual checks of steps 7A to 7E: popping out and back each type, on each platform; the panel on another monitor; the panel while its workspace window closes, is minimized or goes fullscreen; keys and focus; the X11 fallback and the regular build showing no "pop out" button.

### Step 8: the manual checklist on every platform

`CHANGELOG.md`: the Multiwindow build itself has entries only under _Infrastructure maintenance_, one per step; its _New features_ entry, describing the build for users (separate windows for file tabs, where to get it, Linux X11 running it as one window), is written in this step, as the user decided on 2026-12-16.

Run the checklist of [section 4](#4-tests) on the CI builds of the workflows' manual runs:
* on Linux Wayland, macOS and Windows;
* on Linux X11, for the single-window fallback only.

Write the results into this plan, as phase 2 did. A platform that fails gets no Multiwindow build in the release workflows until it is fixed (parent plan, phase 3A step 6).

#### Results on Windows

Done by the user on 2026-12-22, on Windows 11 in a virtual machine, on builds of the branch made during that day: **all the checks done passed**, once the problems they found were fixed the same day. The [checklist with the results](2026-12-22-multiwindow-windows-manual-tests.md) has the details. In the lists below, an item for several platforms stays unticked until all of them are checked.

* Main window: works as the regular build; its size and maximized state come back after a restart, but not its position.
* Moving tabs, secondary windows, focus, titles, popped-out option windows, and quitting with unsaved files and several windows open: passed.
* The regular build shows no tab menu and no _Pop out to its own window_ button.
* Speed: a debug build (`flutter run`) felt much slower than the regular release. The Multiwindow release build is fast.
* Fixed after these checks, each described in [section 7](#7-implementation-notes) or in the changelog: the tab menu, the places offered to a dragged tab, the size, title bar and place of popped-out windows, Esc and Delete with option windows open, and the main window's title.
* Not checked: `--ide_bridge` (test 17), and the two installers, which only the release workflow makes.

A Multiwindow build deletes the regular build's output, `build/windows/x64/runner`: Flutter takes it for the folder of an older version (`BuildArchitectureMigration`). To keep both, build the Multiwindow one first.

The macOS and Linux checks are in checklists of their own, [macOS](2026-12-22-multiwindow-macos-manual-tests.md) and [Linux](2026-12-22-multiwindow-linux-manual-tests.md), each deleted once its results are here.

#### Checks of earlier steps the user hasn't done yet

The user asked (2026-12-16) for this list, to do these checks here at the end. Keep it current: add each step's checks when they are skipped, and tick them (`[X]`) when done.

Each step names the commit to check it on (asked by the user on 2026-12-16): its own commit, where the step is as it was written. A later commit of the branch has the step too, but later steps may change it: step 7D removes the test panel, so the checks of steps 7A, 7B and 7C2's _Test popup_ need a commit before it. A step's own commit can't name itself: the next commit adds its hash here. To try a commit without touching the task's worktree: `git worktree add --detach ../mapiah-worktrees/check_<hash> <hash>`, then `flutter pub get` and `flutter run -d <platform> --flavor multiwindow` in it, and `git worktree remove` it afterwards.

* Step 1, the single window, through `runWidget` (commit 3985cf78):
  * [X] Windows: the Multiwindow build runs as one window and works as the regular build does.
  * [ ] macOS: the same (built in CI, not run by hand yet).
* Step 2, secondary windows (_Move to new window_ in the tab context menu, since step 5) (commit 4832727d; _Move to new window_ from 9f9b9e98 on):
  * [ ] a tab moves into a new window, the size of the window it came from;
  * [ ] in the new window: the canvas, dialogs, overlay windows and the file picker work;
  * [ ] closing the new window closes its tabs, asking about unsaved files, and _Cancel_ keeps the window and its tabs;
  * [ ] moving or closing the new window's last tab closes it;
  * [ ] the main window keeps working.
  * On Linux Wayland, Windows and macOS.
* Step 3, the main window's placement, close and quit (commit 63e40ba6):
  * [ ] closing the main window with unsaved files in a secondary window asks about them, and _Cancel_ keeps everything;
  * [ ] Cmd+Q and the Dock's Quit (macOS) and Alt+F4 (Windows) ask the same way;
  * [ ] the main window's size and maximized state come back at the next start;
  * [ ] no crash on quitting with secondary windows open.
  * On Linux Wayland, Windows and macOS.
* Step 4, activation, focus and titles (commit 6dd775b9):
  * [ ] clicking a file in the main window's tree that is open in a secondary window brings that window to the front, with its tab focused;
  * [ ] clicking into a window makes the next key act on that window's file (on macOS the first key used to go to the old window);
  * [ ] each window's title shows its active file, and only "Mapiah Multiwindow (experimental)" with no tab;
  * [ ] with `--ide_bridge`, the IDE's request to show a file brings Mapiah's window up.
  * On Linux Wayland, Windows and macOS.
* Step 5, the tab context menu (right click on a tab) (commit 9f9b9e98):
  * [ ] _Move to new window_, _Move to main window_ (secondary windows only) and _Move to window ▸_ (with another secondary window open) do what they say;
  * [ ] _Move to new window_ is disabled on the only tab of a secondary window;
  * [ ] `.th` and `.thconfig` tabs move between windows as `.th2` ones do, with their text, unsaved edits and undo history (`TODO.md`'s "th and thconfig files should also be detachable as the th2 ones");
  * [ ] the menu and the _Move to window ▸_ list open where the tab was clicked, in the right window;
  * [ ] the regular build, and the Multiwindow build under X11, open no menu.
  * On Linux Wayland, Windows and macOS (X11 for the last item).
* Step 6, drag out to detach (commit b8ebab5d):
  * [ ] dragging a tab and releasing it outside the window moves it into a new window;
  * [ ] Wayland: the release outside the window is reported at all (section 5's open question); if it isn't, drag out is left out on Wayland and the menu covers it;
  * [ ] releasing it on the tab bar still reorders, and releasing it elsewhere inside the window does nothing;
  * [ ] the only tab of a secondary window doesn't move when dragged out;
  * [ ] the known limitation of section 5: releasing a tab over another Mapiah window opens a new window, and doesn't move it into that one.
* Step 7A, the test panel (debug build of the Multiwindow build: `scripts/task_run.sh feat_detachable_tabs_phase3a_step1_multiwindow_flavor run --flavor multiwindow`; the picture-in-picture button in a window's app bar; commit 6554f646):
  * [ ] _Test panel: dialog window_ opens a window showing the active file and its selected elements count, which update when the tab or the selection changes in the workspace window;
  * [ ] its title bar moves it anywhere, another monitor included; whether its own close button is disabled, and that _Close_ closes it;
  * [ ] where it opens, and whether it stays above the workspace window when that one is clicked;
  * [ ] closing its workspace window closes it too; minimizing and fullscreen of the workspace window: what happens to it;
  * [ ] typing in _Type here_, and where the focus goes when it closes;
  * [ ] Windows only: the same with _Test panel: satellite window_, which should open to the right of the workspace window and move with it;
  * On Linux Wayland, Windows and macOS; the X11 fallback and the regular build show no button. Write the results into this plan: they decide step 7B's details, and a platform where they fail keeps today's overlay windows.
* Step 7B, panels on quit (with the test panel of step 7A open) (commit e0ce9f7f):
  * [ ] quitting Mapiah, by the main window's close button and by Ctrl+Q/Cmd+Q, closes the panel without a crash (macOS crashed when a window outlived the main one).
  * On Linux Wayland, Windows and macOS.
* Step 7C2, second-level windows of a popped-out panel (no button pops a panel out before step 7D; until then only the test popup can be checked; _Test popup_ on step 7C2's own commit, dde0178c; the rest on step 7D's commit, b81ba9de, or later):
  * [ ] _Test popup_ in the test panel: a popup opens next to the button (a satellite window on Windows); typing in its text field works; a click outside it closes it (popup); closing the test panel closes it too.
  * [ ] Where typing in the popup fails, write it here: that platform's `supportsSubPanels` becomes false and its second-level windows open inside the panel, which grows to fit them (not implemented yet; see question 5).
  * [ ] After step 7D: an option's choices and the element types opened from a row of a popped-out panel open next to that row, choosing one works, and they close with their panel, on a canvas click and when the option is tapped again; an option's text field (altitude, author) takes typing.
  * On Linux Wayland, Windows and macOS.
* Step 7D, the buttons (commit b81ba9de):
  * [ ] the option windows of question 1 have _Pop out to its own window_ in their title, the quick pickers and an option's choices don't; the regular build and Linux X11 show none;
  * [ ] popping out opens the window where the overlay window was (Windows) or where the system puts it (Linux Wayland, macOS), with the same title and content, which keeps working: choosing options, typing values, scrolling a long one;
  * [ ] _Put back in the drawing area_ returns it where it first opened; _Close_ closes it; a canvas click, Esc, a tab switch, moving the tab to another window and closing the file close it too;
  * [ ] its title bar moves it to another monitor; resizing it;
  * [ ] the help page's new section, EN and PT.
  * On Linux Wayland, Windows and macOS.
* Step 7E, keys (commit 17d32393):
  * [ ] with a popped-out panel active, drawing shortcuts act on its file: the zoom keys, the arrow keys panning, Ctrl+Z;
  * [ ] typing in a text field of the panel (an option's value) stays in the field and runs no shortcut;
  * [ ] keys typed in the workspace window after a click on the drawing go to the drawing as before.
  * On Linux Wayland, Windows and macOS.
* Steps 7C to 7E together, overlay windows outside the window (step 7F's list; on step 7F's commit, "docs: finish overlay windows outside the window", whose hash the next commit adds here, or later):
  * [ ] each of the eight types of question 1 pops out and back: element options, scrap options (from the project sidebar), line segment options and types, default options, the point, line and area types, images, snap targets;
  * [ ] a popped-out panel while its workspace window closes (it closes too), is minimized and goes fullscreen; a panel of a file in a secondary window;
  * [ ] the regular build and the Multiwindow build under Linux X11 show no _Pop out to its own window_ button.
  * On Linux Wayland, Windows and macOS.
* Step 7, release workflows (none has run yet) (commit d3dc796e; run the workflows on the branch's latest commit, which has it):
  * [ ] _Mapiah Linux_ by hand on the branch, with _Test only_: the `mapiah-appimage-…` artifact has both AppImages, and `Mapiah-multiwindow-…` starts the Multiwindow build and shows "Mapiah Multiwindow" in the menu once integrated;
  * [ ] Codemagic _Build MacOS test_ on the branch: both DMGs, each checked by `scripts/verify_dmg.sh`; `Mapiah Multiwindow.app` sits next to `Mapiah.app` in Applications;
  * [ ] _Mapiah Windows release_ (it publishes even when started by hand, to the release of its simulated tag: delete that release and tag afterwards): both installers; installed together, each has its own folder, Start menu entry and uninstaller, and uninstalling the Multiwindow one leaves Mapiah's file associations;
  * [ ] _Mapiah macOS release_ by hand: both DMGs in the `mapiah-macos` artifact;
  * [ ] the test workflows (`windows-tests.yml`, `macos-tests.yml`, Codemagic _Test MacOS_) run `scripts/test_multiwindow.sh` after the suite.
  * On Linux Wayland, Windows and macOS.

## 4. Tests

Test first, per fix and per behavior, as in phase 1.

**Unit and widget tests** (regular build, fake host as in `t4058`):

* `addFileTab` and `setActiveTab` call the host's `activate` on the file's window when it isn't the active one, and not otherwise.
* The tab context menu:
  * shows the three items with a multi-window fake host, and _Move to main window_ only in a secondary window;
  * doesn't open with `MPSingleWindowHost`;
  * each item calls the model as step 5 says.
* Releasing a dragged tab outside the window calls `detachFileTab` with a multi-window fake host, and does nothing with `MPSingleWindowHost`. Releasing it on the tab bar still reorders.
* `MPWindowPlacementController` over a fake `MPPlatformWindow` with `canSetPosition == false`: the size and maximized state are restored and saved, and the position isn't.
* `buildMapiahMaterialApp` builds the app with the given navigator key and home.
* The X11 check (decision 6) picks the single-window path, from a given environment.

**Multiwindow tests** (`flutter test --flavor multiwindow`):

* A test that fails to compile if `isWindowingEnabled`, `WindowController`, `Window`, `ViewCollection` or `runWidget` disappear or change signature. Then a Flutter upgrade that breaks them fails `flutter analyze` and `flutter test`, not users.
* `mpMultiWindowBuild` is true under the flavor, and false without it (in the regular suite).
* `MPFlutterWindowHost`'s activation listener, against a fake `WindowController`-like listenable: activating a window makes it the active window and raises its `focusRequest`.

**Manual checklist** (step 8), on each platform:

* start, quit, start again: size and maximized state come back;
* detach by the menu and by dragging out; move back with _Move to main window_ and _Move to window ▸_;
* closing a secondary window with and without unsaved files; _Cancel_ keeps it;
* quitting from the main window, by its close button, Cmd+Q or Alt+F4 and the Dock or taskbar, with unsaved files in a secondary window;
* dialogs, the settings page, the properties page, overlay windows and the file picker opening in the window they belong to;
* keyboard focus and shortcuts following the clicked window, from the first key;
* clicking a tree row of a file open in another window brings that window up, focused;
* copy in one window and paste in another; undo after moving a tab;
* window titles follow the active file;
* Linux X11: the Multiwindow build runs as one window and shows the notice once.

## 5. Risks and open questions

* **No drag between windows (known limitation, 2026-12-16).** A tab can't be dragged from one window into another. A Flutter drag belongs to the view it started in: the other windows' tab bars never see it. Worse, releasing a tab over another Mapiah window counts as a release outside its own window, so it opens a new window instead of joining that one. Moving a tab into an existing window goes through the tab context menu (_Move to main window_, _Move to window ▸_). Fixing it needs each window's place on the screen, which `WindowController` doesn't give and Wayland doesn't tell at all. **To do later:** study whether there is any way to do it (for example a drag the platform carries between windows, or the windows' positions where the platform gives them, Windows, macOS and X11), and whether a release over another window can at least be told apart from one over the desktop.
* **Drag out on Wayland.** Whether Flutter reports the release of a drag that left the window depends on the compositor's implicit pointer grab. Step 6 checks it; the menu works either way.
* **The macOS main menu nib.** Pointing `NSMainNibFile` at a build setting is the plan; if Xcode doesn't expand it in `Info.plist`, the fallback is a second `Info.plist` for the `multiwindow` configurations (`INFOPLIST_FILE`).
* **Codemagic build minutes.** The second macOS build roughly doubles the release job's time.
* **Plugins that assume one view.** Phase 2 found `window_size`. Step 2's manual check runs every plugin call that targets "the" window: `file_picker`, `url_launcher`, `window_manager` (no longer initialized), telemetry's window manager detection (`mp_telemetry_controller.dart`).
* **The experimental API changes in a Flutter upgrade.** The compile-time test catches removals; behavior changes need the manual checklist, which `packaging/README.md` asks for after each upgrade.

## 6. Files

New:

* `lib/src/multi_window/mp_multi_window_main.dart`: the `runWidget` startup path.
* `lib/src/multi_window/mp_flutter_window_host.dart`: `MPFlutterWindowHost`.
* `lib/src/multi_window/mp_multi_window_root.dart`: `MPMultiWindowRoot`.
* `lib/src/multi_window/mp_window_controller_platform.dart`: `MPWindowControllerPlatform`.
* `macos/Runner/Base.lproj/MainMenuMultiWindow.xib`; the `multiwindow` scheme and configurations in `macos/Runner.xcodeproj`.
* `AppImageBuilder-multiwindow.yml`.
* Tests: the activation, menu, drag-out and placement tests, and the multiwindow API test.

Changed:

* `lib/main.dart`, `lib/src/constants/mp_constants.dart`.
* `lib/src/controllers/mp_general_controller.dart` (activation in `addFileTab`/`setActiveTab`), `mp_window_placement_controller.dart` (if `MPPlatformWindow` needs to grow).
* `lib/src/widgets/mp_workspace_window_widget.dart` (context menu, drag out).
* `lib/l10n/*.arb` and the generated localizations.
* `linux/CMakeLists.txt`, `linux/my_application.cc`, `windows/CMakeLists.txt`, `windows/runner/CMakeLists.txt`, `windows/runner/main.cpp`, `macos/Runner/AppDelegate.swift`, `macos/Runner/Info.plist`, `macos/Runner/Configs/*`.
* `.github/workflows/linux.yml`, `windows.yml`, `macos.yml`, `windows-tests.yml`, `macos-tests.yml`, `codemagic.yaml`, `packaging/windows/mapiah.iss`.
* `release-targets.md`, `packaging/README.md`, `CHANGELOG.md`.

## 7. Implementation notes

Where the implementation differs from the steps above, or adds to them.

**Step 1** (2026-12-13):

* `mpRunMultiWindowApp` keeps both handlers of the regular build's `AppLifecycleListener`: `onExitRequested`, and `onResume`, which rechecks the project's missing files and reached `main` after this plan was written.
* Until step 3, the main window's quit goes through a small handler in `mp_multi_window_main.dart`: it asks `MPUnsavedChangesGuard.confirmDiscardAll` once, however the quit comes, then ends the auto save session. The window always opens at `mpMultiWindowMainWindowSize`, and its size isn't saved.
* The main window's `WindowController` is created without a title; the tabs page sets it on its first build, so no title is hardcoded.
* `MapiahApp`'s `MaterialApp` is the widget `MPMaterialAppWidget` (`lib/src/widgets/mp_material_app_widget.dart`), not a function in `main.dart`, so it can be tested.
* The X11 check is `MPMultiWindowAux.canShowMultipleWindows`; `MPMultiWindowAux.isSingleWindowFallback` tells the tabs page to show the notice.
* `flutter test --flavor multiwindow` gives the flavor to Dart (`appFlavor`), checked on Linux.
* Checked on Linux only: the Multiwindow release builds, with the runner's `MAPIAH_MULTI_WINDOW` code. The Windows runner and the macOS project, edited by hand, are still to build.
* The About dialog doesn't say "experimental" yet.

**Step 2** (2026-12-16):

* `MPFlutterWindowHost` creates native windows through an injectable `MPWindowControllerFactory`, so `t4110` tests it with fake `WindowController`s, in the regular test suite.
* A new window takes the active window's size, or the main window's when the active one isn't shown yet: `detachFileTab` makes the new window active before it asks the host to open it, so a tab detached from a secondary window takes the main window's size. The default is `mpMultiWindowMainWindowSize`.
* The title is the fixed "Mapiah Multiwindow (experimental)" until step 4 adds the active file's name.
* `destroy` forgets the window and destroys its native window unless the system already did; the secondary window delegate's `onWindowDestroyed` only forgets it, so a window destroyed by the system isn't destroyed twice. Such a window stays in the model.
* The temporary _Move to new window_ is in the app bar too, not only in the compact menu, since the compact menu shows only in narrow windows. Both show in debug builds whose host shows several windows, with a tab. Its string, `mpMoveToNewWindow`, is the one step 5's menu item uses.
* Merging `main` brought the IDE bridge: it starts in the Multiwindow build too, but there its `window/focus` doesn't raise the window, since `window_manager` isn't initialized. Step 4 can raise it through `MPWindowHost.activate`.
* Not checked by hand by the user on any platform yet: on 2026-12-16 the user couldn't test it and asked to go on, leaving the check of step 2 to step 8's manual checklist.

**Step 3** (2026-12-16):

* `MPWindowControllerPlatform` (`lib/src/multi_window/mp_window_controller_platform.dart`) gets its display bounds from Flutter's `PlatformDispatcher.displays`, at the origin and in logical pixels, not from `screen_retriever`, so the Multiwindow build uses no window plugin. Only their sizes matter, since `canSetPosition` is false.
* `hide` does nothing: `WindowController` can't hide a window, and the windows are destroyed right after.
* The main window's delegate, `MPMainWindowDelegate`, sends its close button to the placement controller's close handler, and its `onWindowDestroyed` exits the application once, also when the system destroys the window.
* The saved size goes into the main `WindowController`'s constructor (`initialSizeFor`); a maximized window starts at `mpMultiWindowMainWindowSize` and `initialize` maximizes it. The step 1 quit handler is gone.
* The tests use a shared fake, `test/auxiliary/mp_fake_window_controller.dart`.
* Not checked by hand by the user yet, as step 2.

**Step 4** (2026-12-16):

* `MPGeneralController.addFileTab` and `setActiveTab` share `_activateWindowIfInactive`, which calls `MPWindowHost.activate` only when the file's window wasn't the active one.
* `MPFlutterWindowHost` listens to each shown `WindowController` and acts when `isActivated` turns true; the listener and the title reaction go when the window is forgotten.
* Titles: the new string `appTitleMultiWindowWithFile` ("`{fileName}` — Mapiah Multiwindow (experimental)"), with the file name and its extension, since a `.th` and a `.th2` file can share a name. `MPLocator.appLocalizations` is only set by the main window page's first build, so the host starts following titles at the page's first `setTitle` call, whose title it doesn't use; each later call refreshes that window's title, so the main window follows a language change at once, and a secondary window at its next tab change.
* The IDE bridge's `window/focus` raises the active window through `MPWindowHost.activate` in the Multiwindow build (step 1's merge of `main` left it doing nothing there).
* Not checked by hand by the user yet; its checks are in step 8's list.

**Step 5** (2026-12-16):

* The menu is the project tree rows' context menu, `THProjectTreeRowContextMenuWidget`, around the tab. _Move to window ▸_ is a `SubmenuButton`: hovering it opens the list of the other windows next to the menu. Until 2026-12-22 both were `showMenu`s, which have no submenus, so the list replaced the menu.
* The windows in that list: the main window as "Main window" (new string `mpMainWindow`), the others by their active file's name, as their titles show them.
* New strings `mpMoveToMainWindow`, `mpMoveToWindow` and `mpMainWindow`, EN/PT; step 2's `mpMoveToNewWindow` is the first item.
* Step 2's debug-only button and compact menu item are gone, and `t4111`, which tested them, became `t4113`, the context menu's test.
* Not checked by hand by the user yet; its checks are in step 8's list.

**Step 6** (2026-12-16):

* The tab's `Draggable` uses `onDraggableCanceled`, called when no `DragTarget` (the tab bar's) accepted the release; its offset is the drag feedback's top-left corner, in global coordinates, close enough to the pointer. A release outside `View.of(context)`'s logical size calls `detachFileTab`.
* As the menu's _Move to new window_, the only tab of a secondary window doesn't move: it already has a window of its own.
* Whether Wayland reports a release outside the window is still open (section 5); it is in step 8's list.
* Not checked by hand by the user yet; its checks are in step 8's list.

**Step 7** (2026-12-16):

* **A Multiwindow failure doesn't hold back the release.** In the release workflows, the Multiwindow build's tests, build and packaging may fail (`continue-on-error` on GitHub, `ignore_failure` on Codemagic); the release is then published with Mapiah's files only, and a warning in the run. This automates `packaging/README.md`'s "release without the Multiwindow files". The test-only workflows still fail on a Multiwindow test failure.
* **`scripts/test_multiwindow.sh`** runs the tests that need the flavor: `t4172_mp_multi_window_build_test`, `t4159_mp_multi_window_api_test`, `t4110` and `t4112`, listed by name, since the plan's `t40*multi_window*` pattern misses the last two.
* **Linux:** `packaging/linux/appimage/make_multiwindow_recipe.sh` writes `AppImageBuilder-multiwindow.yml` from `AppImageBuilder.yml` during the workflow, instead of a second recipe in the repository that would drift apart: it changes the bundle folder, the name (`Mapiah-multiwindow`) and the `.desktop` file's `Name` ("Mapiah Multiwindow"), and fails if any of them isn't found exactly once. Both AppImages keep the application ID `org.mapiah.mapiah`, which the Multiwindow build's GTK application also uses.
* **Windows:** `mapiah.iss` takes `/DMultiWindow` and `/DBuildDir`: the Multiwindow installer is named "Mapiah Multiwindow", which also makes its `AppId` (Inno Setup's default, the name), folder and Start menu group its own. It registers no file associations: both builds' executables are `mapiah.exe`, so their `Applications\mapiah.exe` keys would be shared, and uninstalling one would remove the other's. Its installer is a step of its own, so its failure doesn't stop Mapiah's.
* **macOS:** `scripts/create_dmg.sh` makes either DMG, shared by `macos.yml` and `codemagic.yaml` (it writes appdmg's layout file itself, so `appdmg.json` is gone); `scripts/verify_dmg.sh` checks whichever app the DMG holds. Codemagic's _Test MacOS_ also runs the Multiwindow tests.
* Not run yet: none of the workflows ran with these changes; their checks are in step 8's list.

**Step 7A** (2026-12-16):

* `MPFlutterWindowHost` shows panels besides workspace windows: `openTestPanel`, `closePanel`, `closePanelShownIn` and `panels`; an `MPFlutterPanel` is a modeless `DialogWindowController` (no parent) or, on Windows (`supportsSatellitePanels`), a `SatelliteWindowController` whose parent is its owner's window, opened to its right. The native windows come from injectable factories, as the workspace windows' do, and tests give fakes (`MPFakeDialogWindowController`, `MPFakeSatelliteWindowController`). Closing the owner window closes its panels first.
* `MPMultiWindowRoot` renders each panel with `DialogWindow` or `SatelliteWindow` around an `MPMaterialAppWidget` of its own.
* **The test panel isn't the default options window**, as this step first said: an overlay window's widget is a `Positioned` panel placed in the drawing area's coordinates, which only step 7C separates from its content. The test panel (`MPTestPanelWidget`) checks the same things: content observed from another window (the active file and its selection), typing, focus and closing. The debug-only `MPTestPanelButton` in the workspace window's app bar opens it; step 7D removes both, with their `mpTestPanel…` strings.
* Tests: `t4110` (panels in the host), new `t4114` (the button and the panel).
* Not checked by hand by the user yet; its checks are in step 8's list.

**Step 7B** (2026-12-16, before the user's checks of step 7A, at the user's choice, assuming the window kinds work):

* `MPWindowHost` gets `supportsDetachedPanels` and `openPanel(owner, title, size, anchorRect, builder, onClosed)`, which returns an `MPPanelHandle`. `MPSingleWindowHost`: false, and `openPanel` throws. `MPFlutterWindowHost`: a satellite window on Windows, a modeless dialog window elsewhere; its `MPFlutterPanel` is the handle.
* **`onClosed`** is called once when the panel goes away by itself (its owner window closing, the system closing it, a panel's own close button through `closePanelShownIn`), not when it is closed through its handle: the overlay window controller of step 7C closes it through the handle when it hides the overlay window, and needs `onClosed` only to learn that it is gone.
* **Where a satellite opens:** with an `anchorRect` (step 7C gives the overlay window's place in the drawing area), its top left corner at the anchor's; without one (the test panel), to the right of its owner window. A modeless dialog window opens where the system puts it.
* **Quitting** destroys the panels with the secondary windows, before the main window (`MPWindowControllerPlatform.closeApplication`, now over `BaseWindowController`s).
* **Close buttons on macOS** (2026-12-23): on the user's Mac, a click on the main window's red button only quit Mapiah once the mouse moved. The system calls Dart for the click through FFI, outside Flutter's event loop, whose microtasks, such as what follows an `await`, only run after its next event. `MPMultiWindowAux.runForWindowEvent` starts the close from a timer, which is such an event, for the main and the secondary windows. Quitting also hides Mapiah first (`NSApp.hide`).
* **The active window on macOS** (2026-12-23): Flutter's macOS `WindowController` doesn't notify its listeners when its window is activated (Flutter 3.50.4), so `MPGeneralController.activeWindow` kept the window Mapiah itself had last activated. On the user's Mac, the unsaved changes question opened behind the main window: its file's window was taken as already active. `MPFlutterWindowHost` now also checks the windows on `didChangeViewFocus`, which macOS does send, and the question always brings its window to the front.
* Tests: `t4058` (the single window host), `t4110` (`openPanel`, the kinds, `onClosed`), `t4112` (quitting with a panel).

**Step 7C** (2026-12-16):

* `TH2FileEditOverlayWindowController` gets `poppableOverlayWindowTypes` (question 1's eight types; a static of `TH2FileEditOverlayWindowControllerBase`, since MobX's class alias doesn't expose statics), `canPopOut(type)`, `isPoppedOut(type)`, `popOutOverlayWindow(type, rect:, title:)` and `putBackOverlayWindow(type)`. Step 7D's button gives `rect` (the overlay window's place in the workspace window) and `title`.
* **One widget, two places:** popping out removes the type's `OverlayEntry` from the drawing area's `Overlay` and opens a panel whose builder calls the same entry's builder inside an `MPPoppedOutOverlayWindowScope`. The `OverlayEntry` stays in `_overlayWindows`, so everything that looks at the open overlay windows (auto-dismiss, `overlayWindows`, the active window) sees no difference. In that scope `MPOverlayWindowWidget` builds its content filling the panel (title and children, scrolling), with no `Positioned`, clamping or right-button drag; the system's title bar moves the panel.
* **Closing:** `_hideOverlayWindow` takes the window off the screen through `_removeOverlayWindowView`, which closes the panel of a popped-out one instead of removing its entry, so the auto-dismiss, `clearOverlayWindows` (a tab switch, a tab moved to another window, a file closed) and the other hides close the panel. A panel gone by itself (`onClosed`, e.g. its workspace window closed) hides its overlay window. The next show opens it in the drawing area again (question 3); showing it while popped out only makes it active.
* **Putting back** closes the panel and inserts the entry in the drawing area again: a new `MPOverlayWindowWidget` state, so it opens where the overlay window first opened, not where it was before popping out.
* `plaTypes` opened for another element replaces a popped-out one in the drawing area.
* **Second-level windows** (step 7C2) opened from a row of a popped-out panel: `MPInteractionAux.getWidgetRectFromContext` returns null for a widget in the scope, as it isn't under the drawing area, so they open at the drawing area's center for now.
* Nothing calls `popOutOverlayWindow` yet: step 7D adds the button.
* Tests: `t4115` (new): which types pop out, popping out and putting back, the panel's content without the frame, auto-dismiss, `clearOverlayWindows`, a panel closed by itself, the next show in the drawing area.

**Step 7C2** (2026-12-16, question 5):

* `MPWindowHost` gets `supportsSubPanels` and `openSubPanel(parent, anchorRect, builder, onClosed)`; `MPSingleWindowHost`: false, and it throws. `MPFlutterWindowHost` opens a satellite window of the parent panel's window on Windows (of `mpSubPanelMaxSize` at first; since 2026-12-22 it fits its content, see _Panels that stay in place and lists that fit their content on Windows_) and a `PopupWindowController` elsewhere (new `MPPanelKind.popup`, shown with `PopupWindow`, constraints up to `mpSubPanelMaxSize`, fitting its content). Both are placed with the sub-panel's left edge's middle at the anchor (`WindowPositioner(parentAnchor: center, childAnchor: left)` on a zero-size rect at the row's edge), as the second-level windows open in the drawing area (`centerLeft`).
* A sub-panel is an `MPFlutterPanel` with a `parentPanel`; forgetting a panel closes its sub-panels first, calling their `onClosed`, so a panel closed by any path takes its second-level window along.
* **The opener:** `MPPoppedOutOverlayWindowScope.typeOf(context)` (no dependency, for tap handlers) tells a row of a popped-out panel; the four places that open second-level windows (`MPOptionsListBuilderMixin.onOptionSelected`, the scrap and line segment options widgets, `MPPLATypeWidget`) pass it as `fromPoppedOutType` to `performToggleOptionShownStatus`/`performToggleShowPLATypeOverlayWindow`, down to `showOptionChoicesOverlayWindow`/`showPLATypeOverlayWindow`. `MPInteractionAux.getWidgetRectFromContext` measures a widget in that scope in its own window, ignoring the drawing area ancestor, so the anchor is in the panel's window.
* The overlay window controller opens the second-level window as a sub-panel of `fromPoppedOutType`'s panel (`_showSecondLevelOverlayWindow`), kept in `_poppedOutPanels` like a popped-out panel, so hiding it closes the sub-panel and a sub-panel gone by itself (a popup clicked outside) hides it. Where the host shows no sub-panels, it opens in the drawing area at its center, since the row's position is in the panel's window; the panel growing to fit it (question 5's fallback) waits for a platform where step 7A's popup check fails.
* The test panel gets _Test popup_ (`MPTestPanelPopupButton`, string `mpTestPanelPopup`, removed with the test panel in step 7D), which opens a sub-panel with a text field next to it.
* Tests: `t4058` (the single window host has no sub-panels), `t4110` (sub-panels: popup off Windows, satellite on Windows, closed with their panel, closed by themselves), `t4114` (the _Test popup_ button), `t4115` (second-level windows opened from a popped-out panel: as a sub-panel at the row, hidden and closed together, in the drawing area without sub-panels or when opened from it).

**Popped-out windows on macOS** (2026-12-23, after the user's tests of step 8):

* **Second-level windows are dialog windows, not popups**, which changes question 5's answer for macOS. The popups didn't show in the user's tests, for a cause not found, and couldn't have worked: Flutter's macOS popup window returns `NO` from `canBecomeKeyWindow`, so nothing can be typed in one (Flutter 3.50.4). They are kept above their panel, and don't close on a click outside them, as on Windows. Linux keeps the popups, not tested by hand yet.
* **Placing them:** `MPMacOSPanelPlacer` asks `AppDelegate.swift`, over the channel `org.mapiah.mapiah/panel_windows`, to move the `NSWindow`s: a popped-out window's content to where the overlay window was, a second-level window next to its row, both kept on the screen. This is what decision 2 says Dart can't do.
* **Fitting them:** on macOS Flutter drops the constraints of `DialogWindowController.shrinkWrap`, so it doesn't fit its content. `MPMeasuredPanelWidget` measures the content and the runner resizes the window, invisible until the first time.
* **Openers:** the overlay window controller remembers which overlay window opened each second-level one (`openerType`), and hides it with its opener, on every platform. The line segment types, which step 7C2 left out, now also open as a sub-panel.
* Tests: `t4110` (placing, the sub-panel's kind and size), `t4115` (measuring, closing with the opener, the line segment types). The Swift code is only tested by hand.

**Step 7D** (2026-12-16):

* **Which window:** the factory puts every overlay window it creates inside an `MPOverlayWindowTypeScope` with its `MPWindowType`, so `MPOverlayWindowWidget`, which didn't know its type, can offer the buttons without a change in its 36 callers.
* **In the drawing area:** the title row gets _Pop out to its own window_ (`Icons.open_in_new`, key `MPOverlayWindowPopOutButton`) for `poppableOverlayWindowTypes` where `mpWindowHost.supportsDetachedPanels`. It pops out with the overlay window's rect in the workspace window (its `Material`'s `localToGlobal`) and its title. The right-button drag stays on the title text only.
* **In a panel:** the title row gets _Put back in the drawing area_ (`Icons.input`, `MPOverlayWindowPutBackButton`), but in a second-level window (the controller's new `isSubPanel(type)`, from `_subPanelTypes`), and _Close_ (`Icons.close`, `MPOverlayWindowCloseButton`, string `buttonClose`), which hides the overlay window: it stands in for the modeless dialog's disabled close button.
* New strings `mpOverlayWindowPopOut` and `mpOverlayWindowPutBack` (EN/PT); constant `mpOverlayWindowTitleButtonIconSize`.
* **The test panel is gone:** `mp_test_panel_widget.dart`, its app bar button, its eight `mpTestPanel…` strings, `MPFlutterWindowHost.openTestPanel` and `t4114`. The host tests of step 7A's panel kinds now open panels through `openPanel`.
* Help pages (EN/PT): _Options in a window of their own_, under _Element options_. The help has no Multiwindow part, so the section names the build.
* Tests (`t4115`, not `t4114` as planned, since its fake host already shows panels): the pop out button only where the host shows panels, popping out at the overlay window's rect, the panel's put back and close buttons and what they do, and a second-level window without put back.

**Step 7E** (2026-12-16, question 4):

* A panel's content (popped-out panel or second-level window) is wrapped in `MPPanelKeyForwardingWidget`, a `Focus` with `autofocus` that sends the key events bubbling up to it to the file's `stateController`, as `MPListenerWidget` does in the drawing area: down, repeat and up events; nothing while a text field has the focus (`MPInteractionAux.isTextInputFocused`); the arrow keys marked handled, the rest ignored. Keys the panel's own widgets use (a text field, a focused button) stop there first, since they are below it.
* Escape, forwarded, does what it does in the drawing area (deselect, back to the select state), so the panel needs no Escape of its own. It didn't close the overlay windows, neither there nor in a panel, as this plan assumed; since 2026-12-22 `TH2FileEditStateController.onKeyDownEvent` closes them, and only that: the next Escape does what it does in the drawing area's state. Escape in a panel closes it too when a click on the canvas doesn't (snap targets). Delete and Backspace aren't forwarded, at the user's choice: they would delete the drawing's selected elements. For the same reason they do nothing while an option window is open in the drawing area; with it popped out, they still delete when the main window has the focus.
* Nothing is remembered (question 3): step 7C already opens the next overlay window of the type in the drawing area.
* The overlay windows' own `onKeyDownEvent`/`onKeyUpEvent` fields of `MPOverlayWindowWidget` are set by no caller, so there was nothing to call before the canvas handler.
* Tests (`t4115`, not `t4114`, removed in step 7D): Escape pressed in a panel takes the file from adding points back to the select state; with a text field of the panel focused, it doesn't.

**Step 7F** (2026-12-16): `CHANGELOG.md` gets a _New features_ entry for popping option windows out in the Multiwindow build, `TODO.md`'s "Overlay dialogs should be draggable outside the main Mapiah Window" is done, and step 8's list gets the checks of steps 7C to 7E together. The grown panel of question 5's fallback is still to do, should a platform fail step 7C2's popup check.

**The size of the panels** (2026-12-22, after the user's checks on Windows):

* A popped-out overlay window's panel no longer has just the overlay window's size in the drawing area. `MPOverlayWindowWidget._panelSize` adds room for the panel's second title button (_Put back_ and _Close_ instead of _Pop out_), the height of the content that the drawing area was too low to show, and `mpPanelSizeRoundingMargin`, since Windows drops the fraction of a pixel. Only the screen limits it (`mpPanelScreenMargin`), at the user's choice.
* The satellite windows are kept on the screen's work area by their positioner's constraint adjustment (moved, then resized).
* Second-level windows opened from a panel keep `mpSubPanelMaxSize`.
* Tests: `t4115` shows each of the eight types' panels at its size in whole pixels, at three pixel ratios, without overflow or scrolling.

**The tab context menu and other windows** (2026-12-22, after the user's checks on Windows): a click in another window left the menu open, since a menu only sees the clicks of its own window. `THProjectTreeRowContextMenuWidget` closes it when its view loses the focus (`didChangeViewFocus`, sent by the Windows and macOS engines). Flutter's Linux embedder never sends it (2026-12-23, the user's test 10 of step 8), so there the menu closes when the host says the system deactivated its window (`MPWorkspaceWindowController.isActivatedBySystem`), or when the app becomes inactive, for a build with a single window. Tests: `t4113`, `t4110`.

**Panels without the system's title bar on Windows** (2026-12-22, asked by the user):

* Flutter's multi-window API has no option for it on Windows, so `MPWin32PanelFrame` (`dart:ffi`, `user32.dll`) takes the title bar off a satellite window right after its creation, before it shows: `WS_CAPTION` and the system buttons out, `WS_POPUP` in, and the window resized to keep its content's size. The resize border stays. If Windows refuses it, the window keeps its title bar.
* `MPPanelHandle` gets `isMovedByContent`, `startMove` and `move`: the title of such a panel's title row moves its window, which follows the mouse in the screen's pixels.
* Dialog panels (Linux and macOS) kept their title bar until 2026-12-23 (see below).
* Tests: `t4160` (new, only on Windows, on a real hidden native window), `t4110` and `t4115`.

**Panels without the system's title bar on Linux and macOS** (2026-12-23, asked by the user):

* **Linux:** `MPGtkPanelFrame` turns off the window's decorations with Flutter's own `setDecorated`. That isn't enough on Wayland, where GTK still asks KDE for a title bar, so it also calls GTK's `gdk_wayland_window_announce_csd`. The desktop moves and resizes the window (`beginMoveDrag`, `beginResizeDrag`), as Wayland lets no program do it. The move starts with the press on the title: started with the first movement, the window stayed behind the mouse. Such a window has no borders at all, so `MPPanelBorderWidget` gives it a thin line, and edges and corners that resize it.
* **macOS:** `MPMacOSPanelFrame` asks `AppDelegate.takeTitleBarOff`, already used for the sub-panels, which hides the title bar and its buttons and lets the content fill the window (`fullSizeContentView`). The window stays a titled one: the first version left it only the resizable style, but on the user's Mac the title bar was still there, as macOS said that such a window can't take the keyboard and the code then put the bar back. The window follows the mouse, as on Windows, with `startMovingPanel` and `movePanel`; `isMovable` is off, so that the hidden title bar doesn't move it too. Flutter only follows the mouse over the window with the keyboard, so `followMouseWhenInactive` widens that for these windows: otherwise the pointer didn't change over the title while the user typed in an attached window.
* Tests: `t4171` (new) and `t4110`. The native part was tried by hand on KDE with Wayland; not yet on GNOME or macOS. X11 has no popped-out windows.

**Panels that stay in place and lists that fit their content on Windows** (2026-12-22, asked by the user):

* Flutter's engine moves a satellite window along with its parent (`HostWindowSatellite::OnParentMoved`), with no option to leave it. `windows/runner/panel_move_filter.cpp`, only in the Multiwindow build, sees the messages of every window Flutter creates and takes the move out of those requests (`WM_WINDOWPOSCHANGING`), known by their exact `SetWindowPos` flags. It is in the runner, not in Dart, as a window procedure can be called when no Dart code can run.
* These moves pass: the first placement (the window is still hidden), a move or resize by the system's frame, and `MPWin32PanelFrame.move` (marked with `SWP_NOOWNERZORDER`). Sub-panels stayed in place too when their panel moved, until 2026-12-23 (see below). Check the flags again when Flutter is upgraded: if the engine changes them, they follow again.
* A sub-panel is created with `SatelliteWindowController.shrinkWrap`: the window always has its content's size, limited by the screen, as some choices show more fields. For that it can't be resized by the user: Flutter stops following the content of a resizable window after its first frame. It has a thin line around it instead of the border that resizes. A whole app takes all the room it can, so `MPContentSizedPanelWidget` gives it its content's size, also in the popups of Linux and macOS.
* Tests: `t4110`, and `t4115` with the list of every option type. The filter has no test in the repository, which has none for the runner's C++ code.

**Second-level windows attached to their panel** (2026-12-23, asked by the user, for every platform): a second-level window is not a separate window from the one it was opened from. It opens next to the clicked row and may go past the panel's edge, but it has no title bar, can't be moved by itself and moves with its panel. This replaces question 5's "which the user can move" on Windows.

* **Linux:** nothing to change: a popup is already like that.
* **Windows:** still a satellite window without a title bar, but its content no longer moves it (`MPFlutterPanel.isMovedByContent` is false for a sub-panel), and `panel_move_filter.cpp` lets through the engine's moves of a window whose owner has an owner too: a sub-panel's owner is its panel.
* **macOS:** still a child dialog window, which moves with its parent. `AppDelegate.takeTitleBarOff` hides its title bar as it does the panel's, and it loses the resizable style, so the user can neither move nor resize it.
* Tests: `t4110`. The C++ and Swift code is only tested by hand.

**The size of the screen on Linux** (2026-12-23, after the user's test 2 of step 8): the main window always came back maximized on a screen with scale 2. Flutter's Linux embedder fills `Display.size` with GDK's logical size, not with physical pixels as on Windows and macOS, and dividing it by the scale halved the screen, so the saved size didn't fit. `MPDisplayAux.logicalSize` handles the difference, for the main window's size and for the limit of the panels' size. Should Flutter change its Linux embedder, it must follow. Tests: `t4164`.

**A key that closes its own window on Linux** (2026-12-23, after the user's test 31 of step 8): Ctrl+Z in a popped-out option window undid the change, which closed the window, and then Mapiah crashed (`SIGSEGV` in `g_type_check_instance_cast`).

* It is a bug of Flutter's Linux embedder, still in 3.50.4: the callback of `handle_key_event` (`fl_view.cc`) uses the view before it checks whether the view was destroyed, when its memory may be freed. It depends on what the memory holds by then, so it doesn't always crash.
* `MPGtkWindowCloser.destroy` keeps the closed view in memory for 5 seconds. Every window Mapiah closes goes through it. Remove it once Flutter fixes the callback.
* To repeat it every time without the fix, start the app with `MALLOC_PERTURB_=165`, which overwrites freed memory. Tests: `t4110`, only for the way the windows close; the crash itself was tried by hand.

**The place of the panels on Linux** (2026-12-23, asked by the user): KWin opened the panels in a corner of the screen, as they had no parent.

* `MPGtkPanelParent` calls GTK's `gtk_window_set_transient_for` with the owner's window, through `dart:ffi`: Flutter's `DialogWindowController` only takes a parent together with making the window modal. KWin then centers the panel over its owner and keeps it in front of it.
* The exact place, where the overlay window was, isn't possible on Wayland for a window the user can move. Looked at: `xdg_popup` (exact, but attached to its parent and without a way to drag it), layer shell (needs the window's own position, which Wayland doesn't tell, and isn't in GNOME), `xdg-session-management` (only restores earlier places), `xx-zones` (would do it, but is experimental and KWin 6.8 doesn't have it) and XWayland (exact, but it gives up native Wayland, such as sharp fractional scaling). Look at `xx-zones` again once desktops have it.
* Tests: `t4110`.

**Panels above their window on macOS** (2026-12-23, asked by the user): a click on the main window's title bar put it in front of its panels, as Flutter's modeless dialog windows have no parent. `AppDelegate.attachWhenShown` makes the panel a child window of its owner's (`addChildWindow`) once it shows. So it also moves with its owner, unlike on Windows. The other way looked at, putting the panels back in front after each click on their owner, would leave them in place, but they could flicker.

**The smallest size of a window** (2026-12-23, asked by the user): the project panel overflowed in a window less than about 160 high.

* `MPMultiWindowAux.windowConstraints` (`mpMinWindowSize`) for the main and secondary windows, `panelConstraints` (`mpMultiWindowMinPanelSize`) for the dialog panels. Satellites and popups fit their content instead.
* Flutter asserts that a window is created with a size within its constraints, so a smaller one, such as a size saved before, is enlarged to them first.
* A panel can be narrower than its content, as options have rows of a natural width: `MPOverlayWindowWidget` then scrolls sideways too, except in a sub-panel, which fits its content.
* A wide project panel gives way in a narrow window (`MPWorkspaceWindowWidget`), as in the regular build.
* Checked on Linux in the real app; not yet on Windows and macOS. Tests: `t4112`, `t4115`, `t4057`.

**The sub-panels and other programs on Linux** (2026-12-23, asked by the user): KWin keeps a popup in front of every program's windows, also of one that covers the panel it belongs to. The user wants it covered, not closed, as closing it would lose a value being typed.

* The host hides the popups while no window of their group (the workspace window and its panels) is active, after `mpPopupHideDelay`, and shows them again with one. A popup never is the active window: its panel stays so, also while something is typed in the popup.
* `MPGtkPopupVisibility` hides and shows the window through GTK (`dart:ffi`), which keeps its view and content. Shown again, it asks for its place anew, and its `FlView` is unmapped and mapped: Flutter's `fl_view_renderer_subsurface.cc` looks for the window's new Wayland surface when the view is mapped, before GTK made it, and the popup stayed black.
* Tests: `t4110`.

**The first frame of a window on Linux** (2026-12-23, after the user's test 4 of step 8): a new window is laid out in a single physical pixel before GTK gives it its size, and a secondary window's bars overflowed there. `MPWindowFirstSizeWidget`, around the app of each window and first-level panel in `MPMultiWindowRoot`, builds it once the window has its real size and then keeps it. Sub-panels, which are sized by their content, don't use it. Tests: `t4165`.

**The main window's title** (2026-12-22, asked by the user): it says "Main window" after the file's name (`appTitleMultiWindowMain`, `appTitleMultiWindowMainWithFile`), always, also while it is the only window. The other windows keep the titles of decision 8. Tests: `t4110`.
