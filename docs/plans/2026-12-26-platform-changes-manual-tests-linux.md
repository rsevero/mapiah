<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: Linux

**Order:** Linux first, then [Windows](2026-12-26-platform-changes-manual-tests-windows.md) and [macOS](2026-12-26-platform-changes-manual-tests-macos.md). What is the same on every system is only here.

**You need:** a copy of a project with a big drawing, as the tests change files. Any one desktop is enough.

Run the commands below in a checkout of the version to test, such as `main`.

Tick what works. When something fails, write what happened next to it and go on.

## Mapiah
Start it with `flutter build linux --release && ./build/linux/x64/release/bundle/mapiah`.

- [x] Your settings and recent projects are still there.
- [x] Make about 20 changes in the big drawing and hold Ctrl+Z: it stops as soon as you release it.
- [x] Ctrl+click adds an element to the selection and takes it out. Alt+drag on a scale handle scales from the center, and the desktop doesn't move the window instead.
- [x] Select an open line and press Shift+C: it closes. Its button, beside _Reverse line_, has a clear icon.
- [x] Select an element drawn over another and press Shift+Page Down: it goes behind it.
- [x] F6 goes from the project tree to the drawing, and it is clear where the focus is. F10 opens the main menu, and F11 turns full screen on and off.
- [x] With two tabs open, Ctrl+Tab changes tabs and Ctrl+W closes one. The next shortcut works without a click first.
- [x] Press Ctrl+Q with unsaved changes: Mapiah asks first, the buttons look right, and Esc cancels.

## Mapiah Multiwindow
It needs Flutter 3.50.1, here in `/devel/flutter-3.50.1`. Start it with `/devel/flutter-3.50.1/bin/flutter build linux --release --flavor multiwindow && ./build/linux/x64/multiwindow/release/bundle/mapiah`. Then put back the translations that this Flutter version generates differently, with `git restore lib/src/generated/i18n`.

- [x] Move a tab to a new window and open the options of an element there. Ctrl+W closes only the options, and their buttons are shown whole.
- [x] Ctrl+Q quits all the windows.

## Selection after undo and redo
In Mapiah, with a version that has this change.

- [x] Drag two selected elements, click an empty place to deselect them and press Ctrl+Z: both go back and are selected. Drag them at once: they move from where they are now, without a jump.
- [x] Press Ctrl+Z and then Ctrl+Shift+Z with another element selected: only what changed is selected each time.
- [x] Remove an element and press Ctrl+Z: it comes back selected. Press Ctrl+Shift+Z: it goes away and nothing is selected.
- [x] Drag an area and press Ctrl+Z: the area is selected again.
- [x] Edit a line, drag one of its points, drag another one and press Ctrl+Z twice: you are still editing the line, and each time the point that goes back is selected.
- [x] Change an element, make another scrap the active one and press Ctrl+Z: the scrap of the element becomes the active one, with the element selected.
- [x] Change the position of a point in text mode, go back to the canvas and press Ctrl+Z: the point goes back and is selected.
- [x] In the big drawing, hold Ctrl+Z and then Ctrl+Shift+Z: they repeat about as fast as before.

## Rename a file
With a version that has this change, and a copy of a project whose configuration file reads `.th` files that read `.th2` files.

- [x] Right-click a `.th` file in the project tree, choose _Rename file…_ and type another name: the dialog lists the lines that change, and is easy to read.
- [x] Rename it: its row and its tab have the new name, and the files that read it are marked as unsaved. Save them and run Therion: it finds every file.
- [x] Do the same with a `.th2` file that is open with unsaved changes: they are still there, and still unsaved.
- [x] Press Ctrl+Shift+N in a drawing and in a text of the project: the dialog opens for the file of that tab.
- [x] Rename the project's root file: the project stays open, and _Open recent_ has the new name.
- [x] Undo it in the right-click menu of the root file: the file has its old name again, also on disk.

## Open containing folder
With a version that has this change, and a project in a folder with a space, an accent and a comma in its name, such as `São João, test`.

- [ ] Right-click a file of the project tree and choose _Open containing folder_: the file manager opens the right folder, in front of Mapiah, with the file selected.
- [ ] The same from the tab of the file, and for a file not included in the project.
- [ ] For a missing file whose folder exists, the folder opens with nothing selected. When the folder doesn't exist, the entry is disabled.
- [ ] The same in the AppImage and in the Flatpak.

## Project tree by folder
With a project with files in several folders.

- [ ] The button at the top of the project tree and Ctrl+Shift+B change from one way to the other, and the selected row stays in sight.
- [ ] Right-click a folder and choose _Open folder_: the file manager opens that folder.
- [ ] After closing and opening Mapiah, the project is shown the way last chosen.
- [ ] The folder rows in the light and dark themes: the icons are easy to see.
