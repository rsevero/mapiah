<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Select and deselect without drawing the whole drawing again

**Status:** approved by the user on 2026-12-28. Steps 1 to 4 are done: see _Results_.

**Goal:** selecting or deselecting an element only draws again what is around it, on the canvas and in the loupe, so Mapiah responds faster on slow computers and on those with no GPU.

**Builds on:** the tiles of _The CPU use of moving the mouse_, in `2026-12-28-select-tool-hover-pointer.md`.

## Today
`MPBaseLayersWidget` draws the _base layers_: the images, the inactive scraps and the elements of the active scrap that aren't selected. The selected ones are in a layer of their own above them, `MPSelectedElementsWidget`. So a selection change always changes the base layers: an element leaves them, or comes back.

On each change of the selection:
1. `redrawTriggerSelectedElementsListChanged` makes the widget build again the painters of all the elements.
2. The new `THElementsPainter` starts with nothing: `shouldRepaint` releases the recording and the tiles of the old one.
3. It records all the painters again, around the whole visible area.
4. Until the drawing stays the same for `mpCanvasTilesIdleDelay` (250 ms), each frame draws the recording directly. In a drawing of 2,000 lines of text, that took about 52 ms for each frame.
5. Then the tiles of the whole screen are made again, and later those around it.

**The loupe does it all a second time.** It has its own `MPBaseLayersWidget`, so it builds the same painters and records the whole visible area, although it only shows a small part of it. Only its tiles need to be different, because of the magnification.

## Decisions to approve
1. **Selection changes are handled apart from any other change.** When only the selection changed, the painters of every element that stays in the base layers are kept. Only those of the elements that came back are built. What changed is known from the elements in the base layers before and after, not from comparing painters.
2. **Painters aren't compared by value.** They have no `==`, so today's comparison in `shouldRepaint` never finds two built lists equal, unless both are empty. Their `shouldRepaint` doesn't help either: it compares paints that may be new objects with the same look, and leaves out some fields, such as the direction ticks of a line.
3. **Only the tiles around the elements that left or came back are made again.** The others are kept.
4. **The area of an element is its points plus `mpCanvasCullingElementMarginOnScreen`** (256 logical pixels). The recordings already rely on this margin to leave out what is off the screen, so this adds no new assumption about how far a symbol, a label or a decoration reaches. At a device pixel ratio of 1, a small element then touches from 4 to 9 tiles of the canvas. A smaller margin, by type of element, is only worth it if the measurements ask for it.
5. **The tiles to make come from a small recording,** of only what reaches them: `paintWithin` already leaves out the rest. The whole recording is made again only when something needs it, such as a zoom or a pan beyond the tiles kept.
6. **The canvas and the loupe share the painters,** which are built once for each change. They also share the recording, when it covers what the loupe needs. Each one keeps its own tiles.
7. **Everything else stays as today.** An edit, an undo, a zoom, a setting or an image draws all again. (Later, a zoom first shows the images it has: see _The zoom_.) Edits could use the same tiles later, but it is harder to know what they change: not in this plan.
8. **No setting,** and nothing changes in what users see.

## Steps (one commit each, tests first)
1. **Measure** with `benchmark/selection_change_benchmark.dart`, run as _Timing Tests_ in `AGENTS.md` says: in a drawing of about 12,000 lines of text and in one of about 76,000, with a GPU and with no GPU, as the benchmark says. The results go in _Results_, and decide if the following steps are worth it and in which order.
2. **Share the painters** between the canvas and the loupe, and the recording if its cost shows in the measurements. It helps every change, not only those of the selection.
3. **Keep the painters** of the elements that stay, in changes of the selection only.
4. **Keep the tiles** that the change doesn't touch, and make the others from a small recording.
5. **Measure again,** and write the changelog entry with the results. Check this plan against the code.

## Tests
New files take the number after the highest one in `test/` when they are committed.
- **The same pixels:** after selecting and deselecting, the image of the canvas is identical to one drawn from nothing. With points, lines, areas, labels, thick lines and lines with decorations, on the edge between tiles, at several zooms and device pixel ratios, and in the loupe.
- **Only what is needed:** a selection change keeps the tiles far from the element, and builds no painters of the elements that stay.
- **Areas:** selecting an area, or one of its border lines, also takes out and brings back what depends on it.
- **After a change of the element:** select, move, and deselect; the same with an undo while selected, and with a change of its options.
- **Two changes at once:** a selection change in the same frame as an edit, a zoom, a pan or a change of the active scrap draws all again.
- **Memory:** the tiles and recordings replaced are released, and those of the tabs that aren't active too.
- `t4075`, `t4106`, `t4149`, `t4150`, `t4255` and `t4256` also check these painters.

## Risks
- **Traces of an element** stay on the screen if it reaches beyond the margin of decision 4. The same element would today be cut when its points are off the screen, so the fix would be the same.
- **Something that is updated today only because all is drawn again** when the selection changes. The tests of the same pixels look for it, and the triggers must be reviewed in step 3.
- **The IDE bridge halos** (`--ide_bridge`) follow the selected elements: with halos shown, all is drawn again, as today.
- **Small drawings** (recordings under 16 KB) have no tiles. They only gain from sharing the painters.

## Results
Measured on 2026-12-28 on Linux, release build, NVIDIA GeForce RTX 3060, with the computer 98% to 100% idle before and after each run. Two real drawings of the user: one of 11,981 lines of text, with 1,099 elements in the scrap, and one of 75,793, with 16,628. Each value is the median of 3 runs, each one the median of 20 changes.

| Drawing | Loupe | Change shown after | Build of that frame | Raster of that frame | CPU per change |
| --- | --- | --- | --- | --- | --- |
| 11,981 lines | on | 116 ms | 34 ms | 71 ms | 599 ms |
| 11,981 lines | off | 84 ms | 20 ms | 54 ms | 515 ms |
| 75,793 lines | on | 687 ms | 292 ms | 373 ms | 3,158 ms |
| 75,793 lines | off | 556 ms | 147 ms | 332 ms | 2,967 ms |

These are the changes one second apart. With changes 150 ms apart, they are shown after 156 and 117 ms in the first drawing, and after 962 and 629 ms in the second, as they wait for the frames before.

* **Drawing the recording takes the most:** 64% of the time with the loupe off in the first drawing, and 60% in the second. Step 4 is the one that avoids it.
* **The loupe adds** 32 ms in the first drawing and 131 ms in the second. In the second, the build takes twice as long with it, as it does the same work again: step 2.

### With no GPU
The same drawings and computer, with Mesa's software drawing instead of the GPU:

| Drawing | Loupe | Change shown after | Build of that frame | Raster of that frame | CPU per change |
| --- | --- | --- | --- | --- | --- |
| 11,981 lines | on | 386 ms | 46 ms | 242 ms | 7,184 ms |
| 11,981 lines | off | 241 ms | 23 ms | 196 ms | 6,638 ms |
| 75,793 lines | on | 2,329 ms | 363 ms | 1,137 ms | 6,283 ms |
| 75,793 lines | off | 2,210 ms | 195 ms | 1,063 ms | 5,603 ms |

In the second drawing, one second isn't enough to show a change, so each one also waits for the one before. Some changes had no frame of their own.

### The slowest frames: the project tree
Some frames took up to 0.3 s in the first drawing and 4.2 s in the second, with the GPU. A profile of the second drawing shows that they are not of the canvas:
* Selecting an element scrolls the project tree to its row, with `jumpTo` (`_revealRequestedRows`, in `th_project_tree_widget.dart`).
* The `ListView.builder` of the tree doesn't know the height of its rows, so Flutter builds and lays out every row between the old place and the new one, and then removes them.
* Removing them is the slowest part: each row stops listening to notifiers shared by all of them, which search their whole list of listeners each time. In a run of 20 changes, it took about 12 of the 23 s of CPU of the main thread.

Fixed apart from this plan: the tree is now made of lists of rows of the same height (`projectTreeRowRuns`), so Flutter goes straight to the new place. `itemExtentBuilder` would also avoid building the rows, but it adds up the heights of all the rows before each visible one at each scroll. The tree also counts in the CPU per change of the tables above, which are from before this fix.

### After the fix of the project tree
Measured on 2026-12-28 at `2ba5e927`, on the same computer, as above:

| Drawing | Loupe | Shown after, GPU | Build, GPU | Raster, GPU | CPU per change, GPU | Shown after, no GPU |
| --- | --- | --- | --- | --- | --- | --- |
| 11,981 lines | on | 115 ms | 32 ms | 72 ms | 590 ms | 471 ms |
| 11,981 lines | off | 87 ms | 20 ms | 55 ms | 498 ms | 244 ms |
| 75,793 lines | on | 957 ms | 312 ms | 361 ms | 1,474 ms | 2,940 ms |
| 75,793 lines | off | 792 ms | 159 ms | 323 ms | 1,278 ms | 2,649 ms |

* The frames of 4 s are gone: with the GPU, the slowest one of all the runs took 1.0 s.
* In the second drawing, the changes are shown later than before the fix, although building and drawing their frames takes the same. The time before the frame starts is what grew. The likely reason, not verified, is that the freezes delayed the next change, and so gave the earlier drawing time to end.

### Step 2
The painters and the recording are shared: `MPBaseLayersRecordingAux` gives the canvas and the loupe the same `MPCanvasRecording`. Both were shared at once, as a profile showed that recording takes nearly as long as building the painters (570 and 735 ms of a run). Not measured yet.

The `Observer` of each widget must also read the redraw triggers by itself. With only the shared `Computed` to watch, MobX computed it at the first change, to know if it was different, and again in the frame if there were more changes. Fixed in step 3.

### Step 3
`MPBaseLayersRecordingAux` keeps the painters (`MPKeptBaseLayersPainters`) of the images, the inactive scraps and each element of the active scrap in the base layers. All are built again when:
* any redraw trigger other than the one of the selection changes, or the active scrap does;
* anything else observable that they read changes;
* a command was executed since they were built, seen at the next change of the selection. A command alone doesn't build them: moving a selected element changes nothing in the base layers, so it must not cost anything. So the first change of the selection after each edit costs the same as before.

The settings aren't observable: whatever changes one that the drawing uses must ask for a redraw, as it already does.

The border lines of a selected area stay in the base layers but change with it, so they are never kept while it is selected. The IDE bridge halos are built apart from the kept painters, so they don't need all to be built again, unlike what _Risks_ says. Not measured yet.

### Step 4
A recording says what it draws differently from the one before it (`MPCanvasRecordingChange`), when only kept painters are in both. `THElementsPainter` then takes the tiles of the painter it replaces that are away from the changes. It makes the others from what reaches them, each group of tiles side by side on its own, without recording the whole drawing. That is recorded again only for a zoom or for a pan beyond the tiles kept.

* **The margin of decision 4 wasn't enough.** Off the screen it hardly mattered, but here an element that reaches farther would be cut or leave traces. A label reaches as far as its text, and a handrail as far as a real distance. So each painter gives its own area (`MPElementPainter.cullBounds`), to which the margin is added: labels lay out their text, and the others use the size of the symbol unit. `t4261` draws every type of point, line and area in every symbol set, and labels of many lengths, sizes and alignments, to check that nothing is drawn outside it. A new symbol that reaches farther fails there.
* **The images aren't identical to the pixel:** the edges are smoothed slightly differently in tiles made in blocks of another size, as already happened with pans. With the same block, recording a part gives exactly the same pixels. `t4262` allows only that difference.
* With IDE bridge halos shown, all is drawn again, as their painter doesn't give its area.

Not measured yet.

### After a move
Decision 7 left all the edits out, but every command asked to draw all again, also the ones that only moved what is selected: `updateControllersAfterElementEditFinal` bumped `redrawTriggerNonSelectedElements`. So releasing the mouse after a drag cost as much as a selection change did before this plan, and what _Step 3_ says of a move wasn't true.

`TH2FileEditController.execute` now recognizes the commands that only move points, lines and areas (`MPCommandChangedElementsAux.movedPointAndLineMPIDs`), also when they scale or rotate them, and calls `MPBaseLayersRecordingAux.updateAfterMove` instead:
* When what moved is selected, the base layers stay the same, and the next change of the selection still keeps the painters of the others.
* The border lines of a selected area are in the base layers: only what is around them is drawn again.
* All is drawn again when an element of an inactive scrap moves, or when the move changes the margin of the backgrounds of the inactive scraps, which depends on the size of the whole drawing.

Undo, redo and the other edits still draw all again. Not measured yet.

### The sketch apart
Measured on 2026-12-28 at `58ddb1ac`, on a Windows virtual machine with no 3D acceleration, with `benchmark/selection_window_benchmark.dart` and a drawing of 9,362 lines, 1,080 points and an XVI sketch, on a canvas of 1018 by 491 pixels. Medians of 3, until the change is shown:

| Change | Loupe off | Loupe off, images hidden | Loupe on |
| --- | --- | --- | --- |
| 1,124 elements selected | 2,184 ms | 691 ms | 3,568 ms |
| 1,295 others in their place | 2,176 ms | 689 ms | 3,455 ms |
| Selection cleared | 2,099 ms | 614 ms | 3,425 ms |

* Finding, copying and selecting the elements takes less than 25 ms of it. Most of the time, 1.9 s with the loupe off, passes between the build of the frame and its raster: probably the raster thread making the tiles, which isn't counted in the raster time of the frame.
* About 1.5 s are of the sketch, which a selection never changes, but was in the same tiles as the elements.

So the images and the inactive scraps now have a recording and tiles of their own (`MPBaseLayersRecordingAux.imagesAndInactiveScrapsRecording`), under those of the active scrap. `MPBaseLayersWidget` keeps their painter while their recording is the same. The cost is a second image to draw in each frame, only in drawings with images or inactive scraps.

Measured again on the same day and computer, two runs of each version, alternated, each with 3 repetitions. The two medians of each version, until the change is shown:

| Change | Loupe | Before | After |
| --- | --- | --- | --- |
| 1,124 elements selected | off | 2,200 and 2,317 ms | 697 and 700 ms |
| 1,295 others in their place | off | 2,216 and 2,344 ms | 693 and 706 ms |
| Selection cleared | off | 2,123 and 2,252 ms | 600 and 619 ms |
| 1,124 elements selected | on | 3,529 and 3,490 ms | 1,035 and 1,029 ms |
| 1,295 others in their place | on | 3,491 and 3,519 ms | 1,051 and 1,046 ms |
| Selection cleared | on | 3,470 and 3,476 ms | 1,013 and 1,024 ms |

* With the loupe off, it now takes the same as with the images hidden.
* The frames after the first one take longer when selecting from nothing with the loupe off: 1.1 s together instead of 0.6 s, as with the images hidden. The change is already shown by then, and all of it still ends about 1 s earlier.
* The second image costs little: the raster of a frame of a pan takes 11 ms with the loupe off, as before, and 14 to 15 ms instead of 12 with it on. That of a move of the loupe takes 12 to 13 ms instead of 11.
* The first change with the loupe on takes much longer than the others: 5.7 s, and 8.2 s before. The benchmark also showed the images again just before it, so it was still waiting for all of the drawing, and not only for the loupe.

### The loupe
Measured on 2026-12-28 and 2026-12-29, on the same computer and drawing, with `benchmark/selection_window_benchmark.dart` and its `loupe` argument. Two runs of each version, alternated, each with 3 repetitions. The two medians of each:

| Change | Loupe | Before | After |
| --- | --- | --- | --- |
| Loupe turned on, first shown | on | 330 and 307 ms | 463 and 461 ms |
| Loupe turned on, last frame | on | 2,040 and 2,017 ms | 479 and 485 ms |
| Zoom, first shown | on | 2,323 and 2,366 ms | 2,270 and 2,309 ms |
| Zoom, last frame | on | 7,334 and 7,268 ms | 4,123 and 4,173 ms |
| 1 element selected | on | 1,035 and 1,032 ms | 655 and 676 ms |
| 1 element, selection cleared | on | 1,022 and 1,013 ms | 497 and 489 ms |
| 1 element, selection cleared | off | 619 and 597 ms | 425 and 433 ms |
| 1,124 elements selected | on | 1,032 and 1,017 ms | 750 and 750 ms |
| 1,124 elements, 1,295 others in their place | on | 1,073 and 1,065 ms | 776 and 790 ms |
| 1,295 elements, selection cleared | on | 1,041 and 1,013 ms | 651 and 673 ms |

* **The size of the images is what costs here**, not what they draw. Making the loupe's tiles from only the elements that reach them, instead of the recording of the whole screen, took as long as before: up to 1024 by 1024 pixels, twice (see _The sketch apart_), to show 200 by 200. So the loupe's tiles now have 128 pixels (`mpLoupeTileSize`). With 256 they took from 40 to 110 ms longer in most cases.
* **The loupe makes its tiles from the first paint**, and from only what reaches them. Before, it first drew the recording of the whole screen, and went through it again for its tiles. This is why turning it on is first shown a little later, but then it is already finished.
* **`MPElementPainter.cullBounds` is now all that an element draws**, with no margin added other than for the smoothing of its edges, and lines with no symbols no longer count the reach of symbols. This only helped when clearing the selection of one element. `t4261` now checks the area without the margin of 256 pixels that hid its errors, also with the default symbol units.
* With the loupe off, selecting still took about 0.6 s, even for one element: see the next section.

### The selection's images and exact areas
Measured on 2026-12-29, on the same computer.

* **The selected elements now have images too**, once the selection stays the same for a while. Before, each frame drew all of them again. With 1,124 selected, a frame of the drag of a selection window took about 90 ms to draw, and now 11 to 18 ms. While the selection itself moves, see _Dragging many elements_.
* **The canvas' tiles keep their 512 pixels.** With exact areas, 256 pixels took as long, and 128 made one element up to 0.06 s faster and frames with the loupe on or many elements selected up to 2 ms slower. It would also need 16 times as many images.
* **The real cost were the elements' areas.** Each one claimed at least 42 pixels around it, so in a zoomed out drawing a change of 64 by 32 pixels drew 5,259 of 9,817 elements again. Now a line counts its own strokes and marks, and symbols count what they really reach: 0.5 symbol units for lines, 1 for those with random shapes and 1.5 for points, instead of 6. `t4261` checks it, now also for every subtype.

### Before and after all the speed work
Measured on 2026-12-29 with `benchmark/drawing_speed_benchmark.dart`: `d325fd5c`, the commit before the first change, and the version with all of them. Two runs of each, alternated, with 3 repetitions. Each figure is the mean of the two medians, in milliseconds, with the loupe off / on. The computer has no 3D acceleration, and the canvas has 1018 by 491 pixels.

The drawings have 70 (light), 595 (medium) and 9,818 (heavy) points and lines. In the light one 35 elements are selected, in the medium one 3, and in the heavy one 1,124.

| Time until shown | Light, before | Light, after | Medium, before | Medium, after | Heavy, before | Heavy, after |
| --- | --- | --- | --- | --- | --- | --- |
| One selected | 103 / 130 | 33 / 29 | 360 / 449 | 57 / 60 | 2,358 / 2,831 | 446 / 501 |
| Many selected | 105 / 127 | 42 / 47 | 342 / 448 | 63 / 68 | 2,271 / 2,932 | 691 / 913 |
| Many replaced | 97 / 130 | 36 / 41 | 355 / 475 | 67 / 75 | 2,268 / 3,059 | 693 / 920 |
| Many cleared | 92 / 125 | 28 / 33 | 338 / 448 | 52 / 65 | 2,056 / 2,876 | 607 / 817 |
| Zoom | 89 / 131 | 89 / 130 | 326 / 443 | 338 / 465 | 2,026 / 2,721 | 2,047 / 2,781 |
| Loupe turned on | 121 | 66 | 441 | 138 | 2,597 | 936 |
| Release after moving many | 117 / 129 | 46 / 52 | 331 / 448 | 22 / 25 | 5,629 / 7,427 | 743 / 844 |

| Time per frame | Light, before | Light, after | Medium, before | Medium, after | Heavy, before | Heavy, after |
| --- | --- | --- | --- | --- | --- | --- |
| Mouse moves | 80 / 98 | 17 / 18 | 300 / 361 | 16 / 16 | 1,883 / 2,200 | 16 / 16 |
| Pan | 82 / 84 | 17 / 18 | 299 / 318 | 16 / 16 | 20 / 142 | 16 / 16 |
| Pan, many selected | 85 / 84 | 21 / 22 | 306 / 305 | 16 / 17 | 92 / 101 | 18 / 21 |
| Selection window | 81 / 81 | 18 / 20 | 299 / 300 | 16 / 16 | 16 / 16 | 16 / 16 |
| Selection window, many selected | 85 / 84 | 22 / 23 | 303 / 306 | 16 / 18 | 90 / 94 | 18 / 20 |
| Moving many | 83 / 110 | 18 / 21 | 303 / 393 | 16 / 17 | 1,882 / 2,525 | 94 / 178 |

* About 16 ms per frame is the most the screen shows, 60 frames per second.
* **The zoom is not faster**, and with the loupe off the drawing is then drawn into images, so its last frame ends later: 389 ms instead of 89 ms in the light drawing, 692 instead of 326 ms in the medium one and 3.9 s instead of 2.0 s in the heavy one. With the loupe on, the heavy one ends after 4.7 instead of 2.7 s, and the medium one about as before.
* Selections end sooner than before in every drawing: the last frame of one element selected in the heavy drawing came after 4.7 s, and now after 0.5 s.
* What is still slow in the heavy drawing: zooming, and moving many elements. See the next sections.

### The zoom
Measured on 2026-12-30, on the same computer and drawings, with the `zoom` argument of `benchmark/drawing_speed_benchmark.dart`, and the loupe off. Medians of 3 repetitions: two runs of each version in the heavy drawing, and one in the medium one.

| Zoom | Drawing | Before | After |
| --- | --- | --- | --- |
| One step, first shown | heavy | 2,130 and 2,224 ms, sharp | 50 and 49 ms, scaled |
| One step, shown sharp | heavy | 2,130 and 2,224 ms | 2,367 and 2,314 ms |
| One step, all ended | heavy | 3,984 and 4,247 ms | 2,367 and 2,314 ms |
| 6 steps in 0.6 s, all ended | heavy | 5,925 and 6,087 ms | 2,955 and 3,044 ms |
| One step, first shown | medium | 349 ms, sharp | 29 ms, scaled |
| One step, all ended | medium | 726 ms | 643 ms |
| 6 steps in 0.6 s, all ended | medium | 1,676 ms | 1,158 ms |

* **Each step drew everything**, about 2 s in the heavy drawing, three quarters of it for the XVI sketch, and 0.25 s after the last step it was all drawn once more into images.
* **While a zoom lasts, the images there are are drawn scaled** (`MPCanvasTilesStateMixin.showsZoom()`), and the painters aren't built again. `mpCanvasTilesIdleDelay` after its last step, the drawing is drawn once, straight into images (`THElementsPainter.makesTilesAtOnce`). Any change of the drawing itself ends the zoom at once.
* **The mouse wheel also asked for a redraw of everything** after each step, which ended the zoom being shown: the figures above, made without it, didn't show that. It no longer does. With real events of the wheel over the heavy drawing, in one run, the first of 6 steps shows after 45 ms, and all ends after 3,344 ms. The benchmark now uses them for the 6 steps.
* **The sharp drawing is made in pieces**, one after the other, that a new step of the zoom, a change of the drawing or closing it cancels. The images of before the zoom are shown until the first one is ready. It starts 100 ms after the last step (`mpCanvasZoomEndDelay`) instead of 250 ms. `t4267` and `t4268` check it.
  * The pieces are not areas of the screen: most of the heavy drawing is in a few pixels, so one square of 256 pixels took 1.0 s of the 1.4 s of the whole sketch, and all of them 2.1 s. They are parts of the drawing in its order, up to `mpCanvasPieceMaxWeight` line segments each, drawn over an image of the ones before.
  * With real events of the wheel over the heavy drawing, loupe off, one run, medians of 3: a step 400 ms after another shows 191 ms after it was due, and one 1,200 ms after, 97 ms. Before, it could wait for the whole sharp drawing, about 2 s.
  * The price: after a single step, the sharp drawing is complete after 3,068 ms instead of 2,318 ms. After 6 steps in a row, 3,026 ms instead of 3,344 ms.
  * The pieces made so far are shown, from the first one, about 450 ms after the step, and then every 200 ms (`mpCanvasPiecesShowInterval`), instead of the images of before the zoom. Keeping those under the pieces, whole or faded, was tried and not preferred. A new step shows them again. Showing the pieces, timed with those images kept, makes the sharp drawing end after 3,348 ms, and after 3,260 ms with 6 steps; a step after a pause of 400 or 1,200 ms shows after 135 and 119 ms.
* Only for drawings heavy enough to have images. The loupe has images of any drawing, so there it depends on how heavy the drawing is.
* The sharp drawing after a single step comes a little later than before, by the time waited for another step: 0.15 s in the heavy drawing, 0.3 s in the medium one.
* After zooming out, the space around the images stays empty until the sharp drawing is shown.

### Dragging many elements
Measured on 2026-12-30, on the same computer, in the heavy drawing, with the `move` argument of `benchmark/drawing_speed_benchmark.dart`: a drag of 1,124 selected elements. Medians of two alternated runs of each version, in ms.

| Drag of many elements | Loupe | Before | After |
| --- | --- | --- | --- |
| Per frame | off | 97 / 95 | 28 / 27 |
| Its mouse event | off | 14 / 14 | 14 / 13 |
| Its build | off | 32 / 32 | 4 / 4 |
| Its raster | off | 95 / 93 | 11 / 10 |
| Per frame | on | 179 / 180 | 20 / 21 |
| Release, first shown | off | 750 / 745 | 770 / 772 |
| Release, first shown | on | 858 / 835 | 910 / 900 |
| Release, all ended | off | 1,073 / 1,054 | 1,091 / 1,091 |
| Release, all ended | on | 1,436 / 1,443 | 1,234 / 1,226 |

* **All the selected elements were built and drawn again in each frame**, although they all move by the same distance. Now their painter stays and draws what it has, its images or its recording, at the distance the first element moved since it was made (`THElementsPainter.drawingPosition`), as in a pan.
* `TH2FileEditController.selectionMovesCount` tells which changes of `redrawTriggerSelectedElements` were only such moves. Any other change, such as scaling, rotating or releasing the mouse, builds the painter again. Starting the drag counts as a move, as it only draws the handles again.
* **The loupe now has images of the selection**, made only from what reaches them, as those of the base layers. In a drag it moves with the selection, so it has nothing new to draw.
* What is left of each frame is mostly the mouse event, which changes the position of every element.
* That change didn't make releasing the mouse faster: see _Releasing the mouse after dragging many elements_.

### Releasing the mouse after dragging many elements
Measured on 2026-12-30, in the same way as the drag above, after it. Medians of two alternated runs of each version, in ms.

| Release after dragging many | Loupe | Before | After |
| --- | --- | --- | --- |
| First shown | off | 778 / 797 | 384 / 381 |
| First shown | on | 920 / 918 | 520 / 519 |
| Its mouse event | off | 272 / 264 | 209 / 210 |
| Its mouse event | on | 271 / 268 | 221 / 211 |
| All ended | off | 1,113 / 1,126 | 724 / 809 |
| All ended | on | 1,240 / 1,246 | 843 / 835 |

* **The project tree checked the text of every line of the file again after each edit**, for its count of the lines Therion reads differently. The build of the frame after the first release took 400 to 425 ms, and now 62 to 78. `TH2FileWarningAux` keeps what it found in each line, by its text, so only new texts are checked. This is for any edit, not only a move.
* **The stations were sorted once for each station moved**, for the names under the mouse pointer. They are now sorted once, when they are next read.
* What is left is mostly the mouse event, where each element is replaced and the undo step is made, and drawing the selection at its new place.
