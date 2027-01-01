<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
This is where you edit your drawings, the `.th2` files.

<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below. A few shortcuts have other keys there: the help inside Mapiah shows them._

<!-- /keys-note -->

On macOS, Control+click does what a right click does, everywhere in Mapiah. To select several rows, use Command+click.

## Index
- [Index](#index)
- [Drawing sequence](#drawing-sequence)
- [Top bar](#top-bar)
- [File tabs](#file-tabs)
  - [Tabs in windows of their own](#tabs-in-windows-of-their-own)
- [Edit window](#edit-window)
  - [Top right corner](#top-right-corner)
  - [Bottom right corner](#bottom-right-corner)
  - [Loupe](#loupe)
- [Images](#images)
  - [The list of images](#the-list-of-images)
  - [Image visibility](#image-visibility)
  - [Grid visibility](#grid-visibility)
  - [Passage outlines](#passage-outlines)
  - [Image transform mode](#image-transform-mode)
  - [Image moving](#image-moving)
  - [Image scaling](#image-scaling)
  - [Image rotation](#image-rotation)
  - [Image reordering](#image-reordering)
  - [SVG files](#svg-files)
- [Scraps](#scraps)
  - [Scrap visibility](#scrap-visibility)
  - [Scrap reordering](#scrap-reordering)
- [Selecting elements](#selecting-elements)
  - [Areas and their border lines](#areas-and-their-border-lines)
- [Drawing points](#drawing-points)
  - [Stations](#stations)
- [Drawing lines](#drawing-lines)
  - [How dragging makes a curve](#how-dragging-makes-a-curve)
  - [Freehand lines](#freehand-lines)
  - [Map connection](#map-connection)
- [Line edit](#line-edit)
- [Simplify lines](#simplify-lines)
  - [Simplification methods](#simplification-methods)
  - [Simplify with a preview](#simplify-with-a-preview)
  - [How lines are simplified](#how-lines-are-simplified)
- [Convert line segments](#convert-line-segments)
- [Split line at selected points](#split-line-at-selected-points)
- [Split lines at crossings](#split-lines-at-crossings)
- [Join lines at coinciding ends](#join-lines-at-coinciding-ends)
- [Drawing areas](#drawing-areas)
- [Merge areas](#merge-areas)
- [Element operations](#element-operations)
  - [Copy and paste](#copy-and-paste)
  - [Cut](#cut)
  - [Duplicate](#duplicate)
  - [Create IDs](#create-ids)
- [Element options](#element-options)
  - [Close a line](#close-a-line)
  - [Scrap sketches](#scrap-sketches)
  - [Options in a window of their own](#options-in-a-window-of-their-own)
- [Default options](#default-options)
- [Join](#join)
- [Drag modifiers](#drag-modifiers)
  - [Move with the mouse](#move-with-the-mouse)
  - [Move with the keyboard](#move-with-the-keyboard)
  - [Scale, rotate and mirror elements](#scale-rotate-and-mirror-elements)
- [Hide elements](#hide-elements)
- [Search and select](#search-and-select)
  - [Criteria](#criteria)
- [Snap](#snap)
- [Zoom and panning](#zoom-and-panning)
  - [Type the zoom](#type-the-zoom)
  - [Go to the other end of a line](#go-to-the-other-end-of-a-line)
  - [Use a trackpad](#use-a-trackpad)
- [Save](#save)
  - [Original file format](#original-file-format)
  - [Junk lines](#junk-lines)
- [Drawing order and element tree](#drawing-order-and-element-tree)
  - [What the rows show](#what-the-rows-show)
  - [Select elements in the tree](#select-elements-in-the-tree)
  - [How the order works](#how-the-order-works)
  - [Change the order](#change-the-order)
- [Project text editor](#project-text-editor)
  - [Undo and revert](#undo-and-revert)
  - [Find and replace](#find-and-replace)
  - [Autocomplete](#autocomplete)
  - [Comment lines](#comment-lines)
  - [Problems in the text](#problems-in-the-text)
  - [Overview ruler](#overview-ruler)
- [Text mode](#text-mode)
  - [If the text has problems](#if-the-text-has-problems)
  - [Markers](#markers)
  - [Cursor and selection](#cursor-and-selection)
  - [Undo and save](#undo-and-save)
  - [Find, comment and other tools](#find-comment-and-other-tools)
  - [Autocomplete in text mode](#autocomplete-in-text-mode)
  - [The project tree in text mode](#the-project-tree-in-text-mode)
  - [Details](#details)
- [Broken files](#broken-files)
  - [Find the errors](#find-the-errors)
  - [Fix the file in Mapiah](#fix-the-file-in-mapiah)
  - [Fix the file in another program](#fix-the-file-in-another-program)
  - [Broken files and Therion](#broken-files-and-therion)
  - [Files with warnings](#files-with-warnings)

## Drawing sequence

A drawing is usually made in this order:

1. Add an [image](#images) to draw over (I).
2. Add a [scrap](#scraps) (K).
3. Draw the [points](#drawing-points) (P), starting with the [stations](#stations).
4. Draw the [lines](#drawing-lines), freehand (F) or point by point (L).
5. Draw the [areas](#drawing-areas) (A).

The image is optional.

Points, lines and areas are always inside a scrap. If the file has none, Mapiah asks you to create one when you start to draw. If it already has one, skip step 2.

Areas come last because lines are their borders.

You can go back to any step at any time.

## Top bar

* ![Save icon](assets/help/images/iconSave.png "Save") _Save_ (Ctrl+S): saves the file of the active tab. It is enabled only when there are changes to save.
* ![Save as icon](assets/help/images/iconSaveAs.png "Save as") _Save as_ (Ctrl+Shift+S): saves the active file under another name.
* _Save all_ (Ctrl+Shift+E): saves every file with unsaved changes. It is shown only while there are any.
* ![Run Therion icon](assets/help/images/iconRunTherion.png "Run Therion") _Run Therion_ (T): runs Therion on the open project. It is disabled without a project that has a configuration file, and while the active tab is a file outside the project.
* ![Settings icon](assets/help/images/iconSettings.png "Settings") _Settings_ (Ctrl+,): opens Mapiah's settings.
* ![Keyboard shortcuts icon](assets/help/images/iconKeyboardShortcuts.png "Keyboard shortcuts") _Keyboard shortcuts_ (Ctrl+K): shows the shortcuts of the drawing editor or, when no file is open, those of the main page.
* ![Help icon](assets/help/images/iconHelp.png "Help") _Help_ (F1): shows this page or, when no file is open, the help of the main page.
* ![About icon](assets/help/images/iconAbout.png "About Mapiah") _About Mapiah_: shows Mapiah's version and other information.

In a narrow window, all of these are in the _More actions_ menu.

To show Mapiah in full screen, press F11<!-- macos: ⌃⌘F -->. Press it again to go back.

To find a text in this page, or in any other help page, press Ctrl+F.

To open a project or a file, press Ctrl+O. With no project open, you can also use the buttons of the project tree.

## File tabs

Each open file has a tab at the top of the window. The active one is highlighted.

* **Switch to a file**: click its tab, or press Ctrl+Tab<!-- macos: ⌃Tab --> for the next one and Ctrl+Shift+Tab<!-- macos: ⌃⇧Tab --> for the previous one. Each file keeps its state, so you can go from one to another without losing your work.
* **Close a file**: click the **X** of its tab, or press Ctrl+W for the active one.
* **Change the encoding of a `.th2` file**: click the _File properties_ button of its tab.
* **Scroll the tabs**: drag them sideways, when there are too many to fit.
* **See the full path of a file**: rest the pointer on its name.
* **Copy the path of a file**: right-click its tab and choose _Copy path_.
* **Find a file on disk**: right-click its tab and choose _Open containing folder_.

The icon before the name shows the kind of file, as in the project tree:

* a pencil: a `.th2` file, a drawing;
* a sheet of text: a `.th` file;
* a gear: a configuration file, such as `thconfig`.

When you close a file with unsaved changes, Mapiah asks first:

* _Save_ saves the changes and closes the tab. For a new file, you choose its name.
* _Don't save_ drops the changes and closes the tab.
* _Cancel_ keeps the tab open.

If the file can't be saved, or you cancel the choice of its name, the tab stays open.

### Tabs in windows of their own

This is only in Mapiah Multiwindow, an experimental build installed next to the regular Mapiah.

To move a tab to a new window, right-click it and choose _Move to new window_, or drag it out of the window.

The same menu moves a tab between windows that are already open:

* _Move to main window_ takes it back to the main window.
* _Move to window ▸_ lists the other windows.

Closing a secondary window closes its tabs. Mapiah asks first about files with unsaved changes. Closing the main window quits Mapiah.

On Linux, this needs a Wayland session. Under X11, Mapiah Multiwindow runs as a single window.

## Edit window

The canvas shows the drawing. Its buttons are in the top right and bottom right corners. Buttons for the current selection or tool also appear, such as _Simplify lines_ when a line is selected.

### Top right corner

The first row has the actions on the drawing:

* ![Search button](assets/help/images/buttonSearch.png "Search") _Search and select_: finds elements by their characteristics (see [Search and select](#search-and-select)).
* ![Delete button](assets/help/images/buttonDelete.png "Delete") _Remove_ (Delete or Backspace): deletes the selected elements.
* ![Undo button](assets/help/images/buttonUndo.png "Undo") _Undo_ (Ctrl+Z): undoes the last change.
* ![Redo button](assets/help/images/buttonRedo.png "Redo") _Redo_ (Ctrl+Shift+Z): redoes the last change undone.

The second row has the view and the editing aids:

* _Text_ (F2): shows the file as text (see [Text mode](#text-mode)).
* ![Loupe button](assets/help/images/buttonLoupe.png "Loupe") _Toggle loupe_ (Z): shows or hides the loupe (see [Loupe](#loupe)).
* _Toggle direction ticks on non-selected lines_ (D): shows or hides the direction ticks of the lines that aren't selected. It is the same as the _Show direction ticks on non-selected lines_ setting.
* ![Snap button](assets/help/images/buttonSnap.png "Snap") _Snap_: opens the snap options (see [Snap](#snap)).
* _Default options_ (O, with nothing selected): sets the options that new elements get (see [Default options](#default-options)).

**Undo never loses changes.** If you undo some changes and then make a new one, the undone changes aren't lost: keep pressing Ctrl+Z to go back through them too.

**Undo and redo select what they changed**, including elements they bring back. If it is in another scrap, that scrap becomes the active one. Hidden elements are not selected.

While you edit a line, you go on editing it if only that line changed. The line points that changed are selected.

**Edits to the text are undone here too**, one at a time (see [Undo and save](#undo-and-save)).

**Project commands can be undone in all their files.** When Ctrl+Z reaches one that changed several files, such as _Rename station…_, Mapiah asks whether to undo it in all of them or only in this one.

**Saving keeps the undo history.** You can undo changes made before you saved. The file then has unsaved changes, until you redo them or save it again.

**Reloading the file or closing its tab clears its undo history.** In a project, closing the tab keeps the history if the file has no unsaved changes and its row in the project tree is expanded.

### Bottom right corner

* ![Images button](assets/help/images/buttonImages.png "Images") _Change image_ (Alt+I): opens the list of images (see [Images](#images)).
* ![Select element button](assets/help/images/buttonSelectElement.png "Select element") _Select_ (C): selects elements (see [Selecting elements](#selecting-elements)).
* ![Line edit button](assets/help/images/buttonLineEdit.png "Line edit") _Edit line_ (N): edits the points of a line (see [Line edit](#line-edit)).
* ![Add element button](assets/help/images/buttonAddElement.png "Add element") _Add element_: rest the pointer on it to see the buttons below.
  * ![Add point button](assets/help/images/buttonAddPoint.png "Add point") _Add point_ (P): see [Drawing points](#drawing-points).
  * ![Add freehand line button](assets/help/images/buttonAddFreehandLine.png "Add freehand line") _Add freehand line_ (F): see [Freehand lines](#freehand-lines).
  * ![Add line button](assets/help/images/buttonAddLine.png "Add line") _Add line_ (L): see [Drawing lines](#drawing-lines).
  * ![Add area button](assets/help/images/buttonAddArea.png "Add area") _Add area_ (A): see [Drawing areas](#drawing-areas).
  * _Add image_ (I) and _Add scrap_ (K).
* ![Zoom options button](assets/help/images/buttonZoomOptions.png "Zoom options") _Zoom options_: rest the pointer on it to see the zoom buttons (see [Zoom and panning](#zoom-and-panning)).

The types you used last also have buttons of their own. Click one to add an element of that type. To hide these buttons, turn off the _Show last used PLA type buttons_ setting.

### Loupe

The loupe shows the drawing enlarged around the pointer, while the pointer is over the canvas. It is at first in the bottom left corner, above the scale bar.

* **Move it**: drag the tab on its top edge. Mapiah remembers the place.
* **Put it back in the corner**: double-click its tab.
* **Turn it on or off**: press Z, or click its button in the top right corner.

Clicks and drags on the loupe act on the drawing under it.

Two settings also control it: _Show loupe_ and _Loupe magnification_.

## Images

You can put images under the drawing, to draw over them:

* **XVI**: surveys exported by Therion and other programs, with shots, stations and a grid;
* **raster images**, such as scanned sketches;
* **SVG images**. These only show in Mapiah, as XTherion doesn't have them.

To add one, press I, or click _Add image_ in the list of images. Mapiah then zooms to show the whole drawing, with the new image.

### The list of images

Press Alt+I, or click _Change image_ in the bottom right corner. Each image has:

* a checkbox to show or hide it;
* a checkbox to show or hide its grid, for XVI images only;
* its file name;
* an _Edit image_ button, to move, scale or rotate it on the canvas;
* a _Reset image transform_ button;
* a _Remove image_ button;
* a handle (⣿), to change its place in the list.

Above the list, two buttons act on all the images: one shows or hides them (Ctrl+I), the other shows or hides their grids (Ctrl+G<!-- macos: ⌥⌘G -->). If any is hidden, the button shows all.

### Image visibility

A hidden image isn't drawn, but it stays in the file.

### Grid visibility

Hiding the grid of an XVI image leaves its shots, stations, passage outlines and sketch lines on the canvas. This choice isn't saved: the grid is shown again when you reopen the file.

### Passage outlines

XVI images show the outline of the passage around each shot that has left, right, up and down dimensions. The outlines are light gray, under the shots.

### Image transform mode

1. Click the _Edit image_ button of the image.
2. Move, scale, rotate or mirror it, as described below.
3. Press Esc to finish.

The image has small black handles at the corners and in the middle of each side. Click the image to switch between scaling and rotating.

To undo everything done to the image, click _Reset image transform_. It goes back to its original size and angle, to the coordinates 0, 0 and to visible, with its grid. The XVI root doesn't change.

### Image moving

Drag the image, or use the arrow keys. The keys you can hold are described in [Drag modifiers](#drag-modifiers). With Alt, you can start dragging anywhere on the canvas.

### Image scaling

Drag a black handle. While you drag, you can hold:

* **Shift**, to keep the proportions;
* **Alt**, to scale from the center to both sides;
* **Ctrl**, for finer control.

On Linux, some desktops use Alt+drag to move windows. If yours does, choose another key for that in the settings of your system.

**To mirror the image**, press Alt+M (horizontally) or Ctrl+M<!-- macos: ⇧⌘M --> (vertically), or use the two buttons at the left of the canvas.

### Image rotation

1. Click the image in transform mode. The handles at the corners become curved, and a pivot marker appears.
2. Drag a curved handle to rotate the image.

The image turns around the pivot. Drag the marker to change it. In XVI images with an XVI root, the pivot can't be moved.

While you rotate, you can hold:

* **Ctrl**, to rotate in steps of the snap angle;
* **Shift**, to keep the opposite corner in place.

### Image reordering

Drag the handle (⣿) of an image to its new place in the list. A colored bar shows where it will go. Ctrl+Z undoes the change.

The images at the top of the list are drawn below the others. This is the opposite of the project tree.

### SVG files

An SVG file must have a `viewBox`, or a `width` and a `height` in numbers. Without them, Mapiah shows an error and doesn't add the image.

## Scraps

The scraps of each `.th2` file are listed in the project tree. Click the arrow of a file to see them. On the canvas, the scrap at the top is drawn on top of the others. On the map, Therion may use another order (see [How the order works](#how-the-order-works)).

Files that are open but aren't in the project are listed under _Open files outside the project_, even with no project open.

**To make a scrap active**, do one of these:

* click its row in the project tree;
* Alt+click it on the canvas;
* press Alt+K to go to the next one.

**To add a scrap**, press K, or right-click the row of the file and choose _Add scrap_.

**For other actions**, right-click the row of a scrap. You can copy, cut, duplicate, delete, hide or show it, open its options, change its place, and, in a project, rename it. If several scraps are selected, the action applies to all of them. Ctrl+click selects several.

Copied and cut scraps are pasted with Ctrl+V. Ctrl+Z undoes these changes.

### Scrap visibility

Click the eye icon in the row of a scrap to show or hide it. This doesn't open the tab of the file. The row of a hidden scrap is dimmed, but its elements stay in the tree.

* The active scrap can't be hidden. Make another one active first.
* Activating a hidden scrap shows it. In text mode, clicking its row only moves the cursor.
* There is no eye icon in a file with only one scrap.

To act on all the scraps at once, right-click the row of the file and choose _Hide all but active_ or _Show all scraps_.

### Scrap reordering

Drag the row of the scrap, or use its right-click menu or the shortcuts (see [Change the order](#change-the-order)).

A new, pasted or duplicated scrap goes right after the active one.

## Selecting elements

With the _Select_ tool (C):

* **Select an element**: click it. What was selected before is deselected.
* **Add an element to the selection, or take it out**: Ctrl+click it.
* **Select all**: press Ctrl+A.
* **Deselect all**: press Esc, or click an empty part of the canvas.
* **Select several at once**: drag from an empty part of the canvas to draw a selection window. Hold Ctrl to add to the selection.

The selection window selects the points and lines that are entirely inside it. It doesn't select areas.

The pointer changes to a pointing hand where a click selects an element: over a point or a line, or over the border line of an area.

If more than one element is where you click, the _Multiple elements clicked_ dialog lets you choose one of them or all. The pointer then goes back to where you clicked, over what you chose, so you can drag it at once. On Linux with Wayland, this depends on the desktop.

### Areas and their border lines

Click the border line of an area to select the area, the line or both. The keys you hold decide:

* **No key**: the _Multiple elements clicked_ dialog lets you choose.
* **Ctrl**: the same, but your choice is added to the selection or taken out of it.
* **Shift**: selects the area, with no dialog. Click again to select its border lines instead.
* **Ctrl+Shift**: the same as Shift, but the other selected elements stay selected.

Keep holding Shift and click again to go through the choices:

1. The area.
2. All its border lines.
3. If it has several, each border line, in the order they have in the area.

Then it starts again with the area. If you click where border lines of several areas meet, the choices of each area come one after the other.

## Drawing points

1. Press P, or click _Add point_.
2. Click where the point goes. Click again for each other point.
3. Press Esc to finish.

A new point gets the type you used last. To use another recent type, click its button in the bottom right corner.

**To change the type of a point**, select it, press O and choose the type. The next points you draw get that type too.

### Stations

A point of the type _Station_ marks a survey station on the drawing. Therion uses the stations to place the scrap on the map.

Mapiah names each new station point:

* **If you click on a station of an XVI image**, the point gets the name of that station, unless a station point of the drawing already has it.
* **Otherwise**, it gets the name that follows the last one used, such as `13` after `12`.

To click exactly on the stations of an XVI image, turn on _Stations_ in the _XVI file snap_ (see [Snap](#snap)).

Check the name of each station. To correct it, select the point, press O and change the _Station_ option.

## Drawing lines

There are two ways to draw a line:

* **Point by point** (L): click each line point. You control each line segment, straight or curved.
* **Freehand** (F): drag the pointer along the shape of the line (see [Freehand lines](#freehand-lines)).

A new line gets the type you used last. To change it, select the line, press O and choose the type.

To draw a line point by point:

1. Press L, or click _Add line_.
2. Click where the line starts, and then where each next line point goes.
3. Press Enter to finish the line.

Each click makes a straight line segment. **To make a curve**, don't release the mouse button after you press it: drag, and the line segment bends.

**While you draw**, you can use these keys:

* **Shift**, as you place a line point: keeps the direction from the previous line point at a multiple of the snap angle.
* **Backspace or Delete**: removes the last line point. If the line had only one line segment, you go on from its starting point.
* **Esc**: deletes the whole unfinished line, for you to start another.
* **Shift+L**: makes the last line segment straight.
* **Shift+U**: makes the last line segment a curve, with the control points at one third and two thirds of the way.
* **Arrow keys**: move the last line point (see [Move with the keyboard](#move-with-the-keyboard)).

The snap angle is set by the _Snap angle_ setting.

### How dragging makes a curve

Curves in Therion, and in Mapiah, are cubic Bézier curves: each line segment has two control points. The _New line creation method_ setting chooses how dragging places them.

**Mapiah quadratic**: the pointer is a single control point, as in a quadratic curve. Mapiah turns it into the two control points of a cubic curve.

* Hold Shift to keep the control point at a multiple of the snap angle, measured from the line point.

**xTherion cubic smooth**: the pointer is the first control point of the next line segment. The second control point of the current one mirrors it on the other side of the line point, so the line is smooth there.

* Hold Shift to keep the control point at a multiple of the snap angle, measured from the line point.
* Hold Ctrl to keep the mirrored control point at the same distance from the line point.
* Hold Alt to make a corner. The current line segment stays as it is, and you only change the next one. Start dragging without Alt, and press it before you release the mouse button.
* Shift and Alt can be used together.

### Freehand lines

1. Press F, or click _Add freehand line_.
2. Press the mouse button where the line starts, and drag along its shape.
3. Release the button to finish the line.

Mapiah simplifies the line. It is made of straight line segments only. To turn them into curves, see [Convert line segments](#convert-line-segments).

The start and the end of the line follow the [snap](#snap). The rest follows the pointer.

To discard the line while you drag, press Esc.

### Map connection

A map connection is a line that links a cross-section to its station. Mapiah can draw it for you, for sections named as TopoDroid does.

1. Select one or more points of the type _Section_.
2. Press M, or click _Create map connection lines_.

The `-scrap` option of each point must end with `-xs-` and the name of the station, as in `cave-xs-12`. The active scrap must have a `station` point with that name. If both exist, Mapiah draws a line of the type _Map connection_ between the two points.

## Line edit

In line edit, you change the points and the shape of one line.

**To enter it**, double-click a line with the _Select_ tool, or select a line and press N.

**To leave it**, press Esc. If line points are selected, the first Esc only deselects them. The line stays selected.

**To select a line point or a control point**, click it. The pointer changes from a cross to a pointing hand over one.

**To add a line point to the selection, or take it out**, Ctrl+click it. Ctrl+click a line segment to do the same with the points at its two ends. To add several points at once, hold Ctrl while you draw a selection window.

**To bend a Bézier curve**, drag it by a point of the curve itself:

* The point you grabbed follows the pointer, and the ends of the line segment stay in place.
* Smooth line points stay smooth.
* When you finish, the ends of the line segment are selected.
* Hold Ctrl to move only horizontally or vertically, or Shift to turn off the snap for the moment.

Dragging a straight line segment doesn't bend it: it draws a selection window.

**To change the `l-size` or the `orientation` of a slope line point**, drag its red arrow. The point doesn't need to be selected first. The arrow is there when the point has at least one of the two options, and turns yellow under the pointer.

* The length of the arrow is the `l-size`, at the scale of the drawing: its tip is where the slope marks end. Without `l-size`, the arrow always has the same length on the screen.
* The direction of the arrow is the `orientation`. Without it, the arrow is perpendicular to the line.
* Dragging changes only the options the point already has. Hold Alt to also set the `l-size`, or Ctrl to also set the `orientation`.
* All the points of the line that have one of these options show their arrows. Clicking or dragging an arrow selects its point, and only that one.
* While the option window of the `l-size` or the `orientation` is open, only the arrow of the selected point can be dragged.

To give a point its first arrow, set `l-size` or `orientation` in its options (O).

## Simplify lines

Simplifying removes the line points that a line can do without, keeping its shape almost the same.

1. Select the lines. Points and areas that are also selected don't change.
2. Press Ctrl+L.
3. Press it again to simplify more.

### Simplification methods

* **Simplify lines** (Ctrl+L): each line segment keeps its type, straight or Bézier curve.
* **Simplify lines forcing Bézier** (B): everything becomes Bézier curves first.
* **Simplify lines forcing straight** (Shift+B): everything becomes straight line segments first.

### Simplify with a preview

_Interactive simplify lines_ (Ctrl+Shift+I) shows the result as you choose the method and the intensity.

* **To keep the result**, click _Save_ or _Close_, or click outside the dialog. Ctrl+Z undoes it in one step.
* **To give it up**, click _Cancel_ or press Esc. The lines stay as they were.

In the Mapiah Multiwindow build, it opens in a [window of its own](#options-in-a-window-of-their-own), which you can move to another monitor. While it is open, you can zoom and pan the drawing with the mouse, the trackpad and the zoom keys, to see the result up close. Zooming doesn't change the result: the tolerance stays that of the zoom it was opened with.

Everything else in the drawing's window waits until you close it. A click there closes it and keeps the result.

### How lines are simplified

* **Tolerance**: how far the line may move from its original shape. It starts at 1 screen pixel, and grows by the same amount each time you repeat the command. As it is measured on the screen, zooming out simplifies more.
* **Straight line segments** use the [Ramer–Douglas–Peucker algorithm](https://en.wikipedia.org/wiki/Ramer%E2%80%93Douglas%E2%80%93Peucker_algorithm).
* **Bézier curves** use an algorithm of their own.
* **Mixed lines** are treated in parts: each run of line segments of the same type is simplified by itself.

## Convert line segments

You can turn straight line segments into Bézier curves, and the other way round:

* **J**, or _Convert line segments to Bézier_;
* **Shift+J**, or _Convert line segments to straight_.

What is converted depends on where you are:

* **With lines selected**: all their line segments.
* **In [line edit](#line-edit)**: the line segments that end at the selected line points. The first point of a line has none, so selecting only it isn't enough.

Line segments that already have that type don't change. The selection stays the same, and Ctrl+Z undoes the conversion.

## Split line at selected points

1. In [line edit](#line-edit), select one or more line points, but not the ends of the line.
2. Press Ctrl+P.

The line is split at each of these points, and the new lines are selected. Ctrl+Z undoes the split.

If the line had an ID, as in `wall1`, the new lines are `wall1-1`, `wall1-2` and so on.

A line that is the border of an area can't be split. Mapiah shows a message.

## Split lines at crossings

1. Select two or more lines of the same scrap.
2. Press Ctrl+Shift+X.

Each line is split wherever it crosses another selected line, and the new lines are selected. They keep the options of the original line. Ctrl+Z undoes the split.

IDs and area borders work as in [Split line at selected points](#split-line-at-selected-points).

## Join lines at coinciding ends

This turns lines whose ends meet into a single line.

1. Select two or more lines.
2. Press Ctrl+J<!-- macos: ⇧⌘J -->, or click _Join lines at coinciding ends_.

The joined lines are selected, and Ctrl+Z undoes the change.

* Two ends meet when they are up to 3 screen pixels apart. Zooming out makes it easier to join lines that are a little apart.
* If the lines form separate groups, each group becomes one line.
* The new line has the type and the options of the first line selected in its group.
* Lines are reversed when needed. The drawing doesn't change its shape.

If no ends meet, Mapiah shows a message and changes nothing.

## Drawing areas

An area is limited by lines. Draw its border lines first (see [Drawing lines](#drawing-lines)).

1. Press A, or click _Add area_.
2. Click each border line of the area.
3. Press Enter to finish. The new area is selected.

If several lines are where you click, a dialog lets you choose one.

A new area gets the type you used last. To change it, select the area, press O and choose the type.

Border lines without an ID get one, since the area refers to them by their IDs.

**To change the border lines later**, select only the area and press O. Under _Area borders_, you can remove a border line, or click _Add area border_ and then click another line.

## Merge areas

This replaces the selected areas with a single one, with as few border lines as possible.

1. Select the areas, or their border lines.
2. Press Ctrl+Shift+A, or click _Merge areas_.

Together, the areas must have two or more border lines. A single area with several border lines also works.

To select an area without the dialog, Shift+click its border line (see [Areas and their border lines](#areas-and-their-border-lines)).

The new area is selected, and Ctrl+Z undoes the merge.

**What happens to the border lines:**

* Lines that aren't closed are closed with a straight line segment.
* Lines that cross, or that have a line segment in common, become one line that follows their outer edge.
* Lines that don't touch any other stay separate, as borders of the new area.

**Options and IDs:**

* The new area has the type, the options and the ID of the first selected area.
* Each new line has the options and the ID of the first line of its group.
* Areas and lines without an ID get one, since area borders need it.

If part of a line would be left outside the outer edge, Mapiah shows an error and changes nothing.

## Element operations

These act on the selected elements. Ctrl+Z undoes each of them in one step.

### Copy and paste

1. Select the elements and press Ctrl+C.
2. To paste them in another file, go to its tab.
3. Press Ctrl+V.

The elements go to the active scrap and become the selection. Everything they have goes with them, such as line points. An area takes its border lines with it.

If an ID already exists in the file, the pasted element gets a new one. References to it, such as those of area borders, follow the new ID.

### Cut

Press Ctrl+X to copy the selected elements and remove them from the file. You can then paste them in the same file or in another one.

### Duplicate

Press Ctrl+D to duplicate the selected elements. The duplicates are at the same place as the originals and become the selection. They have IDs of their own.

### Create IDs

Therion commands, such as `join` and area borders, refer to elements by their IDs. This command gives an ID (the `-id` option) to each point, line and area that doesn't have one. IDs that exist don't change.

Right-click a row in the project tree and choose:

* on a `.th2` file, _Create IDs for all elements_: for all its scraps, even the hidden ones;
* on a scrap, _Create IDs for elements_: for the selected scraps;
* on a point, line or area, _Create IDs_: for the selected elements.

If the scrap or element you click isn't selected, the command acts only on it.

A message says how many IDs were created. The command is disabled when nothing needs an ID, in text mode and for broken files.

**The new IDs** have the ID of the scrap, the kind of element and a number, as in `cave-scrap1-line3`. Each kind has its own numbers, in the order of the file. Numbers already used are skipped.

They start with the ID of the scrap to be unique in the whole survey, as Therion requires.

## Element options

Right-click a selected element, or press O, to open the options of the selected elements. The options depend on the types of the elements.

In a number with decimals, type a comma or a point. Mapiah changes the comma to a point, which Therion needs.

Two options also have buttons and shortcuts of their own:

* _Toggle border option on selected slope lines_ (Ctrl+B): turns `border` on or off. Lines of other types don't change.
* _Toggle visibility option on selected elements_ (V): turns `visibility` off or on.

To edit the options of a scrap, right-click its row in the project tree and choose _Options…_.

In a project, _Rename scrap…_, in the same window, changes the ID of the scrap and every reference to it.

### Close a line

Set the _Close_ option of a line to _On_ to close the line. If its start and its end aren't at the same place, Mapiah adds a line segment that joins them:

* a straight one, if the first and the last line segments of the line are straight;
* a Bézier curve otherwise.

The curve joins another Bézier curve smoothly, and a straight line segment with a corner.

To switch _Close_ between _On_ and _Off_ without opening the options, select the lines and press Shift+C. If it isn't _On_ in all of them, it becomes _On_ in all.

Ctrl+Z takes back the option and the new line segment together.

If _Close_ is _On_ in the [default options](#default-options), each new line is closed in the same way when you finish drawing it.

Setting the option to _Off_ or _Auto_ later, or removing it, doesn't remove the line segment.

### Scrap sketches

The _Sketch_ option of a scrap sets the images that Therion exports with the scrap. They are only drawn when the layout has `sketches on`.

To see the sketches of a scrap:

1. Right-click the row of the scrap in the project tree and choose _Options…_.
2. Choose _Sketch_.
3. Choose _Set_.

For each sketch, you can edit the file name and the coordinates of its lower left corner. You can also add and remove sketches:

* _Add loaded image_ adds an image that is already in the drawing, and fills in its file name and coordinates.
* _Add from file…_ adds an image from the disk. Type its coordinates, since it has no place on the canvas.
* _Remove sketch_ removes a sketch.

The path of the image is saved relative to the `.th2` file.

The _Sketch_ option saves only the file name and the position of an image, not its scale or rotation. Mapiah warns you if the image is scaled or rotated on the canvas, since Therion won't use those changes.

### Options in a window of their own

In the Mapiah Multiwindow build, these windows always open in a window of their own, outside the canvas:

* the options of elements, scraps and line segments, and the default options;
* the point, line and area types, and the line segment types;
* the images and the snap targets;
* the lists _Multiple elements clicked_ and _Multiple points clicked_, shown when a click hits more than one.

The dialog _Interactive simplify lines_ also does: see [Simplify with a preview](#simplify-with-a-preview).

You can move such a window anywhere, including to another monitor. Drag its title to move it and its edges to resize it.

It opens where it would open on the canvas. On Linux, the desktop chooses the place.

_Close_, Esc or Ctrl+W closes it. It also closes by itself, such as when you click the canvas.

Zoom, pan and undo keys pressed in it act on the drawing, but Delete and Backspace don't.

The choices of an option and the types opened from it open next to the clicked row.

The regular build and Linux X11 keep every option window on the canvas.

## Default options

Default options are given to each new point, line or area. They save you from setting the same option again and again.

1. Press O with nothing selected, or click _Default options_ in the top right corner.
2. Choose the _Points_, _Lines_ or _Areas_ tab.
3. Set the options, as you do for an element.

They are used until you change them. To remove one, unset it. To remove all those of the current tab, click _Reset_.

A new element only gets the options that its type accepts. For example, a default `clip` for lines is only used for the types of line that have this option.

## Join

_Join…_ writes a `join` line. It tells Therion that the selected points and lines connect with others, usually of other scraps.

The drawing doesn't change: Therion joins the elements when it makes the map. To turn lines into a single one, use [Join lines at coinciding ends](#join-lines-at-coinciding-ends).

1. Select one or more points and lines, and nothing else. The file must be part of the open project.
2. Click _Join…_.
3. Add the other elements by their IDs, such as a line of another scrap.

Elements without an ID get one when you join. The `join` line is an unsaved change of a `.th` file. Ctrl+Z asks whether to take back the IDs and the line together, or only the IDs.

The help of the main page describes the rest of the dialog, in _Join_.

## Drag modifiers

The same keys work when you move images, selected elements and selected points of a line. You can combine them.

### Move with the mouse

Drag what is selected. The pointer changes to an open hand where you can start dragging: over a selected point or line, or over the border line of a selected area. On Windows, it changes to four arrows instead.

While you drag, you can hold:

* **Alt**, to start dragging anywhere on the canvas. The selection doesn't change;
* **Ctrl**, to move only horizontally or vertically;
* **Shift**, to turn off the snap for the moment.

### Move with the keyboard

* **Arrow**: moves by the _Nudge factor_ setting, in units of the drawing.
* **Shift+Arrow**: moves ten times as much.
* **Alt+Arrow**: moves by 1 screen pixel.
* **Alt+Shift+Arrow**: moves by 10 screen pixels.

These keys also move the last line point of a line you are drawing.

### Scale, rotate and mirror elements

This needs the _Enable element transforms_ setting. The selection then has handles.

**To scale**, drag a handle. While you drag, you can hold:

* **Shift**, to keep the proportions;
* **Alt**, to scale from the center to both sides;
* **Ctrl**, for finer control.

On Linux, some desktops use Alt+drag to move windows. If yours does, choose another key for that in the settings of your system.

**To rotate**, click the selected elements, and then drag a handle at a corner. While you drag, you can hold:

* **Ctrl**, to rotate in steps of the snap angle;
* **Shift**, to keep the opposite corner in place.

**To mirror**, press Alt+M (horizontally) or Ctrl+M<!-- macos: ⇧⌘M --> (vertically). While you are rotating, use H and V instead.

## Hide elements

Hide elements for a while to work on what is under them. Ctrl+H<!-- macos: ⇧⌘H --> does one of two things:

* **With elements selected**, it hides them. The button is _Hide selected elements_.
* **With nothing selected**, it shows all the hidden elements again. The button is _Show all hidden elements_.

Hidden elements aren't drawn, and can't be clicked. They stay in the file, and are shown again when you reopen it.

This isn't the `visibility` option, which hides elements on the map made by Therion.

## Search and select

This finds elements of the active scrap by their characteristics, such as all the points of a type.

1. Click ![Search button](assets/help/images/buttonSearch.png "Search and select") in the top right corner.
2. Check _Points_, _Lines_ or _Areas_. You can check more than one.
3. Choose the criteria. The bottom of the dialog shows how many elements match.
4. Click _Set selection_, to select only these elements. Or use _Add to selection_ or _Remove from selection_.

_Reset_ clears the criteria. _Cancel_ closes the dialog, and the selection doesn't change.

### Criteria

* _All_: every element of that kind. It turns off the other criteria.
* _By ID_: the ID has the text you type. Uppercase and lowercase are the same.
* _By type_: one or more types. Unknown types found in the scrap are listed too.
* _By subtype_: one or more subtypes. You can also type one that isn't listed. For points and lines only.
* _By option_: the element has an option (_Set_) or doesn't (_Unset_). _Undefined_ ignores the option.
* _By line segment option_: the same, for the options of the line segments. With _Set_, at least one line segment has the option. With _Unset_, none has it. For lines only.

An element must match **all** the criteria chosen for its kind. The results of _Points_, _Lines_ and _Areas_ are added together.

## Snap

With snap, what you draw or move jumps to nearby targets, such as a station or a line point. To turn it off for the moment, hold Shift while you drag.

**To turn all snapping off or on**, press Shift+S, also while you draw a line. It changes in all the files, and stays so after you restart Mapiah. The targets you chose are kept. While it is off, the _Snap_ button is gray.

_Enable snap_, at the top of the snap options and in the settings, does the same.

Click ![Snap button](assets/help/images/buttonSnap.png "Snap") in the top right corner to choose the targets.

**Point snap** (choose one):

* _None_;
* _Points_: all the points;
* _Points by type_: only the points of the types you choose.

**Line point snap** (choose one):

* _None_;
* _Line points_: the line points of all the lines;
* _Line points by line type_: only those of the types of line you choose.

In both, _Snap to inactive scraps_ adds the targets of the inactive scraps that are visible.

**XVI file snap** (choose any number):

* _Grid lines_;
* _Grid line intersections_;
* _Shots_: the start and the end of each shot;
* _Sketch lines_: the line points of the sketch;
* _Stations_.

## Zoom and panning

**To zoom**, turn the mouse wheel, or rest the pointer on _Zoom options_ and click a button:

* ![Zoom in button](assets/help/images/buttonZoomIn.png "Zoom in") _Zoom in_ (=, + or Ctrl++).
* ![Zoom One to One button](assets/help/images/buttonZoomOneToOne.png "Zoom one to one") _Zoom 1:1_ (1 or Ctrl+0): one unit of the drawing is one screen pixel.
* ![Zoom to selection button](assets/help/images/buttonZoomSelection.png "Zoom to selection") _Zoom to selection_ (2): shows the selected elements.
* ![Zoom to scrap button](assets/help/images/buttonZoomScrap.png "Zoom to scrap") _Show scrap_ (3): shows the active scrap.
* ![Zoom to file button](assets/help/images/buttonZoomFile.png "Zoom to file") _Show file_ (4): shows the whole drawing.
* ![Draw zoom rectangle button](assets/help/images/buttonZoomSelectionWindow.png "Draw zoom rectangle") _Draw zoom rectangle_ (5): drag on the canvas to draw a rectangle, and the part of the drawing inside it is shown.
* ![Zoom out button](assets/help/images/buttonZoomOut.png "Zoom out") _Zoom out_ (-, _ or Ctrl+-).

**To pan**, drag with the right mouse button. To use the middle button (the wheel) instead, change the _Mouse button that pans the drawing_ setting. Ctrl+mouse wheel pans vertically, and Shift+mouse wheel pans horizontally.

### Type the zoom

1. Click the percentage at the right end of the status bar.
2. Type the new zoom, such as 150 or 12.5.
3. Press Enter, or click elsewhere. Esc cancels.

Like _Zoom 1:1_, this zooms around the selection or, with nothing selected, around the middle of the canvas.

### Go to the other end of a line

With a single line selected, press E, or click _Pan to other end of line_. The zoom doesn't change. Press it again to go back.

* With one end of the line on the screen, it centers the other end.
* With neither end on the screen, it centers the start of the line.
* With both on the screen, it does nothing.

An end very close to the edge of the screen counts as outside it.

### Use a trackpad

* **Pan**: drag with two fingers. The _Two-finger drag speed_ setting makes the drawing move more or less than your fingers. On macOS, the drawing keeps moving for a moment after a quick flick.
* **Zoom**: move the two fingers apart to zoom in, and together to zoom out. The zoom is around the selection, which stays in place on the screen. With nothing selected, it is around the middle of the canvas, wherever the pointer is.

One gesture can do both. The zoom only starts when the distance between your fingers changes a little, so that a simple drag doesn't zoom.

## Save

Press Ctrl+S to save the file, or Ctrl+Shift+S to save it under another name.

### Original file format

Mapiah keeps the original text of the file as much as possible. Lines you didn't change are saved as they were.

Even so, some things are corrected when the file is read, and the corrections are saved with it:

* **Area borders that don't exist** are removed: those whose ID no line of the file has.
* **Line options among the line points** move to the first line of the `line` command. Options of the line points stay where they are.
* **A subtype set before or on the first line point** becomes the subtype of the line.
* **Settings found further down** move up to the settings at the top of the file.

The settings at the top go from the `encoding` line to the first element that isn't a setting, a comment or an empty line. Comments and empty lines between settings are kept. The settings that move up go before the last empty lines of this part. Nothing else moves.

### Junk lines

Junk lines are parts of the file that add nothing to the drawing:

* lines with fewer than two line points;
* areas without a border;
* repeated line points: consecutive line points at the same place.

Mapiah deletes them when it reads the file. To keep them, turn on the _Keep junk lines_ setting before you open the file.

When they are kept, their text stays in the file, at the same place:

* **Lines and areas** don't appear on the canvas and can't be selected there. To see or change them, use the [text mode](#text-mode). Their IDs can't be given to other elements.
* **Repeated line points** usually appear as one point. If you move or delete this point, its repeated points are deleted from the file.

## Drawing order and element tree

The project tree also shows what is inside each `.th2` file: its scraps and, in each scrap, its points, lines and areas. You can use it to select elements and to choose what is drawn on top of what.

Click the arrow of a file to expand it. This opens no tab and changes nothing. Mapiah reads only the files you expand or open, and shows _Loading…_ meanwhile.

Comments, empty lines, settings, images and line points aren't shown in the tree. They stay where they are in the file.

### What the rows show

Each row shows, in this order:

* an icon, with a small preview of the type;
* the kind of element, its type and its subtype;
* in italics, the name of a station, or the text of a label or remark. Rest the pointer on it to see a text of several lines;
* the ID, if there is one.

The preview follows the _Visualization method_ setting. It depends only on the type and subtype, not on the shape, the options, the zoom or the symbol size. Lines and areas are drawn on a sample shape. An area's preview doesn't show the symbols of its border lines, and a label shows its point marker, not its text.

Scraps start collapsed. A collapsed scrap shows a selection icon when one of its elements is selected. To expand or collapse scraps with the keyboard:

* _Shift+K_: the active scrap;
* _Alt+Shift+K_: all the scraps of the active file.

These shortcuts do nothing while the tree is filtered.

The _Filter tree_ field also finds scraps and elements, by any text of their rows. It looks only in files that are already loaded and aren't broken.

Closing the tab of an expanded file keeps its elements in the tree, unless you chose _Don't save_ for its changes.

### Select elements in the tree

* **Click a point, line or area** to select it.
* **Click a scrap** to make it the active one.
* **Double-click an element** to also zoom to it.
* **Ctrl+click elements** to add them to the selection, or take them out.
* **Shift+click** to select from the last element clicked to this one.
* **Ctrl+click scraps** to select several, to reorder them. The active scrap doesn't change.

A selection can't have elements of different scraps.

Clicking a row opens the tab of its file, if needed. Right-clicking doesn't.

The canvas moves to show the selection, or the whole scrap. It pans only as far as needed, and zooms out only if the selection doesn't fit. Only a double-click zooms in.

**The tree follows the canvas**: the rows of the selected elements and of the active scrap are highlighted. The tree expands and scrolls to show the first one, and never collapses anything. A row hidden by the filter stays hidden.

To keep collapsed scraps collapsed, turn off the _Expand scraps of selected elements in the project tree_ setting.

### How the order works

As in Therion, **the top row is drawn on top of all the others**, and the last row is at the bottom. The rows are in the order of the file, as in XTherion.

**New elements** go right above the selected element. With nothing selected, they go above the last element drawn or pasted, so each one is on top of the one before.

To choose where new elements go, select the element they should be above, and then the drawing tool. Some special cases:

* With several elements selected, they go above the first one in the file.
* If the element was deleted, they go where it was.
* Right after you open a file or activate a scrap, they go on top of everything in the scrap.

**Areas**: the fill of an area is drawn together with its border line. To change where the fill is, move the row of the border line. Moving only the row of the area may change nothing on the canvas.

**On the map, Therion may use another order:**

* Inside a scrap, it first groups the symbols by their `-place` (`bottom`, `default`, `top`) and `-clip` options. The order of the file counts inside each group.
* Between scraps, it uses the order of the file only with `scrap-sort off` in the configuration file. By default, it uses the average height of their stations, with the highest on top.

The canvas always uses the order of the file. The only exception is the selection, which is drawn above the rest while it is selected.

### Change the order

You can change the order in three ways:

* **Drag** the selected rows to their new place.
* **Right-click** an element and choose _Bring forward_, _Send backward_, _Bring to front_ or _Send to back_. Points, lines and areas also have _Move to scrap_.
* **Use the keyboard**: Ctrl+] brings forward, Ctrl+[ sends backward, Ctrl+Shift+] brings to front and Ctrl+Shift+[ sends to back.

Page Up does the same as Ctrl+], and Page Down the same as Ctrl+[, also with Shift. They are easier on keyboards that need AltGr to type the brackets, such as the French one. On a keyboard without these keys, such as the one of a MacBook, use Fn with the up and down arrows.

Ctrl+Z undoes the change. If the file has no tab, one is opened. The order can't be changed in text mode (see [Text mode](#text-mode)).

**When you drag:**

* On an element, the upper half of the row means before it and the lower half means after it.
* On a scrap, elements go to its start or its end. Scraps go before or after it.
* On a file, the halves mean the start and the end of its list of scraps.
* A collapsed scrap expands if you wait on it. The tree scrolls when you get near its edge.
* You can't drag while the tree is filtered.

**Moves that aren't possible:**

* scraps and elements together;
* from one file to another;
* a move that would leave an area and one of its border lines in different scraps. An area takes its border lines with it.

The dragged rows show why a move isn't possible, and so do the disabled scraps in _Move to scrap_.

**With the keyboard**, the shortcuts act on the elements selected on the canvas, or on the scraps selected in the tree. The canvas must have the focus.

The right-click menus of files, scraps and elements can also create IDs (see [Create IDs](#create-ids)).

## Project text editor

Configuration and `.th` files open in text tabs. The editor colors the Therion commands, and can fold blocks to make the file easier to read.

When you pause typing, Mapiah reads the text again and updates the project tree. The file has unsaved changes while its text differs from the one on disk.

### Undo and revert

* _Ctrl+Z_ undoes and _Ctrl+Shift+Z_ redoes. The text that changed is selected. The _Undo_ and _Redo_ buttons of the editor's toolbar do the same.
* The _Revert unsaved changes_ button drops all the unsaved changes at once.

Undoing back to the saved text leaves the file without unsaved changes.

What you type without a pause is undone in one step. Each command is also one step, such as _Toggle comment_, a word inserted by autocomplete, or a replacement. So is a change that a project command makes to the file, such as _Fix station…_, even if the file wasn't open in a tab.

When a project command changed several files, such as _Rename station…_, Mapiah asks whether to undo it in all of them or only in this one. The help of the main page describes it, in _Undo a project command_.

Each file keeps its undo history while the project is open, even after you save the file or close its tab. Closing or refreshing the project clears it.

### Find and replace

**In the active file**, press _Ctrl+F_ or click the magnifying glass in the editor's toolbar. Mapiah searches when you pause typing, or at once when you press _Enter_.

**In all the files of the project**, press _Ctrl+Shift+F_ or click the magnifying glass at the top of the project tree. `.th2` files aren't searched. Esc goes back to the project tree.

To replace, click _Toggle replace_ at the start of the find bar. In the active file, you can use _Replace_ or _Replace all_. In all the files, only _Replace all_.

### Autocomplete

While you type, a list next to the cursor offers the words that fit there. Only words that start with what you typed are offered.

* _Enter_, _Tab_ or a click inserts the highlighted word.
* _Up_ and _Down_ move the highlight, and _Page Up_ and _Page Down_ move it a page.
* _Esc_ closes the list. A second _Esc_ closes the find bar.
* _Shift+Enter_ closes the list and breaks the line.
* _Ctrl+Space<!-- macos: ⌥Esc -->_ opens the list at any time, even before you type anything.
* _Ctrl+Z_ undoes an inserted word in one step.

Typing a space, scrolling or moving the cursor elsewhere also closes the list. After a command or option whose next word has suggestions, such as `data` or `-format`, it opens again for that word.

The _Autocomplete_ setting can make the list open only with _Ctrl+Space<!-- macos: ⌥Esc -->_, or never.

Autocomplete also works on `.th2` files in text mode (see [Text mode](#text-mode)).

#### Commands, options and values

The list offers:

* the commands of the block the cursor is in, with the `end…` that closes the block first;
* the options of a command, after `-`;
* the values an option takes;
* the values of arguments, such as the styles and readings of `data`, `units`, `flags`, or the types and formats of `export`.

#### Names from the project

The list also offers names, as Mapiah last read them from the project:

* **After `input` and `source`**: the files and folders next to the file, with `.th`, `.th2` and `thconfig` files first. Type a folder, such as `caves/`, to list what is in it. Files can take a moment to show.
* **After `select` and `unselect`**: surveys, maps and scraps, by full name, such as `first.main` or `s1@first.main`.
* **After `equate`**: stations, named from the survey the cursor is in, such as `3@deep`.
* **After `join`**: scraps, lines and points, named in the same way.
* **After `fix`, `station`, `extend` and `mark`, inside a `centreline`**: the stations of its data lines and of the project.
* **Inside a `map` block**: maps and scraps.
* **After `-layout`**: layouts.

For `join`, the list follows what Therion accepts:

* Only lines and points with an ID are offered, as a `join` can't name the others.
* After a scrap, only scraps are offered. After a line or a point, only lines and points are.
* Each line is followed by its first point (`:0`), its last point (`:end`) and its marks. First and last are in the order of the file. Type `:` after the line's name to list them again.

#### Block ends

Inserting a word that opens a block also adds the `end…` that closes it, below an empty line. The cursor stays after the word. This works for words such as `survey`, `centreline`, `map`, `scrap`, `surface`, `layout` and `code`.

No `end…` is added when the block is already closed below. `source` doesn't get one either, since it mostly names a file.

_Ctrl+Z_ removes the word and its `end…` together. To turn block ends off, use the _Autocomplete adds block ends_ setting.

### Comment lines

Press _Ctrl+/_, or choose _Toggle comment_ in the text's right-click menu, to comment or uncomment the selected lines. Without a selection, it acts on the line of the cursor.

* If all the lines are commented, each one loses its first `#`.
* Otherwise, each one gets a `#` at its start. A line that was already commented gets a second one.

One _Ctrl+Z_ undoes it.

Some details:

* The whole line is commented, even if only part of it is selected.
* A selection that ends at the start of a line doesn't include that line.
* Lines that are empty, or have only spaces or tabs, are left as they are.
* Only a `#` at the very start of the line counts. A line such as `  # note` isn't taken as commented.

The command isn't offered when the text can't be edited, or when all the lines are empty.

### Problems in the text

A dot in the margin, next to the line number, marks a line with a problem. Rest the pointer on the dot or on the number to read the messages.

The problems come from two places:

* **Mapiah** finds them when it reads the file, and again as you edit.
* **Therion** reports them when it runs.

Both are also shown in the project tree. To go to a problem, click it: the file opens at its line. Some problems reported by Therion have no file or line. They are only in the output of the run.

### Overview ruler

The narrow strip at the right edge of the text stands for the whole file, from the first line at the top to the last at the bottom. Click or drag on it to scroll the text there. The shaded box is the part you see on the screen.

Colored dashes show where things are:

* on the left, the changes since the file was last saved: **green** for added lines, **blue** for modified lines, and a thin **red** line where lines were removed;
* in the middle, **orange** for matches, while the find bar is open, and **gray** for selected lines. The current match is darker;
* on the right, lines with problems, in the color of their dots in the margin: **red** for errors, **amber** for warnings and **blue** for information.

The same colors mark the lines themselves, in a stripe between the line numbers and the text. Problems have only their dot there. Where marks overlap in the stripe, the selection is on top, then the matches and the changes.

## Text mode

You can edit a `.th2` file as text, in its own tab.

1. Click _Text_ in the top right corner of the canvas, or press F2.
2. Edit the text.
3. Click _Canvas_, or press F2, to go back to the drawing.

Going back applies your changes to the drawing. Saving in text mode applies them too.

The buttons of the canvas and the status bar are hidden in text mode.

### If the text has problems

A text with problems is never applied or saved. The lines are marked, and Mapiah lets you choose:

* _Keep editing_, to fix them;
* _Discard text changes_, to go back to the canvas with the file as it was. This button is also in the toolbar of the text.

Besides the errors of [broken files](#broken-files), these are problems too: a character that the file's encoding doesn't have, and text Mapiah can't read.

### Markers

Other markers appear while you edit. They don't stop the text from being applied.

**Information markers** show what saving will change:

* lines that will be rewritten;
* junk lines that will be deleted, unless the _Keep junk lines_ setting is on;
* settings that will move up to the top of the file, and to which line;
* lines or line endings that will be added.

**Warning markers** show the lines that Therion reads in another way (see [Files with warnings](#files-with-warnings)).

### Cursor and selection

The cursor starts at the first selected element or, with nothing selected, at the active scrap. The text scrolls to show that line, with up to 5 lines before and after it.

When you go back to the canvas, the line of the cursor says what is selected:

* a point, line or area: that element;
* a line point: that point, with the line open for editing;
* a scrap: nothing, but the scrap becomes the active one;
* a line outside the scraps: nothing.

The canvas moves to show the selection. It zooms out only if the selection doesn't fit.

### Undo and save

* **In text mode**, Ctrl+Z and Ctrl+Shift+Z undo and redo your edits to the text one at a time, as in the [project text editor](#undo-and-revert).
* **When there are no more edits to undo**, Ctrl+Z goes on to the changes made on the canvas before them, and the text follows.
* **Back on the canvas**, they go through your edits to the text one at a time too.

The _Undo_ and _Redo_ buttons of the text editor's toolbar do the same.

On the canvas, a step can lead to a text with errors, such as a line you hadn't finished typing. Mapiah then shows the text instead of the drawing, at the line that changed and with the errors marked. Keep undoing or redoing: the drawing comes back as soon as the text has no errors.

If you type in that text, you stay in text mode until you leave it.

If you undo some edits and then type, the undone edits are dropped, as in the project text editor. If you had also undone changes made on the canvas, nothing is dropped.

The undo history is kept when you save, and when you leave text mode and enter it again.

_Save as_ checks the text before asking for the name. If you cancel, nothing changes.

After a save, an undo or a redo, Mapiah may be unable to open the text again. It then goes back to the canvas and shows a message. Nothing is lost: press F2 to open the text.

### Find, comment and other tools

These work as in the [project text editor](#project-text-editor):

* **Find** (Ctrl+F) and **replace** (Ctrl+H<!-- macos: ⌥⌘F -->). F3<!-- macos: ⌘G --> goes to the next match, and Shift+F3<!-- macos: ⇧⌘G --> to the previous one. The search in all the files doesn't include `.th2` files.
* **Toggle comment** (Ctrl+/). Uncommenting a `##XTHERION##` line leaves `#XTHERION##`, which XTherion no longer reads.
* **Overview ruler**. The changed lines are those that differ from the file as last saved. They include the changes made on the canvas and by commands such as _Rename station…_. In a drawing never saved, they are those changed since you entered text mode.

### Autocomplete in text mode

It works as in the project text editor (see [Autocomplete](#autocomplete)), and offers what fits in a `.th2` file:

* **Outside a scrap**: `scrap`, `join` and `encoding`.
* **In a scrap**: `point`, `line`, `area` and `join`.
* **Types**: the types of points, lines and areas. After `type:`, their subtypes, as in `wall:blocks`.
* **Options**: after `-`, the options for that type that aren't on the line yet, and then their values.
* **In a `line` block**: the line point options for that type, such as `smooth`, `l-size` or `altitude`, and their values.
* **In an `area` block**: the IDs of the lines of the scrap that the area doesn't have yet.
* **Stations**: after `-name` in a `station` point, and after `-from` in an `extra` point.
* **Scraps**: after `-scrap` in a `section` point.
* **After `join`**: the same as in a `.th` file, including the elements of the text you are editing.

`scrap`, `line` and `area` also get the `end…` that closes them.

Stations and scraps are named from the survey that reads the file. Coordinates aren't offered.

### The project tree in text mode

* **Click a row** to move the cursor to that element or scrap. The selection of the canvas and the active scrap don't change.
* _Copy_, in the right-click menu of an element, copies its text, for you to paste. The ID is copied too. If you paste it in the same file, change the ID, as it can't be repeated.
* **The visibility of scraps** can be changed, as on the canvas.

These are disabled: dragging, changing the order, _Move to scrap_, _Cut_, _Duplicate_, _Delete_, _Add scrap_, _Options…_ and the _File properties_ button of the tab. Go back to the canvas to use them.

To change the encoding, edit the `encoding` line.

### Details

* **Settings of the file**: settings found further down move up to the ones at the top of the file. The comments and empty lines between these are kept. This also happens when you save from the canvas (see [Original file format](#original-file-format)).
* **Line endings**: a file that has a carriage return without a line feed can't be opened in text mode. Fix its line endings in another editor and reload it.
* **Images**: if an image is being inserted, Mapiah waits for it before entering text mode.
* While Mapiah applies or saves the text, clicks on the project tree are ignored and autocomplete offers nothing.

## Broken files

A `.th2` file is broken when it has errors that keep Mapiah from showing it on the canvas. Its elements aren't shown in the tree either, until you fix it.

Examples of errors:

* a point, line or area outside a scrap;
* a scrap inside another scrap;
* an `endscrap` without an open scrap, or a missing `endline`, `endarea` or `endscrap`;
* an area border that doesn't name a valid line;
* a repeated ID: two elements or scraps of the file with the same one;
* a malformed command, an unknown command or an unknown option.

An unknown type of point, line or area isn't an error.

### Find the errors

* **In the project tree**, a badge on the file shows the number of errors. Rest the pointer on it to see the first ones.
* **In a tab**, a page lists all the errors, with the number and the text of each line. _Details_ shows the original message, which is useful when you report a problem. _Copy path_ copies the path of the file.

### Fix the file in Mapiah

1. Open the file.
2. Click _Edit as text_, or press F2. The cursor goes to the first error.
3. Fix the marked lines.
4. Save the file.

The canvas is available as soon as the text has no errors and is applied, which happens when you save or leave text mode. Undo can't bring the broken file back after that.

If you leave text mode without saving, the fix is an unsaved change.

If you leave text mode (with _Leave text mode_ or F2) while there still are errors, what happens depends on the text:

* If you changed it, Mapiah says that it can't be applied, and lets you keep editing or discard the changes.
* If you didn't, the page with the errors comes back.

A file that can't be read as text, or that isn't valid in its encoding, can't be opened this way. A message says what to fix.

### Fix the file in another program

1. Fix the file in the other program and save it.
2. In Mapiah, click _Reload_ on the page of the file, or right-click its row in the project tree and choose _Reload_.

If the file has unsaved changes in Mapiah, it asks first. _Save_ saves them and reloads, _Don't save_ drops them and reloads, and _Cancel_ doesn't reload.

_Reload_ in the project tree is also there for a file that couldn't be loaded for another reason.

### Broken files and Therion

Therion may fail because of a broken file. The _Run Therion_ dialog warns you about the broken files of the project, but the run still starts.

Therion reads the files from disk, so a fix that isn't saved yet doesn't count. The warning marks it "(fix not saved)".

The warning is only about files Mapiah has loaded. If you save a fix under a new name with _Save as_, the original file is still broken, and Mapiah may not warn you about it.

### Files with warnings

Some lines are fine for Mapiah, but Therion reads them in another way and usually reports an error. They don't make the file broken. Mapiah warns you about them:

* **In the project tree**, a warning badge shows the number of these lines. Rest the pointer on it to see the first ones.
* **In text mode**, each line has a warning marker.

The warnings are updated as you edit. To open files with warnings straight in text mode, turn on the _Open files with warnings in text mode_ setting.

These lines get a warning:

* **A `#` inside a word**, as in `point 1 2 station#x`. For Therion, it doesn't start a comment.
* **A `#` where a value should be**, as in `-text #b`. For Therion, it starts a comment, so `-text` has no value.
* **A non-breaking space**, or another special space, between two words. Therion reads them as one word.
* **A double quote in the name of a station or scrap**, as in `-name "c""d"`. Therion refuses it.
* **An ID on `endscrap` that isn't its scrap's**, or that has other characters than letters without accents, digits, `_`, `/` and `-`, as in `endscrap x.s`. Therion refuses it, even when `scrap x.s` is right. The ID can be left out: `endscrap`.
* **A command or an option that isn't in lowercase**, as in `POINT 1 2 station`, `-Text` or `Smooth off`. The same goes for the values of options such as `-align`, `-clip` or `smooth`, as in `-align TOP`.
