<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Rename a file of the project

**Status:** approved by the user on 2026-12-27, who changed decision 4 (only the file's name is changed on disk). All steps done, except the tests by hand (see _Implementation notes_).

**Goal:** a _Rename file…_ command that renames a configuration, `.th` or `.th2` file on disk and changes every line of the project that reads it, after showing the changes. It does the `TODO.md` item _Rename file used in project_.

Today the closest command is _Save as_. For `.th` and configuration files it leaves the old file on disk and the changed lines unsaved. For `.th2` files it doesn't change the `input` lines at all.

## Where a project file is named
- **Configuration files:** `source` and `input` lines, and the `input` lines inside a `source … endsource` block.
- **`.th` files:** `input` lines, also inside surveys.
- **Not changed:** survey names and scrap IDs, `export -output` names, comments, and files outside the project that read this one.

## What I checked (Mapiah's code, and runs of Therion 6.3.4)
- **The file stays in its folder,** so its own lines and the image paths of a drawing keep working. In the lines that read it, only the last part of the path changes.
- **Each command finds files differently.** `THProjectParser` reads `source` paths from the root file's folder and `input` paths from the including file's, then tries Therion's search path. `THDirectiveRewriteAux` (used by _Save as_) and `THProjectNewFileAux.includeSitesIn` don't follow all of this, so neither can find the lines as it is.
- **Names:** Therion reads names with spaces, accents, `#`, `%`, `"` and several dots, quoted where needed. `THDirectiveLineAux.argument` already quotes them.
- **Extension left out:** Therion opens `a.v1.th` for `source a.v1`, but Mapiah takes `.v1` as the extension and reports a missing file.
- **`MPFileSystem.renameFile` replaces an existing file** without a warning.
- **Project undo** covers only commands that changed two or more files, and only their contents.
- **Auto save** wouldn't notice that a drawing with unsaved changes was renamed: its backup would keep the old path until the next edit.

## Decisions (approved by the user on 2026-12-27)
1. **Entry points:** _Rename file…_ in the right-click menu of the configuration, `.th` and `.th2` file rows, the root file included. On macOS, also in the _Project_ menu of the menu bar, after the other renames: there it renames the file of the active tab, and is disabled when that file isn't part of the project. Its shortcut is Ctrl+Shift+N, ⇧⌘N on macOS (asked by the user on 2026-12-27, step 8), also for the file of the active tab. Not on missing files, nor on files not included in the project.
2. **Only the name changes.** Moving to another folder is left out: it would also change the file's own lines and image paths.
3. **The extension stays** for `.th` and `.th2` files, and is shown beside the field. The name of a configuration file is edited whole, as it can be anything.
4. **Only the file's name is changed on disk, at once,** as VS Code does (decided by the user). The lines that read it change as unsaved edits, as in the other renames, and are written by _Save_ or _Save all_.
5. **Nothing else is saved.** The renamed file keeps its own unsaved changes, under its new name.
6. **The dialog lists the changes first:** the old and new names, then each line with its file and number. It says that the file is renamed at once, and that the project's files on disk have the old name until the changed files are saved.
7. **Refused, with the reason:**
   - an empty or unchanged name, or one with `/`, `\` or a control character; on Windows, also the characters and names Windows doesn't accept;
   - for a configuration file, a name ending in `.th` or `.th2` (added in step 2, approved by the user): Mapiah tells the kind of a file by its extension, and would no longer open it as a configuration file;
   - a name already used by a file on disk, an open tab or a missing file of the project. Changing only the case (`Cave.th` to `cave.th`) is allowed, also on Windows and macOS;
   - a new name with which a line would read another file, found through Therion's search path (see _The search path check_);
   - a name that the encoding of a file that reads it can't write;
   - while the project is parsing or Therion is running.
8. **Lines keep their form:** relative or absolute, quotes, comments and indentation. A line without the extension stays without it, unless the new name has a dot.
9. **Undo renames the file back** and undoes the edits of the lines, which are then unsaved. Ctrl+Z in a file that reads it asks _Undo_ or _Cancel_, without _Only in this file_. The root file's menu and the _Project_ menu of macOS have it too. Since 2026-12-28 (asked by the user), Ctrl+Z in the renamed file itself asks too, when the rename was the last thing done to it: see _Undo in the renamed file_.
10. **If undo can't rename it back** (another file changed since, or the old name is taken), the entry of both menus is disabled. Ctrl+Z then undoes only that file's line, and a message says that the file keeps its new name.

### The search path check
Mapiah can enforce it when it renames, since it already finds files by Therion's rules, the default search folders included (`THProjectSearchPath`). The plan of the rename finds the files again with the new name, and refuses it when:
- a changed line no longer leads to the renamed file. This can only happen to a line that finds it through the search path, when a file with the new name is in a folder Therion looks in first;
- a line that isn't changed would now lead to the renamed file, instead of the one it reads today.

It can't prevent what happens later, such as a file with that name added outside Mapiah, or a Therion with other search folders on another computer.

## Steps (one commit each, tests first, each with its EN/PT texts, help and changelog entry)
1. **Find the lines:** move the path rules of `THProjectParser` to a shared class, and build on it a finder of every line that reads a file, `source` blocks included. `includeSitesIn` uses it too, still leaving out the lines of blocks.
2. **Plan the edits:** `THFileRenameAux.plan` gives the new path, the new lines, the new text of each file, or the problem (decisions 7 and 8). It changes nothing. It includes the search path check.
3. **Move the open file:** one function that takes everything kept by path to the new one:
   - in `THProjectController`: pending and saved text, revisions, unsaved mark, undo history and groups, and `rootConfigPath`;
   - the tab and its controller, through `renameFileController`, in any window and also in text mode;
   - the selected and expanded rows of the project tree, the recent projects and the auto save backups;
   - for a renamed root, the root path that every open text tab holds.
4. **Apply:** `THProjectController.renameProjectFile`: check again, rename the file on disk, move the open file, change the lines as unsaved edits in one undo group, and parse the project once. If the file can't be renamed, nothing changes.
5. **Undo and redo:** `MPProjectUndoGroup` gets the old and new paths, and is registered also with one changed file or none. Undo and redo rename the file on disk first, and change the lines only if that worked. `MPProjectUndoAux.lastCommandItem`, which both menus use, also disables the entry when the old name is taken (decision 10).
6. **Dialog and entry points:** `MPRenameFileDialogWidget`, the entry of the project tree, the one of the _Project_ menu of macOS (`MPMenuBarController`), the help section _Rename a file_ and the dialog shortcuts.
7. **Review:** remaining texts, the _New features_ entry and `TODO.md`. Then rename each kind of file in a sample project and run Therion on it. What needs a try by hand, such as a case-only rename on Windows and macOS, is in the _Rename a file_ section of the tests by hand of each system (`2026-12-26-platform-changes-manual-tests-*.md`).
8. **Shortcut** (asked by the user on 2026-12-27, as the last phase): Ctrl+Shift+N, ⇧⌘N on macOS, opens the dialog for the file of the active tab, on every system. It does nothing when there is no tab or the file isn't part of the project. An entry in `MPShortcut`, which had no use for these keys, its text in the menus, and the keyboard shortcut and help pages. Since 2026-12-28 it first takes the file of the project tree's row with the focus: see [Start the shortcuts from the selection](2026-12-28-project-shortcuts-from-selection.md).

## Tests
From `t4221` on, in temporary folders and with `p.join`, so they pass on Windows:
- **Lines:** `source` in a configuration file of another folder, search path, `source` block, nested surveys, two lines that read the same file, continued and quoted lines, no extension, absolute paths, CRLF, files not in UTF-8.
- **Refusals:** each one of decision 7, checking that nothing changed on disk.
- **Unsaved changes:** in the renamed file, in a file that reads it, and an include line that is itself unsaved. After a rename, the files that read it are unchanged on disk and marked as unsaved.
- **Open files:** text tab, drawing on the canvas, in text mode and broken, root file with other tabs open, tab in another window.
- **Failures:** a failed rename, undo or redo on disk changes nothing.
- **Search path:** both cases of the check, and a file with the new name that no line would read, which doesn't prevent the rename.
- **macOS menu bar:** the entry follows the active tab, and is disabled without a tab or with a file that isn't part of the project.
- **Undo:** undo and redo with none, one and several changed files, and when blocked. Auto save after a rename.

## Implementation notes
**Step 1** (2026-12-27):
- `THIncludePathResolver` has the path rules moved out of `THProjectParser`, which uses it. `THIncludeLinesAux` finds the lines of one file with it.
- `THProjectController.includeLinesReading` gives every line of the project that reads a file, in the current text of the files, and `includeLinesOf` those of one file. `includePathResolver` gives the resolver, for the search path check of step 2.
- The files whose name has a directory part (`namesWithDirectory`), on which absolute paths depend, are now kept between parses. After an edit, Mapiah forgot them and could look for such a file in another place.
- _Remove from project_ and adding a file before or after another now also work for files found through the search path.
- Tests: `t4221`, `t4143`.

**Step 2** (2026-12-27):
- `THFileRenameAux.plan` gives a `THFileRenamePlan`: the new path, each changed line before and after, and the new text of each file; or the problem, with the line it is about. `THProjectController.planFileRename` calls it with the project's files.
- The new text is the one with the unsaved edits. No text for the disk is needed since decision 4 changed.
- The search path check doesn't parse the files again: `THIncludePathResolver.afterRename` finds the files of the same lines as they will be. A dialog that plans again at each letter gives `planFileRename` the lines it already found (`allIncludeLines`).
- A line without the extension also gets it when the new name ends in a non-ASCII character, which Therion drops at the end of a line on some systems.
- When a continuation splits the path itself, the line is written in one.
- Two more problems, not expected in practice: a file that isn't of the project (`notRenameable`), and a line whose path can't be found (`lineNotUnderstood`).
- The refusal while the project is parsing or Therion is running is left to steps 4 and 6.
- Tests: `t4222`.

**Step 3** (2026-12-27):
- `THProjectController.applyFileMove` moves everything kept by the file's path and applies the new tree in one action, so nothing sees them apart. The caller parses the project before, with the texts of `fileMoveOverrides`.
- For step 4: `applyFileMove` doesn't check that nothing changed since the texts were taken, nor that no parse or save is running; and it doesn't register the changed lines as edits. Step 4 does both, the edits in the same action.
- Also kept by path, and not listed in the step: the diagnostics of the last Therion run, the results of the project search (a new root clears them, as opening a project does) and the list of files not included.
- The selected row stays, such as a survey of the file, instead of going to the file's row as after _Save as_.
- The auto save backups are written again at once (`fileMoveCount`): they name the file they are of.
- The window knows a renamed tab by its controller, so its content isn't built again, and keeps its focus. It is so after _Save as_ of a text file too.
- Tests: `t4231`.

**Step 4** (2026-12-27):
- `THProjectController.renameProjectFile` renames the file and gives a `THFileRenameResult`. The file must have its new name on disk before the project is parsed, so when it can't be parsed, or a text changed or the project closed meanwhile, the file gets its old name back. If another file took the old name meanwhile, that one isn't replaced, and the result says it (`notRenamedBack`).
- It is refused (`busy`) while the project is parsing or a file is being read, saved or renamed. Saves, reverts and parses asked for during a rename wait for it. So a save can't write the old name again.
- The changed lines get the revision they were parsed with, so the project is parsed once.
- For step 6: the refusal while Therion is running, and the messages of each result.
- Tests: `t4228`.

**Step 5** (2026-12-27):
- `MPProjectUndoGroup.fileRename` has the old and new paths. `THProjectController.undoProjectCommand` renames the file on disk, parses the project and then changes everything in one action, as the rename itself does. If that fails, nothing changes.
- The rename also can't be undone when another file reads the new name since then: that file would read a name that is gone.
- After _Save as_ of the renamed file its rename can't be undone, since the old file stays on disk.
- The file may be renamed again later: each rename is undone in turn, the last one first.
- The question of Ctrl+Z says that the file is renamed on disk at once, and has only _Undo_ (or _Redo_) and _Cancel_.
- For step 6: the help section _Undo a project command_ gets the rename there, as nobody can rename a file yet.
- Tests: `t4229`.

**Step 6** (2026-12-27):
- `MPRenameFileDialogWidget` plans again at each letter, with the include lines found once when it opens (`MPDialogAux.renameFile`). `renameProjectFile` checks everything again.
- `MPTherionRunner.isAnyRunning` tells whether Therion is running from any window. The rename, its undo and its redo are refused meanwhile.
- The _New features_ entry of the changelog is written here instead of in step 7, as the command can already be used.
- The index of the help page didn't have _Rename a scrap_: it was added with _Rename a file_.
- For step 8: the item of the _Project_ menu has no keys yet.
- Tests: `t4230`.

**Step 7** (2026-12-27):
- Tried with Therion 6.3.4 on Linux, in a temporary project with a root file, another configuration file, two `.th` files and a `.th2` file, reading lines with quotes, comments and no extension. Each kind of file was renamed, also to names with a space, an accent, another dot and only another case. Each time Therion stopped at the old name until the changed files were saved, and then exported the map and the model. Undo gave back every file as it was.
- It showed that a path in quotes lost them when the new name didn't need them, against decision 8. Fixed in `THDirectiveLineAux.replaceFirstArgument`, with `keepQuotes`; _Save as_ still writes them only where needed.
- The tests by hand are written, not done yet.
- For step 8: add ⇧⌘N to the tests by hand of macOS, and Ctrl+Shift+N to those of Linux.
- Tests: `t4222`.

**Step 8** (2026-12-27):
- `MPShortcut.renameFile` is one of the project commands of the window, but acts on the file of the active tab. It also works in a project opened from a `.th` file, as the project tree does.
- The _Project_ menu of macOS now uses the same command of the window, so its own code for it is gone.
- In the project tree, the keys are shown only in the menu of the active tab's file, the one they rename.
- Tests: `t4230`, `t4223`.

## Risks
- **Until the changed lines are saved, the project on disk is broken:** Therion doesn't find the file, and discarding the changes leaves a missing file in the tree. The dialog says it (decision 6), and the changed files are marked as unsaved.
- **Something kept by path is forgotten** in step 3. Before writing it, search the controllers for every map and set with paths as keys.

## Found on the way, not part of this plan
Reproduced and fixed on 2026-12-28, with `t4250`:
- _Save as_ of a file read by a `source` line in a configuration file of another folder didn't update that line. `THDirectiveRewriteAux` now finds the files with `THIncludePathResolver` (`THDirectiveMove`), as the project tree and _Rename file…_ do.
- After _Save as_ of the root file, the other open text tabs kept the old root path and refused edits and saves.

**Undo in the renamed file** (2026-12-28, asked by the user in the tests by hand):
- The rename is no step of the file's own history. `MPProjectUndoGroup.renamePosition` keeps where that history was when the rename was done, undone or redone, and `THProjectController.nextFileRenameOf` gives the rename when the history is there again. A new change after undoing the rename makes it no longer redoable from the file.
- The question has a third button, _Undo the previous change_, when the file has one: without it, the changes made before the rename could no longer be undone with Ctrl+Z. Afterwards undo passes over the rename, and only the menus undo it.
- When the rename can't be undone, Ctrl+Z undoes the change before it, and a message says that the file keeps its name.
- When text typed in text mode is applied to the drawing after the rename, Ctrl+Z reaches the rename only after undoing that text, even what was typed before the rename.
- Tests: `t4229`.
- For the French translator: three new messages are shown in English, and `mapiah_home_help.md` is outdated.
