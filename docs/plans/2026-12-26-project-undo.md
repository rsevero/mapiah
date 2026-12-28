<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Undo a project command in all its files

**Status:** approved by the user on 2026-12-26; all steps done on 2026-12-27, after `2026-12-26-drawing-undo-history.md`.

**Goal:** one undo (and redo) takes back a project command in every file it changed: `.th`, thconfig and `.th2`.

**What the code did before:** each text step of a project command had a `groupID`, which nothing read. The `.th2` steps had none.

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

## Implementation notes

**Checked against the undo history of drawings** (2026-12-27), as it was built after this plan was written. No decision changes, only these details:

- The `groupID` is in `MPUndoStep`, the entry of the undo stacks that history added, not in `MPUndoRedoCommand`.
- Step 4, "text mode before its first edit": undo in text mode now goes on to the drawing's history after the text edits, so the question comes whenever the command's step is the next one there.
- Steps 1 and 2 are one commit: the marks do nothing without what reads them.

**Steps 1 and 2** (2026-12-27):

- `TH2FileEditController.execute` takes an `undoGroupID`. The renames and _Join…_ pass the one of their `.th` files. Steps copied back into the history by a new change lose it (`MPUndoStep.withoutGroup`).
- `MPProjectUndoGroups` (`lib/src/auxiliary/mp_project_undo_groups.dart`) is the registry. A group has a type instead of a description, so that its text follows the interface's language. A command is registered once it is done, with only the files whose next step to undo is its own, and only when there are at least two.
- `THProjectController`: `nextUndoGroupOf`, `filesBlockingUndoGroup`, `splitUndoGroup`. A drawing whose text is being edited, or that isn't loaded, blocks its groups.
- A drawing's _Save as_ updates the groups in `MPGeneralController.renameFileController`, and a text file's in `saveTextProjectFileAs`.
- Tests: `t4204`.

**Step 3** (2026-12-27):

- `THProjectController.undoProjectCommand(group, redo:)` gives a `THProjectUndoResult`: `done`, `blocked` with the files that prevented it, or `notNow` (a drawing being saved, another undo running, or the project changed). Only `done` changes the files.
- It checks the files twice: at first, and again once the drawings left text mode and finished what was being drawn (`TH2FileEditController.prepareForProjectUndo`), as both can change their history. From the second check on, every file changes with no wait in between; the project is parsed again after that.
- Tests: `t4205`.

**Step 4** (2026-12-27):

- `MPProjectUndoAux.undoOrRedo` (`lib/src/auxiliary/mp_project_undo_aux.dart`) is the one entry point: the canvas calls it from `requestUndo` and `requestRedo`, and the text editor from `_handleHistory`, for text tabs and text mode. It runs the file's own undo at once when the next step belongs to no group.
- `MPProjectUndoDialog` asks. While it is open, further undos are ignored, so holding Ctrl+Z stops there. The files are named by their path from the project's folder.
- `THProjectUndoResult.textResults` has the new texts, so the text tab where undo was asked for shows its change selected, as in any undo.
- The help of the main page has a section for it, _Undo a project command_, and the pages that said otherwise about the renames and the joins were corrected here instead of in step 7.
- Tests: `t4206`.

**Step 5** (2026-12-27):

- The root row's menu has the undo of the last command done and the redo of the last one undone (`THProjectController.nextUndoGroup`), each only when there is one. They act at once, with no question, as their text already says what they do.
- `MPProjectUndoGroup.isUndone` tells the two apart. A new command drops the undone ones, whose steps a new change drops, or makes ordinary, in the files too.
- Tests: `t4207`.

**Step 6** (2026-12-27):

- `THProjectSearchController.executeReplaceAll` registers its group with all its targets. `registerUndoGroup` keeps only the files with a step of this run, so the skipped ones are left out.
- The confirmation of _Replace all_ said that it can't be undone as a single action: it now says how to undo it. The help of _Search in files_ was corrected here instead of in step 7.
- Tests: `t4208`.

**Step 7** (2026-12-27):

- Review of the texts: each step had already corrected the help that said otherwise and written its part of the _New features_ entry, so only `TODO.md` was left.
- For the French translator: the new messages are shown in English, `projectSearchReplaceConfirmBody` still says that _Replace all_ can't be undone in one action, and `mapiah_home_help.md`, `th2_file_edit_page_help.md` and `keyboard_shortcuts_edit.md` are outdated.

**Undo with the focus in the project tree** (2026-12-28, asked by the user):
- Ctrl+Z and Ctrl+Shift+Z undo and redo the last project command, as the menu of the root file, also with no file open in a tab. The filter of the tree keeps its own undo, and _Search in files_ too.
- They ask first, as a key doesn't name the command. When it can't be done, a message says why.
- _Undo_ and _Redo_ of the _Edit_ menu of macOS follow the same focus.
- Tests: `t4259`.
