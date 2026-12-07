<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Insert New Elements Where XTherion Would

**Date:** 2026-11-30
**Related:** [#47](https://github.com/rsevero/mapiah/issues/47) (`docs/plans/2026-11-30-drawing-order-direction.md`), [#33](https://github.com/rsevero/mapiah/issues/33)
**Status:** Implemented in `f51f1452`. Checked on 2026-12-07.

## 1. Goal

Since #33 and #47, Mapiah puts every new point, line and area, and every pasted or duplicated one, at the start of the active scrap, which is the top of the stack in Therion. XTherion instead puts a new element right before the selected item, so the user decides where it goes in the stack by selecting an element first. Mapiah should do the same.

## 2. What XTherion does (`xtherion/me_cmds.tcl`, `me_cmds2.tcl`, `me.tcl` in Therion's source)

- **Insertion** (`xth_me_cmds_create`, `me_cmds.tcl:260`): a new point, line or area is inserted right **before the selected item** of the command list. If the selected item is a `scrap` line, it goes right after it, at the start of the scrap. If it is an `endscrap`, it goes at the end of the scrap.
- **After creating** (`xth_me_cmds_create_point`, `xth_me_cmds_create_line`, `xth_me_cmds_create_area`): the new element is selected (`xth_me_cmds_select $id`). Consecutive new elements therefore stack, each on top of the previous one.
- **After deleting** (`xth_me_cmds_delete`, `me_cmds.tcl:383`): the item that took the deleted item's place is selected. Undoing a creation is a deletion, so the next new element goes back to the same position.
- **Areas:** the Insert area command creates the area right away, before the selected item; its border lines are added afterwards by clicking them.
- **After opening a file** (`me.tcl:679`): the "end of file" entry is selected (`xth_me_cmds_select 0`). Nothing guards against inserting there, so a new element drawn right after opening goes after the last `endscrap`, outside every scrap, and Therion rejects the file.
- XTherion always has a selected item: clicking empty canvas doesn't clear it.
- XTherion has no element copy/paste: _Edit_ > _Copy_/_Paste_ (`xth_app_clipboard`, `app.tcl:668`) only act on text fields.

## 3. The difference in Mapiah: an insertion anchor

Mapiah clears the selection when the Add point, Add line, Freehand line and Add area tools start (`MPTH2FileEditStateClearSelectionOnExitMixin`), and clicking empty canvas clears it too. So while drawing there is usually no selected element to insert before. Mapiah keeps an **insertion anchor** instead: an element of the active scrap, remembered from the selection and from the last element created, that survives the selection being cleared. New elements go right before it.

### 3.1 Rules

1. **Anchor present** in the active scrap: new elements go right before it.
2. **Selection:** when the logical selection is non-empty and inside the active scrap, the anchor becomes the selected point, line or area that comes **first in the file**, so new elements go on top of everything selected. An empty selection leaves the anchor unchanged.
3. **Creation:** after a drawing tool creates an element, the anchor becomes the new element, so consecutive elements stack upward as in XTherion.
4. **Paste and duplicate** go before the anchor, in clipboard order. Mapiah selects the pasted elements afterwards, so rule 2 moves the anchor to the first of them in the file.
5. **Anchor removed** (deleted, cut, moved to another scrap, or its creation undone): new elements go where the anchor was, before the element that took its place, as XTherion selects that element. If the anchor was the scrap's last element, they go before `endscrap`, at the end of the scrap.
6. **No anchor** for the active scrap (after opening the file, after the active scrap changes, or if the anchor was never set): new elements go to the **start of the active scrap**, on top. This matches XTherion with the `scrap` line selected, and today's behavior. It deliberately differs from XTherion right after opening a file, where new elements end up outside every scrap. The other option, the end of the active scrap (the closest valid equivalent of "before end of file"), would put new elements at the bottom of the stack, which is what #33 complained about.
7. **Changing the active scrap** (scrap row click, Alt+click, Alt+K) clears the anchor, like selecting XTherion's `scrap` line. When an element of another scrap is selected, the scrap is activated first and the selection then sets the anchor (rule 2).

## 4. Steps

### 4.1 The anchor

In `TH2FileEditElementEditController`, three plain runtime fields; none is MobX-annotated, so no `build_runner` run is needed:

- `int? _insertionAnchorMPID`: the anchor element.
- `int? _insertionAnchorScrapMPID`: the scrap it belongs to.
- `int _insertionAnchorLastIndex`: its last known index among the scrap's `childrenMPIDs`, updated whenever the anchor is set or used.

Methods:

- `void setInsertionAnchor(int? elementMPID)`: sets the three fields (null clears them).
- `int newElementPositionInActiveScrap()`: the index new elements are inserted at (§3.1, rules 1, 5 and 6):
  - the anchor is in the active scrap: its current index;
  - the anchor's scrap is the active scrap but the anchor is gone or now elsewhere: `_insertionAnchorLastIndex`, clamped to the index of the scrap's `endscrap`;
  - otherwise: `mpAddChildAtStartOfParentChildrenList`.

### 4.2 Keeping the anchor up to date

- **Selection** (rule 2): an `autorun` in `TH2FileEditController._initializeReactions`, registered in `_disposers`, reads `selectionController.mpSelectedElementsLogical`. When it is non-empty and every element is a point, line or area of the active scrap, it calls `setInsertionAnchor` with the one at the lowest index in the scrap's `childrenMPIDs`. This covers canvas clicks, selection windows, _Select all_ and project-tree row clicks.
  - **To verify:** whether selecting an area also puts its border lines in the logical selection (`_addAreaBorderLineSelection`). If it does, the area itself is the anchor, not its first border line.
- **Creation** (rule 3): after the command executes, set the anchor to the new element in:
  - Add point: `TH2FileEditElementEditController.addPoint`.
  - Add line: when the line is created (`th2_file_edit_area_line_creation_controller.dart:~825`), before its later segments are added.
  - Freehand line: `th2_file_edit_freehand_line_creation_controller.dart:~145`.
  - Add area: `mp_th2_file_edit_state_add_area.dart`, when the first clicked border line creates the area.
- **Active scrap** (rule 7): `TH2FileEditController.setActiveScrap` calls `setInsertionAnchor(null)` when the active scrap changes.
- **Undo and redo:** no special handling. Undoing a creation removes the anchor and rule 5 applies; redo uses the position stored in the command.
- **Text mode:** applying the text can replace elements and their MPIDs; rules 5 and 6 cover a stale anchor. Check that the autorun doesn't fire while text mode is applying.

### 4.3 Using the anchor in every creation path

Each factory gets an optional position parameter, and the caller passes `newElementPositionInActiveScrap()`:

- Add point: `MPCommandFactory.addPoint` (`mp_command_factory.dart:~729`) builds `MPAddPointCommand` with the default `pointPositionInParent` (start of the scrap).
- Add line and Freehand line: `MPCommandFactory.addLineFromLineChildren`, which builds `MPAddLineCommand` with the default `linePositionInParent`.
- Add area: `mp_th2_file_edit_state_add_area.dart:124` passes `mpAddChildAtStartOfParentChildrenList`. As in XTherion, the position is the anchor's when the area is created, not the clicked border line's.
- Automatic map-connection lines: `MPCommandFactory.addLineFromStartEnd` (`th2_file_edit_area_line_creation_controller.dart:~158`). They go before the anchor in the order they are created, but don't move it, because the user didn't draw them.
- Paste and duplicate (rule 4): in `MPTHElementPasteAux.materializeAndBuildCommands`, `nextElementPosition` starts at `newElementPositionInActiveScrap()` instead of `mpAddChildAtStartOfParentChildrenList`, and still advances by one per top-level entry, which keeps clipboard order and keeps an area with its border lines. `MPTHElementPasteAux` gets the start position from `TH2FileEditCopyPasteController.pasteElements`.

### 4.3.1 Add area tool bug found while implementing

The Add area tool adds the new area to its scrap in `TH2FileEditAreaLineCreationController._createNewArea`, with the default end-minus-one position, before `MPAddAreaCommand` runs. `THIsParentMixin.addElementToParent` keeps an element that is already a child where it is, so the command's position was ignored, and new areas always ended up at the end of the scrap, also after #33. `executeAddArea` now takes the area out of its scrap first when it is already there, so it goes to the command's position.

### 4.4 Out of scope

- Merge and split keep the original element's position.
- New, pasted and duplicated scraps keep going right after the active scrap (#47).

### 4.5 Help (EN/PT)

In the **Drawing order** item of `assets/help/{en,pt}/th2_file_edit_page_help.md`, replace "Newly drawn, pasted and duplicated points, lines and areas go to the start of their scrap, so they are on top" with: new, pasted and duplicated points, lines and areas go right above the selected element, or the last one drawn or pasted, so each goes on top of the previous one; select an element before choosing a drawing tool to choose where new elements go. Right after opening a file or activating a scrap, they go to the start of the scrap. Check the shortcuts pages and the rest of the help for the old rule.

### 4.6 Tests

New file `test/t4002_insertion_anchor_test.dart`:

- Without an anchor, a new point goes to the start of the scrap.
- After selecting `l1`, clearing the selection and drawing a point, the point goes right before `l1`.
- Two consecutive points stack: the second goes right before the first.
- A line, a freehand line and an area each go before the anchor; the area's position comes from the anchor, not from the clicked border line.
- With a multiple selection, the anchor is the selected element that comes first in the file.
- After deleting the anchor, the next element goes where the anchor was; if the anchor was the scrap's last element, it goes right before `endscrap`.
- Undoing a creation and drawing again puts the new element at the same position.
- Changing the active scrap resets the anchor to the start of the scrap; selecting an element of another scrap activates it and anchors to the element.
- Paste and duplicate go before the anchor in clipboard order, an area with its border lines, and the anchor then moves to the first pasted element.
- Map-connection lines go before the anchor without moving it.
- Undo of each of these restores the previous children list.

Update the "start of the scrap" expectations of `t1250`, `t1300`, `t3155` and `t4001`: either run them without an anchor or expect the anchor's position.

### 4.7 CHANGELOG

Add a Changes entry under 1.0.3.
