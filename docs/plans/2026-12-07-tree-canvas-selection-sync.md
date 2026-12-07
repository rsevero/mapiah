<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Selection Sync Between the Canvas and the Project Tree

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07, in branch `feat_tree_canvas_selection_sync`. Differences from the steps below:
- §3.10/§4.4: the tree scrolls to show the first selected row only, not also the following ones that would fit.
- §4.4: rows declare their height in `THProjectTreeVisibleRow.extent` (28, or `mpProjectTreeOutsideProjectHeaderHeight` for the outside-project header, now a fixed-height row) and `projectTreeRowTopOffset` sums them. The empty state above the rows of a project-less tree has no fixed height: its last laid-out height is used. `itemExtentBuilder` isn't used.
- §4.3: the tab switch reveal comes from the reaction, which watches the active tab; `MPGeneralController._syncProjectTreeSelectionToActiveTab` is unchanged.
- §4.1: the pending reveal is a `TH2CanvasRevealRequest` (selection or scraps), not a rectangle, because bounding boxes depend on the canvas scale. `TH2FileWidget` calls `applyPendingReveal()`.
- §5: the tree → canvas widget tests are in the new `t4019`. The tab-less file case is covered by `t4016`, since the first layout of a tab zooms to the whole file anyway.

Proposed on 2026-12-07, checked against the code on `main` at `6142144f`.
**Related:** [TH2 element tree and drawing order](2026-09-23-th2-element-tree-and-drawing-order.md) (Phases 3 and 4 built the tree rows, tree selection and highlighting)

## 1. Goal

The drawing area (canvas) and the project tree on the left always show the same selection:

1. **Canvas → tree.** When elements are selected on the canvas, their rows are selected in the tree. The tree expands only what is needed to show those rows and scrolls so they are visible.
2. **Tree → canvas.** When an element (or scrap) is selected in the tree, it is selected on the canvas, and the view moves to show it. The view **pans** when panning is enough to show the whole element. It **zooms out** only when the element doesn't fit in the view at the current scale. It never zooms in.

## 2. What exists today

The selection is already shared state: the tree and the canvas read the same `TH2FileEditSelectionController` of each file. What's missing is making the other side *show* it.

| Piece | Where | What it does now |
|---|---|---|
| Tree tap selects on the canvas | `TH2ElementTreeRowWidget._onTap` / `_applySingleTap` (`th2_element_tree_row_widget.dart:~572–696`) | Plain, Ctrl and Shift clicks change the file's selection and active scrap. The view doesn't move. |
| Tree double-tap | `_applyDoubleTapExtras` (`:~698`) | Opens the tab if needed and calls `requestZoomToFit(MPZoomToFitType.selection)`: always zooms, in or out. |
| Right-click on a row | `_onBeforeOpenMenu` (`:~709`) | Selects the row if it wasn't selected. The view doesn't move. |
| Canvas selection highlights rows | `_isHighlighted` (`:~329`) | Selected rows are highlighted, but a row inside a collapsed scrap or a collapsed file row isn't shown, and the tree never scrolls. |
| Collapsed scrap mark | `_buildContainsSelectionMark` (`:~497`) | A collapsed scrap shows an icon when one of its children is selected. |
| Tab activation | `MPGeneralController._syncProjectTreeSelectionToActiveTab` (`mp_general_controller.dart:312`) | Selects the file's row, expands its ancestors and the file row itself. Scraps stay as they are. No scrolling. |
| Scrap expansion state | `THProjectTreeUIController.expandedTH2ScrapIds` | Scraps start collapsed; only expanded scraps are stored. |
| Tree list | `_THProjectTreeWidgetState` (`th_project_tree_widget.dart`) | `ListView.builder` with a `ScrollController`. Rows are `mpProjectTreeRowHeight` (28) tall, except `TH2OutsideProjectHeaderRow` and the empty-state row. |
| Canvas reveal | `TH2FileEditController.revealSelection` (`th2_file_edit_controller.dart:~2476`) | Used when text mode returns to the canvas. If the selection isn't fully visible it **centers** on it at the current scale; it never zooms. Before the first layout it sets `_pendingRevealSelection`, which `TH2FileWidget` consumes. Tested in `t3977`. |
| Zoom to fit | `zoomToFit` (`:~1653`) | Fits a bounding box with `mpCanvasVisibleMargin` (10 %) and `MPNumericAux.roundScale`, which rounds down. |

## 3. Decisions

1. **Which tree actions move the canvas:** a plain click, a Ctrl+click that *adds* an element, a Shift+click range, and a right-click that changes the selection, on point, line and area rows; a plain click and a selecting Ctrl+click on scrap rows. A Ctrl+click that removes an element doesn't move the view. Double-click keeps its explicit zoom to fit.
2. **What is revealed** is the whole selection after the click (its bounding box), not only the clicked element. Since tree selection can't span scraps, this is usually close to the clicked element. For scrap rows, it is the bounding box of the clicked scrap (plain click) or of all selected scraps (Ctrl+click).
3. **Canvas selections never move the canvas.** Only tree actions call the canvas reveal, explicitly. A reaction on the selection would also pan on Select All, undo, paste and so on, which the user didn't ask for.
4. **Panning is minimal**: the view moves only as far as needed to bring the target inside the visible area minus the margin, instead of centering on it. This keeps as much of the previous view as possible. When the target is already fully visible, nothing moves (as `revealSelection` does now).
5. **Zooming out** happens only when the target is larger than the visible area minus the margin. Then the view centers on the target at the largest rounded scale that fits it, which is always smaller than the current one.
6. **The new rule replaces `revealSelection`'s centering**, so returning from text mode also pans minimally and zooms out when needed. One rule for every reveal.
7. **Canvas → tree follows every selection change of the active tab**, whatever its cause (canvas click, window selection, Select All, undo, paste, text mode). This is cheap, and when the change came from the tree itself the row is already visible, so it is a no-op.
8. **Minimal expansion**: expand only the selected rows' ancestors: the project nodes above the file (`expandAncestorsOf`), the file row (project or standalone), and each scrap holding a selected element. Never collapse anything. A scrap the user collapses afterwards stays collapsed until the selection changes again.
9. **What the tree reveals**: selected points, lines and areas; when none, the selected scraps. The active scrap alone doesn't trigger a reveal, since activating a scrap from the canvas always comes with a selection.
10. **Tree scrolling is minimal too**: scroll only if the first selected row (in tree order) isn't fully visible, and then only enough to show it, plus as many of the following selected rows as fit.
11. **Tab switch**: activating a tab reveals that tab's selection in the tree (scraps and scroll), extending what `_syncProjectTreeSelectionToActiveTab` already does for the file row.
12. **Sidebar hidden or in project-search mode, or filter active**: the expansion is still applied, so the tree is right when shown again, but no scroll happens then. When the tree becomes visible again (sidebar expanded, back to tree mode), it scrolls to the last reveal request. While a filter is active, a selected row the filter hides isn't shown: the filter is never cleared automatically.
13. **Text mode is unchanged**: tree clicks move the text cursor and don't change the canvas selection (help, "Text mode").

## 4. Steps

### 4.1 Canvas reveal: pan, then zoom out only if needed

In `TH2FileEditController`:

- Add a pure helper (for example in `lib/src/auxiliary/mp_canvas_reveal_aux.dart`) that takes the visible canvas rect, the target rect, the current scale and the screen size, and returns the new center and scale, or `null` for no change:
  1. `inner` = visible rect deflated by `mpCanvasVisibleMargin / 2` of its width and height on each side (the same total margin as `zoomToFit`).
  2. Target fully inside `visible` → `null`.
  3. Target width ≤ `inner.width` and height ≤ `inner.height` → minimal pan: on each axis, if the target sticks out of `inner` on one side, shift the center by exactly that amount; else don't move on that axis. Scale unchanged.
  4. Otherwise → zoom out: scale = `roundScale(min(screenWidth * (1 - margin) / targetWidth, screenHeight * (1 - margin) / targetHeight))`, clamped to at most the current scale; center = target center. Target sizes below `mpMinimumSizeForDrawing` use that minimum, as in `_getFileDrawingSize`.
  - Work in canvas coordinates built with `offsetScreenToCanvas` and `Rect.fromPoints`, as `revealSelection` does, so the Y-up flip is handled once there.
- Add `revealCanvasRect(Rect target)`: applies the helper's result with `_setCanvasCenter` / `setCanvasScale` (or `_changedCanvasTransform` when only the center changes). Before the first layout it stores the target in a pending field instead (replacing the `bool _pendingRevealSelection` with a pending reveal that remembers what to reveal), so a tree click on a tab-less file reveals the selection when its tab opens.
- Rewrite `revealSelection()` on top of `revealCanvasRect`, keeping `_selectionRevealRect()` (the line-point case in line edit mode stays a zero-size target, so it only pans).
- Add `revealScraps(Iterable<int> scrapMPIDs)`: union of the scraps' `getBoundingBox(...)`.
- Update `TH2FileWidget` (`th2_file_widget.dart:66`) to consume the new pending reveal.

### 4.2 Tree actions call the canvas reveal

In `TH2ElementTreeRowWidget`:

- `_applySingleTap`, the Ctrl+click add branch, the Shift range branch, and `_onBeforeOpenMenu` when it changes the selection: call `controller.revealSelection()` after the selection is set and the tab brought to the front.
- Scrap rows in `_onTap`: plain click → `controller.revealScraps([row.elementMPID])`; Ctrl+click that selects → `controller.revealScraps(selectionController.selectedScrapMPIDs)`.
- Leave `_applyDoubleTapExtras` as it is.
- For a file without a tab, the reveal goes pending (§4.1) and applies when the tab opens; it is dropped when a later reveal replaces it.

### 4.3 Canvas → tree: expansion and reveal requests

In `THProjectTreeUIController`:

- Add `@action void revealTH2Selection(TH2FileEditController controller)`:
  1. Collect the selected point, line and area MPIDs (`mpSelectedElementsLogical` keys, keeping only `THPoint`, `THLine` and `THArea`); if none, use `selectedScrapMPIDsInFileOrder`. Nothing selected → return.
  2. Expand: `_syncProjectTreeSelectionToActiveTab` already covers project ancestors and the file row for the active tab; do the same here for the controller's file (project `TH2FileNode` → `expandAncestorsOf` + `expand`; standalone → `expand(standaloneTH2FileRowId(...))`). Add `th2ElementTreeRowId(th2FilePath, scrapMPID)` to `expandedTH2ScrapIds` for each scrap that is the parent of a selected element.
  3. Publish a reveal request: an `@observable` value holding the target row ids in file order and a generation counter that increases on every request (same pattern as `projectSearchFocusRequestGeneration`).
- Add the reaction that calls it. It lives in `THProjectTreeUIController` (a long-lived singleton, alive even when the tree widget isn't mounted). It observes the active TH2 tab's controller (from `MPGeneralController`), the key set of its `mpSelectedElementsLogical`, and its `selectedScrapMPIDs`, and fires on changes. Compare snapshots (sets of ints) so redraw-only changes don't fire it. Dispose it in `dispose()`.
- Skip it while the controller is in text mode (§3.13) and for broken files (their tree shows only a status row).
- Tab switch (§3.11): in `MPGeneralController._syncProjectTreeSelectionToActiveTab`, call `revealTH2Selection` for the new tab's controller when it exists. The reaction would also catch this through the active-controller change; implement it in one place only.

### 4.4 Tree scrolling

In `_THProjectTreeWidgetState`:

- Make every row's height known without building it: give `TH2OutsideProjectHeaderRow` and the empty-state row fixed heights (a new `mp_constants.dart` constant if 28 is too small for the header text), and pass `itemExtentBuilder` to `ListView.builder` so offsets are exact. Add a pure function `rowTopOffset(List<THProjectTreeVisibleRow> rows, int index)` for the scroll math and the tests.
- Add a reaction (disposed in `dispose`) on the reveal request generation. On a new request, wait for the next frame (the expansion rebuilds `visibleRows` first), then find the index of the first requested row id in the current `visibleRows`. Not found (filtered out, file not loaded yet) → do nothing.
- Minimal scroll: if the row is above the viewport, scroll so it is at the top; if below, scroll so the last requested row that still fits with the first one is at the bottom; if visible, don't move. Clamp to `minScrollExtent`/`maxScrollExtent`. Use `jumpTo`, as the drag auto-scroll does; skip the animation so that fast selection changes don't queue scrolls.
- On mount (sidebar expanded again, back from project search), consume the latest request once, after the first frame (§3.12).
- Keep the drag controller's `scrollController` unchanged; don't scroll while a drag is active (`_dragController.activePayload != null`).

### 4.5 Collapsed-scrap mark

Keep `_buildContainsSelectionMark`. It now shows only when the user collapses a scrap after selecting in it, which is still useful.

## 5. Tests

Write each test before its fix, and see it fail first.

- **t4015 `mp_canvas_reveal_aux_test.dart`** (pure helper): target already visible → `null`; target partly outside on the left / right / top / bottom → center moves exactly by the overflow plus margin, scale unchanged; target outside on both axes → both move; target larger than the inner rect on one axis → zoom out, centered, scale < current and the result fits; never zooms in for a tiny target; zero-size target → pan only. Cover the Y-up orientation with a target above and below the view.
- **t4016 `th2_canvas_reveal_test.dart`** (controller): `revealSelection` and `revealScraps` apply the helper; a reveal before the first layout stays pending and applies on `updateScreenSize` + layout; a newer reveal replaces a pending one. Update **t3977**'s `revealSelection` test, which expects centering: with minimal panning the expected center changes.
- **t4017 `th_project_tree_selection_reveal_test.dart`** (`THProjectTreeUIController`): a canvas selection inside a collapsed scrap expands only that scrap, plus the file row and project ancestors; other scraps stay collapsed; nothing gets collapsed; selecting scraps only expands the file row; a reveal request with the right row ids and a new generation is published; text mode and broken files publish nothing; a tab switch reveals the new tab's selection; redraw-only changes don't publish.
- **t4018 `th_project_tree_scroll_to_selection_widget_test.dart`** (widget): a long tree with the selected row below the viewport scrolls just enough to show it; a visible row doesn't scroll; a row hidden by the filter doesn't scroll; with the sidebar collapsed, expanding it later scrolls to the row; `rowTopOffset` matches the built rows' positions, including the outside-project header.
- **Tree → canvas widget tests** (extend **t3943** or add **t4019**): a plain click on a row whose element is off screen pans the canvas and keeps the scale; on a row whose element is bigger than the view, it zooms out; a Ctrl+click that removes an element doesn't move the view; a scrap row click reveals the scrap; a click on a row of a tab-less file reveals it when the tab is opened; double-click still zooms to fit.
- Run `flutter analyze` and the whole suite; these changes touch shared reveal code used by text mode (`t3976`–`t3990`).

## 6. Documentation

- Help pages `assets/help/{en,pt}/th2_file_edit_page_help.md`, "Drawing order and element tree":
  - **Selecting**: add that the canvas pans to show the selection, and zooms out only if it doesn't fit.
  - **Selection follows the canvas**: add that the tree expands the selected element's scrap (and its file) and scrolls to it.
  - **Scraps**: the line about the collapsed-scrap mark says "a dot"; the mark is an icon (`Icons.select_all`). Fix it while there.
  - "Text mode": state that returning to the canvas also pans minimally and zooms out only when needed.
- No new user-visible strings, so no `.arb` changes, and no new keyboard shortcuts.
- `CHANGELOG.md`, unreleased version, **New features**: "The project tree and the canvas now follow each other's selection: selecting on the canvas expands and scrolls the tree to the selected rows, and selecting in the tree pans the canvas to the selection, zooming out only when it doesn't fit." Check the unreleased version number against §Versioning in `AGENTS.md`: this is a MINOR change.
- Update this plan's **Status** when implemented.

## 7. Risks

- **Reaction cost** on large selections (Select All in a big file): the snapshot comparison and row-id building are O(selection). The tree rebuild already does O(rows) work, so this doesn't change the order of cost.
- **Feedback loops**: tree → canvas is an explicit call, not a reaction; canvas → tree only changes tree view state, never the selection. No loop.
- **Window resize while a reveal is pending**: the pending reveal applies after the layout that sets the new screen size, as the pending zoom does now.
- **Fixed row heights**: any new row kind must declare its height for `itemExtentBuilder`. Note it next to `THProjectTreeVisibleRow`.
