<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Draggable Zoom Loupe

**Date:** 2026-12-11
**Status:** Implemented on 2026-12-11. Differences from the steps below:
- **Hiding on canvas exit (§7):** the canvas's exit comes before the grip's enter in the same pointer event, so `performSetLoupeFocus` no longer clears `_loupeFocus` when the pointer leaves the drawing area: it keeps the last focus and clears a new `_isLoupeFocusOnDrawing` flag. `showLoupe` requires the focus and either that flag or `isLoupeGripActive` (grip hovered, or `_loupeDragRect` set while dragging), so the loupe stays shown on the grip, with its view frozen at the last focus.
- **Pointer back over the drawing:** when the grip moves away from under a still pointer (a double click puts the loupe back, or a drag ends with the loupe stopped at an edge), the pointer is over the drawing again without moving. The canvas `MouseRegion` gained an `onEnter` that calls `performSetLoupeFocus`, so the loupe shows again at once instead of after the next mouse move.
- **Drag start:** the grip's `GestureDetector` uses `DragStartBehavior.down`, so the loupe follows the pointer from where it went down; with the default, it trailed the pointer by the drag slop.
- **Default place:** `MPLoupeAux.rect` without a fraction is also clamped, so a small drawing area keeps the grip inside.
- **_Reset all settings_:** not tested; the settings page skips every `Internal_` setting (`_resetAllSettings`), so `Internal_LoupePosition` is kept.
- **Tests:** in `t4065`. Tests that press on the grip wait `kDoubleTapTimeout` at their end, for the countdown the double-click recognizer starts.
**Related:** `docs/plans/2026-12-11-zoom-loupe.md` (the loupe itself, on branch `feat_zoom_loupe`).

## 1. Goal

Let the user move the zoom loupe by dragging it to any place over the drawing area. It stays where it's put, in every `.th2` tab and after a restart, and a double click on its grip puts it back in its default place, the bottom left corner above the scale bar. Apart from that, the loupe keeps working as it does now: fixed while the cursor moves, centered on the cursor, and clicks and drags over its magnified view reach the drawing below it.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Loupe widget | `MPLoupeWidget` (`mp_loupe_widget.dart`), in `TH2FileWidget`'s `Stack`, inside `MPListenerWidget` and the canvas `MouseRegion` | An `Observer` that shows the loupe when `showLoupe` is true, at `loupeRect`, wrapped in `IgnorePointer` (`ValueKey('MPLoupe|<mpID>')`). |
| Place | `MPLoupeAux.rect(screenSize)`; `TH2FileEditController.loupeRect` (`@computed`) | Always the bottom left corner: `mpLoupeMargin` from the left, `mpLoupeBottomMargin` (above the scale bar) from the bottom. |
| Visibility | `TH2FileEditController.showLoupe` (`@computed`) | Setting on, canvas mode, not broken, `_loupeFocus != null`, drawing area big enough. `_loupeFocus` becomes null when the pointer leaves the drawing area (canvas `MouseRegion.onExit`) or a drag leaves it. |
| Editor stack | `TH2FileEditBodyWidget._buildEditor` | `Stack`: `ClipRect(TH2FileWidget)`, then the state action buttons, action buttons and context FABs. The canvas is at the stack's origin, so both share coordinates. |
| Internal settings | `MPSettingID.Internal_*`, e.g. `Internal_WindowPlacement` (a `string` parsed by `MPWindowPlacement`) | Hidden from the settings page and left alone by _Reset all settings_. |

## 3. Decisions

1. **Drag by a grip, not by the whole loupe.** A small tab, `mpLoupeGripWidth` × `mpLoupeGripHeight` (48 × 14), sits on the middle of the loupe's top edge, outside the square, with a drag handle icon. Only the grip takes the pointer; the magnified view stays click-through, as now, so working right next to or under the loupe doesn't start a drag by accident. The grip is outside the square, so it never covers the magnified content.
2. **Mouse cursors:** `SystemMouseCursors.grab` over the grip, `SystemMouseCursors.grabbing` while dragging.
3. **The loupe stays visible while the pointer is on the grip.** The grip is outside the canvas's hit path, so hovering it is a canvas exit, which today hides the loupe. While the grip is hovered or dragged, the loupe stays shown, with the magnified view frozen at the last focus.
4. **Where it can go:** anywhere its square and grip fit inside the drawing area, with no margin: it is clamped so that `rect.left ≥ 0`, `rect.right ≤ width`, `rect.top ≥ mpLoupeGripHeight` and `rect.bottom ≤ height`. It can cover the action buttons, which stay above it (§4.3), or the scale bar, if the user puts it there.
5. **One place for every tab, kept across restarts**, in a new internal setting, `Internal_LoupePosition` (`string`). It's stored as the fraction of the free room (`(left / (width − size), top / (height − size − gripHeight))`, each from 0 to 1, as `"x,y"`), so the loupe keeps its relative place when the window or the sidebar changes size and never ends outside the drawing area. Empty means the default place.
6. **Saved when the drag ends**, not on every move: during the drag the position is kept in memory in the controller (`_loupeDragRect`), so moving it doesn't write preferences many times a second.
7. **Double click on the grip** puts the loupe back in its default place (the setting becomes empty). The grip's tooltip says so: "Drag to move the loupe. Double-click to put it back in the corner."
8. **_Reset all settings_ doesn't move it**, like the other internal settings; the double click is the way back.
9. **No keyboard way to move it.** Ctrl+Alt+Z still turns it on and off.

## 4. Steps

### 4.1 Setting and geometry

- `MPSettingID.Internal_LoupePosition` (`MPSettingType.string`, default `''`).
- `MPLoupeAux`:
  - `static Offset? parsePosition(String value)` and `static String formatPosition(Offset fraction)`: `"x,y"` with each value clamped to 0..1; anything that doesn't parse is treated as empty.
  - `static Rect rect(Size screenSize, {Offset? fraction})`: the default place when `fraction` is null, otherwise the square placed at the fraction of the free room (§3.5).
  - `static Rect clampRect(Rect rect, Size screenSize)`: §3.4.
  - `static Offset fractionFor(Rect rect, Size screenSize)`: the inverse of `rect`, for saving. When the free room is zero in one direction, that fraction is 0.
  - `static Rect gripRect(Rect loupeRect)`: the grip's rectangle, centered on the top edge, above it.
- `MPSettingsController.loupePositionFraction`: `MPLoupeAux.parsePosition` of the setting, null when empty.
- Constants in `mp_constants.dart`: `mpLoupeGripWidth`, `mpLoupeGripHeight`, `mpLoupeGripIconSize`.

### 4.2 Controller

In `TH2FileEditController`:

- `@readonly bool _isLoupeGripActive`: true while the grip is hovered or dragged.
- `@readonly Rect? _loupeDragRect`: the loupe's place during a drag.
- `loupeRect` (`@computed`) becomes: `_loupeDragRect` when dragging, else `MPLoupeAux.rect(_screenSize, fraction: settings.loupePositionFraction)`, observing the setting's trigger, clamped by `clampRect`.
- `showLoupe` keeps its conditions, but `_loupeFocus` no longer becomes null on a canvas exit while `_isLoupeGripActive`: `performSetLoupeFocus` leaves the last focus in place when the position is outside the drawing area and the grip is active, and `showLoupe` also accepts `_isLoupeGripActive`. When the grip stops being active with the pointer outside the drawing area, the focus becomes null and the loupe hides, as now.
- Actions: `performSetLoupeGripHovered(bool)`, `performStartLoupeDrag()`, `performUpdateLoupeDrag(Offset delta)` (moves `_loupeDragRect`, clamped), `performEndLoupeDrag()` (saves `MPLoupeAux.fractionFor` to `Internal_LoupePosition` and clears `_loupeDragRect`), `performResetLoupePosition()` (sets the setting to `''`). They are UI-only (`perform*`), with no command or undo.
- Run `dart run build_runner build --delete-conflicting-outputs` in the worktree.

### 4.3 Widgets

- Move `MPLoupeWidget` from `TH2FileWidget`'s `Stack` to `TH2FileEditBodyWidget._buildEditor`'s `Stack`, right after `ClipRect(TH2FileWidget)` and before the action buttons, so the buttons stay above it and the grip's events never reach `MPListenerWidget`. Both stacks have the same origin, so `loupeRect` needs no change of coordinates. The magnified square keeps its `IgnorePointer`: in a `Stack`, a child that ignores the pointer lets the canvas below receive it, so the click-through behavior and the canvas cursor over the square stay as they are.
- `MPLoupeWidget` builds, when shown, a `Stack` of the square (`Positioned.fromRect(loupeRect)`, unchanged) and the grip (`Positioned.fromRect(MPLoupeAux.gripRect(loupeRect))`):
  `MouseRegion` (cursor §3.2, `onEnter`/`onExit` → `performSetLoupeGripHovered`) → `Tooltip` (§3.7) → `GestureDetector` (`onPanStart` → start, `onPanUpdate` → update with `details.delta`, `onPanEnd`/`onPanCancel` → end, `onDoubleTap` → reset) → the tab: rounded top corners, the loupe's border color and background, `Icons.drag_handle` of `mpLoupeGripIconSize`, key `ValueKey('MPLoupeGrip|<mpID>')`.
- `TH2FileCanvasLayersWidget` and the loupe's content are unchanged.

### 4.4 Localization and help

- `.arb` (EN, PT): the grip tooltip, `th2FileEditLoupeGripTooltip` ("Drag to move the loupe. Double-click to put it back in the corner." / "Arraste para mover a lupa. Clique duas vezes para devolvê-la ao canto.").
- `assets/help/{en,pt}/th2_file_edit_page_help.md`, **Loupe** subsection, and `mp_settings_page_help.md`, **Show loupe**: the loupe starts in the bottom left corner; drag the tab on its top edge to move it anywhere over the drawing; it stays there in every tab and after a restart; double-click the tab to put it back. The sentence "The loupe itself stays in place" becomes "The loupe itself stays in place while the cursor moves."
- No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail. Extend `t4065`:

- **Geometry (pure):** `parsePosition`/`formatPosition` round trip, clamping of out-of-range values, garbage → null; `rect` with fractions (0,0), (1,1) and (0.5,0.5) on two screen sizes; `clampRect` keeps the square and the grip inside; `fractionFor(rect(f)) == f`; `gripRect` is centered above the top edge.
- **Widget:**
  - The grip shows with the loupe and has the grab cursor.
  - Dragging the grip by (dx, dy) moves the loupe by the same amount, the canvas's state doesn't change (no selection window, no selection, state still the same), and the setting is written once, at the end.
  - Dragging past the edges clamps the loupe inside the drawing area.
  - The loupe stays shown while the pointer is on the grip, and hides when the pointer leaves the grip for outside the drawing area.
  - A click over the magnified square still reaches the canvas (the square still ignores the pointer).
  - The position persists: after a drag, a second `.th2` tab shows the loupe at the same place; with the window resized, the loupe keeps its fractions.
  - Double-clicking the grip puts the loupe back at `MPLoupeAux.rect(screenSize)` and empties the setting.
  - _Reset all settings_ on the settings page doesn't empty `Internal_LoupePosition`.
- Run `flutter analyze` and the whole suite.

## 6. Documentation

- `CHANGELOG.md`, 1.5.0 (not yet released), **New features**: extend the loupe entry: "Drag the tab on its top edge to move it anywhere over the drawing; it keeps that place in every tab and after a restart, and a double click on the tab puts it back in the corner." 1.5.0 stays a MINOR release.
- Update this plan's **Status** when implemented, and the zoom loupe plan's Status (the loupe moved to `TH2FileEditBodyWidget`).

## 7. Risks

- **Hiding on canvas exit:** the grip is outside the canvas's hit path, so entering it is a canvas exit. The `_isLoupeGripActive` guard (§4.2) must be set before the exit is handled; `MouseRegion.onEnter` of the grip and `onExit` of the canvas fire in the same pointer event, in an order to check in the widget test. If the order is wrong, the canvas exit can defer hiding to the end of the frame instead.
- **Overlap with buttons and overlay windows:** the user can put the loupe under the action buttons or where overlay windows open; the buttons stay above it, and overlay windows are above the editor stack.
- **Small drawing areas:** the stored fractions keep the loupe inside however small the area gets, and below the minimum size it's hidden as now.
