<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Undo history of text files

**Status:** planned on 2026-12-16, its decisions taken with the user the same day by voice; all 5 steps done the same day.

## 1. Goal

Each text file has one undo history of its own, kept by Mapiah rather than by its tab's text field, so that:

* the changes the project commands make to a `.th` or `thconfig` file without a tab (_Include in project_, _Remove from project_, _Equate stations…_, _Fix station…_, _Coordinate systems…_, _Rename station…_) can be undone in that file, once its tab is opened;
* a file's history survives closing and opening its tab again.

This is the first part of the `TODO.md` item "A project undo stack". The user chose one undo line per file, as anything crossing files would be confusing: undoing in a file undoes only that file's part of a project command. One undo step for a project command across all its files stays in `TODO.md`, for later.

## 2. Today

* A `.th` text tab uses Flutter's `UndoHistoryController`, owned by `THTextEditorWidget`: it goes when the tab closes, and starts over whenever the buffer's `baselineRevision` changes (a reload, for instance).
* A project command changes a `.th` file through `THProjectController._applyIncludingFileEdit`: with the file's tab open, through `THTextEditorController.setContent`, which the text field's history records; without it, through `registerTextContentChange`, with no undo at all, and opening the tab later doesn't bring it.
* A `.th2` file in text mode (`TH2TextEditController`) uses the same widget: Ctrl+Z undoes the drawing's history before the first text edit, and the text field's history after it. Leaving text mode turns the whole text session into one drawing command.
* `.th2` files on the canvas have their own `MPUndoRedoController`, which this plan doesn't change.

## 3. Decisions (taken with the user on 2026-12-16)

1. **One undo line per file.** Nothing crosses files.
2. **Lifetime:** a project file's history lasts while the project is open, also across closing and opening its tab again. It goes when the project closes or is refreshed, and when the file is reloaded from disk.
3. **Saving keeps the history.** Undoing after a save marks the file as unsaved again.
4. **Steps as today:** typing makes one step until a short pause; each command is one step: _Replace all_, _Toggle comment_, an autocomplete pick, a project command's change.
5. **No limit on the number of steps.** Each step keeps only the changed piece (its offset, the text removed and the text inserted) and the selection before and after, never the whole file, so the memory grows with what was edited, not with the file's size. Compressing the steps is left as a later improvement, should a file ever weigh: pieces this short gain little from it.
6. **`.th2` files in text mode** use the same history during the text session; before the first text edit, Ctrl+Z still undoes the drawing's history; leaving text mode still makes the session one drawing command.
7. **Ready for undo across files, as VS Code does it** (the user asked to look at VS Code): there each file has its own undo stack, and an edit of several files, such as renaming a symbol, is one element in the stack of each file it changed, knowing all of them; undoing it in one file asks whether to undo it in all those files or only in this one, and when another of them changed since, it is split and undone only in this file. Here, each step a project command makes carries the id of its command (`groupID`), unused for now, so that the later part of the `TODO.md` item can ask the same question.

## 4. Open points, all confirmed by the user on 2026-12-16

* **Files outside the project** (a text tab with no project, or a file the project doesn't include) keep their history in their editor controller, while the tab is open: the project can't hold it.
* **Unsaved mark:** a file is marked unsaved whenever its text differs from the file on disk; undoing back to the saved text clears the mark, as in VS Code.
* **Cursor:** undo and redo put the selection back where it was before the step (undo) or after it (redo), and scroll to it.
* **Revert** (the toolbar's _Revert_) is a step too, so it can be undone, unlike a reload from disk, which drops the history (decision 2).
* **_Save as_** moves the history with the file to its new path: it is the same text in the same tab, and most editors keep undo after _Save as_; the old file stays on disk as it was.
* **No new toolbar buttons:** Ctrl+Z and Ctrl+Shift+Z (Cmd on macOS) as today.

## 5. Steps

1. **The history** (`MPTextUndoHistory`, pure Dart): records a change from the old and new text and the selections, as one piece (the common prefix and suffix left out), with an optional `groupID` (decision 7); groups typing into the previous step while the pieces touch and the pause is shorter than `mpTextUndoGroupMilliseconds`, unless the change is marked as a step of its own (decision 4); `undo`/`redo` give the new text and selection; a new change after undo drops the redo steps. Tests: grouping by time and by place, commands as steps, undo/redo of insertions, deletions and replacements, CRLF, a long history, redo dropped.
2. **Project files** (`THProjectController`): one history per canonical path, recorded in `registerTextContentChange`, the single path of every project text change; project commands, _Replace all_ and the other commands mark their changes as steps of their own, the project commands with one `groupID` per command run. Undo and redo of a file go through the same path without recording. Dropped on close, refresh and reload from disk, moved on _Save as_. The unsaved mark of section 4. Tests: a project command without a tab undone after opening the tab, the history across closing and opening the tab, saving, reload, _Save as_.
3. **Text tabs** (`THTextEditorWidget`): Ctrl+Z and Ctrl+Shift+Z go to the buffer's `undo`/`redo` for every buffer (they go through `_handleHistory` only for `.th2` today), and the text field's own history is no longer used. `THTextEditorBuffer` gains `canUndo`, `canRedo`, `undo()` and `redo()`; `THTextEditorController` takes the project's history, or its own outside the project. Tests: typing, undo and redo in a tab; a standalone file; the user's bug of typing in the first half second lost by undo (Flutter's history started late), undone now back to the text before it.
4. **`.th2` text mode** (`TH2TextEditController`): its own history for the session (decision 6). Tests: the drawing's history before the first edit, the text's after it, leaving text mode.
5. **Review of the texts:** each step writes its own help (EN/PT) and `CHANGELOG.md` entry (`AGENTS.md`, "Plans for new features"); this step only reviews them and adds what is missing, such as the _New features_ entry.

## 6. Implementation notes

**Step 1** (2026-12-16):

* `MPTextUndoHistory` (`lib/src/auxiliary/mp_text_undo_history.dart`): each `MPTextUndoStep` keeps the offset, the text removed and inserted, the selections before and after, `groupID` and `isCommand`. Typing at the step's end, Backspace at its end (also past its start) and Delete after a deletion join the last step within `mpTextUndoGroupMilliseconds` (500, as Flutter's history); a command, a `groupID`, a jump elsewhere, an undo or redo, or a longer pause start a new one. Undo and redo check the text still holds the step, and drop the history otherwise. A clock can be given, for tests.
* The existing tests of Ctrl+Z in tabs (`t3956`, `t3975`, `t4014`, `t4091`, `t4093`) test Flutter's history today; steps 3 and 4 keep them passing on the new one.
* Tests: `t4123`.

**Step 2** (2026-12-16):

* `THProjectController` keeps `_textUndoHistories` by canonical path and records in `registerTextContentChange`, which takes `undoMode` (`MPTextUndoMode`: `typing`, `command`, `none`), `undoGroupID` and the selections. `THTextEditorBuffer.setContent` takes `undoMode` and `undoGroupID` too and passes them on (the `.th2` session ignores them until step 4).
* `_applyIncludingFileEdit` records a command step with a new `groupID` (`nextUndoGroupID`), or the one given: _Rename station…_ and _Coordinate systems…_ share one per run over all their files; _Save as_ gives its rewritten dependents one.
* `undoTextFile(path, redo:)` undoes or redoes a file without a tab, as an unsaved edit, parsing the project again; step 3 makes tabs use the history.
* The unsaved mark: `_savedContent` holds each file's text on disk (read on load, from the disk and on reparse, written on save and revert); a file is dirty when its pending text differs from it. `_pendingContent` still holds every text the parse must read, so the parse is unchanged. `THTextProjectContentSnapshot.isDirty` follows `dirtyFilePaths`.
* _Revert_ records a command step from the reverted text to the disk's; for text files it is the only reload of one file from disk, so the history goes only when the project closes or is refreshed.
* _Save as_ moves the history to the new path.
* Tests: `t4124`; `t3870` now expects no unsaved mark for a text equal to the disk's.

**Step 3** (2026-12-16):

* `THTextEditorBuffer` gained `canUndo`, `canRedo`, `undo()` and `redo()`, and `setContent` takes `selectionBefore`; `THTextEditorController` uses the project's history of its file, or its own for a file outside the project (its unsaved mark compares with the text it read or saved). Undo and redo go through `setContent` with `MPTextUndoMode.none`. The tab's `isDirty` follows the project's `isFileDirty`.
* `THTextEditorWidget`: the field's `UndoTextIntent`/`RedoTextIntent` go to `_handleBufferHistory`, which puts the text and the selection back, closes the autocomplete list and scrolls to the change. The field's own `UndoHistoryController` is now used only by `.th2` text mode, until step 4.
* As the user suggested, every editing command of the field (_Toggle comment_, Tab and Shift+Tab, an autocompleted word) goes through one method, `_applyEditAsStep`, which marks the change as a step of its own; _Replace_ and _Replace All_ (`THTextEditorFindController`), the project search's _Replace All_ (one group for all its files) and the auto save recovery pass `MPTextUndoMode.command`.
* The user's bug (typing in the first half second after the tab opened was lost by undo, as Flutter's history started late) is gone: the first change is a step.
* The help of text tabs (EN/PT) describes the history.
* Tests: `t4125`.

**Step 4** (2026-12-16):

* `TH2TextEditController` keeps an `MPTextUndoHistory` for its session, cleared by `installBaseline` and `endSession`, and records in `setContent`. `_handleHistory` gives the drawing's history the undo until the first text edit, then `_handleBufferHistory`, as in text tabs. The field's `UndoHistoryController` is gone.
* The user asked whether leaving text mode should still make the session one drawing step, now that the text has its own steps. Kept, agreed by voice: the drawing's history works on elements, and keeping each text step after leaving would mean parsing every intermediate text, which can fail midway. A command that leaves and re-enters text mode, such as _Rename station…_, makes the edits before it one drawing step, undone with the drawing's history after the new session's first Ctrl+Z.
* `t3975` showed two things the old history did: pauses in widget tests' fake time separated steps, and an input method's composing text was not recorded. The history now reads the time from the `clock` package (a direct dependency now, agreed by the user; it was a transitive one), and `MPTextUndoMode.composing` records nothing until the composition ends, then one step from the text before it.
* The help of text mode (EN/PT) describes the history.
* Tests: `t4126`; `t4123` gained the composition.

**Step 5** (2026-12-16):

* Review of the texts. Added to the _Text editor_ table of the main keyboard shortcuts (EN/PT) the Ctrl+Z and Ctrl+Shift+Z rows, which it lacked, and to the help of _Remove from project_ (EN/PT) that Ctrl+Z in the including file's tab undoes it. The _New features_ and _Fixes_ entries of `CHANGELOG.md` were already written by steps 3 and 4.
* Next: undoing a project command's steps in all its files at once (decision 7), the rest of the project undo stack item of `TODO.md`.

