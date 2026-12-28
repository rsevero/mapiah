<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Show with the mouse pointer what can be selected

**Status:** implemented on 2026-12-28 and tried by hand by the user on Linux. The user approved the plan and added the points in line edit as a later step (decision 5). The try by hand led to the work in _The CPU use of moving the mouse_. The measurements are in _Results_ and in that section.

**Goal:** with the _Select_ tool, the mouse pointer has one look over something a click selects and another over nothing. Users then see where to click, for example, to select a point.

**Can it be done without making Mapiah slow?** Yes, as far as the code shows: a pointer move needs a quick search among the elements of the active scrap, and no redraw of the drawing. Two things that already exist must be improved first (see _Speed_). The measurements confirmed it (see _Results_).

## Today
- **Nothing selected** (`MPTH2FileEditStateSelectEmptySelection`): always the arrow.
- **Something selected** (`MPTH2FileEditStateSelectNonEmptySelection`): arrows over the scale handles, an open hand over a selected element (`isOverSelectedElement`), and the arrow anywhere else, also over an element that isn't selected.
- `performSetMousePosition` already calls `setCursor()` of the state at each mouse move, so the place for the change exists.

## Decisions
1. **The new look is the pointing hand** (`SystemMouseCursors.click`). Linux, Windows and macOS all have it, so no package or drawn pointer is needed.
2. **What the pointer shows,** the first that applies:

   | Under the pointer | Pointer |
   | ----------------- | ------- |
   | A scale handle | its arrows, as today |
   | A selected element | open hand, as today: it can be dragged |
   | An element not selected | **pointing hand** |
   | Nothing | arrow |

3. **The same rule as the click.** The pointer uses the same `contains()` as the click, with the same _Selection tolerance_ setting. The hand therefore appears exactly where a click selects: also a few pixels away from a point, only on the border lines of an area and not inside it, and never on hidden elements or other scraps.
4. **Windows has no open hand:** Flutter shows the arrow there instead (checked in the engine's source). A selected element would then look like an empty place, next to the new hand of the others. On Windows, the four arrows (`SystemMouseCursors.move`) replace the open hand over a selected element.
5. **First the _Select_ tool, then line edit** (asked by the user), in a step of its own. In line edit, the pointing hand appears over the line points and control points a click selects, and the cross stays anywhere else, also over the line segments. It searches only one line, so its cost is much smaller.
6. **No highlight of the element under the pointer.** It would need a redraw at each change, and the pointer is enough for this goal.
7. **No new setting.**

## Speed
### What a mouse move would cost
`_getSelectableElementsClicked`, which the click uses, isn't suitable for each mouse move:
- it looks at every element without stopping at the first one found;
- each line segment is checked twice: inside its `MPSelectableLine`, and as an item of its own in `_mpSelectableElements`;
- it has side effects: it advances the Ctrl+click cycle of area borders.

The new search, `isOverSelectableElement(Offset screenCoordinates)`, has none of these problems:
- **It checks only points and lines,** skipping the separate line segments.
- **Rectangles first.** Each point or line is discarded by comparing the pointer with its bounding box, which is cached. Only the few lines whose box contains the pointer are checked in detail.
- **It stops at the first element found.** The number of elements under the pointer doesn't matter.
- **It tries the last element found first.** While the pointer moves along the same line, there is usually a single check.

The worst case is an empty place: one rectangle comparison for each point and line of the active scrap, and some detailed checks inside the boxes of large lines.

### What must be improved first
- **Changing the pointer rebuilds the widgets of the canvas.** In `TH2FileWidget`, the `Observer` that reads `canvasCursor` also creates everything inside the `MouseRegion`. The pointer will now change much more often, so the `Observer` gets that content already made, and only the `MouseRegion` is rebuilt. When the pointer stays the same, MobX notifies nobody.
- **Bézier curves are calculated again in each check.** `isPointNearBezierCurve` calculates all the points of the curve every time. `MPSelectableBezierCurveLineSegment` will keep them until the zoom or the curve changes.
- **`contains()` of a line isn't free of side effects:** it fills `_selectedElements`, which nothing outside the class reads, and so never stops at the first line segment. Remove that list if the tests confirm it has no use, and stop at the first one.
- **Zooming didn't reach the line segments inside a line** (found in step 1): they kept the tolerance of the first zoom they were checked at, also for clicks. The same happened with the points of the edited line. Now all of them follow the zoom and the _Selection tolerance_ setting.
- **Panning discards the cached boxes,** although only the zoom changes them. Keep them when the scale is the same.

### Only if the measurements ask for it
In this order: search at most once per frame, with the last position; then a grid that divides the scrap into cells, so only the elements near the pointer are checked. The grid must be updated with each edit, so it isn't worth it without need.

**Limits to accept the result,** in a release build, for one mouse move over an empty place:
- a real large drawing, such as `test/auxiliary/unused/FrozenDeep.th2` (130 lines and 61 points): under 0.1 ms;
- a generated scrap with 5,000 points and 5,000 lines: under 1 ms, of the 16.7 ms of a frame at 60 Hz;
- the first move after a zoom, which calculates the boxes again: under 5 ms in the generated scrap.

### Results
Measured on 2026-12-28 on Linux, in a release build, on a computer 99% idle before and after. Ranges of the medians of three runs of `benchmark/select_tool_hover_benchmark.dart`, over one place of each drawing that is empty at both zooms measured:

| Drawing | One move | First move after a zoom |
| ------- | -------- | ----------------------- |
| `FrozenDeep.th2`, 130 lines and 61 points | 0.006 to 0.007 ms | 0.012 to 0.018 ms |
| A real drawing of the user, 9,362 lines and 1,080 points in one scrap | 0.23 to 0.24 ms | 1.1 to 1.2 ms, once per run up to 6.6 ms |
| Generated, 5,000 lines and 5,000 points | 0.18 ms | 1.8 to 1.9 ms |

- **All are inside the limits,** taking the real drawing by its size, as the generated one. Its 0.23 ms are above the 0.1 ms set for drawings like `FrozenDeep.th2`, but only 1.4% of a frame at 60 Hz.
- **The points and lines are in a map of their own,** `_mpSelectablePointsAndLines`. Before, the search also went through all the line segments to skip them, and took about 0.62 ms in the real drawing and 0.55 ms in the generated one.
- **The grid and the limit of one search per frame aren't needed.**

### The CPU use of moving the mouse

In the try by hand, moving the mouse without stopping kept a core at 100%, also in a drawing of about 2,000 lines of text. The search wasn't the cause: each move made a frame, and on each frame Flutter draws every layer of the window again, about 52 ms for the main canvas. A `RepaintBoundary` only saves painting in Dart: Impeller doesn't keep its result as an image.

* The base layers are drawn from tiles, in drawings of nearly any size, once they stay the same for `mpCanvasTilesIdleDelay`, and not only after a pan of a very big drawing.
* The loupe draws the base layers from tiles of its own, made at its magnification and only around the pointer, up to `mpLoupeTilesMaxCount` (24 MB).
* The files in tabs that aren't active release their recordings and tiles.
* The station tooltip and the transform handles only ask for a frame when what they show changes.
* Changing the pointer makes no frame. `MouseRegion` asks for one whenever its cursor changes, only to notice it, so the canvas always gives it the same `MPCanvasMouseCursor`, which tells the system about each change. Made after the measurements below, which don't include it.
* The loupe does need a frame at each move, and a frame always draws the whole window: Flutter's engine can redraw only the part that changed, but only where the platform's code gives it `populate_existing_damage`, which the ones for Linux, Windows and macOS don't.

Median of 6 measures of `benchmark/pointer_move_benchmark.dart`, release build:

| | Loupe on | Graphics memory, loupe on | Loupe off |
| --- | --- | --- | --- |
| Before | 105% of a core, 17 frames/s | not measured | 104%, 18 frames/s |
| Tiles on the canvas | 41%, 51 frames/s | 393 MB | 4%, 7 frames/s |
| Tiles also in the loupe | 20%, 51 frames/s | 505 MB | 4%, 7 frames/s |

The loupe's tiles take about 110 MB of graphics memory while the mouse moves, not only their 24 MB, and it is released when the loupe is hidden. Why isn't known. What was tried:

* 96 tiles instead of 24: 19% of a core and 585 MB, so it isn't worth it.
* Making the loupe's tiles one at a time instead of in blocks: the same CPU, and 517 MB.

#### On an integrated GPU, and with no GPU

Measured on 2026-12-28 on another computer, a laptop with an AMD Ryzen 9 6900HS (16 logical processors) running on battery, with a real drawing of about 12,000 lines of text. Before is `d325fd5c`, and after is `b1af03eb`, with the tiles on the canvas and in the loupe. Each value is the median of 6 measures of the same benchmark, release build, with the lowest and highest CPU use in parentheses. 100% is one core.

| | Loupe on | Loupe off |
| --- | --- | --- |
| Integrated AMD Radeon 680M, before | 160% (158 to 160), 29 frames/s | 157% (157 to 158), 31 frames/s |
| Integrated AMD Radeon 680M, after | 46% (45 to 47), 51 frames/s | 15% (15 to 16), 7 frames/s |
| No GPU, before | 652% (622 to 712), 3 frames/s | 754% (640 to 828), 3 frames/s |
| No GPU, after | 1246% (1238 to 1253), 17 frames/s | 388% (379 to 406), 4 frames/s |

* With the loupe off, few frames per second are expected after the change: a frame is only made when something shown changes.
* With no GPU (`LIBGL_ALWAYS_SOFTWARE=1`), the CPU does all the drawing. With the loupe on it uses more CPU than before because it draws almost 6 times as many frames, each at about a third of the cost.

#### With bigger drawings

Measured on 2026-12-28 at `edd994ea`, which changes the pointer without a frame, on a computer with an NVIDIA GeForce RTX 3060, 98% to 100% idle before and after. Two real drawings, of 11,981 and 75,793 lines of text. Each value is the median of 3 measures of the same benchmark, release build. There is no measure of before on this computer.

| | Loupe on | Loupe off |
| --- | --- | --- |
| 11,981 lines, GPU | 19%, 51 frames/s | 4%, 4 frames/s |
| 75,793 lines, GPU | 39%, 50 frames/s | 12%, 15 frames/s |
| 11,981 lines, no GPU | 1301%, 20 frames/s | 203%, 4 frames/s |
| 75,793 lines, no GPU | 1159%, 17 frames/s | 516%, 9 frames/s |

## When the mouse is still
What is under the pointer can change without a mouse move. `setCursor()` is also called:
- after zooming or panning, with the wheel or the keyboard;
- after undo, redo, deleting, pasting, and hiding or showing elements;
- after a click or a selection window ends, with the position where the button was released.

To avoid repeated searches, these calls are joined into a single one after the frame. They do nothing when the pointer isn't over the canvas.

**While dragging a selection window** the pointer is the arrow, even if the drag started over an element.

## Steps (one commit each, tests first)
1. **Measure and prepare:** a benchmark of the search with the two drawings above, run as _Timing Tests_ in `AGENTS.md` says, and the four improvements of _What must be improved first_. Nothing changes for the user.
2. **The search:** `isOverSelectableElement` in `TH2FileEditSelectionController`, with its tests. Measure it, and add one of the optional improvements only if a limit isn't met.
3. **The pointer:** `setCursor()` of the two states of the _Select_ tool, the replacement for Windows in `MPMouseCursorAux`, and the arrow while dragging a selection window. It includes the help (_Selecting elements_ and _Move with the mouse_, EN and PT) and the _New features_ entry in `changelog/CHANGELOG-2.0.0.md`.
4. **With the mouse still:** the calls of the section above.
5. **Line edit:** the pointing hand over line points and control points, with its help and changelog entry.
6. **Review:** missing texts, and a try by hand on a large drawing.

## Tests
New files take the number after the highest one in `test/` when they are committed.
- **Pointer:** the hand over a point, a line and a border line of an area; the arrow inside an area, over nothing, over a hidden element and over another scrap. With and without a selection, and with the pointer of each system over a selected element.
- **The same as the click:** at a grid of positions over a drawing with points, straight lines, Bézier curves and areas, the pointer is a hand exactly where `getSelectableElementsClickedWithoutDialog` finds something. Repeated at several zooms and after editing, moving and undoing.
- **No side effects:** moving the mouse with Ctrl held doesn't advance the cycle of the area borders, nor change `clickedElements`.
- **Speed, without a clock:** a pointer change doesn't rebuild the layers of the canvas, and mouse moves that keep the same pointer notify nobody.
- **Mouse still:** the pointer changes after a zoom, an undo and hiding the element under it.
- `t4225` has a test, _with nothing selected, the pointer does not change_, which expects the opposite of this plan. It is changed, together with its checks that expect the arrow over elements that aren't selected.

## Risks
- **Crowded drawings:** where elements are very close, the hand shows almost everywhere. It says that a click selects something, but not which element. If this isn't enough, highlighting the element (decision 6) is the next step.
- **Alt+click** changes the active scrap instead of selecting. The pointer ignores this and shows the same as without Alt.
