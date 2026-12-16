<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Rename station

**Status:** planned on 2026-12-16, its decisions taken with the user the same day by voice; all steps done the same day (see [section 6](#6-implementation-notes)).

## 1. Goal

A _Rename station…_ command that renames one station of the project everywhere Therion reads its name, in `.th` and `.th2` files, after showing every change. From the `TODO.md` item "Rename a station in the whole project".

## 2. Where a station's name appears

* **`.th` files, in its centreline:** the data lines (the readings `from`, `to` and `station` of the `data` order in effect, as `THCentrelineAux.read` reads them), and the commands `fix`, `station`, `equate`, `extend` and `mark`. Names there are written without the prefix and suffix of the `station-names` in effect, which Therion adds.
* **`.th` files, elsewhere:** `equate` lines of other centrelines or of surveys, which name the station relative to where they are (`1@cave`, `1@cave.main`); `extend` and `mark` lines of other centrelines may also name it with `@`.
* **`.th2` files:** a `station` point's `-name`, an `extra` point's `-from`, and a scrap's `-stations` list, relative to the survey the scrap is in (`1`, `1@cave`). A scrap's `-station-names` prefix and suffix apply to its own stations' names.
* Comments and strings, such as a `station` command's comment, are not changed.

## 3. Decisions (taken with the user on 2026-12-16)

1. **Where it opens:**
   * the project tree's right-click menu of survey, centreline and root rows, as _Fix station…_, and of `.th` and `.th2` file rows (`.th` rows added by the user during step 6, also for _Equate stations…_ and _Fix station…_);
   * a `station` point: in the element tree's right-click menu, and on the canvas, where the right click opens the options window, a button in that window for a single selected station point (agreed with the user during step 6); opened from a point, the dialog starts with that station.
2. **A new name already used** by another station of the same survey would make the two one station: the dialog says so, explaining it, and asks for confirmation; once confirmed, the rename goes ahead.
3. **Preview:** before anything changes, the dialog lists every change: file, line, the text before and after. _Rename_ then applies them all at once, as unsaved edits of their files.
4. **Undo:** as few undo steps as possible (the user's choice): at most one per file, and a single one for the whole rename if Mapiah can make it, which step 5 studies.

## 4. Open points, decided here unless the user says otherwise

* **The new name** is checked as Therion checks a station name: not empty, no spaces, no `@`, and not `-` or `.`, which are splay ends. A name with the survey (`1@cave`) isn't accepted: the station stays in its survey.
* **References keep their form:** a reference with `@` keeps its survey part (`1@cave` → `10@cave`), and one without keeps having none.
* **Prefix and suffix:** a data line of a centreline with `station-names p s` names `p1s` as `1`; renaming `p1s` to `p10s` writes `10`. A new name without that prefix and suffix can't be written in that centreline: _Rename_ is disabled with the reason.
* **`.th2` files not open:** they are loaded into their edit controller, as opening a tab does, and their changes stay unsaved, shown as such in the project tree, as for other unsaved edits without a tab.
* **No keyboard shortcut.**
* **`.th2` files in text mode** (the user's choice): the rename leaves text mode, applying its text as the _Back to the drawing_ button does, renames, and goes back to text mode, with the new names in its text. Text with problems can't leave text mode: the rename stops before any change and names the file, since a rename this wide needs files without problems.
* **References are found again on each query** (agreed with the user): the finder reads each file's current text, pending edits included, and the `.th2` files' current elements, and keeps nothing, so it is never out of date. A cache invalidated when the project changes, as the station index has, can come later if a feature needs frequent queries.

## 4a. Later, from the user (2026-12-16)

* A version of the finder for surveys, for _Rename survey…_ (the other new `TODO.md` item).
* Check whether existing code, such as the autocomplete's station names and the station index, can use the new finder instead of its own reading.

## 5. Steps

1. **Find the occurrences**, in a finder not tied to renaming, so other features can use it (the user's request): `THStationReferencesAux.find`, split in 1A (`.th` files) and 1B (`.th2` files). From from the station's index entry and the project's files (their current text, pending edits included, and the `.th2` files' elements), every place of section 2 that names it, with file, line, column and the written word. Tests: data lines with several `data` orders, `group`/`endgroup`, `station-names`, interleaved data, `fix`/`station`/`extend`/`mark`, `equate` in the centreline and in parent surveys with `@`, a station of the same name in another survey left alone, `.th2` points and scrap options.
2. **Plan the edits** (`THStationRenameAux.plan`): the new text of each occurrence, the name check, the prefix/suffix check, and the "already used" warning of decision 2. Tests for each.
3. **Apply** (`THProjectController.renameStation`): `.th` files as one unsaved edit each, through their open text tab when there is one, the project reparsed once; `.th2` files as one command each (`MPMultipleElementsCommand` of option changes), loading the ones not open. Tests: unsaved edits, undo per file, a project changed meanwhile.
4. **Dialog** (`MPRenameStationDialogWidget`): the station field (suggestions as in _Fix station…_, prefilled when opened from a point), the new name, the list of changes, the warning and its confirmation, _Rename_ and _Cancel_ in an `MPDialogBottomWidget`. New strings (EN/PT). Tests.
5. **One undo for the whole rename:** study whether a project-level undo step can hold the edits of several files (the `.th` text tabs keep their text field's own undo, and each `.th2` file has its own `MPUndoRedoController`). If it can, without a large change to undo, do it; otherwise record why, and keep one step per file.
6. **Entry points:** the project tree rows of decision 1, and the `station` point's right-click on the canvas and in the element tree. Tests.
7. **Review of the texts:** each step writes its own strings, help (EN/PT) and `CHANGELOG.md` entry (`AGENTS.md`, "Plans for new features"); this step only reviews them and adds what is missing, such as the _New features_ entry once the command is usable.

## 6. Implementation notes

**Step 1A** (2026-12-16), `.th` files:

* `THCentrelineAux.read` also gives `nameOccurrences`: each word of the centreline that names a station (`THCentrelineNameOccurrence`: the name as Therion reads it, with the `station-names` prefix and suffix, the word as written, its line and its index among the line's words, the prefix and suffix, and its `THStationNameKind`: data, `fix`, `station`, `equate`, `extend` or `mark`). `extend` skips its first argument (the spec), `mark` its last when it is a type (`fixed`, `painted`, `temporary`, `natural`); `.`, `-`, `..` and `...` are left out. The doc comment of `THCentrelineContent` was moved back above its class.
* `THStationReferencesAux.find(fullName:, files:)` (`th_station_references_aux.dart`), with `THStationReferenceFile` (a file's path, current content and namespace, nearest survey first) and `THStationReference` (file, line, columns, word, kind, prefix, suffix) in `th_station_reference.dart`. It parses each file, walks its surveys (adding those that make a namespace), reads its centrelines and its survey-level and top-level `equate` lines, and keeps the words whose full name (`THStationIndexAux.fullName`) is the station's. `locateWord` finds a word's physical line and columns, following continued lines; a word split by a continuation isn't found, and is left out.
* Tests: `t4118`.

**Step 1B** (2026-12-16), `.th2` files:

* `THStationReferencesAux.findInTH2` reads a parsed `TH2File`: the `-name` of points (`THStationNameCommandOption`), their `-from` (`THFromCommandOption`) and each station of a scrap's `-stations` (`THStationsCommandOption`), giving `TH2StationReference`s (file, element MPID, option type, list index, the word as written, the scrap's prefix and suffix). The scrap's `-station-names` adds its prefix and suffix to every station of the scrap, as the Therion Book says. The options keep their values as written, so quotes and brackets (`""`, `[]`) are dropped before comparing.
* `THStationReferencesAux.findAll` is the single entry (the user's request): it takes the `.th` files (`THStationReferenceFile`) and the `.th2` files (`TH2StationReferenceFile`: path, `TH2File`, namespace) and gives one `THStationReferences` with both lists.
* Tests: `t4119`.

**Step 2** (2026-12-16):

* `THStationRenameAux.plan` (`th_station_rename_aux.dart`) gives a `THStationRenamePlan` (`th_station_rename_plan.dart`): the `.th` edits (`THStationRenameTextEdit`: reference, new word, the line before and after every edit on it), the `.th2` edits (`TH2StationRenameEdit`), the new content of each `.th` file (line endings kept), and `mergesWith`, the full name the new name already has (decision 2); or a `THStationRenameProblem`: `empty`, `invalidName`, `sameName`, `prefixMismatch` (with the file) or `noReferences`.
* `isValidName` follows Therion's `th_is_extkeyword` (`thparse.cxx`): letters, digits, `_`, `-` and `/` anywhere, and `'`, `*`, `+`, `,` and `.` after the first character; splay ends and `@` are refused.
* Each new word keeps the reference's survey part (`2@cave` → `20@cave`) and quotes, and drops the `station-names` prefix and suffix of its centreline or scrap; a new name without them is `prefixMismatch`.
* Tests: `t4120`.

**Step 3** (2026-12-16):

* `THProjectController` gains `stationReferences` (the finder's single entry, on the project's files: `.th` content with pending edits, and the `.th2` files' elements, loading those not loaded yet), `planStationRename` and `renameStation`, which gives a `THStationRenameResult` (`renamed`, `failed`, `projectChanged`, `th2TextHasProblems` or `th2NotLoaded`, with the file).
* Each `.th` file goes through `_applyIncludingFileEdit`, as _Fix station…_ does: one unsaved edit, through its open text tab when there is one; a project changed meanwhile stops there (`projectChanged`).
* Each `.th2` file gets one command, `MPSetOptionToElementCommand` per changed option, in an `MPMultipleElementsCommand` when there are several, with the new description _Rename station_ (EN/PT), so its undo button names it. A `-stations` list is replaced whole, with every renamed entry.
* `.th2` files in text mode: see section 4.
* Tests: `t4121`.

**Step 4** (2026-12-16):

* `MPRenameStationDialogWidget`: the station field as _Fix station…_'s (the user's choice, after comparing it with _Equate stations…_'s: a station that doesn't exist can't be renamed, so it is an error, not a hint), prefilled and with the focus on the new name when opened from a point; the new name, with why it can't be used under it; the warning of a name already used, with a _Rename anyway_ checkbox _Rename_ needs (decision 2); the list of changes, one per line changed in a `.th` file (`file:line` and the new line) and per option changed in a `.th2` file (`-name 2 → 20`); the error of a failed rename, which keeps the dialog open.
* The plan is asked again on each change of the fields, asynchronously, since it may load `.th2` files; only the latest answer is shown.
* 17 `renameStation*` strings (EN/PT) and `mpRenameStationDialogWidth`. Help comes with the entry points, in step 6.
* Tests: 4 more in `t4121`.

**Step 5** (2026-12-16), a study, with no code:

* Mapiah has three kinds of undo today: each `.th2` file has its own `MPUndoRedoController`; a `.th` file's text tab uses its text field's `UndoHistoryController`, a Flutter one owned by the widget and created again when the file reloads; and a `.th` file without a tab, changed by a project command, has no undo at all.
* One undo step for the whole rename needs a new project undo stack: each `.th` file's previous text and each `.th2` file's command, and a new _Undo rename_ entry that works only while none of those files changed since. That is a large change, so the rename keeps one undo step per `.th2` file, and the `.th` text tabs keep their own undo (decision 4: "if it can, without a large change to undo").
* Renaming back with the same dialog undoes the whole rename at once.
* The user agreed, and asked for the project undo stack as a `TODO.md` item, added.

**Step 6** (2026-12-16):

* Project tree: `_renameStationMenuItem` on survey, centreline, `.th`, `.th2` and root rows. `MPDialogAux.renameStation` opens the dialog; its preferred survey, shared now with _Equate stations…_ and _Fix station…_ (`_preferredSurveyOf`), is the row's survey, on a `.th` file row the file's first survey, else the survey around the row.
* `.th` file rows also offer _Equate stations…_ and _Fix station…_ (the user's request).
* A station point's station: `THStationReferencesAux.fullNameOfPoint` (its `-name`, with the scrap's `-station-names` prefix and suffix, in the file's namespace) and `THProjectController.stationOfTH2Point`. The element tree offers _Rename station…_ for a single point that names a station of the project; the options window shows a _Rename station…_ button for one.
* Help (EN/PT): a _Rename station…_ paragraph in the home help, `.th` file rows for _Equate stations…_ and _Fix station…_, and the dialogs' shortcuts heading.
* Tests: `t4122`.

**Step 7** (2026-12-16): the texts reviewed. The strings (EN/PT), the help paragraph and the _New features_ entry came with their steps; this step adds the _New name_ field's Enter to the dialogs' shortcuts table (EN/PT).

