<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Show where project files are

**Status:** approved by the user on 2027-01-01, with the four recommendations of _Answers_. All the steps done. Still to do: the tests by hand of each system (_Open containing folder_ and _Project tree by folder_ in `2026-12-26-platform-changes-manual-tests-*.md`). Issue [#97](https://github.com/rsevero/mapiah/issues/97).

**Goal:** make a project file easy to find on disk. Its row shows its path, two new commands copy the path and open the folder, and the project tree can be shown by folder.

## Today (from the code)
- **Path:** only the tab of an open file shows it, as a tooltip (`MPFileTabWidget`). The rows of files not included in the project show their path from the project's folder; the other rows show only the file name.
- **Menus:** file rows and tabs already share one right-click menu widget (`THProjectTreeRowContextMenuWidget`), so the same two items fit both.
- **Opening a folder:** Mapiah has nothing for it. `openUrl` opens web pages, on Linux with `gio open`.
- **The tree:** `flattenVisibleNodes` turns the parsed project into rows, following `children`. Expansion is kept by row id, in one set shared by all windows.
- **Who depends on that structure:** `expandAncestorsOf`, `isTH2FileRowLoadEligible` and `_isTH2FileRowShownExpanded` follow `node.parent` to know what is above a row. By folder, something else is above it.
- **Repeated files:** a file read by two others is one node, shown twice in the tree.

## Decisions

### Path and commands
1. **Tooltip:** resting the pointer on the icon or name of a file's row shows its full path, as on the tab. The badges and the error dot keep their own tooltips. A missing file shows the path where Mapiah expected it. Files not included show the path above their current text.
2. **_Copy path_ and _Open containing folder_** go together at the end of the right-click menu, before _Remove from project_, on:
   - every file row: in the project, missing, not included, and open from outside the project;
   - every tab.

   Surveys, scraps and other rows inside a file don't have them.
3. **_Copy path_** copies the full path as the system writes it, with no quotes. With several files not included selected, it copies all their paths, one per line, as the other commands of that menu act on all of them.
4. **_Open containing folder_ also selects the file** where the file manager can do it:

   | System | Command | If it fails |
   |---|---|---|
   | Linux | `gdbus call` to `ShowItems` of `org.freedesktop.FileManager1` | open the folder with `openUrl` |
   | macOS | `open -R <file>` | open the folder with `openUrl` |
   | Windows | `explorer /select,<file>` | open the folder with `openUrl` |

   - The Flatpak needs one more permission, `--talk-name=org.freedesktop.FileManager1`. Without it, the folder still opens through `openUrl`.
   - `explorer` returns an error code even when it works, so only a failure to start it counts.
   - For a missing file, it opens the folder without selecting anything. It is disabled when the folder doesn't exist.
   - If nothing works, a message says so, with the folder's path.

### Project tree by folder
5. **What it shows:** folders, and in them the project's files. Folders come first, then files, each in alphabetical order, ignoring case. Each file is shown once.
6. **Inside a file:** its surveys, centrelines, maps and scraps, and the elements of a `.th2` file, as today. The files it reads are left out, since they are in their own folders. All the file's commands stay the same, including those of the root file.
7. **The top row** is the deepest folder that holds all the project's files, so files outside the root file's folder need no special case. On Windows, each drive has its own top row.
8. **A folder that holds only another folder** shares its row with it, as in VS Code: `data/2024`.
9. **Folder rows** have a folder icon, their path as tooltip, and _Copy path_ and _Open folder_ in their menu. Clicking one expands or collapses it.
10. **Expansion:** folders start expanded and files collapsed. Each way of showing the tree keeps its own expanded rows, so changing to the other and back loses nothing. The expanded scraps of a `.th2` file are common to both.
11. **Filter:** typing the name of a folder shows all the files in it. The rest works as today.
12. **_Not included in the project_ and the files open from outside the project** stay in their sections at the end. Mixing them in the folders would hide that Therion doesn't read them.

### Choosing how the tree is shown
13. **A button in the tree's header** changes it, shown only with a project open. The issue asks only for a shortcut, but few would find it. On macOS, the _View_ menu has the command too.
14. **Shortcut: Ctrl+Shift+B,** ⇧⌘B on macOS. No command uses these keys today. If the tree is hidden, or _Search in files_ is in its place, the shortcut also shows the tree.
15. **Remembered for each project,** by the path of its root file, in an internal setting (`Internal_ProjectTreeViews`). It keeps the 200 projects changed last. It follows a rename or _Save as_ of the root file. Clearing the recent projects doesn't clear it.
16. **New setting, _Show project tree_,** in the _Project tree_ section: _By project structure_ (default) or _By folder_. It applies at once to an open project without a remembered choice.
17. **All windows show the tree the same way,** as they already share its expansion and filter.

## Steps (one commit each, tests first, with their EN/PT texts, help and changelog entry)
1. **Tooltip and _Copy path_:** `MPFileLocationAux` with the menu items, used by the project rows, the rows not included and the tabs.
2. **_Open containing folder_:** `MPFileManagerAux`, with the function that runs processes replaceable in tests, and the permission of the Flatpak.
3. **Setting and remembered choice:** the enum `MPProjectTreeView`, the two settings, and a controller that says how the open project is shown. Nothing uses it yet, so the setting enters the settings page only in step 5.
4. **Rows by folder:**
   - `THProjectFolderTreeAux`: from the project's file nodes to folders and files. Pure, with a `p.Context` parameter, so Windows paths are tested on Linux;
   - `THProjectFolderRow`, a new kind of row, and its widget;
   - `flattenVisibleNodes` gets the children of a node from a function, which by folder leaves the files out;
   - `THProjectTreeUIController`: expanded rows for each way, and one function that says what is above a row. The three functions listed in _Today_ use it.
5. **Make it available:** header button, shortcut, _View_ menu, setting, help section _Show the tree by folder_ in the home page, settings help and keyboard shortcuts.
6. **Review:** remaining texts, `TODO.md`, the terms in the English and Portuguese glossaries, and the tests by hand of each system. Tell the French translator which pages are outdated.

Steps 1 and 2 are useful without the others, and could be released first.

## Tests
From `t4288` on, in temporary folders and with `p.join`, so they pass on Windows:
- **Folders:** one folder, nested ones, shared rows, files above and beside the root file's folder, two Windows drives, missing files, a file read twice, files that read each other, order.
- **Commands:** on every kind of row and on tabs; absent on surveys and scraps; the command run on each system, its fallback and the message when all fail; paths with spaces, accents and commas.
- **Both ways:** changing and coming back keeps the expanded rows; selecting an element on the canvas scrolls to its row; opening a tab expands the right folders; a `.th2` file loads only when its row shows.
- **Choice:** remembered after reopening, moved by a rename and by _Save as_ of the root file, default setting changed with a project open, limit of projects.
- **Existing tree tests** pass unchanged with the default setting.

By hand: _Open containing folder_ on Windows, macOS, and on Linux in the AppImage and the Flatpak, with a path that has spaces, accents and a comma.

## Risks
- **Something that still follows `node.parent`** would expand the wrong rows by folder. Before step 4, search `lib/` for every use of `parent` and of the expanded rows.
- **Narrow tree:** the header gets a sixth button, and the tree can be only 180 pixels wide. Check in step 5 that it fits, with the title shortened.
- **`explorer /select` and commas:** Windows may cut a path at a comma. If the test by hand shows it, call the system's own function (`SHOpenFolderAndSelectItems`) from the runner.

## Answers of the user (2027-01-01)
1. **Ctrl+Shift+B** is the shortcut (decision 14).
2. **Files not included stay in their own section** also by folder (decision 12).
3. **Path in the error list:** each line of the red summary above the tree also says which file the error is in, in step 1. It is the first use case of the issue, though not in its proposal.
4. **Version:** the unreleased version changes from 2.0.1 to 2.1.0 with step 1, as this is a new feature.

## Implementation notes
**Step 1:**
- `MPFileLocationAux.copyPathMenuItem` is shared by the project rows, the rows not included and the tabs. With one file it uses the text that broken files already had.
- The tabs had a right-click menu only in Mapiah Multiwindow. Now they have one in every build.
- The list of errors names each file by its path from the project's folder, which fits better in the narrow tree than the full one.
- Tests: `t4288`, `t4113`, `t4074`, `t3943`, `t3883`.

**Step 2:**
- `MPFileManagerAux` runs the commands of decision 4. `MPFileLocationAux.menuItems` gives both entries, and replaces `copyPathMenuItem`.
- On Windows, `/select,` and the path are two arguments, so that Dart quotes only the path. Whether `explorer` takes a path with a comma is still to be seen in the test by hand.
- `gdbus` waits up to 10 seconds, as the file manager may have to start first.
- With several files not included selected, _Open containing folder_ opens only the folder of the row clicked.
- The manifest of the Flatpak of Mapiah Multiwindow is made from the one of Mapiah, so it gets the permission too.
- The tests by hand are in the _Open containing folder_ section of each system's list (`2026-12-26-platform-changes-manual-tests-*.md`).
- Tests: `t4289`, `t3943`, `t4113`.

**Step 3:**
- `MPProjectTreeViewController` gives how the open project is shown (`view`) and changes it (`toggle`, `choose`). It keeps nothing itself: the choices are read from the setting each time.
- After _Save as_ of the root file, both files have the choice, as the old one stays on disk. A rename moves it.
- A choice equal to the default is also remembered, as the default may change later.
- `MPSettingID.isInSettingsPage` says which settings the page shows. For step 5: take `ProjectTree_DefaultView` out of it.
- On Linux the choices are in the state file, not in the one of the settings, as the recent projects are.
- The tests of steps 1 and 2 were renumbered, as `main` got a `t4285` and a `t4286` of its own.
- Tests: `t4290`, `t4220`.

**Step 4:**
- `THProjectTreeUIController._rowIdsAbove` says what is above a row in the way the tree is shown now. Expanding the rows above a file, and the two checks for loading a `.th2` file, use it.
- `expandedNodeIds` stays the one of the tree by project structure. By folder there are `expandedNodeIdsByFolder` and `collapsedFolderIds`, as folders start expanded.
- A `.th2` file expanded in either way stays loaded without a tab.
- After changing the way, the selected row is revealed in the new one.
- The filter ignores the names of the top folders, since every file is in them.
- Names that differ only in case are the same folder on Windows and macOS.
- Only tests can show the tree by folder so far: nothing in the app changes it until step 5.
- Tests: `t4291`, `t4292`.

**Step 5:**
- `MPWorkspaceWindowController.toggleProjectTreeView` is the shortcut's and the menu's. The button only changes the way, as the tree already shows.
- The button and the menu item say what they do now: _Show project tree by folder_ or _Show project tree by project structure_.
- The header fits in the narrowest tree, 180 pixels, but its title then has no room left.
- Tests: `t4293`, `t4290`, `t4213`.

**Step 6:**
- Both glossaries have the new terms: _by folder_, _by project structure_, _file manager_ and _folder_.
- `TODO.md` needed no change: it has no item for this.
- French: the outdated help pages are `mapiah_home_help.md`, `th2_file_edit_page_help.md`, `mp_settings_page_help.md` and both `keyboard_shortcuts_*.md`. Its translator writes them, and the 10 new messages.
