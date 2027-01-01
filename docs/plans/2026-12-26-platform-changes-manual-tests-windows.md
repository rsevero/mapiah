<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: Windows

**Order:** after [Linux](2026-12-26-platform-changes-manual-tests-linux.md). This list has only what Windows can change.

**You need:** Mapiah 1.7.0 installed, and the installers of the _Mapiah Windows release_ run on GitHub: the file `mapiah-windows-installers`, at the end of the run's page.

Tick what works. When something fails, write what happened next to it and go on.

## Mapiah
- [x] With 1.7.0 open, run the new installer: it offers to close Mapiah. Afterwards, the Start menu has only one Mapiah, with your settings and recent projects.
- [x] With Windows in dark mode, the title bar is light.
- [x] F10 opens the main menu, Ctrl+F4 closes a tab, and Alt+F4 closes Mapiah.
- [x] Ctrl+Z, held in a drawing, stops as soon as you release it.
- [x] With unsaved changes, close Mapiah: the buttons are in the usual order of Windows, with _Cancel_ last.
- [x] Add the Polish (Programmers) keyboard and type AltGr+S, AltGr+L and AltGr+Z in a text file of the project: they type ś, ł and ż, and run no command.
- [x] In the Command Prompt, `"C:\Program Files\Mapiah\mapiah.exe" --help` writes the options and opens no window.

## Mapiah Multiwindow
- [x] Install it and move a tab to a new window: both title bars are light, and Ctrl+Q quits both windows.

## Pointer after choosing an element
In Mapiah, not in Mapiah Multiwindow, with a version that has this change. Its code was written without Windows, so this is its first trial.

They need a Windows on a real computer. Tried on 2026-12-30 in a QEMU virtual machine, whose mouse is a virtual tablet: the pointer on the screen is the one of the real computer, so it stays where the hand left it, also when another program moves the one of Windows. The position that Windows keeps does jump when an element is chosen, so Mapiah moves it; where it lands and the open hand are still to be seen.

- [ ] Click where two elements overlap and choose one in _Multiple elements clicked_: the pointer goes back to where you clicked, over the chosen element, and becomes an open hand without moving the mouse.
- [x] Drag at once, without moving the mouse first: the chosen element moves.
- [ ] Choose _All_: the pointer goes back too. Press Esc in the dialog instead: the pointer stays where it is.
- [ ] Do the first test again with the scale of the screen at 125% or 150% and, with two screens of different scales, on each one: the pointer lands on the same place.

## Rename a file
With a version that has this change, and a copy of a project. Windows takes `Cave.th` and `cave.th` for the same file, so changing only the case is what can go wrong here.

- [x] Rename a `.th` file changing only the case of its name, such as `cave.th` to `Cave.th`: the dialog accepts it, and File Explorer, the project tree and the tab show the new name.
- [x] The line that reads it has the new case. Save its file and run Therion: it finds the file.
- [x] Undo it in the right-click menu of the root file: File Explorer shows the old case again.
- [x] Do the first test again with a `.th2` file open with unsaved changes, and with the root file: there is only one tab and one row for the file, and the changes are still there.
- [x] Keep a `.th` file open in a program that locks it, such as Word, and rename it in Mapiah: the dialog says that it couldn't be renamed on disk, and nothing changes.

## Open containing folder
With a version that has this change, and a project in a folder with a space, an accent and a comma in its name, such as `São João, test`.

- [ ] Right-click a file of the project tree and choose _Open containing folder_: File Explorer opens the right folder, in front of Mapiah, with the file selected.
- [ ] The same from the tab of the file, and for a file not included in the project.
- [ ] For a missing file whose folder exists, the folder opens with nothing selected. When the folder doesn't exist, the entry is disabled.
- [ ] The same with a folder that has a comma and no spaces, such as `a,b`.

## Project tree by folder
With a project with files in several folders.

- [ ] The button at the top of the project tree and Ctrl+Shift+B change from one way to the other, and the selected row stays in sight.
- [ ] Right-click a folder and choose _Open folder_: the file manager opens that folder.
- [ ] After closing and opening Mapiah, the project is shown the way last chosen.
- [ ] A project with files on two drives has a row at the top for each drive.
- [ ] A folder written with other capitals in an `input` line is still one folder in the tree.
