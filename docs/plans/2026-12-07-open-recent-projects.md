<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Open Recent Projects

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07 (tests `t4038` to `t4041`). Differences from the steps below: the settings page had no range check for numeric settings, so a new `MPSettingID.intRanges` map gives the range and the page shows _Enter a whole number from 1 to 20_; the empty state's list and the header menu are in `th_project_tree_recent_projects_widget.dart`, and both take an `openRecentProject` callback that tests replace. Formerly: proposed. All decisions in [section 3](#3-decisions) confirmed on 2026-12-07; decision 1 (how many, the order, no repeats) was changed by the user. Checked against `main` at `97068888`. Closes the `TODO.md` item _Create a "Open recent projects" entry_.

## 1. Goal

Mapiah remembers the projects the user opened, and lets them reopen one with a click instead of going through the file picker. The list survives restarts.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| Opening a project | `THProjectController.openProject(configFilePath, {forceConfigShape})` (`th_project_controller.dart:179`) | Canonicalizes the path (`THProjectPathResolver.canonicalize`), loads the project and applies the result (`_applyFreshLoadResult`). A missing root file loads as a `THMissingFileNode` root; a load that throws adds a `thProjectOpenFailed` error. Every caller passes `forceConfigShape: true`. |
| Callers | `MPDialogAux.pickProjectFile` (`mp_dialog_aux.dart:1142`): the project tree's _Open project_ button (`th_project_tree_widget.dart:470`) and Ctrl/Cmd+O, Ctrl/Cmd+Shift+O (`th2_file_tabs_page.dart:~1070`). `MPDialogAux.runTherionAndOpenProjectInBackground` (`:1347`): _Open project and run Therion_ (`pickProjectFileAndRunTherion`, Ctrl+T) and the command line (`--thconfig`, positional argument, `th2_file_tabs_page.dart:178`, `:211`) | All go through `openProject`. |
| Unsaved-changes guard | `mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()` | Asked before opening another project; `pickProjectFile` calls it before the file picker. |
| Where opening is offered | Project tree empty state (`_buildEmptyState`, `th_project_tree_widget.dart:~452`): _Open project_, _New project_ (not implemented), _Open project and run Therion_. Project tree header (`_buildHeader`, `:387`): collapse, title, search and, with a project, close | With a project open, only the keyboard shortcuts open another one. |
| Persistent settings | `MPSettingID` (`mp_setting_type.dart`), `MPSettingsController`, `mp_settings_page.dart` | `MPSettingType.stringList` exists (`getStringListWithDefault`, `setStringList`), used by `Internal_Default*Options`. Settings in the `Internal` section aren't shown on the settings page; the page draws the others by their type, and `MPSettingType.int` is supported. The settings help page documents the Main, Text editor, TH2 edit and Therion sections. |
| Last folder | `MPGeneralController.lastAccessedDirectory` | Set by the project file picker; the pickers start there. |

There is no recent-files or recent-projects list anywhere in Mapiah.

## 3. Decisions

All confirmed on 2026-12-07.

1. **What is remembered** (confirmed on 2026-12-07): the canonical absolute path of each project's root configuration file.
   * **Order:** from the most recently opened to the oldest.
   * **No repeats:** each project appears only once. Opening a project already in the list moves it to the top.
   * **How many:** a new setting, _Recent projects_ (`Main_RecentProjectsCount`, an integer from 1 to 20, default 5), in the Main section of Settings. Lowering it drops the oldest entries when the settings are applied; raising it doesn't bring dropped entries back.
2. **When a project is recorded:** whenever `THProjectController.openProject` loads it, so every way of opening counts: _Open project_, Ctrl/Cmd+O, _Open project and run Therion_, the command line and the recent list itself. It isn't recorded when the root file is missing (`THMissingFileNode` root) or the load throws. A project that loads with parse errors is recorded: it opened, and the user may be opening it to fix them. Reloading doesn't change the list.
3. **Storage:** the list itself is a new `Internal_RecentProjects` setting of type `stringList`, so it isn't shown on the settings page.
4. **Where the list is offered, two places in the project tree:**
   * **Empty state** (no project open): a _Recent projects_ section under the existing buttons, one row per project. Clicking a row opens it. Without recent projects the section isn't shown.
   * **Header:** the project tree's top row, which holds the collapse chevron, the _Project_ title, the search button and, with a project open, the close button. It gets a new history icon button, _Open recent project_, before the search button, always present. It opens a menu with the same projects, then a divider and _Clear list_. Disabled when the list is empty. This is the way to switch projects with the mouse while one is open.
5. **Each entry shows** the file name, with its folder below in smaller text, the home folder written as `~` on Linux and macOS; its tooltip is the full path. The open project's entry is marked and disabled.
6. **Opening an entry** asks the unsaved-changes guard first (`confirmDiscardProject`), as _Open project_ does, then calls `openProject(path, forceConfigShape: true)` and sets `lastAccessedDirectory` to the project's folder. Cancelling the guard leaves everything as it was.
7. **Missing files:** an entry whose file doesn't exist when the list is shown is disabled, with "Not found" instead of its folder. It stays in the list, since it may be on a drive that isn't connected; _Clear list_ removes everything. If the file disappears between showing the list and clicking, the open fails as any open of a missing file does, and the project isn't moved to the top (decision 2).
8. **No new keyboard shortcut.** Ctrl/Cmd+O keeps opening the file picker.
9. **Out of scope:** reopening the last project at startup, pinning entries, removing a single entry, and a recent list for standalone `.th2` files. (Since 2026-12-09 the list, renamed _Recent projects/files_, also holds `.th` and `.th2` files opened on their own, and opens each by its kind: see `2026-12-09-open-loose-th-th2-files.md`.)

## 4. Steps

### 4.1 Setting and list

* `MPSettingID.Internal_RecentProjects`, type `MPSettingType.stringList`, default empty, in the Internal section.
* `MPSettingID.Main_RecentProjectsCount`, type `MPSettingType.int`, default 5 (`mpRecentProjectsDefaultCount`), in the Main section. `MPSettingsController.recentProjectsCount` clamps the stored value to `mpRecentProjectsMinCount` (1) and `mpRecentProjectsMaxCount` (20), all in `mp_constants.dart`. The settings page reports a value outside that range as an error, as it does for other numeric settings; the localized label is _Recent projects_ / _Projetos recentes_ (`_localizedSettingName`).
* New `MPRecentProjectsController` (`lib/src/controllers/mp_recent_projects_controller.dart`), MobX, registered in `MPLocator` as `mpRecentProjectsController`:
  * `@readonly ObservableList<String> _paths`, loaded from the setting after `MPSettingsController.initialized`.
  * `@action void recordOpened(String canonicalPath)`: removes the path if present, inserts it first, trims to `recentProjectsCount`, saves the setting.
  * `@action void trimToCount()`: drops the oldest entries beyond `recentProjectsCount` and saves. Called when the settings are applied (the settings page's apply, after the new count is stored) and when the list is loaded.
  * `@action void clear()`: empties the list and saves.
  * Paths that aren't absolute, and repeated paths (keeping the first), are dropped when loading, so a hand-edited or corrupt setting can't break the menu or show a project twice.
* Run `build_runner` in the worktree for the new MobX class and commit its `.g.dart`.

### 4.2 Recording

* In `THProjectController.openProject`, after `_applyFreshLoadResult(result)` and only while the open is still current (`_isCurrent`): if `result.rootNode is! THMissingFileNode`, call `mpLocator.mpRecentProjectsController.recordOpened(canonicalRootPath)`.
* `reloadProject` doesn't record.

### 4.3 Opening from the list

* `MPDialogAux.openRecentProject(BuildContext context, String path)`: `confirmDiscardProject()`; if confirmed, `lastAccessedDirectory = p.dirname(path)`, then `await openProject(path, forceConfigShape: true)`. Shared by the empty state and the header menu.
* A pure helper `MPRecentProjectsAux.displayFolder(String path, {String? home})` gives the folder text with `~` for the home folder (`HOME` on Linux and macOS; unchanged on Windows), so it can be tested without the platform.

### 4.4 UI

* **Empty state** (`_buildEmptyState`): an `Observer` over `mpRecentProjectsController.paths` adds, below the buttons, a _Recent projects_ caption and one `ListTile`-like row per project (key `THProjectTreeRecentProject|<index>`), file name and folder (or "Not found", disabled), tooltip with the full path. The column scrolls if the window is short.
* **Header** (`_buildHeader`): an `IconButton` with `Icons.history` (key `THProjectTreeRecentProjectsButton`, tooltip _Open recent project_) anchoring a `MenuAnchor`. Its items: one `MenuItemButton` per project (key `THProjectTreeRecentProjectsMenuItem|<index>`), disabled for the open project (with a check mark) and for missing files; then a `Divider` and _Clear list_ (key `THProjectTreeRecentProjectsClear`). The button is disabled when the list is empty. Whether files exist is checked when the menu opens (`File.existsSync` on at most 20 paths).

### 4.5 Localization and help

* New `.arb` strings (EN and PT), then `flutter gen-l10n`: _Recent projects_ / _Projetos recentes_ (empty state caption), _Open recent project_ / _Abrir projeto recente_ (header tooltip), _Clear list_ / _Limpar lista_, _Not found_ / _Não encontrado_.
* Help pages `assets/help/{en,pt}/mp_settings_page_help.md`, Main section: a **Recent projects** entry (how many projects the list keeps, 1 to 20, default 5; lowering it drops the oldest), with its index entry.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_: how the list is filled (every opened project, once, from the most recently opened to the oldest, as many as the _Recent projects_ setting says), the two places it is offered, that missing projects stay but are disabled, and _Clear list_.
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail.

* **`MPRecentProjectsController`**: recording puts a path first; recording it again moves it to the top without duplicating it; with the default setting the list keeps 5, dropping the oldest; with the setting at 8 it keeps 8; lowering the setting and applying trims the list; `clear` empties it; the list is saved to and loaded back from `Internal_RecentProjects`; relative and repeated paths in the stored setting are dropped.
* **Setting**: `recentProjectsCount` is 5 by default and clamps stored values to 1–20; the settings page shows the field in the Main section and rejects 0 and 21.
* **Recording through `openProject`**: opening a temp project records its canonical path; opening a missing root file doesn't; a load that throws doesn't (the project controller's operations fake can throw); reloading doesn't change the order; a project with parse errors is recorded.
* **`MPRecentProjectsAux.displayFolder`**: the home folder becomes `~`, other folders are unchanged, Windows-style paths are unchanged.
* **Widgets**:
  * empty state: without recent projects no section is shown; with two, both rows show, most recent first; clicking a row opens that project; a missing project's row is disabled and says "Not found";
  * header: the button is disabled with an empty list; the menu lists the projects, the open one disabled; choosing another opens it; _Clear list_ empties the list and disables the button;
  * with unsaved changes, cancelling the guard's question leaves the open project as it was (use the guard's test hooks from the unsaved-changes guard tests).
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.3.0 (unreleased), **New features**, when implemented: "Mapiah remembers the last projects opened, 5 by default, set by the new _Recent projects_ setting in the Main section of Settings; each project appears once, from the most recently opened to the oldest. The project tree's empty state lists them, and its new _Open recent project_ button opens any of them, also while another project is open; projects whose file is missing are shown disabled, and _Clear list_ empties the list." A new feature that breaks nothing: MINOR, consistent with 1.3.0 (see Versioning in `AGENTS.md`).
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Paths on removable or network drives:** `File.existsSync` on an unreachable network path can be slow. It runs only when the menu opens or the empty state builds, on at most 20 paths; if it proves slow, check existence asynchronously and show entries as enabled until the check ends.
* **Same file name in several folders:** common for `thconfig`. The folder line under each name tells them apart.
* **Stale entries after moving a project:** they show as "Not found" until the list is cleared; a per-entry _Remove_ can come later if users ask for it.
