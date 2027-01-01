<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below. A few shortcuts have other keys there: the help inside Mapiah shows them._

<!-- /keys-note -->

On macOS, Control+click does what a right click does, everywhere in Mapiah. To select several rows, use Command+click.

## Index
- [Files, help and undo](#files-help-and-undo)
- [Zoom, panning and view](#zoom-panning-and-view)
- [Selecting](#selecting)
- [Drawing](#drawing)
- [While you draw a line](#while-you-draw-a-line)
- [Editing the selection](#editing-the-selection)
- [Drawing order](#drawing-order)
- [Options](#options)
- [Moving](#moving)
- [Scaling, rotating and mirroring](#scaling-rotating-and-mirroring)
- [Lines and line points](#lines-and-line-points)
- [Scraps](#scraps)
- [Images](#images)
- [Project tree](#project-tree)
- [Project commands](#project-commands)
- [Undo project commands](#undo-project-commands)
- [Text mode](#text-mode)
- [Searching in text files](#searching-in-text-files)

## Files, help and undo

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
| Redo                                                 | Ctrl+Shift+Z or Ctrl+Y                                                                                               |
| Run Therion                                          | T                                                                                                                    |
| Save all files with unsaved changes                  | Ctrl+Shift+E                                                                                                         |
| Save file                                            | Ctrl+S                                                                                                               |
| Save file as                                         | Ctrl+Shift+S                                                                                                         |
| Show the project tree by folder or structure         | Ctrl+Shift+B                                                                                                         |
| Switch between canvas and text mode (`.th2`)         | F2                                                                                                                   |
| Undo                                                 | Ctrl+Z                                                                                                               |

You can hold the keys of some commands to repeat them: undo, redo, zoom in and out, bring forward, send backward, next and previous tab, and next and previous match in a text. The arrow keys that move what is selected also repeat. While you draw a line, hold Backspace to delete its last points one by one. Your system's settings decide how fast keys repeat.

### Without the mouse

**F6** goes from one part of the window to the next: the project tree, the drawing or text of the active tab, and the option windows open on the canvas. **Shift+F6** goes back.

In the project tree, choose a row with the arrow keys and press Enter to open it.

**Shift+F10<!-- macos: ⌃Return -->** does what a right click does: it opens the menu of a row of the tree or of a text, and the options on the canvas. Choose an item with the arrow keys and Enter, or press Esc to close the menu.

## Zoom, panning and view

| Function                                                | Shortcut                  |
| ------------------------------------------------------- | ------------------------- |
| Draw a zoom rectangle                                   | 5                         |
| Hide the selected elements, or show all the hidden ones | Ctrl+H<!-- macos: ⇧⌘H --> |
| Pan horizontally                                        | Shift+mouse wheel         |
| Pan to the other end of the selected line               | E                         |
| Pan vertically                                          | Ctrl+mouse wheel          |
| Toggle direction ticks on non-selected lines            | D                         |
| Toggle loupe                                            | Z                         |
| Toggle snap                                             | Shift+S                   |
| Zoom 1:1                                                | 1 or Ctrl+0               |
| Zoom in                                                 | =, + or Ctrl++            |
| Zoom in or out                                          | Mouse wheel               |
| Zoom out                                                | -, _ or Ctrl+-            |
| Zoom to the file                                        | 4                         |
| Zoom to the scrap                                       | 3                         |
| Zoom to the selection                                   | 2                         |

## Selecting

| Function                                                                      | Shortcut         |
| ----------------------------------------------------------------------------- | ---------------- |
| Add an element or a line point to the selection, or take it out               | Ctrl+click       |
| Add to the selection what is inside a selection window                        | Ctrl+drag        |
| Click the border line of an area: select the area, then its border lines      | Shift+click      |
| Click the border line of an area: the same, keeping the rest of the selection | Ctrl+Shift+click |
| Deselect all                                                                  | Esc              |
| Select all                                                                    | Ctrl+A           |
| Select tool                                                                   | C                |

## Drawing

| Function                                                     | Shortcut |
| ------------------------------------------------------------ | -------- |
| Create area                                                  | A        |
| Create freehand line                                         | F        |
| Create line                                                  | L        |
| Create map connection lines from the selected section points | M        |
| Create point                                                 | P        |
| Discard the freehand line, while you drag                    | Esc      |
| Finish the area                                              | Enter    |

## While you draw a line

| Function                                                                       | Shortcut                     |
| ------------------------------------------------------------------------------ | ---------------------------- |
| Delete the last line point                                                     | Delete or Backspace          |
| Delete the unfinished line                                                     | Esc                          |
| Finish the line                                                                | Enter                        |
| Keep a control point at a multiple of the snap angle                           | Shift+drag                   |
| Keep a line point at a multiple of the snap angle                              | Shift+click                  |
| Keep the mirrored control point at the same distance (_xTherion cubic smooth_) | Ctrl+drag                    |
| Make the last line segment a curve                                             | Shift+U                      |
| Make the last line segment straight                                            | Shift+L                      |
| Move the last line point by 1 screen pixel                                     | Alt+Arrow                    |
| Move the last line point by 10 screen pixels                                   | Alt+Shift+Arrow              |
| Move the last line point by 10 times the nudge factor                          | Shift+Arrow                  |
| Move the last line point by the nudge factor                                   | Arrow                        |
| Set the next control point separately (_xTherion cubic smooth_)                | Alt, after you start to drag |

## Editing the selection

| Function                                | Shortcut            |
| --------------------------------------- | ------------------- |
| Copy selected elements                  | Ctrl+C              |
| Cut selected elements                   | Ctrl+X              |
| Delete selected elements or line points | Delete or Backspace |
| Duplicate selected elements             | Ctrl+D              |
| Merge areas                             | Ctrl+Shift+A        |
| Paste elements                          | Ctrl+V              |

## Drawing order

| Function                         | Shortcut                        |
| -------------------------------- | ------------------------------- |
| Bring selected elements forward  | Ctrl+] or Page Up               |
| Bring selected elements to front | Ctrl+Shift+] or Shift+Page Up   |
| Send selected elements backward  | Ctrl+[ or Page Down             |
| Send selected elements to back   | Ctrl+Shift+[ or Shift+Page Down |

## Options

| Function                                             | Shortcut                    |
| ---------------------------------------------------- | --------------------------- |
| Close the option windows                             | Esc                         |
| Open the default options, with nothing selected      | O                           |
| Open the options of the selected elements            | O                           |
| Set an option also on types that don't support it    | Ctrl+click the option value |
| Set the azimuth in steps of 15°, on the compass      | Ctrl+click or Ctrl+drag     |
| Toggle the border option of the selected slope lines | Ctrl+B                      |
| Toggle the close option of the selected lines        | Shift+C                     |
| Toggle the reverse option of the selected lines      | R                           |
| Toggle the visibility option                         | V                           |

## Moving

These shortcuts move the selected elements, line points, control points or image.

| Function                             | Shortcut        |
| ------------------------------------ | --------------- |
| Move by 1 screen pixel               | Alt+Arrow       |
| Move by 10 screen pixels             | Alt+Shift+Arrow |
| Move by 10 times the nudge factor    | Shift+Arrow     |
| Move by the nudge factor             | Arrow           |
| Move from anywhere on the canvas     | Alt+drag        |
| Move only horizontally or vertically | Ctrl+drag       |
| Move without snap                    | Shift+drag      |

## Scaling, rotating and mirroring

These shortcuts work on an image in transform mode. They also work on the selected elements, with the _Enable element transforms_ setting on.

To rotate, first click the image or the selected elements.

| Function                                       | Shortcut                   |
| ---------------------------------------------- | -------------------------- |
| Mirror horizontally                            | Alt+M                      |
| Mirror horizontally, while you rotate elements | H                          |
| Mirror vertically                              | Ctrl+M<!-- macos: ⇧⌘M -->  |
| Mirror vertically, while you rotate elements   | V                          |
| Rotate                                         | Drag a corner handle       |
| Rotate in steps of the snap angle              | Ctrl+drag a corner handle  |
| Rotate with the opposite corner in place       | Shift+drag a corner handle |
| Scale                                          | Drag a handle              |
| Scale from the center to both sides            | Alt+drag a handle          |
| Scale with finer control                       | Ctrl+drag a handle         |
| Scale with the same proportions                | Shift+drag a handle        |

## Lines and line points

| Function                                                                | Shortcut                  |
| ----------------------------------------------------------------------- | ------------------------- |
| Add a line point between the selected ones                              | /                         |
| Bend a Bézier line segment, in line edit                                | Drag the curve            |
| Convert line segments to Bézier curves                                  | J                         |
| Convert line segments to straight                                       | Shift+J                   |
| Deselect all line points, in line edit                                  | Esc                       |
| Edit the line you double-click                                          | Double-click              |
| Edit the selected line                                                  | N                         |
| Join lines at coinciding ends                                           | Ctrl+J<!-- macos: ⇧⌘J --> |
| Leave line edit, with no line point selected                            | Esc                       |
| Set also the `l-size`, as you drag the arrow of a slope line point      | Alt+drag                  |
| Set also the `orientation`, as you drag the arrow of a slope line point | Ctrl+drag                 |
| Simplify lines                                                          | Ctrl+L                    |
| Simplify lines interactively                                            | Ctrl+Shift+I              |
| Simplify lines, forcing Bézier curves                                   | B                         |
| Simplify lines, forcing straight line segments                          | Shift+B                   |
| Split lines at the selected line points                                 | Ctrl+P                    |
| Split the selected lines at their crossings                             | Ctrl+Shift+X              |
| Toggle smooth                                                           | S                         |

## Scraps

| Function                                   | Shortcut  |
| ------------------------------------------ | --------- |
| Change the active scrap to the clicked one | Alt+click |
| Create scrap                               | K         |
| Go to the next scrap                       | Alt+K     |

## Images

| Function                | Shortcut                  |
| ----------------------- | ------------------------- |
| Add image               | I                         |
| Open the list of images | Alt+I                     |
| Show or hide all grids  | Ctrl+G<!-- macos: ⌥⌘G --> |
| Show or hide all images | Ctrl+I                    |

## Project tree

| Function                                             | Shortcut    |
| ---------------------------------------------------- | ----------- |
| Expand or collapse all the scraps of the active file | Alt+Shift+K |
| Expand or collapse the active scrap                  | Shift+K     |
| Select a range of elements                           | Shift+click |
| Select or deselect an element or scrap               | Ctrl+click  |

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

## Text mode

These shortcuts work in the text of a configuration file, a `.th` file or a `.th2` file in text mode.

In a `.th2` file, Ctrl+Z and Ctrl+Shift+Z undo and redo your edits to the text and then go on to the changes made on the canvas. On the canvas, they go through your edits to the text too.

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

## Searching in text files

* **Ctrl+F** searches the text of the active tab, also a `.th2` file in text mode. F3<!-- macos: ⌘G --> and Shift+F3<!-- macos: ⇧⌘G --> go to the next and to the previous match.
* **Ctrl+H<!-- macos: ⌥⌘F -->** also opens the field for the new text. On the canvas, Ctrl+H<!-- macos: ⇧⌘H --> hides elements.
* **Ctrl+Shift+F** opens _Search in files_ in the project tree, to search several files at once. It never searches `.th2` files, not even in text mode. Esc goes back to the project tree.

### Which files are searched

* _Open text tabs_: the configuration files and `.th` files open in tabs.
* _Project files_: all the configuration files and `.th` files of the project that can be written, open or not.

Click a match to open its file with the match selected. If the file has changed since the search, Mapiah searches again and selects the nearest match.

### Replacing in several files

_Replace all_ shows how many matches and files will change, and asks before it starts. It then replaces the text and saves the files.

To undo it, press Ctrl+Z in one of the files. Mapiah asks whether to undo it in all of them or only in that one. The undone files then have unsaved changes: save them to finish.

An open file that isn't part of the project is marked _Search only_. You can go to its matches, but _Replace all_ never changes or saves it.
