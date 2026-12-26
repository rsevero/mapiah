<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Undo a project command in all its files

**Status:** approved by the user on 2026-12-26, to do after `2026-12-26-drawing-undo-history.md`.

**Goal:** one undo (and redo) takes back a project command in every file it changed: `.th`, thconfig and `.th2`.

**What the code does today:** each text step of a project command has a `groupID`, which nothing reads yet. The `.th2` steps have none.

## Decisions
1. **No separate stack.** The files' own histories stay the only ones, and a small registry in `THProjectController` lists each group: its command's name and its files. The `TODO.md` item suggests holding the texts and commands again, but two copies could disagree.
2. **"Not changed since"** means that the group's step is the next one to undo in every file. Typing something and undoing it doesn't block the group. Redo follows the same rule.
3. **Ctrl+Z or _Undo_ in one of the files asks**, as VS Code does: _Undo in all N files_ (default), _Only in this file_ or _Cancel_. Redo asks the same. Commands that changed a single file never ask.
4. **_Only in this file_ splits the group:** its other files keep their steps as ordinary ones and don't ask again.
5. **If another file changed since,** Ctrl+Z undoes only this file, as today, splits the group, and a message names the file that prevented the rest.
6. **Also in the project tree:** the root file's right-click menu gets _Undo Rename station_ (the last command's name) and its redo, since a rename may leave no tab open. They are disabled when the group can't be undone whole.
7. **Commands covered:** the three renames, _Coordinate systems…_, _Join…_ with the IDs it creates, a `join` line moved to another file, and _Replace all_ in the project. After _Replace all_, the undone files are unsaved. _Save as_ stays file by file: undo can't move the file back.
8. **Saving doesn't block the undo of a group,** thanks to `2026-12-26-drawing-undo-history.md`. The undone files are then unsaved.
9. **A drawing that lost its history blocks the group,** as a changed file does: one reloaded, or closed and not kept loaded. The message names it.

## Steps (one commit each, with tests, EN/PT texts, help and changelog entry)
1. **Mark the `.th2` steps:** optional `groupID` in `MPUndoRedoCommand`, kept by undo and redo, and dropped from the steps copied back. The renames and _Join…_ use one id for their `.th` and `.th2` files.
2. **Registry and check:** `MPProjectUndoGroup` (id, description, files), and a query that says whether a group can be undone or redone whole, or which file prevents it. `MPTextUndoHistory` gets a way to test its next step without applying it. Groups go when the project closes or is refreshed; _Save as_ updates the path.
3. **Undo and redo a group** in `THProjectController`: check every file first, change them all with no wait in between, then reparse. It is all or nothing. Files without a tab work too. A `.th2` file in text mode leaves it and goes back, but counts as changed if its text was edited.
4. **The question:** one dialog and one entry point for the text tabs (keys and buttons), the canvas (keys and buttons) and text mode before its first edit. Holding Ctrl+Z stops at the question.
5. **Project tree menu:** decision 6.
6. **_Replace all_:** register its group, leaving out the files it skipped.
7. **Review:** the help that now says otherwise (_Rename a station_, _Join_, _List and edit joins_, "There is no way to undo all the files in one step"), a _New features_ entry in 2.0.0, and `TODO.md`. The French help pages will be outdated: their translator is told.

## Tests that matter most
- A rename over a `.th` file with a tab, one without and a `.th2` file: undone, redone and undone again, each file ends exactly as it was.
- All files saved after the rename: undone in all of them, and all are marked unsaved.
- One file edited, or a drawing reloaded, in between: nothing changes in the others, and the message names the right file.
- _Only in this file_, then Ctrl+Z in another file of the group: no question.
- `flutter analyze` and the tests it touches after each step; at the end, `scripts/test_fast.sh`.
