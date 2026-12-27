<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: Linux

**Order:** Linux first, then [Windows](2026-12-26-platform-changes-manual-tests-windows.md) and [macOS](2026-12-26-platform-changes-manual-tests-macos.md). What is the same on every system is only here.

**You need:** a copy of a project with a big drawing, as the tests change files. Any one desktop is enough.

Create a worktree of `main` for the tests, once, with `scripts/task_start.sh test_platform_changes`.

Tick what works. When something fails, write what happened next to it and go on.

## Mapiah
Start it with `scripts/task_run.sh test_platform_changes release`.

- [x] Your settings and recent projects are still there.
- [x] Make about 20 changes in the big drawing and hold Ctrl+Z: it stops as soon as you release it.
- [x] Ctrl+click adds an element to the selection and takes it out. Alt+drag on a scale handle scales from the center, and the desktop doesn't move the window instead.
- [x] Select an open line and press Shift+C: it closes. Its button, beside _Reverse line_, has a clear icon.
- [x] Select an element drawn over another and press Shift+Page Down: it goes behind it.
- [x] F6 goes from the project tree to the drawing, and it is clear where the focus is. F10 opens the main menu, and F11 turns full screen on and off.
- [x] With two tabs open, Ctrl+Tab changes tabs and Ctrl+W closes one. The next shortcut works without a click first.
- [x] Press Ctrl+Q with unsaved changes: Mapiah asks first, the buttons look right, and Esc cancels.

## Mapiah Multiwindow
Start it with `scripts/task_run.sh test_platform_changes release --flavor multiwindow`.

- [ ] Move a tab to a new window and open the options of an element there. Ctrl+W closes only the options, and their buttons are shown whole.
- [ ] Ctrl+Q quits all the windows.

## Selection after undo and redo
In Mapiah, with a version that has this change.

- [ ] Drag two selected elements, click an empty place to deselect them and press Ctrl+Z: both go back and are selected. Drag them at once: they move from where they are now, without a jump.
- [ ] Press Ctrl+Z and then Ctrl+Shift+Z with another element selected: only what changed is selected each time.
- [ ] Remove an element and press Ctrl+Z: it comes back selected. Press Ctrl+Shift+Z: it goes away and nothing is selected.
- [ ] Drag an area and press Ctrl+Z: the area is selected again.
- [ ] Edit a line, drag one of its points and press Ctrl+Z: you are still editing the line, and the point is still selected.
- [ ] Change an element, make another scrap the active one and press Ctrl+Z: the scrap of the element becomes the active one, with the element selected.
- [ ] Change the position of a point in text mode, go back to the canvas and press Ctrl+Z: the point goes back and is selected.
- [ ] In the big drawing, hold Ctrl+Z and then Ctrl+Shift+Z: they repeat about as fast as before.
- [ ] Click where two elements overlap and choose one in _Multiple elements clicked_: the pointer goes back to where you clicked, over the chosen element, and becomes an open hand without moving the mouse.
- [ ] Drag at once, without moving the mouse first: the chosen element moves.
- [ ] Choose _All_: the pointer goes back too. Press Esc in the dialog instead: the pointer stays where it is.
- [ ] Do the first test again with the window maximized, and with the desktop's scale at 125% or 150%: the pointer lands on the same place.
- [ ] On a Wayland desktop without that protocol, the pointer stays where it is, the element is selected and nothing else goes wrong.

## Rename a file
With a version that has this change, and a copy of a project whose configuration file reads `.th` files that read `.th2` files.

- [ ] Right-click a `.th` file in the project tree, choose _Rename file…_ and type another name: the dialog lists the lines that change, and is easy to read.
- [ ] Rename it: its row and its tab have the new name, and the files that read it are marked as unsaved. Save them and run Therion: it finds every file.
- [ ] Do the same with a `.th2` file that is open with unsaved changes: they are still there, and still unsaved.
- [ ] Press Ctrl+Shift+N in a drawing and in a text of the project: the dialog opens for the file of that tab.
- [ ] Rename the project's root file: the project stays open, and _Open recent_ has the new name.
- [ ] Undo it in the right-click menu of the root file: the file has its old name again, also on disk.
