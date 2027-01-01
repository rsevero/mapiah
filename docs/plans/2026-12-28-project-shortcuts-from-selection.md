<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Start the shortcuts of the project commands from the selection

**Status:** approved by the user on 2026-12-28, and implemented.

**Goal:** the keys of a project command do the same as its item in the right-click menu of what is selected, so every menu can show them. Until now they always started from the whole project, and only the menu of the root row showed them.

## Where a key starts from
The first that applies, found by `MPProjectCommandStart`:
1. **Project tree:** the row that has the keyboard focus.
2. **Drawing:** the selected elements or scraps, otherwise the drawing's file.
3. **Text of a `.th` file:** the innermost survey, centreline, map or scrap around the cursor, otherwise the file. A click on a survey in the tree puts the cursor on its line, so it covers those clicks too.
4. **Anything else,** also a file outside the project: the whole project.

## Decisions
| Command | Starts with |
| --- | --- |
| Rename station… | the station of the selected point; otherwise, the stations of the current survey first |
| Rename survey… | the survey of the row or around the cursor; nothing from a drawing |
| Rename scrap… | the selected scrap, or the active one of the drawing; in a `.th` file, the scrap around the cursor |
| Equate stations…, Fix station… | the stations of the current survey first |
| Join… | the selected points and lines, or scraps; nothing with an area selected |
| Rename file… | the file of the row with the focus, otherwise the one of the active tab |
| Joins…, Coordinate systems… | always the whole project |

- **_Joins…_ doesn't follow the cursor,** which is almost always in some survey: the `join` lines of the others would be hidden without the user asking. So its item on a survey row, which lists only that survey, shows no keys.
- **The _Project_ menu of macOS** starts from the same place, as it runs the same actions.
- **A right click on a survey or file row doesn't select it,** as before, so the keys act on what was selected already.
- **Text just typed:** the project is read again first, so the lines of its blocks are right.
- **Text mode of a `.th2` file:** the keys start from the file. The link between its lines and its elements isn't reliable once the text is edited.
