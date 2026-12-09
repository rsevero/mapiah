<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Multi-Window Spike: Tests on macOS and Windows

**Download:** https://github.com/rsevero/mapiah/releases/tag/spike-multiwindow-1

There are two apps per platform: Flutter's multi-window example and the Mapiah spike. On macOS, run `xattr -dr com.apple.quarantine <app>.app` once after unpacking, or macOS refuses to open it.

Note every crash or error message, and anything that differs from what's described.

## Example app

1. Start it: one window should appear, with no extra empty window.
2. Open three regular windows. Move, resize, minimize, maximize and restore them.
3. Close one regular window, then open another.
4. Open a dialog, a popup and a tooltip, from the main window and from a regular window.
5. Close a regular window, then keep using the main window.
6. With a regular window open, close the main window: the app should quit.
7. With nothing else open, close the main window.
8. Close a regular window while a popup or tooltip is showing in it.
9. Close the main window while a popup or tooltip is showing in a regular window.
10. Close the main window while a popup or tooltip is showing in it.

Repeat tests 5 to 10 a few times.

## Mapiah spike

The "open in new window" button in the app bar, just before Settings, moves the active `.th2` tab into a second window.

Run these tests twice: once starting Mapiah normally, and once without the `window_manager` package, which may act on the wrong window under multi-window. To start it without the package, from a terminal:

* macOS: `SPIKE_NO_WINDOW_MANAGER=1 ./Mapiah.app/Contents/MacOS/Mapiah`
* Windows (Command Prompt): `set SPIKE_NO_WINDOW_MANAGER=1`, then `mapiah.exe`

1. Start Mapiah: one window, titled "Mapiah (spike)".
2. Open a `.th2` file and click the button: the drawing appears in a second window.
3. In the second window, zoom, pan, select and move elements. Check that both windows redraw.
4. Try the keyboard shortcuts in each window. Which file do they act on?
5. In the second window, open an element's options window, a dialog and a file chooser. Which window does each appear in?
6. Make a change without saving, then close the main window. Does Mapiah ask about the unsaved change?
7. Quit and start again. Do the window's size and position come back?
8. Close the second window: the tab returns to the main window, with your edits.
9. With the second window open, quit from the main window. Repeat this a few times.

## macOS only

With a second window open:

1. Quit with Cmd+Q, and from the Dock's menu.
2. Does the Window menu list both windows?
3. Does Cmd+` switch between the windows?
4. Do both windows show in Mission Control?
5. Put the second window in full screen and back.
6. Close the main window with its red button: does the app quit?
7. Move the second window to another screen, if you have one.

## Windows only

With a second window open:

1. Close each window with Alt+F4.
2. Check the taskbar thumbnails, and close windows from there.
3. Do both windows show in Alt+Tab?
4. Snap the second window to a side of the screen.
5. Minimize the main window and restore it.
6. Move the second window to a monitor with a different scale, if you have one.
7. Lock the screen with Win+L and unlock it.
