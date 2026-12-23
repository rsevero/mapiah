<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah Multiwindow: Manual Tests on macOS

The macOS checks of step 8 of the [phase 3A plan](2026-12-11-detachable-tabs-phase3a-multiwindow-build.md), to do on the release build. This file is temporary: write the results into the plan, then delete it.

* **Commit tested:**
* **Date:**
* **macOS version and Mac (Apple silicon or Intel):**

## Getting the app

**Building it on the Mac**, in the `mapiah` folder:

```bash
git fetch origin
git switch feat_detachable_tabs_phase3a_step1_multiwindow_flavor
git pull --ff-only
flutter pub get
flutter build macos --release --flavor multiwindow
open "build/macos/Build/Products/Release-multiwindow/Mapiah Multiwindow.app"
```

**Or from GitHub**, without building:

1. Open **Actions → Mapiah macOS build → Run workflow**.
2. In _Use workflow from_ and in the commit field, give `feat_detachable_tabs_phase3a_step1_multiwindow_flavor`. `main` has no Multiwindow option yet.
3. Choose the `multiwindow` flavor and run it.
4. Download the artifact and unzip it, and the zip inside it.
5. In the folder of the app, run:

   ```bash
   xattr -dr com.apple.quarantine "Mapiah Multiwindow.app"
   ```

Don't judge the speed with `flutter run`: it makes a debug build, which is much slower.

## Before starting

* Use copies of your files, with at least one each of `.th2`, `.th` and `.thconfig`.
* Tick a test (`[x]`) when it passes. When it fails, leave it unticked and describe it in [Problems found](#problems-found).
* The tests marked **(first)** cover the basics and the risk of losing work: start with them if time is short.
* To see error messages, start the app from the Terminal. With the app from GitHub, moved to the Applications folder:

  ```bash
  "/Applications/Mapiah Multiwindow.app/Contents/MacOS/Mapiah Multiwindow"
  ```

  With the app built on the Mac, in the `mapiah` folder:

  ```bash
  "build/macos/Build/Products/Release-multiwindow/Mapiah Multiwindow.app/Contents/MacOS/Mapiah Multiwindow"
  ```

**What is different from Windows, on purpose:**

* The choices of an option are attached to the popped-out options: they have no title bar, can't be moved by themselves, and move with it. A click elsewhere in the popped-out options leaves them open.

## A. Main window

* [x] 1. **(first)** The app starts, and with one window everything works as in the regular Mapiah.
* [x] 2. After quitting and restarting, the window's size comes back (its position doesn't, a known limitation):
  * [x] resized;
  * [x] maximized (_Window → Zoom_, or a double click on the title bar).
* [x] 3. Full screen (the green button) works, and so does leaving it.
* [x] 4. The app is called "Mapiah Multiwindow" in the menu bar and in the Dock.
* [x] 5. In the menu bar, _Quit_, _Hide_ and _Minimize_ work.

## B. Moving tabs

* [x] 6. **(first)** _Move to new window_, in the menu of a right click (or Ctrl+click) on a tab, opens the tab in a window the same size as the original.
* [x] 7. **(first)** It keeps the tab's unsaved edits and undo history:
  * [x] `.th2`;
  * [x] `.th`;
  * [x] `.thconfig`.
* [x] 8. _Move to main window_ appears only in secondary windows, and moves the tab there.
* [x] 9. _Move to window ▸_ appears only when there is another secondary window to move to:
  * [x] in the main window, with one secondary window open;
  * [x] in a secondary window, with another secondary window open;
  * [x] resting the mouse on it opens the list of windows, and the first menu stays open;
  * [x] choosing a window moves the tab to that window.
* [x] 10. _Move to new window_ is disabled on a secondary window's only tab.
* [x] 11. The menu opens where you clicked, in the right window, and has rounded corners.
* [x] 12. A click in another Mapiah window closes the menu.
* [x] 13. Dragging a tab and releasing it outside the window opens it in a new window.
  * Releasing it over another Mapiah window also opens a new window, instead of moving it into that one: this is a known limitation.
* [x] 14. Dragging a tab along the tab bar reorders it:
  * [x] to the beginning;
  * [x] to the middle;
  * [x] to the end;
  * [x] the places next to the tab itself, where it wouldn't move, are not offered.
* [x] 15. Dropping a tab elsewhere in the window does nothing.
* [x] 16. A secondary window's only tab doesn't move when dragged out.

## C. Secondary windows

* [x] 17. These work in a secondary window, and the main window keeps working:
  * [x] the canvas, with the mouse and with the trackpad (scroll and pinch);
  * [x] dialogs;
  * [x] option windows;
  * [x] the file picker.
* [x] 18. Copying in one window and pasting in another works.
* [x] 19. **(first)** Closing a secondary window (its red button) asks about its unsaved files, and _Cancel_ keeps the window and its tabs.
* [x] 20. Moving or closing a secondary window's last tab closes the window.
* [x] 21. A secondary window in full screen works, and closing it doesn't disturb the others.

## D. Focus and titles

* [x] 22. **(first)** After a click in a window, the **first** key pressed acts on that window's file. In the early tests on macOS, the first key went to the previous window.
* [x] 23. The same after switching windows with Cmd+` (the key above Tab).
* [x] 24. Clicking a file in the main window's tree brings the window showing it to the front, with its tab focused:
  * [x] normally;
  * [x] with that window minimized: write down what happens: the secondary window is unminimized.
* [x] 25. The titles are right:
  * [x] the main window's says "Main window" ("Janela principal" in Portuguese), after the active file's name when there is one;
  * [x] a secondary window's shows its active file, without "Main window".

## E. Popped-out option windows

* [x] 26. These have a _Pop out to its own window_ button, and pop out and back:
  * [x] element options;
  * [x] scrap options, from the project sidebar;
  * [x] line segment options;
  * [x] line segment types;
  * [x] default options;
  * [x] point, line and area types;
  * [x] images;
  * [x] snap targets.
* [x] 27. Each of them opens large enough for its content, with nothing cut off and its buttons visible.
* [x] 28. **(first)** Choosing options, typing values and scrolling all work in it.
* [x] 29. **(first)** It has no title bar of the system's. It can be resized by its edges, and moved by its own title, including to another monitor, and its text fields accept typing.
* [x] 30. Write down how it behaves:
  * Where it opens: no problem found.
  * It stays above its Mapiah window when you click that window's title bar: yes.
  * It moves along when you move its Mapiah window (on Windows it stays in place): yes.
* [x] 31. _Put back in the drawing area_ returns it to where it first opened, and _Close_ closes it.
* [x] 32. It also closes on:
  * [x] a click on the canvas;
  * [x] Esc, and the element stays selected until the next Esc;
  * [x] a tab switch;
  * [x] moving the tab to another window;
  * [x] closing the file.
* [x] 33. **(first)** An option's choices:
  * [x] open next to the option's row, about as large as their content;
  * [x] have no title bar and move with the popped-out window;
  * [x] accept typing in their text fields (altitude and author, in the options of a point). This was the main doubt on macOS;
  * [x] close when a choice is made, on a click on their row or on the drawing, and when the popped-out window closes.
* [x] 34. With the popped-out window active:
  * [x] the zoom keys, the arrow keys and Cmd+Z act on the drawing (undo also closes the option windows, which is expected);
  * [x] Delete and Backspace don't delete the element;
  * [x] typing in its text fields stays there.
* [x] 35. With the options open in the drawing area, not popped out, Delete and Backspace don't delete the element either.
* [x] 36. Closing its Mapiah window closes it too. Write down what happens to it when that window:
  * is minimized: no problem found.
  * goes full screen: no problem found.
* [x] 37. A popped-out window works for a file in a secondary window too.

## F. Quitting

* [x] 38. **(first)** With unsaved changes in a secondary window, quitting asks about them, and _Cancel_ keeps everything:
  * [x] with the main window's red button;
  * [x] with Cmd+Q in the main window;
  * [x] with Cmd+Q in a secondary window;
  * [x] with _Quit_ in the Dock icon's menu.
* [x] 39. **(first)** Quitting with secondary windows and a popped-out window open doesn't crash. In the early tests, macOS crashed when a window outlived the main one:
  * [x] with the main window's red button;
  * [x] with Cmd+Q.
  * A crash can show only a moment later, as a "quit unexpectedly" message.

## G. Speed

* [x] 40. Menus, moving and zooming the drawing, and opening a window feel as quick as in the regular Mapiah.

## H. Regular build

* [x] 41. The regular build (`flutter build macos --release`) shows no tab menu and no _Pop out to its own window_ button.
* [x] 42. Mapiah and Mapiah Multiwindow can both be in the Applications folder.

## I. Optional

* [ ] 43. With `--ide_bridge`, the IDE's request to show a file brings Mapiah to the front. It needs an IDE that links with Mapiah.

## Problems found

| Test | What I did | What happened |
|---|---|---|
|  |  |  |

## Not covered here

The two DMGs (step 7 of the plan), which Codemagic's _Build MacOS test_ workflow builds without publishing anything.
