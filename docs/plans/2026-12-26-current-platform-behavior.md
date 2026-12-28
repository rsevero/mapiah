<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# How Mapiah behaves today on Linux, macOS and Windows

**Date:** 2026-12-26
**Status:** description of Mapiah at commit `3d44d483`, before 1.8.0. It decides and recommends nothing.

## Goal and scope
- One place that says what Mapiah does today in the subjects of the three studies: `2026-12-24-macos-guidelines.md`, `2026-12-25-linux-guidelines.md` and `2026-12-25-windows-guidelines.md`. It is a starting point for the analysis of the three systems together.
- The studies say what each system asks for and what to change. This document only says what happens now.
- It was read in the code, and **not tried on any system**. "Not found" means that a search of the code found nothing.
- It describes the regular build. What Mapiah Multiwindow does differently has a section of its own.
- When a phase of the three studies changes something described here, change it here in the same commit.

**Main key** below means Ctrl or Meta, either of them, on every system. Meta is Command on macOS, the Windows key on Windows and Super on Linux.

## In short
- **The same on the three systems:** almost all keys, the mouse, the dialogs and their button order, the light appearance and the window's title.
- **Different on macOS:** Ctrl+click on the project tree, the shortcuts shown in right-click menus, the menu bar, the pointer over things that can be moved, and no second Mapiah.
- **Different on Linux:** the title bar depends on the desktop, the window's position isn't restored on Wayland, and the settings of old versions are carried over.
- **Different on Windows:** the title bar follows the dark mode of the system, and a pinch on the trackpad doesn't pan at the same time.

## Keys

### The main key
- Ctrl and Meta do the same in nearly all shortcuts. No single place decides it: each part of the code checks both.
- Only Ctrl works, macOS included, for:
  - panning vertically with the wheel;
  - setting an option also on types that don't support it;
  - keeping the mirrored control point at the same distance, in _xTherion cubic smooth_;
  - opening the autocomplete list (Ctrl+Space).
- In text fields, cut, copy, paste and select all are Flutter's: Command on macOS, Ctrl elsewhere. The text editors accept both keys for undo and redo.
- The help pages say that Ctrl and Meta are interchangeable, without these exceptions.

### Where keys work
- **In the whole main window:** open, save, help, keyboard shortcuts, search in files and F2. T also runs Therion there, unless a text field has the cursor.
- **On the canvas:** the drawing keys. They also stop while a text field has the cursor.
- Letter shortcuts follow the letter, not its place on the keyboard. `/`, `1` to `5`, `+`, `=`, `-` and `_` follow the character typed.
- `1` to `5` don't check for Ctrl, Alt or Meta, unlike the other zoom keys.
- The canvas tells the system that it didn't use a key even when it did, except for the arrows. On macOS, the menu bar might then act on the same key, as with ⌘H and ⌘M. To be tried.

### Main key and a letter or sign

| Key | Alone | With Shift | With Alt |
|---|---|---|---|
| A | select all | | |
| C | copy | | |
| D | duplicate | | |
| F | find and replace, in a text editor | search in files | |
| G | show or hide all grids | | |
| H | hide the selection, or show all | | |
| I | show or hide all images | | |
| J | join lines | | |
| K | keyboard shortcuts | | |
| L | simplify lines | forcing straight segments | forcing Bézier curves; with Shift too, interactively |
| M | mirror vertically | | merge areas |
| O | open | open | |
| P | split at the selected line points | | |
| R | | | direction ticks |
| S | save | save as | save all |
| T | choose a project and run Therion, with none open | | |
| V | paste | | |
| X | cut | split lines at crossings | map connection lines |
| Z | undo | redo | loupe |
| [ | send backward | send to back | |
| ] | bring forward | bring to front | |
| / | toggle comment, in a text editor | | |
| Space | autocomplete, in a text editor (only Ctrl) | | |

- **Not found with the main key:** B, E, N, Q, U, W, Y, the comma, `?`, `+`, `-`, `0`, Tab and F4. So Mapiah has no key of its own to quit, close a tab, change tabs, create something or open the settings. On macOS, ⌘Q quits through the menu bar.
- Mirroring needs an image in transform mode, or the _Enable element transforms_ setting.

### Keys without the main key
- **Canvas tools and commands:** A, C, F, I, K, L, O, P and T. With a selection, also B, E, J, N, R, S and V. While rotating elements, H and V mirror.
- **With Shift:** J makes segments straight and K expands or collapses the active scrap. L and U change the last segment while drawing a line.
- **With Alt:** I opens the list of images, K goes to the next scrap and M mirrors horizontally. Alt+Shift+K expands or collapses all the scraps.
- **`/`** adds a line point between the selected ones, in line edit.
- **Arrows:** move the selection by the nudge factor, or by 1 screen pixel with Alt. Shift makes either 10 times as far.
- **Esc** cancels or clears the selection. **Enter** finishes a line or an area. **Delete** and **Backspace** delete.
- **Function keys:** F1 (help) and F2 (canvas or text mode). F3, F6, F10, F11, Shift+F10 and the Menu key: not found.

### How keys are shown
- The right-click menus of the text editor and the project tree show the keys of the system: `Ctrl+Shift+X` on Linux and Windows, `⇧ ⌘ X` on macOS. On Linux and Windows, Alt comes before Ctrl.
- About 40 messages, mostly tooltips, have the keys written in their text. They show Ctrl on macOS too.
- The tooltip of _Save as_ says Shift+Ctrl+S, while the others put Ctrl first.
- The help pages show Ctrl, with a note about Command at the start.

## Mouse and trackpad

### On the canvas
- **Click:** selects. **Main key+click:** adds to the selection, or takes out of it. **Double-click on a line:** edits it.
- **Shift+click:** on an area's border line, selects the area, then all its border lines, then each one. With the main key too, the rest of the selection stays.
- **Alt+click:** changes the active scrap.
- **Right click:** opens the options of the selection, or the default options with nothing selected. It isn't a menu.
- **Dragging:** moves the element under the pointer, or draws a selection window from an empty place. With the main key, the window adds to the selection.
  - Main key: moves only horizontally or vertically.
  - Shift: moves without snap.
  - Alt: moves the selection from anywhere.
- **Dragging a scale handle:** the main key keeps the proportions, Shift scales from the center, Alt gives finer control.
- **Dragging a rotation handle:** the main key turns in steps of the snap angle, Shift keeps the opposite corner in place.
- **Drawing a line:** Shift keeps the new line point, or its control point, at a multiple of the snap angle. In _xTherion cubic smooth_, Ctrl keeps the mirrored control point at the same distance, and Alt sets the next control point separately.
- **Dragging the size handle of a line point:** the main key also changes the orientation, and Alt also changes the size, when the point doesn't have them yet.
- **Panning:** drag with the right button or, by a setting, with the middle one.
- **Wheel:** zooms around the pointer. Shift+wheel pans horizontally, Ctrl+wheel vertically.
- On macOS, Mapiah doesn't turn Ctrl+click on the canvas into a right click.

### In the project tree and the tabs
- Main key+click selects or deselects an element, a scrap or a file outside the project. Shift+click selects a range of elements or files.
- Right click opens the menu of the row. Tabs have a menu only in Mapiah Multiwindow.
- On macOS, Ctrl+click is this right click, so only Command+click selects several rows.
- Tabs are closed with their button and moved by dragging. The wheel scrolls the tab bar.
- Dropping files from the file manager on the window: not found.

### Trackpad
- Two fingers pan. A pinch zooms around the selection or, without one, the middle of the canvas.
- **Linux:** a correction factor reduces the drag distance Flutter reports.
- **macOS:** the drawing keeps moving for a moment after a quick flick.
- **Windows:** while the pinch changes the zoom, the drawing doesn't pan.

### Pointer
- Over things that can be moved, macOS shows an open or closed hand, since Flutter has no move pointer there. Linux and Windows show the move pointer.

## Menus
- **In the window:** a bar of icon buttons. In a narrow window they become one _More actions_ menu, for which no key was found.
- **macOS menu bar:** Flutter's standard one, in English: _Mapiah_, _Edit_, _View_, _Window_ and _Help_.
  - _Preferences…_ (⌘,) has no action. There is no _File_ menu, and _Help_ has no items of Mapiah's.
  - _Edit_ has a _Find_ submenu with keys such as ⌘F, ⌥⌘F, ⌘G and ⇧⌘G. Nothing in the code connects it to Mapiah's own search.
  - _Enter Full Screen_, _Minimize_, _Hide_ and _Quit_ use macOS's own actions.
  - None of Mapiah's commands were added to it.
- **Linux and Windows:** no menu bar.

## Windows
- **Title:** always _Mapiah_, with no file name or mark for unsaved changes.
- **Title bar:**
  - Linux: a header bar on GNOME, and the desktop's own title bar elsewhere.
  - macOS: the system's.
  - Windows: the system's, dark when Windows uses dark mode for apps.
- **Place:** maximized the first time, and then as it was when closed. On Wayland only the size comes back. If the saved place no longer fits the displays, the window opens maximized.
- **Smallest size:** 480×360.
- **Full screen:** no command of Mapiah's own was found. macOS has it in its menu bar.
- **Closing:** closing the window quits Mapiah on the three systems, after asking about unsaved changes. On macOS, ⌘Q and the Dock's _Quit_ also ask.

## Dialogs
- Mapiah's dialogs and their order of buttons don't change with the system.
- **Most dialogs with a choice:** buttons at the right, with _Cancel_ before the action.
- **Unsaved changes:** _Don't save_, _Cancel_, _Save all_ (when there are more files) and _Save_.
- **Exceptions, where _Cancel_ or _Close_ isn't before the action:**
  - the option windows of the elements: _OK_ and _Cancel_, at the left. The window of the attributes has icons instead;
  - the settings: _Save & close_, _Apply_, _Cancel_ and _Reset all settings_, at the left;
  - the properties of a file: _Save & close_ and a button to close, at the left;
  - interactive line simplification: _Reset_, _Close_, _Save_ and _Cancel_, at the right.
- **Words:** many dialogs use a verb, such as _Create_ or _Rename_. _OK_ is still used in the option windows, for the size of an SVG image and in some messages.
- **Enter:** some dialogs start on a button, which Enter presses: _Save_ for unsaved changes, _Replace_ for another project, _Recover_ for backups, _Keep my changes_ for a file changed outside Mapiah. When discarding the backups, it is _Cancel_. In several others, Enter in a field creates or renames.
- **Esc:** closes most dialogs. The ones made not to close by a click outside include the recovery of unsaved work, the consent for usage data and the size of an SVG image.
- **Choosing files:** the dialogs of the system. The Flatpak asks for the desktop portals.

## Appearance and language
- Always light. The dark theme is commented out in the code.
- The same Material look and colors on the three systems. The system's accent color isn't used.
- The language is the system's by default, or the one chosen in the settings.
- Three texts still have three dots instead of `…`: the button to choose the folder of a new project, the message that names it, and the one shown while a file loads.

## Accessibility
- A few widgets that measure their own text, such as the text editor and the zoom field, read the system's text size. Flutter handles it for the others.
- Code for high contrast or for reducing animations: not found.
- Names written for screen readers were found only in the element rows of the project tree, the autocomplete list and the overlay behind some windows. Many icon buttons have only a tooltip.
- No description of the drawing for screen readers was found.

## Opening files and starting Mapiah
- **File types:** `.th`, `.th2` and `.thconfig` on the three systems. Linux also knows a file named just `thconfig`. The AppImage needs an integrator for this.
- **With Mapiah already open:** the file opens in it, and its window comes to the front. On Linux and Windows, the new launch sends its command line to the open Mapiah. On macOS, Finder sends the file.
- **Starting Mapiah again without a file:** Linux and Windows start a second Mapiah. On macOS, apps normally run once, so the open one is used.
- **_Open in a new Mapiah window_:** only on Linux and Windows.
- **Recent projects:** in Mapiah's own list. Code to add them to the system's lists: not found.
- **Command line:** `--th2`, `--thconfig`, `--therion_run_parameters`, `--new_instance` and `--ide_bridge`. There is no `--help` or `--version`, and an unknown option is ignored without a message.
- **Web links:** the system's browser. Linux tries the desktop portal first.

## Therion
Without a working path in the settings, Mapiah looks for Therion in:
- **Linux:** the `PATH`. The Flatpak runs the Therion installed outside the sandbox.
- **macOS:** a list of known folders, such as Homebrew's and MacPorts', then the `PATH`.
- **Windows:** the installation folder in the registry, then the `PATH`.

## Where Mapiah keeps its data
- **Settings, recent projects and the window's place**, all together. The places on macOS and Windows are those of the packages Mapiah uses:
  - Linux: `$XDG_DATA_HOME/org.mapiah.mapiah/shared_preferences.json`, by default in `~/.local/share`. Without that file, the settings are first copied from the folder of the old application ID, `io.github.rsevero.mapiah`.
  - macOS: the app's preferences, `org.mapiah.mapiah`, in `~/Library/Preferences`.
  - Windows: `%APPDATA%\Mapiah developers\Mapiah\shared_preferences.json`.
- **Auto save backups**, in an `Autosave` folder inside:
  - Linux: `$XDG_STATE_HOME/org.mapiah.mapiah`, by default in `~/.local/state`.
  - macOS: `~/Library/Application Support/org.mapiah.mapiah`. The French help still gives the folder of the sandbox, which Mapiah used up to 1.6.0.
  - Windows: `%LOCALAPPDATA%\Mapiah developers\Mapiah`.
- **In the Flatpak**, the Linux folders are inside `~/.var/app/org.mapiah.mapiah/`.
- **Line endings:** the default is CRLF on Windows and LF elsewhere.

## Packages
- **Linux:** AppImage, Flatpak, deb, rpm and AUR.
  - The menu entry is in the category `Graphics`, without keywords or translations.
  - The icons have 6 sizes, from 16 to 512 pixels, without 48.
  - The Flatpak can read and write all the user's files.
  - The AppImage isn't signed, and its recipe doesn't include the metainfo file.
- **macOS:** a DMG for Intel and Apple silicon, from macOS 12 on. It isn't signed with an Apple certificate, so macOS blocks the first launch. The app isn't sandboxed.
- **Windows:** an Inno Setup installer. Its script has no signing and doesn't turn on the 64-bit mode, so it seems to install in `Program Files (x86)`. The icon has 8 sizes.

## Mapiah Multiwindow
- Tabs can move to windows of their own, by dragging them out or with their right-click menu.
- The option windows open outside the canvas, in windows of their own. On Windows and macOS they open where they would be on the canvas. On Linux the desktop chooses the place.
- Under X11 it runs as a single window, as the regular build, and says so.
- The titles of its windows can include the name of the active file.
- The deb, the rpm, the AUR package and the Windows installer leave the file types to Mapiah.

## To try on real systems
Reading the code can't settle these:
- macOS: whether ⌘H, ⌘M and the other keys of the menu bar act in Mapiah, in the system or in both.
- macOS: whether Ctrl+Space reaches Mapiah or changes the input source.
- macOS: what Ctrl+click does on the canvas.
- Linux: whether Alt+drag, Alt+click and the shortcuts with Super reach Mapiah on each desktop.
- Windows: whether AltGr, on keyboards such as the Polish one, runs the Ctrl+Alt shortcuts while typing.
- Windows: which shortcuts with the Windows key reach Mapiah.
- All: whether Ctrl+1 to Ctrl+5 zoom, as `1` to `5` do.

## Where it is in the code
- **Main window's keys:** `lib/src/widgets/mp_workspace_window_widget.dart`.
- **Canvas keys and mouse:** `lib/src/state_machine/mp_th2_file_edit_state_machine/`, `lib/src/widgets/mp_listener_widget.dart` and `lib/src/auxiliary/mp_interaction_aux.dart`.
- **Text editor's keys:** `lib/src/widgets/th_text_editor_widget.dart`.
- **Shortcuts shown in menus:** `lib/src/auxiliary/mp_shortcut_aux.dart`.
- **Ctrl+click on macOS:** `lib/src/widgets/mp_mac_control_click_widget.dart`.
- **Window's place and closing:** `lib/src/controllers/mp_window_placement_controller.dart`.
- **Theme:** `lib/src/widgets/mp_material_app_widget.dart`.
- **Native side:** `linux/my_application.cc`, `macos/Runner/` and `windows/runner/`.
- **Packages:** `packaging/` and `AppImageBuilder.yml`.
