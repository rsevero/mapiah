<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Open Loose `.th` and `.th2` Files

**Date:** 2026-12-09
**Status:** Implemented on 2026-12-09 (tests `t4051` to `t4053`, plus tests in `t4032` and `t4040`). Differences from the steps below:
* `THProjectController.hasConfigRoot` and `MPGeneralController.isActiveTabLooseFile` are plain getters, not `@computed`: both read observables, so observers follow them, and no code generation is needed. `hasConfigRoot` is true for any open project whose root isn't a data root, so a project still loading keeps the Therion actions enabled, as before.
* The drawing has its own `T` shortcut (`MPButtonType.runTherion`), which calls `MPDialogAux.rerunTherionForOpenProject` directly; that function now also refuses to run while the active tab is a loose file, so every way to run Therion follows decision 7.
* The message of decision 7 is a snack bar, shown through `MPDialogAux.showMessage`, which tests replace.
* Crash recovery opens its project with `MPOpenFileAux.shapeForPath`; no test was added for it, since the recovery tests open configuration projects only.
* The fake `PlatformFile` of `t3911` moved to `test/mp_fake_platform_file.dart`, shared with the new tests.

Formerly: proposed. All decisions in [section 3](#3-decisions) confirmed on 2026-12-09; decisions 5 and 7 were changed by the user. Checked against `main` at `30b02587`.

## 1. Goal

A `.th2` or `.th` file that isn't part of an open project ("loose") opens correctly from every entry point: the _Open project_ button and Ctrl/Cmd+O, the recent list, _Open project and run Therion_ (Ctrl+T) and the command line. The UI also says that files open there, not only projects:
* _Open project_ becomes _Open project/file_;
* _Recent projects_ becomes _Recent projects/files_.

## 2. Diagnosis

### 2.1 What happens today

Opening a single file through the UI was replaced by _Open project_ in `1df231a1`. Every UI path into a project forces the root to be read as a `thconfig`:

| Entry point | Where | Call |
|---|---|---|
| _Open project_, Ctrl/Cmd+O, Ctrl/Cmd+Shift+O | `MPDialogAux.pickProjectFile` (`mp_dialog_aux.dart:1078`) | `openProject(path, forceConfigShape: true)` |
| Recent list (empty state and header menu) | `MPDialogAux.openRecentProject` (`mp_dialog_aux.dart:1107`) | `openProject(path, forceConfigShape: true)` |
| _Open project and run Therion_ (Ctrl+T), `--thconfig`, positional non-`.th2` argument | `MPDialogAux.runTherionAndOpenProjectInBackground` (`mp_dialog_aux.dart:~1393`) | `openProject(path, forceConfigShape: true)` and a Therion run with `path` as its config file |
| Crash recovery | `MPAutosaveRecovery.recover` (`mp_autosave_recovery.dart:221`) | `openProject(root, forceConfigShape: true)` |
| `--th2 <file>`, positional `.th2` argument | `TH2FileTabsPageState._openTH2FileFromPath` (`th2_file_tabs_page.dart:~276`) | TH2 controller and tab, whatever the extension |

`forceConfigShape: true` passes `THProjectShape.config` to `THProjectParser._loadFileNode`, which then skips `_detectRootShape`. The phase 4 plan made this deliberate ("the selected file is always a `thconfig` file, regardless of its extension"), but it breaks loose files.

### 2.2 Confirmed by a parser probe

A throwaway test, run outside the repository, loaded a `.th2` and a `.th` (a survey with a centreline and `input loose.th2`) through `THProjectParser.loadProject`:

| File | Forced config shape (today) | Detected shape |
|---|---|---|
| `loose.th2` | `THConfigFileNode` with **no children**: an empty tree, nothing to draw | `THDataFileNode` → scrap |
| `loose.th` | `THConfigFileNode`; the survey is lost and the `input`ed `.th2` is **parsed as a config file** | `THDataFileNode` → `survey cave` |

The user's recent list already holds a `.th2` "project" (`PEA-0374_07.9.2023-A5p.th2`), recorded by this path; reopening it fails the same way.

### 2.3 Command line

* `--th2 file.th2` works: a screenshot of the debug build showed the file under _Open files outside the project_.
* A positional `.th` goes to `runTherionAndOpenProjectInBackground`: Therion gets a `.th` as its config file and fails, and the project is forced to config shape (§2.2).
* `--th2 file.th` creates a TH2 controller for a text file and `addFileTab`s it; `isTH2Tab` says it is a text tab, so the tab body shows "Controller not found".

## 3. Decisions

All confirmed on 2026-12-09.

1. **What a picked file is, by extension** (case-insensitive), in one place, `MPOpenFileAux.kindOf(String path)` (new, `lib/src/auxiliary/mp_open_file_aux.dart`), returning `MPOpenFileKind`:
   * `.th2` → `th2`: opened as a canvas tab, not as a project;
   * `.th` → `data`: opened as a project whose root is a data file;
   * anything else → `config`: opened as a project whose root is a `thconfig`, as today, so a configuration with any name or no extension still works.
2. **A `.th2` opens as a tab outside the project.** The open project stays open, so the unsaved-changes guard isn't asked. If the `.th2` belongs to the open project, its tab opens and its project tree row is used, as when clicking it in the tree. If its tab is already open, it is activated. Opening it is `MPGeneralController.openStandaloneTH2File(String path)` (new), which takes over `_openTH2FileFromPath`'s body (`getTH2FileEditController` + `addFileTab`), so the command line, the picker and the recent list share it.
3. **A `.th` opens as a project with a data root.** It replaces the open project, after the unsaved-changes guard, as for a `thconfig`. Its tree shows its surveys, centrelines and `input`s, as when it is the root without a config (`_detectRootShape` already gives `data`).
4. **Labels:**
   * The _Open project_ button becomes _Open project/file_ (PT _Abrir projeto/arquivo_); the keyboard shortcut pages' entry too.
   * The recent list's caption and the setting become _Recent projects/files_ (PT _Projetos/arquivos recentes_); the header button's tooltip becomes _Open recent project/file_ (PT _Abrir projeto/arquivo recente_).
   * The picker's title becomes _Select Therion project or file_ (PT _Selecionar projeto ou arquivo Therion_).
   * _Open project and run Therion_ keeps its name: it needs a configuration (decision 7).
5. **The recent list holds projects and loose `.th` and `.th2` files** (changed by the user: both kinds of loose file are listed), in one list, in the order they were opened, sharing the count setting:
   * a `.th2` is recorded when it is opened as a loose file through decision 2 from the picker, the recent list or the command line, and its file exists. A `.th2` opened from the project tree isn't recorded: the project is;
   * a `.th` is recorded when it is opened as a loose file through decision 3, from the same places, unless it is missing (`openProject` already records it);
   * a `thconfig` project is recorded as today;
   * each entry's icon says its kind: the current project icon for a `thconfig`, a drawing icon for a `.th2`, a text file icon for a `.th`; all show file name and folder, as today;
   * the open `thconfig` or `.th` project's entry is marked and disabled, as today. A `.th2` entry is never disabled for being open: choosing it activates its tab. A missing file is disabled with "Not found", as today;
   * existing `.th2` and `.th` entries, recorded by the bug, now open correctly with no migration.
6. **Internal names stay**: `MPSettingID.Internal_RecentProjects`, `Main_RecentProjectsCount`, `MPRecentProjectsController` and the widget keys keep their names, so stored settings carry over and the change stays small. Their doc comments say they hold `.th2` files too.
7. **Therion needs a configuration file.**
   * _Open project and run Therion_ (Ctrl+T) with a picked `.th2` or `.th`: the file opens as in decisions 2 and 3, Therion doesn't run, and a message says why: _Therion needs a configuration file to run. {file} was opened without running Therion._ (new string).
   * The same for a positional `.th` on the command line, and for `--thconfig` naming a `.th` or `.th2`.
   * **Run Therion is disabled while the user edits a loose file** (changed by the user): the app bar's _Run Therion_ button, its compact menu entry and the `T` shortcut are disabled when the active tab is a loose file, that is, a `.th2` outside the open project, or any file of a project whose root is a `.th`. Its tooltip then says why: _Therion needs a configuration file: the active file isn't part of a project with one._ (new string). With the active tab a file of a `thconfig` project, or no tab, it works as today (enabled when a project is open).
   * Creating a temporary `thconfig` for a `.th` is out of scope.
8. **Command line**: `--th2 <file>` and a positional argument go through `kindOf`, so a `.th` given with `--th2` opens as a data-root project instead of a broken tab.
9. **Crash recovery** opens the recorded root with the shape `kindOf` gives, so a recovered `.th` project keeps its data shape.
10. **Out of scope:** drag and drop of files onto the window, OS file associations (`MimeType=` and `%F` in the `.desktop` files, `CFBundleDocumentTypes` on macOS, Windows associations) and loose `.th` text tabs without a project.

## 4. Steps

### 4.1 Root shape instead of a flag

* `THProjectController.openProject(String path, {THProjectShape? rootShape})` replaces `{bool forceConfigShape}`; `null` keeps detection. `_rootForcedConfigShape` becomes `THProjectShape? _rootShape`, passed by `reloadProject` and the full re-parses (`th_project_controller.dart:~771`, `~943`, `~1291`) as `expectedShape`.
* `MPProjectLoader` (`mp_dialog_aux.dart`) and `THProjectControllerOperations` fakes in `test/` follow the new signature.
* Every current caller passes `rootShape: THProjectShape.config`, except the ones changed below.

### 4.2 Opening by kind

* `MPOpenFileAux.kindOf` (decision 1) and `MPOpenFileAux.shapeFor(MPOpenFileKind)` (`config` → `THProjectShape.config`, `data` → `THProjectShape.data`).
* `MPGeneralController.openStandaloneTH2File(String path)` (decision 2); `TH2FileTabsPage` calls it instead of `_openTH2FileFromPath`. After the tab is added, if `File(path).existsSync()`, `mpRecentProjectsController.recordOpened(canonicalPath)`.
* `MPDialogAux.openPickedFile(BuildContext context, String path)` (new), shared by `pickProjectFile` and `openRecentProject`:
  * `th2`: `openStandaloneTH2File(path)`;
  * otherwise: `confirmDiscardProject()`, then `openProject(path, rootShape: shapeFor(kind))`.
* `pickProjectFile` asks the guard only after the pick, and only when the picked file is a project: today it asks before the picker so a cancelled question doesn't waste a pick, but a `.th2` must not ask at all. The picker's `pickFile` test hook stays.
* `lastAccessedDirectory` is set to the file's folder in every case.

### 4.3 Therion runs

* `runTherionAndOpenProjectInBackground`: for `config`, as today. For `th2` and `data`, open by kind (§4.2) and show the message of decision 7 with `MPDialogAux`'s usual snackbar or message dialog; no run.
* `pickProjectFileAndRunTherion`: the guard is asked after the pick when the file is a project (as in §4.2).
* `THProjectController.hasConfigRoot` (`@computed`): a project is open and its root is a `THConfigFileNode`.
* `MPGeneralController.isActiveTabLooseFile` (`@computed`): the active tab is a `.th2` with no node in the open project (`thProjectController.nodeByCanonicalPath(tab) == null`, the test the _Open files outside the project_ section uses, `th_project_tree_widget.dart:~268`), or a project is open without `hasConfigRoot` and the active tab is one of its files.
* `TH2FileTabsPage`: the Run Therion `IconButton` (`th2_file_tabs_page.dart:~504`), the compact menu's `runTherion` entry (`_buildTherionMenuEntries`, `~816`) and the `T` key handler (`~1261`) are enabled only when `hasOpenProject && hasConfigRoot && !isActiveTabLooseFile`. `MPDialogAux.rerunTherionForOpenProject` checks `hasConfigRoot` too, so no caller can run Therion on a `.th`. The tooltip shows the new reason when the button is disabled for a loose file, and _Therion not found_ keeps priority.
* Ctrl+T (`_pickProjectAndRunTherionIfNoProject`) is unchanged: it only acts with no project open, and picks a file.

### 4.4 Command line

* `_runStartupFileActions` (`th2_file_tabs_page.dart:148`): each `--th2` path and the positional argument go through `kindOf`: `th2` → `openStandaloneTH2File`; `data` → `openProject(path, rootShape: data)` and the message; `config` → as today. `--thconfig` naming a `.th` or `.th2` opens it by kind, with the message.
* The recovery check (`_skipCommandLineProject`) applies to `data` projects too.

### 4.5 Recent list

* `MPRecentProjectsController`: no logic change; doc comment updated (decision 6).
* `th_project_tree_recent_projects_widget.dart`: the leading icon by `kindOf` (decision 5); a `.th2` entry is enabled when it is open (only the open project's entry, `thconfig` or `.th`, is disabled and checked); choosing an entry calls `openPickedFile` through the existing `openRecentProject` callback.

### 4.6 Localization and help

* `.arb` (EN and PT), then `flutter gen-l10n`: change `projectTreeOpenProjectButton`, `projectTreeRecentProjectsCaption`, `projectTreeRecentProjectsTooltip`, `mpSettingsSettingMainRecentProjectsCount` and `projectTreeSelectProjectDialogTitle` (decision 4); add the Therion message and the loose-file Run Therion tooltip (decision 7). Update their `description`s.
* `assets/help/{en,pt}/mapiah_home_help.md`: the **Open project** paragraph (line 11) becomes **Open project/file**: a configuration with any name opens as a project, a `.th` as a project without a configuration, a `.th2` as a file outside the project without closing the open project; the **Recent projects** paragraph (line 13) becomes **Recent projects/files** and covers `.th2` entries; the action list (lines 46, 47) and **Run Therion** (line 33) say Therion needs a configuration.
* `assets/help/{en,pt}/mp_settings_page_help.md`: the setting's entry and index link renamed.
* `assets/help/{en,pt}/keyboard_shortcuts_main.md` and `keyboard_shortcuts_edit.md`: _Open project/file_ for Ctrl+O, keeping alphabetical order.
* The phase 4 project tree plan (`2026-08-24-therion-project-parsing-phase4-project-tree-side-column.md`, lines 26 and 268) and `2026-12-07-open-recent-projects.md` (decision 9) get a note pointing here.

## 5. Tests

Write each test first and see it fail.

* **`t4051_mp_open_file_aux_test.dart`**: `kindOf` for `.th2`, `.TH2`, `.th`, `.Th`, `.thconfig`, `thconfig`, no extension, other extensions; `shapeFor`.
* **`t4052_open_loose_files_test.dart`** (with `th_project_controller_test_aux.dart` and temp files):
  * `pickProjectFile` with a picker returning a `.th2`: a tab opens for it, no project opens, an open project stays open, the guard isn't asked, the file is recorded in the recent list;
  * the same `.th2` while it belongs to the open project: its tab opens, the project stays;
  * a `.th`: the root is a `THDataFileNode` with a `THSurveyNode` child, the `input`ed `.th2` is a `TH2FileNode`; `reloadProject` keeps the data root;
  * a `thconfig` with another extension: still a config root;
  * a recent `.th2` entry opens a tab; a recent `.th` entry opens a data-root project;
  * cancelling the guard for a `.th` leaves the open project as it was.
* **Therion** (extend the pick-and-run tests): Ctrl+T with a `.th2` or `.th` opens it, doesn't start a run (fake `runTherionStarter`) and shows the message; `hasConfigRoot` is false for a `.th` root and true for a config root.
* **Run Therion button** (widget test on `TH2FileTabsPage`, with the `rerunTherionForOpenProject` hook): with a `thconfig` project open, enabled when the active tab is a project `.th2` or the `thconfig`, disabled with the new tooltip when the active tab is a loose `.th2`, enabled again when switching back; with a `.th` project open, disabled for its files; the `T` key and the compact menu entry follow the button.
* **Command line**: `--th2 x.th` opens a data-root project, not a tab; a positional `.th` doesn't run Therion.
* **Recovery**: a recovered `.th` root opens with a data root.
* **Widgets**: update `t4040`/`t4041` for the new labels; a `.th2` entry shows the drawing icon and stays enabled when its tab is open; a `.th` entry shows the text file icon and is disabled while it is the open project.
* **Recording**: opening a loose `.th` or `.th2` from the picker, the recent list or the command line records it; a project `.th2` opened from the tree doesn't.
* Update tests that check the help pages and shortcut pages, and any that find _Open project_ by text.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.4.0 (unreleased):
  * **Fixes**: "_Open project_, the recent list and the command line open `.th2` and `.th` files again: a `.th2` opens as a file outside the project, without closing the open project, and a `.th` opens as a project without a configuration file. Before, both were read as configuration files, giving an empty tree."
  * **New features**: "_Open project_ is now _Open project/file_, and the recent list, _Recent projects/files_, also remembers `.th` and `.th2` files opened on their own, each kind with its own icon. Therion runs ask for a configuration file: a `.th` or `.th2` opened with _Open project and run Therion_ opens without a run, saying why, and _Run Therion_ is disabled while the active tab is a file outside a project with a configuration file."
  * Version check: 1.4.0 already has new features; this adds a fix and a visible improvement, so MINOR still fits.
* Update this plan's **Status** when implemented.

## 7. Risks

* **The guard after the pick** (§4.2): a cancelled guard question now wastes a pick of a project file. Acceptable: the alternative asks about the project before opening a `.th2`, which doesn't touch it.
* **A `.th` that is also included by a `thconfig`**: opening it alone gives a different tree (no config search folders), as Therion would without the config. The tree's errors show missing inputs.
* **Old tests and code assuming `forceConfigShape`**: the signature change makes every caller visible to the analyzer, so none is missed.
