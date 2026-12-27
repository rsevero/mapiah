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

## Pointer after choosing an element
In Mapiah, not in Mapiah Multiwindow, with a version that has this change. Its code was written without a Mac, so this is its first trial.

- [ ] Click where two elements overlap and choose one in _Multiple elements clicked_: the pointer goes back to where you clicked, over the chosen element, and becomes an open hand without moving the mouse.
- [ ] Move the mouse right after: the pointer follows it at once, without a pause.
- [ ] Drag at once, without moving the mouse first: the chosen element moves.
- [ ] Choose _All_: the pointer goes back too. Press Esc in the dialog instead: the pointer stays where it is.
- [ ] Do the first test again in full screen and, with two screens, with the window on the second one: the pointer lands on the same place.
- [ ] macOS asks for no permission, such as _Accessibility_.

## Custom pointer when adding a point
In Mapiah, not in Mapiah Multiwindow, which keeps the system's cross. Until the change is merged, use the DMG of a run of the branch `feat_native_mouse_cursor_trial`. Choose the tool to add a point.

- [ ] The pointer over the drawing is a black cross with a white border and a dot at its lower right. It is sharp and about as big as the system's pointers. Check it on a Retina screen.
- [ ] Turn snap off, zoom in and click: the point is added exactly at the center of the cross.
- [ ] Move the mouse over the drawing for a while: the cross doesn't turn into the arrow or another pointer. This is the most important one, as Flutter may put its own pointer back.
- [ ] Leave the drawing and come back, also through the project tree and a dialog: the pointer is the system's outside and the cross again inside. It does the same after choosing the Select tool and the add point tool again.
- [ ] Go to another app with ⌘Tab and come back, and open and close a menu of the menu bar, with the mouse over the drawing: the cross comes back, at the latest when the mouse moves.
- [ ] With a Retina screen and another that isn't, move the window from one to the other: the cross keeps its size and is still sharp.
