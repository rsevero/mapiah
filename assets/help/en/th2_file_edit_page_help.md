<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
This is where all TH2 file editing is done.

_Note: Mapiah treats the Ctrl and Meta (Command on macOS) keys as interchangeable. Shortcut mentions below use "Ctrl" for brevity._

## Index
- [Index](#index)
- [Top bar](#top-bar)
- [File tabs](#file-tabs)
  - [Tabs in windows of their own](#tabs-in-windows-of-their-own)
- [Project text editor](#project-text-editor)
  - [Undo and revert](#undo-and-revert)
  - [Find and replace](#find-and-replace)
  - [Autocomplete](#autocomplete)
  - [Comment lines](#comment-lines)
  - [Problems in the text](#problems-in-the-text)
  - [Overview ruler](#overview-ruler)
- [Drawing order and element tree](#drawing-order-and-element-tree)
  - [What the rows show](#what-the-rows-show)
  - [Select elements in the tree](#select-elements-in-the-tree)
  - [How the order works](#how-the-order-works)
  - [Change the order](#change-the-order)
- [Broken files](#broken-files)
  - [Find the errors](#find-the-errors)
  - [Fix the file in Mapiah](#fix-the-file-in-mapiah)
  - [Fix the file in another program](#fix-the-file-in-another-program)
  - [Broken files and Therion](#broken-files-and-therion)
  - [Files with warnings](#files-with-warnings)
- [Text mode](#text-mode)
  - [If the text has problems](#if-the-text-has-problems)
  - [Markers](#markers)
  - [Cursor and selection](#cursor-and-selection)
  - [Undo and save](#undo-and-save)
  - [Find, comment and other tools](#find-comment-and-other-tools)
  - [Autocomplete in text mode](#autocomplete-in-text-mode)
  - [The project tree in text mode](#the-project-tree-in-text-mode)
  - [Details](#details)
- [Edit window](#edit-window)
  - [Top right corner](#top-right-corner)
  - [Bottom right corner](#bottom-right-corner)
  - [Loupe](#loupe)
- [Drawing lines](#drawing-lines)
  - [Map connection](#map-connection)
- [Selecting elements](#selecting-elements)
- [Element operations](#element-operations)
  - [Copy and paste](#copy-and-paste)
  - [Cut](#cut)
  - [Duplicate](#duplicate)
  - [Create IDs](#create-ids)
- [Element options](#element-options)
  - [Options in a window of their own](#options-in-a-window-of-their-own)
- [Default options](#default-options)
- [Save](#save)
  - [Original file format](#original-file-format)
- [Images](#images)
  - [Image visibility](#image-visibility)
  - [Image transform mode](#image-transform-mode)
  - [Image moving](#image-moving)
  - [Image scaling](#image-scaling)
  - [Image rotation](#image-rotation)
  - [Grid visibility](#grid-visibility)
  - [Passage outlines](#passage-outlines)
  - [Image reordering](#image-reordering)
- [Drag modifiers](#drag-modifiers)
  - [Selected elements](#selected-elements)
  - [Single-line end/control points](#single-line-endcontrol-points)
- [Scraps](#scraps)
  - [Scrap visibility](#scrap-visibility)
  - [Scrap reordering](#scrap-reordering)
- [Simplify lines](#simplify-lines)
  - [Simplification methods](#simplification-methods)
  - [Bézier curve line segments](#bézier-curve-line-segments)
  - [Mixed line segments](#mixed-line-segments)
  - [Straight line segments](#straight-line-segments)
- [Convert line segments](#convert-line-segments)
- [Split line at selected points](#split-line-at-selected-points)
- [Split lines at crossings](#split-lines-at-crossings)
- [Join lines at coinciding extremities](#join-lines-at-coinciding-extremities)
- [Join](#join)
- [Merge areas](#merge-areas)
- [Hide elements](#hide-elements)
- [Search and select](#search-and-select)
- [Snap](#snap)
- [Zoom and panning](#zoom-and-panning)

## Top bar

* ![Save icon](assets/help/images/iconSave.png "Save") _Save_ (Ctrl+S): saves the file of the active tab. It is enabled only when there are changes to save.
* ![Save as icon](assets/help/images/iconSaveAs.png "Save as") _Save as_ (Shift+Ctrl+S): saves the active file under another name.
* _Save all_ (Ctrl+Alt+S): saves every file with unsaved changes. It is shown only while there are any.
* ![Run Therion icon](assets/help/images/iconRunTherion.png "Run Therion") _Run Therion_ (T): runs Therion on the open project. It is disabled without a project that has a configuration file, and while the active tab is a file outside the project.
* ![Settings icon](assets/help/images/iconSettings.png "Settings") _Settings_: opens Mapiah's settings.
* ![Keyboard shortcuts icon](assets/help/images/iconKeyboardShortcuts.png "Keyboard shortcuts") _Keyboard Shortcuts_ (Ctrl+K): shows the shortcuts.
* ![Help icon](assets/help/images/iconHelp.png "Help") _Help_ (F1): shows this dialog.
* ![About icon](assets/help/images/iconAbout.png "About Mapiah") _About Mapiah_: shows Mapiah's version and other information.

In a narrow window, all of these are in the _More actions_ menu.

To open a project or a file, press Ctrl+O. With no project open, you can also use the buttons of the project tree.

## File tabs

Each open file has a tab at the top of the window. The active one is highlighted.

* **Switch to a file**: click its tab. Each file keeps its state, so you can go from one to another without losing your work.
* **Close a file**: click the **X** of its tab.
* **Change the encoding of a `.th2` file**: click the _File properties_ button of its tab.
* **Scroll the tabs**: drag them sideways, when there are too many to fit.
* **See the full path of a file**: rest the pointer on its name.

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

## Project text editor

Configuration and `.th` files open in text tabs. The editor colors the Therion commands, and can fold blocks to make the file easier to read.

When you pause typing, Mapiah reads the text again and updates the project tree. The file has unsaved changes while its text differs from the one on disk.

### Undo and revert

* _Ctrl+Z_ undoes and _Ctrl+Shift+Z_ redoes. The text that changed is selected. The _Undo_ and _Redo_ buttons of the editor's toolbar do the same.
* The _Revert unsaved changes_ button drops all the unsaved changes at once.

Undoing back to the saved text leaves the file without unsaved changes.

What you type without a pause is undone in one step. Each command is also one step, such as _Toggle comment_, a word inserted by autocomplete, or a replacement. So is a change that a project command makes to the file, such as _Fix station…_, even if the file wasn't open in a tab.

Each file keeps its undo history while the project is open, even after you save the file or close its tab. Closing or refreshing the project clears it.

### Find and replace

**In the active file**, press _Ctrl+F_ or click the magnifying glass in the editor's toolbar. Mapiah searches when you pause typing, or at once when you press _Enter_.

**In all the files of the project**, press _Ctrl+Shift+F_ or click the magnifying glass at the top of the project tree. `.th2` files aren't searched.

To replace, click _Toggle replace_ at the start of the find bar. In the active file, you can use _Replace_ or _Replace All_. In all the files, only _Replace All_.

### Autocomplete

While you type, a list next to the cursor offers the words that fit there. Only words that start with what you typed are offered.

* _Enter_, _Tab_ or a click inserts the highlighted word.
* _Up_ and _Down_ move the highlight, and _Page Up_ and _Page Down_ move it a page.
* _Esc_ closes the list. A second _Esc_ closes the find bar.
* _Shift+Enter_ closes the list and breaks the line.
* _Ctrl+Space_ opens the list at any time, even before you type anything.
* _Ctrl+Z_ undoes an inserted word in one step.

Typing a space, scrolling or moving the cursor elsewhere also closes the list. After a command or option whose next word has suggestions, such as `data` or `-format`, it opens again for that word.

The _Autocomplete_ setting can make the list open only with _Ctrl+Space_, or never.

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

* **purple**: lines changed since the file was last saved. A thin line shows where lines were removed;
* **gray**: selected lines;
* **teal**: matches, while the find bar is open. The current one is darker;
* **the color of the dots in the margin**: lines with problems.

Where they overlap, problems are on top, then the selection, the matches and the changes.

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

## Broken files

A `.th2` file is broken when it has errors that keep Mapiah from showing it on the canvas. Its elements aren't shown in the tree either, until you fix it.

Examples of errors:

* a point, line or area outside a scrap;
* a scrap inside another scrap;
* an `endscrap` without an open scrap, or a missing `endline`, `endarea` or `endscrap`;
* an area border that doesn't name a valid line;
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
* **A command or an option that isn't in lowercase**, as in `POINT 1 2 station`, `-Text` or `Smooth off`. The same goes for the values of options such as `-align`, `-clip` or `smooth`, as in `-align TOP`.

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

Besides the errors of [broken files](#broken-files), these are problems too: a repeated ID, a character that the file's encoding doesn't have, and text Mapiah can't read.

### Markers

Other markers appear while you edit. They don't stop the text from being applied.

**Information markers** show what saving will change:

* lines that will be rewritten or removed, such as repeated line points, lines with fewer than two points and areas without a border;
* settings that will move up to the top of the file, and to which line;
* lines or line endings that will be added.

**Warning markers** show the lines that Therion reads in another way (see [Files with warnings](#files-with-warnings)).

### Cursor and selection

The cursor starts at the first selected element or, with nothing selected, at the active scrap.

When you go back to the canvas, the line of the cursor says what is selected:

* a point, line or area: that element;
* a line point: that point, with the line open for editing;
* a scrap: nothing, but the scrap becomes the active one;
* a line outside the scraps: nothing.

The canvas moves to show the selection. It zooms out only if the selection doesn't fit.

### Undo and save

* **Before you edit the text**, Ctrl+Z and Ctrl+Shift+Z undo and redo the changes made on the canvas, and the text follows.
* **After your first edit**, they act only on the text, as in the [project text editor](#undo-and-revert).
* **Back on the canvas**, all your edits to the text are undone in one step. The changes made on the canvas before them can be undone too.

The undo history of the text starts again each time you enter text mode, and each time you save.

_Save as_ checks the text before asking for the name. If you cancel, nothing changes.

After a save, an undo or a redo, Mapiah may be unable to open the text again. It then goes back to the canvas and shows a message. Nothing is lost: press F2 to open the text.

### Find, comment and other tools

These work as in the [project text editor](#project-text-editor):

* **Find and replace** (Ctrl+F). The search in all the files doesn't include `.th2` files.
* **Toggle comment** (Ctrl+/). Uncommenting a `##XTHERION##` line leaves `#XTHERION##`, which XTherion no longer reads.
* **Overview ruler**. The changed lines are those that differ from the text when you entered text mode or last saved.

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

## Edit window

### Top right corner
The buttons are in two rows. First row:
* ![Search button](assets/help/images/buttonSearch.png "Search")  _Search_: opens the search and select dialog. (See [Search and select](#search-and-select))
* ![Delete button](assets/help/images/buttonDelete.png "Delete")  _Delete_: deletes the currently selected elements. Only enabled if there is at least one element selected. (Delete/Backspace)
* ![Undo button](assets/help/images/buttonUndo.png "Undo")  _Undo_: undoes the last executed edit operation. Only enabled if there is at least one edit operation to be undone. (Ctrl+Z)
* ![Redo button](assets/help/images/buttonRedo.png "Redo")  _Redo_: redoes the last undone edit operation. Only enabled if there is at least one edit operation to be redone. (Ctrl+Shift+Z)

Second row, with the view and editing aids:
* _Text_: shows the file as text (see [Text mode](#text-mode)). (F2)
* ![Loupe button](assets/help/images/buttonLoupe.png "Loupe")  _Loupe_: turns the loupe (magnifier) on and off. (See [Loupe](#loupe)) (Ctrl+Alt+Z)
* _Direction ticks_: turns on and off the direction ticks on lines that aren't selected, the same as the _Show direction ticks on non-selected lines_ setting. Drawn pressed while they are on. (Ctrl+Alt+R)
* ![Snap button](assets/help/images/buttonSnap.png "Snap")  _Snap_: toggles the snap window where the snap options are presented.
* _Default options_: opens the default options overlay window where default option values can be set for new points, lines, and areas. (O with no elements selected)

In case there are available redoes when a new edit operation is performed, the redo stack is migrated to the undo stack making redoes still accessible.

### Bottom right corner
* ![Images button](assets/help/images/buttonImages.png "Images")  _Images_: opens the images options overlay window. Shows all images inserted in the current file. Each image row has a visibility checkbox, a grid visibility checkbox (XVI images only), a delete button, and a drag handle for reordering. Also presents an "Add Image (I)" button. (Alt+I)
* ![Select element button](assets/help/images/buttonSelectElement.png "Select element")  _Select element_: allows you to select elements in the TH2 file. (C)
* ![Line edit button](assets/help/images/buttonLineEdit.png "Line edit")  _Line edit_: allows you to edit individual lines in the TH2 file. (N)
  * Double-clicking a line or one of its visible line segments while using the _Select element_ tool also enters _Line edit_ mode for that line.
  * Press _Esc_ to deselect the selected line points; with no line point selected, _Esc_ leaves _Line edit_ mode, and the line stays selected.
  * Drag a Bézier curve line segment by a point on the curve itself to bend it: the end points stay in place and the point you grabbed follows the cursor. Smooth junctions stay smooth. Afterwards, the segment's end points are selected. Hold _Ctrl_ while dragging to constrain the move to the dominant horizontal or vertical direction, or _Shift_ to temporarily disable snapping. Dragging a straight line segment still draws a selection window.
* ![Add element button](assets/help/images/buttonAddElement.png "Add element")  _Add element_: allows you to add new elements to the TH2 file. On mouse over the following buttons are shown:
  * ![Add point button](assets/help/images/buttonAddPoint.png "Add point")  _Add point_: adds a new point to the TH2 file. (P)
  * ![Add line button](assets/help/images/buttonAddLine.png "Add line")  _Add line_: adds a new line to the TH2 file. (L)
  * ![Add freehand line button](assets/help/images/buttonAddFreehandLine.png "Add freehand line")  _Add freehand line_: draws a new line by dragging the pointer; the stroke is simplified and stored as a series of straight segments. (F)
  * ![Add area button](assets/help/images/buttonAddArea.png "Add area")  _Add area_: adds a new area to the TH2 file. (A)
* ![Zoom options button](assets/help/images/buttonZoomOptions.png "Zoom options")  _Zoom options_: presents the zoom options. On mouse over the following buttons are shown:
  * ![Zoom in button](assets/help/images/buttonZoomIn.png "Zoom in")  _Zoom in_: zooms in the TH2 file view. (= or +)
  * ![Zoom One to One button](assets/help/images/buttonZoomOneToOne.png "Zoom one to one")  _Zoom one to one_: zooms the TH2 file view to show the elements at their original size, i.e., each TH2 point corresponding to a screen pixel. (1)
  * ![Zoom to selection button](assets/help/images/buttonZoomSelection.png "Zoom to selection")  _Zoom to selection_: zooms the TH2 file view to show the currently selected elements. (2)
  * ![Zoom to scrap button](assets/help/images/buttonZoomScrap.png "Zoom to scrap")  _Zoom to scrap_: zooms the TH2 file view to show the currently selected scrap. (3)
  * ![Zoom to file button](assets/help/images/buttonZoomFile.png "Zoom to file")  _Zoom to file_: zooms the TH2 file view to show all elements in the file. (4)
  * ![Zoom to selection window button](assets/help/images/buttonZoomSelectionWindow.png "Zoom to selection window")  _Zoom to selection window_: zooms the TH2 file view to show the window selected by the user with a mouse drag. (5)
  * ![Zoom out button](assets/help/images/buttonZoomOut.png "Zoom out")  _Zoom out_: zooms out the TH2 file view. (- or _)

### Loupe
While the mouse is over the drawing area, a loupe (magnifier) is displayed in the bottom left corner above the scale bar.  It shows the drawing enlarged around the mouse cursor. It follows the cursor as it moves around the canvas.

Drag the tab on its top edge to move it anywhere over the drawing area.  The loupe location is remembered from then on. Double clicking its tab puts it back in the corner. Clicks and drags over the magnifier act on the drawing underneath it.

**Ctrl+Alt+Z**, or the ![Loupe button](assets/help/images/buttonLoupe.png "Loupe") button in the top right corner, toggles it on and off. The settings _Show loupe_ and _Loupe magnification_, in the TH2 edit section of the settings, control it.

## Drawing lines
When drawing lines, each new segment is initially created as a straight line segment. To convert it to a Bézier Curve line segment, do not release the mouse button and drag. The mouse position will be treated as the position of the single control point of a quadratic Bézier Curve.

The exact drag behavior depends on the settings option "New line creation method". "Mapiah quadratic" keeps the current behavior described below and also lets you hold _Shift_ during the drag to constrain the control point to the nearest multiple of the configured snap angle relative to the shared node. "xTherion cubic smooth" uses the dragged position as the next segment's future control point, mirrors the current segment's other control point around the shared end point, and lets you hold _Ctrl_ while dragging to keep the mirrored control point at a fixed distance. While setting that control point in "xTherion cubic smooth" mode, you can also hold _Shift_ during the drag to constrain it to the nearest multiple of the configured snap angle relative to the shared node. This _Shift_ constraint can also be combined with _Alt_ in "xTherion cubic smooth" mode.

When drawing with either "Mapiah quadratic" or "xTherion cubic smooth", you can also hold _Shift_ while setting a node to constrain it to the nearest multiple of the configured snap angle relative to the previous node.

When drawing with "xTherion cubic smooth", you can also make the shared node a corner point by separating the two control points. Start dragging normally to define the current segment's control point at the shared end node. Then, without releasing the mouse button, hold _Alt_ and keep dragging to redefine only the next segment's future control point. This keeps the current segment handle fixed while changing the next one independently.

When drawing with either "Mapiah quadratic" or "xTherion cubic smooth", you can press _Backspace_ or _Delete_ to remove the last created node. If that was the only completed segment so far, Mapiah returns to the original start node so you can continue drawing from it.

When drawing with either "Mapiah quadratic" or "xTherion cubic smooth", you can press _Esc_ to delete the whole unfinished path and start a new one.

When drawing with either "Mapiah quadratic" or "xTherion cubic smooth", you can press _Shift+L_ to convert the last (unfinished) segment from a Bézier curve to a straight line, or _Shift+U_ to convert it from a straight line to a Bézier curve. When converting to a Bézier curve, the control points are placed at one-third and two-thirds of the segment chord.

While drawing a line, you can also move the last created node with the keyboard:
* Press an _Arrow_ key to move it by the configured nudge factor (`TH2Edit_NudgeFactor`), measured in canvas pixels
* Press _Shift+Arrow_ to move it by ten times the nudge factor
* Press _Alt+Arrow_ to move it by 1 screen pixel
* Press _Alt+Shift+Arrow_ to move it by 10 screen pixels

Bézier Curves on Therion (and Mapiah) are cubic curves, i.e., they have 2 control points for each segment. Just on line segment creation Mapiah pretends that the Bézier Curve being created is a quadratic Bézier Curve (with only one control point) so the user has flexibility to create the line segment.

Observe that despite the fact that Mapiah is simulating the existence of only one control point, an actual cubic Bézier Curve is being created with two control points as expected.

### Map connection
For selected X-Section points, on Ctrl+Alt+X, Mapiah searches for a scrap option that ends on "-xs-STATION" where STATION is the station where the x-section was created. It searches for a point type station with its name option set to STATION. If both are found, a line of type "map connection" is created between the x-section point and the station point.

## Selecting elements
To select an element, click on it with the _Select element_ tool active. To select multiple elements, hold the _Shift_ key while clicking on them. To deselect an element, hold the _Shift_ key while clicking on it. To select all elements, use the _Select all_ option on the _Select element_ tool or use the keyboard shortcut _Ctrl+A_.

It's also possible to select elements by dragging a selection window with the mouse. To do that, click and hold the left mouse button on an empty area of the canvas and drag the mouse. All elements that are fully or partially inside the selection window will be selected. To add elements to the selection, hold the _Shift_ key while dragging the selection window.

When clicking on a line that defines an area border, the behavior depends on which modifier keys are held:

1. **No modifier (or modifiers other than Ctrl+Shift)**: both the area and the line are candidates for selection. If exactly one is already selected the other is added; otherwise a "Multiple elements clicked" dialog is shown so you can choose which element(s) to add to the selection.
2. **Ctrl+click (without Alt or Shift)**: only border lines are added to the selection directly, without showing the dialog. If the area has more than one border line, the first click selects all of its border lines. Additional Ctrl clicks, while you keep Ctrl held, cycle through the same area's border lines in the order they appear in the area's `THAreaBorderTHIDs`, then return to selecting all border lines again.
3. **Ctrl+Alt+click (without Shift)**: only the area is added to the selection directly, without showing the dialog.

## Element operations

### Copy and paste
Selected elements can be copied to a clipboard and pasted into the current file or another open file.

**To copy selected elements:**
- Press _Ctrl+C_
- At least one element must be selected

- **To paste copied elements:**
- Press _Ctrl+V_
- Pasted elements appear in the current scrap
- All child elements (line segments, area borders, etc.) are automatically included in the paste
- THID references are automatically resolved to avoid conflicts: if a pasted element's THID already exists in the target file, a new unique THID is automatically generated
- Pasted elements become the new selection, making them ready for further editing or moving
- The paste operation can be undone with _Ctrl+Z_

**Cross-file pasting:**
When you have multiple files open in tabs, you can copy elements from one file and paste them into another file. Simply switch to the target file tab and press _Ctrl+V_.

### Cut
Selected elements can be cut (copied to clipboard and immediately removed from the file).

- **To cut selected elements:**
- Press _Ctrl+X_
- At least one element must be selected
- The elements are copied to the clipboard and then removed from the file
- The clipboard content can be pasted with _Ctrl+V_ into the same or another open file
- The cut operation can be undone with _Ctrl+Z_, which restores the elements to their original positions

### Duplicate
Selected elements can be quickly duplicated in place.

**To duplicate selected elements:**
- Press _Ctrl+D_
- All selected elements and their children are duplicated
- Duplicated elements appear at the same position as the originals
- The duplicate operation creates new unique IDs for all duplicated elements
- Duplicated elements become the new selection
- The duplicate operation can be undone with _Ctrl+Z_

### Create IDs
Gives a Therion id (`-id`) to every point, line and area that doesn't have one yet, so other Therion commands (area borders, `join`, map connections) can refer to them. Elements that already have an id keep it.

**Where to find it** (right-click in the project tree):
- On a `.th2` file row: _Create IDs for all elements_, for every scrap of the file, hidden scraps included
- On a scrap row: _Create IDs for elements_, for the selected scraps, or only the clicked scrap if it isn't selected
- On a point, line or area row: _Create IDs_, for the selected elements, or only the clicked element if it isn't selected

**The ids:**
- They are `<scrap id>-point<n>`, `<scrap id>-line<n>` or `<scrap id>-area<n>`, for example `cave-scrap1-line3`
- Each kind is numbered on its own, in file order, skipping ids already in the file
- The scrap's id at the start keeps them unique across the files of a survey: Therion resolves ids per survey, and scrap ids must already be unique there

**Notes:**
- A message says how many ids were created
- It is one step, undone with _Ctrl+Z_
- The entry is disabled when every element in its scope already has an id, in text mode and for broken files

## Element options
Right clicking on a selected element presents an overlay window with the options available for the currently selected elements. The element options window can also be opened by using the 'O' keyboard shortcut when there is at least one element selected.
The options available depend on the type of element selected.

Two options also have their own buttons, shown with the other buttons for the selected elements and in line edit:
* _Toggle border option_: turns the `border` option on and off on the selected slope lines. Selected lines of other types are left as they are. (B)
* _Toggle visibility option_: turns the `visibility` option off and on on the selected elements. (V)

To edit scrap options, right-click its row in the project sidebar and choose **Options…**.

The scrap _Sketch_ option sets the background images Therion draws under the scrap when the layout has `sketches on`. After choosing _Set_, every sketch of the scrap is listed with its filename and lower left corner coordinates, which can be edited directly; use _Remove sketch_ to delete one. _Add loaded image_ adds a sketch from a raster image already loaded in the file, filling in its filename and lower left corner coordinates. _Add from file…_ adds a sketch from an image file on disk; as that image isn't placed on the canvas, type in its lower left corner coordinates. Chosen files are stored relative to the TH2 file. Therion doesn't scale or rotate sketches, so a warning is shown when the loaded image is scaled or rotated in Mapiah.

### Options in a window of their own
In the Mapiah Multiwindow build, these windows always open in a window of their own, outside the drawing area:
* the options of elements, scraps and line segments, and the default options;
* the point, line and area types, and the line segment types;
* the images and the snap targets;
* the lists _Multiple elements clicked_ and _Multiple points clicked_, shown when a click hits more than one.

You can move such a window anywhere, including to another monitor. Drag its title to move it and its edges to resize it.

It opens where it would open in the drawing area. On Linux, the desktop chooses the place.

_Close_ or Esc closes it. It also closes by itself, such as when you click the drawing area.

Zoom, pan and undo keys pressed in it act on the drawing, but Delete and Backspace don't.

The choices of an option and the types opened from it open next to the clicked row.

The regular build and Linux X11 keep every option window in the drawing area.

## Default options

Default options are option values that are automatically applied to newly created points, lines, or areas of matching types. They are set once and reused across all subsequent element creations until changed or removed.

Open the default options overlay window by:
* Pressing 'O' with no elements selected, or
* Clicking the _Default options_ button (tune icon) in the top right corner.

The overlay window contains three tabs: **Points**, **Lines**, and **Areas**. Select the tab for the element category whose defaults you want to configure.

Within each tab, the available options work identically to the regular element options editor. Setting an option stores it as a default for the selected category. Unsetting an option removes it from the defaults.

Only options applicable to the specific type of the newly created element are applied. For example, if a default "clip" option is set for lines, it will only be applied when creating line types that support the "clip" option.

A **Reset** button at the top of the overlay clears all defaults for the currently shown tab. The button is disabled when no defaults are set for that category.

## Save

### Original file format
Mapiah preserves the original file formatting as much as possible when saving. However, some changes are made on file parsing that are reflected in the saved version even if the user did no editing at all:
* Consecutive line points with identical end points are merged into a single line point.
* Lines with zero or one line points are removed.
* Non-existent area border references are removed, i.e., the area mentions an area border ID but there is no line with the same ID on the file.
* Areas with no border references are removed.
* Line options defined in [LINE DATA] area are moved to the line definition. Not to be confused with line point options that are defined in [LINE DATA] area and are preserved there.
* Subtype options defined before the first line point or on the first one are transformed to line subtype.
* The settings section runs from the `encoding` line to the first element that isn't a setting, a comment or an empty line. Comments and empty lines between settings are kept. Settings found later in the file are moved up into the settings section, before its trailing empty lines; nothing else moves.

## Images
The images overlay window is opened with the ![Images button](assets/help/images/buttonImages.png "Images") button (Alt+I) in the bottom right corner. It lists all images (XVI survey backgrounds, raster images, and Mapiah-only SVG images) inserted in the current file.

SVG images are always stored as Mapiah-only image inserts. To import an SVG, the file must define either a `viewBox` or numeric `width` and `height`. If neither is available, Mapiah shows an import error and does not insert the image.

A _toggle all_ button appears above the list when images are present. Its tooltip and icon reflect what the button will do:
* _Hide all images_ (eye-off icon): shown when all images are visible; clicking hides all images.
* _Show all images_ (eye icon): shown when any image is hidden; clicking makes all images visible.

Each image row contains:
* A visibility checkbox to show or hide the image on the canvas
* A grid visibility checkbox (XVI images only) to show or hide the survey grid independently from the image itself
* The image filename
* An edit button to enter image transform mode on the canvas
* A reset button to restore image translation, scale, and rotation to their defaults
* A delete button to remove the image
* A drag handle (⣿) to reorder images

### Image visibility
Clicking the visibility checkbox toggles whether the image is displayed on the canvas. Hidden images are still stored in the file.

### Image transform mode
Click the edit button on an image row to enter image transform mode for that image. The image is outlined on the canvas with small black handles on the corners and on the middle of each side. Clicking the selected image again while transform mode is active switches to image rotation mode, where the corner handles become curved rotation handles and a pivot marker is shown.

While image transform mode is active:
* Drag the image itself to move it
* Drag any black handle to scale it
* Click the selected image to toggle between move/scale mode and rotate mode
* Press _Alt+M_ to mirror the image horizontally
* Press _Ctrl+M_ to mirror the image vertically
* Use the two mirror buttons shown on the left side of the canvas to trigger the same actions with the mouse
* Press _Esc_ to leave image transform mode

Click the reset button on an image row to set `xx`, `yy`, and the rotation angle back to `0`, `xScale` and `yScale` back to `1`, and image visibility and XVI grid visibility back to their default visible state. The reset keeps the XVI root unchanged.

### Image moving
In image transform mode, drag the image body to move the selected image.

Keyboard movement:
* Press an _Arrow_ key to move the selected image by the configured nudge factor (`TH2Edit_NudgeFactor`), measured in canvas pixels
* Press _Shift+Arrow_ to move by ten times the nudge factor
* Press _Alt+Arrow_ to move by 1 screen pixel
* Press _Alt+Shift+Arrow_ to move by 10 screen pixels

The following modifiers can be combined while moving:
* Hold _Alt_ and drag anywhere on the canvas to move the selected image without needing to start on the image body
* Hold _Ctrl_ while dragging to constrain the move to the dominant horizontal or vertical direction
* Hold _Shift_ while dragging to temporarily disable snapping

### Image scaling
In image transform mode, drag any black handle to scale the selected image.

You can also mirror the image instantly without dragging:
* Press _Alt+M_ to negate `xScale`
* Press _Ctrl+M_ to negate `yScale`
* The mirror actions are undoable with _Ctrl+Z_

Scaling modifiers:
* Hold _Ctrl_ while dragging a handle to preserve the image aspect ratio
* Hold _Shift_ while dragging a handle to scale symmetrically around the image center
* Hold _Alt_ while dragging a handle for finer, slower scaling

### Image rotation
While image transform mode is active, click the selected image to enter rotation mode. The corner handles change to curved rotation handles and a pivot marker appears.

In rotation mode:
* Drag a curved corner handle to rotate the image
* Drag the pivot marker to change the rotation center
* Hold _Ctrl_ while rotating to snap the angle to the configured snap angle
* Hold _Shift_ while rotating to keep the opposite corner fixed in place

For XVI images with an `xviRoot`, the pivot marker is shown but cannot be moved.

### Grid visibility
For XVI survey background images, a second checkbox controls whether the survey grid is displayed. Hiding the grid leaves the shots, passage outlines, stations, and sketch lines visible while removing the grid lines from the canvas. The grid visibility state is saved with the session.

### Passage outlines
XVI images show the outline of the passage around each shot that has left, right, up and down dimensions. The outlines are light gray, under the shots.

### Image reordering
Click and drag the drag handle (⣿) of any image row to change its position in the list. The order of images in this list determines the rendering order on the canvas: images listed earlier are drawn below images listed later. Reordering is undoable with _Ctrl+Z_.

While dragging:
* The dragged row disappears from the list and a semi-transparent preview of it follows the cursor.
* A colored bar appears above the row where the dragged image will be inserted when released.

## Drag modifiers
Mapiah uses the same movement modifiers for background images, selected elements, and selected end/control points in single-line edit mode. These modifiers can be combined.

### Selected elements
When one or more elements are selected in selection mode:
* Press an _Arrow_ key to move the selected elements by the configured nudge factor (`TH2Edit_NudgeFactor`), measured in canvas pixels
* Press _Shift+Arrow_ to move by ten times the nudge factor
* Press _Alt+Arrow_ to move by 1 screen pixel
* Press _Alt+Shift+Arrow_ to move by 10 screen pixels
* Drag the selected elements to move them normally
* Hold _Alt_ and drag anywhere on the canvas to move the current selection without changing the selection
* Hold _Ctrl_ while dragging to constrain the move to the dominant horizontal or vertical direction
* Hold _Shift_ while dragging to temporarily disable snapping

If the `TH2Edit_EnableElementTransforms` setting is enabled, the current selection also supports scaling, rotation, and mirroring:
* Drag any selection handle to scale the selected elements
* Hold _Ctrl_ while dragging a selection handle to preserve the current aspect ratio
* Hold _Shift_ while dragging a selection handle to scale symmetrically around the selection center
* Hold _Alt_ while dragging a selection handle for finer, slower scaling
* Click the selected elements to switch from normal selection mode to element rotation mode
* In element rotation mode, drag a corner selection handle to rotate the selection
* Hold _Ctrl_ while rotating to snap the angle to the configured snap angle
* Hold _Shift_ while rotating to keep the opposite corner fixed in place
* Press _Alt+M_ to mirror the selection horizontally
* Press _Ctrl+M_ to mirror the selection vertically

### Single-line end/control points
When one or more end/control points are selected in line edit mode:
* Press an _Arrow_ key to move the selected point or points by the configured nudge factor (`TH2Edit_NudgeFactor`), measured in canvas pixels
* Press _Shift+Arrow_ to move by ten times the nudge factor
* Press _Alt+Arrow_ to move by 1 screen pixel
* Press _Alt+Shift+Arrow_ to move by 10 screen pixels
* Drag the selected point or points to move them normally
* Hold _Alt_ and drag anywhere on the canvas to move the current point selection without changing the selection
* Hold _Ctrl_ while dragging to constrain the move to the dominant horizontal or vertical direction
* Hold _Shift_ while dragging to temporarily disable snapping

## Scraps
The project sidebar lists each `.th2` file's scraps in file order: as in Therion, the top row is drawn last, on top of the scraps below it. The former scrap dialog listed them in the opposite order. Open a file row with its chevron to see its scraps. Open canvas tabs that are not in the loaded project appear under **Open files outside the project**, even when no project is open.

Click a scrap row to make it active. You can also _Alt+click_ an inactive scrap on the canvas, or press _Alt+K_ to cycle through scraps. Right-click a scrap row for **Copy**, **Cut**, **Duplicate**, **Delete**, **Hide/Show**, **Options…**, and drawing-order actions. A selected scrap row's menu applies to all selected scraps; use _Ctrl+click_ to select several. Copy places the scraps on the clipboard for _Ctrl+V_; Cut removes them as one undoable action; Duplicate copies them in the file as one undoable action. Delete is also undoable.

### Scrap visibility
Click the eye icon on a scrap row to show or hide it without opening its tab. A hidden scrap's label is dimmed, but its elements stay in the tree. The eye icon is absent when there is only one scrap. The last visible scrap cannot be hidden. The active scrap can't be hidden either: its eye icon is disabled until another scrap is made active. Activating a hidden scrap shows it. In text mode, clicking a scrap row only moves the text cursor; it doesn't activate the scrap.

Right-click a file row for **Hide all but active** or **Show all scraps**, and for **Add scrap**. The file visibility action does not open a tab.

### Scrap reordering
Drag a scrap row, use its drawing-order menu, or use the drawing-order shortcuts to move it in the stack. The changes are undoable with _Ctrl+Z_. A new, pasted or duplicated scrap goes right after the active scrap. See **Drawing order and element tree** for how Therion stacks scraps.

## Simplify lines
Bézier curves and straight line segments are simplified differently. To simplify lines, first select them. There can be other types of elements selected (points or areas) while simplifying lines. They will be untouched by the simplification process.

### Simplification methods
There are three line simplification methods available:
* __Keep original types (Ctrl+L)__: each line segment is simplified using its own type simplification algorithm.
* __Force Bézier (Ctrl+Alt+L)__: all line segments are, if necessary, first converted to Bézier curves and then simplified using the Bézier curve simplification algorithm.
* __Force straight (Ctrl+Shift+L)__: all line segments are, if necessary, first converted to straight lines and then simplified using the straight line simplification algorithm.

The __Interactive simplify lines dialog (Ctrl+Alt+Shift+L)__ exposes the same parameters through a live preview. Use it to switch between the three methods and adjust the simplification intensity before committing the final result. Closing the dialog, saving it, or clicking outside the dialog keeps the current preview as a single undoable action. Cancelling restores the original selected lines without creating an undo entry.

### Bézier curve line segments
Each _Ctrl+[Alt]+L_ press runs a round of line simplification. Mapiah uses an iterative algorithm to simplify Bézier curve line segments. It operates on canvas space. The initial tolerance (epsilon) is equivalent to 1.5 screen pixels. This value is converted to canvas coordinates. At each subsequent run the tolerance is increased by the same initial value.

### Mixed line segments
When a line contains both Bézier curve and straight line segments, Mapiah treats each part of the line separately. Each part containing only Bézier curve segments is simplified using the Bézier curve simplification algorithm. Each part containing only straight line segments is simplified using the straight line simplification algorithm.

### Straight line segments
Each _Ctrl+[Shift]+L_ press runs a round of line simplification. Mapiah uses an iterative (non-recursive) version of the [Ramer–Douglas–Peucker algorithm](https://en.wikipedia.org/wiki/Ramer%E2%80%93Douglas%E2%80%93Peucker_algorithm) to simplify straight line segments. It operates on canvas space. The initial tolerance (epsilon) is equivalent to 1.5 screen pixels. This value is converted to canvas coordinates. At each subsequent run the tolerance is increased by the same initial value.

## Convert line segments

Mapiah can convert line segments between straight and Bézier types without changing the line selection itself.

**Shortcuts and buttons:**
- Press `J` or click the **Convert line segments to Bézier** button to convert to Bézier.
- Press `Shift+J` or click the **Convert line segments to straight** button to convert to straight.

**When is it available:**
- In line edit mode (_N_), the action is enabled when at least one selected point is not the start point of the line.
- In selection mode (_C_), the action is enabled when at least one line is selected.

**How it works:**
- In line edit mode, only the selected non-start line segments are converted.
- In selection mode, all selected lines are processed and every non-start segment is converted to the requested type.
- Segments that already match the requested type are left unchanged.
- Mixed lines can be converted in either direction.
- The operation can be undone with _Ctrl+Z_.

## Split line at selected points

While in line edit mode (_N_), select one or more internal line points and press _Ctrl+P_ to split the line into multiple lines at those points.

**How it works:**
- The first new line contains all segments from the original line's start up to and including the first selected point.
- Each subsequent new line begins with a new straight segment whose endpoint is a copy of the last selected split point's position, followed by the original segments up to the next selected split point (or the end of the line).
- After the split, all newly created lines are selected.
- The operation can be undone with _Ctrl+Z_.

**IDs:** If the original line had an `-id` option (e.g. `wall1`), each new line receives a derived ID: `wall1-1`, `wall1-2`, and so on.

**Limitation:** Lines that are part of an area border cannot be split. A message is shown if you attempt to do so.

## Split lines at crossings

Press `Ctrl+Shift+X` to split the selected lines at every intersection with other selected lines in the same scrap.

**How it works:**
- For each selected line, every crossing point with any other selected lines is computed.
- Each crossing becomes a split point, producing multiple lines.
- New lines inherit options from the original; if the original line had an `-id` option (e.g. `wall1`), each new line receives a derived ID: `wall1-1`, `wall1-2`, and so on.
- After the split, all newly created lines are selected.
- The operation can be undone with `Ctrl+Z`.
- **Limitation:** Lines that are part of an area border cannot be split. A message is shown if you attempt to do so.

## Join lines at coinciding extremities

Press `Ctrl+J` (or click the **Join lines at coinciding extremities** button) to join selected lines whose start/end extremities coincide.

**When is it available:**
The action is enabled when at least two lines are selected.

**How it works:**
- The operation checks selected lines for extremities that coincide using a tolerance equivalent to 3 screen pixels (converted to canvas coordinates at execution time according to current zoom).
- A single run can produce multiple joined lines when selected lines form multiple independent groups.
- For each resulting joined line, the line type and options from the first selected line in that group are preserved.
- Line segments are reoriented as needed so the joined geometry is continuous; Bézier segments are reversed preserving their visual shape.
- The resulting joined lines are selected.
- The operation can be undone with _Ctrl+Z_.

If no coinciding extremities are found, Mapiah shows a message and performs no changes.

## Join

Click the **Join…** button to write a `join` line, which tells Therion that the selected points and lines connect with others, usually of other scraps. The drawing itself stays as it is: Therion joins the elements when it makes the map. To turn selected lines into a single one, use [Join lines at coinciding extremities](#join-lines-at-coinciding-extremities) instead.

**When is it available:**
The button is enabled when only points and lines are selected, one or more, and the file is part of the open project.

**How it works:**
- The dialog starts with the selected elements. Add the others, such as a line of another scrap, by their IDs.
- Elements without an ID get one when you join. _Ctrl+Z_ takes back the new IDs, but not the `join` line, which is an unsaved edit of a `.th` file.
- The project's help page describes the rest of the dialog, in _Join…_.

## Merge areas

Press _Ctrl+Alt+M_ (or click the **Merge areas** button) to merge the border lines of the selected areas into the fewest possible closed lines, replacing the selected areas with a single merged area.

**When is it available:**
The action is enabled when the total number of distinct border lines across the selected areas is two or more. Areas can be selected directly, or indirectly by selecting one or more of their border lines. This covers two common scenarios:
- One area that already has more than one border line (`THAreaBorderTHID`).
- Two or more areas selected, whether by selecting the areas themselves or their border lines.

**How it works:**
1. Mapiah collects all selected areas plus any areas referenced by selected border lines, then gathers their distinct border lines (LTSAs — Lines To be merged from Selected Areas).
2. Any LTSA that is not already closed (last point ≠ first point) is automatically closed with a straight segment.
3. The LTSAs are grouped by mergeability. Lines belong to the same group when they cross each other or share a geometrically identical segment; isolated lines form singleton groups.
4. For each group containing more than one line, all segments are assembled into a single merged line using a bounding-path algorithm that traces the outer boundary.
5. A single new area is created, referencing all merged lines as its borders.
6. The resulting merged area is selected after the operation.
7. The operation can be undone with _Ctrl+Z_.

**Options and IDs:**
- The new area inherits all options (type, subtype, etc.) from the first selected area.
- Each merged line inherits all options from the first LTSA in its group.
- Explicit Therion IDs (`-id`) are preserved where they existed on the canonical area and canonical line of a group. Lines and areas without explicit IDs receive auto-generated IDs so they can be properly referenced as area borders.

If segments outside the outer boundary are detected during the merge, Mapiah shows an error message and performs no changes.

## Hide elements
Press _Ctrl+H_ to temporarily hide elements on the canvas without removing them from the file. The _Hide selected elements_ button, shown while elements are selected, and the _Show all hidden elements_ button, shown while none is, do the same.

**When elements are selected:**
* The selected elements are added to the hidden list and deselected.
* Hidden elements are no longer drawn on the canvas and cannot be clicked or selected.

**When no elements are selected:**
* All hidden elements are made visible again.

Hidden elements are a temporary canvas-only state: they are not saved to the file and are always restored when the file is reopened.

## Search and select
The search and select dialog allows you to find and select elements in the current scrap based on their characteristics. Open it by clicking the ![Search button](assets/help/images/buttonSearch.png "Search and select") button in the top right corner.

The dialog has three collapsible sections: **Points**, **Lines**, and **Areas**. Enable a section by checking its checkbox. Each enabled section offers filtering criteria:

* **All**: selects all elements of that type in the current scrap. Enabling this disables the other criteria.
* **By ID**: filters elements whose Therion ID contains the entered text (case-insensitive partial match).
* **By subtype**: filters elements by their subtype. Select known subtypes from chips and/or enter free text for unknown subtypes. Available for points and lines only.
* **By type**: filters elements by their type. Select one or more types from the available chips. Unknown types found in the current scrap are also listed.
* **By option**: filters elements by whether specific options are set or not. Each option can be set to _Undefined_ (ignored), _Set_ (element must have the option), or _Unset_ (element must not have the option).
* **By line segment option** _(lines only)_: filters lines by whether any of their line segments have specific options set or not. Each option can be set to _Undefined_ (ignored), _Set_ (at least one segment of the line must have the option), or _Unset_ (no segment of the line may have the option).

When multiple criteria are enabled within a section, an element must match **all** of them (AND logic). When multiple sections are enabled, matching elements from any section are included (OR logic).

A status bar at the bottom shows the number of elements matching the current criteria, updated live as you change the filters.

**Action buttons:**
* **Set selection**: replaces the current selection with the matching elements.
* **Add to selection**: adds the matching elements to the current selection.
* **Remove from selection**: removes the matching elements from the current selection.
* **Cancel**: closes the dialog without changing the selection.
* **Reset**: resets all criteria without closing the dialog.

## Snap
There are several snap options available that can be controlled on the window presented when the button ![Snap button](assets/help/images/buttonSnap.png "Snap") is pressed:

* XVI file snap (zero or more options can be selected):
  * __Grid lines__: snap to grid lines.
  * __Grid line intersections__: snap to grid line intersections on the XVI file.
  * __Shots__: snap to shot start and end points on the XVI file.
  * __Sketch lines__: snap to sketch line line points on the XVI file.
  * __Stations__: snap to stations defined on the XVI file.
* Point snap (single option):
  * __None__: no snapping to points in the TH2 file.
  * __Points__: snap to all defined points in the TH2 file.
  * __Points by type__: snap only to the selected point types in the TH2 file.
  * __Snap to inactive scraps__: also use matching points from visible inactive scraps.
* Line point snap (single option):
  * __Line points__: snap to all line points in the TH2 file.
  * __Line points by line type__: snap only to the line points of the line types selected.
  * __None__: no snapping to line points.
  * __Snap to inactive scraps__: also use matching line points from visible inactive scraps.

## Zoom and panning
The TH2 file view can be zoomed in and out using the zoom buttons or the mouse wheel.

The zoom buttons appear when the mouse is over _Zoom options_, in the order of their keyboard shortcuts:
* _Zoom in_ (= or +)
* _Zoom one to one_ (1)
* _Zoom to selection_ (2)
* _Zoom to scrap_ (3)
* _Zoom to file_ (4)
* _Zoom to selection window_ (5)
* _Zoom out_ (- or _)

The current zoom is shown as a percentage in the bottom right corner of the status bar. Click it to type a new zoom percentage, such as 150 or 12.5, and press Enter, or click elsewhere, to apply it; Escape cancels. As with _Zoom one to one_, the zoom is around the selection when there is one, else around the middle of the drawing area.
The view can also be panned by dragging the mouse with the right button pressed, or the middle button (mouse wheel), as chosen by the setting _Mouse button that pans the drawing_ (the right button by default).
_Ctrl+mouse wheel_ pans vertically, _Shift+mouse wheel_ pans horizontally.

With a single line selected, _Pan to other end of line_ (__E__, or its button) shows the line's other end, keeping the zoom: when only one end of the line is on screen, it centers the other end; when neither is, it centers the start of the line; when both are, it does nothing. An end very close to the screen edges doesn't count as on screen. Pressing it again goes back to the first end.

On a trackpad, dragging with two fingers pans the drawing, which follows the fingers; the _Two-finger drag speed_ setting makes it move more or less than the fingers. Moving the two fingers apart zooms in and moving them together zooms out, around the middle of the drawing area, wherever the mouse pointer is. When elements are selected, the zoom is around the selection instead, which stays where it is on the screen. One gesture can pan and zoom at the same time; zooming starts only once the distance between the fingers changes a little, so a plain two-finger drag doesn't zoom. On macOS, the drawing keeps moving for a moment after a quick flick.
