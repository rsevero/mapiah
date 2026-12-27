<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes

**Date:** 2026-12-26
**Status:** nothing tested yet. The list covers steps 1 to 8 and 10 of the [work plan](2026-12-26-platform-changes-work-plan.md). Each later step adds its own checks under [Later steps](#later-steps).

The automated tests already check what each key does inside Mapiah. This list has only what they can't show: what the system does with a key first, what happens in real windows, and how it feels to use.

A key that fails gets another one, or the help explains it. Write the failure next to its item.

## What to prepare
- A copy of a project with several `.th` and `.th2` files, one of them with a big drawing and one with an image. The tests change files.
- **Linux:** `scripts/task_run.sh feat_platform_keys release`. For Mapiah Multiwindow, add `--flavor multiwindow`, in a Wayland session.
- **macOS:** the DMGs of the _Build MacOS test_ workflow of Codemagic, on this branch.
- **Windows:** the installers of the Windows workflow of GitHub, on this branch, with _Test only_ ticked.
- `packaging/README.md` explains the test builds.

Ctrl below is ⌘ on macOS, unless an item says otherwise.

## On every system

### Start and windows
- [ ] Mapiah starts, and clicks, drags and the wheel work as before.
- [ ] Mapiah Multiwindow starts, and the same works in it.
- [ ] Ctrl+Q with unsaved changes asks first. Canceling keeps Mapiah open, and accepting quits it.
- [ ] Ctrl+Q with nothing to save quits at once.
- [ ] In Mapiah Multiwindow, Ctrl+Q with several windows open quits all of them.
- [ ] Full screen and back: F11, or ⌃⌘F on macOS. In Mapiah Multiwindow, it acts on the window in use.
- [ ] Quitting in full screen: Mapiah opens maximized the next time.

### Tabs and panes
- [ ] Ctrl+Tab and Ctrl+Shift+Tab change tabs, also held. On macOS, they use Control.
- [ ] Ctrl+W closes the tab, and the next shortcut works without a click first.
- [ ] Ctrl+N, with a project open and unsaved changes, asks about them.
- [ ] F6 and Shift+F6 go through the project tree, the drawing or text, and the option windows. It is clear where the focus is.
- [ ] In Mapiah Multiwindow, the shortcuts work in an option window outside the main one.

### Keys held
- [ ] Undo held in the big drawing stops as soon as the key is released.
- [ ] Redo, zoom in, zoom out, bring forward and send backward do the same.
- [ ] Backspace held while drawing a line deletes its last points, and then nothing else.
- [ ] Ctrl+V, Ctrl+D and Ctrl+S held in the drawing act only once.

### Mouse
- [ ] Shift+click and Ctrl+click add an element to the selection, and take it out.
- [ ] While editing a line, Shift+click adds a line point to the selection and Ctrl+click doesn't.
- [ ] Ctrl+click on the border line of an area selects only border lines.
- [ ] Scaling elements: Shift keeps the proportions, Alt scales from the center and Ctrl gives finer control.
- [ ] Scaling an image: the same three keys.
- [ ] Shift+wheel pans horizontally and Ctrl+wheel vertically.

### Text
- [ ] The next and previous match, and replace, work: F3, Shift+F3 and Ctrl+H, or ⌘G, ⇧⌘G and ⌥⌘F on macOS.
- [ ] The autocomplete suggestions open with Ctrl+Space, or ⌥Esc on macOS.
- [ ] Typing Z, D and M in a text or a field only types them.

### Dialogs
- [ ] The buttons are in the order of the system, at the right side: try the unsaved changes, the settings and an option window, such as _ID_.
- [ ] Enter presses the main button from a text field, such as the ID of an element. In the station fields of _Equate stations…_, it still chooses the suggestion.
- [ ] _Replace in all files_ opens with _Cancel_ as the default button.
- [ ] Esc cancels in the settings, in the file properties and in _Interactive simplify lines_. On macOS, ⌘. does it too.
- [ ] In Mapiah Multiwindow, an option window in a window of its own shows its buttons whole, in one line.

### Keyboard layouts
With the French and the Portuguese (Brazil ABNT2) layouts:
- [ ] Ctrl++, Ctrl+- and Ctrl+0 zoom, also with the numpad.
- [ ] Ctrl+, opens the settings.
- [ ] The keyboard shortcuts open with Ctrl+K, and with Ctrl+? on Linux. On macOS, ⌘? opens the help.
- [ ] `/` adds a line point while editing a line.
- [ ] Ctrl+[ and Ctrl+] change the drawing order, and so do Page Down and Page Up. If a layout can't type the brackets, write down which. In a long option window, Page Down scrolls it.

### What is shown
- [ ] The tooltips and menus show the keys of the system: Ctrl+Shift+Z on Linux and Windows, ⇧⌘Z on macOS.
- [ ] The help pages in English and Portuguese show them too.
- [ ] The PDF guides in English and Portuguese have the chapter with the keys of macOS, and its symbols, such as ⌘ and ⌥, are readable.

### Command line
With the release version, from a terminal. On Windows, try the Command Prompt and PowerShell:
- [ ] `--help` and `--version` write in the terminal and open no window, also with Mapiah already open.
- [ ] With an unknown option, such as `--th3`, a message names it and the files still open.

### Title and recent files
Also in Mapiah Multiwindow, in the main window and in another one:
- [ ] The title follows the active tab, and has the `•` while a file has unsaved changes. It goes away after saving or undoing.

## macOS
- [ ] The title is only the file's name, and the close button has a dot while a file has unsaved changes.
- [ ] The menu of the Dock icon lists the files opened, and choosing one opens it.
- [ ] ⌥Esc, ⌃Tab, ⌃⇧Tab, ⌃Return and F6 reach Mapiah.
- [ ] ⇧⌘A and ⇧⌘M reach Mapiah, also with text selected.
- [ ] ⌘H hides Mapiah and ⌘M minimizes it.
- [ ] No key acts twice, once in Mapiah and once in the menu bar. Try ⌘Q, ⌘W, ⌘Z and ⌘C.
- [ ] The menu bar is in Mapiah's language, and changes with it in the settings.
- [ ] In the menu bar, _Open recent_ opens a file, and the items of the _Mapiah_ and _Window_ menus work: hide, hide others, show all, minimize, zoom and bring all to front.
- [ ] _Window_ lists the open windows, each one once, also after opening and closing some in Mapiah Multiwindow. _Help_ has the search field, and ⌘? opens Mapiah's help.
- [ ] In _Edit_, _Copy_, _Paste_ and _Undo_ act on the drawing, on a text and on the find field, wherever the focus is. macOS may add items of its own to _Edit_, such as _Emoji & Symbols_.
- [ ] _Draw_ and _Element_ work, and _Element_ enables only what applies to the elements selected. The commands with a single letter show no key.
- [ ] With a dialog open, ⌘S saves nothing and ⌘Q still quits.
- [ ] In Mapiah Multiwindow with two windows, the menus act on the one in use. With the focus in an option window, they act on its file, ⌘W closes only the option window, and _Full screen_ changes the window of the file.
- [ ] ⌃F2 reaches the menu bar, and ⌘\` goes through the windows of Mapiah Multiwindow.
- [ ] An open menu stays open while Therion runs.
- [ ] ⌥M, ⌥K and ⌥I run their commands and type no special character.
- [ ] ⌃A, ⌃E and ⌃K edit text in a text field.
- [ ] Control+click opens the right-click menu in the project tree, on a tab, in a text and in a field of a dialog.
- [ ] Control+drag on the drawing pans it, also when Control is released before the button.
- [ ] Shift+wheel and the trackpad pan to both sides.

## Linux
On GNOME, on KDE Plasma and on one X11 desktop, such as Xfce. `packaging/linux/native/create_test_vms.sh` makes virtual machines with GNOME and KDE.
- [ ] Ctrl+Shift+E saves all the files with IBus running.
- [ ] Alt+drag scales from the center, and Alt+click changes the active scrap. Write down the desktops that move the window instead.
- [ ] F10, F11, Shift+F10 and the Menu key reach Mapiah.
- [ ] Super with a letter does nothing in Mapiah.
- [ ] The header bar of GNOME shows the title.
- [ ] The files opened are in the recent files of the file manager, and open in Mapiah from there. Try it with the AppImage too.
- [ ] The applications menu has Mapiah in _Science_ or _Education_, only once, and searching it for "cave" or "xTherion" finds Mapiah.
- [ ] The AppImage shows Mapiah's icon in the file manager and, once integrated, in the menu.
- [ ] After updating from 1.7.0 with the AppImage, the deb and the Flatpak, the settings, the recent projects and the window's place are the same. The help of the settings page says where the new files are.
- [ ] The software center shows the description, what is new and the links of Mapiah.

## Windows
- [ ] With the Polish (Programmers) layout, AltGr with S, L, Z and X types letters and runs no command.
- [ ] F10, Shift+F10 and the Menu key open their menus.
- [ ] Ctrl+F4 closes the tab, and Alt+F4 closes Mapiah.
- [ ] The Windows key with a letter does nothing in Mapiah.
- [ ] With Mapiah 1.7.0 installed and open, the new installer offers to close it and leaves only one Mapiah: in the installed apps, in the Start menu and in `Program Files`. The settings and the recent projects are still there.
- [ ] With Windows in dark mode, the title bar is light, also after changing the mode while Mapiah runs. In Mapiah Multiwindow, also those of the other windows.

## Every system
- [ ] Shift+C closes the selected lines, also while editing a line, and the button beside _Reverse line_ has a clear icon.

## Later steps
Each step adds its checks here when it is done. Already known:
- [ ] **Accessibility (step 16):** the trial with the screen reader of each system.
