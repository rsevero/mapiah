<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below. A few shortcuts have other keys there: the help inside Mapiah shows them._

<!-- /keys-note -->

_Menus show each item's shortcut at its right._

On macOS, Control+click does what a right click does, everywhere in Mapiah. To select several rows, use Command+click.

## Index
- [Projects and files](#projects-and-files)
- [Project commands](#project-commands)
- [Undo project commands](#undo-project-commands)
- [Text editor](#text-editor)
- [Dialogs](#dialogs)
- [Project command dialogs](#project-command-dialogs)
- [Files not included in the project](#files-not-included-in-the-project)
- [Run Therion dialog](#run-therion-dialog)

## Projects and files

| Function                                             | Shortcut                                                                                                             |
| ---------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------- |
| Close _Search in files_                              | Esc                                                                                                                  |
| Close the active tab                                 | Ctrl+W<!-- windows: Ctrl+W or Ctrl+F4 -->                                                                            |
| Find in the help page shown                          | Ctrl+F                                                                                                               |
| Full screen, on and off                              | F11<!-- macos: ⌃⌘F -->                                                                                               |
| Go to the next part of the window                    | F6                                                                                                                   |
| Go to the next tab                                   | Ctrl+Tab<!-- macos: ⌃Tab -->                                                                                         |
| Go to the previous part of the window                | Shift+F6                                                                                                             |
| Go to the previous tab                               | Ctrl+Shift+Tab<!-- macos: ⌃⇧Tab -->                                                                                  |
| Help                                                 | F1<!-- macos: F1 or ⌘? -->                                                                                           |
| Keyboard shortcuts                                   | Ctrl+K<!-- linux: Ctrl+K or Ctrl+? -->                                                                               |
| New project                                          | Ctrl+N                                                                                                               |
| Open a project and run Therion, with no project open | Ctrl+T                                                                                                               |
| Open project/file                                    | Ctrl+O or Ctrl+Shift+O                                                                                               |
| Open the _More actions_ menu                         | F10<!-- macos: — -->                                                                                                 |
| Open the right-click menu                            | Shift+F10<!-- linux: Shift+F10 or the Menu key --><!-- windows: Shift+F10 or the Menu key --><!-- macos: ⌃Return --> |
| Open the settings                                    | Ctrl+,                                                                                                               |
| Quit Mapiah                                          | Ctrl+Q                                                                                                               |
| Run Therion on the open project                      | T                                                                                                                    |
| Save all files with unsaved changes                  | Ctrl+Shift+E                                                                                                         |
| Save the active file                                 | Ctrl+S                                                                                                               |
| Save the active file under another name              | Ctrl+Shift+S                                                                                                         |
| Search in all the files of the project               | Ctrl+Shift+F                                                                                                         |
| Show the project tree by folder or structure         | Ctrl+Shift+B                                                                                                         |

### Without the mouse

**F6** goes from one part of the window to the next: the project tree, the drawing or text of the active tab, and the option windows open on the canvas. **Shift+F6** goes back.

In the project tree, choose a row with the arrow keys and press Enter to open it.

**Shift+F10<!-- macos: ⌃Return -->** does what a right click does: it opens the menu of a row of the tree or of a text, and the options on the canvas. Choose an item with the arrow keys and Enter, or press Esc to close the menu.

## Project commands

These shortcuts work anywhere in the window, also while you edit a text or a drawing. They need an open project.

Each one opens the dialog of the command. What is filled in, or suggested first, depends on where you are:

* **In the project tree**, with the focus in it: the row with the focus.
* **In a drawing:** the selected elements or scraps.
* **In the text of a `.th` file:** the survey, centreline or scrap around the cursor.

In the dialog, you can always choose something else.

* _Join_ starts with the selected points and lines, or with the selected scraps.
* _Rename station_ starts with the station of the selected point.
* _Rename scrap_ in a drawing starts with the selected scrap or, without one, with the active scrap.
* _Rename file_ renames the file of the row with the focus or, without one, the file of the active tab. The file must be part of the project.
* _Joins_ and _Coordinate systems_ are always for the whole project.

| Function           | Shortcut                        |
| ------------------ | ------------------------------- |
| Coordinate systems | Ctrl+Shift+C                    |
| Equate stations    | Ctrl+E                          |
| Fix station        | Ctrl+Shift+D                    |
| Join               | Ctrl+Shift+J<!-- macos: ⌥⌘J --> |
| Joins              | Ctrl+Shift+K                    |
| Rename file        | Ctrl+Shift+N                    |
| Rename scrap       | Ctrl+Shift+P                    |
| Rename station     | Ctrl+Shift+R                    |
| Rename survey      | Ctrl+Shift+Y                    |

## Undo project commands

These shortcuts work with the focus in the project tree, or with no file open.

| Function                      | Shortcut               |
| ----------------------------- | ---------------------- |
| Redo the last project command | Ctrl+Shift+Z or Ctrl+Y |
| Undo the last project command | Ctrl+Z                 |

## Text editor

These shortcuts work in the text of a configuration file, a `.th` file or a `.th2` file in text mode.

| Function                                       | Shortcut                       |
| ---------------------------------------------- | ------------------------------ |
| Close the find bar                             | Esc                            |
| Find in the active text file                   | Ctrl+F                         |
| Go to the next match                           | F3<!-- macos: ⌘G -->           |
| Go to the next match, in the find field        | Enter                          |
| Go to the previous match                       | Shift+F3<!-- macos: ⇧⌘G -->    |
| Indent the selected lines                      | Tab                            |
| Insert the highlighted autocomplete suggestion | Enter or Tab                   |
| Redo the last undone text edit                 | Ctrl+Shift+Z or Ctrl+Y         |
| Replace in the active text file                | Ctrl+H<!-- macos: ⌥⌘F -->      |
| Save the active text file                      | Ctrl+S                         |
| Show autocomplete suggestions                  | Ctrl+Space<!-- macos: ⌥Esc --> |
| Toggle comment of the selected lines           | Ctrl+/                         |
| Undo the last text edit                        | Ctrl+Z                         |
| Unindent the selected lines                    | Shift+Tab                      |

## Dialogs

These shortcuts work in every dialog, in the settings and in the option windows on the canvas.

| Function                 | Shortcut                     |
| ------------------------ | ---------------------------- |
| Cancel                   | Esc<!-- macos: Esc or ⌘. --> |
| Press the default button | Enter                        |

The default button is the main one, such as _Save_ or _Create_. It is another one only when the main button does something that can't be undone. In the _Replace all_ dialog, for example, it is _Cancel_.

If another button has the focus, Enter presses that one.

## Project command dialogs

These shortcuts work in the dialogs of _Equate stations_, _Fix station_, _Join_, _Joins_, _Rename file_, _Rename scrap_, _Rename station_, _Rename survey_ and _Coordinate systems_.

| Function                                    | Shortcut   |
| ------------------------------------------- | ---------- |
| Choose the highlighted suggestion           | Enter      |
| Close the dialog                            | Esc        |
| Go to the next or previous suggestion       | Down or Up |
| Rename, in the _New name_ or _New ID_ field | Enter      |

## Files not included in the project

These shortcuts work in the project tree.

| Function                                    | Shortcut    |
| ------------------------------------------- | ----------- |
| Add a file to the selection, or take it out | Ctrl+click  |
| Select a range of files                     | Shift+click |

## Run Therion dialog

| Function             | Shortcut |
| -------------------- | -------- |
| Close the dialog     | Esc      |
| Open generated files | O        |
| Rerun Therion        | T        |
