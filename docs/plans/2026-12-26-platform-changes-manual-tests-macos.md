<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand of the platform changes: macOS

**Order:** the last one, after [Linux](2026-12-26-platform-changes-manual-tests-linux.md) and [Windows](2026-12-26-platform-changes-manual-tests-windows.md). It is the longest, as the menu bar is new and nobody has seen it yet.

**You need:** the DMGs of the _Mapiah macOS release_ run on GitHub: the file `mapiah-macos`, at the end of the run's page. macOS blocks them the first time: allow Mapiah in _System Settings → Privacy & Security_.

Tick what works. When something fails, write what happened next to it and go on.

## Menu bar
- [ ] It has nine menus, from _Mapiah_ to _Help_, in Mapiah's language.
- [ ] _File → Open recent_ opens a file.
- [ ] _Edit → Undo_ acts on the drawing, and in a text file on the text.
- [ ] Select a line: _Element_ enables what applies to it, and _Reverse line_ works.
- [ ] The commands show their keys, also those of a single letter, such as R in _Reverse line_ and ⇧J in _Element → Convert_.
- [ ] Select a line and press R in the drawing: the line is reversed once. Click a row of the project tree and press R: nothing changes. In a text, R only types.
- [ ] Open the _Help_ menu and type `reverse` in its search field: it finds _Reverse line_, and the letters do nothing else.
- [ ] With a dialog open, nearly all the commands are gray.
- [ ] ⌘H hides Mapiah, ⌘M minimizes it and ⌃⌘F turns full screen on and off.

## Keys and mouse
- [ ] No key acts twice: ⌘Z undoes one change and ⌘W closes one tab.
- [ ] With an element selected, ⇧⌘M mirrors it vertically.
- [ ] ⌥K goes to the next scrap, and ⌃Tab to the next tab.
- [ ] Control+click opens the right-click menu in the project tree, and Control+drag pans the drawing.
- [ ] ⌘Q with unsaved changes asks first, and the close button of the window has a dot.

## Command line
- [X] In the Terminal, `/Applications/Mapiah.app/Contents/MacOS/Mapiah --help` writes only the options, in the language of the system. No window opens and no icon shows in the Dock.

## Mapiah Multiwindow
- [ ] Move a tab to a new window: the menus act on the window in use, and ⌘\` goes from one to the other.
- [ ] Open the options of an element: ⌘W closes only them.

## Pointer after choosing an element
In Mapiah, not in Mapiah Multiwindow, with a version that has this change. Its code was written without a Mac, so this is its first trial.

- [ ] Click where two elements overlap and choose one in _Multiple elements clicked_: the pointer goes back to where you clicked, over the chosen element, and becomes an open hand without moving the mouse.
- [ ] Move the mouse right after: the pointer follows it at once, without a pause.
- [ ] Drag at once, without moving the mouse first: the chosen element moves.
- [ ] Choose _All_: the pointer goes back too. Press Esc in the dialog instead: the pointer stays where it is.
- [ ] Do the first test again in full screen and, with two screens, with the window on the second one: the pointer lands on the same place.
- [ ] macOS asks for no permission, such as _Accessibility_.

## Rename a file
With a version that has this change, and a copy of a project. Most Macs take `Cave.th` and `cave.th` for the same file, so changing only the case is what can go wrong here.

- [ ] _Project → Rename file…_ shows ⇧⌘N and renames the file of the active tab, and so does ⇧⌘N, once. It is gray with no tab open, and with a file that isn't part of the project.
- [ ] Rename a `.th` file changing only the case of its name, such as `cave.th` to `Cave.th`: the dialog accepts it, and the Finder, the project tree and the tab show the new name.
- [ ] The line that reads it has the new case. Save its file and run Therion: it finds the file.
- [ ] Undo it with _Undo 'Rename file…'_, in the _Project_ menu: the Finder shows the old case again.
- [ ] Do the second test again with a `.th2` file open with unsaved changes, and with the root file: there is only one tab and one row for the file, and the changes are still there.
- [ ] Rename a file to a name with accents, such as `maçã.th`, save the files that read it, and close and open the project: the file isn't missing.
