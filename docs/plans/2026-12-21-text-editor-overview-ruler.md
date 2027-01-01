<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Text Editor Overview Ruler

**Date:** 2026-12-21
**Status:** Implemented on 2026-12-21, with every open decision of [section 7](#7-open-decisions) taken as proposed. Departures: the selection is gray and the active find match a deeper teal, since the color check of [section 3.9](#39-colors) found the theme's `primary` too close to `error` in the dark theme and the overlay's amber too close to the warning color; the changed-line color, `thTextEditorChangedLineColor`, is purple and lives in `th_text_editor_overview_ruler_widget.dart`; long lines do wrap, so the ruler places lines from the field's layout ([section 3.1](#31-mapping-lines-to-the-ruler)), adding back the field's scroll offset, since `getLocalRectForCaret` measures from its visible part; a project file's saved text comes from the new `THProjectController.savedContentOf`; and measuring each dash's lines in the field's layout took about 10 s per repaint for the 14,319 ranges of a search in a 75,000-line file, so the ruler measures at most `mpTextEditorOverviewRulerMaxLineSamples` lines, once for each text, field width and line height, and interpolates the others (`THTextEditorSampledLineGeometry`).

**Update, 2026-12-27:** the colors, the strip and the drawing order below are superseded. The colors are now those of VS Code's _Light Modern_ theme (its default, _Light 2026_, has nearly the same blue for matches, modified lines and information). As in VS Code, the ruler has three lanes: changes, matches with the selection, and diagnostics. The diff tells added lines from modified ones. `THTextEditorLineMarksWidget` shows the same marks, without the diagnostics, beside the line numbers.

Source: `TODO.md`, item "On the text editor: create some kind of indication of the right most column the points where there are texts selected or changed (and not saved)…".

## 1. Goal

The text editor gets an **overview ruler**: a narrow column at its right edge whose height always stands for the whole file, whatever the file's length and the scroll position. Small colored dashes in it mark:

* the **selected** lines, in one color;
* the lines **changed since the last save**, in another color;
* the lines with **find matches**, while the find bar is open;
* the lines with **diagnostics** (errors, warnings and information), in the colors of their severity.

This is what VS Code and Zed show next to their scrollbars. It tells at a glance where the selection, the unsaved changes, the matches and the problems are, even far from the visible part of the file, and a click on the ruler scrolls there.

The TODO item asks only for the selected and changed lines; find matches and diagnostics were added to the plan on request, since they fit the same ruler.

## 2. Where it goes

All the editable text goes through `THTextEditorWidget` (`lib/src/widgets/th_text_editor_widget.dart`):

* `.th` and `thconfig` tabs, through `THTextEditorTabBodyWidget`;
* `.th2` tabs in text mode, through `TH2TextEditBodyWidget`.

The ruler is a new `THTextEditorOverviewRulerWidget` (`lib/src/widgets/th_text_editor_overview_ruler_widget.dart`), added as the last child of the editor `Row` built in `build`, after the `Expanded` that holds the syntax overlay and the main text field. The line number gutter is the first child of the same `Row`, so the ruler mirrors it on the right.

Its width and the minimum height of a dash are new constants in `mp_constants.dart`, next to the other `mpTextEditor…` constants.

## 3. Behaviour

### 3.1 Mapping lines to the ruler

The ruler's height stands for the whole file. Line `N` (0-based) of a file of `lineCount` lines is drawn from `N / lineCount * rulerHeight` to `(N + 1) / lineCount * rulerHeight`, but never shorter than the minimum dash height, so a one-line change in a long file stays visible.

The gutter and the diagnostic markers already place line `N` at `N * _lineHeight`, which assumes one visual row per logical line. Step 3 checks whether long lines can wrap in the main field. If they can, the ruler maps the top of each line, measured from the field's own layout as `_updateCompletionAnchor` does, divided by the field's total content height, so the dashes and the viewport box agree with the scroll position. If they can't, the simple formula above is the whole mapping.

Dashes of consecutive lines of the same kind are merged into one rectangle, so a selection of a thousand lines is one block, not a thousand overlapping dashes.

### 3.2 Selected lines

From `_textEditingController.selection`:

* A selection marks every line from the line of its start to the line of its end. A selection that ends at column 0 of a line leaves that line out, unless it is also the first line, as _Toggle comment_ does (`docs/plans/2026-12-06-text-editor-toggle-comment.md`, section 3.1).
* A caret alone marks nothing (see [section 7](#7-open-decisions)).


### 3.3 Changed lines

A line is **changed** when it differs from the saved text: it was added or modified. Lines removed since the save are shown as a short dash, in the change color, at the boundary between the two kept lines around them.

The saved text is:

* for `.th` and `thconfig` tabs, the text last loaded from or saved to disk: `_localSavedContent` in `THTextEditorController`, kept in step with the project controller's `_savedContent`;
* for `.th2` text mode, the file as last saved, read from disk when the text session starts with unsaved changes (`TH2TextEditOwner.savedTextFor`). It was first the baseline of the text session, which left out the changes made on the canvas or by a project command (see [section 7](#7-open-decisions)).

Undoing back to the saved text leaves no change dashes, since the comparison is with the text, not with the edit history.

### 3.4 Find matches

While the find bar is open (`_find.isFindBarVisible`), every line holding at least one find match gets a dash. The line of the active match (`_find.activeMatchIndex`) gets a dash in the active match's color, so it stands out from the others. Closing the find bar removes them, as it removes the match highlights in the text.

The matches are `_find.findMatches`, the same list the syntax overlay highlights, so the ruler and the text always agree. They are text offsets: each is turned into its line with a binary search on the line start offsets, computed once per content. A match spanning several lines (a search that includes a line ending) marks all of them.

### 3.5 Diagnostics

Every line with a diagnostic gets a dash in the color of its most severe diagnostic: the same line-to-severity map the gutter's dots use (`thTextEditorDiagnosticLines`) and the same colors (`thTextEditorDiagnosticColor`). Diagnostics with no line, shown in the banner above the text, get no dash.

When dashes of different severities overlap, as on a long file where neighbouring lines share the same pixels, the most severe is drawn last, on top, so an error is never hidden by a warning ([section 3.6](#36-one-strip-drawing-order)).

### 3.6 One strip, drawing order

All the dashes share one strip, the ruler's full width, and are told apart only by their color ([section 3.9](#39-colors)). When dashes of different kinds fall on the same line, or on the same pixels of a long file, they are drawn in this order, each above the ones before it:

1. changed lines;
2. find matches;
3. the active find match;
4. the selection;
5. diagnostics: information, then warnings, then errors.

So the most important kind wins where they overlap. Diagnostics come last because a problem is what the user most needs to find, and a hidden error is worse than a hidden selection, which the user already knows about. The selection comes above the find matches, so a selection made by the active match shows as the selection.

The cost of one strip: a line with several kinds shows only the top one. A changed line that is also selected shows as selected; the change shows again once the selection moves.

### 3.7 Viewport box

The ruler also shows a translucent box for the part of the file currently visible, computed from `_textScrollController`'s offset and viewport height. It moves as the text scrolls, so the dashes are read relative to it.

### 3.8 Clicking and dragging

A click on the ruler scrolls the text so the clicked position is in the middle of the view, through `_textScrollController.jumpTo`, clamped to the scroll extent as `_jumpToLine` does. Dragging keeps scrolling as the pointer moves. The caret and selection don't change, and neither does the active find match. No tooltips at first.

### 3.9 Colors

Since the dashes share one strip, every kind needs a color of its own, readable against the editor's background in light and dark themes:

* **selection**: `colorScheme.onSurface` at partial opacity, a neutral gray: `colorScheme.primary` was the first choice, but in the dark theme of Mapiah's seed it is almost the same salmon as `colorScheme.error`;
* **changed lines**: a new color constant, `thTextEditorChangedLineColor`, purple, in the ruler's widget file. It can't be `colorScheme.tertiary`, which `thTextEditorDiagnosticColor` already uses for warnings;
* **find matches**: the syntax overlay's find match teal, opaque; **the active find match**: a deeper teal, since the overlay's amber is too close to the warning yellow of the dark theme;
* **diagnostics**: `thTextEditorDiagnosticColor`, as in the gutter: `colorScheme.error` for errors, `colorScheme.tertiary` for warnings and `thTextEditorInformationDiagnosticColor` for information;
* **viewport box**: `colorScheme.onSurface` at low opacity.

Step 3 checks that the selection and change colors are readable and different from the diagnostic colors in both themes, and step 5 does the same for the find match colors; each changes the choice if not.

### 3.10 Scrollbar

The ruler sits beside the text field's own scrollbar, not replacing it (see [section 7](#7-open-decisions)).

## 4. Implementation

### 4.1 The line diff

A new pure function in `lib/src/auxiliary/th_text_line_diff_aux.dart` compares the saved text with the current one, line by line:

1. Split both into lines; a `\r` at the end of a line stays part of it, so CRLF text compares as is.
2. Trim the lines both texts have in common at the start and at the end. Most edits touch one place, so this leaves very little to compare.
3. Run a Myers diff on the remaining middle.
4. Return the changed (added or modified) line indices of the current text, as ranges, and the line boundaries where saved lines were removed.

When the middle part is too large for the diff to stay fast (both sides above a limit in `mp_constants.dart`), the whole middle is marked as changed instead.

### 4.2 The saved text on the buffer

`THTextEditorBuffer` gets a new getter:

```dart
/// The text the changed lines are compared with: the saved file, or the
/// `.th2` text session's baseline.
String get savedContent;
```

Both implementations return what [section 3.3](#33-changed-lines) names. In `THTextEditorController` it must follow every place `_localSavedContent` changes: load, save, save as, revert and reload from disk.

### 4.3 Cost

The diff runs only when the content or the saved text changes, and its result is cached with the two texts it came from. For large files, its computation is debounced like the project re-parse (`mpTextEditorReparseDebounceMilliseconds`), keeping the last dashes until the new ones are ready. Selection dashes need no diff and update at once. Find match lines come from the match offsets and the line start offsets of [section 3.4](#34-find-matches), recomputed only when the matches or the content change; diagnostic lines need no work, since the gutter's map is reused.

### 4.4 The widget

`THTextEditorOverviewRulerWidget` takes the line count, the selected line range, the changed line ranges and removal points, the find match lines and the active match's line, the diagnostic lines with their severities, the viewport's fraction of the file, and a callback for scrolling to a fraction. It paints with one `CustomPainter`, whose `shouldRepaint` compares those inputs. `THTextEditorWidget` passes them from the values it already computes in `build` and from a listener on `_textScrollController`.

## 5. Steps

Each step writes its own user strings (EN/PT), help page texts (EN/PT) and `CHANGELOG.md` entry with its code.

1. **Line diff**: the function of [section 4.1](#41-the-line-diff) and its unit tests: insertions, deletions, modifications, deletion at the start and at the end, CRLF text, empty texts on either side, identical texts, and the large-diff fallback.
2. **Saved text**: `savedContent` on `THTextEditorBuffer` and both implementations; controller tests that it follows load, save, save as, revert and reload from disk, and the `.th2` text session baseline.
3. **Ruler widget**: the widget with selection and change dashes and the viewport box, added to `THTextEditorWidget`; the wrapping check of [section 3.1](#31-mapping-lines-to-the-ruler) and the selection and change color check of [section 3.9](#39-colors). Widget tests for dash positions, merged dashes, the minimum height, the end-at-column-0 rule and undo back to the saved text, written to also pass on Windows (see "Test-Specific Rules" in `coding-guidelines.md`).
4. **Click and drag**: scrolling from the ruler, with a widget test.
5. **Find matches and diagnostics**: their dashes in the strip ([sections 3.4 to 3.6](#34-find-matches)) and the find match color check of [section 3.9](#39-colors). Widget tests: match dashes appear and disappear with the find bar, the active match's line has its own color and follows Find next, a multi-line match marks all its lines, diagnostic dashes take their severity's color, the drawing order of [section 3.6](#36-one-strip-drawing-order) where kinds overlap (an error over a warning, a diagnostic over the selection, the selection over a match and a change), and no dash for a diagnostic with no line.
6. **Documentation and messages**: review what the steps wrote and add what is still missing: the ruler in the text editor sections of `assets/help/en/mapiah_home_help.md` and `assets/help/en/th2_file_edit_page_help.md` and their Portuguese versions, the feature's _New features_ entry in `CHANGELOG.md`, and the `TODO.md` item marked done.

## 6. Tests

New test files take the next free `t4…` numbers. Pure tests cover the diff; controller tests cover `savedContent`; widget tests pump `THTextEditorWidget` for a `.th` file and for a `.th2` file in text mode and check the ruler's painter inputs rather than pixels.

## 7. Open decisions

1. **Caret only**: mark nothing (proposed), or mark the caret's line as VS Code does.
2. **`.th2` baseline**: compare with the text session's baseline (proposed, matches `isDirty`), or with the file as last saved to disk, which may differ when canvas changes were not saved before switching to text mode.
3. **Removed lines**: a short dash in the change color (proposed), or a marker of their own shape or color.
4. **Scrollbar**: the ruler beside Flutter's scrollbar (proposed), or replacing it, with the viewport box as the scrollbar thumb, as VS Code does.
5. **Find match dashes when the find bar is closed**: removed with the bar (proposed, as the highlights in the text are), or kept until the query is cleared.
