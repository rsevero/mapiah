<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: Linux

**Order:** Linux first, then [Windows](2026-12-26-platform-changes-manual-tests-windows.md) and [macOS](2026-12-26-platform-changes-manual-tests-macos.md). What is the same on every system is only here.

**You need:** a copy of a project with a big drawing, as the tests change files. Any one desktop is enough.

Create a worktree of `main` for the tests, once, with `scripts/task_start.sh test_platform_changes`.

Tick what works. When something fails, write what happened next to it and go on.

## Mapiah
Start it with `scripts/task_run.sh test_platform_changes release`.

- [ ] Your settings and recent projects are still there.
- [ ] Make about 20 changes in the big drawing and hold Ctrl+Z: it stops as soon as you release it.
- [ ] Ctrl+click adds an element to the selection and takes it out. Alt+drag on a scale handle scales from the center, and the desktop doesn't move the window instead.
- [ ] Select an open line and press Shift+C: it closes. Its button, beside _Reverse line_, has a clear icon.
- [ ] Select an element drawn over another and press Shift+Page Down: it goes behind it.
- [ ] F6 goes from the project tree to the drawing, and it is clear where the focus is. F10 opens the main menu, and F11 turns full screen on and off.
- [ ] With two tabs open, Ctrl+Tab changes tabs and Ctrl+W closes one. The next shortcut works without a click first.
- [ ] Press Ctrl+Q with unsaved changes: Mapiah asks first, the buttons look right, and Esc cancels.

## Mapiah Multiwindow
Start it with `scripts/task_run.sh test_platform_changes release --flavor multiwindow`.

- [ ] Move a tab to a new window and open the options of an element there. Ctrl+W closes only the options, and their buttons are shown whole.
- [ ] Ctrl+Q quits all the windows.

## Pointer after choosing an element
In Mapiah, not in Mapiah Multiwindow, with a version that has this change. Do it on a Wayland desktop whose compositor has the `pointer-warp-v1` protocol, such as a recent KDE Plasma, and in an X11 session.

- [ ] Click where two elements overlap and choose one in _Multiple elements clicked_: the pointer goes back to where you clicked, over the chosen element, and becomes an open hand without moving the mouse.
- [ ] Drag at once, without moving the mouse first: the chosen element moves.
- [ ] Choose _All_: the pointer goes back too. Press Esc in the dialog instead: the pointer stays where it is.
- [ ] Do the first test again with the window maximized, and with the desktop's scale at 125% or 150%: the pointer lands on the same place.
- [ ] On a Wayland desktop without that protocol, the pointer stays where it is, the element is selected and nothing else goes wrong.
