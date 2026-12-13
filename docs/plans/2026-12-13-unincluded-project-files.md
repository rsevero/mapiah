<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# `.th` and `.th2` Files Not Included in the Project

**Date:** 2026-12-13
**Status:** Implemented on 2026-12-13 (tests `t4072` to `t4074`), with these differences from section 4:
* The list lives in a new MobX controller, `THProjectUnincludedFilesController` (`mpLocator.thProjectUnincludedFilesController`), which `THProjectController` notifies wherever it rebuilds its indexes (load, dirty-preserving reparse, incremental reparse) and when it clears the project. A change of the tree takes newly included files out of the list at once; the folder is scanned again, in an isolate, only when the project folder or its set of files changed, coalesced to one scan per burst with a microtask instead of a timer, so no widget test is left with a pending timer.
* Paths are compared in lower case on macOS and Windows (`THProjectUnincludedFilesAux.comparisonKey`), since the tree's canonical paths keep the case written in the `input` line while the scan returns the case on disk.
* Decision 5: a `.th` row only gets selected on tap. A text editor outside the project can't save (`THTextEditorController.save` returns `unknownPath` when unbound), so opening one would invite edits that can't be kept.
* The section's collapsed state is in the new controller (`isSectionCollapsed`), not in `THProjectTreeUIController`; `THProjectTreeUIController.revealRows` was added to scroll to the included file.
* The `.th2` file rows reuse the tree's chevron and element rows only while the file is open (it has a controller); a closed drawing's row has no chevron.
* Changed on 2026-12-13 at the user's request, after the merge: a `.th2` file never goes into a configuration file. Decision 6's root-file fallback holds only for `.th` files; a `.th2` file without a `.th` file in its folder or above has no default place (the `+` button is disabled). _Include in…_ and the _Include existing file_ submenus leave configuration-file places out for `.th2` files.
* Including several files at once, out of scope in decision 12, was added later on 2026-12-13: see `2026-12-13-include-several-unincluded-files.md`. The list dialog now has a checkbox for each file.
* `THProjectAddFileStatus` gained `alreadyIncluded` and `fileMissing`; refusals are shown with `MPDialogAux.showMessage`.
* A `.th2` file listed in the section that is opened in a tab is expanded and selected in the section (`THProjectUnincludedFilesController.rowIdForFileOutsideTree`), where it used to be among the open files outside the project. `t3943`'s test of a file outside the project now puts that file outside the project folder.

Earlier: proposed; all decisions in [section 3](#3-decisions) confirmed by the user on 2026-12-13. Checked against `main` at `146d2df2`. Closes the `TODO.md` item _When there are th and th2 files in the project folder and its subfolders, they should appear on the project tree in a distinct way and there should be an easy way to include them in the project._

## 1. Goal

While a project is open, the project tree also lists the `.th` and `.th2` files in the project's folder and its subfolders that the project doesn't read, in a section of their own that looks different from the project's files. From there, one click includes such a file: Mapiah adds the `source` or `input` line that makes Therion read it, as _Include new file_ does for a new file, and the file moves from that section into the project's tree.

Typical cases: a drawing made as a loose `.th2` file in the project folder and never added; a survey file copied in from another project; files left behind when an `input` line was removed or commented out.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Project tree | `THProjectTreeWidget._buildVisibleRows` (`th_project_tree_widget.dart:~237`) | Flattens the logical tree (`flattenVisibleNodes`), which follows the include lines, not the folders. Then, under the `TH2OutsideProjectHeaderRow` heading (_Outside the project_), the open `.th2` tabs that have no node in the project, built as `TH2FileNode`s with ids `standalone:<tabKey>` (`standaloneTH2FileRowId`). |
| Row kinds | `THProjectTreeVisibleRow` (sealed, `th_project_tree_visible_row.dart`) | Node rows, TH2 element and status rows, the _Outside the project_ heading. Every row has a fixed height (`extent`). |
| Files in the project | `THProjectController.nodeByCanonicalPath` (`_nodesByCanonicalPath`) | Every file node of the current tree, keyed by canonical path, refreshed by every load and dirty-preserving reparse. `rootConfigPath` is the root file; its folder is the project root (`p.dirname(rootConfigPath)`, as the loader's `projectRootDirectory`). |
| Include line for a file | `THProjectNewFileAux.plan(controller, node, anchor, newFilePath)` (`th_project_new_file_aux.dart`) | Finds the including file, the line and its indentation for _before_ / _inside_ / _after_ a row, the `source`/`input` keyword, the relative argument (`MPNewProjectFileAux.includeArgument`), the including file's new content, the paths it already reads and the scrap ids taken where the line lands. Works for any target path; nothing in it needs the file to be new. |
| Adding a new file | `THProjectController.addFileToProject` (`th_project_controller.dart:~1535`) | Writes the new file exclusively, then edits the including file through its open text tab or `registerTextContentChange`, and reparses keeping every unsaved edit. The include line is an unsaved edit: Save or Save All writes it (decision 6 of `2026-12-11-new-files-in-project.md`). |
| Row menu | `THProjectTreeNodeWidget._rowMenuChildren` / `_newFileMenuChildren` | _Include new file before / inside / after_, each with _.th file…_ and _.th2 file…_; _Create file_ on missing files. No entry for `standalone:` rows. |
| Opening from the tree | `THProjectTreeNodeWidget._onTap`; `MPDialogAux._openNewProjectFile` | `.th2` rows open a canvas tab; `.thconfig`/`.th` rows open a text tab bound to the project. |
| Loose files | `docs/plans/2026-12-09-open-loose-th-th2-files.md`, `MPGeneralController.openStandaloneTH2File` | A `.th2` outside the project opens in a canvas tab and shows under _Outside the project_. A loose `.th` opens as a project of its own (data root), which would replace the open project. |
| File system watching | none | Mapiah doesn't watch folders: the tree changes only on load, reparse and Mapiah's own actions. |

The previous plan put _Add existing file…_ out of scope and noted it could reuse most of _Include new file_ (`2026-12-11-new-files-in-project.md`, decision 11). This plan is that.

## 3. Decisions

All confirmed by the user on 2026-12-13.

1. **Which files are listed** ("not included" files):
   * every file under the project root folder (the root file's folder), in any subfolder depth, whose extension is `.th` or `.th2` (case-insensitive, as the rest of Mapiah reads extensions);
   * whose canonical path has no node in the project tree (`nodeByCanonicalPath` is null). Missing-file nodes don't count: they stand for files that don't exist.
   * Skipped while scanning: folders whose name starts with `.` (`.git`, `.svn`, editor folders); symbolic links to folders (not followed, so no loops and no scanning outside the project); unreadable folders (silently).
   * Files outside the project root folder (`../data/*.th`) aren't listed: Mapiah can't know how far up to look.
   * A file that an unincluded `.th` file `input`s is listed too: Mapiah doesn't parse unincluded files. Including the `.th` brings that file into the project and out of the list.
2. **When the list is computed**: after every load, explicit reload and dirty-preserving reparse that changes the set of file nodes (so including a file, Save As, _Include new file_ and edits that add or remove `input` lines all update it), and on the section's _Refresh_ entry (decision 4). The folder scan runs off the UI thread (`Isolate.run`) and is cancelled or ignored when the project epoch or root changes meanwhile, as other project operations do (`_isCurrent`). There is no folder watching: a file created by another program shows up on the next reparse or _Refresh_.
3. **A cap**: the scan stops after `mpProjectUnincludedScanMaxEntries` (10,000) folder entries visited. When it stops early, the section ends with a row _Not every folder was searched_ so a huge folder (a home folder used as project root by mistake) never freezes or floods the tree.
4. **How they look**: a section at the end of the tree, after the project's tree and before _Outside the project_:
   * a heading row _Not included in the project ({count})_ with a chevron, collapsible, expanded by default; its right-click menu has _Refresh_.
   * one row per file, at depth 1, sorted by relative path; the label is the path relative to the project root with `/` separators (`sections/north.th2`), since the tree isn't organized by folders and a bare name can be ambiguous (`north.th2` in two folders).
   * each row uses its type's usual icon (`Icons.draw_outlined`, `Icons.description_outlined`) and label in the theme's disabled colour (`onSurface` at `mpDisabledOpacity`, or `colorScheme.outline`) and italic, plus a tooltip _Not included in the project: Therion doesn't read this file._ The colour isn't the only cue: the section heading says it, which keeps it readable for colour-blind users and in both themes.
   * the section is hidden when the list is empty and while no project is open.
   * the tree filter also filters these rows (by their relative path); the heading stays while any of its rows match.
5. **Opening one**: tapping a `.th2` row opens it in a canvas tab, as a loose file, and its scraps and elements show below its row (expandable, as for project `.th2` rows). It is not listed again under _Outside the project_: that section skips files listed here. Tapping a `.th` row opens it in a text tab that isn't bound to the project (it isn't part of it); it must not replace the open project, so it can't go through the loose-`.th` path of _Open project/file_. Step 4.5 checks that `THTextEditorController` handles an unbound path while a project is open (the autosave plan notes that branch exists only for project search's Replace today); if it doesn't, the `.th` row opens nothing on tap and only offers _Include_.
6. **Including one, the easy way**: the row's right-click menu, and a small `+` (_Include in project_) button at the row's right end shown on hover and on the selected row, include the file in one action at a **default place**:
   * `.th2`: _inside_ the `.th` file of the project that is in the same folder as the drawing; if there is none, the one in the nearest parent folder; if several are in that folder, the one whose name matches the drawing's start best (`north-s1.th2` → `north.th`), else the first in tree order. If no `.th` file of the project is in the drawing's folder or above it, the default is _inside_ the root file.
   * `.th`: _inside_ the `.th` file of the project in the nearest parent folder (not the same folder: siblings are usually separate surveys sourced from above); if there is none, _inside_ the root file.
   * "_Inside_" uses the existing rules (decision 2 of the previous plan): a `.th` file with a single top-level survey gets the line just before its `endsurvey`; a configuration file gets it right after its `encoding` line.
   * The menu entry names the place: _Include in north.th_. The button's tooltip says the same.
7. **Including one somewhere else**: the same menu has _Include in…_, a submenu listing every file and survey row that offers _inside_ (`THProjectNewFileAux.anchorsFor` contains `inside`), labelled by relative path and, for surveys, `survey <name> (<file>)`. And every project row whose menu has _Include new file before / inside / after_ gets, next to each, _Include existing file before / inside / after_, a submenu listing the not-included files of the right kinds (both `.th` and `.th2`), up to `mpProjectUnincludedMenuMaxItems` (30) entries, then _More…_ which opens a searchable list dialog. Drag and drop from the section onto a tree row is left for later (decision 12).
8. **What including does**: the same as _Include new file_ without writing a file. The include line is an unsaved edit of the including file, through its open text tab when there is one, then a dirty-preserving reparse; the file appears in the project's tree, is selected and revealed, and leaves the section. Nothing is written to disk until Save or Save All. The included file itself is never changed. If the file is open in a canvas tab, the tab stays open and now belongs to the project (its tab key is the same canonical path).
9. **Refused**: the action is disabled while the project is parsing, and refused, with the reason in a snack bar, when the include plan finds no place (`plan` returns null), when the including file already reads that path (`includedCanonicalPaths`), or when the file was deleted meanwhile (the list is then refreshed).
10. **Scrap id clash**: when a `.th2` being included has a scrap id already taken where its line lands (`THProjectIncludePlan.takenScrapIDs`, compared with the drawing's `scrap` lines read with the regex `THProjectNewFileAux` already uses), Mapiah asks first: _north.th2 has scraps whose ids are already used in survey cave: s1, s2. Therion will report an error until they are renamed. Include it anyway?_ It never renames scraps in the user's file.
11. **No keyboard shortcut and no top-bar button**: the actions belong to tree rows.
12. **Out of scope**: drag and drop from the section onto a tree row; including several files at once (multi-select, _Include all_); listing `.thconfig`, `.xvi`, image or other files; listing files outside the project root folder; parsing unincluded `.th` files to show their contents or nest their own includes; watching folders for changes; hiding files from the list (an ignore list). Each can come later if users ask for it.

## 4. Steps

### 4.1 The scan

New `lib/src/auxiliary/th_project_unincluded_files_aux.dart`, pure and testable without widgets:

* `static Future<THProjectUnincludedScanResult> scan({required String rootFolder, required Set<String> includedCanonicalPaths, int maxEntries = mpProjectUnincludedScanMaxEntries})`: walks `rootFolder` with `Directory.list(recursive: false, followLinks: false)` folder by folder (so hidden folders and folder links can be skipped before entering them), runs in `Isolate.run`, and returns the sorted canonical paths of decision 1 and whether it stopped at the cap. Canonical paths use `THProjectPathResolver.canonicalize`, so case-insensitive file systems compare as the tree does.
* `static String relativeLabel(String rootFolder, String path)`: the `/`-separated relative path of decision 4.
* `static THProjectNode? defaultIncludeTarget(THProjectController controller, String path)`: decision 6, returning the row whose _inside_ is used.
* New constants in `mp_constants.dart`: `mpProjectUnincludedScanMaxEntries`, `mpProjectUnincludedMenuMaxItems`.

### 4.2 Controller state

In `THProjectController` (or a small new `THProjectUnincludedFilesController` registered in `MPLocator`, if the project controller is better left alone; it is already 2,300 lines):

* `@observable ObservableList<String> unincludedFilePaths` and `@observable bool unincludedScanTruncated`.
* `Future<void> refreshUnincludedFiles()`: runs the scan for the current epoch and root and applies the result only if they are still current.
* Called from the places that apply a load or dirty-preserving reparse result (`openProject`, `reloadProject`, `_applyDirtyPreservingReparseResult` and the incremental reparse), only when the set of file node paths changed, debounced so a burst of reparses runs one scan. Cleared by `closeProject`.
* Run `dart run build_runner build --delete-conflicting-outputs` in the worktree and commit the `.g.dart` files.

### 4.3 Including an existing file

* `THProjectController.includeExistingFile({required THProjectNode node, required MPIncludeAnchor anchor, required String filePath})` returning `THProjectAddFileResult`: the second half of `addFileToProject`. Extract the shared part (plan, edit through the tab or `registerTextContentChange`, flush the reparse) into a private `_addIncludeLine(plan, epoch, rootPath)` used by both, so the two can't drift. No file is written and nothing is removed on failure.
* A new status or message for "already included" (decision 9).
* The scrap id check of decision 10: `THProjectNewFileAux.scrapIDsIn(String th2Path)` (the regex part of `_takenScrapIDs`, made public), compared with `plan.takenScrapIDs`.

### 4.4 Tree rows

* `th_project_tree_visible_row.dart`: two new row kinds, kept at the fixed row height:
  * `THProjectUnincludedHeaderRow` (`rowId` `unincluded:header`, depth 0), with the count and expansion state;
  * `THProjectUnincludedFileRow` (`rowId` `unincluded:<canonical path>`, depth 1), with the path, the relative label and the type;
  * `THProjectUnincludedTruncatedRow` for decision 3.
* `THProjectTreeWidget._buildVisibleRows`: after the project rows, the section of decision 4, honouring the filter; `.th2` rows that are open add their element rows (`TH2ElementTreeAux.rowsForFile`, as the _Outside the project_ rows do); the _Outside the project_ loop skips paths in `unincludedFilePaths`.
* New `THProjectUnincludedFileRowWidget`: icon, italic dimmed label, tooltip, the hover/selected `+` button (key `THProjectUnincludedIncludeButton|<path>`), tap (decision 5), and a `THProjectTreeRowContextMenuWidget` with _Include in <file>_ (key `THProjectTreeRowContextMenuIncludeDefault|<rowId>`), _Include in…_ (`…IncludeIn|<rowId>`) and, for `.th2` rows that are open, nothing else from the `.th2` file menu (adding scraps to an unincluded file works in its canvas tab).
* `THProjectTreeNodeWidget._newFileMenuChildren`: the _Include existing file before / inside / after_ submenus of decision 7 (keys `THProjectTreeRowContextMenuIncludeExisting<Before|Inside|After>|<rowId>`, items `…|<rowId>|<path>`), shown only when the list isn't empty.
* `MPDialogAux.includeExistingProjectFile(context, {node, anchor, path})`: the clash question of decision 10, then `includeExistingFile`, then select, reveal and (when it was open) keep its tab; snack bar on refusal. `MPDialogAux.pickUnincludedFile(...)` for _More…_: a dialog with a filter field and the list, built with `MPDialogBottomWidget`.
* Expansion state of the heading in `THProjectTreeUIController` (`unincluded:header`, expanded by default, reset with the project).

### 4.5 Opening

* `.th2`: `getTH2FileEditController` and `addFileTab` as for loose files.
* `.th`: check that a text tab can be opened for a path that isn't in the project while one is open, and that it doesn't register its buffer with the project (`matchesCurrentProject()` false, `isProjectTracked` false). If it needs more than a small change, leave `.th` rows without a tap action (decision 5) and note it in the status.

### 4.6 Localization and help

* New `.arb` strings (EN and PT), sorted with `scripts/sort_arb_files.dart`, then `flutter gen-l10n`:
  * _Not included in the project ({count})_ / _Fora do projeto ({count})_ — wording to confirm, since _Outside the project_ (`th2ElementTreeOutsideProjectHeader`) already exists for open tabs outside the project folder: the two headings must read differently.
  * _Refresh_ / _Atualizar_; _Not every folder was searched_ / _Nem todas as pastas foram examinadas_;
  * tooltip _Not included in the project: Therion doesn't read this file._ / _Não incluído no projeto: o Therion não lê este arquivo._;
  * _Include in {file}_ / _Incluir em {file}_; _Include in…_ / _Incluir em…_; _Include existing file before_ / _Incluir arquivo existente antes_, _inside_ / _dentro_, _after_ / _depois_; _More…_ / _Mais…_;
  * refusals: _{file} is already included there._ / _{file} já está incluído ali._; _There is no place for the line here._ / _Não há lugar para a linha aqui._; _{file} no longer exists._ / _{file} não existe mais._;
  * the clash question of decision 10 and its _Include anyway_ / _Incluir mesmo assim_ button.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_: a paragraph on the section, what "not included" means for Therion, the default place of the `+` button, _Include in…_ and _Include existing file_, that the including file must then be saved, and _Refresh_ for files made by other programs.
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail. Build every path with `p.join` and temporary folders so the tests pass on Windows.

* **Scan**: lists `.th`/`.th2` files in the root and nested folders, case-insensitive extensions (`A.TH2`), skips included ones (by canonical path), other extensions, hidden folders, folder links (where the platform allows creating them in a test), and stops at a small injected `maxEntries` with `truncated` true; results sorted.
* **`relativeLabel`**: same folder, nested, always `/`.
* **`defaultIncludeTarget`**: `.th2` with a `.th` in the same folder; only in a parent folder; two candidates with a name match; none (root file); `.th` with a parent-folder `.th` and without.
* **`includeExistingFile`**: the line lands as `addFileToProject` would put it (inside a survey, a configuration file after `encoding`, before/after a row); the including file becomes dirty with exactly one line added and isn't written; an open text tab gets the line; the file isn't modified; the file leaves `unincludedFilePaths` after the reparse; refused when already included; `projectChanged` when the epoch changes; the shared `_addIncludeLine` keeps every existing `addFileToProject` test passing.
* **Refresh triggers**: open, reload, an include and an edit that removes an `input` line update the list; closing the project clears it; a result from an old epoch is dropped.
* **Widgets**: the section appears only with unincluded files; heading count; rows are italic/dimmed with the tooltip; collapse and expand; the filter; tap opens a `.th2` canvas tab and the file isn't repeated under _Outside the project_; the `+` button and _Include in <file>_ include at the default place; _Include in…_ lists the _inside_ targets; _Include existing file_ submenus list the files and include at the anchor; _More…_ appears past the limit; the clash question appears and _Cancel_ changes nothing; the truncated row.
* **Help/l10n**: the existing help-page and catalog-parity tests pass.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.5.0 (unreleased), **New features**: "The project tree lists the `.th` and `.th2` files in the project's folder and subfolders that the project doesn't read, under _Not included in the project_, and includes any of them with one click (or in a place you choose), adding the `source` or `input` line that reads it." A new feature that breaks nothing: MINOR, consistent with 1.5.0 (see Versioning in `AGENTS.md`).
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Large folders**: a project root with many files, or a network folder, makes the scan slow. It runs off the UI thread, is capped (decision 3), skips hidden folders and doesn't follow links; the tree is usable while it runs.
* **Stale list**: without folder watching, files created or deleted by other programs show only after a reparse or _Refresh_. Including a file deleted meanwhile is refused (decision 9).
* **Wrong default place**: the folder heuristic can pick a `.th` file the user didn't mean, which changes the drawing's survey namespace. The menu entry and tooltip name the target before anything happens, the change is only an unsaved edit of the including file until Save, and _Include in…_ is there for other places.
* **Scrap id clashes**: handled by asking (decision 10), never by renaming.
* **Two headings that sound alike**: _Not included in the project_ (files in the folder) and _Outside the project_ (open tabs from elsewhere). Final wording to be chosen with the user (step 4.6).
* **Case-insensitive file systems (macOS, Windows)**: comparisons use canonical paths, as the tree does, so `North.th2` and `north.th2` aren't listed as two files or as unincluded when included with another case.
