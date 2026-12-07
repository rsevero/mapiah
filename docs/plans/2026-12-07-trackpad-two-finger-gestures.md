<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Trackpad Two-Finger Pan and Pinch Zoom on the Canvas

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07. All decisions in [section 8](#8-decisions) confirmed on 2026-12-07. Tests in `t4035_ui_trackpad_pan_zoom_test.dart`; case 8 of [section 6](#6-tests) (a state without the mixin) was left out, since those states need an image or a rotation in progress. The pan direction, threshold and macOS momentum still need checking on real trackpads.

## 1. Goal

On a trackpad, two fingers move and zoom the `.th2` canvas the way maps do:

* **Moving two fingers together**, with the distance between them unchanged, drags the drawing: it follows the fingers, as dragging with the pan mouse button does.
* **Moving the fingers apart** zooms in; **moving them closer** zooms out. The zoom is centered on the middle of the canvas, or on the selection when there is one, which then stays where it is on the screen. The mouse pointer doesn't matter (changed on 2026-12-07; see [section 4.2](#42-zoom)).
* A gesture can do both at once: moving the fingers while spreading them zooms and pans together.

This is the TODO item "Implement trackpad drag with 2 fingers for zoom in/out", extended after discussion: the plain two-finger drag pans, and the change in finger distance zooms.

The mouse wheel keeps working as now: zoom, _Shift+wheel_ pans horizontally, _Ctrl+wheel_ pans vertically.

## 2. What happens today

`MPListenerWidget` (`lib/src/widgets/mp_listener_widget.dart`) wraps the canvas in a `Listener` that handles pointer down/move/up/cancel and `onPointerSignal`. Only `PointerScrollEvent` is handled, forwarded to `MPActuatorInterface.onTertiaryButtonScroll`, which `MPTH2FileEditStateMoveCanvasMixin` turns into fine zoom steps or a pan.

Flutter does not send trackpad two-finger gestures as scroll events on the desktop platforms Mapiah targets. Since Flutter 3.3, they arrive as a pan/zoom sequence, `PointerPanZoomStartEvent`, many `PointerPanZoomUpdateEvent`s and `PointerPanZoomEndEvent`, with `kind == PointerDeviceKind.trackpad`:

| Platform | Two-finger drag | Pinch |
|---|---|---|
| Linux (GTK embedder) | Smooth scroll from a touchpad source becomes a pan/zoom sequence (`fl_scrolling_manager`) | `GtkGestureZoom`, as a pan/zoom sequence with `scale` |
| macOS | Pan/zoom sequence from the scroll phases | Magnify gesture, in the same kind of sequence |
| Windows | Precision touchpads (DirectManipulation): pan/zoom sequence | Same sequence, with `scale` |

`Listener` has no `onPointerPanZoom*` callbacks set, so **two-finger gestures do nothing on the canvas today**. Touchpads that the platform doesn't report as such (old non-precision touchpads on Windows, some X11 setups) still send `PointerScrollEvent`s and keep behaving like a mouse wheel.

## 3. The event data

`PointerPanZoomUpdateEvent` carries, cumulative since the start event:

* `pan` / `localPan`: how far the fingers' midpoint moved, in logical pixels.
* `scale`: the ratio between the current and the initial finger distance; `1.0` while the distance is unchanged.
* `rotation`: ignored by this feature.

and, since the previous update, `panDelta` / `localPanDelta`.

`position` / `localPosition` stay at the same place for the whole gesture: the pointer doesn't move while the fingers do the gesture. On macOS and Windows that place is the mouse pointer. **On Linux it isn't**: Flutter's GTK embedder (`fl_scrolling_manager.cc`) reports, for a pinch, the position of the last mouse button press or release (or mouse wheel event), which pointer motion doesn't update, and `(0, 0)` before any click. Found on real hardware on 2026-12-07; see [section 4.2](#42-zoom).

So panning and zooming can be separated per event without guessing:

* **Pan** by `localPanDelta`.
* **Zoom** by `scale / previousScale`, where `previousScale` is the `scale` of the previous event of the gesture (`1.0` at the start).

## 4. Behaviour

### 4.1 Pan

Each update moves the canvas by `localPanDelta`, exactly as `TH2FileEditController.onPointerMoveUpdateMoveCanvasMode` does with a pointer move's `delta`: `_canvasTranslation += delta / _canvasScale`. The drawing follows the fingers. No modifier changes this.

The direction must be checked on each platform (see [section 8](#8-decisions), item 4): the embedders pass the system's "natural scrolling" setting through in different ways.

### 4.2 Zoom

* The zoom is **continuous**, not in steps: the new scale is `currentScale * (scale / previousScale)`. A pinch is a direct manipulation, so steps would feel jumpy. The buttons, keys and wheel keep their rounded zoom levels; the next one used after a pinch rounds from wherever the pinch left the scale, as `MPNumericAux.calculateNextZoomLevel` already does.
* The **center** is the middle of the canvas, the drawing area: the canvas center stays and only the scale changes. The zoom ignores the mouse pointer and `event.localPosition`. Changed on 2026-12-07, after trying it: first the pinch zoomed around the pointer, which on Linux needed the last hover position, since `event.localPosition` is the last click's position there ([section 3](#3-the-event-data)).
* **Which canvas gets the pinch**: Flutter hit-tests the pinch at `event.localPosition`, so on Linux a pinch after a click on a toolbar button or a tab never reaches the canvas's `Listener`. `MPListenerWidget` therefore also registers a global pointer route (`GestureBinding.instance.pointerRouter.addGlobalRoute`), which receives every pointer event after the widgets under it: it takes a pan/zoom gesture that the `Listener` didn't get while the mouse pointer hovers over the canvas (`TH2FileEditController.isMousePositionOnCanvas`), converts its events to the canvas's coordinates and forwards them to the actuator. Each gesture is handled once, by whichever of the two got its start event. The other way round, the last click can be on the canvas while the pointer is elsewhere, such as over the project tree: the `Listener` then ignores the gesture once the pointer has left the canvas (`TH2FileEditController.isMousePositionOutsideCanvas`). Before the first hover, where the pointer is isn't known, and the `Listener` takes the gesture as before. On macOS and Windows the event's position is the pointer, so a gesture that reaches the `Listener` always has the pointer over the canvas.
* **On Linux, one movement either pans or zooms**: libinput decides at the start of a two-finger movement whether it's a scroll or a pinch, and the GTK embedder sends scroll sequences with `scale` always `1.0` and pinch sequences with `pan` always `(0, 0)`. Switching needs lifting the fingers. Confirmed on real hardware (KDE, Wayland) on 2026-12-07.
* **With a selection**, the zoom is around the middle of the selection's bounding box, wherever it is on the canvas, computed with `_calculateCanvasCenterForZoom` at its screen position: the selection stays where it is on the screen. Unlike `zoomIn`/`zoomOut`, the view doesn't jump to center the selection first. The pan of the same gesture still applies, before the zoom of each update, so the selection follows the fingers. Changed on 2026-12-07, after trying it ([section 8](#8-decisions), item 1).
* **Accidental zoom**: when two fingers drag, their distance is never exactly constant. On macOS and Windows the same sequence carries both, so a small threshold avoids zooming during a plain drag: zooming starts only once `|log(scale)|` exceeds `mpTrackpadPinchZoomStartThreshold` (proposed: `log(1.05)`, a 5% change in finger distance). From then on, until the gesture ends, every change in `scale` zooms, and `previousScale` starts from the value where the threshold was crossed, so the zoom doesn't jump. On Linux, GTK sends drag and pinch as separate sequences, so the threshold rarely matters there.
* **Limits**: Mapiah has no minimum or maximum zoom today; the buttons and the wheel can zoom without bound. The pinch doesn't add limits either, but it ignores any update whose resulting scale isn't finite and positive.

### 4.3 Momentum after a flick (macOS)

On macOS, after a quick two-finger flick the system keeps sending momentum (inertia) events once the fingers are lifted. Flutter sends them as `PointerScrollEvent`s with `kind == PointerDeviceKind.trackpad`, after the `PointerPanZoomEndEvent`. Today `onTertiaryButtonScroll` would turn them into **zoom** steps, so a flick to pan would end with a burst of zooming.

`onTertiaryButtonScroll` therefore treats a `PointerScrollEvent` whose `kind` is `PointerDeviceKind.trackpad` as a pan: it moves the canvas by `-scrollDelta`, continuing the movement of the flick (the sign to be confirmed on macOS). A `PointerScrollInertiaCancelEvent` (fingers put down again) needs nothing: the momentum events simply stop.

On Linux and Windows, kinetic scrolling is either not sent or arrives inside the pan/zoom sequence. If a platform sends trackpad scroll events that are not momentum, they pan too, which matches what two fingers do on the trackpad.

### 4.4 States

The gestures work in every state that already uses `MPTH2FileEditStateMoveCanvasMixin`: empty and non-empty selection, add point/line/area/freehand line, add line to area, edit single line, moving end/single control points, selection window zoom. Other states ignore them, through empty default methods in `MPTH2FileEditState`, as they ignore the wheel today.

A gesture can start while a mouse button is held, for example during a drag with the left button on a trackpad that supports it. The canvas then pans and zooms under the drag; the drag code reads canvas coordinates from each event, so it keeps working. No special handling is planned.

### 4.5 Redraw

`_changedCanvasTransform` already calls `triggerAllElementsRedraw`, so every update repaints. If tests or use show this to be slow on large files, see [section 8](#8-decisions), item 5.

## 5. Implementation

### 5.1 Listener

`MPListenerWidget.build` adds to its `Listener`:

```dart
onPointerPanZoomStart: (PointerPanZoomStartEvent event) {
  widget.actuator.onTrackpadPanZoomStart(event);
},
onPointerPanZoomUpdate: (PointerPanZoomUpdateEvent event) {
  widget.actuator.onTrackpadPanZoomUpdate(event);
},
onPointerPanZoomEnd: (PointerPanZoomEndEvent event) {
  widget.actuator.onTrackpadPanZoomEnd(event);
},
```

### 5.2 Actuator and state controller

* `MPActuatorInterface` gets `onTrackpadPanZoomStart/Update/End`.
* `TH2FileEditStateController` forwards them to `_state`, as it does `onTertiaryButtonScroll`.
* `TH2FileEditStateController` is the only implementer of `MPActuatorInterface` today.

### 5.3 States

* `MPTH2FileEditState`: empty default implementations.
* `MPTH2FileEditStateMoveCanvasMixin`:
  * `onTrackpadPanZoomStart` calls `th2FileEditController.startTrackpadPanZoom()`.
  * `onTrackpadPanZoomUpdate` calls `th2FileEditController.updateTrackpadPanZoom(panDelta: event.localPanDelta, scale: event.scale)`.
  * `onTrackpadPanZoomEnd` calls `th2FileEditController.endTrackpadPanZoom()`.
  * `onTertiaryButtonScroll`: a first branch for `event.kind == PointerDeviceKind.trackpad` that calls `th2FileEditController.moveCanvasByScreenDelta(-event.scrollDelta)` and returns ([section 4.3](#43-momentum-after-a-flick-macos)).

### 5.4 Controller

The gesture state lives in `TH2FileEditController`, which owns the canvas transform. It is plain state, not observable: nothing is drawn from it.

```dart
double _trackpadPreviousScale = 1.0;
bool _isTrackpadZooming = false;
```

* `startTrackpadPanZoom()`: resets both.
* `@action updateTrackpadPanZoom({required Offset panDelta, required double scale, required Offset zoomCenter})`:
  1. Pan: if `panDelta != Offset.zero`, `_canvasTranslation += panDelta / _canvasScale` and `_setCanvasCenterFromCurrent()`.
  2. Zoom: if not yet zooming and `|log(scale)| > mpTrackpadPinchZoomStartThreshold`, start zooming with `_trackpadPreviousScale = scale` (no zoom on this event). If zooming, compute `newScale = _canvasScale * scale / _trackpadPreviousScale`; if it's finite and positive, set the center with `_calculateCanvasCenterForZoom(zoomCenterScreen: zoomCenter, newScale: newScale)` and `_canvasScale = newScale`; then `_trackpadPreviousScale = scale`.
  3. `_changedCanvasTransform()` once, if anything changed.
* `endTrackpadPanZoom()`: resets both.
* `@action moveCanvasByScreenDelta(Offset delta)`: the pan of step 1, shared with `onPointerMoveUpdateMoveCanvasMode`, which then calls it with `event.delta`.

The order inside one update, pan first and then zoom, keeps a selection where the pan put it: the zoom is around its screen position after the pan.

### 5.5 Constants

In `mp_constants.dart`:

```dart
/// How much the distance between two fingers on a trackpad must change,
/// as |log(scale)|, before a two-finger gesture starts zooming. Avoids
/// zooming during a plain two-finger drag.
const double mpTrackpadPinchZoomStartThreshold = 0.04879016416943205;
```

(`const` isn't possible with `math.log`, so the value of ln(1.05) is written out, with a comment.)

## 6. Tests

New test file, next free number at implementation time (`t40xx_trackpad_pan_zoom_test.dart`). Widget tests build the canvas as the existing canvas tests do and send events with `TestPointer(1, PointerDeviceKind.trackpad)`: `panZoomStart`, `panZoomUpdate(pan:, scale:)`, `panZoomEnd`, through `tester.sendEventToBinding`.

1. A pan update with `scale: 1.0` moves the canvas center by `-pan / canvasScale` (in canvas coordinates, with the Y flip) and leaves the scale unchanged.
2. A pinch to `scale: 2.0` doubles the canvas scale, after the threshold, and the canvas center stays the same, within a tolerance, wherever the pointer is and whatever position the event reports.
3. A pinch to `scale: 0.5` halves the scale; the same fixed-point check.
4. `scale` changes below the threshold (e.g. `1.03`, `0.98`) don't change the scale, while the pan still applies.
5. Crossing the threshold doesn't jump: the scale after the crossing event equals the scale before it.
6. With a selection, a pinch zooms around the selection, which stays where it is on the screen, and its pan moves the selection with the fingers; a two-finger drag still pans.
7. A `PointerScrollEvent` with `kind: PointerDeviceKind.trackpad` pans and doesn't zoom; a mouse `PointerScrollEvent` still zooms (regression check for the wheel).
8. A state without the mixin ignores the gestures (scale and center unchanged).

Controller-level unit tests for `updateTrackpadPanZoom` cover the arithmetic without widgets, if the widget tests make the cases awkward. Nothing in these tests depends on paths or line endings, so they pass on Windows too.

Manual checks, on real hardware, since Flutter's test pointer can't reproduce the embedders: Linux (Wayland and X11), macOS, Windows with a precision touchpad. Each checks pan direction, pinch direction, zoom center, flick momentum, and that a plain drag doesn't zoom.

## 7. Documentation

* **Help pages** (`assets/help/en/th2_file_edit_page_help.md` and the PT one), section _Zoom and panning_: dragging with two fingers on a trackpad pans the drawing; moving them apart or together zooms in or out around the pointer.
* **Keyboard shortcuts pages**: nothing; these are gestures, not keys. If the pages list mouse actions, add the gestures there too.
* **`CHANGELOG.md`**, 1.3.0, _New features_: the new gestures, the help page update and the test file. 1.3.0 is already a MINOR release, which fits a new feature.
* **`TODO.md`**: mark the item done, rewording it to "Implement trackpad 2-finger drag to pan and pinch to zoom in/out." `TODO.md` currently has the user's uncommitted changes in the main checkout; touch it only in the task's worktree, and mention it in the summary.

## 8. Decisions

1. **Pinch with a selection** zooms around the pointer, unlike the zoom buttons, keys and wheel, which center on the selection ([section 4.2](#42-zoom)). Confirmed: around the pointer. Changed on 2026-12-07, after trying it: the pinch ignores the pointer; it zooms around the selection, without moving it, when there is one, and around the middle of the canvas otherwise.
2. **Continuous pinch zoom** instead of the fine zoom steps of the wheel ([section 4.2](#42-zoom)). Confirmed: continuous.
3. **Zoom start threshold**: 5% change in finger distance ([section 4.2](#42-zoom)). Confirmed: 5%, adjusted after trying it on real trackpads.
4. **Pan direction**: the drawing follows the fingers, whatever the system's natural scrolling setting is? Or follow the system setting, as scrolling a document does? Confirmed: the drawing follows the fingers, as with the pan mouse button and as maps do. Each embedder may already apply the system setting to `pan`; if one does, the implementation negates it there so that all platforms match. This needs checking on real hardware.
5. **Redraw cost**: every update repaints all elements, as the right-button pan already does. Confirmed: keep it, and only optimize if large files show a problem.
6. **Trackpad scroll events** pan instead of zooming ([section 4.3](#43-momentum-after-a-flick-macos)). Confirmed: yes; it fixes the flick momentum on macOS and matches the gesture.
