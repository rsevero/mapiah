<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Remove a File From the Project

**Date:** 2026-12-13
**Status:** Implemented on 2026-12-13. Differences from the plan: `_addIncludeLine` keeps its name and calls the new shared `_applyIncludingFileEdit`; `includeSitesIn` (public) finds every line that reads a file, and `_includeLineNumber` uses it; decision 8 selects the including file's row but doesn't scroll its text tab to the line; a failed save in _Save and remove_ stops before anything is removed. All decisions in [section 3](#3-decisions) confirmed by the user on 2026-12-13, decision 2 (comment the include line) set by the user. Checked against `main` at `de30ab4f`.

## 1. Goal

A file row of the project tree gets _Remove from project_ in its right-click menu. It comments out the `source` or `input` line that reads the file, so Therion no longer reads it, and leaves the file on disk untouched. The file then shows under _Not included in the project_ (`2026-12-13-unincluded-project-files.md`), where one click includes it again.

It is the inverse of _Include existing file_: the change is an unsaved edit of the including file, so it can be undone in that file's text tab, or dropped by not saving.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Finding a row's include line | `THProjectNewFileAux._includeLineNumber` (private, `th_project_new_file_aux.dart`) | Resolves the including file's `source`/`input` paths and returns the line that reads a file node, preferring the node's own line number when several read it. Used for _before_/_after_. |
| Where elements end | `THDataElement.endLineNumber`, `THConfigElement.endLineNumber` | The last line of a directive, continuation lines included. |
| Commenting a line | `THTextToggleCommentAux` (`th_text_toggle_comment_aux.dart`) | A line is commented when column 0 is `#` (`mpCommentChar`); commenting inserts `#` there, so uncommenting gives the original line back. |
| Editing a project file programmatically | `THProjectController._addIncludeLine` | Edits through the file's open text tab when there is one (`setContent`), otherwise `registerTextContentChange`; then flushes the reparse, keeping every unsaved edit. |
| Files that leave the tree | `_applyDirtyPreservingReparseResult` | A file with unsaved changes that is no longer in the tree stays dirty "until saved or reverted". Whether Save still works for it is not tested (step 4.1 checks it). |
| Files not included | `THProjectUnincludedFilesController` | Lists the folder's `.th`/`.th2` files the tree doesn't have; follows every reparse. |
| Missing files | `THMissingFileNode` | A `source`/`input` whose file doesn't exist; its menu has _Create file_. |

## 3. Decisions

1. **Which rows**: every row that stands for a file read by a one-line or continued `source`/`input` directive: an included `.th` file (`THDataFileNode` other than the root), a `.th2` file (`TH2FileNode`) and a missing file (`THMissingFileNode`, where it removes the dangling line). Not the root file, not surveys, centrelines, maps or scraps (they are blocks, not files), and not files inside a configuration file's multi-line `source … endsource` block, whose lines aren't include lines. The entry comes after the _Include_ submenus, behind a divider.
2. **How** (set by the user on 2026-12-13): the include line is commented out, never deleted: `#` at column 0 of every line of the directive, from its first line to its `endLineNumber` (continuation lines included), the same commenting as _Toggle comment_. So `  input north.th2` becomes `#  input north.th2`, and uncommenting it (_Toggle comment_, Ctrl+/) restores it exactly.
3. **Which line**: only the include line of the clicked row, found as `_includeLineNumber` finds it (made public for this). If another line elsewhere also reads the file, it stays in the project; Mapiah says so in a snack bar (_north.th2 is still read by cave.th, line 12._) instead of hunting down every reader.
4. **An unsaved edit**: as for _Include_, the including file becomes dirty and is written only by Save or Save All; the edit goes through its open text tab when there is one, so Undo there reverts it. Nothing is written to disk and no file is deleted.
5. **No confirmation** for `.th2` and missing files: the action is undoable and leaves the file on disk. For a `.th` file the tree can drop many rows at once (its surveys and every file it reads), so Mapiah asks first: _Remove cave.th from the project? Therion will no longer read it, nor the N files it reads. The file stays on disk._ (_Remove_ / _Cancel_).
6. **Unsaved changes in removed files**: if the removed `.th` file, or a file read only through it, has unsaved changes, the question of decision 5 says so and offers _Save and remove_ instead of _Remove_, which saves those files first; _Cancel_ changes nothing. This avoids dirty files that are no longer in the project (section 2). A `.th2` file being removed keeps its canvas tab and its unsaved changes: it becomes a not-included file, which saves like any loose `.th2` file.
7. **Open tabs**: a removed `.th2` file's canvas tab stays open (its row moves to _Not included in the project_). A removed `.th` file's text tab is closed, after decision 6, since a text tab outside the project can't save (see the unincluded-files plan, decision 5).
8. **After removing**: the project is reparsed keeping every unsaved edit; the including file's row is selected, and its line is revealed when its tab is open.
9. **Disabled** while the project is parsing and when the include line can't be found (the row then doesn't offer the entry).
10. **No keyboard shortcut and no top-bar button**, as for the include actions.
11. **Out of scope**: deleting or trashing files; removing every line that reads a file at once; removing survey, map or centreline blocks; uncommenting from the tree ("Include again" is what _Not included in the project_ already offers, as a new line).

## 4. Steps

### 4.1 Controller

* Make `THProjectNewFileAux._includeLineNumber` public (`includeLineNumber`), and add `THProjectNewFileAux.removalPlan(controller, node)` returning the including file, the first and last line of the directive, and the new content with those lines commented, or null when there is no such line (decision 1). It reuses `THTextToggleCommentAux`'s rule (`#` at column 0), through a small shared pure function `commentLines(String content, int firstLine, int lastLine)`, keeping CRLF files' line endings.
* `THProjectController.removeFileFromProject(THProjectNode node)` returning a typed result (`removed`, `stillIncluded` with the other reader, `failed`, `projectChanged`): applies the plan through the shared `_addIncludeLine`-style helper (rename it `_applyIncludingFileEdit`), then reports whether the file is still in the tree.
* `THProjectController.filesReadOnlyThrough(String path)`: the files that would leave the tree with [path] (from `_reverseDependencies`), for decisions 5 and 6.
* Check, with a test, whether a dirty text file that left the tree can still be saved; decision 6 avoids the case, but the check says whether the guard is needed for other ways files leave the tree.

### 4.2 Tree and dialog

* `THProjectTreeNodeWidget._rowMenuChildren`: _Remove from project_ (key `THProjectTreeRowContextMenuRemoveFromProject|<rowId>`) for the rows of decision 1 that have a removal plan.
* `MPDialogAux.removeFileFromProject(context, node)`: the question of decisions 5 and 6 when needed, the saves, the call, closing the text tab (decision 7), selecting the including file (decision 8), and the snack bar of decision 3.

### 4.3 Localization and help

* New `.arb` strings (EN and PT), sorted, then `flutter gen-l10n`: _Remove from project_ / _Remover do projeto_; the question title _Remove from the project?_ / _Remover do projeto?_ and its text (with and without the count of files it reads, and with the unsaved-changes sentence); _Remove_ / _Remover_; _Save and remove_ / _Salvar e remover_; _{file} is still read by {includingFile}, line {line}._ / _{file} ainda é lido por {includingFile}, linha {line}._
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_: a paragraph on _Remove from project_ next to _Files not included in the project_: the line is commented out, the file stays on disk and moves to the not-included section, the including file must be saved, and _Toggle comment_ or the `+` button brings it back.

## 5. Tests

Write each test first and see it fail. Paths with `p.join` and temporary folders, so they pass on Windows.

* **`commentLines`**: one line, a continued directive (all its lines), an indented line (`#` at column 0, indentation kept), CRLF kept, the last line without a final newline.
* **`removalPlan`**: an `input` of a `.th2` in a survey; a `source` in a configuration file; a continued directive; a missing file; the line found by path when the node's line number is stale; null for the root, a survey and a row inside a multi-line `source` block.
* **`removeFileFromProject`**: the including file is dirty with exactly those lines commented and isn't written; an open text tab gets the edit and Undo restores the line; the file leaves the tree and appears in the not-included list; a file read by two lines reports `stillIncluded` with the other line; `projectChanged` changes nothing.
* **Dirty removed files**: the question offers _Save and remove_, which saves and then removes; _Cancel_ changes nothing; the text tab of a removed `.th` file closes; a removed `.th2` file's canvas tab stays open, its row under _Not included in the project_.
* **Widgets**: the entry appears exactly on the rows of decision 1; no question for `.th2` files; the question with the file count for a `.th` file.
* **Help/l10n**: the existing help-page and catalog-parity tests pass.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, unreleased version, **New features**: "The project tree's right-click menu has _Remove from project_ on included files: it comments out the `source` or `input` line that reads the file, leaving the file on disk, so it moves to _Not included in the project_. The change is an unsaved edit of the including file." A new feature that breaks nothing: MINOR (see Versioning in `AGENTS.md`); check the unreleased version number then.
* Update this plan's **Status** when implemented.

## 7. Risks

* **A commented line that later fails to uncomment cleanly**: `#` at column 0 is exactly what _Toggle comment_ removes, so the round trip is exact; a test covers it.
* **Readers elsewhere**: decision 3 removes only the clicked row's line; the snack bar makes it clear when the file stays in the project.
* **Losing unsaved work**: decision 6 saves or cancels before a dirty file can leave the tree.
* **Removing a `.th` file drops a big part of the tree**: decision 5 asks first and says how many files go with it; the edit is still one unsaved change, undoable in the including file's tab.
