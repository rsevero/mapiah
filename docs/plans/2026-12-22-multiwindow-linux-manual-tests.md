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

### With an NVIDIA graphics card: use Mesa

With NVIDIA's driver on Wayland, the windows open black. It's a bug of Flutter 3.50.2 to 3.50.4, not of Mapiah ([flutter/flutter#198260](https://github.com/flutter/flutter/issues/198260)), already fixed in Flutter's development version.

Until a stable Flutter has the fix, start the app with the Mesa driver. This builds and starts the debug version, from the main checkout:

```bash
cd /devel/mapiah
env __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json scripts/task_run.sh feat_detachable_tabs_phase3a_step1_multiwindow_flavor run --flavor multiwindow
```

The same setting works with the release build, from the worktree:

```bash
env __EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json ./build/linux/x64/multiwindow/release/bundle/mapiah
```

* Don't judge the speed with Mesa.
* A black or flickering window, or a crash when opening or enlarging a window, may come from Flutter or Mesa. Write down what you did and what the terminal showed.

**Final pass**, once a stable Flutter has the fix: with the release build and NVIDIA's own driver, repeat the **(first)** tests, and open, resize and close a few windows.

## Before starting

* Use copies of your files, with at least one each of `.th2`, `.th` and `.thconfig`.
* Keep the terminal in sight: error messages appear there.
* Tick a test (`[x]`) when it passes. When it fails, leave it unticked and describe it in [Problems found](#problems-found).
* The tests marked **(first)** cover the basics and the risk of losing work: start with them if time is short.

**What is different from Windows, on purpose:**

* The desktop chooses where every window opens. Wayland doesn't let an app choose.
* A popped-out option window keeps its title bar.
* The choices of an option open in a popup, which closes on a click outside it and can't be moved.

## A. Main window

* [ ] 1. **(first)** The app starts, and with one window everything works as in the regular Mapiah.
* [ ] 2. After quitting and restarting, the window's size comes back (its position doesn't, a known limitation):
  * [ ] resized;
  * [ ] maximized.
* [ ] 3. The window can be minimized, maximized and restored.

## B. Moving tabs

* [ ] 4. **(first)** _Move to new window_, in the menu of a right click on a tab, opens the tab in a window the same size as the original.
* [ ] 5. **(first)** It keeps the tab's unsaved edits and undo history:
  * [ ] `.th2`;
  * [ ] `.th`;
  * [ ] `.thconfig`.
* [ ] 6. _Move to main window_ appears only in secondary windows, and moves the tab there.
* [ ] 7. _Move to window ▸_ appears only when there is another secondary window to move to:
  * [ ] in the main window, with one secondary window open;
  * [ ] in a secondary window, with another secondary window open;
  * [ ] resting the mouse on it opens the list of windows, and the first menu stays open;
  * [ ] choosing a window moves the tab to that window.
* [ ] 8. _Move to new window_ is disabled on a secondary window's only tab.
* [ ] 9. The menu opens where you clicked, in the right window.
* [ ] 10. The menu closes when you go to another window. This was fixed on Windows, but never checked on Linux:
  * [ ] with a click in another Mapiah window;
  * [ ] with Alt+Tab.
* [ ] 11. **(first)** Dragging a tab and releasing it outside the window opens it in a new window. This is the main doubt on Wayland, which may not tell Mapiah about the release. Release it:
  * [ ] over the desktop;
  * [ ] over another app's window;
  * [ ] over another Mapiah window. This also opens a new window, instead of moving the tab into that one: a known limitation.
  * If nothing happens, write down whether the tab bar still works afterwards, or acts as if the tab were still being dragged:
* [ ] 12. Dragging a tab along the tab bar reorders it:
  * [ ] to the beginning;
  * [ ] to the middle;
  * [ ] to the end;
  * [ ] the places next to the tab itself, where it wouldn't move, are not offered.
* [ ] 13. Dropping a tab elsewhere in the window does nothing.
* [ ] 14. A secondary window's only tab doesn't move when dragged out.

## C. Secondary windows

* [ ] 15. These work in a secondary window, and the main window keeps working:
  * [ ] the canvas, with the mouse and, if there is one, the trackpad;
  * [ ] dialogs;
  * [ ] option windows;
  * [ ] the file picker.
* [ ] 16. Copying in one window and pasting in another works.
* [ ] 17. **(first)** Closing a secondary window asks about its unsaved files, and _Cancel_ keeps the window and its tabs.
* [ ] 18. Moving or closing a secondary window's last tab closes the window.
* [ ] 19. With two monitors, a window moved to the other one still draws and takes clicks correctly. Try monitors with different scales, if you have them.

## D. Focus and titles

* [ ] 20. **(first)** After a change of window, the **first** key pressed acts on that window's file:
  * [ ] after a click in the window;
  * [ ] after Alt+Tab.
* [ ] 21. Clicking a file in the main window's tree brings the window showing it to the front, with its tab focused. Some desktops only mark the window in the taskbar instead. Write down what happens:
  * With the window behind another one:
  * With the window minimized:
* [ ] 22. The titles are right:
  * [ ] the main window's says "Main window" ("Janela principal" in Portuguese), after the active file's name when there is one;
  * [ ] a secondary window's shows its active file, without "Main window".

## E. Popped-out option windows

* [ ] 23. These have a _Pop out to its own window_ button, and pop out and back:
  * [ ] element options;
  * [ ] scrap options, from the project sidebar;
  * [ ] line segment options;
  * [ ] line segment types;
  * [ ] default options;
  * [ ] point, line and area types;
  * [ ] images;
  * [ ] snap targets.
* [ ] 24. Each of them opens large enough for its content, with nothing cut off and its buttons visible.
* [ ] 25. **(first)** Choosing options, typing values and scrolling all work in it.
* [ ] 26. It can be resized, and moved by its title bar, including to another monitor.
* [ ] 27. Write down how it behaves:
  * Where it opens:
  * Whether it stays above its Mapiah window when you click that window's title bar:
  * Whether it moves along when you move its Mapiah window (on Windows it stays in place):
  * What the close button of its title bar does, if it has one:
* [ ] 28. _Put back in the drawing area_ returns it to where it first opened, and _Close_ closes it.
* [ ] 29. It also closes on:
  * [ ] a click on the canvas;
  * [ ] Esc, and the element stays selected until the next Esc;
  * [ ] a tab switch;
  * [ ] moving the tab to another window;
  * [ ] closing the file.
* [ ] 30. **(first)** An option's choices:
  * [ ] open next to the option's row, about as large as their content;
  * [ ] accept typing in their text fields (altitude and author, in the options of a point). This is the other main doubt on Wayland, which may not give the keyboard to a popup;
  * [ ] close when a choice is made, on a click outside them, and when the popped-out window closes.
* [ ] 31. With the popped-out window active:
  * [ ] the zoom keys, the arrow keys and Ctrl+Z act on the drawing;
  * [ ] Delete and Backspace don't delete the element;
  * [ ] typing in its text fields stays there.
* [ ] 32. With the options open in the drawing area, not popped out, Delete and Backspace don't delete the element either.
* [ ] 33. Closing its Mapiah window closes it too. Write down what happens to it when that window is minimized:
* [ ] 34. A popped-out window works for a file in a secondary window too.

## F. Quitting

* [ ] 35. **(first)** With unsaved changes in a secondary window, quitting asks about them, and _Cancel_ keeps everything:
  * [ ] with the main window's close button;
  * [ ] with Alt+F4 in the main window.
* [ ] 36. **(first)** Quitting with secondary windows and a popped-out window open closes them all, without a crash. The terminal shows no error, such as "Segmentation fault", and is free for a new command.

## G. Speed

* [ ] 37. Menus, moving and zooming the drawing, and opening a window feel as quick as in the regular Mapiah.

## H. Regular build

* [ ] 38. The regular build shows no tab menu and no _Pop out to its own window_ button:

  ```bash
  flutter build linux --release
  ./build/linux/x64/release/bundle/mapiah
  ```

## I. X11

Mapiah Multiwindow runs as a single window here, since Flutter's multiple windows crash under X11.

* [ ] 39. **(first)** It starts without crashing, and works as the regular Mapiah.
* [ ] 40. A notice says that multiple windows need a Wayland session. It appears only once each time Mapiah starts.
* [ ] 41. A right click on a tab opens no menu.
* [ ] 42. Dragging a tab out of the window does nothing, and dragging it along the tab bar still reorders it.
* [ ] 43. Option windows have no _Pop out to its own window_ button.
* [ ] 44. Quitting asks about unsaved files.

## J. Optional

* [ ] 45. Sections B and E on a second desktop, such as GNOME if you tested on KDE. Each desktop places and focuses windows its own way. Write down which one:
* [ ] 46. With `--ide_bridge`, the IDE's request to show a file brings Mapiah to the front. It needs an IDE that links with Mapiah.

## Problems found

| Test | What I did | What happened |
|---|---|---|
|  |  |  |

## Not covered here

The two AppImages (step 7 of the plan). The _Mapiah Linux_ workflow, run by hand with _Test only_, builds them without publishing anything.
