<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah Multiwindow: Manual Tests on Windows

The Windows checks of step 8 of the [phase 3A plan](2026-12-11-detachable-tabs-phase3a-multiwindow-build.md), to do on the release build.

* **Commit tested:** builds of the branch made during the day, up to 7118a384
* **Date:** 2026-12-22
* **Windows version and machine:** Windows 11 Pro, in a virtual machine

Build and start it:

```powershell
flutter build windows --release --flavor multiwindow
.\build\windows\x64\multiwindow\runner\Release\mapiah.exe
```

Use copies of your files, with at least one each of `.th2`, `.th` and `.thconfig`.

**Result:** all passed except test 17, which wasn't done. The problems marked _Found and fixed_ were fixed the same day.

Tick a test (`[x]`) when it passes. When it fails, leave it unticked and describe it in [Problems found](#problems-found). The tests marked **(first)** cover the basics and the risk of losing work: start with them if time is short.

## A. Main window

* [x] 1. With one window, everything works as in the regular Mapiah.
* [x] 2. The window's size comes back after quitting and restarting:
  * [x] resized;
  * [x] maximized.
  * [x] the size is restored but not the position.

## B. Moving tabs

* [x] 3. **(first)** _Move to new window_, in the menu of a right click on a tab, opens the tab in a window the same size as the original.
* [x] 4. **(first)** It keeps the tab's unsaved edits and undo history:
  * [x] `.th2`;
  * [x] `.th`;
  * [x] `.thconfig`.
* [x] 5. _Move to main window_ appears only in secondary windows, _Move to window ▸_ only with another secondary window to move to, and both move the tab to the right window.
* [x] 6. _Move to new window_ is disabled on a secondary window's only tab.
* [x] 7. The menu and the _Move to window ▸_ list open where you clicked, in the right window.
  * **Found and fixed**: when I click in another window, the _Move to new window_ button/menu already opened on the preivous window does not disappear.
* [x] 8. Dragging a tab and releasing it outside the window opens it in a new window.
  * Releasing it over another Mapiah window also opens a new window, instead of moving it into that one: this is a known limitation.
  * **Found and fixed**: if I click on "Move to window >", the menu where "Move to window >"  is disappears and the submenu with the list of alternative windows appear alone.
* [x] 9. Dropping a tab on the tab bar reorders it, and dropping it elsewhere in the window does nothing.
  * **Found and fixed**: it is not possible to drop a tab at the end of the tab bar. At the beginging it is working fine.
* [x] 10. A secondary window's only tab doesn't move when dragged out.

## C. Secondary windows

* [x] 11. These work in a secondary window, and the main window keeps working:
  * [x] the canvas;
  * [x] dialogs;
  * [x] option windows;
  * [x] the file picker.
* [x] 12. **(first)** Closing a secondary window asks about its unsaved files, and _Cancel_ keeps the window and its tabs.
* [x] 13. Moving or closing a secondary window's last tab closes the window.

## D. Focus and titles

* [x] 14. Clicking a file in the main window's tree brings the window showing it to the front, with its tab focused.
* [x] 15. **(first)** After a click in a window, the next key acts on that window's file.
* [x] 16. Each title shows the window's active file, or only "Mapiah Multiwindow (experimental)" with no tab open. The main window's title also says "Main window", added after this test.
* [ ] 17. With `--ide_bridge`, the IDE's request to show a file brings Mapiah to the front. - **NOT TESTED**

## E. Popped-out option windows

* [x] 18. These have a _Pop out to its own window_ button, and pop out and back:
  * [x] element options;
  * **Found and fixed**: when I poped up the elements options window I got the following erro (but the options window opened):

   Unhandled error

  Unhandled exception:
  A RenderFlex overflowed by 0.115 pixels on the right.

  * [x] scrap options, from the project sidebar;
  * [x] line segment options;
  * **Found and fixed**: also got a similar "Unhandled error".
  * [x] line segment types;
  * [x] default options;
  * **Found and fixed**: the top Points/Lines/Areas menu does not have enough width on the poped out version.
  * [x] point, line and area types;
  * [x] images;
  * [x] snap targets.
  * **Found and fixed**: snap targets poped out version was not tall enough, the "Close" button was hidden. Check all secondary opped out windows for proper size.
  * **Found and fixed**: these secondary windwos should, if possible, not have the regular title bar main windows get.
* [x] 19. **(first)** The window opens where the panel was, and choosing options, typing values and scrolling all work.
* [x] 20. It can be resized and moved, including to another monitor.
* [x] 21. _Put back in the drawing area_ returns it to where it first opened, and _Close_ closes it.
* [x] 22. It also closes on:
  * [x] a click on the canvas;
  * [x] Esc;
  * [x] a tab switch;
  * [x] moving the tab to another window;
  * [x] closing the file.
* [x] 23. An option's choices open next to its row and accept typing (altitude, author). They close when the popped-out window closes.
  * [ ] Since 2026-12-23, they are attached to the popped-out window: dragging their title doesn't move them, and they move with the popped-out window. The popped-out window still stays in place when Mapiah's window moves.
* [x] 24. With the popped-out window active, the zoom keys, the arrow keys and Ctrl+Z act on the drawing. Esc only closes the option windows, and Delete doesn't delete the element. Typing in its text fields stays there.
* [x] 25. Closing the panel's Mapiah window closes the panel too.
  * What happens to the panel when that window is minimized: not written down.
  * What happens to the panel when that window goes fullscreen: not written down.
* [x] 26. A panel works for a file in a secondary window too.
* [x] 27. The help describes popping out correctly:
  * [x] in English;
  * [x] in Portuguese.

## F. Quitting

* [x] 28. **(first)** With unsaved changes in a secondary window, quitting asks about them, and _Cancel_ keeps everything:
  * [x] with the main window's close button;
  * [x] with Alt+F4 in the main window.
* [x] 29. **(first)** Quitting with secondary windows and a popped-out panel open doesn't crash.

## G. Regular build

* [x] 30. The regular build (`flutter build windows --release`) shows no tab menu and no _Pop out to its own window_ button.

## Problems found

| Test | What I did | What happened |
|---|---|---|
|  |  |  |

## Not covered here

The two Windows installers (step 7 of the plan): checking them means running the release workflow, which publishes a release.
