<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Rename survey

**Status:** planned on 2026-12-21, its decisions confirmed by the user the same day (section 4); all steps done the same day (see [section 6](#6-implementation-notes)).

## 1. Goal

A _Rename survey…_ command that renames one survey of the project everywhere Therion reads its name, in `.th`, `.th2` and thconfig files, after showing every change. From the `TODO.md` item "Rename a survey in the whole project".

It follows _Rename station…_ (`docs/plans/2026-12-16-rename-station.md`) closely, and reuses its pieces: the finder's walk of the project's files, the preview, the application of the edits to `.th` files (one unsaved edit each) and to `.th2` files (one command each), the dialog's layout and the entry points of the project tree. That plan's section 4a asked for "a version of the finder for surveys": this is it.

## 2. Where a survey's name appears

A survey is named by its id, and from elsewhere by a path of ids, nearest first, after an `@`: `1@main.cave` names station `1` of survey `main`, inside `cave`. A reference is relative to where it is written: inside `cave`, the same station is `1@main`; inside `main`, just `1`. So a reference names the renamed survey only when one of its path's components, resolved from where it is written, is that survey; a reference written inside the survey doesn't name it at all and doesn't change.

* **`.th` files:**
  * the `survey <id>` line itself, and its `endsurvey <id>`, when the `endsurvey` repeats the id (Therion's `thendsurvey` accepts it);
  * every station reference with `@` that passes through the survey: data lines (rare, but valid), `fix`, `station`, `equate`, `extend` and `mark` lines of centrelines, and `equate` lines of surveys and of the top level, as _Rename station…_'s finder reads them (`THCentrelineAux.read`'s `nameOccurrences`, `THStationReferencesAux`);
  * the survey's `-entrance <station>` option, and that of its parent surveys, when the station is written with `@` through it;
  * the suffix of a centreline's `station-names` line, such as `@cave`, which Therion adds to the centreline's station names;
  * `map` blocks: their items (`scrap@survey`, `map@survey`), their `-survey <survey>` option (Therion's `TT_MAP_SURVEY`) and the map of their `-preview above|below <map>` option;
  * `join` lines: both objects and their `-` references (`line@survey:0`, `scrap@survey`);
  * `.th2` drawings input into the survey don't repeat its name; drawings elsewhere name it as below.
* **`.th2` files**, relative to the survey the file is input in:
  * a section point's `-scrap <scrap>@<survey>` (`THScrapCommandOption`);
  * a `station` point's `-name`, an `extra` point's `-from` and a scrap's `-stations` list, as in _Rename station…_, when they have `@`, and the suffix of a scrap's `-station-names`, such as `@cave`;
  * `join` lines and point `-extend prev <station>`, if Mapiah's `.th2` grammar reads them by then (today it doesn't: step 1 checks, and leaves out what isn't read, noting it in section 6).
* **thconfig files:** `select` and `unselect` lines (`THConfigSelect.targetObjectId`: `survey`, `survey.parent`, `map@survey`), written from the top level, so always with the whole path.
* **Not changed:** the `-title` of the survey (a free text), comments, strings, file names (a survey `cave` in `cave.th` keeps its file name), `input` paths.

## 3. A survey with `-namespace off`

A survey with `-namespace off` doesn't make a namespace (`THSurvey.createsNamespace`): its stations and scraps belong to its parent's namespace. But, as step 1 found in Therion's source, its id is still part of every survey's full name below it (`thdatabase.cxx`, where a survey's `full_name` is built), and a written path is resolved by appending the current survey's full name and only then going to the namespace survey (`thdatabase::get_survey_noexc` and `thsurvey::get_nss`). So a path may pass through such a survey (`1@off.cave`, `xs@sub.off`), and the finder treats it as any other survey: it reads paths with every survey, `-namespace off` ones included.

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
2. **Plan the edits** (`THSurveyRenameAux.plan`): the new text of each reference, the name check, and the refusal of a sibling's name (`THSurveyRenameProblem`: `empty`, `invalidName`, `sameName`, `siblingExists`, and `noReferences` when the files read don't even have its `survey` line). Tests for each.
3. **Apply** (`THProjectController.renameSurvey`): `.th` and thconfig files as one unsaved edit each, through `_applyIncludingFileEdit` as _Rename station…_ does, the project reparsed once; `.th2` files as one command each (`MPSetOptionToElementCommand`s in an `MPMultipleElementsCommand`, description _Rename survey_, EN/PT). Tests: unsaved edits, undo per `.th2` file, a project changed meanwhile, the station index and the project tree showing the new name after the reparse.
4. **Dialog** (`MPRenameSurveyDialogWidget`): the survey field, prefilled from a survey row; the new name with why it can't be used; the list of changes; _Rename_ and _Cancel_ in an `MPDialogBottomWidget`. New strings (EN/PT). Tests.
5. **Entry points:** the project tree rows of decision 1. Help (EN/PT): a _Rename survey…_ paragraph next to _Rename station…_'s, and the dialog in the dialogs' shortcuts table if it has a field Enter moves from. Tests.
6. **Review of the texts:** each step writes its own strings, help (EN/PT) and `CHANGELOG.md` entry (`AGENTS.md`, "Plans for new features"); this step only reviews them and adds what is missing, such as the _New features_ entry once the command is usable, and marks the `TODO.md` item done.

## 6. Implementation notes

**Step 1** (2026-12-21):

* `THSurveyReferencesAux` (`th_survey_references_aux.dart`): `find` for `.th` files, `findInConfig` for thconfig files, `findInTH2` for `.th2` files and `findAll`, the single entry, giving `THSurveyReferences`. The models are in `th_survey_reference.dart`: `THSurveyReferenceFile` (path, current content and `surveyPath`, every survey around the file's input, nearest first, `-namespace off` ones included), `THSurveyReference` (file, line, the columns of the survey's id alone, the whole word, `THSurveyReferenceKind`), `TH2SurveyReferenceFile` and `TH2SurveyReference` (element, option type, list index, the word and the id's place in it). A survey is given by its full path, nearest first (`['main', 'cave']`).
* A written path is read from where it is written, as Therion does: `1@main.cave` written inside `cave` names `main.cave.cave`, not `main.cave`. A word names the survey when its path, followed by the surveys around it, ends with the survey's full path, and the survey's id falls in the written part.
* Two forms of word, from Therion's `thparse_objectname` and `thdatabase::get_object`: an object (`1@main`, `xs@main`, `l1@main:0`: a word without `@` names no survey) and, for a `map`'s `-survey` and a thconfig `select`, a survey or an object (`main.cave`, `m1@cave`, where `m1` may itself be a survey).
* It shares the line helpers of `THStationReferencesAux`, now public (`splitLines`, `joinedLine`, `locateWord`), and reads centrelines with `THCentrelineAux.read`'s `nameOccurrences`. The words found are sorted by line and column in each file.
* Not read: commands inside a thconfig `source` block, inline `scrap` blocks of `.th` files, and the `.th2` `join` lines and point `-extend prev <station>`, which Mapiah's `.th2` grammar doesn't read.
* Found while testing: Mapiah's `.th2` grammar refused `-from` with a survey (`extra -from 1@side`), which Therion reads as any station name; `-from` now reads its value as `-name` does. Added a case to `t0400`.
* Tests: `t4134`.

**Step 2** (2026-12-21):

* `THSurveyRenameAux.plan` (`th_survey_rename_aux.dart`) gives a `THSurveyRenamePlan` (`th_survey_rename_plan.dart`): the `.th` and thconfig edits (`THSurveyRenameTextEdit`: reference, the line before and after every edit on it), the `.th2` edits (`TH2SurveyRenameEdit`: reference and new word), and the new content of each `.th` and thconfig file, line endings kept; or a `THSurveyRenameProblem`: `empty`, `invalidName`, `sameName`, `siblingExists` or `noReferences`. `noReferences` was kept, though a survey always has its `survey` line, for files that couldn't be read, as _Rename station…_ uses it.
* Each edit replaces only the columns of the survey's id, so quotes, the rest of the path, `:end` of `join` and comments stay as written.
* `isValidName` follows `th_is_keyword` (`thparse.cxx`), with which `thsurvey.cxx` checks a survey's id: ASCII letters, digits, `_` and `/`, and `-` after the first character.
* `siblingExists` compares the renamed full name (`gallery.cave`) with `existingFullNames`, the full names of the project's surveys, as `fullNameOf` writes them. In step 3, `THSurveyNode.fullNamespace` gives them: it has every survey, `-namespace off` ones included, as Therion's full names do.
* Tests: `t4135`.

**Step 3** (2026-12-21):

* `THProjectController` gains `surveyFullPathOf` (a `THSurveyNode`'s full path, from `THStationIndexAux.surveyPathOf`, new: every survey around a node, `-namespace off` ones included), `surveyReferences` (the finder's single entry, on the project's files: `.th` and thconfig content with pending edits, and the `.th2` files' elements, loading those not loaded yet), `planSurveyRename` and `renameSurvey`. The survey is given by its full path, not its node, since the node is replaced at each reparse.
* `renameSurvey` gives a `THSurveyRenameResult` (`th_survey_rename_plan.dart`): `renamed`, `failed` (with the plan's problem), `projectChanged`, `th2TextHasProblems` or `th2NotLoaded`, with the file. The sibling check reads the full names of every survey node of the project tree.
* Each `.th` and thconfig file goes through `_applyIncludingFileEdit`, as _Rename station…_ does: one unsaved edit, through its open text tab when there is one, all in one undo group.
* Each `.th2` file gets one command, described as the new _Rename survey_ (EN/PT; French is left to its translator). The station rename's `.th2` part became shared: `_applyTH2Renames` takes the options to rewrite as records (`_TH2OptionRename`) and the command's description, and `_renamedOption` also rewrites `-scrap` and `-station-names` (prefix as index 0, suffix as index 1). Leaving text mode moved to `_leaveTH2TextMode`.
* Tests: `t4136`; `t4121` still passes on the shared code.

**Step 4** (2026-12-21):

* `MPRenameSurveyDialogWidget` (`mp_rename_survey_dialog_widget.dart`), laid out as _Rename station…_'s: the survey field, suggesting the project's surveys whose full name or id starts with the text typed (each with its file and line), and reading a full name (`main.cave`) or an id only one survey has (`main`); prefilled, with the focus on the new name, when given a survey; the new name, with why it can't be used under it; the list of changes, one per line changed in a `.th` or thconfig file and per option changed in a `.th2` file (`-station-names "@main" → "@gallery"`); the error of a failed rename, which keeps the dialog open. There is no warning to confirm: a sibling's name is refused (decision 3).
* The surveys come from the new `THProjectController.projectSurveys` (`THSurveyEntry`, in `th_survey_reference.dart`: full path, file and line), which the sibling check now also reads.
* 9 new `renameSurvey*` strings (EN/PT; French is left to its translator) and `mpRenameSurveyDialogWidth`. The station dialog's strings that fit any rename are shared (the _New name_ label, the list's heading, the unsaved note, _Rename_, and the `.th2` errors); their descriptions say so. Help comes with the entry points, in step 5.
* Tests: 6 more in `t4136`.

**Step 5** (2026-12-21):

* Project tree: `_renameSurveyMenuItem` on survey, `.th` file and root rows, after _Rename station…_; not on centreline and `.th2` rows, which name no survey of their own. `MPDialogAux.renameSurvey` opens the dialog with the project's surveys, starting with the row's survey on a survey row.
* New string `projectTreeRenameSurvey` (EN/PT).
* Help (EN/PT): a _Rename survey…_ paragraph after _Rename station…_'s in the home help, and the dialog in the dialogs' shortcuts heading and table (Enter in _New name_ renames).
* Tests: `t4137`; `t3943`'s survey row now counts 4 items.

**Step 6** (2026-12-21): the texts reviewed. The 11 strings (EN/PT), the help paragraph, the shortcuts and the _New features_ entry came with their steps. This step adds _Rename survey…_ to the text tabs' undo help (EN/PT), among the project commands whose changes are undo steps of a file, aligns the Portuguese rows of the dialogs' shortcuts table, and marks the `TODO.md` item done. French is left to its translator: its 11 messages show in English until then.
