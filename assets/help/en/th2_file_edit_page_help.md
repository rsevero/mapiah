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
  - [Autocomplete](#autocomplete)
  - [Comments and diagnostics](#comments-and-diagnostics)
- [Drawing order and element tree](#drawing-order-and-element-tree)
- [Broken files](#broken-files)
- [Text mode](#text-mode)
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
  - [Image transform mode](#image-transform-mode)
  - [Image moving](#image-moving)
  - [Image scaling](#image-scaling)
  - [Image rotation](#image-rotation)
  - [Image visibility](#image-visibility)
  - [Grid visibility](#grid-visibility)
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
* On the right:
  * ![Save icon](assets/help/images/iconSave.png "Save")  _Save_: saves changes in same file. Only enabled if there are changes to be saved. (Ctrl+S)
  * ![Save As icon](assets/help/images/iconSaveAs.png "Save As")  _Save As_: saves changes in new file. (Shift+Ctrl+S)
  * _Run Therion_: when no project is loaded, opens a project and runs it; otherwise, reruns the loaded project.
  * ![Run Therion icon](assets/help/images/iconRunTherion.png "Run Therion") _Run Therion_: runs Therion with currently opened project.
  * ![Help icon](assets/help/images/iconHelp.png "Help") _Help_: shows this dialog box.

## File tabs

When multiple files are open, each file appears as a tab at the top of the editor. The file name is displayed on the tab along with an **X** button to close that file.

The icon before the name shows the kind of file, as in the project tree:
* a pencil: a `.th2` file, a drawing;
* a sheet of text: a `.th` file;
* a gear: a configuration file, such as `thconfig`.

Rest the pointer on the name to see the file's full path, with its extension.

**Tab features:**
* **Switch between files**: Click on any tab to switch to that file
* **Close a file**: Click the **X** button on the tab to close that file. If the file has unsaved changes, Mapiah asks first: _Save_ saves them (a new file gets the _Save As_ dialog) and closes the tab, _Don't save_ closes it and drops them, and _Cancel_ keeps the tab open. If the save fails, or the _Save As_ dialog is cancelled, the tab stays open
* **Scroll tabs**: If you have many files open, use your mouse to click and drag horizontally on the tabs to scroll through them
* **Multiple selection**: Use the _File open_ button on the top bar to select and open multiple files at once

The currently active file's tab is highlighted, making it easy to see which file you're editing. All open files maintain their editing state, so you can switch between them without losing your work.

### Tabs in windows of their own

This is only in Mapiah Multiwindow, an experimental build installed next to the regular Mapiah.

To move a tab to a new window, right-click it and choose _Move to new window_, or drag it out of the window.

The same menu moves a tab between windows that are already open:
* _Move to main window_ takes it back to the main window.
* _Move to window ▸_ lists the other windows.

Closing a secondary window closes its tabs. Mapiah asks first about files with unsaved changes. Closing the main window quits Mapiah.

On Linux, this needs a Wayland session. Under X11, Mapiah Multiwindow runs as a single window.

## Project text editor

Project `thconfig` and `.th` files open in text tabs. Syntax highlighting and folding make the source easier to read. While you edit, parsing is debounced and the project tree is refreshed after the pause. The tab becomes dirty while its text differs from the file on disk. _Ctrl+Z_ undoes and _Ctrl+Shift+Z_ redoes text edits, as on the canvas, selecting what changed; so do the _Undo_ and _Redo_ buttons of the editor's toolbar, enabled while there is something to undo or redo. The _Revert_ button, before them, drops all unsaved changes at once. Each file keeps its own history while the project is open, even after its tab closes or the file is saved: typing without a pause is one step, and each command is a step of its own, such as _Toggle comment_, an autocompleted word, _Replace_, _Revert_, or a change a project command made to the file, like _Fix station…_, _Rename station…_ or _Rename survey…_, even when the file had no tab open. Undoing back to the saved text makes the tab clean again. Closing or refreshing the project clears the histories. _Ctrl+F_, or the magnifying glass button of the editor's toolbar, finds in the active file, once you pause typing in the find field, or at once with _Enter_; _Toggle replace_, at the start of its find bar, shows the replace field, with _Replace_ and _Replace All_. _Ctrl+Shift+F_, or the magnifying glass button at the top of the project tree, finds in all the project's files, and its _Toggle replace_ offers _Replace All_ in all of them.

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

### Comments and diagnostics

_Toggle comment_, on the text's right-click menu, or _Ctrl+/_, comments or uncomments the lines the cursor or selection touches, whole lines even when only part of one is selected. A line is commented when its first character is `#`. If every one of these lines is commented, each loses its first `#`; otherwise each gets a `#` at its start, so a line already commented gets a second one. Empty lines, and lines with only spaces or tabs, are never changed and don't count. A selection that ends at the start of a line doesn't include that line. A `#` after spaces, as in `  # note`, doesn't make the line commented. The item isn't offered when the text can't be edited or every one of these lines is empty. One _Ctrl+Z_ undoes it.

Parser diagnostics are produced while loading or re-parsing source and are shown in the editor and project tree. Compiler diagnostics are produced by running Therion. Both kinds can coexist. In the text editor, a line with diagnostics has a dot in the line number gutter; hovering the dot or the line number shows the line's messages. A diagnostic with a known file and line can be selected to navigate to that location; a diagnostic without a source line remains in the run output and cannot target a tree line.

The narrow strip at the right edge of the text, the _overview ruler_, stands for the whole file, however long, from its first line at the top to its last at the bottom. Colored dashes in it show where things are: purple for the lines changed since the file was last saved (a thin purple line where lines were removed), gray for the selected lines, teal for the find matches while the find bar is open (a darker teal for the current one), and the colors of the gutter's dots for the lines with diagnostics. Where marks overlap, diagnostics are drawn on top, then the selection, then the find matches, then the changes. A shaded box shows the part of the file on the screen. Click or drag on the ruler to scroll the text there.

## Drawing order and element tree

Each `.th2` file row in the project tree has an arrow. Expanding it loads the file and shows its scraps and, below each scrap, its points, lines and areas. Comments, empty lines, settings, images and line points are not rows; they stay where they are in the file.

* **Loading without opening a tab**: expanding a file reads it in the background. The tree shows _Loading…_ until it is ready. No tab opens and nothing is changed. Only files you expand are read; files are never read just to answer a search.
* **Drawing order**: rows are in file order, which is the order XTherion uses. As in Therion, the top row is drawn last, on top of the rows below it, and the last row is at the bottom of the stack. As in XTherion, newly drawn, pasted and duplicated points, lines and areas go right above the selected element or, when nothing is selected, the last element drawn or pasted, so each one goes on top of the previous one. To choose where new elements go, select the element they should go above before choosing a drawing tool; with several elements selected, they go above the one that comes first in the file. If that element was deleted, they go where it was. Right after opening a file or activating a scrap, they go to the start of the scrap, on top. Inside a scrap, Therion first groups symbols by their `-place` (`bottom`, `default`, `top`) and `-clip` options, and uses the file order within each group. Between scraps, Therion uses the file order only with `scrap-sort off` in thconfig; by default it stacks scraps by the average height of their stations, highest on top. Mapiah's canvas always uses the file order. On Mapiah's canvas, selected elements are temporarily painted above the others.
* **Areas**: an area's fill is painted together with its border line, so changing only the area row's order may have no visible effect on the canvas. Move the border line's row to change where the fill is layered.
* **Labels**: each row shows the element kind, its type (and subtype, if any), then, in italics, a station's name or the text of a label or remark point, and then its Therion id, if it has one, exactly as written in the file. Hover over a multi-line label or remark to see all its lines.
* **Type icons**: the icon of each point, line and area row is a small preview of its type and subtype, drawn as the canvas draws it with the current _Visualization method_ setting, on the canvas background color. Lines and areas are shown in a small frame on a fixed sample shape; an area's preview shows only its own fill and outline, not the symbols of its border lines. The icons depend only on the type and subtype: zoom, the symbol size setting, the scrap scale, other options and the element's shape do not change them. A label point shows its point marker, not its text.
* **Scraps**: scraps start collapsed, so expanding a file shows only its scraps. Click the arrow of a scrap to collapse or expand it; collapsing a scrap hides its rows. A collapsed scrap shows a selection icon when one of its elements is selected.
* **Expanding scraps with the keyboard**: _Shift+K_ expands or collapses the active scrap. _Alt+Shift+K_ expands all the scraps of the active file or, when all are expanded, collapses them. These shortcuts do nothing while the tree is filtered.
* **Selecting**: clicking a point, line or area selects it, as the Select tool followed by a click on the element would. Clicking any point, line, area or scrap row also opens the file's tab if it has none, so the file is drawn, and brings the tab to the front. Right-clicking a row doesn't open the tab. Clicking a scrap makes it the active scrap. The canvas then moves to show the selection, or the whole scrap: it pans only as far as needed, and zooms out only when the selection doesn't fit at the current zoom. It never zooms in.
* **Selecting several rows**: Ctrl+click a point, line or area to toggle it in the active scrap's selection. Shift+click extends the selection from the last clicked element row. Ctrl+click scraps selects several scraps for reordering without changing the active scrap; a plain click on a scrap only makes it active. Selection cannot span scraps.
* **Double-click**: double-clicking an element also zooms to the selection.
* **Selection follows the canvas**: the rows of elements selected on the canvas are highlighted, and the active scrap's row is highlighted too. When the selection changes, or another tab becomes active, the tree expands the selected elements' scrap and file rows if needed, never collapsing any row, and scrolls only as far as needed to show the first selected row. To keep collapsed scraps collapsed, turn off _Expand scraps of selected elements in the project tree_ in the settings. A row hidden by the search filter stays hidden. If the tree is hidden, it scrolls when shown again.
* **Dragging**: drag selected rows to move them together in file order. On a point, line or area row, the upper half places them before it and the lower half after it. On a scrap row, points, lines and areas go to the start or end of that scrap; scraps go before or after the whole scrap. The upper and lower halves of a file row mean the start and end of its scrap list. A collapsed scrap expands after a short hover. The tree scrolls when dragging near its edge. Dragging is unavailable while search is active.
* **Refused moves**: a mixed selection of scraps and drawing elements and a move between files are refused. Moving an area to another scrap carries its border lines along; a move that would leave a border line in a different scrap from any area that uses it is refused. The drag preview shows why a drop is refused, and unavailable Move to scrap targets show why below their names.
* **Order menu**: right-click an element row for Bring forward, Send backward, Bring to front or Send to back. Points, lines and areas also have Move to scrap. A right-click selects an unselected drawing element; a selected row keeps the selection. These actions move whole elements among their siblings, including the internal content of a line or area.
* **Create IDs**: the context menus of file, scrap and element rows give ids to points, lines and areas that have none (see [Create IDs](#create-ids)).
* **Order shortcuts**: Ctrl+] brings the selection forward, Ctrl+[ sends it backward, Ctrl+Shift+] brings it to the front and Ctrl+Shift+[ sends it to the back (Cmd instead of Ctrl on macOS). They act in the active canvas tab on the selected drawing elements, or on the scraps selected in the tree, and need keyboard focus in that tab. They are ignored while Alt is pressed.
* **Undo**: every tree edit opens the file's tab if needed and can be undone with Ctrl+Z. Tree edits are disabled in text mode (see [Text mode](#text-mode)).
* **Filter**: the project tree's _Filter tree_ field also matches the full labels of the scraps and elements of files that are already loaded and valid, including station names and label or remark text. Matching rows are shown together with their scrap and file.
* **Closing a tab**: closing the tab of a file whose tree row is expanded keeps its elements in the tree, unless the file had unsaved changes and you chose _Don't save_.

## Broken files

When a `.th2` file has any parsing or structural problem, Mapiah marks it as broken. Its element rows and canvas editor are unavailable. Fix it with _Edit as text_ (or F2) on its page, or in another text editor and reload it.

Examples of problems:
* A point, line or area outside a scrap.
* A scrap inside another scrap.
* An `endscrap` without an open scrap, or a missing `endline`, `endarea` or `endscrap`.
* An area border that does not refer to a valid line.
* A malformed command, an unknown command or an unknown option.

Unknown point, line or area types alone are still accepted; unknown options are errors.

* **In the project tree**: the file row shows a badge with its number of problems. Hover over it to see the line number and category of the first problems. Expanding the row shows a single row explaining that the file must be fixed with _Edit as text_, or outside Mapiah and reloaded.
* **In a tab**: opening a broken file, from the project or on its own, shows a page instead of the canvas. It explains the situation, shows the file path with a _Copy path_ button, and lists every problem with its line number, its category and the source line. _Details_ reveals the original parser message, which is useful when reporting a problem.
* **Edit as text**: shows the file's text as it is on disk, with the problems marked on their lines and the cursor on the first one. A file that can't be read as text, or isn't valid in its encoding, can't be opened this way; the message says what to fix. See [Text mode](#text-mode) for how text editing works.
* **Applying the fix**: once the text has no problems, applying it (by leaving text mode or saving) makes the canvas available. This first apply is not an undo step: undo can't bring back the broken file. The fix stays unsaved until you save; closing or reloading the tab asks first whether to save it, as for canvas edits.
* **Leaving text mode**: with text that fixes the file, leaving shows the canvas; with edited text that still has problems, it shows the "can't apply" banner; with the broken text untouched, it returns to the broken-file page. While the file is broken, the text view's button says _Leave text mode_.
* **Reload**: after fixing the file outside Mapiah, use the _Reload_ button on that page, or right-click the file row or its explanation row in the tree and choose _Reload_. Reload brings back the file as it is on disk. If the file has unsaved changes, Mapiah asks first, as when closing its tab: _Save_ saves them and then reloads, _Don't save_ drops them and reloads, and _Cancel_ doesn't reload. The same tree option applies to a file whose loading failed unexpectedly.
* **Running Therion**: when you run the loaded project, the _Run Therion_ dialog warns about the project's loaded files that are broken on disk, because Therion may fail on them. The run still starts. A fix applied in text mode but not saved yet still counts as broken, because Therion reads the file on disk; the warning marks it "(fix not saved)". The warning only covers loaded files: after saving a fix with _Save As_ under a new name, the original file, still broken on disk, can break the run without a warning.

Some lines aren't problems for Mapiah but are read differently by Therion, which usually reports an error on them: a comment Therion reads elsewhere than Mapiah, as in `point 1 2 station#x` (no comment for Therion, because a `#` inside a word is part of it) or `-text #b` (a comment for Therion, so `-text` has no value), and a non-breaking space, or another non-ASCII space, inside a word, as in `point 1 2 station -id p1` with a non-breaking space after `-id` (one word for Therion, which counts only the characters up to the space as whitespace), and a double quote in a station name or scrap reference, as in `-name "c""d"`, which Therion rejects, and a command word or option name not in lowercase, as in `POINT 1 2 station`, `-Text` or `Smooth off` inside a line, which Therion knows only in lowercase, as it does the values of options like `-align`, `-clip` or `smooth`, as in `-align TOP`. They don't make the file broken; Mapiah warns about them instead:

* **In the project tree**: the file row shows a warning badge with the number of such lines. Hover over it to see the first ones, each with what Therion reads differently. The badge is updated after every edit, undo and redo.
* **In text mode**: such lines carry warning markers, from the moment text mode opens and as you edit. With the _Open files with warnings in text mode_ setting enabled, a file with warnings opens straight in text mode.

## Text mode

A `.th2` tab can show its file as Therion source and be edited as text.

* **Switching**: the _Text_ button in the top right corner, or F2, shows the file as text; the text view's _Canvas_ button, or F2, goes back to the canvas. The canvas buttons, the last-used chips and the status bar are hidden in text mode. Switching to a tab that is in text mode puts the focus in the text. If an image is being inserted, the switch waits for it to finish. A file with a carriage return that isn't followed by a line feed can't be opened in text mode: normalize its line endings in another editor and reload it.
* **Selection**: entering text mode puts the cursor on the first selected element, in file order; with nothing selected, on the active scrap's `scrap` line, so leaving without moving the cursor keeps that scrap active. Leaving it selects the element on the cursor's line: a point, line or area is selected; a line point opens line edit with that point selected; a scrap line makes that scrap active; a file-level line clears the selection. The canvas moves to show the selection: it pans only as far as needed, and zooms out only when the selection doesn't fit.
* **Applying**: leaving text mode or saving with changed text checks the text and, if it has no problems, applies it to the drawing as a single undo step. If it has problems, nothing is applied, the problem lines are marked and a banner offers _Keep editing_ and _Discard text changes_. Characters that the file's encoding can't hold, text Mapiah can't read and duplicate IDs are problems too. _Discard text changes_, on the banner or the text toolbar, drops the text edits and returns to the canvas with the file unchanged.
* **Markers**: while you edit, information markers show the lines that saving will rewrite or remove (duplicate line points, lines with fewer than two points, areas without a border), the settings that will move up into the settings section (the marker says to which line), and the lines or line endings that will be added. Warning markers show the lines Therion reads differently from Mapiah (see [Broken files](#broken-files)). Neither prevents applying the text.
* **Undo**: before your first text edit, Ctrl+Z and Ctrl+Shift+Z undo and redo canvas edits, and the text follows. From the first text edit on, they act on the text only, as in text tabs: typing without a pause is one step, each command is a step of its own, and what changed is selected. Canvas edits can't be reached until you leave text mode, and the text history starts over each time you enter it. Typing never deletes canvas history. Each apply is one canvas undo step.
* **Saving**: _Save_ checks and applies the text first; text with problems is never written. After saving, the text shows exactly what was written and its undo history starts again. _Save As_ checks the text before the file dialog opens and applies it after a name is chosen; cancelling changes nothing, and the text can't be edited while the dialog is open. If the text editor can't be reopened after a save, or after an undo or redo of canvas edits, Mapiah returns to the canvas with a message; nothing is lost and F2 opens the text again.
* **Settings section**: comments and empty lines between the settings at the top of the file are kept. Settings found later in the file move up into the settings section, before its trailing empty lines. Ordinary saving from the canvas follows the same rule (see [Original file format](#original-file-format)).
* **The project tree**: a click or right-click on a row moves the text cursor to that element or scrap, following it through your edits, and doesn't change the canvas selection or the active scrap. Drag and drop, drawing order, _Move to scrap_, _Cut_, _Duplicate_, _Delete_, _Add scrap_, _Options…_ and the tab's _Properties_ are disabled; go back to the canvas to use them. The encoding is changed on the `encoding` line. _Copy_ is also offered on point, line and area rows, and copies TH2 source that can be pasted into the text. IDs are copied as they are, so pasting into the same file gives duplicate IDs that must be fixed. Scrap visibility works as on the canvas. While Mapiah is applying or saving the text, tree clicks are ignored.
* **Find**: Ctrl+F finds and replaces in the text, as in `thconfig` and `.th` tabs. Multi-file search doesn't include `.th2` files.
* **Autocomplete**: works as in `thconfig` and `.th` tabs (see [Project text editor](#project-text-editor)). It offers `scrap`, `join` and `encoding` outside a scrap; `point`, `line`, `area` and `join` in a scrap; the point, line and area types, and after `type:` their subtypes, such as `wall:blocks`; after `-`, the options that element's type takes, leaving out those already on the line; the values of options such as `-visibility`, `-align`, `-place`, `-outline`, `-subtype` or `-projection`; in a `line` block, the line point options of its type, such as `smooth`, `l-size` or `altitude`, with their values; and the `end…` of the block the cursor is in. `scrap`, `line` and `area` also get their `end…`, as in the other tabs. Inside an `area` block, it offers the IDs of the scrap's lines that the area doesn't list yet. After `-name` on a `station` point and `-from` on an `extra` point it offers the project's stations, and after `-scrap` on a `section` point its scraps, as named from the survey that reads the file. After `join` it offers what it does in a `.th` tab, the objects of the text being edited included, even those not applied to the drawing yet. Coordinates aren't offered. Nothing is offered while Mapiah applies or saves the text.
* **Toggle comment**: _Toggle comment_, on the right-click menu, and Ctrl+/ work as in `thconfig` and `.th` tabs (see [Project text editor](#project-text-editor)). `##XTHERION##` lines get no special treatment: uncommenting one turns it into `#XTHERION##…`, which XTherion no longer reads.
* **Overview ruler**: works as in `thconfig` and `.th` tabs (see [Project text editor](#project-text-editor)). The changed lines are those that differ from the text as it was when text mode opened or the file was last saved.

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
