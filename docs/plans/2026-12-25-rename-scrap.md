<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Rename scrap

**Status:** approved by the user on 2026-12-25; all 9 steps done the same day (see _Implementation notes_).

**Goal:** a _Rename scrap…_ command that changes a scrap's ID everywhere Therion reads it, after showing every change. It follows _Rename survey…_ (`2026-12-21-rename-survey.md`) and reuses its dialog layout, preview, text edits and handling of `.th2` files.

## Where a scrap is named
- **`.th2` files:** the `scrap` line, `endscrap <id>`, the `-scrap` of section points, and `join` lines.
- **`.th` files:** `scrap`/`endscrap` blocks, `map` items, `join` lines, and `revise <scrap>`.
- **thconfig files:** `select`/`unselect`, and the rows of `lookup scrap` tables.
- **Not changed:** `-preview` (Therion accepts only maps there), titles, comments and file names.

## What I checked (Therion 6.3.4 runs and source, and Mapiah's code)
- `revise` and `lookup scrap` do name scraps. The `TODO.md` item doesn't list them, and _Rename survey…_ ignores them: step 1 fixes that (decided by the user on 2026-12-25).
- An ID is unique in its namespace across scraps, maps, points, lines, surveys **and stations**. Any clash stops Therion.
- With `-namespace off` on survey `off`, both `xs` and `xs@off` name the same scrap. So references are compared by name and namespace, not by path alone.
- Scrap IDs accept more characters than survey IDs (`x.s` works), but `endscrap x.s` is refused. The ID on `endscrap` is optional and Therion only compares it with the scrap's, so removing it changes nothing else.
- By its code, Mapiah's `.th2` parser takes a valid `endscrap <id>` for a stray `endscrap`.
- No undoable command changes a scrap's ID today: it isn't an option, as other elements' IDs are.

## Decisions (approved by the user on 2026-12-25)
1. **Entry points:** scrap rows of the project tree and the scrap options window, with the scrap filled in; and the root, `.th` and `.th2` file rows, with an empty scrap field (decided by the user on 2026-12-25). Only with a project open, and no shortcut. The scrap field autocompletes as _Rename survey…_'s does: an empty field lists every scrap of the project, typing filters by ID or full name (`xs@main.cave`), and each suggestion shows its file and line. From a file row, that file's scraps come first.
2. **Clashes are refused**, naming the object that has the ID. Areas and maps count too.
3. **Name check:** Therion's rule for object IDs. If the scrap's `endscrap` repeats the ID and can't take the new one (`x.s`), the rename is still allowed: the dialog warns that the ID will be removed from `endscrap`, and the list of changes shows it (`endscrap xs` → `endscrap`). Otherwise `endscrap` gets the new ID, also when it had none.
4. **References keep their form:** `xs@main.cave` becomes `new@main.cave`.
5. **Undo:** one step per file, as in the other renames.
6. **Limit:** commands inside a thconfig `source` block aren't read, as in _Rename survey…_. The help says so.
7. **`endscrap` has the scrap's ID by default:** Mapiah writes `endscrap <id>` for every scrap it creates (new scraps, new files, pasted and duplicated scraps) or renames, and plain `endscrap` when Therion wouldn't accept the ID there. Opening and saving a file doesn't add IDs to its other `endscrap` lines, which stay as written. Since 2026-12-31, the _Write the scrap ID on endscrap_ setting (`TH2Edit_WriteScrapIDOnEndscrap`), on by default, turns this off: created scraps then get a plain `endscrap`, and a rename only changes an ID already there.
8. **Reading and writing `endscrap <id>` go in the same release** (decided by the user on 2026-12-25). Not accepting the ID is a bug in Mapiah, so it goes under _Fixes_ and the version stays 1.8.0. The changelog says that Mapiah 1.7.0 and earlier report these lines as stray `endscrap`s.

## Steps (one commit each, tests first, each with its EN/PT texts, help and changelog entry)
1. **Fix _Rename survey…_ first:** it also changes the survey's name in `revise` lines of `.th` files (`revise xs@main`, and `revise main` for the survey itself) and in the rows of `lookup` tables of objects (`scrap`, `map`, `survey`) in thconfig files. The code that finds these lines is written to be shared with step 4. Changelog entry under _Fixes_.
2. **`endscrap <id>`:** read it, keep it, write it back unchanged, and report an ID that doesn't match its scrap. Useful by itself.
3. **Write `endscrap <id>`:** decision 7 for created scraps: `MPCommandFactory`, `MPGeneralController`, `MPNewProjectFileAux`, and paste and duplicate, whose copies get their own new ID. Update the tests that expect plain `endscrap`.
4. **Find references:** `THScrapReferencesAux`, sharing the survey finder's file walk, moved out rather than copied. Covers every place above, `-namespace off`, quoted words and same-named scraps in other surveys.
5. **Plan the edits:** `THScrapRenameAux`, with new lines, the name check, the clash check, and whether the ID leaves `endscrap`, in `.th2` and `.th` files.
6. **Command:** `MPEditScrapTHIDCommand`, changing the `scrap` line and adding, changing or removing the `endscrap` ID, with undo (which puts it back), redo and the tree label updated.
7. **Apply:** `THProjectController.renameScrap`, with one unsaved edit per text file and one command per `.th2` file. Text mode, unreadable files and a project changed meanwhile work as in _Rename survey…_.
8. **Dialog and entry points:** `MPRenameScrapDialogWidget` with the scrap field's autocomplete and the `endscrap` warning, the menus, the help section and the dialog shortcuts.
9. **Review:** remaining texts, the _New features_ entry, and `TODO.md`: this item done. Then run a renamed sample project through Therion.

## Implementation notes
**Step 1** (2026-12-25):
- `THCommandBlockLinesAux` finds the lines inside `revise … endrevise` and `lookup … endlookup`, which Mapiah's parsers don't read as blocks. Step 4 reuses it.
- A `revise` without its `endrevise` is one line, as Therion reads it for objects without a block of their own. A `lookup` without its `endlookup` is left alone.
- In a `revise` block, which may be a map's or a centreline's, every word of a line is read as the name of an object, but for texts with spaces, such as a station's comment. Its `-survey` and `-preview` options are read as in a `map`. The `-entrance` of a revised survey is read inside that survey.
- `lookup` rows are read from the top level, as Therion does, also when the table is in a `.th` file.
- Tests: `t4134`.

**Step 2** (2026-12-25):
- `THEndscrap.scrapTHID` holds the ID, empty when there is none. The line is written back as it was, and `endscrap <id>` when it is written anew.
- An ID that isn't its scrap's, or that `endscrap` doesn't accept (`THIDAux.isKeyword`), is a warning of the file, not an error: Mapiah reads the file, and only Therion stops at it (`TH2FileWarningKind.endscrapID`).
- A pasted or duplicated scrap whose `endscrap` has an ID gets its new ID there. Step 3 adds the ID to the others.
- Tests: `t4181`.

**Step 3** (2026-12-25):
- `THIDAux.endscrapID` gives the ID for an `endscrap`: its scrap's, or none when Therion wouldn't accept it there. `THIDAux.newEndscrapID`, which also follows the setting, gives the one of a created scrap: `MPCommandFactory.addScrap`, new drawings, new files of a project and pasted scraps use it.
- A pasted or duplicated scrap gets the ID on its `endscrap` whatever the original had.
- In text mode, autocompletion still suggests a plain `endscrap`.
- Therion's pull request #833 makes `endscrap` accept every scrap ID. `TODO.md` has an item to follow it.
- Tests: `t4181`.

**Step 4** (2026-12-25):
- `THNameReferenceWalker` is the file walk moved out of `THSurveyReferencesAux`; `THScrapReferencesAux` is the scrap finder built on it. The reference classes are now `THNameReference…`, in `th_name_reference.dart`.
- The caller gives the finder the full names of the surveys with `-namespace off` (`surveysWithoutNamespace`): step 7 collects them from the project tree.
- In a `revise` block, only the lines written as a map's items (`xs`, `xs [0 5 m] below`) can name a scrap, so the numbers of a centreline's data don't match a scrap called `2`.
- In `.th2` files, the `scrap` line and its `endscrap` are references without an option. An `endscrap` without an ID is one too, with an empty word, in `.th` and `.th2` files (added in step 5). One with another scrap's ID isn't: it stays as it is.
- The shared walk also reads scraps written in `.th` files, so _Rename survey…_ now changes the survey's name in their points, `join` lines, `-stations` and `-station-names`.
- Tests: `t4182`, `t4134`.

**Step 5** (2026-12-25):
- `THScrapRenameAux.plan` gives a `THScrapRenamePlan`: the new lines, the new words of the `.th2` files, and `removesEndscrapID`, for the dialog's warning. An empty new word means an `endscrap` without an ID.
- `THObjectIDsAux.objectWithID` finds the object that already has the ID in the namespace: surveys, scraps, maps, centrelines, points, lines, areas and stations. The plan has it, with its file and line, so the dialog can name it. Surfaces aren't checked.
- `THNameRenameAux.textEdits` and the edit classes (`th_name_rename_edit.dart`) were moved out of the survey planner, and are shared.
- For step 7: a `.th2` file's `scrap` and `endscrap` edits go together in one `MPEditScrapTHIDCommand`.
- Tests: `t4183`, `t4182`.

**Step 6** (2026-12-25):
- `MPEditScrapTHIDCommand` changes the ID of the `scrap` line and of its `endscrap` in one undo step. `newEndscrapTHID` is empty for an `endscrap` without an ID, and null to leave the line as it is, as when it has another scrap's ID.
- It doesn't check that the ID is free: the planner of step 5 does.
- Undo restores both lines exactly as they were written.
- `executeEditScrapTHID` also updates the scrap's name in the status bar and the tree's labels.
- Tests: `t4184`.

**Step 7** (2026-12-25):
- `THProjectController.planScrapRename` and `renameScrap` take the scrap's ID and the surveys around it. The controller collects the surveys with `-namespace off` from the project tree.
- `_applyNameRename` applies the plan of a survey or a scrap: it is what `renameSurvey` did, moved out. Both results use `THNameRenameStatus`.
- The `scrap` and `endscrap` edits of a `.th2` file become one `MPEditScrapTHIDCommand`, grouped with the file's other changes in one undo step.
- Tests: `t4185`.

**Step 8** (2026-12-25):
- `MPRenameNameDialogWidget` is the dialog of _Rename survey…_, moved out and shared: `MPRenameSurveyDialogWidget` and `MPRenameScrapDialogWidget` give it their entries, texts and plans.
- `THProjectController.projectScraps` lists the scraps of the `.th` and `.th2` files, loading the drawings not loaded yet. From a file row, the scraps of the file come first, then those of the files it inputs.
- A `.th2` file that can't be read is now a problem of the plan (`th2NotLoaded`), so the dialog names it.
- `TH2NameReference.elementType` tells `scrap`, `endscrap` and `join` lines apart, for the list of changes; the planner no longer needs the files.
- Tests: `t4186`.

**Step 9** (2026-12-25):
- A sample project with `map`, `join`, `revise`, `lookup`, section points and `endscrap` was renamed with `renameScrap`, from `xs` to `entrance` and to `x.s`. Therion compiled both, with the same warnings as before the rename. `select` of a scrap is covered only by the tests.
- Undoing a rename in all its files at once is left to the project undo stack item of `TODO.md`.
