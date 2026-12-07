<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Create IDs for All Elements

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07. All decisions in [section 3](#3-decisions) confirmed on 2026-12-07. Differences from the steps below:
- **Command:** `MPCommandFactory.createTHIDs` takes the planned ids (`planned:`) instead of the file and scope, and always uses the "Create IDs" description, also for a single id (`multipleCommandsFromList` would have kept the single command's own description).
- **Element rows:** the _Create IDs_ entry comes right after the drawing order entries, before _Move to scrap_.
- **Messages:** `TH2FileEditController.showUserMessage` is the public wrapper of `_showUserMessage`.
- **Tests:** `t4025` (`MPCreateTHIDsAux`), `t4026` (command, controller, writing, undo and redo), `t4027` (project tree menus).
- **`TODO.md`:** not changed in this branch, since the main checkout had uncommitted changes to it; its item is to be ticked by hand. Checked against `main` at `bf0031f5`. Closes the `TODO.md` item _Create a "create THIDs for all elements" command_.

## 1. Goal

One command gives a Therion id (`-id <name>`) to every point, line and area of a `.th2` file that doesn't have one yet, as a single undoable step. Ids are what other Therion objects use to refer to an element (area borders, `join`, `equate`, map connections, labels in `thconfig`), so the user can then refer to any element without naming each one by hand.

Elements that already have an id keep it. Nothing else in the file changes.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Two id systems | `TH2File` (`th2_file.dart`) | Every element has an `mpID` (runtime). A Therion id is kept in `_mpIDByTHID`/`_thIDByMPID`, registered when the `-id` option is set. |
| Which elements take `-id` | `MPCommandOptionAux` (`mp_command_option_aux.dart:14–98`) | `THCommandOptionType.id` is supported by every point, line and area type. Scraps always have an id: it is a positional field of `THScrap` (`th_scrap.dart:31`), required by Therion. |
| Reading an element's id | `MPCommandOptionAux.getID` (`mp_command_option_aux.dart:~480`) | Returns the `-id` value or `null`. |
| New unique id | `TH2File.getNewTHID({element, prefix})` (`th2_file.dart:1167`) | `prefix` + the smallest counter from 1 not yet used in the file. The prefix defaults to the element type's name (`point`, `line`, `area`). It only sees ids already in the file: two calls before any command runs return the same id. |
| Adding an id to one element | `MPCommandFactory.addTHIDToElement` (`mp_command_factory.dart:573`) | An `MPSetOptionToElementCommand` with a `THIDCommandOption`. Its undo removes the option. |
| Reserving ids while building commands | `TH2FileEditSplitMergeController` (`th2_file_edit_split_merge_controller.dart:~1840`) | Keeps a `reservedTHIDs` set so ids generated in one build pass don't collide before the commands run. The model for this command. |
| Existing id conventions | `mpAreaTHIDPrefix = 'area'`, `mpLineTHIDPrefix = 'line'`, `mpScrapTHIDPrefix = 'scrap'` (`mp_constants.dart:785`); `addLineToArea` names a border line `<areaID>-line<n>`; new scraps get `<filename>-scrap<n>` (`th2_file_edit_element_edit_controller.dart:1337`) | Ids made by Mapiah are prefix + counter. |
| One undo step for many commands | `MPCommandFactory.multipleCommandsFromList` → `MPMultipleElementsCommand` | Runs and undoes the list as one unit. |
| Saving | `th2_file_writer.dart` | Rewrites only changed lines: each element given an id gets `-id <name>` on its `point`/`line`/`area` line. |
| Menus | Project tree `.th2` file row context menu (`THProjectTreeNodeWidget._menuChildren`, `th_project_tree_node_widget.dart:~120`): _Add scrap_ and _Hide others_/_Show all_ for a loaded file, _Reload_ for a broken one. Element tree row context menu (`th2_element_tree_row_widget.dart:~800`): scrap rows have Copy/Cut/Duplicate/Delete/Hide/Scrap options and act on every selected scrap when the clicked one is selected (`_menuSelection`, `:770`) | Where the command is offered (§4.4). |
| Tree edits | `MPGeneralController.prepareTH2FileForTreeEdit` (`mp_general_controller.dart:121`) | Returns the file's controller with its tab opened and active, switched to the select state; `null` when it isn't loaded, is broken, failed to load or is in text mode. _Add scrap_ on the file row uses it. |

## 3. Decisions

All confirmed on 2026-12-07.

1. **Which elements:** points, lines and areas without an `-id`. Scraps already have ids. Line segments, area border references, comments and the rest can't take one.
2. **Id format:** `<scrap id>-point<n>`, `<scrap id>-line<n>` or `<scrap id>-area<n>`, by element kind, for example `cave-scrap1-point3`, `cave-scrap1-line2`, `cave-scrap1-area1` (confirmed on 2026-12-07):
   * The kind word (`point`, `line`, `area`) follows the prefix + counter style Mapiah already uses (`area<n>`, `<area id>-line<n>`). The element's Therion type (`wall`, `station`, …) is not used: it would make ids longer, would need sanitizing for user-defined types, and would go stale when the user changes the type later.
   * Each kind is numbered separately: a scrap can have `-point1`, `-line1` and `-area1`.
   * The scrap prefix matters: Therion object ids share one namespace per survey, and several `.th2` files are often included in the same survey. Plain `point1` in two files would clash in Therion even though each file is fine for Mapiah. Scrap ids must already be unique in the survey, so prefixing with them keeps generated ids unique too.
   * `<n>` is the smallest counter from 1 for which the id is free in the file and not reserved in this run, as `getNewTHID` does.
3. **Order:** elements are numbered in file order (scrap by scrap, then each scrap's children in drawing order), so the result is predictable and repeatable.
4. **Entry points, both in the project tree's context menus and sharing one implementation** (confirmed on 2026-12-07):
   * **Whole file:** the `.th2` file row gets _Create IDs for all elements_.
   * **One or more scraps:** scrap rows get _Create IDs for elements_. Like the other scrap row entries, it acts on every selected scrap when the clicked scrap is selected, otherwise on the clicked scrap alone.
   * **Selected elements:** point, line and area rows get _Create IDs_. Like the other element row entries, it acts on every selected element of the clicked row's scrap when the clicked element is selected, otherwise on the clicked element alone (`_menuSelection`). The canvas has no context menu, so a canvas selection is reached by right-clicking one of its rows in the tree, which follows the canvas selection.
   * Not in the app bar's overflow (⋮) menu: that menu only exists when the app bar is narrow.
   * No keyboard shortcut: it is a rare action.
5. **One undo step**, described in the undo/redo tooltips as "Create IDs" (new `MPCommandDescriptionType.createTHIDs`). Undo removes exactly the ids it added.
6. **Availability:** enabled only for a loaded `.th2` file in canvas mode, not broken, with at least one element lacking an id in the scope. In text mode, for broken files and when every element already has an id, the entry is shown disabled, as other canvas-editing entries are.
7. **Feedback:** after running, a snackbar: "Created 37 IDs." (plural-aware via ICU `{count, plural, …}`).
8. **Selection is unchanged**, and the canvas doesn't redraw anything visible (ids aren't drawn), except the element tree, whose labels show ids and so update.
9. **Hidden scraps count:** _Create IDs for all elements_ also gives ids to elements of hidden scraps. "All elements" means all of them; hiding is only a view setting.
10. **No check against other files of the project:** generated ids are checked for uniqueness only within the file. The scrap prefix makes clashes with other files of the survey unlikely; a project-wide check is left for later (§7).

## 4. Steps

### 4.1 Id generation

New `lib/src/auxiliary/mp_create_thids_aux.dart`, with no widget dependencies:

* `static List<({THElement element, String thID})> plan({required TH2File th2File, required Iterable<int> mpIDs})`: the scope is a mix of scrap and element mpIDs. A scrap stands for all its children; an element stands for itself. The aux collects them without duplicates, walks them in file order (scraps in file order, each scrap's children in order), skipping elements that aren't `THPoint`/`THLine`/`THArea` or that already have an id (`MPCommandOptionAux.getID`). For each one it builds the prefix `'${scrap.thID}-$kindPrefix'`, where `kindPrefix` is `mpPointTHIDPrefix`, `mpLineTHIDPrefix` or `mpAreaTHIDPrefix`, and picks the first free counter, checking `th2File.hasElementByTHID` and a local `reservedTHIDs` set, then reserves it.
* Points, lines and areas are direct children of scraps in Mapiah's model. If any other nesting can occur (check `THIsParentMixin` users), walk descendants instead of children.
* New constant `mpPointTHIDPrefix = 'point'` in `mp_constants.dart`, next to the existing `mpLineTHIDPrefix` and `mpAreaTHIDPrefix`.

`getNewTHID` gains no new behavior; the reserved set stays local to the aux, as in the split/merge controller. Optionally, extract a shared `getNewTHID(..., reserved: Set<String>)` overload and use it in both places, if it simplifies the split/merge code without changing it.

### 4.2 Command

* `MPCommandFactory.createTHIDs({required TH2File th2File, required Iterable<int> mpIDs})`: returns `null` when `plan` is empty; otherwise `multipleCommandsFromList` of one `addTHIDToElement` per planned element, with `descriptionType: MPCommandDescriptionType.createTHIDs` and `completionType: MPMultipleElementsCommandCompletionType.elementsEdited`.
* New `MPCommandDescriptionType.createTHIDs`, with its localized text in `mp_text_to_user.dart`.

### 4.3 Controller

In `TH2FileEditElementEditController` (it owns similar file edits):

* `bool canCreateTHIDs({Iterable<int>? mpIDs})`: canvas mode, not broken, and `plan` not empty. `null` means every scrap of the file.
* `void prepareCreateTHIDs({Iterable<int>? mpIDs})`: builds the command, executes it through the undo/redo controller, and shows the snackbar with the count (§3.7) through `TH2FileEditController._showUserMessage` (`th2_file_edit_controller.dart:~3480`), which uses the app's navigator and so also works when the file had no tab before. Expose it (or a public wrapper) for this, keeping `onUserMessageForTesting` for tests.
* No MobX annotations needed if both read existing observables; if a new `@action` or `@computed` is added, run `build_runner` in the worktree and commit the `.g.dart` files.

### 4.4 UI

* **File row:** in `THProjectTreeNodeWidget._menuChildren`, after the _Hide others_/_Show all_ entry and a `Divider`, a `MenuItemButton` _Create IDs for all elements_ with `ValueKey('THProjectTreeRowContextMenuCreateAllTHIDs|${node.id}')`, enabled when `!isTextMode && controller.elementEditController.canCreateTHIDs()`. Its callback calls `prepareTH2FileForTreeEdit(fileNode.absolutePath)` (opening and activating the file's tab, as _Add scrap_ does, so the change is visible and undoable from the tab) and, if it returns a controller, `prepareCreateTHIDs()`. A file whose controller doesn't exist or isn't loaded shows no menu today, and that stays.
* **Scrap rows:** in the scrap row branch of the row context menu (`th2_element_tree_row_widget.dart`), a `MenuItemButton` _Create IDs for elements_ after _Scrap options_, enabled when `!isTextMode && canCreateTHIDs(mpIDs: ids)`, calling `prepareCreateTHIDs(mpIDs: ids)`. Give it a `ValueKey('THProjectTreeRowContextMenuCreateTHIDs|${row.rowId}')` like its neighbours.
* **Element rows:** in the `!row.isScrap` branch of the same menu, a `MenuItemButton` _Create IDs_ after the drawing order entries and a `Divider`, enabled when `!isTextMode && canCreateTHIDs(mpIDs: ids)`, calling `prepareCreateTHIDs(mpIDs: ids)`, with `ValueKey('THProjectTreeRowContextMenuCreateTHIDs|${row.rowId}')`. Rows of elements that can't take an id (if the tree shows any besides points, lines and areas) don't get the entry. An element that already has an id shows it disabled, unless other selected elements lack one.
* Scrap and element row entries first call `prepareTH2FileForTreeEdit(row.th2FilePath)`, as `_executeScrapEdit` and `_executeOrder` do (`th2_element_tree_row_widget.dart:1005`, `:1066`), and only go on when it returns a controller.

### 4.5 Localization and help

* New `.arb` strings (EN and PT), then `flutter gen-l10n`:
  * file row entry: "Create IDs for all elements" / "Criar IDs para todos os elementos";
  * scrap row entry: "Create IDs for elements" / "Criar IDs para os elementos";
  * element row entry: "Create IDs" / "Criar IDs" (the undo/redo description can reuse it if the wording stays the same);
  * snackbar: "{count, plural, =1{Created 1 ID.} other{Created {count} IDs.}}" / "{count, plural, =1{1 ID criado.} other{{count} IDs criados.}}";
  * undo/redo description: "Create IDs" / "Criar IDs".
* Help pages `assets/help/{en,pt}/th2_file_edit_page_help.md`: a new **Create IDs** subsection under _Element operations_, with its index entry: what it does, the id format and why the scrap prefix, that existing ids are kept, the three entry points (file, scraps, selected elements), that it is one undo step and is unavailable in text mode and for broken files.
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail.

* **`MPCreateTHIDsAux`** (new test file, e.g. `t4025_mp_create_thids_aux_test.dart`, picking the next free number): parse a small `.th2` with two scraps holding points, lines and areas, some with ids:
  * only elements without ids are planned, in file order;
  * ids follow `<scrap id>-point<n>`, `<scrap id>-line<n>` and `<scrap id>-area<n>`, each kind numbered separately, whatever the element's Therion type (a wall and a pit line both get `-line<n>`);
  * an id already in the file (e.g. an existing `cave-scrap1-line1`) is skipped and the counter goes on; two new elements of the same kind in one run get different ids;
  * scope limited to one scrap leaves the other scrap untouched;
  * a scope of selected elements plans only those that lack an id; a scope mixing a scrap and one of its elements plans that element once;
  * elements from two scraps in one scope get the prefix of their own scrap;
  * a file where every element has an id plans nothing.
* **Command** (`t1200`-style command test): executing adds the ids and registers them in `TH2File` (`hasElementByTHID`); undo removes exactly those ids and leaves the pre-existing ones; redo adds them again; the whole thing is one undo step.
* **Writing:** after the command, the written file has `-id <name>` added on each changed element's line and every other line unchanged (compare with an expected file in `test/auxiliary/`).
* **UI:**
  * File row: the entry is enabled for a loaded `.th2` file in canvas mode with elements lacking ids, also when the file has no tab; disabled in text mode and when nothing lacks an id; a broken file shows only _Reload_, as today. Choosing it opens and activates the file's tab, creates ids in every scrap and shows the snackbar.
  * Scrap rows: with several scraps selected, right-clicking one of them acts on all of them; right-clicking an unselected scrap acts on that scrap only. Disabled in text mode and when the scope has nothing lacking an id.
  * Element rows: with several elements selected, right-clicking one of them gives ids to the selected ones lacking one and leaves the rest of the scrap untouched; right-clicking an unselected element acts on it alone; disabled for an element that already has an id.
* **Help:** if a test checks the help pages' index against their sections, it covers the new subsection.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.3.0 (unreleased), **New features**: "New commands _Create IDs for all elements_ (context menu of a `.th2` file in the project tree), _Create IDs for elements_ (context menu of scraps in the project tree) and _Create IDs_ (context menu of points, lines and areas in the project tree, for the selected elements) give an id to every point, line and area in their scope that has none, as one undoable step." A new command that breaks nothing: MINOR, consistent with 1.3.0 (see Versioning in `AGENTS.md`).
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Long ids:** with long scrap ids (`<filename>-scrap<n>`), generated ids get long, for example `my-big-cave-scrap12-line7`. Accepted for uniqueness across files; the user can still rename any id in the element options.
* **Clashes with other files in the survey:** the scrap prefix makes them unlikely but can't rule them out (Mapiah only knows the open file). Not checked against the project in this plan; a project-wide check could come later.
* **Many elements:** a file with thousands of elements gets thousands of option commands in one `MPMultipleElementsCommand`. Building is linear with the reserved set; check that executing and undoing stay fast on a large test file and that the element tree updates once, not per element.
