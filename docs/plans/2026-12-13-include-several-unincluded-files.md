<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Including Several Not-Included Files at Once

**Date:** 2026-12-13
**Status:** Implemented on 2026-12-13 (tests added to `t4073` and `t4074`). Decisions 1 and 2 were chosen by the user on 2026-12-13; the others follow from them.

Follows `2026-12-13-unincluded-project-files.md`, whose decision 12 left "including several files at once (multi-select, _Include all_)" for later. The user asked for it: select several of the files in the project folder that the project doesn't read, and include them together.

## 1. Decisions

1. **Where several files are selected**: in both places that list the not-included files.
   * The tree's _Not included in the project_ section: Ctrl+click (Cmd+click on macOS) adds a row to the selection or takes it out; Shift+click selects the rows from the last one clicked without Shift to the clicked one, as the tree shows them (so the filter's hidden rows stay out). Neither opens a tab: only a plain click opens a `.th2` file, as before.
   * The list dialog of the _Include existing file before / inside / after_ submenus: each file has a checkbox, a checkbox above the list checks or unchecks every file the filter shows, and _Include N files_ (also Enter) includes the checked ones. The submenu offers the dialog whenever it has two files or more, as _Choose several…_, or as _More…_ when the submenu is cut at `mpProjectUnincludedMenuMaxItems`.
2. **Where each file goes from the `+` button and the first menu entry**: each at its own default place (decision 6 of the earlier plan). When the selected files share one, the entry says _Include N files in <file>_; otherwise _Include N files, each at its default place_. A file without a default place (a `.th2` file with no project `.th` file in its folder or above) is left out and named in a snack bar; the action is disabled when no file has one. _Include in…_ lists the places every selected file can go (a `.th2` file in the selection leaves the configuration files out) and puts them all there.
3. **What the actions act on**: on a selected row, the whole selection; on a row outside the selection (the `+` button on hover, or its right-click menu), that row alone, without changing the selection.
4. **One edit per place**: the files going to one place get one line each, in list order, inserted together as a block where the line of one file would go (`THProjectNewFileAux.planSeveral`), in one edit of the including file and one reparse (`THProjectController.includeExistingFiles`). So _Undo_ in the including file's tab takes them out together, and their order is kept for every anchor, _after_ included. Files the including file already reads, or that were deleted meanwhile, are left out with the existing messages; the others are still included.
5. **Scrap id clashes**: asked file by file, as for one file. A `.th2` file is also checked against the scrap ids of the files included before it in the same action, since they land in the same survey. A file the user declines is left out; the others are still included.
6. **After including**: the last file included is selected and every included file revealed.
7. **The selection's state**: `THProjectUnincludedFilesController.selectedPaths`, plus the start of Shift ranges. It counts only while the tree's selected row (`THProjectController.activeSelectedNodeId`) is one of its files (`selectedPathsFor`), so selecting any other row, by a click or by switching tabs, drops it without extra bookkeeping. It is cleared when the project closes; a file that leaves the list leaves the selection with it.

## 2. Out of scope

* Keyboard selection in the tree (Shift+arrows, Ctrl+A).
* Drag and drop of the selected files onto a tree row.
* Multi-selection of the project's own rows.
