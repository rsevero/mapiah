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
- [ ] With a dialog open, nearly all the commands are gray.
- [ ] ⌘H hides Mapiah, ⌘M minimizes it and ⌃⌘F turns full screen on and off.

## Keys and mouse
- [ ] No key acts twice: ⌘Z undoes one change and ⌘W closes one tab.
- [ ] With an element selected, ⇧⌘M mirrors it vertically.
- [ ] ⌥K goes to the next scrap, and ⌃Tab to the next tab.
- [ ] Control+click opens the right-click menu in the project tree, and Control+drag pans the drawing.
- [ ] ⌘Q with unsaved changes asks first, and the close button of the window has a dot.

## Mapiah Multiwindow
- [ ] Move a tab to a new window: the menus act on the window in use, and ⌘\` goes from one to the other.
- [ ] Open the options of an element: ⌘W closes only them.
