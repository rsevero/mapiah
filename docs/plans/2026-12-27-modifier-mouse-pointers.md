<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Show with the mouse pointer what a modifier key changes

**Status:** approved on 2026-12-27: all the decisions, and the separate fix of Shift+drag on a selected element (see _Found while checking the code_). Not started.

**When:** only after version 2.0.0 is released, including step 1. The user decided this on 2026-12-28. The fix of Shift+drag, which is apart from the plan, is already done and goes in 2.0.0.

**Depends on:** it builds on the trial of the `native_mouse_cursor` package in the branch `feat_native_mouse_cursor_trial`, and only its step 1 can start before that package is accepted.

**Goal:** when holding Ctrl, Shift or Alt changes what a click or drag does, the mouse pointer shows it, as soon as the key is pressed and until it is released, without moving the mouse.

_Ctrl_ here is the main modifier: Command on macOS (`MPInteractionAux.isMainModifierPressed`).

## Situations where a modifier changes a mouse operation

| #  | Situation | Modifiers that change it | When the key is read | Code |
| -- | --------- | ------------------------ | -------------------- | ---- |
| 1  | Click with the Select tool | Ctrl, Shift, Ctrl+Shift, Alt | on release | `…select_empty_selection`, `…select_non_empty_selection`, `_getSelectableElementsClicked` |
| 2  | Selection window, with a selection | Ctrl | on release | `…select_non_empty_selection` |
| 3  | Start to move the selection | Alt, Ctrl, Shift | on press and at each mouse move | `…select_non_empty_selection` |
| 4  | Move elements, line points, a control point or a curve | Ctrl, Shift | at each mouse move | `MPTH2FileEditStateMoveModifiersMixin` |
| 5  | Scale elements or an image | Ctrl, Shift, Alt | at each mouse move | `…select_non_empty_selection`, `…image_move_scale` |
| 6  | Rotate elements or an image | Ctrl, Shift | at each mouse move | `…element_rotate`, `…image_rotate` |
| 7  | Move an image | Alt; Ctrl, Shift | Alt on press; the others at each mouse move | `…image_move_scale` |
| 8  | Click or drag in line edit | Ctrl, Shift, Alt | on press, and on release | `…edit_single_line` |
| 9  | Drag the l-size and orientation compass of a line point | Ctrl, Alt | at each mouse move and when saving | `MPLSizeOrientationAux`, `…edit_single_line` |
| 10 | Draw a line | Shift; Ctrl, Alt with _xTherion cubic smooth_ | on press, and at each mouse move | `TH2FileEditAreaLineCreationController` |
| 11 | Click while adding a point or an area, or lines to an area | Alt | on release | `MPTH2FileEditPageAltClickMixin` |
| 12 | Mouse wheel over the drawing | Ctrl, Shift | at each wheel event | `MPTH2FileEditStateMoveCanvasMixin` |
| 13 | Click or drag in the azimuth compass of the option windows | Ctrl | at each event | `MPAzimuthPickerWidget` |
| 14 | Click an option value | Ctrl | on click | `TH2FileEditUserInteractionController` |
| 15 | Click a row of the project tree | Ctrl, Shift | on click | `th2_element_tree_row_widget`, `th_project_unincluded_rows_widget` |

**No modifier changes** a freehand line, the pivot of an image, panning by dragging, trackpad gestures, the loupe or a double-click. In _Zoom to a selection window_, pressing any key leaves the tool. On macOS, Control+press is a right-button press, not a modified click.

## What the systems can show
### Their own pointers
Checked in the engine source of the installed Flutter:

| Pointer | Linux | Windows | macOS |
| ------- | ----- | ------- | ----- |
| Open and closed hand (`grab`, `grabbing`) | yes | **no: plain arrow** | yes |
| Diagonal arrows | yes | yes | **no: plain arrow** |
| Horizontal and vertical arrows, cross, pointing hand | yes | yes | yes |
| Four arrows (`move`) | yes | yes | **no** |

- No system has pointers for _from the center_, _same proportions_, _without snap_ and most of the others.
- The open hand over a selected element, added on 2026-12-27, is therefore a plain arrow on Windows.

### Pointers drawn by Mapiah
`native_mouse_cursor` turns a drawing into a real pointer of the system. Read in the source of version 1.2.1 and in the trial:

- The system draws it, so it follows the mouse without delay, and any combination of pointer and badges can be one drawing.
- The trial has the code this plan needs: `MPCustomMouseCursor` names a pointer and its system fallback, and `MPCustomMouseCursorAux` creates it, shows it in the canvas and creates it again when the scale of the screen changes. Its tests cover the change with the mouse still, and the click point at scales from 1 to 3.
- A pointer is created in the background the first time it is asked for. Until it is ready, the fallback shows.
- **Mapiah Multiwindow can't use it on Linux:** the package only changes the pointer of the main window. The trial leaves it off in Multiwindow on every system.
- **Still to be checked by hand** in the trial: Windows and macOS entirely, and on Linux other scales, two screens and the other kind of session. The most important one is that Flutter doesn't put its own pointer back on macOS.

## Decisions
1. **One pointer drawn by Mapiah, with its badges.** The pointer says what a drag does: hand, arrows or cross. A small badge at its lower right says what the modifier changes. Both are a single drawing, given to the system with `native_mouse_cursor`.
2. **Combined modifiers show one badge each,** side by side. For example, Alt+Shift on a scale handle shows _center_ and _proportions_.
3. **Only what has an effect is shown.** A modifier that changes nothing at that place shows no badge.
4. **Before the button is pressed,** the pointer shows what a drag would do and the badge what a click would do, as the same key can change both. Over a scale or rotation handle, where a click does nothing, the badge is the drag's.
5. **While dragging,** the badges are those of the drag.
6. **Mapiah draws the hands, arrows and crosses also without modifiers,** the same on the three systems. Otherwise their style would jump when a key is pressed, and some would still be missing on Windows and macOS. Only the plain arrow without badges stays the system's.
7. **Scaling elements keeps the arrows of the handle while dragging,** as scaling images does. Today it changes to a closed hand.
8. **Panning by dragging shows the closed hand.** Today the pointer doesn't change.
9. **The wheel shows its pointer only while it turns,** and for a moment after. Shown on key press, it would hide what a click does, and appear with every Ctrl shortcut.
10. **The project tree doesn't change** (situation 15): Ctrl+click and Shift+click there are the usual ones of any list.
11. **No behavior changes.** Only the pointer does. If a key is pressed with the mouse still, the badge appears at once and the drawing follows at the next mouse move, as today.
12. **Without the package, system pointers and no badges:** in Mapiah Multiwindow, and until a pointer is ready. There, on Windows the four arrows replace both hands. On macOS the open hand replaces the diagonal arrows, and the closed hand while dragging. A second way to draw badges, only for Multiwindow, isn't worth its cost.

## Badges

| Badge | Drawing | Meaning |
| ----- | ------- | ------- |
| _add_ | plus sign | adds to the selection |
| _remove_ | minus sign | takes out of the selection |
| _area_ | filled area with an open line | selects the area, then its border lines |
| _scrap_ | stacked sheets | changes the active scrap |
| _axis_ | horizontal and vertical arrows, crossed | only horizontally or vertically |
| _no snap_ | crossed-out magnet | without snap |
| _center_ | circle with a central dot | from the center |
| _proportions_ | closed padlock | same proportions |
| _fine_ | slider | finer control |
| _angle_ | angle with an arc | in steps of the snap angle |
| _corner_ | pin | the opposite corner stays in place |
| _separate_ | broken link | the next control point only |
| _same distance_ | ruler | the mirrored control point keeps its distance |
| _l-size_ | arrow with end bars | also changes the l-size |
| _orientation_ | compass needle | also changes the orientation |
| _force_ | exclamation mark | also on types that don't support the option |

## Modifier + action × pointer
"—" in _Modifier_ is the action without modifiers. **Bold** marks what changes from today. Where a row has no badge, there is none. _Pointer today_ is the intended one, also where a system lacks it.

### Select tool, before pressing the button

| Where | Modifier | Click | Drag | Pointer today | New pointer |
| ----- | -------- | ----- | ---- | ------------- | ----------- |
| Empty place | — | deselects | selection window | arrow | arrow |
| Empty place, with a selection | Ctrl | nothing | window that adds | arrow | arrow **+ _add_** |
| Any place, with a selection | Alt | see _Another scrap_ | moves the selection | arrow; hand over a selected element | **open hand** |
| Another scrap | Alt | changes the active scrap | as above | arrow | **pointing hand, or open hand with a selection, + _scrap_** |
| Element not selected | — | selects it | with a selection, selects and moves it; without one, selection window | arrow | arrow |
| Element not selected, with a selection | Ctrl | adds it | window that adds | arrow | arrow **+ _add_** |
| Selected element | — | nothing, or rotate mode with transforms on | moves the selection | open hand | open hand |
| Selected element | Ctrl | takes it out | moves on one axis | open hand | open hand **+ _remove_** |
| Selected element | Shift | as without it | moves without snap | open hand | open hand **+ _no snap_** |
| Border line of an area | Shift | selects the area, then its border lines | as for any element | arrow or open hand | the same **+ _area_** |
| Border line of an area | Ctrl+Shift | the same, keeping the rest of the selection | as for any element | arrow or open hand | the same **+ _add_ + _area_** |

With nothing selected, Ctrl and Shift change a click only on the border line of an area (Shift).

### Dragging a selection window

| Modifier | What happens | Pointer today | New pointer |
| -------- | ------------ | ------------- | ----------- |
| — | replaces the selection | arrow; cross in line edit | the same |
| Ctrl, with a selection or in line edit | adds to it | the same | the same **+ _add_** |

### Moving elements, line points, control points, curves and images

| Modifier | What happens | Pointer today | New pointer |
| -------- | ------------ | ------------- | ----------- |
| — | moves with snap | closed hand | closed hand |
| Ctrl | on one axis | closed hand | closed hand **+ _axis_** |
| Shift | without snap | closed hand | closed hand **+ _no snap_** |
| Ctrl+Shift | both | closed hand | closed hand **+ _axis_ + _no snap_** |
| Alt | nothing more, once the move has started | closed hand | closed hand |

### Scale handles of elements and images
The same before pressing the button and while dragging.

| Modifier | What happens | Pointer today | New pointer |
| -------- | ------------ | ------------- | ----------- |
| — | scales from the opposite side | arrows of the handle; closed hand while dragging elements | arrows of the handle, **also while dragging** |
| Alt | from the center | the same | arrows **+ _center_** |
| Shift | same proportions | the same | arrows **+ _proportions_** |
| Ctrl | finer control | the same | arrows **+ _fine_** |
| Any combination | all of them | the same | arrows **+ one badge each** |

### Rotation handles of elements and images

| Modifier | What happens | Pointer today | New pointer |
| -------- | ------------ | ------------- | ----------- |
| — | rotates around the center or pivot | open hand; closed while dragging | the same |
| Ctrl | in steps of the snap angle | the same | the same **+ _angle_** |
| Shift | opposite corner in place | the same | the same **+ _corner_** |
| Ctrl+Shift | both | the same | the same **+ _angle_ + _corner_** |
| Alt | nothing | the same | the same |

Inside the box, a click goes back to scaling (pointing hand). The pivot of an image is dragged with the four arrows, or shows _forbidden_ when it can't move. No modifier changes either.

### Image in transform mode, before pressing the button

| Where | Modifier | What a drag does | Pointer today | New pointer |
| ----- | -------- | ---------------- | ------------- | ----------- |
| Over the image | — | moves it (a click goes to rotate mode) | open hand | open hand |
| Over the image | Ctrl, Shift | moves on one axis, without snap | open hand | open hand **+ _axis_, _no snap_** |
| Outside it | — | nothing | arrow | arrow |
| Outside it | Alt, also with Ctrl or Shift | moves it | arrow | **open hand**, + the badges of Ctrl and Shift |

### Line edit, before pressing the button

| Where | Modifier | Click | Drag | Pointer today | New pointer |
| ----- | -------- | ----- | ---- | ------------- | ----------- |
| Line or control point | — | selects it | moves it | cross | cross |
| Selected line or control point | Ctrl | takes it out | moves on one axis | cross | cross **+ _remove_** |
| Selected line or control point | Shift | as without it | moves without snap | cross | cross **+ _no snap_** |
| Line or control point not selected | Ctrl | adds it | window that adds | cross | cross **+ _add_** |
| Line or control point not selected | Shift | as without it | selects it and moves it without snap | cross | cross **+ _no snap_** |
| Line segment | — | selects its two points | bends a curve; window on a straight one | cross | cross |
| Line segment | Ctrl | adds its points or takes them out | bends a curve on one axis; window that adds on a straight one | cross | cross **+ _add_ or _remove_** |
| Line segment | Shift | as without it | bends a curve without snap; window on a straight one | cross | cross **+ _no snap_** on a curve |
| Not over a point, with points selected | Alt | see _Another scrap_ | moves the selected points | cross | **open hand** |
| Another scrap | Alt | changes the active scrap | as above | cross | cross or open hand **+ _scrap_** |

### L-size and orientation compass of a line point

| Modifier | What a drag changes | Pointer today | New pointer |
| -------- | ------------------- | ------------- | ----------- |
| — | the option being edited, and the other one if already set | cross | cross |
| Alt, with the l-size not set | also the l-size | cross | cross **+ _l-size_** |
| Ctrl, with the orientation not set | also the orientation | cross | cross **+ _orientation_** |

### Drawing

| Action | Modifier | What happens | Pointer today | New pointer |
| ------ | -------- | ------------ | ------------- | ----------- |
| Click a new line point | — | adds it, with snap | cross | cross |
| Click a new line point, after the first | Shift | at a multiple of the snap angle | cross | cross **+ _angle_** |
| Drag its control point | — | curves the line segment | closed hand | closed hand |
| Drag its control point | Shift | at a multiple of the snap angle | closed hand | closed hand **+ _angle_** |
| The same, _xTherion cubic smooth_ | Ctrl | mirrored one at the same distance | closed hand | closed hand **+ _same distance_** |
| The same, _xTherion cubic smooth_ | Alt, after starting to drag | next control point separately | closed hand | closed hand **+ _separate_** |
| Freehand line | any | draws | cross; closed hand while drawing | the same |
| Click to add a point | — | adds it | cross | **cross with a dot**, the one of the trial |
| Click to add an area or its lines | — | adds the clicked line | arrow | arrow |
| Click in another scrap, adding a point, an area or its lines | Alt | changes the active scrap | cross or arrow | **pointing hand + _scrap_** |

Alt wins over Ctrl in _xTherion cubic smooth_: only its badge is shown.

### Panning and zooming

| Action | Modifier | What happens | Pointer today | New pointer |
| ------ | -------- | ------------ | ------------- | ----------- |
| Drag with the button that pans | any | pans | unchanged | **closed hand** |
| Wheel | —, or Ctrl+Shift | zooms | unchanged | unchanged |
| Wheel | Shift | pans horizontally | unchanged | **horizontal arrows**, while it turns |
| Wheel | Ctrl | pans vertically | unchanged | **vertical arrows**, while it turns |
| Drag a zoom window | — | zooms to it | cross | cross |
| Two fingers on a trackpad | any | pans or zooms | unchanged | unchanged |

### Outside the drawing

| Action | Modifier | What happens | Pointer today | New pointer |
| ------ | -------- | ------------ | ------------- | ----------- |
| Click or drag in the azimuth compass | — | any angle | arrow | arrow |
| Click or drag in the azimuth compass | Ctrl | fixed angle steps | arrow | arrow **+ _angle_** |
| Click an option value | — | sets it where supported | unchanged | unchanged |
| Click an option value | Ctrl | sets it also where not supported | unchanged | the same **+ _force_** |
| Click a row of the project tree | any | opens or selects | unchanged | unchanged (decision 10) |

## How it works
- **One description of the pointer.** `MPPointerLook`: an `MPPointerShape` (hand, arrows, cross…) and a list of `MPPointerBadge`, in a fixed order. Each state returns it from `pointerLook(MPPointerModifiers modifiers)`, which replaces the bodies of today's `setCursor()`. `setCursor()` stays as the only place that applies it. The states stop calling `setCanvasCursor` directly.
- **From the look to the pointer.** `MPCustomMouseCursorAux` of the trial grows from one pointer to any look: the id is made of the shape and the badges, one painter draws both, and each shape has its click point and its system fallback. It stays the only file that uses the package, so it can be replaced.
- **Created in time.** When a state starts, it asks for the pointers of its possible looks, so they are ready before a key is pressed. All of them at startup would be wasted work.
- **No rotation from the package.** Each direction of the arrows is a shape of its own. Asking the package for an angle makes it create the whole circle, 90 pointers.
- **Reacting to the keys.** `MPListenerWidget` adds a handler to `HardwareKeyboard.instance`, which always returns `false`. Its `Focus` isn't enough: it gets no keys while the focus is in an option window or the project tree. The handler calls `setCursor()` on a modifier press or release when the pointer is over the canvas or a button is down.
- **Lost key releases,** such as after Alt+Tab: the look is also worked out at each mouse move, on entering the canvas and when the app becomes active again.
- **Where the pointer is.** Pressing a key with the mouse still needs to know what is under it. `mousePosition` isn't updated while dragging, and the station tooltip and handles depend on that. The controller gets a separate `pointerPosition`, set on hover, move and enter, and cleared on exit.
- **What is under the pointer.** `_getSelectableElementsClicked` can't be used while hovering: it advances the cycle of Ctrl+click on area borders. A new function without side effects gives the elements under a position, and `isOverSelectedElement` uses it too. It runs only while a modifier that needs it is held.
- **Same rules as the action.** Where a state decides by modifier, such as `isSelectionToggleClick`, the pointer uses the same function, so the two can't drift apart. `onAltClickSelectScrap` gets its search for the scrap split out for this.

## Steps (one commit each, tests first, each with its EN/PT texts, help and changelog entry)
0. **Before starting:** version 2.0.0 is released, the manual tests of the trial pass on the three systems and its branch is merged. If one system fails, it uses the fallback of decision 12, and the plan goes on for the others.
1. **Fallbacks:** `MPMouseCursorAux` gets the hands and the diagonal arrows with the replacements of decision 12, and every use of them goes through it. Extends `t4173`. It doesn't need the package, so it can be done before the trial is accepted, once 2.0.0 is released: it already fixes the arrow shown on Windows.
2. **Base:** `MPPointerModifiers`, `MPPointerShape`, `MPPointerLook`, `pointerLook()` in every state with today's pointers, `pointerPosition` and the keyboard handler. Nothing changes for the user yet.
3. **Drawings:** the shapes and the badges, and `MPCustomMouseCursorAux` for any look. The shapes without badges are already shown. They must be readable on light and dark canvases and at 100% to 200% scale. The user checks a sheet with all of them before going on.
4. **Scaling and rotating** elements and images, with decision 7. The first badges users see, and the example of the request.
5. **Moving** elements, points, control points, curves and images, with Alt from anywhere. The separate fix of Shift+drag on a selected element, which had to come before it, is done.
6. **Clicks and selection windows** of the Select tool: the function without side effects, areas and scraps.
7. **Line edit,** with the l-size and orientation compass.
8. **Drawing** lines, and Alt+click while adding elements.
9. **Panning:** closed hand while dragging, and the arrows of the wheel.
10. **Option windows:** the azimuth compass and the option values. In windows of their own, which only Multiwindow has, there are no badges (decision 12).
11. **Review:** a help section _What the mouse pointer shows_, with the table of badges, linked from _Drag modifiers_ and the shortcuts page; the remaining texts; the _New features_ entry; saying that Multiwindow doesn't show the badges; and new items in the manual tests of the three systems.

### Tests
- For each table above, one test goes through its rows: it sets the state, the position and the keys (`MPInteractionAux.debugPressedKeysOverride`), and checks the shape and badges.
- As in `t4240` of the trial, the package's channel is replaced in the tests. They check that each look creates one pointer, with its click point in the right place at several scales, and that the fallback is shown without the package.
- Widget tests press and release real keys with the mouse still, before and during a drag, and with the focus in an option window.
- One test checks that hovering with Ctrl doesn't advance the cycle of the area borders.
- `t4225` and `t4226` still pass, changed to check the shapes.
- New files start at `t4230`: other branches already use numbers up to `t4229`, and `t4240`. Check again before creating them.

### Risks
- **Linux desktops that take Alt+drag** to move windows: the pointer will announce a drag that Mapiah never gets. The help already explains how to change that key.
- **Speed in big drawings:** with Ctrl or Shift held, each mouse move looks for the element under the pointer. Measure it with a big file in step 6, following _Timing Tests_ in `AGENTS.md`.
- **The package is young:** first published in June 2026, by a single author. It is MIT and small, so Mapiah can keep a copy of the part it needs if it is abandoned. On Linux, the trial already has to relax a compiler warning for it.
- **Size of the drawing:** the package adds space around it, so a 32 pixel pointer is 46 wide, and one with two badges is larger. Check in step 3 that the three systems accept it, at 200% too.
- **The system's pointer settings are lost** in the drawn pointers: users who chose a larger pointer or another theme get Mapiah's size and style. If someone needs it, add a size setting later.

## Found while checking the code
Read in the code, not tried in the app. Both are apart from this plan.
- **Shift+drag on a selected element or line point didn't move it:** it drew a selection window. The help says _Shift+drag_ moves without snap, but this only worked if Shift was pressed after the drag started. It is fixed for a selected element, with `t4244`, and for a selected line point or control point and for a Bézier curve in line edit, with `t4245`.
- **A selection window that crosses a selected element** seems to turn into a move: `onPrimaryButtonDragUpdate` checks what is under the pointer at each mouse move, not where the drag started.
