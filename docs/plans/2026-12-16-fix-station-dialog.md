<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Project Command: Fix a Station (`fix` with its `cs`)

**Status:** planned on 2026-12-16, its decisions taken with the user the same day by voice; all 5 steps implemented the same day (see [section 6](#6-implementation-notes)).

## 1. Goal

A dialog that writes a `fix` line for a station of the project, with the coordinate system (`cs`) its coordinates are in, so the user doesn't have to find the right centreline, nor remember that the `cs` line must come before the `fix` it rules.

It follows the project commands of `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, which named `fix` as a later command and reuses what that plan built: the station index (its 4.1), the plan-then-apply flow of `THProjectController.planEquate`/`addEquate`, and the `cs` field of the _Coordinate systems_ dialog.

## 2. What Therion says

From the Therion Book (`thbook/ch02.tex`, _centreline_ and _Coordinate systems_):

* In a `centreline`: `fix <station> [<x> <y> <z> [<std x> <std y> <std z>]]` fixes a station's coordinates; `cs <coordinate system>` is the coordinate system of the stations with fixed coordinates.
* "`cs` applies to all subsequent location data until other `cs` is specified or until the end of the current object, whichever comes first." So a `cs` line rules the `fix` lines after it, in the same centreline.
* "If you do not specify any `cs` in your dataset, it is assumed you are working in `local` coordinate system, and no conversions are done. If you specify `cs` anywhere in the data, you have to specify it for all location data (`fix`, `origin` in `layout` etc.)."
* Only the units transformation, not calibration, is applied to the `fix` coordinates.

## 3. Decisions (taken with the user on 2026-12-16)

1. **Where it opens:** _Fix station…_ in the project tree's right-click menu of centreline rows, and also of survey rows and the root file row, as _Equate stations…_ is; `.th` file rows were added later, with _Rename station…_ (2026-12-16, the user's request). The `fix` line always goes in a centreline (decision 4); from a survey or root row the menu only opens the dialog. Disabled while the project is parsing and when no project is open.
2. **Fields:**
   * _Station_, autocompleted from the project's station index, as in the Equate dialog: a suggestion shows the full name, the survey and the file and line. Opened from a centreline or survey row, that centreline's or survey's stations come first.
   * _X_, _Y_ and _Z_, numbers.
   * No standard deviations (the user's choice): the line is `fix <station> <x> <y> <z>`.
   * _Coordinate system_: free text with the autocompletion and validation of the _Coordinate systems_ dialog's `cs` fields (the systems of section 2.2 of that plan, case ignored, `local` included), since `EPSG:`/`ESRI:` numbers and `UTM` zones make a closed list impossible. It is never empty (the user's choice): it starts filled (decision 3), and emptied or unknown text disables _Fix_ with the reason.
3. **The coordinate system's starting value:** the `cs` already in effect where the line goes (decision 4); without one there, the `cs` of the project's other `fix` lines when they all use the same one; otherwise `local`.
4. **Where the lines go:**
   * In the centreline that defines the station (its station index entry): right after the centreline's last `fix` line, or, when it has none, right before its first data line; with the indentation of the line it follows or precedes.
   * **Every `fix` the dialog writes gets a `cs` line right before it** (the user's choice): `cs <system>`, even when it repeats the `cs` already in effect there (`local` is written too, as `cs local`: Therion's default, `TTCS_LOCAL`). So the `cs` of a `fix` written by Mapiah is always on the line before it. Placing the pair after the centreline's last `fix` keeps every existing `fix` under the `cs` it had, since the new `cs` rules only the new `fix` and what comes after it.
5. **A station already fixed** (the user's choice, after the plan was first written): the dialog says so, naming the `fix` line (file and line), and becomes an edit of that line instead of an addition:
   * _X_, _Y_ and _Z_ start with that line's values, read from its text, and _Coordinate system_ with the `cs` in effect for it;
   * _Fix_ (named _Update_ in this mode) replaces the line in place, keeping its indentation, its trailing comment and any standard deviations it has (the dialog doesn't show them);
   * the line before it becomes `cs <system>`: edited in place when it already is a `cs` line, added otherwise, even when the system is unchanged. When another `fix` follows it in the centreline, the `cs` that ruled that one before (`cs local` when there was none) goes right after the edited line, so the other `fix` lines keep their system;
   * a station fixed more than once (rare) is edited at its first `fix` line, and the dialog says it has others.
6. **The "all or none" rule:** the dialog shows a warning, not blocking, as the _Coordinate systems_ dialog does, when the project's other `fix` lines have no `cs` (the dialog's line will have one), and when the chosen system is `local` while other `fix` lines use a geodetic one, or the reverse.

## 4. Open points, decided here unless the user says otherwise

* **A station the index doesn't know** can't be placed (there is no centreline to put it in): _Fix_ is disabled with the reason. The Equate dialog accepts unknown stations because an `equate` line can go at a survey's level; a `fix` can't.
* **The station's name** is written as its centreline's data names it, without the `station-names` prefix and suffix, which Therion adds to `fix` names too. Check how `THStationIndexEntry.name` holds it (with or without them) before writing it.
* **Units:** the dialog says the coordinates are in the centreline's length units in effect (`units`), meters by default. Reading them is new to the centreline reader; if it is too much, the label just says "in the centreline's length units".
* **Preview:** as the Equate dialog does, the lines that will be written and where: file, line and centreline, e.g. `cs UTM23S` and `fix 1 455300 7438500 820` → `main.th`, centreline of survey `main`, after line 12.
* **Undo and saving:** as in the equate and cs plan, decision 2: an unsaved edit of the file, through its open text tab when there is one (its Undo removes it), the project reparsed once; Save writes it.
* **No keyboard shortcut.**

## 5. Steps

1. **Plan the edit** (`THFixAux.plan`, beside `THEquateAux`): from the station's index entry, the centreline's content (`THCentrelineAux.read`: its `fixes`, `csLines` and stations with line numbers; the first data line, new if the reader doesn't give it) and the file's current text, the new text with the `cs` and `fix` lines of decision 4, keeping the file's line breaks. Tests: no `fix` yet, after the last `fix`, the same `cs` repeated, a different `cs`, `local` written as `cs local`, `-cs` on the `centreline` line, `group … endgroup`, CRLF, `station-names`. Editing (decision 5): the values read from an existing line, the line replaced in place with its comment and standard deviations, the `cs` line before it edited in place or added, a `fix` after it keeping its system.
2. **Controller:** `THProjectController.planFix` and `setFix` (adding or editing), as `planEquate`/`addEquate`, returning `added`, `updated`, `projectChanged` or `failed`. Tests: the file gets the lines unsaved, through an open text tab its Undo removes them, a project changed meanwhile.
3. **Dialog** (`MPFixStationDialogWidget`): the fields of decision 2, the starting `cs` of decision 3, the edit mode of decision 5, the warnings of decision 6, the preview, _Fix_ and _Cancel_ in an `MPDialogBottomWidget`. New strings (EN/PT). Tests: autocompletion order from a centreline row, numbers refused, an unknown station disabling _Fix_, the warnings, the preview.
4. **Menus:** _Fix station…_ on centreline, survey and root rows (`THProjectTreeRowContextMenuFix|<rowId>`), disabled while parsing. Tests in the project tree's menu tests.
5. **Help and changelog:** the project tree's help (EN/PT) gets _Fix station…_; `CHANGELOG.md`, _New features_, in the unreleased version.

## 6. Implementation notes

**Step 1** (2026-12-16):

* `THCentrelineAux.read` also gives `firstDataLineNumber` (the first `data` command or data line) and `stationNames` (each `station-names` setting, from the `centreline` line's option or a line, with its line number), in `THCentrelineContent`.
* `THFixAux` (`th_fix_aux.dart`): `existingFix(centreline, station)`, `values(content, fix)` (the three coordinates written on a `fix` line) and `plan(...)`, which gives a `THFixPlan` (`th_fix_plan.dart`: the written lines, the `fix` line's new number, the new content, `isUpdate`), or null when the content no longer has the lines read or the `station-names` in effect can't name the station. `THFixStatus` is there for step 2.
* Adding: the `cs` and `fix` pair goes after the last `fix` at its indentation; without one, before the first data line at its indentation; without data, before `endcentreline` at the first body line's indentation. The station is written without the prefix and suffix of the `station-names` in effect where the pair goes.
* Editing: the `fix` line is rebuilt with the new coordinates, keeping its station word as written, its standard deviations and its trailing comment (a `#` inside quotes doesn't count). The line before it is edited in place when it is a `cs` line (never the `centreline` line's `-cs` option), otherwise a `cs` line is inserted. A `fix` right after it, with no `cs` line between, gets the system it had (`local` without one) back right after the edited line, unless it equals the new one.
* Not handled: a `group … endgroup` around the last `fix` (the new pair would go inside the group; Therion's `endgroup` restores the `cs` anyway, so the other `fix` lines aren't affected).
* Tests: `t4116` (new; the multiwindow branch uses `t4110` to `t4115`).

**Step 2** (2026-12-16):

* `THProjectController.planFix` and `setFix` take the station's `THStationIndexEntry` (its centreline node, its name as the centreline reads it, its file), the three coordinates as text and the system, and work on the file's current content, pending edits included, as `planEquate`/`addEquate` do. `setFix` returns `THFixStatus.added` or `updated` (from `THFixPlan.isUpdate`), `failed` when there is no plan, `projectChanged` when the project changed while writing.
* The text tab's Undo is the text field's own, so the tests check that an open text tab gets the lines, as the _Include new file_ tests do, not the Undo itself. A project changed during the write isn't tested, as for `addEquate`; a file changed since the index was read is (`failed`).
* Tests: `t4117`.

**Step 3** (2026-12-16):

* `MPFixStationDialogWidget` (`mp_fix_station_dialog_widget.dart`) takes the station index, a preferred survey (its stations suggested first, as in the Equate dialog) and three functions, `infoFor`, `planFor` and `apply`, which the menu of step 4 binds to the controller's new `fixInfo`, `planFix` and `setFix`.
* `THFixAux.info` / `THProjectController.fixInfo` give a `THFixStationInfo`: the station's first `fix` line and its values, how many `fix` lines it has, and the `cs` in effect for that line, or where a new pair goes (the last `cs` line, or `-cs` option, before it).
* Fields: _Station_ (unknown text shows an error and disables _Fix_), _X (easting)_, _Y (northing)_, _Z (altitude)_ (each a number, as `double.tryParse` reads it, written as typed), with a helper about the centreline's length units (the simple version of the open point: the reader doesn't read `units`), and _Coordinate system_ (empty or unknown text shows an error and disables _Fix_).
* Choosing a station sets the system to decision 3's starting value; a station already fixed also fills X, Y and Z from its line, shows the notice (and the "has N fix lines" one), and the button becomes _Update_. Choosing another station afterwards clears those values.
* Warnings (decision 6), against the `fix` lines of `index.fixedStationGroups` other than the station's own: some without a `cs`; or a `local` choice among geographic ones, or the reverse.
* Preview: "Writes these lines in <file>, from line <n>:" and the lines, then the unsaved note.
* Tests: `t4117`, group `MPFixStationDialogWidget`.

**Step 4** (2026-12-16):

* `THProjectTreeNodeWidget._fixStationMenuItem` adds _Fix station…_ (`THProjectTreeRowContextMenuFix|<rowId>`) right after _Equate stations…_, on the same rows (survey, centreline, root; not standalone rows), disabled while parsing. New string `projectTreeFixStation` (EN/PT).
* `MPDialogAux.fixStation` opens the dialog with the controller's `stationIndex`, `fixInfo`, `planFix` and `setFix`, and with the survey of the row (a survey row itself, or the namespace survey around a centreline) as the preferred survey. A centreline row prefers its survey's stations, not only its own: the station index has no per-centreline ordering, and the survey's are the same in the usual one-centreline survey.
* Tests: `t4117`, group `project tree entry`.

**Step 5** (2026-12-16):

* Help (EN/PT, `mapiah_home_help.md`): a _Fix station…_ paragraph after the _Coordinate systems…_ one. The keyboard shortcut pages' dialog section is now _Equate stations, Fix station and Coordinate systems dialogs_ (Esc, Up/Down, Enter work the same in the new dialog).
* `CHANGELOG.md`: the _New features_ entry of 1.6.0, which this feature (a new command) keeps a MINOR release.
* `AGENTS.md` (the user's request): each step of a feature plan writes its own texts, so a plan's last documentation step only reviews them and adds what is missing.

