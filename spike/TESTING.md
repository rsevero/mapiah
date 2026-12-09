<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Multi-Window Spike: Manual Tests on macOS and Windows

Phase 2 of [Detachable File Tabs](../docs/plans/2026-12-07-detachable-tabs.md) on the platforms the Linux run couldn't cover. These tests decide whether the experimental multi-window build (phase 3A) can ship on macOS and Windows, or whether a platform falls back to split panes (phase 3B).

Everything here is on the throwaway branch `test_multi_window_stable_spike`, which is never merged.

Run the same tests on both platforms, in order: [A](#a-the-sdk-example) first. If the example doesn't work, Mapiah won't either, so stop there and report.

## Contents

* [Getting the builds](#getting-the-builds)
* [Running with visible output](#running-with-visible-output)
* [A. The SDK example](#a-the-sdk-example)
* [B. The Mapiah spike](#b-the-mapiah-spike)
* [C. macOS only](#c-macos-only)
* [D. Windows only](#d-windows-only)
* [Reporting](#reporting)
* [What Linux found](#what-linux-found)

## Getting the builds

**From GitHub Actions** (no development tools needed): open the latest successful run of _Multi-window spike (macOS)_ or _Multi-window spike (Windows)_ for the branch `test_multi_window_stable_spike` in the repository's Actions tab, and download its artifacts:

| Platform | Artifact | Contents |
|---|---|---|
| macOS | `multiwindow-spike-macos-apps` | `multiple_windows-macos.tar.gz` (the example) and `mapiah-spike-macos.tar.gz` (Mapiah); debug builds for Intel (x86_64), which also run on Apple silicon through Rosetta |
| Windows | `multiwindow-spike-windows-example` | The example's release folder, with `multiple_windows.exe` |
| Windows | `multiwindow-spike-windows-mapiah` | Mapiah's release folder, with `mapiah.exe` |
| Both | `multiwindow-spike-*-logs` | What the workflow saw: a screenshot and the output of each app after 20 seconds |

On macOS, unpack the archives and remove the quarantine flag, since the apps are only ad-hoc signed:

```
tar -xzf multiple_windows-macos.tar.gz
tar -xzf mapiah-spike-macos.tar.gz
xattr -dr com.apple.quarantine multiple_windows.app Mapiah.app
```

On Windows, unzip each artifact into its own folder. Keep every file of the folder together: the `.exe` needs the `data` folder and the DLLs next to it. If SmartScreen warns, choose _More info_ > _Run anyway_.

**Built locally** (macOS 15 or later with Xcode 16 or later and CocoaPods; Windows with Visual Studio 2022 and its "Desktop development with C++" workload; Flutter 3.50.2 on both):

```
git fetch origin
git switch test_multi_window_stable_spike
cd spike/multiple_windows && flutter pub get && flutter build macos --debug   # or: flutter build windows --release
cd ../.. && flutter pub get && flutter build macos --debug                    # or: flutter build windows --release
```

The built apps are then at:

| Platform | Example | Mapiah |
|---|---|---|
| macOS | `spike/multiple_windows/build/macos/Build/Products/Debug/multiple_windows.app` | `build/macos/Build/Products/Debug/Mapiah.app` |
| Windows | `spike\multiple_windows\build\windows\x64\runner\Release\multiple_windows.exe` | `build\windows\x64\runner\Release\mapiah.exe` |

## Running with visible output

Always start the apps from a terminal, so errors, crashes and the `[SPIKE]` lines (which log each window's close and destroy) can be copied into the report.

**macOS** (Terminal), run the binary inside the app, not the `.app` with `open`:

```
./multiple_windows.app/Contents/MacOS/multiple_windows
SPIKE_NO_WINDOW_MANAGER=1 ./Mapiah.app/Contents/MacOS/Mapiah
./Mapiah.app/Contents/MacOS/Mapiah
```

A crash also leaves a report in _Console_ > _Crash Reports_ (or `~/Library/Logs/DiagnosticReports/`).

**Windows** (Command Prompt; output goes to a file, since GUI apps don't always write to the console):

```
multiple_windows.exe > example.log 2>&1
set SPIKE_NO_WINDOW_MANAGER=1
mapiah.exe > mapiah-no-wm.log 2>&1
set SPIKE_NO_WINDOW_MANAGER=
mapiah.exe > mapiah-wm.log 2>&1
```

Read the log after the app quits. A crash also shows in _Event Viewer_ > _Windows Logs_ > _Application_, as an "Application Error" naming the `.exe`.

`SPIKE_NO_WINDOW_MANAGER=1` makes Mapiah skip the `window_manager` package at startup (window placement and close interception). Under multi-window that package may act on the wrong window or on none, so Mapiah is tested both without it (the cleaner case, first) and with it.

## A. The SDK example

Flutter's own `multiple_windows` example, unchanged except that multi-window is turned on. It shows whether Flutter's multi-window code works on the platform at all.

| # | Test | Expected |
|---|---|---|
| A1 | Start the example. | One main window, titled "Multi-Window Reference Application", drawn correctly. No second, empty window. |
| A2 | Create a regular window from the main window; repeat until three are open. | Each opens, draws and can be moved. |
| A3 | Resize, minimize, restore and maximize one of them. | It follows and redraws. |
| A4 | Close one regular window, then create another. | It closes; the new one opens normally. |
| A5 | Open a dialog window, a popup and a tooltip, from the main window and from a regular window. | Each appears next to the window that opened it. (Only one popup and one tooltip per window at a time: the example's buttons toggle.) |
| A6 | Open one regular window, close **it**, then use the main window for a moment: open a popup and move the window. | No crash; the main window keeps working. |
| A7 | Open one regular window, then close the **main** window. | The app quits, without a crash. |
| A8 | Open nothing, close the main window. | The app quits, without a crash. |
| A9 | Open a regular window with a popup or tooltip showing in it, then close that regular window. | No crash; the main window keeps working. |
| A10 | Open a regular window with a popup or tooltip showing in it, then close the **main** window. | The app quits, without a crash. |
| A11 | Show a popup or tooltip in the main window, then close the main window. | The app quits, without a crash. |

Repeat A6 to A11 a few times each: Linux once crashed while closing a window and never again, so a crash that happens once matters.

## B. The Mapiah spike

Mapiah started the multi-window way. A spike button in the app bar, an "open in new window" icon just before _Settings_, opens the active `.th2` tab's drawing in a second window, while the main window shows a placeholder for that tab.

Use a `.th2` file you can afford to change, or a copy. Run B1 to B8 first with `SPIKE_NO_WINDOW_MANAGER=1`, then B1, B6 and B7 again without it.

| # | Test | Expected |
|---|---|---|
| B1 | Start Mapiah. | One main window, titled "Mapiah (spike)", drawn correctly. No second, empty window. |
| B2 | Open a `.th2` file, then click the spike button. | A second window shows the drawing; the main window's tab shows "… is shown in a spike window." |
| B3 | In the second window: zoom, pan, select elements and move them. Then switch the main window to another tab. | Both windows redraw correctly. |
| B4 | In the second window, press Mapiah's shortcuts (select, add point, undo with Cmd+Z / Ctrl+Z, F2). Then click in the main window, switch its active tab and press them again. | Note which file each key acts on. Linux: keys act on the main window's active tab, whichever window has focus, and F2 works only in the main window. This is expected for now (phase 1 fixes it); report whether it's the same. |
| B5 | In the second window, open an element's options overlay window and a dialog (for example the file's properties). Then do something that opens a file chooser (for example inserting an image). | Note in which window each appears and whether it works. Linux: overlays and dialogs work in both windows; the file chooser attaches to the window that opened it. |
| B6 | Make an unsaved change, then close the **main** window with its close button. | Note whether Mapiah asks about the unsaved change or just quits, and whether `[SPIKE] main window: close requested` and `destroyed` appear. Linux: it quit without asking, with and without `window_manager`. |
| B7 | Quit, start again. | Note whether the main window's size and position from the last run come back. Linux: they didn't. |
| B8 | Open the second window again, close **it**. | The main window's tab shows the drawing again, with the edits made in the second window. `[SPIKE] secondary window: close requested` and `destroyed` appear. |
| B9 | Open the second window again, then quit from the main window while it's open. Repeat a few times. | Both windows close, without a crash. |

## C. macOS only

Run these on the example and on Mapiah (`SPIKE_NO_WINDOW_MANAGER=1`), with a second window open.

| # | Test | Expected |
|---|---|---|
| C1 | Cmd+Q. | The app quits, without a crash. Mapiah: note whether it asks about unsaved changes. |
| C2 | Right-click the Dock icon > _Quit_. | As C1. |
| C3 | The _Window_ menu. | Note whether it lists every window. |
| C4 | Cmd+` (backtick) to cycle the windows. | Focus moves between the app's windows. |
| C5 | Mission Control and Cmd+Tab. | Every window shows; the app appears once in Cmd+Tab. |
| C6 | Put the second window in full screen (green button), then leave full screen. | It goes full screen in its own space and comes back, redrawn. |
| C7 | Close the main window with its red button while the second is open. | Note whether the app quits or keeps running with the second window. |
| C8 | With two monitors, or a Retina screen plus an external one: move the second window to the other screen. | It redraws sharp at the new screen's scale. |

## D. Windows only

Run these on the example and on Mapiah (`SPIKE_NO_WINDOW_MANAGER=1`), with a second window open.

| # | Test | Expected |
|---|---|---|
| D1 | Alt+F4 in the second window, then in the main window. | Each closes as with its close button; closing the main one quits. |
| D2 | The taskbar: hover over the app's icon; right-click it > _Close window_ / _Close all windows_. | Note whether each window has its own thumbnail, and what closing from the taskbar does. |
| D3 | Alt+Tab. | Every window shows. |
| D4 | Snap the second window: Win+Left / Win+Right, drag to a screen edge, and Snap Layouts (hover over the maximize button). | It snaps and redraws. |
| D5 | Minimize the main window, then restore it from the taskbar. | It comes back, redrawn; the second window is unaffected. |
| D6 | With two monitors at different scales (for example 100% and 150% in _Display settings_): move the second window between them. | It redraws sharp at each scale, at the right size. |
| D7 | Lock the screen (Win+L) and unlock it with both windows open. | Both windows still draw. |

## Reporting

For each platform, paste into the conversation, or send:

* The platform: macOS version and Mac model (Intel or Apple silicon), or Windows version (Settings > System > About), and whether the builds came from GitHub Actions or were built locally.
* Each test that failed or differed from "Expected", by its number, with what happened.
* The terminal output or log of every run that crashed or printed an error, and any crash report.
* A screenshot when a window is drawn wrong.

Tests that passed need no comment beyond "all others passed".

## What Linux found

On Linux (Wayland, 2026-12-08), for comparison. The details are in the "Phase 2 results" section of the plan, in `docs/plans/2026-12-07-detachable-tabs.md` on `main` (once the `docs_multi_window_spike_findings` branch is merged):

* The example works; X11 crashes at startup in the engine.
* Mapiah under multi-window: drawing, overlays, dialogs and the file chooser work in both windows.
* Keys act on the main window's active tab whichever window has focus (B4).
* `window_manager` acts on a hidden window, so the main window's placement isn't restored and its close button quits without asking about unsaved changes (B6, B7).
* One crash while closing a window, never reproduced.

On the GitHub Actions Windows runner (Windows Server 2025, 2026-12-08), the first build of the Mapiah spike crashed at startup with an access violation (`0xC0000005`): setting the window title through the `window_size` plugin dereferences its registrar's view, which a headless engine doesn't have. The spike now skips that call; the example worked.
