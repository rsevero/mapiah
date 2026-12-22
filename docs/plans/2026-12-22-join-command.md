<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Support for Therion's `join` command

**Date:** 2026-12-22
**Status:** done. Confirmed by the user on 2026-12-22; all phases done the same day (see _Implementation notes_).

A _Join…_ dialog that writes a `join` line into the right `.th` file, following _Equate stations…_. This is not the existing `Ctrl+J`, which merges selected lines into one.

## What Therion does (manual, sources, and test runs with Therion 6.3.4)
- `join <item1> <item2> … [-smooth on/off] [-count N]`: joins 2 or more points/lines, or exactly 2 scraps. All must have the same projection.
- An item is `id@survey`; a line can add `:0`, `:end`, a point index or a mark. Without one, Therion picks the nearest end.
- `:0` is the line's first point in the file and `:end` its last, with or without `-reverse`.
- In a scrap with `-flip` they swap, except on `arrow`, `gradient` and `water-flow` lines.
- A mark on a reversed line resolves to the mirrored point: a mark on the first point joined the last. The sources show the same for flipped scraps.
- Both are bugs of Therion 6.3.4 and all earlier versions, fixed on 2026-12-22 in the branches `line_mark_reverse` and `line_index_flip` of `rsevero/therion`, not yet in Therion itself. With the fixes, `:0`, `:end`, indexes and marks always name the point in the order of the file. So Mapiah must not swap `:0` and `:end` to make up for a flipped scrap: that would be wrong in a fixed Therion.
- Point symbols can be joined too: `join pa pb` and `join pa line:0` both ran and moved the drawing. A station point holds its place and the other items move to it; otherwise they meet halfway.
- `-smooth` is on by default. `-count` is for scraps and must be 2 or more.
- Line ends at identical coordinates, in different scraps of one `.th2` file, are already joined automatically.

## What Mapiah did before this plan
- The `.th` parser kept only 2 items: a third was taken as an option, and options were then dropped.
- The `.th2` grammar had no `join`, though Therion accepts it there, also inside scraps.
- Autocomplete after `join` offers scraps only.

## Phases (one commit each, tests first)
1. **Reading**: `THJoin` holds every item and option, and the writer keeps them. New `THJoinItem` parses `id@survey:mark`. _Rename survey…_ and the missing-arguments warning keep working.
2. **Index and line**: `THJoinIndex` lists the project's scraps, and its points and lines with IDs, with survey, projection, marks, `-reverse` and the scrap's `-flip`. `THJoinAux` validates and builds the line. Place and reference code is shared with `THEquateAux`, not copied.
3. **Dialog from the project tree**: _Join…_ on survey, scrap, point and line rows. It has item fields with autocomplete (points included), _Add item_, a line end choice (nearest, start, end, mark), smooth, count (scraps only), place and a preview.
4. **From the canvas**: a button for the selected points/lines, one or more (see _Implementation notes_), opens the dialog filled in. Items without an ID get one through the existing _Create IDs_ code when you confirm.
5. **Edit and remove**: _Joins…_ on the project's root and survey rows lists existing joins with file and line, each with _Edit_ and _Remove_. _Edit_ opens the same dialog filled in.
6. **`join` in `.th2` files**: read, kept and written back unchanged, and shown in the element tree. _Joins…_ lists them read-only, with a link to the line.
7. **Review**: EN/PT texts and help, changelog and `TODO.md`. Each phase writes its own as it goes.

## Behavior
- The line goes before the `endsurvey` of the deepest survey holding every item, else at the top level, as with `equate`.
- It is an unsaved edit of its file, undone in its text tab. New IDs are a separate undo step in the `.th2` file.
- Editing changes the line where it is, keeping its indentation and comment. Items Mapiah can't find are kept as typed, with a warning.
- Removing deletes the line, continuation lines included. Both are unsaved edits undone in the text tab.
- The dialog offers a line's nearest end, first and last points and marks, and writes `:0` for the line's first point in the file and `:end` for its last, always. It warns about the points Therion versions without the fixes below take wrongly.
- Refused with a reason: mixed projections, scraps mixed with points/lines, more than 2 scraps, repeated items.
- A note appears when Therion would already join those ends by itself.

## Main risk
- Listing points and lines means loading every `.th2` file of the project, as the rename commands do. The dialog must show progress and stay responsive on large projects.

## Decided on 2026-12-22
- Joins in `.th2` files are included (phase 6).
- No keyboard shortcut.
- Editing and removing joins in a dialog is included (phase 5).
- Out of scope: drawing existing joins on the canvas.

## Implementation notes
### Phase 1
- `THJoin` has `items` (`THJoinItem`), `rawOptions` (words as written), the line's indentation and its trailing comment, so a line written anew keeps them all.
- Words are split as Therion's `thdatareader` does: a word is an option only if Therion knows it (`-smooth`, `-count`, and those of every data object: `-attr`, `-author`, `-copyright`, `-cs`, `-id`, `-station-names`, `-title`), and items may also come after options. Any other word, such as `-foo`, is an item.
- One difference: Therion takes the first two words as items whatever they are, so it stops with an error on `join a -smooth on`. Mapiah reads `-smooth on` as the option and warns that an item is missing.
- `THJoinItem` splits `id@survey:mark` as `thdb2dji::parse_item` does: at `:` first, the mark counting only when there are exactly two parts, then the name at the first `@`.

### Phase 2
- The code that finds where a command goes and names objects from there moved from `THEquateAux` to `THProjectCommandPlaceAux`, which both commands use. `THEquatePlace`, its kind, plan and status became `THProjectCommandPlace`, `THProjectCommandPlaceKind`, `THProjectCommandPlan` and `THProjectCommandStatus`. `equate` works as before.
- `THJoinIndexAux.build` gives the `THJoinIndex`: each object's full name, scrap, projection, `-flip` and, for lines, type, points, marks, `-reverse` and ends. Projections are told apart as Therion does, by type, index and angle.
- Scraps written in a `.th` file are listed without projection or contents, which Mapiah doesn't read, so they are never refused for their projection.
- `THProjectController.joinIndex` loads the `.th2` files. One that can't be read doesn't stop it: the index lists it in `unreadablePaths`, for the dialog to show.
- `THJoinAux` has the checks (`problemOf`), the line (`plan`), the points old Therion versions misread (`isPointMisreadByOldTherion`) and the lines Therion joins by itself (`isJoinedByTherion`). A line point the line doesn't have is refused too.
- Autocompletion of the items is left for phase 3, its first user.

### Phase 3
- `MPJoinDialogWidget` is opened by `MPDialogAux.join`, from the project tree (survey, `.th` file, root and `.th`-written scrap rows) and from the element tree (scraps, points and lines, all those selected). It starts with the row's objects.
- It opens at once and shows a progress indicator while `joinIndex` loads the `.th2` files; it can be closed meanwhile.
- The item field's text holds the line point too (`w1@first.main:end`), so the _Line point_ dropdown only edits that text.
- The search of names typed in the dialogs moved from `THEquateAux` to `THProjectNameSearchAux`, and the place dropdown to `MPProjectCommandPlaceWidget`, both shared with `equate`.
- An empty field lists every object that can still be joined to the other items (`THJoinAux.openSuggestions`): none already chosen, no scrap with a point or line, no other projection, those of other scraps first. _Esc_ closes the list first, then the dialog.

### Phase 4
- The canvas button, _Join…_, is enabled from one selected point or line, not two: a canvas selection is always in the active scrap, and most joins are between scraps, so the dialog asks for the others.
- `joinIndex` lists the selected points and lines without an id under the ids `MPCreateTHIDsAux` plans for them (`THJoinObject.isNewID`), so the dialog previews the final line. The element tree's entry does the same.
- `addJoin` writes the line first and then creates only the ids the line names, so nothing changes when the line can't be written. The ids are one _Create IDs_ undo step.

### Phase 5
- `THWrittenJoinAux` lists the `join` lines (`THWrittenJoin`: the parsed line, its file and the survey its items are named from), and edits and removes them. Both first check that the file's current text still has the line as it was read; otherwise nothing changes.
- _Edit_ is `MPJoinDialogWidget.edit`: the same dialog, without the choice of place. An item that names no object from where the line is stays as it is written while its field isn't changed, even when its name would find another object of the project.
- An edited line keeps its indentation, its comment and its options other than `-smooth` and `-count`; these two stay as written when their value doesn't change. A line continued with backslashes becomes one line.
- An edited line stays where it is while it can name every item from there. Otherwise it moves to the default place of a new `join` of its items (`THJoinEditPlan.movedTo`), and the dialog says so. Items Mapiah can't find are named again from the new place, which then has to be around the old one. A move to another file is one edit of each file, in the same command run, the file that gets the line first.
- `join` lines inside a `source` block of a configuration file aren't listed.

### Phase 6
- `TH2Join` is a `.th2` element holding the line's arguments as written, in a scrap or in the file. A `join` with fewer than two items, at which Therion stops, is still an error of the file.
- `join` lines aren't part of the drawing, so their tree rows (`TH2JoinTreeRow`) can't be selected, moved or dragged: a click shows the line in text mode (`TH2FileEditController.showTextLineOf`), as in _Joins…_.
- _Joins…_ lists the `.th` lines at once and adds the `.th2` ones when their files are loaded, naming the files that couldn't be read.
- _Rename survey…_ also changes the survey names in these lines: before, a `.th2` file with a `join` couldn't be read, so the rename was refused.
- Copying or duplicating a scrap leaves out its `join` lines, whose items are the original's; cutting keeps them.
- Text mode colors `join` but doesn't suggest it.
