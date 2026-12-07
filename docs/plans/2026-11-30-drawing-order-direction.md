<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Drawing Order Direction (#47)

**Date:** 2026-11-30
**Issue:** [#47](https://github.com/rsevero/mapiah/issues/47) — "Drawing order misleading on page 10 of User Guide pdf"
**Status:** Implemented in `4196037d`. Checked on 2026-12-07.
**Related:** [#33](https://github.com/rsevero/mapiah/issues/33) (fixed in `4df751d8`: new points, lines and areas go to the start of their scrap)

## 1. Problem

The help says the top row of the project tree (the first element in the file) is drawn first, at the bottom of the stack. Therion does the opposite: the first element in a scrap is drawn last, on top. The issue reporter is right.

The help is not the only place where Mapiah treats the first element as the bottom of the stack:

1. **Help and tooltip.** `assets/help/{en,pt}/th2_file_edit_page_help.md:92` and `th2ElementTreeDrawingOrderTooltip` in `lib/l10n/intl_{en,pt}.arb`.
2. **Canvas.** `mp_non_selected_elements_widget.dart:84` and `mp_non_selected_scraps_widget.dart:73` paint children in file order, so the first element ends up at the bottom. Since `4df751d8` puts new elements at the start of the scrap, a newly drawn element appears *under* older ones on Mapiah's canvas, while Therion draws it on top.
3. **Drawing-order actions.** `previewDrawingOrderAction` (`th2_file_edit_element_edit_controller.dart:~1558–1590`) moves elements toward the end of the file for *Bring forward* / *Bring to front* (Ctrl/Cmd+] and Ctrl/Cmd+Shift+]). In Therion, the end of the file is the bottom of the stack, so both directions are inverted.

File order itself, the order XTherion uses, is unaffected. Only how Mapiah interprets it changes.

## 2. How Therion draws (checked in Therion's source)

### 2.1 Inside a scrap

`thexpmap::export_mp` (`thexpmap.cxx:~2483`) walks each scrap's objects from the last one (`scrap->ls2doptr`) back to the first (`pscrapoptr`). So **the first element in the file is drawn last, on top**.

That walk runs once per group: first by `-place` (`bottom`, `default`, `top`), then separately for `-clip on` and `-clip off` objects. File order decides the stacking only *inside* each group. The whole scrap (background, fills, lines, points) is drawn before the next scrap.

### 2.2 Between scraps (no `map` defined)

1. Therion collects every selected scrap of the projection in input order: the order of the `input` commands, then the order inside each `.th2` file. Each scrap gets its own level, 1, 2, 3… (`thdb2d00.cxx:~446`).
2. `scrap-sort` (thconfig) is **on by default** (`thconfig.h:92`). With it on, scraps are re-sorted by Z, **highest first** (`thdb2d_compscrap`, `thdb2d00.cxx:141`). A scrap's Z is the average height of its linked stations (`thscrap::calc_z`). Scraps with no stations have no Z and are sorted to the end. The sort is `std::sort`, so scraps with equal Z (including all scraps without stations) have no guaranteed order among themselves.
3. Each scrap's level becomes `-(position)` (`thexpmap.cxx:1790`). `print_map` (`thpdf.cxx:~935`) draws levels from lowest to highest. So the last scrap in the list is drawn first, at the bottom, and **the first scrap is drawn last, on top**.

| Setting | On top | At the bottom |
|---|---|---|
| `scrap-sort on` (default) | Highest average station Z | Lowest Z; scraps without stations below everything, in no guaranteed order |
| `scrap-sort off` | First in file/input order | Last in file/input order |

Explicit `map` blocks were not checked.

## 3. Rule adopted by Mapiah

**First in the file is drawn on top**, for points, lines and areas inside a scrap and, for consistency, for scraps in a file. The project tree keeps file order, so the top row is the top of the stack, like a layers panel in a graphics program.

## 4. Steps

### 4.1 Canvas paint order

- `mp_non_selected_elements_widget.dart` (`addChildrenPainters`) and `mp_non_selected_scraps_widget.dart`: loop over `getDrawableChildrenMPIDs()` in reverse, so the first element in the file is painted last.
- Do the same for scraps.
- Selected elements and the line being drawn still go on top, as now.
- An area's fill is painted together with its border line, so the border line's position decides where the fill sits. Check that this still holds after the reversal.

### 4.2 Drawing-order actions

In `previewDrawingOrderAction`:

- *Bring to front*: `beforeSiblingMPID = staying.first` (start of the parent).
- *Send to back*: `beforeSiblingMPID = null` (end of the parent).
- *Bring forward*: each selected group goes before its previous unselected sibling (`MPMoveGroupPlacement.beforeSibling`, anchor `start - 1`).
- *Send backward*: each selected group goes after its next unselected sibling (`MPMoveGroupPlacement.afterSibling`, anchor `i`).
- Move the no-op checks along with these changes (for example `!front && staying.isEmpty` becomes the check for the new front case).
- The shortcut mapping in `mp_th2_file_edit_state.dart:111` maps to action names and stays as it is.
- This covers scraps as well as points, lines and areas.

### 4.3 Project tree

No code change. Rows stay in file order; dragging a row up now means bringing it forward.

### 4.4 Insertion position of new elements

New elements go to the start of their parent, so they appear on top:

- **Points, lines and areas from the drawing tools:** already at the start (`4df751d8`; the Add area tool is at `mp_th2_file_edit_state_add_area.dart:124`). Add a regression test for areas like the existing ones for points (`t1300`) and lines (`t1250`).
- **Paste and duplicate:** the top-level entries built in `th2_file_edit_copy_paste_controller.dart:74` use `mpAddChildAtEndMinusOneOfParentChildrenList`. Change them to go to the start. A pasted group keeps its own internal order: insert at indexes 0, 1, 2… rather than putting each item at index 0, which would reverse the group. An area's border lines stay with it. Children (`:151`, `mpAddChildAtEndOfParentChildrenList`) are unchanged. Check `mp_thelement_paste_aux.dart:~205` (`entry.positionAtParent`) for how positions reach the add commands.
- **Merge and split** keep the original element's position (`_buildMergedAreaCommand` and related code in `th2_file_edit_split_merge_controller.dart`). No change.
- **Scraps** go right after the active scrap, as in XTherion (§4.4.1), instead of at the end of the file. `createScrap` (`th2_file_edit_element_edit_controller.dart:~783`) calls `MPCommandFactory.addScrap` (`mp_command_factory.dart:~763`), which builds an `MPAddScrapCommand` with the default `scrapPositionInParent` (`mpAddChildAtEndMinusOneOfParentChildrenList`). Pass the position directly after the active scrap (`TH2HierarchyAux.newScrapPositionInFile`): the active scrap's index plus one. Comments between two scraps usually describe the scrap that follows, so they stay with it instead of ending up above the new scrap, as they would with XTherion's "before the next scrap". Without an active scrap, the new scrap goes right after the last scrap, or at the end of a file with no scrap. Undo removes the scrap from that position. With Therion's default `scrap-sort on`, the position rarely changes Therion's output, but it keeps the new scrap next to the one being worked on, in the file and in the project tree. Pasted and duplicated scraps (`mp_thelement_paste_aux.dart`) go to the same position, in clipboard order.

#### 4.4.1 What XTherion does

From `xtherion/me_cmds.tcl` in Therion's source:

- **New scrap** (`xth_me_cmds_create_scrap`, `:1078`): starting at the currently selected item in the command list, it searches forward for the next `scrap` and selects it, or the "end of file" entry if there is none. `xth_me_cmds_create` (`:260`) then inserts the new scrap *before* that entry. So the new scrap goes right after the current scrap's `endscrap`, or at the end of the file when the current scrap is the last one or nothing is selected.
- **New point, line or area** (`xth_me_cmds_create`, `:260`): if the selected item is the scrap line itself, the new element goes just after it, at the start of the scrap. Otherwise it goes just *before the selected element*, so it is directly above that element in Therion's stacking, not necessarily at the top of the scrap.

Mapiah keeps "start of the scrap" for points, lines and areas. That matches XTherion when the scrap is selected, is simpler, and still puts new elements on top. Copying XTherion exactly would mean inserting before the selected element, and Mapiah usually clears the selection while drawing.

### 4.5 Help and localization (EN/PT)

- Rewrite the **Drawing order** item of `assets/help/{en,pt}/th2_file_edit_page_help.md` (line 92). It should say:
  - The top row is drawn last, on top of the rows below it, as in Therion.
  - Inside a scrap, Therion first groups symbols by `-place` and `-clip`, then uses file order within each group.
  - With the default `scrap-sort on`, Therion stacks scraps by the average height of their stations, highest on top. File order only applies to scraps with `scrap-sort off`. Mapiah's canvas always uses file order.
  - Newly drawn and pasted elements go to the top. A new scrap goes right after the active scrap.
  - Selected elements are still painted temporarily above the others on Mapiah's canvas.
- Update `th2ElementTreeDrawingOrderTooltip` in `lib/l10n/intl_en.arb` and `lib/l10n/intl_pt.arb`, then run `flutter gen-l10n`.
- Check the **Areas** item (the border line row decides where the fill is layered), the scrap reordering paragraph (EN about line 423, PT about line 275) and the keyboard shortcut tables (`keyboard_shortcuts_edit.md`) for wording that assumes the old direction.

### 4.6 Tests

- Change the direction expectations in `test/t2462_commands_mpmoveelementscommand_test.dart`, `t3943`, `t3947` and `t3949`.
- New test for canvas paint order, for elements and for scraps: the first element's painter is added last; selected elements are still excluded and painted above.
- New test for paste and duplicate going to the start, with the group's internal order kept, including an area together with its border lines; undo restores the previous order.
- New test for the Add area tool inserting at the start.
- New test for _Add scrap_: the scrap goes right after the active scrap (before the next scrap), or at the end of the file when the active scrap is the last one or there is none; undo restores the previous file.

### 4.7 CHANGELOG

Add a Fixed entry referencing #47 (and #33 for the canvas showing new elements under older ones).

## 5. Out of scope

- Making the canvas copy Therion's scrap order (by Z) and its `-place`/`-clip` grouping. The help documents the difference instead.
- Explicit `map` blocks.

## 6. Decisions

1. New areas also go to the start of their scrap, including pasted and duplicated ones (§4.4).
2. New scraps go right after the active scrap, as in XTherion (§4.4, §4.4.1).
3. New points, lines and areas go to the start of the scrap rather than before the selected element (§4.4.1).
