<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changes to follow the guidelines of Linux, macOS and Windows

**Date:** 2026-12-26
**Status:** changes agreed with the user on 2026-12-26. Nothing is implemented. A separate work plan will say in which order, and with which tests, to make them.

## What this document is
- It says everything that changes in Mapiah, in general and on each system. It joins the three studies: `2026-12-24-macos-guidelines.md`, `2026-12-25-linux-guidelines.md` and `2026-12-25-windows-guidelines.md`.
- The studies keep the reasons, the sources and the details. **Where they differ from this document, this one wins:** see [What changes in the studies](#what-changes-in-the-studies).
- "Today" was read in the code and in the help pages, not tried on each system.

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
- **Bold** is what changes on that system. "—" means no key.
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
| Simplify lines, forcing Bézier curves   | Ctrl+Alt+L       | **Ctrl+Shift+B** | **Ctrl+Shift+B** | **⇧⌘B**  |
| Simplify lines interactively            | Ctrl+Alt+Shift+L | **Ctrl+Shift+I** | **Ctrl+Shift+I** | **⇧⌘I**  |
| Hide the selected elements, or show all | Ctrl+H           | Ctrl+H           | Ctrl+H           | **⇧⌘H**  |
| Mirror vertically                       | Ctrl+M           | Ctrl+M           | Ctrl+M           | **⇧⌘M**  |
| Show or hide all grids                  | Ctrl+G           | Ctrl+G           | Ctrl+G           | **⌥⌘G**  |
| Join lines at coinciding extremities    | Ctrl+J           | Ctrl+J           | Ctrl+J           | **⇧⌘J**  |
| Show autocomplete suggestions           | Ctrl+Space       | Ctrl+Space       | Ctrl+Space       | **⌥Esc** |

- The first seven leave Ctrl+Alt, which Windows takes as AltGr. They change on every system, to keep the same letters.
- Z, D and M work only in the drawing area, like Mapiah's other single letters, and never while a text field has the focus.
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
| Simplify lines, forcing straight line segments | Ctrl+Shift+L               | ⇧⌘L        |
| Split lines at the selected line points        | Ctrl+P                     | ⌘P         |
| Split the selected lines at their crossings    | Ctrl+Shift+X               | ⇧⌘X        |
| Bring forward, send backward                   | Ctrl+], Ctrl+[             | ⌘], ⌘[     |
| Bring to front, send to back                   | Ctrl+Shift+], Ctrl+Shift+[ | ⇧⌘], ⇧⌘[   |
| Find in text                                   | Ctrl+F                     | ⌘F         |
| Search in files                                | Ctrl+Shift+F               | ⇧⌘F        |
| Toggle comment                                 | Ctrl+/                     | ⌘/         |
| Mirror horizontally                            | Alt+M                      | ⌥M         |
| Next scrap                                     | Alt+K                      | ⌥K         |
| List of images                                 | Alt+I                      | ⌥I         |
| Expand or collapse all the scraps              | Alt+Shift+K                | ⌥⇧K        |
| Switch between canvas and text mode            | F2                         | F2         |

Every key not listed in these tables stays the same on every system: the single letters, `/` in line edit, the arrows with or without Alt and Shift, Esc, Enter, Tab, Delete and Backspace.

### How keys are shown
- Tooltips, menus, the help pages and the list of shortcuts show the keys of the system in use: `Ctrl+Shift+A` on Windows and Linux, `⇧⌘A` on macOS.
- The order is Ctrl, Alt, Shift on Windows and Linux, and ⌃⌥⇧⌘ on macOS. Today Alt comes before Ctrl.
- The keys leave the texts of the tooltips, and the code adds them.
- The PDF guide keeps Ctrl, with a list of the macOS keys.

## Mouse with keys

| Action                                                | Today                                                                       | Windows and Linux           | macOS                               |
| ----------------------------------------------------- | --------------------------------------------------------------------------- | --------------------------- | ----------------------------------- |
| Add to the selection of the drawing area, or take out | Shift+click                                                                 | Shift+click, **Ctrl+click** | Shift+click, **⌘+click**            |
| Select only the border lines of an area               | Ctrl+click on the border line                                               | Ctrl+click                  | ⌘+click                             |
| Select only the area                                  | Ctrl+Alt+click on the border line                                           | Ctrl+Alt+click              | ⌥⌘+click                            |
| Scale with the same proportions                       | Ctrl+drag a handle                                                          | **Shift+drag**              | **⇧+drag**                          |
| Scale from the center                                 | Shift+drag a handle                                                         | **Alt+drag**                | **⌥+drag**                          |
| Scale with finer control                              | Alt+drag a handle                                                           | **Ctrl+drag**               | **⌘+drag**                          |
| Move only horizontally or vertically                  | Ctrl+drag                                                                   | Ctrl+drag                   | ⌘+drag                              |
| Rotate in steps of the snap angle                     | Ctrl+drag a corner handle                                                   | Ctrl+drag                   | ⌘+drag                              |
| Keep the distance of the mirrored control point       | Ctrl+drag, also on macOS                                                    | Ctrl+drag                   | **⌘+drag**                          |
| Set an option also on types that don't support it     | Ctrl+click, also on macOS                                                   | Ctrl+click                  | **⌘+click**                         |
| Pan vertically                                        | Ctrl+wheel, also on macOS                                                   | Ctrl+wheel                  | **⌘+wheel**                         |
| Pan horizontally                                      | Shift+wheel                                                                 | Shift+wheel                 | ⇧+wheel                             |
| Zoom                                                  | Wheel                                                                       | Wheel                       | Wheel                               |
| Right-click menu                                      | Right click; on macOS, also Ctrl+click in the project tree                  | Right click                 | Right click, **⌃+click everywhere** |

- **Every gesture not listed here** stays the same, with ⌘ instead of Ctrl on macOS: Shift or Alt while dragging elements, Alt+click, Shift while rotating, Shift or Alt while drawing a line, and the keys with the size handle of a line point. `2026-12-26-current-platform-behavior.md` describes them.
- **On the border line of an area,** Ctrl+click keeps its own meaning instead of adding to the selection.
- **Ctrl+Alt+click** stays, although the keys with Ctrl+Alt go: AltGr is only a problem while typing.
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

| Dialog                      | What can't be undone                                                                                  | Default today                   | Default                            |
| --------------------------- | ----------------------------------------------------------------------------------------------------- | ------------------------------- | ---------------------------------- |
| Unsaved changes             | _Don't save_ loses the changes                                                                        | Save                            | Save                               |
| Recover backups             | _Discard_ deletes the backups                                                                         | Recover                         | Recover                            |
| Discard backups             | _Discard_ deletes the backups                                                                         | Cancel                          | Cancel                             |
| File changed outside Mapiah | _Load from disk_ loses the changes made in Mapiah                                                     | Keep my changes                 | Keep my changes                    |
| Replace in all files        | _Replace all_ saves every changed file at once. Undo works only file by file, and each is saved again | None                            | **Cancel**                         |
| Anonymous usage data        | _Yes_ sends data. _No thanks_ clears the counts kept for it, which aren't the user's work             | None                            | **Yes**                            |
| Settings                    | _Apply_ and _Save & close_ replace the saved settings, and _Cancel_ doesn't bring them back           | None                            | **Save & close**                   |
| New project                 | _Create_ writes two files, which Mapiah doesn't delete. It never replaces a file                      | None                            | **Create**                         |
| New folder, new file        | _Create_ makes a folder or a file, which Mapiah doesn't delete. It never replaces one                 | Create, with Return in the name | Create                             |
| Remove from project         | _Save and remove_ first saves the files with unsaved changes. No file is deleted                      | None                            | **Remove**                         |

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

| Subject                    | Today                                         | Windows                                 | Linux         | macOS                                          |
| -------------------------- | --------------------------------------------- | --------------------------------------- | ------------- | ---------------------------------------------- |
| Title                      | _Mapiah_, in the regular build                | **Active file's name and unsaved mark** | **The same**  | **The same, with the dot on the close button** |
| Color of the title bar     | The system's                                  | **Light, as Mapiah**                    | The desktop's | The system's                                   |
| Recent files of the system | Not added                                     | Not now                                 | **Added**     | **Added, in _Open Recent_**                    |
| Menu bar                   | None; on macOS, one without Mapiah's commands | None                                    | None          | **Full menu bar**                              |
| Move between windows       | The system's                                  | The system's                            | The desktop's | **⌘`**                                         |

- The title shows the file's name without its path.
- The menu bar of macOS needs a detailed plan of its own first. It is phase 4 of the macOS study.

## Changes in every system besides these
- **Accessibility:** names for the icon buttons, no animations when the system asks for none, and a high contrast theme. First try the screen readers (Narrator, Orca, VoiceOver), the use with only the keyboard, and large text; list what is found, then fix it.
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
- The Flatpak keeps its access to all the user's files, as a project's files refer to each other by path.
- No signing for now: the macOS app, the Windows installer and the AppImage.
- No menu bar on Windows and Linux.
- Dark appearance has a plan of its own, for the three systems.
- The drawing tools, the panels and the Material look.

## What changes in the studies
- **macOS, decision 1:** _merge areas_ is ⇧⌘A instead of ⌥⇧⌘M. The loupe, direction ticks, map connection lines, save all and two of the simplify commands also get new keys.
- **macOS, decision 6:** ⌘W only closes the active tab. With no tab open it does nothing, instead of closing the window.
- **macOS, additions:** ⌘Y, ⌘N, ⌘0, ⌘+, ⌘-, ⌃Tab, ⌥⌘F, F6 and ⌃Return.
- **Linux:** the proposals held for the joint analysis are decided here.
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

## To try before or while implementing
- **Windows:** whether AltGr+S saves all the files in the text editor today. If so, that fix goes first. Also the dark title bar, the folder of the installer, and an update from an older version.
- **Linux:**
  - Ctrl+Shift+E: some versions of IBus may take it to type emojis. If so, _save all_ needs another key.
  - Alt+drag and Alt+click: some window managers may take them to move windows. This matters more now, as Alt+drag scales from the center.
- **macOS:**
  - ⌥Esc, ⌃Tab, ⌃Return and F6 reach Mapiah; ⌘H hides and ⌘M minimizes.
  - ⌥M, ⌥K and ⌥I work, as Option also types special characters.
  - ⇧+wheel pans to both sides, as macOS itself turns the wheel sideways when Shift is held.
- **Keyboards that aren't American:** Ctrl++, Ctrl+-, Ctrl+0, Ctrl+, and Ctrl+? on French and Portuguese ones. They go by the character, not by the place of the key.

## Release
- Keys, mouse and the way keys are shown go out in the same release on the three systems, so habits change once and are explained once.
- The rest can go in any release.
- Version: MINOR is suggested, as files stay the same and settings are carried over. The user decides.
- The help pages and shortcut lists change in English and Portuguese. The French ones are their translator's.
