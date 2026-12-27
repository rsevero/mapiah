<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Undo history of drawings

**Status:** approved by the user on 2026-12-26.

**Goal:** a `.th2` file keeps its undo history when saved, as text files do, and its text edits are undone by time, in text mode and on the canvas. It comes before `2026-12-26-project-undo.md`, which needs it, and is useful by itself.

## What the code does today
- **Saving clears the history** (`_commitSave`). A drawing counts as unsaved when it has something to undo (`_hasUndo`).
- **A text session becomes one step** when it is saved or left: `MPReplaceTH2FileContentsCommand`, with the whole drawing before and after it. The session's own text steps are dropped.
- **_Save as_ rewrites the image paths** in the drawing, but not in the undo steps. The steps keep paths in three places: images added or removed, the whole drawings of text sessions, and the original line kept by the steps that move, scale or rotate an image.
- **A new change after an undo** copies the undone steps back into the history.

## Decisions
**How steps are recorded doesn't change** (confirmed by the user): in text mode by time, and on the canvas one per change, as today. What changes is that saving, or leaving text mode, no longer drops or merges them, and how they are undone.

1. **Unsaved mark:** a drawing is unsaved when it isn't at the saved point of its history. Undoing past a save marks it unsaved, and redoing back to it clears the mark. Redo is also kept after a save.
2. **In text mode, text edits are always undone by time,** as today, half-typed lines included (asked by the user). This now also works after a save, and after leaving text mode and entering it again.
3. **On the canvas, text edits are undone by the same steps,** redo included (asked by the user). After each one, Mapiah shows the drawing when the text can be read, and **switches to the text by itself when it can't**. The next undo or redo that gives a readable text switches back to the drawing.
   - A step that changes nothing visible, such as a comment, is still a step.
   - In the text shown this way, the cursor goes to the change, the problems are marked as usual, and a message says that undo and redo continue and that the drawing comes back once the text can be read.
   - If the user types there, it becomes ordinary text mode and no longer switches by itself.
   - When the user entered text mode with F2, undo never switches to the drawing.
   - `.th2` text mode gets _Undo_ and _Redo_ buttons, which it lacks today, so someone using the canvas buttons can go on.
4. **In text mode, Ctrl+Z follows the drawing's history:** canvas changes one by one, and text edits by time. It no longer stops at the point where text mode was entered.
5. **Leaving text mode halfway through a text edit** splits it in two: the part kept can be undone, the part undone can be redone. As today, text with problems can't be saved or left.
6. **A new change after undoing** follows today's rules. In text mode, typing drops the undone text. On the canvas, a new change keeps the undone steps, copied back into the history. If canvas changes were undone and the user then types in an earlier text edit, everything undone is copied back too, so canvas changes are never lost.
7. **_Save as_ always keeps the history,** and rewrites the image paths in the steps with the rule already used for the drawing. An image on another Windows drive gets its full path, as today. Undoing never changes the file's name back.
8. **Still cleared** when the file is reloaded, or when its tab closes and Mapiah doesn't keep the drawing loaded (it keeps saved ones whose row is expanded in the project tree). The text of a broken file, before its first fix, still can't be brought back.
9. **No limit on steps,** as for text files. Saving no longer frees them. A text edit keeps only the elements it changed, compressed, instead of whole copies of the drawing (A5a), so no limit is needed.
10. **While the canvas reads a text,** it takes no edits, and another Ctrl+Z is ignored, not queued, so holding the key stops when it is released.

## How the text steps work (A4)
- The canvas step of a text edit also keeps its small text steps. What Mapiah tidies in the text when applying it is the last of them.
- In text mode, when the next step to undo is a text edit, its text steps become the session's history, and undo goes on by time. Redo works the same way.
- When the text is back at the edit's start, the canvas step is undone too, so the drawing and the text agree and the next Ctrl+Z goes to the step before.
- **On the canvas, an undo does the same behind the scenes:** it opens the text, undoes one text step and tries to go back to the drawing. If the text can't be read, it stays in the text. So there is one mechanism, not two.
- **Speed:** in text mode nothing is read on each undo. On the canvas the text is read each time. In 9 of the user's drawings (debug build), reading and applying took 0.14 to 0.25 s up to 105 KB, 0.25 to 0.55 s up to 276 KB, and about 3 s in the two of 1.2 MB. Drawings already visited are kept and not read again.
- **Elements keep their identity:** the drawings at the start and end of each edit are the exact ones stored. A split adds one in between, matched as applying a text does today.
- **Steps copied back** keep their text steps too, reversed where the copy is.
- On a _Save as_ that rewrites image paths, the text steps are rebuilt with the new paths, on the lines of images only.

## Steps (one commit each, tests first)
- **A1. Saved point:** each step knows the state before and after it, by number. Undo, redo, substituted, copied back and split steps keep the numbers right. The unsaved mark compares the current state with the saved one. Saving still clears the history.
- **A2. Keep the history on save,** except in a _Save as_ that rewrites image paths. Update the tests that expect no undo after a save.
- **A3. _Save as_:** rewrite the paths in the three places above. The steps that move, scale or rotate an image drop its original line, so it is written anew with the right path. A failed _Save as_ changes no step.
- **A4a. Text steps kept** with the canvas step, and undone and redone by time after a save and on entering text mode again.
- **A4b. Leaving halfway:** the split, typing after undoing, and the text steps in _Save as_.
- **A4c. Canvas:** undo and redo by text step, the switch between drawing and text, its message, the buttons of `.th2` text mode, and the wait. Measure it in a release build. If a drawing of about 250 KB takes more than 0.5 s, stop and discuss it with the user.
- **A5a. Memory:** patches instead of whole drawings in the steps of the text edits, compressed.
- **A5b. Review:** the Save button, the tree's mark, closing a tab, auto save backups and the IDE bridge after a save and an undo. Memory. Help (EN/PT, _Undo and save_ and the canvas buttons), changelog, and the French pages now outdated.

## Tests that matter most
- Save, undo, redo: saved, unsaved, saved again. Save, undo, then a new change: unsaved, and undoing through the copied steps finds the saved point.
- Type with pauses, save, type again, save: Ctrl+Z goes back through every pause, half-typed lines included, across both saves. Redo returns to the end.
- The same after leaving text mode, drawing on the canvas and entering it again.
- The same from the canvas: the drawing shows at each readable text, the text at each broken one, and the drawing comes back by itself. Both ends are exactly as they were.
- In the text shown by an undo: typing, saving, F2, closing the tab, and the auto save backup.
- Holding Ctrl+Z on the canvas while a text is being read.
- Undo a canvas change and part of the text edit before it, then type: Ctrl+Z goes back through all of it, the canvas change included.
- Leave text mode halfway through an edit, then undo and redo on the canvas, and draw something new there.
- _Save as_ to another folder after adding, moving and removing an image, and between text edits: every undo finds its image.
- `flutter analyze` and the tests it touches after each step; at the end, `scripts/test_fast.sh`.

## Implementation notes
**Step A1** (2026-12-26):
- `MPUndoStep` is an entry of the undo and redo stacks: its command and the numbers of the states it goes from and to. `MPUndoRedoController.hasUnsavedSteps` compares the current state with the saved one, and `enableSaveButton` and `hasUnsavedChanges` use it instead of `hasUndo`.
- One change for the user: undoing everything, making a new change and undoing it too leaves the drawing without the unsaved mark. Before, the steps copied back kept it.
- Tests: `t4193`.

**Step A2** (2026-12-26):
- `_commitSave` calls `MPUndoRedoController.markSaved`, which keeps the undo and redo steps. A _Save as_ that rewrites image paths still clears them, until A3.
- After a save in text mode, Ctrl+Z before the next text edit undoes the whole text edit that was saved, until A4.
- `t3980` and `t3990` expected no undo after a save; they now expect the step to stay. The help of the canvas buttons (EN/PT) and the changelog say that saving keeps the history.
- Tests: `t4194`.

**Step A3** (2026-12-26):
- `MPUndoStepImagePathsAux.rewrite` gives the steps with the new image paths, without changing the old ones. A _Save as_ prepares them before it writes the file and installs them once it is written, so a failed one leaves the steps as they were.
- The steps are rewritten on every _Save as_, also when no path of the drawing itself changes: an image removed before it is only in the steps. A2 would have brought it back with its old path.
- The steps that move, scale or rotate an image drop its original line only if its path changes.
- The snapshots of a text edit stay shared by the maps of its step.
- Tests: `t4195`.

**Step A4a** (2026-12-26):
- `MPUndoStep.textSteps` holds the text steps of a text edit, checked when the text is applied. If they don't lead exactly to the applied text, the edit has none and is undone whole. What Mapiah tidies in the text is the edit's last step.
- `TH2TextEditController` loads them when undo or redo reaches the edit (`stepIntoTextEdit`). Once the text went through all of them, `finishLoadedTextEdit` undoes or redoes the edit in the drawing.
- `wantsCanvasHistory` replaces `hasTextEdits` in choosing between the text and the drawing: the drawing's history is next when the text is the drawing's and has no step left. So undoing everything typed and pressing Ctrl+Z again now goes on to the drawing; `t3975` expected it to stop there.
- Text typed and undone before going on through the drawing's history comes back with redo, until a text is applied or text mode is left.
- Left for A4b: a _Save as_ that changes the image paths in an edit drops its text steps, so it is undone whole. Text typed halfway through an edit and then undone is lost if undo goes on to the edit's start.
- Tests: `t4196`.

**Step A4b** (2026-12-26):
- `MPUndoRedoController.executeTextEdit` applies a text. Halfway through a loaded edit (`TH2LoadedTextEdit`), it splits the edit, or ends it at what was typed there. If the text is the one of the edit's other end, the edit is just undone or redone.
- Typing drops the undone steps when all of them are text edits. If any was made on the canvas, all are copied back, as for a canvas change.
- `keepUndoneText` keeps text typed and undone, which the drawing never had, for the state it was typed in. It replaces A4a's field, and now lasts past a save and past leaving text mode. A new change, _Discard_ and closing the tab drop it. So does a _Save as_ that changes image paths in the history.
- `MPTextUndoStepsImagePathsAux` rebuilds the text steps in a _Save as_ to another folder: steps that touch no image line only move, the others are made again from the new texts.
- Tests: `t4197`.

**Step A4c** (2026-12-26):
- The canvas' key and buttons call `requestUndo` and `requestRedo`. When the next step is in a text edit, `stepTextHistoryOnCanvas` applies the text it leads to (`TH2CanvasTextStep`) without opening text mode, which splits the edit as leaving text mode halfway does. So each drawing visited becomes a step of the history, and isn't read again. `undo` and `redo` still do whole steps.
- When the text has errors, `_showTextOfHistoryStep` opens it in text mode with `isShownByHistory` set. Each undo or redo there then tries to go back to the canvas (`followTextHistory`). Typing clears the flag.
- A step after which the text still says the same drawing, such as what Mapiah tidied, is passed over on the canvas.
- Text typed and undone in text mode can be redone on the canvas too.
- Reading a text blocks the app, so nothing can edit the drawing meanwhile. The operation stays open a little longer, to ignore the undo and redo keys pressed while it was blocked.
- Time of each new step in a release build, on a quiet computer: 0.11 to 0.13 s at 95 KB, 0.31 to 0.35 s at 192 KB, 0.35 to 0.49 s at 260 to 276 KB, and about 2.4 s at 1.2 MB. With the computer busy with other work, up to twice as long or more. About half of it is reading and checking the text.
- Tests: `t4201`.

**Step A5a** (2026-12-27):
- `MPReplaceTH2FileContentsCommand` kept the whole drawing before and after each text edit: 28 MB per saved edit in a drawing of 276 KB, and 122 MB in one of 1.2 MB.
- It now keeps a `TH2FileContentsPatch`: the elements that aren't the same at both ends, and the images. `TH2PackedContents` keeps each end compressed, and only undoing or redoing the edit, or a _Save as_ to another folder, unpacks it.
- A text edit gives new MPIDs to the elements whose text isn't unique, such as empty lines and repeated line points, as the identity matcher never guesses. So even a small edit changes about a tenth of the elements of a large drawing.
- A _Save as_ to another folder needs the text of each edit, which came from the whole drawing. `MPTextEditBase` keeps it, compressed, for one end of the edit.
- Memory of each saved text edit: 0.2 MB at 276 KB and 0.6 MB at 1.2 MB, and about the same for each step undone on the canvas. After 200 canvas changes, 12 text edits and 9 steps undone on the canvas, Mapiah took 46 MB instead of 2 GB in the 1.2 MB drawing.
- Time it adds to applying a text, in a debug build: about 0.03 s at 276 KB and 0.15 s at 1.2 MB, most of it finding which elements changed.
- Tests: `t4203`; `t3971` now checks that the packed ends are shared.

**Step A5b** (2026-12-27):
- The Save button, the project tree, closing a tab, auto save and the IDE bridge all go by `hasUnsavedChanges` or what it is made of, so they needed no change. After an undo past the save, the IDE still gets the lines of the saved file.
- Help (EN/PT): what clears the history, and undo in text mode in the keyboard shortcuts.
- `t4198` became `t4201`, as `main` has a `t4198` of its own.
- Tests: `t4202`.
- When undo or redo on the canvas shows the text, up to 5 lines above the change are shown too (`contextLinesAroundChange`). A further step there only scrolls the text if its change isn't in view with 5 lines above and below it, or as many as there are. Tests in `t3973`.
