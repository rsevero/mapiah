<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# New `.th` and `.th2` Files Inside an Open Project

**Date:** 2026-12-11
**Status:** Implemented on 2026-12-11, with these changes from section 4: (1) tree nodes don't store the `endLineNumber` of their include line: a reused file node can keep the line number of an earlier version of the including file, so the include line of a file row is found by resolving the including file's `source`/`input` paths (`THProjectNewFileAux._includeLineNumber`); (2) the new file is written with `MPNewProjectFileAux.writeNewFile` directly, not through a new `THProjectControllerOperations.createFileExclusive`, and the controller tests use real temporary folders; (3) the result statuses are `added`, `failed` and `projectChanged`; (4) the anchors a row offers are the ones `THProjectNewFileAux.plan` finds a place for, so rows inside a configuration file's multi-line `source … endsource` block offer none. Earlier: proposed; all decisions in [section 3](#3-decisions) confirmed by the user on 2026-12-11. The user set the menu of decision 1, where _inside_ goes in a configuration file (at the beginning, after `encoding`, decision 2), and that a taken scrap id gets the next free one instead of blocking _Create_ (decision 5). Checked against `main` at `c34960ed`. Closes the `TODO.md` item _Create th and th2 files inside an existing project._

## 1. Goal

While a project is open, the user can add a new `.th` or `.th2` file to it from the project tree: Mapiah writes the new file with starter content and adds the `source` or `input` line that makes Therion read it, so the file shows up in the tree at once and is ready to edit or draw in.

In Therion a file is part of a project only when something reads it: the configuration file `source`s data files, and a `.th` file `input`s other `.th` and `.th2` files. So creating a file on disk isn't enough. Both halves are needed: the file, and the line that includes it.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Project tree rows | `THProjectTreeNodeWidget` (`th_project_tree_node_widget.dart`) | Tap opens a file (`.th2` in a canvas tab, `.thconfig`/`.th` in a text tab) or jumps to a survey's line. Only `TH2FileNode` rows have a right-click menu (`_menuChildren`: Add scrap, show/hide scraps, Create all THIDs, Reload). |
| Row context menu | `THProjectTreeRowContextMenuWidget` | Shared right-click menu with a lazy `menuChildrenBuilder`; an empty list opens no menu. |
| Missing files | `THMissingFileNode` (`requestedPath`, `absolutePath`, `sourceFilePath`, `lineNumber`) | A `source`/`input` whose target isn't on disk. Tapping it shows `showMissingFileNotice`. |
| Tree nodes | `lib/src/elements/th_project/` | `THConfigFileNode`, `THDataFileNode`, `TH2FileNode`, `THSurveyNode` (`survey`, `fullNamespace`, `sourceFilePath`, `lineNumber`), `THScrapNode`, … |
| Survey element | `THSurvey` (`th_data/th_survey.dart`) | Keeps `children` and the verbatim `endLine`, but not the line number of `endsurvey`. |
| Path resolution | `THProjectPathResolver.resolve` | Resolves a directive argument against the including file's folder, adding a default extension when there is none. |
| Writing a path argument | `THDirectiveLineAux.argument(path)` | Quotes a path when Therion would otherwise read it differently. |
| Relative paths | `THDirectiveRewriteAux._relativeRawPath` (private), `MPDirectoryAux.relativePathFromReferencePath` | Relative path from one file's folder to another, as Save As writes it. |
| Starter contents and names | `MPNewProjectAux` (`mp_new_project_aux.dart`) | `validateName`, `thContent`, `th2Content`, exclusive file creation and cleanup in `createProject`. The new-project dialog is `MPNewProjectDialogWidget`. |
| Editing a project file programmatically | `THProjectController.registerTextContentChange(...)` then a dirty-preserving reparse | The precedent is Save As (`saveTextProjectFileAs`, `th_project_controller.dart:~1350`): rewritten referencing files become dirty, are reparsed with content overrides, and are saved only by Save/Save All. |
| Open text tabs | `THTextEditorController.setContent` | Registers its buffer with the project. An open tab doesn't pick up a change made with `registerTextContentChange` directly: its buffer keeps the old text. |

## 3. Decisions

All confirmed by the user on 2026-12-11.

1. **The menu**: right-clicking a project tree row offers up to three submenus, each with _.th file…_ and _.th2 file…_:
   * _Include new file before_: the new line goes right before the element's first line (the `survey`, `centreline`, `map` or `scrap` line of a block, or the `source`/`input` line of an included file).
   * _Include new file inside_: the new line goes inside the element, so the new file belongs to it.
   * _Include new file after_: the new line goes right after the element's last line (its `endsurvey`, `endcentreline`, `endmap` or `endscrap` line, or the last continuation line of a directive).

   _Before_ and _after_ put the new file next to the element, at the same level: after a survey, the new file is the survey's sibling, not part of it. Only _inside_ makes it part of the element.
2. **Which rows get which submenus**:

   | Row | Before | Inside | After |
   |---|---|---|---|
   | Root configuration file (`THConfigFileNode`) | – | ✓ | – |
   | Root `.th` file, when the project's root is a `.th` file | – | ✓ | – |
   | `.th` file included by another file (`THDataFileNode`) | ✓ | ✓ | ✓ |
   | Survey (`THSurveyNode`) | ✓ | ✓ | ✓ |
   | `.th2` file (`TH2FileNode`), missing file (`THMissingFileNode`), centreline, map, inline scrap of a `.th` file | ✓ | – | ✓ |

   * _Inside_ is offered only where an `input` or `source` line can go and be read as part of the element: a configuration file, a `.th` file and a survey. A `.th2` file can't include other files, and centreline, map and scrap blocks can't hold an `input`.
   * Where _inside_ goes:
     * a configuration file: at its beginning, right after its `encoding` line, or as the first line when it has none (the user's choice, 2026-12-11);
     * a `.th` file: if the file's top-level content is a single `survey … endsurvey` block (the usual case, and the one _New project_ creates), just before that block's `endsurvey`, so the new file belongs to that survey; otherwise at the end of the file;
     * a survey: just before its `endsurvey`, in the file that holds the survey (`sourceFilePath`).
   * Keyword: `source` in a configuration file, `input` in a `.th` file. For _before_/_after_ it is the keyword of the file that holds the element; for _inside_, that of the element's own file (an included `.th` file's _inside_ writes `input` into that `.th` file, not into the file that includes it).
   * Indentation: _before_/_after_ use the element's own indentation; _inside_ a block uses the indentation of the block's children, or the opening line's indentation plus two spaces when it has none; _inside_ a configuration file uses none.
   * A block without its closing line (no `endsurvey`, …) gets no _after_ and no _inside_, since there is no place to put the line safely.
   * On a `TH2FileNode` row, the submenus come after its existing entries, behind a divider. The empty-state header (no project open) is unchanged: _New project_ already covers it.
3. **Missing files**: a `THMissingFileNode` row gets a right-click entry _Create file_ when its `absolutePath` ends in `.th` or `.th2`. It writes the file at that path with the starter content of decision 5, creating missing folders on the way, and changes no other file: the `source`/`input` line is already there. The notice shown on tap mentions the entry.
4. **The dialog**: a small _New file_ dialog, built like `MPNewProjectDialogWidget`:
   * _File name_: a text field, without extension; the extension comes from the menu entry. Name rules are those of _New project_ (`MPNewProjectAux.validateName`: ASCII letters, digits, `_`, `-`, not starting with `-`, at most 64 characters), because the name is also the survey or scrap id (decision 5).
   * _Folder_: starts at the including file's folder; _Browse_ opens the system folder picker there. Any folder is accepted. The directive gets the relative path from the including file's folder, with `/` separators on every system (Therion's own), written with `THDirectiveLineAux.argument`.
   * Below the fields: the file that will be created and the line that will be added, with the file it goes into, e.g. `input sections/north.th2` → `cave.th`, updated while typing.
   * _Create_ is disabled, with the reason under the field, when the name is invalid, when the file already exists (no overwrite, ever), or when the including file already reads a file with that resolved path (it would be read twice). _Create_ and _Cancel_ sit in an `MPDialogBottomWidget`.
5. **Starter content**, UTF-8, LF line endings, final newline, matching _New project_:
   * `.th`:
     ```
     encoding UTF-8
     survey <name>
     endsurvey
     ```
   * `.th2`:
     ```
     encoding UTF-8
     scrap <name>-s1
     endscrap
     ```
   For _Create file_ on a missing file (decision 3) the name is the file's base name. When that isn't a valid name, the file gets only the `encoding UTF-8` line, so no invalid id is written.

   The `.th` gets its own survey because that is how Therion projects keep station names apart. A `.th2` scrap id only has to be unique within its survey. When the survey the new line lands in (decisions 1 and 2) already has a scrap called `<name>-s1` in the tree, Mapiah uses the next free one, `<name>-s2`, `<name>-s3`, …, and the dialog's preview shows the id it will use. A taken id never disables _Create_ (the user's choice, 2026-12-11).
6. **What is written when**: the new file is written to disk at once, exclusively (`createSync(exclusive: true)`, as `MPNewProjectAux.createProject` does), because the include line must point to something real. The include line is an ordinary edit of the including file: it becomes dirty and is written by Save or Save All, as the files rewritten by Save As are. Mapiah never writes the including file behind the user's back, which could also commit unrelated unsaved edits in it. If the user closes the project without saving, the new file stays on disk, unreferenced, which is harmless.
7. **Including file open in a text tab**: the edit goes through that tab's `THTextEditorController.setContent`, so the buffer, its undo history and the project stay in step. Otherwise it goes through `THProjectController.registerTextContentChange`. Either way the edit is made on the file's current content (pending edits included), not on the disk copy.
8. **After creating**: the project is reparsed (dirty-preserving, with content overrides), the new file's node is selected and revealed in the tree, and the file is opened as a tap would open it: `.th2` in a canvas tab, `.th` in a text tab. `lastAccessedDirectory` is set to the new file's folder.
9. **Failures**: if writing the new file fails, the dialog shows the error and stays open; nothing else changed. If the file was written but the include edit can't be made (the project changed meanwhile: `registerTextContentChange` returns `-1`), the new file is removed again if it still holds only its starter content, and the error is shown.
10. **No keyboard shortcut and no top-bar button**: the action belongs to a place in the tree, which a shortcut can't name.
11. **Out of scope**: creating `.thconfig` files, creating other file types (`.xvi`, images), insertion places other than those of decisions 1 and 2 (any line of a file, or inside a centreline or map), adding an existing file to the project (_Add existing file…_ could reuse most of this later), removing or renaming project files, and offering the actions in the TH2 element tree.

## 4. Steps

### 4.1 Parsers: where each element ends

* `THDataElement` and `THConfigElement` get `int endLineNumber` (0 when unknown), set by `THFileParser` and `THConfigFileParser` for every element: the last continuation line of a directive (equal to `lineNumber` for a one-line directive), and the closing `endsurvey`, `endcentreline`, `endmap` or `endscrap` line of a block. The writers don't use it.
* A block without its closing line keeps 0. Then its row has no _after_ and no _inside_ (decision 2); a `.th` file whose single top-level survey has no `endsurvey` gets its _inside_ line at the end of the file.
* Tree nodes keep pointing at their element (`THSurveyNode.survey`); file and missing-file nodes get the `endLineNumber` of the `source`/`input` line that included them, next to their existing `lineNumber`, so decision 2 doesn't have to search the including file again.

### 4.2 Pure helpers

New `lib/src/auxiliary/mp_new_project_file_aux.dart`, `MPNewProjectFileAux`, with no widgets and no controllers:

* `enum MPNewProjectFileType { th, th2 }`.
* `static String starterContent(MPNewProjectFileType type, String name, {String? scrapID})`: `scrapID` is the `.th2` scrap id from `freeScrapID`; reuses `MPNewProjectAux.thContent`-style texts; the `.th` here has no `input` line, so add a sibling to `MPNewProjectAux` rather than changing the existing one.
* `static String includeArgument({required String includingFilePath, required String newFilePath})`: the relative path with `/` separators, passed through `THDirectiveLineAux.argument`. Move `THDirectiveRewriteAux._relativeRawPath` to a shared public helper if it does exactly this, instead of a second copy.
* `static ({String content, int lineNumber}) insertInclude({required String content, required String keyword, required String argument, int? beforeLine})`: inserts `keyword argument` before the 1-based `beforeLine`, or at the end of the file when null. Inside a block the new line takes the indentation of the block's children, or the `survey` line's indentation plus two spaces when it has none; it uses the file's own line ending (`th2_text_line_endings_aux.dart`) and adds a final newline first if the file lacks one. Returns the new content and the inserted line's number.
* `enum MPIncludeAnchor { insideFile, insideSurvey, before, after }`.
* `static int? insertionLine({required MPIncludeAnchor anchor, THDataFile? dataFile, THConfigFile? configFile, THSurvey? survey, int? elementLineNumber, int? elementEndLineNumber})`: the 1-based line the new line goes before, or null for the end of the file:
  * `insideFile` in a configuration file: the line after the `encoding` line, or 1 without one (decision 2);
  * `insideFile` in a `.th` file: the single top-level survey's `endLineNumber`, otherwise null;
  * `insideSurvey`: the survey's `endLineNumber`;
  * `before`: `elementLineNumber`;
  * `after`: `elementEndLineNumber + 1` (null when that is past the last line).
* `static String indentationFor(...)`: decision 2's indentation rule.
* `static MPNewProjectFileProblem? validate(...)`: name problem, file exists, already included; an enum, localized by the dialog.
* `static String freeScrapID(String name, Set<String> takenIDs)`: `<name>-s1`, or the first `<name>-sN` not in `takenIDs` (decision 5). The taken ids come from the `THScrapNode`s of the target survey in the project tree.
* `static Future<void> writeNewFile(String path, String content, {bool createFolders = false})`: exclusive create, as in `createProject`; on failure removes what it created and throws `MPNewProjectException`.

### 4.3 Project controller

`THProjectController.addFileToProject({required String includingFilePath, required MPIncludeAnchor anchor, String? anchorNodeId, required MPNewProjectFileType type, required String newFilePath, required int expectedProjectEpoch, required String expectedRootPath})` returns a typed result (`added`, `projectChanged`, `writeFailed`, `includeFailed`):

1. Checks the epoch and root (`_isCurrent`).
2. Takes the including file's current content from `textContentSnapshot` and parses it (`_operations.parseFileContent`) to find the insertion line.
3. Writes the new file (4.2) through the operations bundle, so tests can fake it: add `createFileExclusive(path, bytes)` to `THProjectControllerOperations`.
4. Computes the edited content and applies it: through the open tab's `setContent` when `mpGeneralController.getTextEditorControllerIfExists(includingFilePath)` is bound to this project, else `registerTextContentChange`.
5. Runs the dirty-preserving full reparse (the path `_fullDirtyPreservingReparse` and Save As use), so the new node appears with the overrides of every dirty file.

A second, smaller method, `createMissingFile(String missingNodeId, ...)`, handles decision 3: write the file, then the same dirty-preserving reparse (not `reloadProject`, which would drop pending edits) so the missing node becomes a real one.

### 4.4 Dialog

New `lib/src/widgets/mp_new_project_file_dialog_widget.dart`, `MPNewProjectFileDialogWidget`, modeled on `MPNewProjectDialogWidget` (keys `MPNewProjectFileDialogName`, `…Folder`, `…Browse`, `…Preview`; injectable `pickDirectory` and `createFile` for tests; Enter creates when enabled, Escape cancels).

### 4.5 Tree wiring

* `THProjectTreeNodeWidget`: wrap every row with a submenu in decision 2's table, and missing-file rows (decision 3), in `THProjectTreeRowContextMenuWidget`, not only `TH2FileNode` rows.
* The submenus are `SubmenuButton`s inside the `MenuAnchor`.
* Keys: `THProjectTreeRowContextMenuIncludeBefore|<rowId>`, `…IncludeInside|<rowId>`, `…IncludeAfter|<rowId>`, each with `TH`/`TH2` items (`…IncludeBeforeTH|<rowId>`, …), and `…CreateMissing|<rowId>`.
* The dialog's preview names the place: _before_/_after_ the element's line (with its number), or _inside_ the file or survey.
* Entries are disabled while the project is parsing (`isParsing`) and while the including file's tab is in a state that rejects edits.
* `MPDialogAux.newProjectFile(...)`: opens the dialog, calls `addFileToProject`, then selects and opens the new node (decision 8).
* `showMissingFileNotice` text mentions _Create file_.

### 4.6 Localization and help

* New `.arb` strings (EN and PT), sorted with `scripts/sort_arb_files.dart`, then `flutter gen-l10n`: submenus (_Include new file before_ / _Incluir novo arquivo antes_, _Include new file inside_ / _Incluir novo arquivo dentro_, _Include new file after_ / _Incluir novo arquivo depois_), their items (_.th file…_ / _Arquivo .th…_, _.th2 file…_ / _Arquivo .th2…_), _Create file_ / _Criar arquivo_, dialog title, _File name_ / _Nome do arquivo_, _Folder_ / _Pasta_, the preview line (_Adds "{line}" to {file}_ / _Adiciona "{line}" a {file}_), the problems (file exists, already included; reuse the name problems of _New project_) and the failure message.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_: a paragraph on adding files from the tree's right-click menu, where the include line goes, that the including file must then be saved, and _Create file_ on missing files.
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail.

* **Parsers**: `endLineNumber` for one-line directives, continued directives, a flat survey, nested surveys, centreline, map and inline scrap blocks, CRLF files, and a block without its closing line; in configuration files for `source` lines, continued or not.
* **`insertionLine`**: each anchor; a configuration file with and without an `encoding` line; _after_ on the file's last element (end of file).
* **`insertInclude`**: before `endsurvey` with and without children (indentation), at the end of a file with and without a final newline, CRLF files keep CRLF, quoting of a path with a space.
* **`freeScrapID`**: no taken ids gives `-s1`; `-s1` taken gives `-s2`; `-s1` and `-s3` taken gives `-s2`; the dialog's preview shows the chosen id and _Create_ stays enabled.
* **`includeArgument`**: same folder, subfolder, parent folder (`../`), always `/`; built with `p.join` so it passes on Windows.
* **`validate`**: each problem, including an existing file of different case on a case-insensitive file system left to the file system (see Risks).
* **`addFileToProject`** with fake operations: `.th2` inside a survey node; _inside_ an included `.th` file writes `input` into that file, not into the file that includes it; `.th` into a configuration file, right after its `encoding` line; _before_ and _after_ an included `.th` file in a configuration file (`source`) and in a `.th` file (`input`); _after_ a survey lands after its `endsurvey`, at the survey's indentation, outside it; into a `.th` file with one top-level survey and with none; the including file becomes dirty with exactly one inserted line and is not written to disk; pending edits in the including file are kept; an open tab's buffer gets the line; `projectChanged` writes nothing; `writeFailed` changes nothing; the new node is in the tree after the reparse.
* **`createMissingFile`**: the missing node becomes a file node; no other file changes; folders are created; an invalid base name gives the encoding-only file.
* **Starter files load cleanly**: a new `.th` and `.th2` added to a _New project_ project parse with no project errors.
* **Widgets**: each row type shows exactly the submenus of decision 2's table, and a block without its closing line has no _after_ or _inside_; the dialog enables and disables _Create_ with the right messages and preview; _Cancel_ writes nothing.
* **Help/l10n**: the existing help-page and catalog-parity tests pass.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, in the unreleased version, **New features**: "The project tree's right-click menu creates a new `.th` or `.th2` file and adds the `source` or `input` line that reads it: before, inside or after the clicked element: inside a configuration file, `.th` file or survey, and before or after any element of a configuration or `.th` file. Missing files can be created from their row." A new feature that breaks nothing: MINOR (see Versioning in `AGENTS.md`); check the unreleased version number then.
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Open tab not in step**: today an open text tab doesn't see edits registered directly in the project (section 2). Decision 7 avoids it by editing through the tab; a test covers it. Save As has the same gap for its rewritten dependents, which is outside this plan.
* **Where `input` lands**: inserting inside the wrong block changes the new file's survey namespace and so its station names. The submenu names say where the line goes (_before_, _inside_, _after_), and the dialog's preview shows the line and its place before anything is written.
* **The including file left unsaved**: the new file exists but isn't read by Therion until the including file is saved. The dirty dot on the including file and the help text say so; the unsaved-changes guard already asks before closing.
* **Case-insensitive file systems (macOS, Windows)**: `North.th2` when `north.th2` exists is caught by the exclusive create, which fails instead of overwriting; the error is shown.
* **`.th2` sourced straight from a configuration file**: Therion accepts it, but its scrap then belongs to no survey. Changed on 2026-12-13 at the user's request: no longer allowed. `THProjectNewFileAux.plan` finds no place for a `.th2` file whose line would go into a configuration file, so those submenus offer only _.th file…_ (`THProjectNewFileAux.anchorsForType`).
