<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Text Editor Autocomplete

**Date:** 2026-12-13
**Status:** Phases 1 to 4 implemented on 2026-12-13 and phase 5 on 2026-12-16 (see the [phase 1](#phase-1-notes), [phase 2](#phase-2-notes), [phase 3](#phase-3-notes), [phase 4](#phase-4-notes) and [phase 5](#phase-5-notes) notes). Decisions confirmed on 2026-12-13 (see [section 9](#9-decisions)).

## 1. Goal

While the user types in a Mapiah text editor, a small popup next to the caret offers the words that can go there: the commands, the types of points, lines and areas, the options of the element being written, the values an option takes, the `end…` that closes the open block, and, later, the names the project already holds (IDs, stations, surveys, scraps, files). Choosing one inserts it. The popup never changes the text by itself, so a user who ignores it types exactly as today.

It works in every text editor Mapiah has, all of them `THTextEditorWidget` (`lib/src/widgets/th_text_editor_widget.dart`):

* `.th` tabs and `thconfig` tabs, through `THTextEditorTabBodyWidget` (buffer: `THTextEditorController`);
* `.th2` tabs in text mode, through `TH2TextEditBodyWidget` (buffer: `TH2TextEditController`).

The find and replace fields get no autocomplete.

## 2. What exists today

Useful pieces already in the code, which this plan reuses instead of repeating:

| Need | Where it is now |
|---|---|
| The editor field, its key handling, its context menu and its shortcuts | `THTextEditorWidget`: `_handleKeyEvent` (Tab, Esc), `_wrapWithTH2Shortcuts` (Enter, undo/redo in `.th2`), `_wrapWithToggleCommentShortcut`, `_buildContextMenu`. |
| The text, read-only state and language of a buffer | `THTextEditorBuffer` (`content`, `isReadOnly`, `language`, `tokens`). `THTextEditorLanguage` has only `therion` (`.th` and `thconfig` alike) and `th2`. |
| Tokens of the text | `tokenizeTherionText` (`th_text_editor_syntax_highlighter.dart`) for `.th`/`thconfig`; `scanTH2EditorText` (`th2_text_editor_lexer.dart`) for `.th2`, which also joins `\`-continued physical lines into logical lines and tracks the open blocks. |
| Block openers and fold regions | `thTextEditorBlockOpeners`, `buildFoldRegions` (`th_text_editor_fold_aux.dart`). |
| Point, line and area types | `THPointType`, `THLineType`, `THAreaType` (`lib/src/elements/types/`), each with a `nameSet` of the Therion spellings. |
| Which options each element type takes | `MPCommandOptionAux.getSupportedOptionsForPointType`, `…ForLineType`, `…ForLineSegment`, `…ForArea`, `…ForScrap`. |
| The values of choice options | `THOptionChoices*Type` enums (`lib/src/elements/command_options/types/`), such as `on`/`off`/`auto`, `begin`/`end`/`both`/`none`. |
| The Therion spelling of each option | `th2_grammar.dart` (`optionName('…')`, 45 of them) and `th2_file_parser.dart` (`case 'altitude':` …). There is no single table from `THCommandOptionType` to its spelling yet. |
| `.th` and `thconfig` keywords | `th_grammar.dart` (`settingKeyword`, block commands), `th_config_grammar.dart` (`source`, `input`, `layout`, `export`, `select`, `unselect`, settings), and `_thTextEditorKeywords` in the highlighter. |
| The project's surveys, scraps, maps and files | The project tree under `THProjectController` (`THSurveyNode`, `THScrapNode`, `THMapNode`, `TH2FileNode`, …). |

No widget in `lib/` shows a popup anchored to a text caret yet (no `OverlayPortal` or `CompositedTransformFollower` use).

## 3. Behaviour

### 3.1 When the popup opens

* **Automatically**, when the user types a character that can start or continue a word (letter, digit, `_`, `-`, `.`, `/`, `@`) and the place where the caret is has suggestions ([section 4](#4-what-is-suggested-where)) that match what is typed. Typing `-` at an option position opens it with every option of the element, before any letter.
* **On demand**, with _Ctrl+Space_, the only shortcut for it on every platform ([decision 2](#9-decisions)), also with nothing typed yet, so the user can see what may go there.
* **Never**:
  * when the buffer is read-only (`_buffer.isReadOnly`);
  * while an IME composition is active (`_isComposing()`);
  * inside a comment or a quoted string, as the tokens say;
  * when the selection is not just a caret;
  * after a paste, an undo or a redo, a replace from the find bar, or any change that wasn't the user typing one character.
* The setting of [section 6.4](#64-setting) can make it on-demand only, or turn it off.

### 3.2 While it is open

* Typing narrows the list. Backspace widens it again, and closes the popup when the caret goes back before the start of the word.
* It closes when the list becomes empty, the caret leaves the word (arrow keys, a click elsewhere), the user types a character that can't be part of a word (space, `#`, `"`), the field loses the focus, or the text changes from outside (a canvas edit synchronized into `.th2` text, a revert, a baseline change).
* At most a fixed number of rows show at once (a constant in `mp_constants.dart`, say 10); the list scrolls for more.

### 3.3 Keys

While the popup is open, and only then:

| Key | Action |
|---|---|
| Up, Down | Move the highlight; wrap around at the ends. |
| Page Up, Page Down | Move it one page. |
| Tab | Insert the highlighted item. |
| Esc | Close the popup. The next Esc closes the find bar, as today. |

Enter never inserts an item ([decision 3](#9-decisions)): it closes the popup and breaks the line as today, so Enter at the end of a word always does what it always did.

Every other key goes to the field as now. When the popup is closed, Tab and Esc do exactly what they do today: indent/outdent, close the find bar. Tab is handled by `_handleKeyEvent`: the popup must take Tab, the arrows, Page Up/Down and Esc first, and only while it is open.

### 3.4 What inserting does

* It replaces the word the caret is in, from its start up to the caret, with the item's text. The rest of the word after the caret stays (as VS Code's default "insert" mode does).
* An option name gets a space after it when it takes a value, so the popup can open again at once with the option's values ([section 4.1](#41-th2-files)). A command that takes arguments (`point`, `line`, `area`) gets a space after it too, and the popup opens with the types.
* One `_textEditingController.value` assignment, like `_handleTabKey` and Toggle comment, so it is one undo step and goes through `_onTextEditingChanged`: `.th`/`thconfig` tabs become dirty and re-parse, `.th2` text is checked as after any edit.
* The match is case-insensitive; the item is inserted with its canonical spelling.

### 3.5 Ranking

1. Only items that start with the typed text; items that only contain it elsewhere are left out (changed on 2026-12-14).
2. In each group, the most likely first: for `end…`, the one that closes the innermost open block; for options, those the element doesn't have yet before those it has; otherwise alphabetical order.
3. Options already on the line that can't be repeated are left out.

### 3.6 How the popup looks

* A small Material list anchored just below the caret's line, at the left edge of the word being completed, flipped above the line when there is no room below and shifted left at the right edge of the editor.
* Each row: the item in the editor's font and size, then a short grey kind (_keyword_, _point type_, _option_, _value_, _ID_, _station_, _file_…) aligned right.
* It doesn't take the keyboard focus: the field keeps it, so typing goes on normally and the caret keeps blinking.
* Clicking a row inserts it; scrolling the editor closes the popup.

## 4. What is suggested where

The completion engine looks only at the text and the caret, with no parsing by the real grammars: like the highlighter, it is a shallow, line-level reading, and the grammars remain the only authority on what is valid. It finds:

* the **logical line** the caret is on (in `.th2`, joining `\`-continued lines as `scanTH2EditorText` does);
* the **word** being typed and its start;
* the **position** in the line: first word, the word after a given command, the word after `-option`, or a later argument;
* the **open blocks** before the caret (`scrap`, `line`, `area`, `survey`, `centreline`, `map`, `layout`, …), from the same block tracking the lexer and the fold regions use.

### 4.1 `.th2` files

| Where the caret is | Suggestions |
|---|---|
| First word, outside a scrap | `scrap`, and `encoding` on the first line. `##XTHERION##` and `##MAPIAH##` settings lines are not suggested. |
| First word, inside a scrap | `point`, `line`, `area`, `endscrap`. |
| First word, inside a `line` block | `smooth`, `l-size`, `orientation`, `subtype`, `altitude`, `mark`, `size`, `direction`, `gradient`, `adjust`, as `MPCommandOptionAux.getSupportedOptionsForLineSegment` allows for the line's type; then `endline`. Coordinates are not suggested. |
| First word, inside an `area` block | The IDs of the lines in the scrap ([phase 4](#phase-4-names-from-the-file-and-the-project)), then `endarea`. |
| The type after `point <x> <y>`, `line`, `area` | The point, line or area types, from `THPointType`, `THLineType`, `THAreaType`. After `type:`, the `-subtype` values that type knows. |
| `-` at an option position | The options of that element type, from `MPCommandOptionAux.getSupportedOptionsFor…`. |
| After an option that takes a fixed set of values | Its `THOptionChoices*Type` values (`-visibility on`/`off`, `-align` …, `-place` …, `-clip`, `-reverse`, `-close`, `-outline`, `-head`, `-projection plan`/`elevation`/`extended`/`none`, …). |
| After `-scrap` on a point, `-from` / `-name` of a station | Scrap IDs, station names ([phase 4](#phase-4-names-from-the-file-and-the-project)). |
| `end` as first word anywhere | The `end…` that closes the innermost open block first. |

### 4.2 `.th` files

| Where the caret is | Suggestions |
|---|---|
| First word, outside any block | `survey`, `input`, `encoding`, and the setting keywords of `settingKeyword`. |
| First word, inside `survey` | `survey`, `centreline`/`centerline`, `map`, `scrap`, `surface`, `equate`, `join`, `input`, `import`, `endsurvey`. |
| First word, inside `centreline` | `data`, `units`, `calibrate`, `date`, `team`, `explo-date`, `explo-team`, `station`, `fix`, `equate`, `flags`, `extend`, `declination`, `grade`, `cs`, `sd`, `infer`, `instrument`, `mark`, `station-names`, `walls`, `vthreshold`, `endcentreline`. Shot readings are not suggested. |
| After `data` | The data styles (`normal`, `diving`, `cartesian`, `cylpolar`, `dimensions`, `nosurvey`, `topofil`), then the reading names (`from`, `to`, `length`, `compass`/`bearing`, `clino`/`gradient`, …). |
| After `units` | The quantities and units it takes. |
| After `flags` | `surface`, `duplicate`, `splay`, `approximate`, and `not`. |
| `-` after a block command | Its options (`-title`, `-entrance`, `-declination`, `-person-rename`, `-namespace` for `survey`; `-id`, `-author`, `-title`, … for `centreline`). |
| After `input` | File paths ([phase 4](#phase-4-names-from-the-file-and-the-project)). |
| `end` as first word | The `end…` of the innermost open block first. |

### 4.3 `thconfig` files

| Where the caret is | Suggestions |
|---|---|
| First word, outside a block | `source`, `input`, `layout`, `export`, `select`, `unselect`, `cs`, `encoding`, `language`, `text`, `system`, `setup3d`, `sketch-warp`, `maps`, … as `th_config_grammar.dart` and the Therion book list them. |
| First word, inside `layout` | The layout commands (`scale`, `base-scale`, `symbol-set`, `symbol-hide`, `symbol-show`, `color`, `map-header`, `legend`, `language`, `units`, `grid`, `north`, `copy`, `code`, `endcode`, …), then `endlayout`. |
| After `export` | `model`, `map`, `atlas`, `database`, `continuation-list`, `survey-list`, `cave-list`; after `-fmt`/`-format`, the formats of that export type; after `-o`/`-output`, a file name with the extension of the format. |
| After `-layout`, `-proj`/`-projection` | Layout names defined in the project; `plan`, `elevation`, `extended`, `none`. |
| After `select`/`unselect` | Survey and map names of the project, as `name@survey.path` ([phase 4](#phase-4-names-from-the-file-and-the-project)). |
| After `source` | File paths ([phase 4](#phase-4-names-from-the-file-and-the-project)). |

### 4.4 Where the words come from

The engine must not grow its own copy of the Therion vocabulary that drifts away from the parsers. So:

* Element types, options per type and option values come from the existing enums and `MPCommandOptionAux`, as listed in [section 2](#2-what-exists-today).
* A new table `THCommandOptionType` → Therion spelling (for example a `thName` getter, or a `const Map` next to the enum) becomes the one place for option spellings. `th2_grammar.dart` and `th2_file_parser.dart` may start using it later; this plan doesn't require that, but a test checks that every spelling in the table is one the parser reads.
* The `.th` and `thconfig` keyword lists move into one new file, `lib/src/auxiliary/th_text_completion_vocabulary.dart`, organized by block. A test checks it against the grammars (`THGrammar`, `THConfigGrammar`): see [the phase 1 notes](#phase-1-notes) for what it can check.
* The highlighter's `_thTextEditorKeywords` keeps its own list; joining the two is left for later.

## 5. Phases

Each phase is its own branch and merge, with tests written before the code. `.th` and `thconfig` come first ([decision 4](#9-decisions)): they have no canvas, so their text editor is the only way to write them.

### Phase 1: the engine, for `.th` and `thconfig`

* New pure file `lib/src/auxiliary/th_text_completion_aux.dart`:

  ```dart
  class THTextCompletionAux {
    /// What to suggest at [value]'s caret, or `null` when nothing.
    static THTextCompletionResult? complete({
      required TextEditingValue value,
      required THTextCompletionDialect dialect,
      THTextCompletionNames names = THTextCompletionNames.empty,
      bool isExplicit = false,
    });

    /// [value] with [item] inserted for [result]'s word.
    static TextEditingValue apply(
      TextEditingValue value,
      THTextCompletionResult result,
      THTextCompletionItem item,
    );
  }
  ```

  * `THTextCompletionResult`: the `TextRange` of the word to replace and the ordered `List<THTextCompletionItem>`.
  * `THTextCompletionItem`: `label`, `insertText`, `kind` (an enum `THTextCompletionKind`), and whether the popup should open again after inserting it ([section 3.4](#34-what-inserting-does)).
  * `THTextCompletionDialect`: `th2`, `thData`, `thConfig`. `THTextEditorLanguage` has no `thconfig` value and its tokenizer and fold choices don't need one, so the buffer gets a new getter, `completionDialect`, instead of a new language. `THTextEditorController` knows from its file node whether it edits a `.th` or a `thconfig` file.
  * `THTextCompletionNames`: the names of [phase 4](#phase-4-names-from-the-file-and-the-project); empty until then.
  * `isExplicit`: _Ctrl+Space_; allows an empty word.
* `th_text_completion_vocabulary.dart` ([section 4.4](#44-where-the-words-come-from)) and the rules of [sections 4.2](#42-th-files) and [4.3](#43-thconfig-files), except names.
* `completionDialect` in `THTextEditorController`, and in `TH2TextEditController` (always `th2`, used from phase 3).
* Works on `\n` line breaks and keeps a `\r` before them out of the word, as `_outsideLineEnding` does for Enter (needed from phase 3, since `.th2` text can have CRLF endings).

No UI in this phase: it is unit tested only.

#### Phase 1 notes

As implemented, unlike or beyond what this plan first said:

* **Where the words come from.** The vocabulary was taken from the keyword tables of the Therion sources (`thdata.h`, `thdataleg.h`, `thdataobject.h`, `thsurvey.h`, `thmap.h`, `thscrap.h`, `thsurface.h`, `thimport.h`, `thjoin.h`, `thinput.cxx`, `thconfig.cxx`, `thlayout.h`, `thexporter.h`, `thexp*.h`, `thselector.cxx`, `thtflength.h`, `thtfangle.h`), not from memory of the Therion book. So, for example, `-namespace` takes only `on` and `off`, and the export formats are exactly those each export type reads. Where Therion accepts several spellings of one word (`metre`/`meter`, `shp`/`shapefile`/`esri`), only the usual ones are offered.
* **The grammar check.** Both grammars end in a general command that reads any word, so "every keyword parses" can't reject anything. The test (`t4090`) checks instead that every block and statement keyword with a rule of its own (`survey`, `endsurvey`, `centreline`, `map`, `equate`, `source`, `export`, `select`, …) parses with that rule, and that every setting keyword of the grammars is offered. `layout` is left out of the first check, since `THConfigFileParser` finds `layout` blocks by their lines, not with the statement grammar. The grammar tries `station` before `station-names`, so a `station-names` line parses as a general command; both give the same element, so the test lets it be.
* **Code.** `THTextCompletionAux` (`th_text_completion_aux.dart`), its types (`th_text_completion_types.dart`) and `THTextCompletionVocabulary` (`th_text_completion_vocabulary.dart`), as [above](#phase-1-the-engine-for-th-and-thconfig). `THTextEditorBuffer.completionDialect` is implemented by both buffers: `TH2TextEditController` gives `th2`, for which `complete` returns `null` until phase 3; `THTextEditorController` gives `thConfig` for a configuration file of the project and `thData` for a data file, and, outside a project, goes by the file name.
* **One list of centreline commands.** `thCentrelineCommands` (`th_centreline_commands.dart`) is shared with `THCentrelineAux`, the station index's centreline reader, which kept its own copy without `shape`, and so read a `shape` line as data.
* **Values insert no space.** Only commands and options that take something after them add a space; an inserted value doesn't, since what follows it is free.
* **Blocks.** A `source` line opens a block only when nothing follows `source` on it (the multi-line form), and that block offers the `.th` commands. A block word counts only where it can open a block (`line` and `area` only inside a `scrap`, `code` only inside a `layout`).

### Phase 2: the popup in the editor

* New widget `lib/src/widgets/th_text_editor_completion_popup_widget.dart`: the list of [section 3.6](#36-how-the-popup-looks), given the items, the highlighted index and an `onSelected` callback. It holds no state of its own.
* In `THTextEditorWidget`:
  * the state: the current `THTextCompletionResult?` and the highlighted index, in the widget state (it is UI state of one field, like the find bar's focus, not buffer data);
  * after each accepted typed character in `_onTextEditingChanged`, recompute it with `THTextCompletionAux.complete`, following [section 3.1](#31-when-the-popup-opens); "typed one character" is: the text grew by one character, at the caret, and the selection is collapsed after it;
  * the popup is shown with an `OverlayPortal` whose child is positioned at the caret. The caret's place comes from the field's `RenderEditable` (`getLocalRectForCaret`), reached through a `GlobalKey` on an `EditableText` ancestor search, or else computed from the line index × `_lineHeight` and a `TextPainter` of the line's text before the word, with `_thTextEditorTextStyle`, minus `_textScrollController.offset`: the overlay already relies on that style placing characters exactly where the field does. Proportional fonts chosen in the font setting must still place it correctly; a test covers one;
  * the keys of [section 3.3](#33-keys): a `Shortcuts`/`Actions` pair (or the first check in `_handleKeyEvent`) that is only enabled while the popup is open, placed so it wins over the Tab handler and the Esc that closes the find bar. Enter is not one of them: it closes the popup and goes on as today. Their `isEnabled` returns `false` when it is closed, so the key goes on as today;
  * _Ctrl+Space_ next to the toggle comment shortcut, in `.th`, `thconfig` and `.th2` text tabs, not in the find fields;
  * closing on blur, on external text changes (`build` resynchronizing `content`, `_onBaselineChanged`), and on scrolling (`_onTextScrolled`).
* The setting of [section 6.4](#64-setting).
* Help, shortcuts page and CHANGELOG ([section 7](#7-help-and-changelog)), for `.th` and `thconfig` tabs.

#### Phase 2 notes

As implemented, unlike or beyond what this plan first said:

* **Where the list is drawn.** It is a `Positioned` child of the editor's own `Stack` (the one holding the syntax overlay and the field), not an `OverlayPortal`: the list then never leaves the text area, and the flip above the line and the shift at the right edge keep it inside. It is wrapped in `ExcludeFocus`, so the field keeps the focus.
* **Its place.** It comes from the field's own layout: `RenderEditable.getLocalRectForCaret` at the start of the word, reached from the field's focus node, measured after the frame that opens the list. Wrapped lines and any font, proportional or not, place it right, so no font-specific test is needed; `t4091` checks it against the same caret rectangle, below the word and, at the bottom of the editor, above it.
* **What closes it.** Any caret move that isn't typing at the word's end (arrow keys included), any change that isn't one character typed or deleted (a paste, undo, Enter's line break), a refused edit, the field losing the focus, scrolling the text, and a change from outside (revert, a new baseline). Backspace back past the word's start closes it, since there is then nothing to complete.
* **Kinds.** Only the kinds phase 1 produces have labels (`keyword`, `option`, `value`); the others come with the phases that produce them.
* **Accessibility.** Each row is a `Semantics` button with its word and kind; the highlighted one is `selected` and a live region, instead of a `SemanticsService.announce` call.
* **The setting** is an enumeration setting, `MPTextEditorAutocomplete` (`automatic`, `manual`, `off`), shown in the settings page's text editor section like the other enumeration settings.
* **Tests.** `t4091`. Typing in widget tests goes through `TestTextInput.updateEditingValue`, one character at a time; the Enter key doesn't type a line break there, so the test checks that the list doesn't take Enter and then types the line break.

### Phase 3: `.th2` text mode

* The `THCommandOptionType` spelling table of [section 4.4](#44-where-the-words-come-from).
* The `.th2` rules of [section 4.1](#41-th2-files), except names.
* The popup in `.th2` text tabs. There Enter is handled by `_THTextEditorEnterAction`: it must close the popup and then break the line as today.
* Help and CHANGELOG updated to say it works in `.th2` text mode too.

#### Phase 3 notes

As implemented, unlike or beyond what this plan first said:

* **Where the code is.** `TH2TextCompletionVocabulary` (`th2_text_completion_vocabulary.dart`) holds the `.th2` rules; `THTextCompletionAux` keeps the shared reading of the text (word, logical line, open blocks, comments and quotes) and hands `.th2` lines to it. It has no word lists of its own: types from `THPointType`/`THLineType`/`THAreaType`, options from `MPCommandOptionAux`, spellings from the new `THCommandOptionType.thName`, values from the `THOptionChoices*Type` enums (`inChoice` → `in`, `defaultChoice` → `default`, camelCase → hyphenated), `THProjectionModeType` and `MPCommandOptionAux.supportedSubtypes`, plus the named `-scale` sizes from the grammar.
* **`point` doesn't reopen the list**, unlike test 15 above: its coordinates come next, which have no suggestions. `line` and `area` reopen it with their types. Types and values insert no space; options and `point`/`line`/`area`/`scrap` do.
* **`encoding`** is offered at the top level only before any command (comments and `##XTHERION##` lines don't count), with its values.
* **Options Therion doesn't read on the command line are left out**, though `MPCommandOptionAux` lists them for the element: `-subtype` on areas (an area's subtype is written `u:subtype`, and Therion has no `-subtype` area option) and `-altitude` on `line wall` (Therion's `thline::parse_altitude` needs a line point, so it is offered as the line point option `altitude`).
* **The parser check** (test 20) goes further than the spellings table: `t4092` builds, for every point, line and area type and for the scrap, a line with every option the list offers there and the first value it offers (or a sample), parses it with `TH2FileParser` and checks each option was read with that spelling; and, in a `line` block, every line point option. It found two mismatches: the two above, and a grammar bug, fixed here: a line point's `gradient` read `begin/end/both/none/point` instead of Therion's `none/center/point`.
* **Read-only.** The list closes when the buffer becomes read-only (Mapiah applying or saving the text), not only when it is asked for while read-only.
* **Kinds.** `point type`, `line type` and `area type` labels were added.
* **Tests.** `t4092` (engine) and `t4093` (`.th2` text tab: `po` → `point `, `line ` reopening with the types, an option reopening with its values, Enter through `_THTextEditorEnterAction` keeping CRLF, one Ctrl+Z, read-only, a canvas change).

### Phase 4: names from the file and the project

`THTextCompletionNames` gets filled, and the engine suggests:

* **In `.th2`**: the IDs of the lines in the current scrap, inside an `area` block (from the text, by a shallow scan of `-id` options before the caret, so it also works while the file doesn't parse); scrap IDs after `-scrap`; station names of the project after `-name` on a `station` point.
* **In `.th` and `thconfig`**: survey names (with their `@` paths), map and scrap IDs for `select`, `unselect`, `-map`, `join`, `equate`, from the project tree of `THProjectController`; station names inside the `centreline` being written, from its own lines.
* **File paths** after `input` and `source`: the files and folders next to the edited file, relative to it, listing `.th`, `.th2` and `thconfig` files first. The folder is read off the UI thread and cached per folder for a few seconds; the popup shows what it has and updates when the listing arrives. A path being typed (`caves/ma`) lists that folder.

The names are computed when the popup opens, not on every keystroke, and not kept in the buffer controllers.

#### Phase 4 notes

As implemented, unlike or beyond what this plan first said:

* **Where the code is.** `THTextCompletionNameRules` (`th_text_completion_name_rules.dart`) decides where names go and reads the names of the text itself; `THTextCompletionNamesAux` builds `THTextCompletionNames` from the project tree and the station index (`THProjectController.stationIndex`, from the equate and `cs` plan); `THTextCompletionDiskCache` reads folders and `.th2` files without blocking. `THTextEditorBuffer.completionFilePath` gives the widget the edited file.
* **Lazy names.** Each list of `THTextCompletionNames` is built the first time the engine reads it, so typing where no names go costs nothing. The widget builds a new `THTextCompletionNames` when the list opens and keeps it while the list stays open.
* **Full and relative names.** The names hold full names (`1@first.main`; surveys as `first.main`, as Therion's `select` resolves them). The engine names them from the survey at the caret: the surveys open in the text before it (except those with `-namespace off`), then those around the file in the project (`THStationIndexAux.namespaceOf`). A name outside those surveys is left out, since Therion names resolve downward only. `select` and `unselect` take full names.
* **Where names go.** `.th`: after `input` paths; after `equate` stations; after `join` scraps, and lines and points with an ID, each line followed by its first and last points and its marks; inside a `map` block, maps and scraps as first words (the plan's `-map` matches no Therion option, so this replaces it); inside a `centreline`, stations after `fix` and `station` (first argument) and `equate`, `extend` and `mark` (any). `thconfig`: after `input` and `source` paths; after `select` and `unselect` surveys, maps and scraps; after `export … -layout` the layouts of the text and of the project (section 4.3, which needed names). `.th2`: after `join`, as in `.th`, plus the text's own objects; inside an `area` block, line IDs; after `-name` (a `station` point) and `-from` (an `extra` point) stations; after `-scrap` (a `section` point) the file's and the project's scraps. These commands and options now reopen the list.
* **Line IDs** come from the whole scrap, also after the area (Therion reads an area's lines wherever they are in the scrap), and leave out the IDs the area already lists. `endarea` stays first, as every block's `end…` does, unlike the table of section 4.1.
* **A centreline's stations** come from its data lines, in the columns of its last `data` line (`from`, `to`, `station`; Therion's default `from to` before any), or, for interleaved data (`newline`), from the station lines; `-` and `.` don't count.
* **`.th2` scraps.** The project tree doesn't hold the scraps of `.th2` files, so their `scrap` lines are read from disk, in the background, as folders are.
* **Disk reads.** Folders and `.th2` files are read asynchronously and kept for 5 seconds (`mpTextCompletionDiskCacheSeconds`), at most 1000 entries a folder (`mpTextCompletionFolderMaximumEntries`). While a read goes on the list shows what it has; when it arrives, the list is shown again if the text and the caret are still the same. Hidden entries are listed only when the name typed starts with `.`; the edited file itself is left out.
* **Kinds.** `line ID`, `station`, `survey`, `map`, `scrap`, `layout`, `file` and `folder` labels were added (PT: `topografia` and `croqui`, as Mapiah's other PT strings say).
* **Tests.** `t4094` (engine, with fake names and folders), `t4095` (names from a real project, the disk cache) and `t4096` (a `.th` tab listing files after the read arrives, a folder reopening the list, a stale read opening nothing; a `.th2` area offering line IDs).

### Phase 5: block snippets

Inserting a block opener from the popup also adds the matching `end…` line below it, with the caret back on the opener's line after the inserted word and its space, so the user can go on with the block's arguments; the empty line between them gets the block's indentation, as Enter's auto-indent would give it. It is one undo step, on by default ([decision 5](#9-decisions)).

* Openers: `survey`, `centreline`/`centerline`, `map`, `scrap`, `surface` and `source` (multi-line form) in `.th`; `layout` and `source` in `thconfig`; `scrap`, `line` and `area` in `.th2`.
* No `end…` is added when the next non-empty line at the same indentation already is that `end…`, so completing a word inside an existing block, or retyping an opener, doesn't add a second one.
* Only when inserting from the popup: typing the word by hand adds nothing.
* A second setting, `MPSettingID.TextEditor_AutocompleteBlockEnds` (on by default), turns it off; it is shown under the autocomplete setting and disabled when autocomplete is _Off_.
* Tests: each opener in each dialect gets its `end…` and the caret ends where described; one Ctrl+Z removes both lines' changes; an existing `end…` below is not duplicated; with the setting off, only the word is inserted.

#### Phase 5 notes

Implemented on 2026-12-16, with these changes from the above, confirmed by the user:

* **Openers.** The words that open a block where they are offered: in `.th`, `survey`, `centreline`, `map`, `scrap`, `surface`, and `line` and `area` in a scrap (`centerline` and `source` aren't offered there); in `thconfig`, `layout` and also `code` in a layout, which the list above left out; in `.th2`, `scrap`, `line` and `area`. `source` gets no `endsource` in `thconfig`: it mostly names a file on its own line, and the popup can't tell which form the user is starting.
* **No space after words that take no arguments.** `centreline` and `surface` are inserted without a space, as before, and the caret stays right after them.
* **Already closed.** Instead of only the next non-empty line at the same indentation, the lines below are scanned for the first `end…` that closes no block opened below the opener's line. When it is the opener's `end…` at the opener's indentation, the block is already closed and nothing is added; another `end…`, or the same one at another indentation, closes a block around it (a survey in a survey), so the `end…` is added. Unindented `.th2` files work, since their `end…` lines are at the opener's indentation too.
* **Code.** `THTextCompletionItem.blockEnd`, set by `complete` for first words that open a block; `THTextCompletionAux.apply` adds it when its `addsBlockEnd` is set, breaking lines with the buffer's `lineEnding` and inserting after the end of the opener's line, before a `\r`. `THTextEditorWidget._acceptCompletion` passes `MPSettingsController.textEditorAutocompleteBlockEnds`. The settings page disables the switch while the autocomplete draft value is _Off_.
* **Tests.** `t4108` (`apply` for each dialect, CRLF, existing ends, the setting off) and `t4109` (the setting and its switch); `t4091` and `t4093` check the caret, one Ctrl+Z, CRLF and the setting off in the editors.

## 6. Details

### 6.1 Performance

* `complete` reads only the caret's logical line and, for the open blocks, the text before the caret. The open-block scan reuses the buffer's tokens or fold regions when they are current, and otherwise scans backwards for block keywords only, so typing in a large `.th2` file stays instant. A unit test runs it on a 20 000-line generated file and checks the median time stays below 500 ms: a guard against a blow-up, such as a scan that grows with the square of the file, not a check of the one-frame goal, which a test sharing the processor with the other test shards can't measure reliably.
* Phase 4 names come from data that already exists (project tree, text) or from a cached, asynchronous folder listing.

### 6.2 Undo

Inserting is one undo step ([section 3.4](#34-what-inserting-does)), in `.th`/`thconfig` tabs through the field's `UndoHistoryController` and in `.th2` through `_handleHistory`, like Toggle comment. Opening, moving in or closing the popup changes nothing to undo.

### 6.3 Accessibility

The popup's rows are `Semantics` buttons with the item and its kind. The highlighted one is announced when it changes (`SemanticsService.announce`), since the focus stays in the field.

### 6.4 Setting

New `MPSettingID.TextEditor_Autocomplete` (`MPSettingType` for a choice, as other choice settings do), with three values:

* _Automatic_ (default): [section 3.1](#31-when-the-popup-opens).
* _Only with Ctrl+Space_: never opens by itself.
* _Off_: never opens; _Ctrl+Space_ does nothing.

Shown on the settings page in the text editor group, next to the font family and size. The widget reads it through `mpLocator.mpSettingsController`, inside the existing `Observer`.

### 6.5 Localization

New `.arb` keys, kept in key order, in `intl_en.arb` and `intl_pt.arb`, then `flutter gen-l10n`:

* the setting's title and its three values;
* the block ends setting of [phase 5](#phase-5-block-snippets);
* each `THTextCompletionKind` label: keyword, point type, line type, area type, option, value, ID, station, survey, scrap, file, folder.

The suggested words themselves are Therion syntax and are never translated.

## 7. Help and changelog

* `assets/help/{en,pt}/th2_file_edit_page_help.md`: in "Project text editor" (phase 2) and "Text mode" (phase 3), what the popup offers, how to choose (Tab, click), that Enter keeps breaking the line, Esc, _Ctrl+Space_, and the setting; the block ends of phase 5.
* `assets/help/{en,pt}/keyboard_shortcuts_main.md`, "Text editor" table, in alphabetical order: _Show suggestions_ / _Mostrar sugestões_, _Ctrl+Space_; and the popup's keys.
* The settings page help, if it lists the text editor settings.
* `CHANGELOG.md`: one "New features" entry in the unreleased version in phase 2, extended by later phases. This is a MINOR change: check the unreleased version number then, as `AGENTS.md` asks.

## 8. Tests

Written before the code, in each phase. Use the next free numbers when each phase starts (the highest was `t4083` when this plan was written; phase 1 took `t4090`).

**Unit tests of `THTextCompletionAux`**, phase 1 (`.th` and `thconfig`):

1. First word outside any block of a `.th` file offers `survey`, `input`, `encoding` and the setting keywords; inside `survey`, the survey commands and `endsurvey`; inside `centreline`, the centreline commands and `endcentreline`.
2. `data ` offers the data styles; `data normal ` the reading names; `flags ` the flags and `not`.
3. `survey cave -` offers the `survey` options; `centreline -` those of `centreline`.
4. First word of a `thconfig` file offers its commands; inside `layout`, the layout commands and `endlayout`.
5. `export ` offers the export types; `export map -fmt ` the formats of `map`; `-proj ` the projections.
6. `end` ranks the `end…` of the innermost open block first.
7. Nothing in a comment, in a quoted string, or with a selection.
8. `apply` replaces only the word up to the caret, adds a space after a command or an option that takes a value, and puts the caret after it; applying with a case-different prefix inserts the canonical spelling.
9. Matching is case-insensitive; prefix matches rank before contains matches.
10. The vocabulary and the grammars agree, as [the phase 1 notes](#phase-1-notes) describe.
11. Performance on a large generated file ([section 6.1](#61-performance)).

Phase 3 (`.th2`):

12. First word inside a scrap offers `point`, `line`, `area`, `endscrap`; outside a scrap, `scrap`.
13. `point 10 20 st` offers `station`, `stalactite`, `stalagmite`, … and nothing that isn't a point type.
14. `point 10 20 station -` offers exactly the options `MPCommandOptionAux` allows for `station`; `-` after `line wall` those of `wall`.
15. Options already on the line that can't repeat are left out.
16. `-visibility ` offers `on`, `off`; `-align ` offers the align values.
17. `end` inside a `line` block inside a scrap ranks `endline` first.
18. A `\`-continued line: options after the continuation are those of the element on the first physical line.
19. CRLF text: the word never includes the `\r`.
20. Every option spelling in the `THCommandOptionType` table is read by `TH2FileParser`.

Phase 4: line IDs in an `area` block, scrap IDs after `-scrap`, survey names after `select`, file paths after `input` using a temporary folder (done in `t4094` to `t4096`, see the [phase 4 notes](#phase-4-notes)).

**Widget tests**, phase 2 (`.th` and `thconfig` tabs):

1. Typing `su` as the first word in a `.th` tab shows the popup with `survey`; Tab inserts `survey ` and the tab becomes dirty.
2. Clicking a row inserts it.
3. Enter with the popup open closes it and inserts the auto-indented line break, inserting no item.
4. Up/Down move the highlight and wrap; Page Up/Down move a page.
5. Esc closes the popup and leaves the find bar open; a second Esc closes the find bar.
6. With the popup closed, Tab still indents and Esc still closes the find bar.
7. One Ctrl+Z after inserting restores the text before it.
8. No popup while composing, after a paste, or in the find field; _Ctrl+Space_ there does nothing.
9. _Ctrl+Space_ with nothing typed opens it with every item that fits.
10. The popup closes on blur, on scrolling, when the caret moves out of the word, and on a revert.
11. The popup is placed below the caret's line, at the word's start, with the default font and with a proportional font; above the line near the bottom edge.
12. The setting: _Only with Ctrl+Space_ never opens it by itself; _Off_ never opens it.
13. PT strings: the kind labels and the setting read in Portuguese.
14. The same in a `thconfig` tab.

Phase 3 (`.th2` text tabs):

15. Typing `po` as the first word of a scrap line shows `point`; Tab inserts `point ` and the popup reopens with the point types.
16. Enter with the popup open closes it and breaks the line through `_THTextEditorEnterAction`, keeping the file's line ending.
17. One Ctrl+Z after inserting undoes it through the TH2 text history.
18. No popup in a read-only buffer (while Mapiah applies or saves the text); it closes when the canvas changes the text.

## 9. Decisions

Confirmed on 2026-12-13:

1. **Opens automatically** by default, with the setting of [section 6.4](#64-setting) to make it on-demand only or turn it off.
2. **Shortcut**: _Ctrl+Space_ only, on every platform. Users whose system takes it (macOS input source switching, some Linux input methods) still get the automatic popup.
3. **Only Tab inserts** an item. Enter always breaks the line as today, closing the popup.
4. **`.th` and `thconfig` first** (phases 1 and 2), then `.th2` text mode (phase 3).
5. **Block snippets** wanted, on by default, with a setting to turn them off ([phase 5](#phase-5-block-snippets)).
6. **No option descriptions** in this plan.
