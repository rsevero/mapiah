<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Rename survey

**Status:** planned on 2026-12-21, its decisions confirmed by the user the same day (section 4).

## 1. Goal

A _Rename survey…_ command that renames one survey of the project everywhere Therion reads its name, in `.th`, `.th2` and thconfig files, after showing every change. From the `TODO.md` item "Rename a survey in the whole project".

It follows _Rename station…_ (`docs/plans/2026-12-16-rename-station.md`) closely, and reuses its pieces: the finder's walk of the project's files, the preview, the application of the edits to `.th` files (one unsaved edit each) and to `.th2` files (one command each), the dialog's layout and the entry points of the project tree. That plan's section 4a asked for "a version of the finder for surveys": this is it.

## 2. Where a survey's name appears

A survey is named by its id, and from elsewhere by a path of ids, nearest first, after an `@`: `1@main.cave` names station `1` of survey `main`, inside `cave`. A reference is relative to where it is written: inside `cave`, the same station is `1@main`; inside `main`, just `1`. So a reference names the renamed survey only when one of its path's components, resolved from where it is written, is that survey; a reference written inside the survey doesn't name it at all and doesn't change.

* **`.th` files:**
  * the `survey <id>` line itself, and its `endsurvey <id>`, when the `endsurvey` repeats the id (Therion's `thendsurvey` accepts it);
  * every station reference with `@` that passes through the survey: data lines (rare, but valid), `fix`, `station`, `equate`, `extend` and `mark` lines of centrelines, and `equate` lines of surveys and of the top level, as _Rename station…_'s finder reads them (`THCentrelineAux.read`'s `nameOccurrences`, `THStationReferencesAux`);
  * the survey's `-entrance <station>` option, and that of its parent surveys, when the station is written with `@` through it;
  * `map` blocks: their items (`scrap@survey`, `map@survey`) and their `-survey <survey>` option (Therion's `TT_MAP_SURVEY`);
  * `join` lines: both objects and their `-` references (`line@survey:0`, `scrap@survey`);
  * `.th2` drawings input into the survey don't repeat its name; drawings elsewhere name it as below.
* **`.th2` files**, relative to the survey the file is input in:
  * a section point's `-scrap <scrap>@<survey>` (`THScrapCommandOption`);
  * a `station` point's `-name`, an `extra` point's `-from` and a scrap's `-stations` list, as in _Rename station…_, when they have `@`;
  * `join` lines and point `-extend prev <station>`, if Mapiah's `.th2` grammar reads them by then (today it doesn't: step 1 checks, and leaves out what isn't read, noting it in section 6).
* **thconfig files:** `select` and `unselect` lines (`THConfigSelect.targetObjectId`: `survey`, `survey.parent`, `map@survey`), written from the top level, so always with the whole path.
* **Not changed:** the `-title` of the survey (a free text), comments, strings, file names (a survey `cave` in `cave.th` keeps its file name), `input` paths, and the `-namespace off` case below.

## 3. A survey with `-namespace off`

A survey with `-namespace off` doesn't make a namespace (`THSurvey.createsNamespace`): its stations and scraps are named as if they were in its parent, so no `@` reference passes through it. Renaming it changes only its `survey` and `endsurvey` lines, and the thconfig `select`s and `map -survey` options that name it, if Therion accepts them for such a survey (step 1 checks it in Therion's source, `~/devel/therion-rsevero`).

## 4. Decisions (confirmed by the user on 2026-12-21)

1. **Where it opens:** the project tree's right-click menu of a survey row, starting with that survey; and the root row and `.th` file rows, with a survey field (suggestions from the project's surveys, as _Fix station…_ suggests stations). No canvas or element tree entry: a drawing doesn't show which survey it belongs to as an element.
2. **The new name** is checked as Therion checks a survey id (`thsurvey.cxx` uses `th_is_keyword`, `thparse.cxx`): not empty, only ASCII letters, digits, `_` and `/`, and `-` after the first character; so no spaces, no `@` and no `.`, which separates a path's surveys. Only the id changes: the survey stays where it is, so moving it to another parent is another feature.
3. **A new name already used by a sibling survey** (one with the same parent namespace): refused, with the reason. Unlike two stations, two sibling surveys with the same name can't be merged by a rename.
4. **References keep their form:** a reference keeps the length of its path (`1@main.cave` → `1@side.cave`, `1@main` → `1@side`), and only the component that names the survey changes.
5. **Preview:** before anything changes, the dialog lists every change, file and line (or element and option for `.th2` files), with the text before and after. _Rename_ applies them all at once, as unsaved edits of their files.
6. **Undo:** as for _Rename station…_: one undo step per `.th2` file and the `.th` text tabs' own undo, until the project undo stack of `TODO.md` exists; renaming back undoes the whole rename at once.
7. **`.th2` files not open** are loaded, and **`.th2` files in text mode** leave text mode and come back to it, as _Rename station…_ does (its section 4); text with problems stops the rename before any change.
8. **No keyboard shortcut.**

## 5. Steps

1. **Find the references** (`THSurveyReferencesAux.find`, in a finder not tied to renaming, as the station one): from the survey's full path and the project's files (current text, pending edits included; the `.th2` files' elements; the thconfig files), every place of section 2 that names it, with file, line and the columns of the survey's component only (or, in `.th2` files, the element, option and list index). It shares the walk of `THStationReferencesAux` (surveys, namespaces, centrelines, `equate` lines, `locateWord`) rather than copying it: move the shared parts out where needed. Tests: `survey`/`endsurvey` lines, station references with paths of 1, 2 and 3 components, relative references from inside, outside and a sibling, a survey of the same name elsewhere left alone, `-namespace off`, `-entrance`, `map` items and `-survey`, `join`, `.th2` `-scrap`/`-name`/`-from`/`-stations`, thconfig `select`/`unselect`.
2. **Plan the edits** (`THSurveyRenameAux.plan`): the new text of each reference, the name check, and the refusal of a sibling's name (`THSurveyRenameProblem`: `empty`, `invalidName`, `sameName`, `siblingExists`; unlike a station, a survey always has a reference, its `survey` line). Tests for each.
3. **Apply** (`THProjectController.renameSurvey`): `.th` and thconfig files as one unsaved edit each, through `_applyIncludingFileEdit` as _Rename station…_ does, the project reparsed once; `.th2` files as one command each (`MPSetOptionToElementCommand`s in an `MPMultipleElementsCommand`, description _Rename survey_, EN/PT). Tests: unsaved edits, undo per `.th2` file, a project changed meanwhile, the station index and the project tree showing the new name after the reparse.
4. **Dialog** (`MPRenameSurveyDialogWidget`): the survey field, prefilled from a survey row; the new name with why it can't be used; the list of changes; _Rename_ and _Cancel_ in an `MPDialogBottomWidget`. New strings (EN/PT). Tests.
5. **Entry points:** the project tree rows of decision 1. Help (EN/PT): a _Rename survey…_ paragraph next to _Rename station…_'s, and the dialog in the dialogs' shortcuts table if it has a field Enter moves from. Tests.
6. **Review of the texts:** each step writes its own strings, help (EN/PT) and `CHANGELOG.md` entry (`AGENTS.md`, "Plans for new features"); this step only reviews them and adds what is missing, such as the _New features_ entry once the command is usable, and marks the `TODO.md` item done.

## 6. Implementation notes

None yet.
