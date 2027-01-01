<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Tests by hand: where project files are

The tests by hand of issue [#97](https://github.com/rsevero/mapiah/issues/97), whose plan is [Show where project files are](2027-01-01-project-file-locations.md). The automated tests use a fake file manager, so only these show that the real ones work.

Use a version with this change, 2.1.0 or later. Mark each test when it passes, and write below it what went wrong when it doesn't.

## Open containing folder
Use a project in a folder with a space, an accent and a comma in its name, such as `São João, test`.

For the two tests of missing files, open the `thconfig` of the example project in [auxiliary/project_file_locations](../../auxiliary/project_file_locations/). Its `missing_file.th` is missing from a folder that exists, `sections`, and its `lost.th` is in a folder that doesn't exist, `missing_folder`. Don't create them: _Create file_, in the same menu, would spoil the example.

### On every system
Each test is done once per system.

| Test | Linux | macOS | Windows |
|---|---|---|---|
| Right-click a file of the project tree and choose _Open containing folder_: the file manager opens the right folder, in front of Mapiah, with the file selected | [x] | [x] | [x] |
| The same from the tab of the file | [x] | [x] | [x] |
| The same for a file not included in the project | [x] | [x] | [x] |
| For a missing file whose folder exists, the folder opens with nothing selected | [x] | [x] | [x] |
| For a missing file whose folder doesn't exist, the entry is disabled | [x] | [x] | [x] |

### Linux only
- [x] The first test in the AppImage.
- [x] The first test in the Flatpak.

### Windows only
- [x] The first test with a folder that has a comma and no spaces, such as `a,b`. File Explorer may cut the path at the comma: see _Risks_ in the plan.

## Project tree by folder
Use a project with files in several folders.

### On every system
The shortcut is Ctrl+Shift+B, or ⇧⌘B on macOS.

| Test | Linux | macOS | Windows |
|---|---|---|---|
| The button at the top of the project tree changes from one way to the other, and the selected row stays in sight | [x] | [x] | [x] |
| The shortcut does the same | [x] | [x] | [x] |
| Right-click a folder and choose _Open folder_: the file manager opens that folder | [x] | [x] | [x] |
| After closing and opening Mapiah, the project is shown the way last chosen | [x] | [x] | [x] |

### On any one system
- [x] In the light and dark themes, the icons of the folder rows are easy to see.

### macOS only
- [x] _View_ has _Show project tree by folder_, with ⇧⌘B. After choosing it, the entry says _Show project tree by project structure_.

### Windows only
- [x] A project with files on two drives has a row at the top for each drive.
- [x] A folder written with other capitals in an `input` line is still one folder in the tree.
