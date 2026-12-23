<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah Multiwindow: Manual Tests on Linux

The Linux checks of step 8 of the [phase 3A plan](2026-12-11-detachable-tabs-phase3a-multiwindow-build.md), to do on the debug build, with a final pass on the release build. This file is temporary: write the results into the plan, then delete it.

* **Commit tested:**
* **Date:**
* **Distribution and desktop (KDE, GNOME…):**

## Getting the app

In the root folder of the branch's worktree:

```bash
flutter pub get
flutter build linux --release --flavor multiwindow
```

Start it in a **Wayland** session, for sections A to H:

```bash
./build/linux/x64/multiwindow/release/bundle/mapiah
```

Start it under **X11**, for section I. This works from a Wayland session too, as long as it has XWayland:

```bash
GDK_BACKEND=x11 ./build/linux/x64/multiwindow/release/bundle/mapiah
```

Don't judge the speed with `flutter run`: it makes a debug build, which is much slower.

### With an NVIDIA graphics card: use Flutter 3.50.1

With Flutter 3.50.2 to 3.50.4 and NVIDIA's driver on Wayland, the windows open black. It's a bug of Flutter, not of Mapiah ([flutter/flutter#198260](https://github.com/flutter/flutter/issues/198260)), already fixed in Flutter's development version. The Mesa driver is no way around it: the main window shows, but popping out an option window fails.

Until a stable Flutter has the fix, test with Flutter 3.50.1, which doesn't have the bug. On this computer it is in `/devel/flutter-3.50.1`, next to the usual Flutter, which stays as it is. This builds and starts the debug version, from the main checkout:

```bash
cd /devel/mapiah
env PATH="/devel/flutter-3.50.1/bin:$PATH" scripts/task_run.sh feat_detachable_tabs_phase3a_step1_multiwindow_flavor run --flavor multiwindow
```

**Final pass**, once a stable Flutter has the fix: with the release build made with it, repeat the **(first)** tests, and open, resize and close a few windows.

## Before starting

* Use copies of your files, with at least one each of `.th2`, `.th` and `.thconfig`.
* Keep the terminal in sight: error messages appear there.
* Tick a test (`[x]`) when it passes. When it fails, leave it unticked and describe it in [Problems found](#problems-found).
* The tests marked **(first)** cover the basics and the risk of losing work: start with them if time is short.

**What is different from Windows, on purpose:**

* The desktop chooses where every window opens. Wayland doesn't let an app choose.
* The choices of an option open in a popup, which closes on a click outside it. It's attached to the popped-out options: it can't be moved by itself, and moves with it.

## A. Main window

* [x] 1. **(first)** The app starts, and with one window everything works as in the regular Mapiah.
* [x] 2. After quitting and restarting, the window's size comes back (its position doesn't, a known limitation):
  * [x] resized;
  * [x] maximized.
* [x] 3. The window can be minimized, maximized and restored.

## B. Moving tabs

* [x] 4. **(first)** _Move to new window_, in the menu of a right click on a tab, opens the tab in a window the same size as the original.
* [x] 5. **(first)** It keeps the tab's unsaved edits and undo history:
  * [x] `.th2`;
  * [x] `.th`;
  * [x] `.thconfig`.
* [x] 6. _Move to main window_ appears only in secondary windows, and moves the tab there.
* [x] 7. _Move to window ▸_ appears only when there is another secondary window to move to:
  * [x] in the main window, with one secondary window open;
  * [x] in a secondary window, with another secondary window open;
  * [x] resting the mouse on it opens the list of windows, and the first menu stays open;
  * [ ] choosing a window moves the tab to that window.
* [x] 8. _Move to new window_ is disabled on a secondary window's only tab.
* [x] 9. The menu opens where you clicked, in the right window.
* [x] 10. The menu closes when you go to another window. This was fixed on Windows, but never checked on Linux:
  * [x] with a click in another Mapiah window;
  * [x] with Alt+Tab.
* [x] 11. **(first)** Dragging a tab and releasing it outside the window opens it in a new window. This is the main doubt on Wayland, which may not tell Mapiah about the release. Release it:
  * [x] over the desktop;
  * [x] over another app's window;
  * [x] over another Mapiah window. This also opens a new window, instead of moving the tab into that one: a known limitation.
  * If nothing happens, write down whether the tab bar still works afterwards, or acts as if the tab were still being dragged:
* [x] 12. Dragging a tab along the tab bar reorders it:
  * [x] to the beginning;
  * [x] to the middle;
  * [x] to the end;
  * [x] the places next to the tab itself, where it wouldn't move, are not offered.
* [x] 13. Dropping a tab elsewhere in the window does nothing.
* [x] 14. A secondary window's only tab doesn't move when dragged out.

## C. Secondary windows

* [x] 15. These work in a secondary window, and the main window keeps working:
  * [x] the canvas, with the mouse and, if there is one, the trackpad;
  * [x] dialogs;
  * [x] option windows;
  * [ ] the file picker.
* [x] 16. Copying in one window and pasting in another works.
* [x] 17. **(first)** Closing a secondary window asks about its unsaved files, and _Cancel_ keeps the window and its tabs.
* [x] 18. Moving or closing a secondary window's last tab closes the window.
* [ ] 19. With two monitors, a window moved to the other one still draws and takes clicks correctly. Try monitors with different scales, if you have them.

## D. Focus and titles

* [x] 20. **(first)** After a change of window, the **first** key pressed acts on that window's file:
  * [x] after a click in the window;
  * [x] after Alt+Tab.
* [x] 21. Clicking a file in the main window's tree brings the window showing it to the front, with its tab focused. Some desktops only mark the window in the taskbar instead. Write down what happens:
  * With the window behind another one:
  * With the window minimized:
* [x] 22. The titles are right:
  * [x] the main window's says "Main window" ("Janela principal" in Portuguese), after the active file's name when there is one;
  * [x] a secondary window's shows its active file, without "Main window".

## E. Popped-out option windows

* [x] 23. These have a _Pop out to its own window_ button, and pop out and back:
  * [x] element options;
  * [x] scrap options, from the project sidebar;
  * [x] line segment options;
  * [x] line segment types;
  * [x] default options;
  * [x] point, line and area types;
  * [x] images;
  * [x] snap targets.
* [x] 24. Each of them opens large enough for its content, with nothing cut off and its buttons visible.
* [x] 25. **(first)** Choosing options, typing values and scrolling all work in it.
* [x] 26. It has no title bar of the desktop's. It can be resized by its edges and corners, and moved by its own title, including to another monitor.
* [x] 27. Write down how it behaves:
  * Where it opens:
  * Whether it stays above its Mapiah window when you click that window's title bar:
  * Whether it moves along when you move its Mapiah window (on Windows it stays in place):
* [x] 28. _Put back in the drawing area_ returns it to where it first opened, and _Close_ closes it.
* [ ] 29. It also closes on:
  * [x] a click on the canvas;
  * [x] Esc, and the element stays selected until the next Esc;
  * [x] a tab switch;
  * [x] moving the tab to another window;
  * [x] closing the file.
* [x] 30. **(first)** An option's choices:
  * [x] open next to the option's row, about as large as their content;
  * [x] move with the popped-out window;
  * [x] accept typing in their text fields (altitude and author, in the options of a point). This is the other main doubt on Wayland, which may not give the keyboard to a popup;
  * [x] close when a choice is made, on a click outside them, and when the popped-out window closes.
* [x] 31. With the popped-out window active:
  * [x] the zoom keys, the arrow keys and Ctrl+Z act on the drawing (undo also closes the option windows, which is expected);
  * [x] Delete and Backspace don't delete the element;
  * [x] typing in its text fields stays there.
* [x] 32. With the options open in the drawing area, not popped out, Delete and Backspace don't delete the element either.
* [x] 33. Closing its Mapiah window closes it too. Write down what happens to it when that window is minimized:
* [x] 34. A popped-out window works for a file in a secondary window too.

## F. Quitting

* [x] 35. **(first)** With unsaved changes in a secondary window, quitting asks about them, and _Cancel_ keeps everything:
  * [x] with the main window's close button;
  * [x] with Alt+F4 in the main window.
* [x] 36. **(first)** Quitting with secondary windows and a popped-out window open closes them all, without a crash. The terminal shows no error, such as "Segmentation fault", and is free for a new command.

## G. Speed

* [x] 37. Menus, moving and zooming the drawing, and opening a window feel as quick as in the regular Mapiah.

## H. Regular build

* [x] 38. The regular build shows no tab menu and no _Pop out to its own window_ button:

  ```bash
  flutter build linux --release
  ./build/linux/x64/release/bundle/mapiah
  ```

## I. X11

Mapiah Multiwindow runs as a single window here, since Flutter's multiple windows crash under X11.

* [x] 39. **(first)** It starts without crashing, and works as the regular Mapiah.
* [x] 40. A notice says that multiple windows need a Wayland session. It appears only once each time Mapiah starts.
* [x] 41. A right click on a tab opens no menu.
* [x] 42. Dragging a tab out of the window does nothing, and dragging it along the tab bar still reorders it.
* [x] 43. Option windows have no _Pop out to its own window_ button.
* [x] 44. Quitting asks about unsaved files.

## J. Optional

* [ ] 45. Sections B and E on a second desktop, such as GNOME if you tested on KDE. Each desktop places and focuses windows its own way. Write down which one:
* [ ] 46. With `--ide_bridge`, the IDE's request to show a file brings Mapiah to the front. It needs an IDE that links with Mapiah.

## Problems found

| Test | What I did | What happened |
|---|---|---|
|  |  |  |

## Not covered here

The two AppImages (step 7 of the plan). The _Mapiah Linux_ workflow, run by hand with _Test only_, builds them without publishing anything.
