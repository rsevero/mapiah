<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Zoom Loupe Over the Drawing Area

**Date:** 2026-12-11
**Status:** Implemented on 2026-12-11. Differences from the steps below:
- **Position (§3.5):** the loupe doesn't move: no alternate place and no jumping aside, which the user found distracting. It is in the bottom left corner, `mpLoupeBottomMargin` (`mpGraphicalScalePadding` + `mpLoupeScaleBarClearance`, 56 px) above the bottom edge, so it doesn't cover the scrap scale bar. `MPLoupeAux.rect` replaces `defaultRect`, `alternateRect` and `nextIsAlternate`; `_isLoupeAtAlternatePosition`, `mpLoupeAvoidanceMargin` and `mpLoupeRightClearance` are gone.
- **Placement:** `MPLoupeWidget` is in `TH2FileWidget`'s `Stack`, after the canvas layers and before the station tooltip, not in `TH2FileEditBodyWidget`. It is in the canvas's own coordinates, under the action buttons all the same, and the canvas's mouse cursor applies over it.
- **Layers:** they moved to `TH2FileCanvasLayersWidget` (`th2_file_canvas_layers_widget.dart`), drawn by the canvas and by the loupe; its `keyPrefix` (`'loupe|'` in the loupe) keeps their keys apart. The station tooltip and the debug text stay in `TH2FileWidget`.
- **Focus:** `_loupeFocus` is `Offset?`, null when the pointer is outside the drawing area. `performSetLoupeFocus` sets it to null for any position outside the screen rectangle, which covers leaving the canvas and a drag that leaves it, so `showLoupe` doesn't use `isMousePositionOnCanvas`.
- **Minimum drawing area:** 2 loupe sizes (400 px) wide and high, not 3: a 1280×720 window has a drawing area about 530 px high.
- **Shortcut:** Ctrl+Alt+Z works in the states that use the shared key-down mixin, the same ones as Ctrl+Alt+R; not in the transient move, rotate and image states.
- **Settings page:** no range validation for doubles exists; the clamping getter is the only limit, as for the font size.
- **Tests:** `t4065`. `t3772` found the freehand line preview by type, which now also matches the loupe's copy while dragging; it finds both by key.
**Related:** `TODO.md`: "Create a small window that remains over the drawing area with a zoomed in version of the drawing. This small window should have the cursor centered all the time."

## 1. Goal

While the mouse is over the drawing area of a `.th2` file in canvas mode, show a small window (the _loupe_) in a corner of the drawing area. It shows a magnified view of the drawing, centered on the mouse cursor, and it follows the cursor as it moves, also while dragging. Two settings in the TH2 edit section control it:

- **Show loupe** (`TH2Edit_ShowLoupe`, bool, **default on**).
- **Loupe magnification** (`TH2Edit_LoupeMagnification`, double, default 4, from 2 to 10).

**Ctrl+Alt+Z** toggles _Show loupe_ from the drawing area.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Canvas stack | `TH2FileWidget.build` (`th2_file_widget.dart`) | A `MouseRegion` (hover → `performSetMousePosition`, exit → `mpMousePositionOutsideCanvas`) around `MPListenerWidget` around a `Stack` of layers: `MPImagesWidget`, `MPNonSelectedScrapsWidget`, `MPNonSelectedElementsWidget`, then conditional layers (scrap scale, selected elements, add line, freehand line, line edit, selection handles, selection window, the two "multiple clicked" highlights), `MPStationHoverTooltipWidget` and the debug mouse position text. |
| Layer painting | `THElementsPainter`, `MPRasterImagePainter`, etc. | Each layer is a `CustomPaint` of `screenSize`, wrapped in an `Observer` and usually a `RepaintBoundary`. Painters call `TH2FileEditController.transformCanvas` (scale, translate, `scale(1, -1)`), so they draw vector content in screen coordinates. |
| Mouse position | `TH2FileEditController._mousePosition` (`@readonly`), `performSetMousePosition`, `isMousePositionOnCanvas` | Updated only by hover and exit. `onHover` doesn't fire while a button is pressed, so during a drag the position is stale. `performSetMousePosition` also calls `stateController.state.setCursor()`. |
| Pointer moves | `MPListenerWidget.onPointerMove` | Dispatches drag updates to the state machine; doesn't record the position. |
| Editor overlay | `TH2FileEditBodyWidget._buildEditor` | `Stack`: `ClipRect(TH2FileWidget)`, state action buttons (`Positioned(top: 16, right: 16)`), action buttons (`Positioned(bottom: 16, right: 16)`), context FABs (`Positioned(top: 16, left: 16)`). The bottom left corner is free; the status bar and last-used PLA buttons are below the canvas, not over it. |
| Settings | `MPSettingID` (`mp_setting_type.dart`), `_boolDefaultSettings` / `_doubleDefaultSettings` (`mp_settings_controller.dart`), `_localizedSettingName` (`mp_settings_page.dart`) | Bool and double settings are drawn by type; the section comes from the `TH2Edit_` prefix. Ranges of doubles are enforced by clamping getters, such as `textEditorFontSize`. |

## 3. Decisions

1. **Vector rendering, not a screenshot.** The loupe draws the canvas layers again inside a `Transform`, instead of magnifying pixels (`RawMagnifier` / `BackdropFilter` with `ImageFilter.matrix`). The painters record display lists that are rasterized after the transform, so lines and symbols stay sharp at any magnification, and the loupe never shows the app bar, sidebar or buttons that are on screen near the canvas edges. Raster images are magnified as images, as on the main canvas.
2. **It's a magnifying glass.** Everything is magnified by the same factor, line widths and symbol sizes included. The paints are not recomputed for the loupe's scale; that would show something the main canvas never shows.
3. **What it shows:** the same layers as the main canvas, so editing feedback (selection, the line being drawn, the line being edited, selection handles and window, the highlights) is visible in it too. It leaves out the station hover tooltip and the debug mouse position text, which are screen-anchored overlays.
4. **The cursor is always at the center**, marked with a small crosshair drawn over the magnified content (the real mouse cursor is in the drawing, not in the loupe). The crosshair has a fixed size on screen and two contrasting strokes (light under dark) so it shows on any background, in light and dark themes.
5. **Position:** a rounded square of `mpLoupeSize` (200) logical pixels, with a border and a light shadow, in the bottom left corner of the drawing area, `mpLoupeMargin` (16) from its edges. When the cursor comes within `mpLoupeAvoidanceMargin` of the loupe, it jumps to the alternate place, the bottom edge left of the bottom right action buttons (`mpLoupeRightClearance` from the right edge, measured against the buttons when implementing), and goes back once the cursor comes near that place. The jump keeps the loupe from hiding what's under the cursor without making it chase the mouse. If the drawing area is too small for the loupe (narrower or shorter than `mpLoupeMinCanvasSizeFactor` × `mpLoupeSize`), it isn't shown.
6. **When it shows:** setting on, canvas mode (not text mode, not a broken file), and the mouse over the drawing area (`isMousePositionOnCanvas`). It also shows while dragging with any button, panning included. It hides when the mouse leaves the drawing area.
7. **It doesn't take input.** It's wrapped in `IgnorePointer`, so clicks, drags and wheel events over it reach the canvas below as if it weren't there. The cursor shape over it stays the canvas cursor.
8. **Magnification is a setting** (`TH2Edit_LoupeMagnification`, default `mpLoupeDefaultMagnification` = 4, clamped to `mpLoupeMinMagnification`..`mpLoupeMaxMagnification` = 2..10). What's useful depends on screen density, eyesight and how dense the drawing is. The loupe size is a constant, not a setting (decided).
9. **Magnification is relative to the current zoom, not a fixed zoom level** (decided). At 4× the loupe shows a quarter of the width and height its own size would cover on the main canvas, whatever the zoom. A fixed zoom level would show the same view as the canvas, or a smaller one, once the user zooms in past it, so the loupe would stop magnifying exactly when the user is doing detailed work; and at a low canvas zoom it would jump to a much bigger view than the user can relate to. Relative magnification always adds detail and keeps a steady relation to what's on screen. Very high zooms still work: the loupe's effective zoom is the canvas zoom times the magnification, with no extra limit.
10. **Keyboard shortcut Ctrl+Alt+Z toggles Show loupe**, as Ctrl+Alt+R toggles the direction ticks setting: it flips and saves the setting, so the choice survives a restart and the settings page shows it. Z for zoom; Ctrl+Z and Ctrl+Shift+Z (undo, redo) require Alt to be up, so they don't clash. It works in every canvas state, through the shared key-down mixin.
11. **Following the cursor during drags** uses a new observable, `_loupeFocus`, set on hover and on every pointer move, instead of making `performSetMousePosition` run during drags. That method also sets the cursor through the state machine and feeds the station hover tooltip, so calling it during drags could change existing behavior.

## 4. Steps

### 4.1 Settings

- `MPSettingID.TH2Edit_ShowLoupe` (`MPSettingType.bool`) and `MPSettingID.TH2Edit_LoupeMagnification` (`MPSettingType.double`), in alphabetical position in the enum and in `types`.
- `_boolDefaultSettings`: `TH2Edit_ShowLoupe: true`. `_doubleDefaultSettings`: `TH2Edit_LoupeMagnification: mpLoupeDefaultMagnification`.
- `MPSettingsController.showLoupe` and `MPSettingsController.loupeMagnification` (clamped, like `textEditorFontSize`).
- If the settings page validates double ranges anywhere (check how `TextEditor_FontSize` is handled), give the magnification the same treatment; otherwise the clamping getter is enough.
- `_localizedSettingName`: `mpSettingsSettingTH2EditShowLoupe` ("Show loupe" / "Mostrar lupa"), `mpSettingsSettingTH2EditLoupeMagnification` ("Loupe magnification" / "Ampliação da lupa").

### 4.2 Keyboard shortcut

In `mp_th2_file_edit_state_key_down_mixin.dart`, a `LogicalKeyboardKey.keyZ` branch for Ctrl (or Meta) + Alt without Shift, next to the existing undo/redo branch of the same `case`: read `TH2Edit_ShowLoupe`, `setBool` the opposite value, and mark the key processed. No redraw trigger is needed if `showLoupe` observes the setting (§4.4); otherwise call it as the Ctrl+Alt+R branch does.

### 4.3 Constants

In `mp_constants.dart`: `mpLoupeSize`, `mpLoupeMargin`, `mpLoupeAvoidanceMargin`, `mpLoupeRightClearance`, `mpLoupeMinCanvasSizeFactor`, `mpLoupeCornerRadius`, `mpLoupeBorderWidth`, `mpLoupeCrosshairLength`, `mpLoupeCrosshairGap`, `mpLoupeCrosshairStrokeWidth`, `mpLoupeDefaultMagnification`, `mpLoupeMinMagnification`, `mpLoupeMaxMagnification`.

### 4.4 Controller state

In `TH2FileEditController`:

- `@readonly Offset _loupeFocus` (screen coordinates of the drawing area) and `@action performSetLoupeFocus(Offset position)`. Called from the `MouseRegion`'s `onHover` (next to `performSetMousePosition`) and from `MPListenerWidget.onPointerMove` for every event, before the switch.
- `@readonly bool _isLoupeAtAlternatePosition`, updated in `performSetLoupeFocus` from the focus, the screen size and the two loupe rectangles (§3.5); a pure static helper computes the rectangles and the switch, so it can be tested without widgets.
- `@computed bool showLoupe`: setting on (read through the settings controller's trigger, so applying settings updates it), canvas mode, not broken, `isMousePositionOnCanvas` (make it observable, or add an observable equivalent, since today it's plain state), and the drawing area big enough.
- Run `dart run build_runner build --delete-conflicting-outputs` in the worktree and commit the regenerated `.g.dart` file.

### 4.5 Sharing the canvas layers

Move the layer list of `TH2FileWidget.build` into a method, `List<Widget> buildCanvasLayers({required bool forLoupe})`, used by the main stack and by the loupe. With `forLoupe: true` it leaves out `MPStationHoverTooltipWidget` and the debug text, and it uses different `ValueKey`s (`"...|loupe|$thFileMPID"`). Check that no layer registers itself in the controller or uses a `GlobalKey`; today `MPRasterImageWidget` and `MPSVGImageWidget` are stateful only to load their images, which is safe to do twice (check that the image loading is cached in the image element and not repeated).

### 4.6 Loupe widget

New `lib/src/widgets/mp_loupe_widget.dart`, `MPLoupeWidget`, a `StatefulWidget`:

- In `initState` it builds the layers once (`Stack(children: buildCanvasLayers(forLoupe: true))` in a `SizedBox` of `screenSize`) and keeps that widget instance. Each layer has its own `Observer`, so it repaints on its own triggers as on the main canvas.
- Its `build` is an `Observer` that reads `showLoupe`, `loupeFocus`, `isLoupeAtAlternatePosition`, `screenSize` and the magnification, and returns, when shown:
  `Positioned` (bottom left or alternate) → `IgnorePointer` → `Container` (border, shadow) → `ClipRRect` → `SizedBox(mpLoupeSize)` → `Stack[ OverflowBox(alignment: topLeft, max = screenSize) → Transform(transform: M, child: <the kept layers>), CustomPaint(MPLoupeCrosshairPainter) ]`.
- `M` = `translate(mpLoupeSize / 2, mpLoupeSize / 2) · scale(m, m) · translate(-focus.dx, -focus.dy)`: the screen point under the cursor lands at the loupe's center. Passing the same child instance means a cursor move only rebuilds the `Transform`; the layers are neither rebuilt nor repainted, so they're only composited again.
- The background inside the loupe is the canvas interior color (`MPPainterAux.canvasInteriorColor`), so the area outside the drawing's content matches the canvas.
- New `lib/src/painters/mp_loupe_crosshair_painter.dart`: the crosshair of §3.4, a plus sign with a gap at the center so the exact point stays visible.
- Theme colors for the border and crosshair come from the `ColorScheme`, not hard-coded colors.

### 4.7 Placing it

Add `MPLoupeWidget` to the `Stack` in `TH2FileEditBodyWidget._buildEditor`, after the `ClipRect(TH2FileWidget)` and before the action buttons, so the buttons stay above it. The `Stack` has the drawing area's size, so the loupe's `Positioned` values are relative to the drawing area, and `_loupeFocus` (from the canvas's own `localPosition`) is in the same coordinates.

### 4.8 Localization and help

- `.arb` (EN, PT): the two setting labels.
- `assets/help/{en,pt}/mp_settings_page_help.md`, TH2 edit section: **Loupe magnification** and **Show loupe**, in alphabetical order in the section and in the index. Show loupe: what the loupe is, where it sits, that it jumps aside when the cursor gets close, that it hides when the mouse leaves the drawing, default on. Loupe magnification: relative to the current zoom, 2 to 10, default 4.
- `assets/help/{en,pt}/th2_file_edit_page_help.md`, **Edit window** section: a short **Loupe** subsection pointing to the two settings.
- Keyboard shortcut pages `assets/help/{en,pt}/keyboard_shortcuts_edit.md`: "Toggle loupe" / "Alternar lupa", **Ctrl+Alt+Z**, in alphabetical order (after "Toggle direction ticks on non-selected lines" in EN; at its alphabetical place in PT). Mention **Ctrl+Alt+Z** in the _Show loupe_ settings help and in the **Loupe** subsection, as _Show direction ticks on non-selected lines_ mentions Ctrl+Alt+R.

## 5. Tests

Write each test first and see it fail. Use the next free `t4xxx` numbers.

- **Settings:** `TH2Edit_ShowLoupe` defaults to true; `loupeMagnification` defaults to 4 and clamps stored values below 2 and above 10.
- **Position helper (pure):** default rectangle in the bottom left; switches to the alternate place when the focus enters the default rectangle plus the avoidance margin, stays there while the cursor moves away, switches back near the alternate rectangle; too-small drawing area → not shown.
- **Widget:**
  - Hovering the canvas shows `MPLoupeWidget`'s content; leaving the canvas hides it; the setting off hides it; text mode hides it.
  - The `Transform`'s matrix maps the hover position to the loupe's center, for two positions and two magnifications.
  - A primary-button drag moves the focus (`loupeFocus` follows `PointerMoveEvent`s) without changing `mousePosition` during the drag.
  - Clicks over the loupe reach the canvas (e.g. a click over the loupe on an element selects it).
  - The loupe contains the element layers but not `MPStationHoverTooltipWidget`.
  - Moving the mouse doesn't rebuild the loupe's layers (count builds of `MPNonSelectedElementsWidget` with a test hook, or check that its painter instance is unchanged).
- **Shortcut:** Ctrl+Alt+Z turns the setting off and hides the loupe, and turns it on again; Meta+Alt+Z does the same; Ctrl+Z still undoes and Ctrl+Alt+Z doesn't undo; Ctrl+Alt+Shift+Z does nothing.
- **Help:** the shortcut appears in both keyboard shortcut pages and in the settings help (extend the existing documentation tests that read the shortcut pages, such as `t3919`, if they check entries).
- **Settings page:** both entries appear in the TH2 edit section with their labels; `t3735` (help internal links) keeps passing with the new index entries.
- Run `flutter analyze` and the whole suite.

## 6. Documentation

- `CHANGELOG.md`, 1.5.0 (not yet released), **New features**: "A loupe in the bottom left corner of the drawing area shows a magnified view of the drawing centered on the mouse cursor, and moves aside when the cursor gets close. Settings, TH2 edit section: _Show loupe_ (on by default; **Ctrl+Alt+Z** toggles it) and _Loupe magnification_ (2 to 10 times the current zoom, default 4)." 1.5.0 already has a new feature, so it stays a MINOR release (see Versioning in `AGENTS.md`).
- Mark the `TODO.md` item done when it's merged.
- Update this plan's **Status** when implemented.

## 7. Risks

- **Compositing cost:** every layer is composited twice per frame. The loupe is clipped to 200×200 px, and the layers' pictures are reused, so only the transform changes per mouse move. Check with a big file (tens of thousands of elements, as in `t4037`): if moving the mouse is noticeably slower with the loupe on, cull the loupe's painters to the visible rectangle, or fall back to `RawMagnifier` (raster) as a last resort.
- **Layers built twice:** each layer's `Observer` runs twice when its triggers change, so painter lists are built twice. Same mitigation as above if it shows in profiles.
- **Default on hides a corner:** the jump-aside behavior (§3.5) keeps the cursor's area visible, but a corner of the drawing is always covered. Ctrl+Alt+Z hides it at once; users who mind can leave it off.
- **Ctrl+Alt+Z on Linux desktops:** some desktop environments bind Ctrl+Alt combinations globally. Ctrl+Alt+Z isn't a common default, but if it's taken the setting still works.
- **Touch and trackpad:** with no hover (touch), the loupe shows only while a pointer is down and moving; for trackpad gestures it follows the last pointer position.
