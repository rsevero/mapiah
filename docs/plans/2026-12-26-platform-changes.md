<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changes to follow the guidelines of Linux, macOS and Windows

**Date:** 2026-12-26
**Status:** changes agreed with the user on 2026-12-26. The [work plan](2026-12-26-platform-changes-work-plan.md) says in which order, and with which tests, to make the changes, and which are done. No test by hand has to come before it: see [What to check before the release](#what-to-check-before-the-release).

## What this document is
- It says everything that changes in Mapiah, in general and on each system. It joins the three studies: `2026-12-24-macos-guidelines.md`, `2026-12-25-linux-guidelines.md` and `2026-12-25-windows-guidelines.md`.
- The studies keep the reasons, the sources and the details. **Where they differ from this document, this one wins:** see [What changes in the studies](#what-changes-in-the-studies).
- "Today" was read in the code and in the help pages, not tried on each system.
- **In every table, bold is what changes** on that system. What isn't bold stays as it is today. No cell refers to another cell: each one says in full what that system gets.

## Rules
1. **The same letters and gestures on every system.** The main modifier is Ctrl on Linux and Windows, and Command (⌘) on macOS.
2. **A system differs only where it must:** where it reserves a key, or has a clear rule of its own.
3. **Fewer changes are better.** A key that works and breaks no clear rule stays. A missing standard key is added next to the current one.
4. **One place decides.** The main modifier and the order of dialog buttons are each decided in one place of the code, not in each window.

## Main modifier

| System  | Today                                   | Proposed                                                     |
| ------- | --------------------------------------- | ------------------------------------------------------------ |
| Windows | Ctrl, and the Windows key does the same | Only Ctrl. The Windows key is left to Windows                |
| Linux   | Ctrl, and Super does the same           | Only Ctrl. Super is left to the desktop                      |
| macOS   | ⌘, and Control does the same            | Only ⌘. Control is left to macOS, so ⌃A, ⌃E and ⌃K edit text |

Four places accept only Ctrl today, so ⌘ doesn't work in them on a Mac:
- Vertical panning with the wheel, setting an option on types that don't support it, and keeping the distance of the mirrored control point. They will use the main modifier.
- Showing the autocomplete suggestions (Ctrl+Space). It gets a key of its own on macOS: see [Keys that are replaced](#keys-that-are-replaced).

## Keyboard shortcuts
How to read the tables:
- "—" means no key.
- "Today" shows Ctrl for the three systems; on macOS, ⌘ does the same today, except in Ctrl+Space. The keys that macOS itself gives a program are only in its column.
- ⌘ is Command, ⇧ is Shift, ⌥ is Option (Alt) and ⌃ is Control.

### Keys that are replaced
The old key stops working on the systems where the new one is in bold.

| Function                                | Today            | Windows          | Linux            | macOS    |
| --------------------------------------- | ---------------- | ---------------- | ---------------- | -------- |
| Toggle loupe                            | Ctrl+Alt+Z       | **Z**            | **Z**            | **Z**    |
| Toggle direction ticks                  | Ctrl+Alt+R       | **D**            | **D**            | **D**    |
| Create map connection lines             | Ctrl+Alt+X       | **M**            | **M**            | **M**    |
| Merge areas                             | Ctrl+Alt+M       | **Ctrl+Shift+A** | **Ctrl+Shift+A** | **⇧⌘A**  |
| Save all files with unsaved changes     | Ctrl+Alt+S       | **Ctrl+Shift+E** | **Ctrl+Shift+E** | **⇧⌘E**  |
| Simplify lines, forcing Bézier curves   | Ctrl+Alt+L       | **B**            | **B**            | **B**    |
| Simplify lines interactively            | Ctrl+Alt+Shift+L | **Ctrl+Shift+I** | **Ctrl+Shift+I** | **⇧⌘I**  |
| Simplify lines, forcing straight lines  | Ctrl+Shift+L     | **Shift+B**      | **Shift+B**      | **⇧B**   |
| Toggle the border option                | B                | **Ctrl+B**       | **Ctrl+B**       | **⌘B**   |
| Hide the selected elements, or show all | Ctrl+H           | Ctrl+H           | Ctrl+H           | **⇧⌘H**  |
| Mirror vertically                       | Ctrl+M           | Ctrl+M           | Ctrl+M           | **⇧⌘M**  |
| Show or hide all grids                  | Ctrl+G           | Ctrl+G           | Ctrl+G           | **⌥⌘G**  |
| Join lines at coinciding extremities    | Ctrl+J           | Ctrl+J           | Ctrl+J           | **⇧⌘J**  |
| Show autocomplete suggestions           | Ctrl+Space       | Ctrl+Space       | Ctrl+Space       | **⌥Esc** |

- The first seven leave Ctrl+Alt, which Windows takes as AltGr. They change on every system, to keep the same letters.
- _Simplify lines, forcing Bézier curves_ was first Ctrl+Shift+B (⇧⌘B on macOS). The user changed it to Ctrl+B and then to B on 2026-12-30.
- _Simplify lines, forcing straight line segments_ changes on every system to go with B, as J and Shift+J convert line segments. It was first Ctrl+R (⌘R on macOS). The user decided it on 2026-12-30.
- _Toggle the border option_ leaves B to the simplification, and takes Ctrl+B. The user decided it on 2026-12-30.
- Z, D, M and B work only in the drawing area, like Mapiah's other single letters, and never while a text field has the focus.
- The last five change only on macOS, which uses ⌘H, ⌘M, ⌘G, ⌘J and ⌃Space for other things.

### Keys that are added
The current keys keep working.

| Function                  | Today            | Windows                  | Linux                         | macOS                |
| ------------------------- | ---------------- | ------------------------ | ----------------------------- | -------------------- |
| Redo                      | Ctrl+Shift+Z     | Ctrl+Shift+Z, **Ctrl+Y** | Ctrl+Shift+Z, **Ctrl+Y**      | ⇧⌘Z, **⌘Y**          |
| Close the active tab      | —                | **Ctrl+W, Ctrl+F4**      | **Ctrl+W**                    | **⌘W**               |
| Next tab                  | —                | **Ctrl+Tab**             | **Ctrl+Tab**                  | **⌃Tab**             |
| Previous tab              | —                | **Ctrl+Shift+Tab**       | **Ctrl+Shift+Tab**            | **⌃⇧Tab**            |
| New project               | —                | **Ctrl+N**               | **Ctrl+N**                    | **⌘N**               |
| Settings                  | —                | **Ctrl+,**               | **Ctrl+,**                    | **⌘,**               |
| Quit                      | the system's own | **Ctrl+Q**, Alt+F4       | **Ctrl+Q**, the desktop's own | ⌘Q                   |
| Help                      | F1               | F1                       | F1                            | F1, **⌘?**           |
| Keyboard shortcuts        | Ctrl+K           | Ctrl+K                   | Ctrl+K, **Ctrl+?**            | ⌘K                   |
| Zoom in                   | = or +           | = or +, **Ctrl++**       | = or +, **Ctrl++**            | = or +, **⌘+**       |
| Zoom out                  | - or _           | - or _, **Ctrl+-**       | - or _, **Ctrl+-**            | - or _, **⌘-**       |
| Zoom 1:1                  | 1                | 1, **Ctrl+0**            | 1, **Ctrl+0**                 | 1, **⌘0**            |
| Full screen               | —                | **F11**                  | **F11**                       | ⌃⌘F, of macOS itself |
| Find next, in text        | —                | **F3**                   | **F3**                        | **⌘G**               |
| Find previous, in text    | —                | **Shift+F3**             | **Shift+F3**                  | **⇧⌘G**              |
| Replace, in text          | inside Ctrl+F    | **Ctrl+H**               | **Ctrl+H**                    | **⌥⌘F**              |
| Next pane                 | —                | **F6**                   | **F6**                        | **F6**               |
| Previous pane             | —                | **Shift+F6**             | **Shift+F6**                  | **Shift+F6**         |
| Open the main menu        | —                | **F10** (_More actions_) | **F10** (_More actions_)      | ⌃F2, of macOS itself |
| Open the right-click menu | —                | **Shift+F10, Menu key**  | **Shift+F10, Menu key**       | **⌃Return**          |

- **Zoom:** `=`, `+`, `-`, `_`, the keys `1` to `5` and the mouse wheel stay as they are. Ctrl+= does the same as Ctrl++, so Shift isn't needed.
- **Redo:** tooltips and menus keep showing Shift+Z. Y is only in the list of shortcuts.
- **Ctrl+H** replaces in the text editors, and still hides elements in the drawing area.
- **Ctrl+W and Ctrl+Q** ask about unsaved changes first, and so does Ctrl+N when it replaces the open project.
- **Control on macOS:** ⌃Tab, ⌃⌘F and ⌃Return use the real Control key, as macOS does. Control isn't a second Command in them.
- **F6** moves among the project tree, the drawing area or text editor, and the open windows of options.
- **⌃F2** only helps once Mapiah's commands are in the menu bar of macOS.
- **F3 and F11** aren't used on macOS, where they show all the windows and the desktop.

### Keys that stay
On macOS, ⌘ takes the place of Ctrl, as today.

| Function                                       | Windows and Linux          | macOS      |
| ---------------------------------------------- | -------------------------- | ---------- |
| Open project/file                              | Ctrl+O or Ctrl+Shift+O     | ⌘O or ⇧⌘O  |
| Save                                           | Ctrl+S                     | ⌘S         |
| Save as                                        | Ctrl+Shift+S               | ⇧⌘S        |
| Open a project and run Therion                 | Ctrl+T                     | ⌘T         |
| Undo                                           | Ctrl+Z                     | ⌘Z         |
| Select all                                     | Ctrl+A                     | ⌘A         |
| Copy, cut, paste                               | Ctrl+C, Ctrl+X, Ctrl+V     | ⌘C, ⌘X, ⌘V |
| Duplicate                                      | Ctrl+D                     | ⌘D         |
| Show or hide all images                        | Ctrl+I                     | ⌘I         |
| Simplify lines                                 | Ctrl+L                     | ⌘L         |
| Split lines at the selected line points        | Ctrl+P                     | ⌘P         |
| Split the selected lines at their crossings    | Ctrl+Shift+X               | ⇧⌘X        |
| Bring forward, send backward                   | Ctrl+], Ctrl+[             | ⌘], ⌘[     |
| Bring to front, send to back                   | Ctrl+Shift+], Ctrl+Shift+[ | ⇧⌘], ⇧⌘[   |
| Bring forward, send backward, also             | Page Up, Page Down         | the same   |
| Bring to front, send to back, also             | Shift+Page Up, Shift+Page Down | the same   |
| Find in text                                   | Ctrl+F                     | ⌘F         |
| Search in files                                | Ctrl+Shift+F               | ⇧⌘F        |
| Toggle comment                                 | Ctrl+/                     | ⌘/         |
| Mirror horizontally                            | Alt+M                      | ⌥M         |
| Next scrap                                     | Alt+K                      | ⌥K         |
| List of images                                 | Alt+I                      | ⌥I         |
| Expand or collapse all the scraps              | Alt+Shift+K                | ⌥⇧K        |
| Switch between canvas and text mode            | F2                         | F2         |

Every key not listed in these tables stays the same on every system: the single letters, `/` in line edit, the arrows with or without Alt and Shift, Esc, Enter, Tab, Delete and Backspace.

### Keys that repeat
Agreed with the user on 2026-12-26. Holding one of these keys repeats its command, on every system. The delay before the first repetition and the speed are the ones set in the user's system.

| Function                                                      | Today                        | Proposed    |
| ------------------------------------------------------------- | ---------------------------- | ----------- |
| Move with the arrows, in the drawing area                     | Repeats                      | Repeats     |
| Undo, redo, in the text editors                               | Repeats                      | Repeats     |
| Undo, redo, in the drawing area                               | Once                         | **Repeats** |
| Zoom in, zoom out                                             | Once                         | **Repeats** |
| Bring forward, send backward                                  | Once                         | **Repeats** |
| Remove the last point of the line being drawn, with Backspace | Once                         | **Repeats** |
| Next tab, previous tab                                        | —                            | **Repeats** |
| Find next, find previous, in text                             | —                            | **Repeats** |
| Every other command                                           | Once, or repeats by accident | **Once**    |

- **Every other command** acts once for each press: what creates, pastes, duplicates, deletes, saves, runs Therion, opens a window, or turns something on and off. Today the shortcuts of the window, such as Ctrl+S, Ctrl+T and F2, are set up to repeat.
- **Backspace while drawing a line** only removes its points. Held after the last one it can remove, it doesn't go on to delete elements.
- **Typing and moving in text** repeat as in any other program.

### How keys are shown
- Tooltips, menus, the help pages and the list of shortcuts show the keys of the system in use: `Ctrl+Shift+A` on Windows and Linux, `⇧⌘A` on macOS.
- The order is Ctrl, Alt, Shift on Windows and Linux, and ⌃⌥⇧⌘ on macOS. Today Alt comes before Ctrl.
- The keys leave the texts of the tooltips, and the code adds them.
- The PDF guide keeps Ctrl, with a list of the macOS keys.

## Mouse with keys

| Action                                                | Today                                                      | Windows and Linux           | macOS                               |
| ----------------------------------------------------- | ---------------------------------------------------------- | --------------------------- | ----------------------------------- |
| Add to the selection of the drawing area, or take out | Shift+click                                                | **Ctrl+click**              | **⌘+click**                         |
| Add with a selection window                           | Shift+drag                                                 | **Ctrl+drag**               | **⌘+drag**                          |
| Select an area, then its border lines                 | Ctrl+click (lines) or Ctrl+Alt+click (area) on the border line | **Shift+click**         | **⇧+click**                         |
| The same, keeping the rest of the selection           | —                                                          | **Ctrl+Shift+click**        | **⇧⌘+click**                        |
| Scale with the same proportions                       | Ctrl+drag a handle                                         | **Shift+drag**              | **⇧+drag**                          |
| Scale from the center                                 | Shift+drag a handle                                        | **Alt+drag**                | **⌥+drag**                          |
| Scale with finer control                              | Alt+drag a handle                                          | **Ctrl+drag**               | **⌘+drag**                          |
| Move only horizontally or vertically                  | Ctrl+drag                                                  | Ctrl+drag                   | ⌘+drag                              |
| Rotate in steps of the snap angle                     | Ctrl+drag a corner handle                                  | Ctrl+drag                   | ⌘+drag                              |
| Keep the distance of the mirrored control point       | Ctrl+drag, also on macOS                                   | Ctrl+drag                   | **⌘+drag**                          |
| Set an option also on types that don't support it     | Ctrl+click, also on macOS                                  | Ctrl+click                  | **⌘+click**                         |
| Pan vertically                                        | Ctrl+wheel, also on macOS                                  | Ctrl+wheel                  | **⌘+wheel**                         |
| Pan horizontally                                      | Shift+wheel                                                | Shift+wheel                 | ⇧+wheel                             |
| Zoom                                                  | Wheel                                                      | Wheel                       | Wheel                               |
| Right-click menu                                      | Right click; on macOS, also Ctrl+click in the project tree | Right click                 | Right click, **⌃+click everywhere** |

- **"Today" shows Ctrl for the three systems.** On macOS, ⌘ does the same today, except where the table says "also on macOS". So a macOS cell with ⌘ that isn't bold is what a Mac user can already do. What changes there for all of them is that Control stops working as ⌘: see [Main modifier](#main-modifier).
- **Every gesture not listed here** stays the same, with ⌘ instead of Ctrl on macOS: Shift or Alt while dragging elements, Alt+click, Shift while rotating, Shift or Alt while drawing a line, and the keys with the size handle of a line point. `2026-12-26-current-platform-behavior.md` describes them.
- **One key adds to the selection** (decided by the user on 2026-12-28): Ctrl, as in Windows and in the project tree. Until then, Shift+click and Ctrl+click both did it, except on the border line of an area, where Ctrl+click replaced the selection. It is the same for clicks, selection windows and line points.
- **On the border line of an area,** Shift+click goes through the area, all its border lines and each one of them. With Ctrl too, each choice only replaces the previous one. Ctrl+Alt+click is no longer used.
- **Shift+drag** starts to move an element or line point that isn't selected, without snap. Ctrl+drag there draws a selection window that adds.
- **Ctrl+wheel** doesn't change to zoom, as other Windows programs do: the plain wheel already zooms.
- File tabs have a right-click menu only in Mapiah Multiwindow. There, Ctrl+click already opens it on macOS.
- On macOS, Control held down makes the whole press one of the right button, so a drag with it follows the setting of the pan button.

## Dialog buttons
The order on **macOS and Linux** is: other buttons, _Cancel_, and the main action at the right end. The order on **Windows** is: the main action, other actions, and _Cancel_ at the right end. Buttons are read from left to right.

### The rule

| Buttons                                  | Today          | Windows            | Linux and macOS |
| ---------------------------------------- | -------------- | ------------------ | --------------- |
| Action and _Cancel_, in dialogs          | Cancel, Action | **Action, Cancel** | Cancel, Action  |
| _OK_ and _Cancel_, in the option windows | OK, Cancel     | OK, Cancel         | **Cancel, OK**  |

Mapiah has both orders today, so every system has something to change.

### Each window

| Window                                        | Today                                           | Windows                                                            | Linux and macOS                                                    |
| --------------------------------------------- | ----------------------------------------------- | ------------------------------------------------------------------ | ------------------------------------------------------------------ |
| Option windows of the elements                | OK, Cancel                                      | OK, Cancel                                                         | **Cancel, OK**                                                     |
| Settings                                      | Save & close, Apply, Cancel, Reset all settings | **Save & close, Cancel, Apply**; _Reset_ apart, at the left        | **Cancel, Apply, Save & close**; _Reset_ apart, at the left        |
| File properties                               | Save & close, Close                             | Save & close, Close                                                | **Close, Save & close**                                            |
| Unsaved changes                               | Don't save, Cancel, Save all, Save              | **Save, Save all, Don't save, Cancel**                             | Don't save, Cancel, Save all, Save                                 |
| Open another project                          | Cancel, New window, Replace                     | **Replace, New window, Cancel**                                    | Cancel, New window, Replace                                        |
| New project, new folder, new file, add scrap  | Cancel, Create                                  | **Create, Cancel**                                                 | Cancel, Create                                                     |
| Size of an SVG image                          | Cancel, OK                                      | **OK, Cancel**                                                     | Cancel, OK                                                         |
| Include existing files                        | Cancel, Include                                 | **Include, Cancel**                                                | Cancel, Include                                                    |
| Include anyway                                | Cancel, Include anyway                          | **Include anyway, Cancel**                                         | Cancel, Include anyway                                             |
| Remove from project                           | Cancel, Remove (or Save and remove)             | **Remove, Cancel**                                                 | Cancel, Remove                                                     |
| Rename, equate, fix, join, coordinate systems | Cancel, Action                                  | **Action, Cancel**                                                 | Cancel, Action                                                     |
| Replace in all files                          | Cancel, Replace all                             | **Replace all, Cancel**                                            | Cancel, Replace all                                                |
| Open generated files                          | Cancel, Open                                    | **Open, Cancel**                                                   | Cancel, Open                                                       |
| Search and select                             | Reset, Cancel, Remove, Add, Set selection       | **Set selection, Add, Remove, Cancel**; _Reset_ apart, at the left | Cancel, Remove, Add, Set selection; **_Reset_ apart, at the left** |
| Simplify lines interactively                  | Reset, Close, Save, Cancel                      | **Save, Close, Cancel**; _Reset_ apart, at the left                | **Cancel, Close, Save**; _Reset_ apart, at the left                |
| Recover backups                               | Discard, Recover                                | **Recover, Discard**                                               | Discard, Recover                                                   |
| Discard backups                               | Cancel, Discard                                 | **Discard, Cancel**                                                | Cancel, Discard                                                    |
| File changed outside Mapiah                   | Load from disk, Keep my changes                 | **Keep my changes, Load from disk**                                | Load from disk, Keep my changes                                    |
| Anonymous usage data                          | No thanks, Yes                                  | **Yes, No thanks**                                                 | No thanks, Yes                                                     |
| Dialogs with only _Close_ or _OK_             | One button                                      | One button                                                         | One button                                                         |

- **Keys:** Return presses the default button and Esc cancels, on every system. On macOS, ⌘. also cancels.
- **Default button:** the main action, except in a dialog where any button does something that can't be undone. There, the default is a safe button, which loses nothing. It doesn't have to be _Cancel_. See [Default buttons](#default-buttons).
- **The order doesn't follow the default:** the buttons keep the places of the table also when the default isn't the main action.
- **Words:** questions use a verb instead of _OK_ or _Yes_. The option windows and the size of an SVG image keep _OK_, as they aren't questions.
- **Place:** the buttons are at the right side of the window. In the option windows, the settings and the file properties they are at the left today.
- **Attributes of an element:** this option window has icons instead of _OK_ and _Cancel_: one to save each attribute, and one to cancel at the right end. The order doesn't apply to it.
- _Run Therion_ keeps its order: its buttons don't confirm or cancel anything.

### Default buttons
Every dialog of the table above was read in the code. "Can't be undone" means that Mapiah's undo doesn't bring back what the button changes.

Dialogs with a button that can't be undone:

| Dialog                      | What can't be undone                                                                                  | Default today                   | Default          |
| --------------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------- | ---------------- |
| Unsaved changes             | _Don't save_ loses the changes                                                                        | Save                            | Save             |
| Recover backups             | _Discard_ deletes the backups                                                                         | Recover                         | Recover          |
| Discard backups             | _Discard_ deletes the backups                                                                         | Cancel                          | Cancel           |
| File changed outside Mapiah | _Load from disk_ loses the changes made in Mapiah                                                     | Keep my changes                 | Keep my changes  |
| Replace in all files        | _Replace all_ saves every changed file at once. Undo works only file by file, and each is saved again | None                            | **Cancel**       |
| Anonymous usage data        | _Yes_ sends data. _No thanks_ clears the counts kept for it, which aren't the user's work             | None                            | **Yes**          |
| Settings                    | _Apply_ and _Save & close_ replace the saved settings, and _Cancel_ doesn't bring them back           | None                            | **Save & close** |
| New project                 | _Create_ writes two files, which Mapiah doesn't delete. It never replaces a file                      | None                            | **Create**       |
| New folder, new file        | _Create_ makes a folder or a file, which Mapiah doesn't delete. It never replaces one                 | Create, with Return in the name | Create           |
| Remove from project         | _Save and remove_ first saves the files with unsaved changes. No file is deleted                      | None                            | **Remove**       |

- **Settings:** no button loses nothing, as _Cancel_ loses what was just typed. _Save & close_ is the default, as it does what the user asked for. _Reset all settings_ only fills the window: nothing is saved before _Apply_ or _Save & close_.
- **_Create_ is safe:** it only adds, and nothing that exists is changed.
- **_Remove_** is the default also when it reads _Save and remove_, which is the same button. It is safe: it saves as _Save_ does, and the removal itself is undone with Ctrl+Z.
- **Anonymous usage data:** _Yes_ is the default by the user's decision, although it isn't the safe button. The choice can be changed later in the settings.

In all the other dialogs every button can be undone, or changes nothing, so the default is the main action:
- **Option windows of the elements, file properties, add scrap, size of an SVG image, simplify lines interactively:** they run commands that Ctrl+Z undoes.
- **Include existing files, include anyway, rename, equate, fix, join, coordinate systems:** they change the text of the files without saving them, and Ctrl+Z undoes each file.
- **Open another project:** _Replace_ asks about unsaved changes first.
- **Open generated files, search and select:** they open files or change the selection.

Most of them have no default today: Return does nothing until a button has the focus. The ones with one are _Replace_ in _open another project_, _Include_ in _include existing files_, and Return in the name field of _add scrap_ and _rename_.

Outside the table, the text mode of a `.th2` file shows a bar, not a dialog, when its text can't be applied: _Keep editing_ and _Discard changes_, which loses the text typed. Return keeps typing in the editor, so the bar needs no default.

## Windows, title and menus

| Subject                    | Today                                         | Windows                                                         | Linux                                                           | macOS                                                                     |
| -------------------------- | --------------------------------------------- | --------------------------------------------------------------- | --------------------------------------------------------------- | ------------------------------------------------------------------------- |
| Title                      | _Mapiah_, in the regular build                | **_File name - Mapiah_, with a mark when something is unsaved** | **_File name - Mapiah_, with a mark when something is unsaved** | **_File name_, with a dot on the close button when something is unsaved** |
| Color of the title bar     | The system's                                  | **Light, as Mapiah**                                            | The desktop's                                                   | The system's                                                              |
| Recent files of the system | Not added                                     | Not added                                                       | **Added**                                                       | **Added, in _Open Recent_**                                               |
| Menu bar                   | None; on macOS, one without Mapiah's commands | None                                                            | None                                                            | **Full menu bar**                                                         |
| Move between windows       | The system's                                  | The system's                                                    | The desktop's                                                   | **⌘`**                                                                    |

- **Title:** it changes on the three systems.
  - **Name:** the name of the active file, without its path and without the project's name.
  - **Format:** _File name - Mapiah_ on Windows and Linux. Only the file name on macOS, whose windows don't show the program's name.
  - **Unsaved mark:** it is about the window, not about the active file. It shows while any file open in the window has unsaved changes, as closing the window asks about all of them. On Windows and Linux it is a `•` at the start of the title. On macOS it is the dot on the close button.
  - **Nothing open:** the title is _Mapiah_, as today.
- **Recent files on Windows:** the list of the taskbar icon isn't used for now.
- The menu bar of macOS needs a detailed plan of its own first. It is phase 4 of the macOS study.

## Changes in every system besides these
- **Accessibility** (postponed indefinitely by the user on 2026-12-27)**:** names for the icon buttons, no animations when the system asks for none, and a high contrast theme. First try the screen readers (Narrator, Orca, VoiceOver), the use with only the keyboard, and large text; list what is found, then fix it.
- **Keys used:** the drawing area tells the system which keys it used. Today it says that it used none, except the arrows, so the system may act on the same key. It matters most on macOS, where the menu bar has keys of its own. **It is done first,** before any key changes, so no key can act twice.
- **Command line:** `--help`, `--version`, and a message for an unknown option, which is ignored today.
- **Texts:** three dots become `…` in the three texts that have them. Capitals stay as `docs/english_glossary.md` says: only the first word.

## Changes in one system

### Windows
- The installer puts Mapiah in `Program Files` instead of `Program Files (x86)`. Updating from an older version must not leave two copies.

### Linux
- **Settings** move to the folders of the XDG specification, and users keep the ones they have: decision 4 of the Linux study, in full.
- **Applications menu:** category `Science;Geoscience;Maps;`, with keywords, a generic name and texts in Portuguese.
- **Icons:** 48×48, and SVG and symbolic ones if the original drawing exists.
- **Software centers:** shorter summary, right home page, missing links, Portuguese texts and release notes.
- **AppImage:** it includes the metainfo file, and the name of its icon is checked.

### macOS
- Only what the tables above say.

## What doesn't change
- Alt+M, Alt+K, Alt+I, Ctrl+[, Ctrl+], Ctrl+P and F2, although some guideline advises against each.
- Ctrl+H, Ctrl+L and Ctrl+M on Windows and Linux, although GNOME gives them other meanings. Ctrl+H gets GNOME's one, replace, only in the text editors.
- The Flatpak keeps its access to all the user's files, as a project's files refer to each other by path.
- No signing for now: the macOS app, the Windows installer and the AppImage.
- No menu bar on Windows and Linux.
- Dark appearance has a plan of its own, for the three systems.
- The drawing tools, the panels and the Material look.

## What changes in the studies
- **macOS, decision 1:** _merge areas_ is ⇧⌘A instead of ⌥⇧⌘M. The loupe, direction ticks, map connection lines, save all and two of the simplify commands also get new keys.
- **macOS, scope:** it says that Linux and Windows keep their keys. They don't: the keys with Ctrl+Alt and the keys that scale change on every system.
- **macOS, decision 6:** ⌘W only closes the active tab. With no tab open it does nothing, instead of closing the window.
- **macOS, additions:** ⌘Y, ⌘N, ⌘0, ⌘+, ⌘-, ⌃Tab, ⌥⌘F, F6 and ⌃Return.
- **macOS, phase 8:** about 40 messages have keys in their texts, not about 30.
- **Linux:** the proposals held for the joint analysis are decided here.
- **Linux, phase 4:** three texts have three dots, not two.
- **Windows, recommendation 1:** other keys for the loupe (Z, not F8), direction ticks, map connection lines, merge areas and save all.
- **Windows, recommendation 3:** rejected. Ctrl+wheel keeps panning.
- **Dialogs:** the studies say that _Cancel_ comes first in the dialogs read. The option windows, the settings and the file properties have the main action first.
- **Default button:** GNOME's rule in the Linux study, no default button for what can't be undone, isn't followed. Such dialogs get a safe default instead, on every system.
- The phases of the three studies are replaced by the work plan.

## Details
Also agreed with the user on 2026-12-26:
1. **Ctrl+W with no tab open** does nothing on every system, macOS included, as closing the window would quit Mapiah.
2. **Buttons at the right side** also in the option windows and the settings.
3. **Settings on Windows:** _Cancel_ comes before _Apply_, as in the windows of Windows itself.
4. **A safe default button** in every dialog with a button that can't be undone. It doesn't have to be _Cancel_.
5. **F6** also goes to the open windows of options.

## What to check before the release
The tests to do are in three short lists, in this order: [Linux](2026-12-26-platform-changes-manual-tests-linux.md), [Windows](2026-12-26-platform-changes-manual-tests-windows.md) and [macOS](2026-12-26-platform-changes-manual-tests-macos.md). They have only the most important of the checks below.

One session on each system, with the first version that has the new keys and gestures, before they are released. Automated tests can't show what the system itself does with a key. A key that fails gets another one, or the help explains it.

### macOS
It has the most new keys, and the most keys that the system keeps for itself.
- ⌥Esc, ⌃Tab, ⌃⇧Tab, ⌃Return and F6 reach Mapiah. ⌥Esc is also the key of _Speak selection_, for those who turn it on in the accessibility settings.
- ⇧⌘A and ⇧⌘M reach Mapiah, also with text selected. macOS may take them for two of its services, which search and open manual pages in Terminal.
- ⌘H hides Mapiah and ⌘M minimizes it. No key acts twice, once in Mapiah and once in the menu bar.
- ⌥M, ⌥K and ⌥I work, as Option also types special characters.
- ⇧+wheel pans to both sides, as macOS itself turns the wheel sideways when Shift is held.
- ⌃A, ⌃E and ⌃K edit text in a text field.

### Linux
On GNOME and KDE Plasma, and on one X11 desktop, such as Xfce. `packaging/linux/native/create_test_vms.sh` makes virtual machines with GNOME and KDE.
- Ctrl+Shift+E saves all the files with IBus running. Some versions of IBus may take it to type emojis.
- Alt+drag scales from the center, and Alt+click changes the active scrap. Some window managers may take them to move windows.
- F10 and F11 reach Mapiah.

### Windows
- With the Polish (Programmers) layout, AltGr with S, L, Z and X types letters and runs no command.
- F10, Shift+F10 and the Menu key open their menus.

### On the three systems
- Undo held in a big drawing stops as soon as the key is released, without going on with the repetitions still waiting.
- With the French and the Portuguese (Brazil ABNT2) layouts, the keys to zoom, to open the settings and to show the keyboard shortcuts work: Ctrl++, Ctrl+-, Ctrl+0, Ctrl+, and Ctrl+?, or the ones of macOS. They go by the character, not by the place of the key.

### With other changes
These are checked with their own change, whenever it is made:
- **Installer of Windows:** an update from an older version leaves only one copy of Mapiah.
- **Settings of Linux:** they are carried over to their new folders.
- **Title:** GNOME's header bar shows it.
- **Accessibility:** the trial comes first, as it finds what to fix. It holds back no other change.

## Release
- Every change of this document goes out in the same release, 2.0.0, which waits for all of them (decided by the user on 2026-12-26), except accessibility, postponed indefinitely on 2026-12-27. So habits change once and are explained once.
- Version: 2.0.0, decided by the user on 2026-12-26. Files stay the same and settings are carried over, but users must relearn keys and gestures.
- The help pages and shortcut lists change in English and Portuguese. The French ones are their translator's.
