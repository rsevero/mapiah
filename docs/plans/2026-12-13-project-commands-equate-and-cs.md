<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Project Commands: `equate` and Coordinate Systems (`cs`)

**Date:** 2026-12-13
**Status:** Implemented. The user chose on 2026-12-13: the coordinate system command handles both the input `cs` (next to the location data) and the output `cs` (in the configuration file), and stations to equate are typed in a free-text field with autocompletion. Checked against `main` at `7b467ba6`. All 3 phases implemented on 2026-12-13; section 6 says how each differs from section 4.

## 1. Goal

The first project-level commands: commands that act on the Therion project as a whole, not on one `.th2` drawing. They write Therion commands into the project's `.th` and configuration files, at the place Therion needs them, so the user doesn't have to know where each one goes:

1. **Equate stations**: declare that two or more survey stations, usually from different surveys, are the same point: `equate 2@first 1@second`. This is how separately surveyed trips are tied together into one cave.
2. **Coordinate systems**: set the coordinate system of the project's fixed stations (the input `cs`) and the coordinate system of Therion's output (the output `cs` in the configuration file).

Later project-level commands (fix, declination, select, layout, export, …) should reuse what this plan builds: the station index (4.1), the place finder (4.2) and the one-edit-per-file applier (4.3).

## 2. What Therion says

From _The Therion Book_ (2026-12-05 edition: chapters _Data files_, _Coordinate systems_ and _Configuration file_).

### 2.1 `equate`

* Syntax: `equate <station list>`. Context: none or survey (a top-level line of a `.th` file, or inside a `survey … endsurvey` block). It can also appear inside a `centreline … endcentreline` block.
* A station from another survey is written `station@survey`; a deeper one `station@sub.survey`: the survey path is relative to the survey the command is in, leaf first, separated by dots.
* A survey can only reference stations of itself and of its subsurveys: "it's not possible to reference any object from the higher-level surveys". So an `equate` that joins stations of two surveys must sit in a survey that contains both, or at the top level.
* Surveys with `-namespace off` don't create a namespace: their name doesn't appear in station references.
* The book's own advice for large caves: one `INDEX.th` per directory that `input`s the other `.th` files "and contains `equate` commands to define connections between surveys". Its sample project puts `equate 2@first 1@second` in a `centreline` of the `main` survey that contains `first` and `second`.
* `station-names <prefix> <suffix>` in a centreline adds a prefix and suffix to every station it names.
* A shot to a station named `.` or `-` is a splay: those aren't real stations.

### 2.2 `cs`

* Supported systems: `UTM1`–`UTM60` (and `UTM1N`–`UTM60N`, `UTM1S`–`UTM60S`), `lat-long`, `long-lat`, `EPSG:<number>`, `ESRI:<number>`, `ETRS`, `ETRS28`–`ETRS37`, `JTSK`, `iJTSK`, `JTSK03`, `iJTSK03`, `OSGB:<H, N, O, S or T><A–Z except I>`, `S-MERC`, `EUR79Z30` (in Therion's sources, not in the book), and `local` (no coordinate system). Not supported on output: `lat-long`, `long-lat`, `ETRS`, `JTSK` and `JTSK03`, and `local`. Checked in phase 3 against Therion's sources: `thcsdata.tcl` gives the `output` flag to every system but these (`JTSK03` included, as the book doesn't say), `thconfig.cxx` refuses the output `cs` without it, and `cs local` there finds no data for `TTCS_LOCAL` (`thcs_get_data` returns null).
* **Input `cs`**: an option of `centreline`, `surface`, `import`, `scrap` and `layout`. In a centreline it sets the coordinate system of the following `fix` lines: "cs applies to all subsequent location data until other cs is specified or until the end of the current object, whichever comes first".
* "If you do not specify any cs in your dataset, it is assumed you are working in local coordinate system, and no conversions are done. If you specify cs anywhere in the data, you have to specify it for all location data (fix, origin in layout etc.)."
* **Output `cs`**: a top-level `cs <coordinate system>` line of the configuration file (outside any `layout`). "It is not possible to specify more coordinate systems for different outputs (the last occurrence of cs is used for all output files). If no cs is defined in the configuration file, the first cs Therion encounters in the data files is used as an output cs."
* Inside a `layout`, `cs` sets the coordinate system of that layout's `origin` and `grid-origin`.
* With a geodetic `cs` and dated centrelines, Therion computes the magnetic declination itself, unless the data sets one.

## 3. Decisions

1. **Where the commands live**: a new _Project_ menu entry group and the project tree's right-click menu.
   * _Equate stations…_: on survey and centreline rows, and on the root file row; opens the dialog of decision 3.
   * _Coordinate systems…_: on the root file row (configuration or `.th`); opens the dialog of decision 6.
   * Both are disabled while the project is parsing (`isParsing`) and when no project is open.
2. **Undo**: the commands change `.th` and configuration files as text, exactly as _Include new file_ and _Remove from project_ do (`_applyIncludingFileEdit`): through the file's open text tab when there is one (its Undo reverts the edit), otherwise through `registerTextContentChange`. Each changed file becomes dirty and is written by Save or Save All, never behind the user's back. No `MPCommand`: those undo `.th2` drawing changes only.
3. **Equate dialog** (the user's choice: free text with autocompletion):
   * Two station fields at the start, and an _Add station_ button for more; each row can be removed while more than two remain.
   * Each field autocompletes from the project's station index (4.1). A suggestion shows the station's full name from the top (`2@first.main`), its survey and its file and line (`main.th:42`). Typing matches the station name and any part of the survey path, so `2@fi` and `first` both find `2@first.main`.
   * Text that matches no known station is accepted with a warning under the field (the station may come from data Mapiah doesn't read, such as an `.xvi`-only or a `source … endsource` block): Therion reports it if it's really wrong. Such text is read as a full name from the top, since it can't be made relative to a survey, so the line then goes at the top level of a `.th` file: _Place_ offers only those (found while implementing phase 2).
   * _Equate_ is disabled, with the reason, when fewer than two stations are filled in or two fields name the same station.
   * Stations of the same survey are allowed (Therion allows them, e.g. to close a loop); the dialog says nothing about it (confirmed by the user on 2026-12-13).
   * Below the fields, a preview: the line that will be written, with references made relative to its place (decision 4), and where: file, line and enclosing survey, e.g. `equate 2@first 1@second` → `index.th`, inside survey `main`, before line 57.
   * Opened from a survey or centreline row, the first field starts filled with nothing, but the autocompletion lists that survey's stations first.
   * _Equate_ and _Cancel_ sit in an `MPDialogBottomWidget`.
4. **Where the `equate` line goes**: in the lowest survey that contains every station's survey (their deepest common ancestor in the survey tree), as the book's `INDEX.th` convention does:
   * the line goes right before that survey's `endsurvey`, in the file that holds the `endsurvey` (the survey's `sourceFilePath`), indented like the survey's children (the _inside survey_ rule of `docs/plans/2026-12-11-new-files-in-project.md`, decision 2);
   * if the stations have no common survey (they sit in different top-level surveys), the line goes (confirmed by the user on 2026-12-13) at the top level of the `.th` file that `input`s or `source`s those surveys' files, when one `.th` file includes them all; otherwise at the top level, at the end, of the first `.th` file read by the configuration file. The preview shows it, and a _Place_ dropdown lets the user choose another valid place: any survey that contains all the stations, or the top level of any `.th` file in the project;
   * a survey whose `endsurvey` is missing is not offered;
   * a survey with `-namespace off` is skipped when building references (4.1), never chosen as the place unless it's the only one.
5. **Station references** are written relative to the chosen place: `st` for a station of the place's own survey, `st@a` for one of its subsurvey `a`, `st@b.a` for one of `a`'s subsurvey `b`, and the full path from the top for a top-level place. Arguments go through `THDirectiveLineAux.argument`.
6. **Coordinate systems dialog** (the user's choice: input and output `cs`):
   * **Output**: one field, _Output coordinate system_, with the configuration file's current top-level `cs` (the last one, since Therion uses the last). Empty means none: Therion then uses the first input `cs` it meets. Systems Therion can't output (section 2.2) are refused with the reason. Shown only when the project's root is a configuration file.
   * **Input**: a table with one row per centreline that has `fix` lines (from the station index, 4.1): file and line, survey, the fixed stations, and the `cs` in effect for them (the centreline's `cs` before its first `fix`, or _local_). Each row's `cs` is an editable field. A field at the top, _Set all to_, fills every row at once, for the usual project where all fixed stations use one system.
   * All `cs` fields autocomplete the systems of section 2.2: fixed names as they are, `EPSG:` and `ESRI:` followed by digits, `UTM` followed by a zone, `OSGB:` followed by two letters. Text that isn't one of them is refused with the reason, case ignored (Therion ignores case).
   * Warnings, shown in the dialog and not blocking: some rows have a `cs` and others don't (Therion requires all location data to have one once any has, section 2.2); an output `cs` is set but no input `cs`, or the reverse; the configuration file has several top-level `cs` lines (the earlier ones are ignored by Therion).
   * _Apply_ writes every change in one go, one edit per changed file (4.3), and reparses the project once. _Apply_ and _Cancel_ sit in an `MPDialogBottomWidget`.
   * `cs` in `surface`, `import`, `scrap` and `layout` blocks is shown, read only, in a third list, _Other location data_, so the user sees every `cs` of the project; editing those is out of scope (decision 9). They count for the "some have a `cs`, some don't" warning.
7. **How `cs` is written**:
   * Input: in the centreline, right before its first `fix` line, with that line's indentation: `cs UTM23S`. A `cs` line that already rules that `fix` (the last `cs` before it in the same centreline, or the `-cs` option of the `centreline` line) is edited in place instead, as the output `cs` is, and no new line is added. _Local_ removes that `cs` line. A centreline with `fix` lines under different `cs` lines (rare) shows one row per group, each with its own `cs`.
   * Output: the configuration file's top-level `cs` line is edited in place: only its system changes, on that same line, keeping its indentation and trailing comment; no new `cs` line is added next to it. With several, the last one is edited, since it is the one Therion uses. Only a configuration file without any top-level `cs` gets a new line: `cs <system>` right after the `encoding` line, or as the first line without one (the _inside configuration file_ place of the new-files plan). An empty field comments the line out (`# cs UTM23S`), like _Remove from project_ comments out a `source` line, so nothing the user wrote is lost. Earlier top-level `cs` lines are left alone; the dialog warns about them.
8. **No keyboard shortcuts**: both commands open dialogs from menus; there is no selection a shortcut could act on.
9. **Out of scope**: editing or removing existing `equate` lines from a dialog (the text editor does it; a list of the project's equates could come later); equating from `.th2` station points on the canvas; `fix` coordinates themselves; editing `cs` in `surface`, `import`, `scrap` and `layout` blocks; checking `EPSG`/`ESRI` numbers against PROJ; `cs-def` and `cs-trans` (Therion 6.1+ initialization commands); data inside a configuration file's `source … endsource` blocks (shown in neither dialog).

## 4. Steps

### 4.1 The station index

A pure, testable index of the project's stations and location data, built from the parsed project (no widgets, no controllers).

* **Centreline readings**: today `THGrammar.shotReading` assumes `from to length …` and ignores `data`. Add `THCentrelineAux` (`lib/src/auxiliary/th_centreline_aux.dart`) that walks a `THCentreline`'s `rawDataLines` in order and tracks:
  * `data <style> <readings order>`: the position of `from`/`to`/`station` in each reading line, for `normal`, `diving`, `cartesian`, `cylpolar` and `topofil` styles, and the `station` reading of interleaved (`newline`) data; `nosurvey` and `dimensions` still name stations;
  * `station-names <prefix> <suffix>`: applied to every station after it;
  * `station <name> …`, `fix <name> …`, `equate …` and `cs <system>` lines, each with its physical line number (`centreline.lineNumber + 1 + index`, counting continued lines as the parser does);
  * splay stations `.` and `-` are skipped; `-` and `.` as missing readings too.
* **Model**: `THStationIndexEntry { String name; THSurveyNode? survey; String filePath; int lineNumber; }` and `THFixedStationGroup { THCentrelineNode centreline; String? cs; int? csLineNumber; List<THStationIndexEntry> fixedStations; int firstFixLineNumber; }`, plus `THOtherLocationCs` for `cs` in `surface`, `import`, `layout` and `.th2` scraps (decision 6).
* **Namespaces**: `THSurveyNode.fullNamespace` is built from every enclosing survey id (`th_project_parser.dart:843`), even those with `-namespace off`. Add a `namespacePath` that skips them (read the option from `THSurvey.parsedOptions`), used for references; keep `fullNamespace` as it is for the tree.
* `THStationIndex.build(THProjectNode root)` gives `stations` (deduplicated by full name, first definition kept for the suggestion's file and line), `fixedStationGroups`, `otherLocationCs`, and `topLevelConfigCsLines` (the configuration file's top-level `THConfigSetting`s with keyword `cs`, in order).
* `THProjectController` exposes it as a computed value rebuilt after each parse, so both dialogs open at once on large projects.

### 4.2 Places and references

New `THEquateAux` (`lib/src/auxiliary/th_equate_aux.dart`):

* `commonSurvey(List<THStationIndexEntry> stations)`: the deepest `THSurveyNode` that is an ancestor of (or is) every station's survey, or null.
* `candidatePlaces(...)`: decision 4's list, default first; each place has its file, insertion line, indentation and a label for the preview.
* `reference({required THStationIndexEntry station, required THSurveyNode? place})`: decision 5.
* `parseTypedStation(String text, THStationIndex index)`: resolves what the user typed (`2@first.main`, `2@first` when unambiguous, `2` in the opening row's survey) to an index entry, or null for the warning of decision 3.
* `equateLine(...)`: `equate` plus the references, through `THDirectiveLineAux.argument`.

New `THCoordinateSystemAux` (`lib/src/auxiliary/th_coordinate_system_aux.dart`):

* `isValid(String text)`, `isValidForOutput(String text)` and `suggestions(String typed)` for the systems of section 2.2; the names and ranges go in `mp_constants.dart` (no magic numbers).
* `inputCsEdits(...)` and `outputCsEdit(...)`: the line changes of decision 7, as `(lineNumber, newLine?)` replacements and insertions on a file's current content.

Reuse `THProjectNewFileAux.insertionLine`/`insertInclude`'s rules (indentation, line endings, final newline) instead of copying them: move what both need into a shared helper, e.g. `THProjectTextEditAux.insertLine(content, beforeLine, text, indentation)` and `replaceLine(...)`.

### 4.3 Project controller

* `THProjectController.equateStations({required List<String> references, required THEquatePlace place})` and `setCoordinateSystems({String? outputCs, required Map<THFixedStationGroup, String?> inputCs})`, each returning a typed result (`applied`, `projectChanged`, `failed`).
* Both build the new content of every file they change from its current content (`textContentSnapshot`, pending edits included), then apply them with a generalized `_applyIncludingFileEdit` that takes several files: each through its open text tab or `registerTextContentChange`, then **one** dirty-preserving reparse. If the project changed meanwhile (epoch or root), nothing is applied.
* Several edits in one file (decision 7) are applied bottom-up so earlier line numbers stay valid.

### 4.4 Dialogs

* `lib/src/widgets/mp_equate_stations_dialog_widget.dart`, `MPEquateStationsDialogWidget`: decision 3, using Flutter's `Autocomplete<THStationIndexEntry>` with the index of 4.1; keys `MPEquateStationsDialogField|<n>`, `…AddStation`, `…RemoveStation|<n>`, `…Place`, `…Preview`, `…Equate`.
* `lib/src/widgets/mp_coordinate_systems_dialog_widget.dart`, `MPCoordinateSystemsDialogWidget`: decision 6; keys `MPCoordinateSystemsDialogOutput`, `…SetAll`, `…InputRow|<n>`, `…Warnings`, `…Apply`.
* Both are scrollable with the buttons always visible (`MPDialogBottomWidget`), Enter applies when enabled, Escape cancels, and have injectable apply callbacks for tests.
* `MPDialogAux.equateStations(...)` and `MPDialogAux.coordinateSystems(...)` open them and call the controller.

### 4.5 Menus

* `THProjectTreeNodeWidget._menuChildren`: _Equate stations…_ on `THSurveyNode`, `THCentrelineNode` and root rows; _Coordinate systems…_ on the root row. Keys `THProjectTreeRowContextMenuEquate|<rowId>`, `…CoordinateSystems|<rowId>`.
* The project tree header menu (or the app's _Project_ menu, wherever _New project_ and _Reload_ are today) gets both entries too, so they don't depend on finding the right row.

### 4.6 Localization and help

* New `.arb` strings (EN and PT), sorted with `scripts/sort_arb_files.dart`, then `flutter gen-l10n`: _Equate stations…_ / _Equiparar estações…_, _Coordinate systems…_ / _Sistemas de coordenadas…_, _Add station_ / _Adicionar estação_, _Station_ / _Estação_, _Place_ / _Local_, the preview line, the unknown-station and same-station messages, _Output coordinate system_ / _Sistema de coordenadas de saída_, _Set all to_ / _Definir todos como_, _Local (none)_ / _Local (nenhum)_, _Other location data_ / _Outros dados de localização_, the invalid-system and not-for-output messages, and the warnings of decision 6. No all-caps.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_: what the two commands do, where Mapiah writes each line, and that the changed files must then be saved.
* No keyboard shortcut changes (decision 8).

## 5. Tests

Write each test first and see it fail.

* **`THCentrelineAux`**: stations of `normal` data in the default and a custom order (`data normal from to compass clino length` and `data normal to from length compass clino`), `diving`, interleaved `station` lines, `station-names` prefix and suffix, splays skipped, `fix`/`station`/`cs` lines with their line numbers, continued lines, CRLF.
* **`THStationIndex`**: nested surveys give `st@b.a`-style full names; `-namespace off` surveys are left out of names; the same station in two centrelines appears once; `fixedStationGroups` with and without a `cs`, and with two `cs` groups in one centreline; top-level `cs` of the configuration file in order, not those inside a `layout`.
* **`THEquateAux`**: `commonSurvey` for siblings, for a station and one of its parent survey's, and for different top-level surveys (null); `reference` from each kind of place; `candidatePlaces` order and its default; a survey without `endsurvey` is not offered; `parseTypedStation` with a full name, an unambiguous short one, an ambiguous one (null) and an unknown one.
* **`THCoordinateSystemAux`**: each system family valid, case ignored; `UTM0`, `UTM61`, `OSGB:TI`, `EPSG:` without digits invalid; `lat-long` valid for input, not for output; suggestions for `UT`, `EPSG:`, `os`.
* **Controller**: `equateStations` writes one line before the common survey's `endsurvey`, in the right file, at the children's indentation, the file dirty and not written to disk; through an open text tab its buffer gets the line and Undo removes it; `projectChanged` changes nothing. `setCoordinateSystems` adds `cs` before the first `fix`, replaces an existing one, removes it for _local_, edits the existing top-level `cs` line in place (same line, indentation and comment kept, no line added, the line count unchanged), edits the last one when there are several, adds the output `cs` after `encoding` only when the file has none, comments it out when emptied; edits in several files and several places of one file in one reparse.
* **Widgets**: the equate dialog's autocompletion, add and remove rows, disabled _Equate_ with its reasons, the unknown-station warning, the _Place_ dropdown and the preview; the coordinate systems dialog's rows, _Set all to_, refusal of invalid systems, each warning, and the output field hidden for a `.th` root; menu entries on the right rows; _Cancel_ changes nothing.
* **End to end**: the book's sample project (section 2.1: `main` with `first` and `second`) without its `equate`: the dialog proposes `equate 2@first 1@second` inside `main`; after Apply and Save, the line sits right before `main`'s `endsurvey` (the book wraps it in a `centreline`; both are valid Therion) and the project reparses with no errors.
* **Help/l10n**: the existing help-page and catalog-parity tests pass.
* Run `flutter analyze` and the whole suite (`scripts/test_fast.sh`); tests build paths with `p.join` so they pass on Windows.

## 6. Phases

Each phase is its own branch and commit, testable on its own:

1. **Station index** (4.1): no visible change; makes the parser's station data trustworthy. Implemented on 2026-12-13, with these changes from 4.1, all checked against Therion's sources (`thdata.cxx`, `thdataobject.cxx`, `thobjectname.cxx`):
   * `THCentrelineAux.read` (`th_centreline_aux.dart`) gives a `THCentrelineContent`: stations, `fix` lines with the `cs` in effect, `cs` lines and `equate` lines. It reads data lines as `thdata::insert_data_leg` does: each word is the next reading of the `data` order, a `newline` reading ends the line and the next line goes on from there, `ignoreall` ends it, `break` starts the order again. `group`/`endgroup` save and restore the data order and the `cs`, not `station-names`, as in Therion. `station-names` and `-cs` are also read from the `centreline` line, and `comment … endcomment` blocks are skipped.
   * `station-names` applies to every later name, also of `fix`, `station` and `equate`, as `thparse_objectname` does; a station of another survey (`1@side`) isn't counted as this centreline's.
   * The parser keeps a centreline's header options (`THCentreline.headerOptions`) and its first data line (`firstDataLineNumber`), and whether a survey makes a namespace (`THSurvey.createsNamespace`, from `-namespace off`).
   * Namespaces are taken from the tree (`THStationIndexAux.namespaceOf`), crossing the files that include each other, instead of a new field of `THSurveyNode`: `fullNamespace` is built per file and stops at a file's top.
   * The model (`th_station_index.dart`): `THStationIndexEntry` (name, full name, survey, centreline, file, line), `THFixedStationGroup` (centreline, `cs`, its line, fixed stations), `THLocationCs` (kind, system, file, line) for `outputCsLines` and `otherLocationCs` (layouts, surfaces, imports). `cs` of `.th2` and inline scraps is left for phase 3.
   * `THProjectController.stationIndex` is built on first use and dropped at each parse and when the project closes, instead of a MobX computed value: the tree's nodes aren't observable.
   * The shared text-edit helper of 4.2 moved to phase 2, which first uses it.
2. **Equate stations** (the equate parts of 4.2–4.6, and the shared text-edit helper of 4.2, which phase 1 left for its first user). Implemented on 2026-12-13, with these changes:
   * The helper is `THProjectTextEditAux` (`th_project_text_edit_aux.dart`): `insertLine`, moved from `MPNewProjectFileAux`, `lineCount` and `insertedLineNumber`, moved from `THProjectNewFileAux`, and `lineEndingOf`. `replaceLine` waits for phase 3, its first user.
   * `THEquateAux` (`th_equate_aux.dart`) has `commonSurvey`, `reference`, `candidatePlaces`, `resolve` (the plan's `parseTypedStation`), `suggestions`, `equateLine` and `plan`; the model (`th_equate_place.dart`) has `THEquatePlace`, `THEquateStation` (a project station or typed text), `THEquatePlan` and `THEquateStatus`.
   * The controller has `planEquate` and `addEquate`, which apply the line through the same path as _Include new file_ (`_applyIncludingFileEdit`), so an open text tab gets it and its Undo removes it.
   * Typed text that names no project station allows only top-level places (decision 3).
   * After the user's first real project (2026-12-13): the default place is the survey the dialog was opened from (right-clicked survey, or a centreline's survey) when it holds every station, and the deepest common survey only otherwise. Suggestions rank stations named as typed (or whose full name starts with it), then those whose name starts with or contains it, and last those that match only through a survey name, since a survey named `Lapa_Doce-2R1-3R1` made every one of its stations match `2R1` and `3R1`, and the 50-suggestion cap hid the stations meant.
   * The entry is on survey, centreline and root rows only: the project tree's header has buttons, no menu, to put it in.
   * Places inside a survey count only surveys that make a namespace, and a survey's `endsurvey` must be known.
3. **Coordinate systems** (the `cs` parts of 4.2–4.6). Implemented on 2026-12-13, with these changes:
   * `THCoordinateSystemAux` (`th_coordinate_system_aux.dart`) has `problemOf` (refuses unknown systems and, for the output, those Therion can't output), `suggestions`, `inputCsEdits`, `outputCsEdits` and `plan`. Its lists come from Therion's sources (section 2.2), kept in the helper with constants in `mp_constants.dart` for the zone ranges.
   * `THProjectTextEditAux` gained `lineAt` and `applyLineEdits`, which applies `THLineEdit`s (`th_line_edit.dart`: insert, replace, remove) bottom-up; `replaceLine` became a `THLineEdit.replace`.
   * The controller has `planCoordinateSystems` and `setCoordinateSystems`; it applies each changed file in turn through `_applyIncludingFileEdit`, one reparse per file, not one for all.
   * The input rows are the index's `fixedStationGroups`, grouped by the `cs` line in effect (`group … endgroup` blocks aside, one row per `cs` line).
   * The dialog checks only fields that changed, so a `cs-def` system already in the files (out of scope, decision 9) doesn't block the others.
   * `cs` of `.th2` and inline scraps are not listed.

## 7. Documentation

* `CHANGELOG.md`, in the unreleased version (1.5.0), **New features**: phase 2 "_Equate stations…_ writes an `equate` line joining stations of different surveys, in the survey that contains them all, with station names autocompleted from the project.", phase 3 "_Coordinate systems…_ sets the coordinate system of the project's fixed stations and of Therion's output." Phase 1 goes in **Infrastructure maintenance** if it changes nothing visible. New features: MINOR; 1.5.0 already is one (see Versioning in `AGENTS.md`).
* Add both commands to `TODO.md` under the right version and mark them done when merged.
* Update this plan's **Status** when implemented.

## 8. Risks

* **Wrong place, wrong names**: an `equate` in a survey too deep can't see the other survey, and references relative to the wrong survey name the wrong stations. The place and the relative references come from one function (4.2) with tests for each case, and the preview shows the exact line and place before anything is written.
* **Stations Mapiah doesn't see**: data styles or commands the index doesn't read, `source … endsource` blocks, or stations named only in `.th2` files are missing from the autocompletion. Typed text is still accepted (decision 3); Therion has the last word.
* **The "all or none" `cs` rule**: setting a `cs` on some fixed stations and not others makes Therion fail. The dialog warns, and _Set all to_ makes the common case one step.
* **Output restrictions incomplete**: Mapiah refuses on output only the systems the book names (section 2.2). Others Therion can't output, if any, are accepted and reported by Therion when it runs. At the start of phase 3, check the list against Therion's sources (`thcs.cxx`, `thcsdata`), in particular `JTSK03` (same axes as `JTSK`, which can't be output, but the book doesn't say), and update section 2.2 and the list. Keep the list in `mp_constants.dart` with a comment pointing to its source.
* **Several files changed at once**: a partially applied change would leave the project inconsistent. Everything is computed first, then applied only if the project didn't change meanwhile (4.3); each file's change is an ordinary unsaved edit the user can review, undo or revert before saving.
