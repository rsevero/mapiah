<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Share the code of the project commands

**Status:** approved by the user on 2026-12-25; all 6 steps done the same day (see _Implementation notes_).

**Goal:** remove the code repeated among the rename commands, _Equate stations…_, _Fix station…_, _Join…_ and _Coordinate systems…_, without adding complexity, and fix what the repetition hid.

## Steps

1. **Station dialog:** `MPRenameStationDialogWidget` uses `MPRenameNameDialogWidget`, as survey and scrap do.
   - The shared dialog takes the entry's search and suggestions, and an optional confirmation (_Rename anyway_).
   - The texts and the behavior stay the same.
2. **Station plan and apply:** `renameStation` uses `_applyNameRename`; `THStationRenameAux` uses `THNameRenameAux.textEdits`.
   - The station's own status and edit classes go away.
   - Fix: when a `.th2` file can't be read, the station and survey previews name it, as scrap's does, instead of saying nothing names the item.
3. **Station search:** `THStationReferencesAux` uses `THNameReferenceWalker`.
   - The walker learns `station-names` prefixes and suffixes, and `-namespace off` for stations.
   - Fix: _Rename station…_ also changes `-entrance`, the scraps written in `.th` files, and `revise` blocks.
   - New tests for each missed place.
4. **Dialog frame:** one widget for the title, scrolling content and bottom buttons of the rename, equate, fix, join and coordinate systems dialogs. The last keeps its own Escape handling.
5. **Station suggestions:** equate and fix share only the suggestion list, not the whole field.
6. **Controller helpers:** current text or null; apply files as one undo group; visit every node once (simple walks only). Used in the project commands' code.

## Left alone

- The rules of equate, join, fix and coordinate systems, and one dialog for equate and join.
- The three rename plans and their problem lists, the tree's menu items, and the other result enums.

## Checks

- After each step: `flutter analyze` and the tests of the commands it touches. At the end: the whole suite.
- Changelog: the two fixes under _Fixes_, the rest under _Infrastructure maintenance_. Help pages (EN/PT) only if they list what a station rename changes.
- One branch and worktree, with one commit per change; each waits for approval. Step 5 goes first, as the dialog of step 1 uses it, and step 2 goes before step 1, whose dialog shows its plan.

## Implementation notes

**Step 5:** `THEquateAux.fieldSuggestions` gives what a station field offers, empty or not, to _Equate stations…_, _Fix station…_ and _Rename station…_.

**Step 2:** the references, edits and result of a station rename have the classes of the other renames; a reference has the prefix and suffix of `station-names` (`THNameAffixes`), and its columns are those of the station's own name. The three plans get the files they search from `_referenceFiles`.

**Step 1:** `MPRenameNameDialogWidget` takes `resolveEntry` and `suggestionsFor` instead of the list of entries, and a preview may have a `confirmation`, which _Rename_ needs ticked.

**Fix of step 2:** the plans of a station and a survey have the problem `th2NotLoaded`, with the file, as the scrap's had.

**Step 3:** `THStationReferencesAux` uses `THNameReferenceWalker`, as the other two searches.

- The old search, run on a sample file before the change, missed the `-entrance`, the stations of a scrap written in a `.th` file and those of a `revise` block.
- Therion keeps the data order and the `station-names` of a revised centreline, which a `revise` block doesn't show. Its commands are read, and its data lines after a `data` line; in the others, only the words with a survey (`2@cave`), as a length could be taken for a station.
- The line helpers of `THStationReferencesAux`, which the walker uses, moved to `THPhysicalLinesAux`.

**Step 4:** `MPProjectCommandDialogWidget` is the frame of the 5 dialogs. How Escape works stays in each dialog, around the frame.

**Step 6:** `THProjectNode.withDescendants` replaces 9 walks of the tree; the project controller has `_projectTextOf` and `_applyFileEdits`. The walks that stop early, go up the tree or fill several lists stay as they were.
