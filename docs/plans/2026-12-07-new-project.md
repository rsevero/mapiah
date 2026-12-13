<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# New Project

**Date:** 2026-12-07
**Status:** Implemented on 2026-12-07. One change from the confirmed text: names can't contain `.` (decision 5), since Mapiah's Therion keyword rule (`mpKeywordRegex`) doesn't allow it and `a.b` would name a survey nested in another; the `dotsOnly` problem went away with it. All decisions in [section 3](#3-decisions) confirmed by the user on 2026-12-07; decision 1 was changed so every starter file begins with `encoding UTF-8`, and decision 2 so an existing empty folder is accepted too. Checked against `main` at `718d9d1d`. Closes the `TODO.md` item _Fix: button "New project" not working._

**Changed on 2026-12-13:** an existing folder no longer has to be empty. It may hold any other files and subfolders, which are kept; it is refused only when it already has an entry (file, folder or link) named `<name>.thconfig`, `<name>.th` or `<name>.th2`, and the dialog names those entries. `mpNewProjectIgnoredFolderEntries` went away with the old rule. Decisions 2, 3 and 7 and sections 4 and 6 below describe the current rule.

**Changed again on 2026-12-13:** Mapiah no longer makes the project's folder by itself. The dialog asks for the _Project folder_, not a name and a location: _Browse..._ picks an existing folder and _Create folder_ asks for a name and creates a folder inside the chosen one (or inside the start folder while none is chosen) and chooses it. No folder is chosen when it opens. The project goes in the chosen folder and the folder's name is the project's name, checked as in decision 5. Decisions 2, 3, 5 and 7 and section 4.1 describe this; sections 4.2 to 6 still give the first design's details where they don't conflict.

**Changed on 2026-12-13, third time:** no `.th2` file is created. The starter set is `<name>.thconfig` and `<name>.th`, whose survey is empty (no `input` line); the user adds a drawing from the project tree (_Include new file inside_ › _.th2 file…_ on the survey). Only `<name>.thconfig` and `<name>.th` can clash; an existing `<name>.th2` is left alone. `th2Content` went away. Decisions 1, 2 and 4 and section 4.1 describe this; mentions of three files or of `<name>.th2` in sections 4.2 to 7 belong to the first design.

## 1. Goal

The project tree's _New project_ button creates a small, working Therion project in a folder the user chooses and opens it, so the user can start drawing at once and run Therion on it.

The button isn't broken: it is a placeholder that was never implemented. Its `onPressed` (`th_project_tree_widget.dart:477`) only shows the snackbar _New project isn't implemented yet._ (`projectTreeNewProjectNotImplemented`). Fixing it means building the feature.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| The button | `_buildEmptyState` (`th_project_tree_widget.dart:~452`), key `THProjectTreeNewProjectButton`, between _Open project_ and _Run Therion_ | Shows the "not implemented" snackbar. Only offered while no project is open. No test covers it. |
| Opening a project | `THProjectController.openProject(configFilePath, {forceConfigShape})` (`th_project_controller.dart:179`) | Canonicalizes the path, loads the project recursively and applies the result. Every caller passes `forceConfigShape: true`. |
| Opening from the tree | `MPDialogAux.pickProjectFile` (`mp_dialog_aux.dart:1142`) | Asks the unsaved-changes guard (`mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()`), picks a file, calls `openProject(path, forceConfigShape: true)`. The project file picker is guarded against opening twice by `_isFilePickerOpen[MPFilePickerType.project]`. |
| Last folder | `MPGeneralController.lastAccessedDirectory`, `MPDirectoryAux.pickerInitialDirectory` | Where pickers start. |
| Save dialogs | `TH2FileEditController` Save As (`th2_file_edit_controller.dart:~3297`), `THTextEditorControllerBase._defaultSaveAsFilePicker` | Use `FilePicker.saveFile(..., bytes: Uint8List(0))`, which writes an empty file at the chosen path. |
| New TH2 in memory | `MPGeneralController.getTH2FileEditControllerForNewFile` (`mp_general_controller.dart:635`) | Builds an unsaved `TH2File` with an encoding and one scrap. Not used here: the starter files are written to disk before the project opens (decision 4). |
| Dialog layout | `MPDialogBottomWidget` | Bottom buttons that stay visible while the content scrolls. |
| Help | `assets/help/{en,pt}/mapiah_home_help.md`, _Project workflow_ and _Top bar_ sections | Describe _Open project_ and _Run Therion_; nothing about _New project_. |

## 3. Decisions

1. **What is created** (changed on 2026-12-13): a starter set of two files, all in UTF-8 with LF line endings, named after the project folder `<name>`. Each starts with the line `encoding UTF-8`:
   * `<name>.thconfig`:
     ```
     encoding UTF-8
     source <name>.th
     export map -output <name>.pdf
     ```
   * `<name>.th`:
     ```
     encoding UTF-8
     survey <name>
     endsurvey
     ```

   No `<name>.th2` is created (until 2026-12-13 it was, with one empty scrap `<name>-s1`, and the survey had `input <name>.th2`).
2. **Where** (changed on 2026-12-13): the user chooses the project folder, an existing one or one made with the dialog's _Create folder_; `createProject` never creates a folder. Mapiah puts the two files in it. The folder may hold any other files and subfolders, which are left in place, an existing `<name>.th2` included; it can't be used only when it already has an entry, of any kind, named `<name>.thconfig` or `<name>.th`. The folder's name is the base of every file name and id above, and the configuration file is `<name>.thconfig`.
3. **How the folder is chosen** (changed on 2026-12-13): a small Mapiah dialog, _New project_:
   * _Project folder_: the chosen folder, shown as a path, or _No folder chosen…_ when the dialog opens.
   * _Browse..._ opens the system folder picker (`FilePicker.getDirectoryPath`) at the chosen folder, or, while none is chosen, at the start folder: `lastAccessedDirectory` (through `MPDirectoryAux.pickerInitialDirectory`), or the home folder when that is empty.
   * _Create folder_ opens a small dialog that asks for the folder's name (checked as a project name, decision 5, and refused when the name is already taken there), creates the folder inside the chosen folder, or the start folder while none is chosen, and chooses it.
   * Once a folder is chosen: the _Project name_ (the folder's name), and either why it can't be used (an invalid name, the folder gone, or entries named like the starter files, which it names) or the files that will be created, as full paths.
   * _Create_ and _Cancel_ in an `MPDialogBottomWidget`. _Create_ is enabled only with a chosen folder that can be used.

   The system save dialog isn't used: it is made for files. On Linux it writes an empty file at the chosen path (as `bytes: Uint8List(0)` does today) and offers to replace an existing entry, and on all three systems it can't refuse a name that isn't a valid Therion id. A Mapiah dialog validates the folder's name and is the same on Linux, macOS and Windows.
4. **Then it opens** (confirmed on 2026-12-07): after writing the files, Mapiah sets `lastAccessedDirectory` to the parent folder and calls `openProject(<folder>/<name>.thconfig, forceConfigShape: true)`, as _Open project_ does. No tab is opened: the project tree shows the two files and the empty survey; the user adds a drawing with _Include new file inside_ › _.th2 file…_ on the survey.
5. **Valid names** (confirmed on 2026-12-07): the name is used as a file name and as Therion survey and scrap ids, so it must be a valid Therion keyword: ASCII letters, digits, `_` and `-` (`mpKeywordRegex`), not starting with `-`, at most `mpNewProjectNameMaxLength` (64) characters. A name typed in _Create folder_ is trimmed; a chosen folder's name isn't, so surrounding spaces in it are invalid characters (`validateFolderName`). The checks are pure functions, `MPNewProjectAux.validateName(String name)` and `validateFolderName(String folder)`, so they can be tested without widgets.
6. **Unsaved changes** (confirmed on 2026-12-07): the button is only offered while no project is open, so there is no project to discard. Standalone `.th2` tabs stay open, as they do when opening a project. The guard is still asked first (`confirmDiscardProject`), as in `pickProjectFile`, so the action stays correct if it is ever offered with a project open; with no project it returns `true` at once.
7. **Failures** (confirmed on 2026-12-07): if writing a file fails (no permission, disk full, a file appeared in the folder meanwhile), Mapiah shows the error in the dialog, which stays open, and removes the files it wrote in this attempt. The folder is never removed, and nothing that was there before is overwritten or deleted. Just before writing, the folder is checked again: it must exist and still have no entry named like a starter file (decision 2). _Create folder_ creates its folder with `Directory.createSync()` (not `recursive`) and shows a failure in its own dialog. Each file is created exclusively (check that it doesn't exist, then open with `FileMode.writeOnly`), so a file that appeared meanwhile makes the attempt fail instead of being overwritten.
8. **No keyboard shortcut** (confirmed on 2026-12-07) (Ctrl/Cmd+N was removed with the standalone _New file_ action; see `CHANGELOG.md`). No command-line option.
9. **Out of scope** (confirmed on 2026-12-07): templates or options for the starter files (projection, scale, author, export formats), creating a project in a folder that already has files, offering _New project_ in the header while a project is open, and adding files to an open project from the tree.

## 4. Steps

### 4.1 Creating the files

New `lib/src/auxiliary/mp_new_project_aux.dart`:

* `static MPNewProjectNameProblem? validateName(String name)`: returns `null` for a valid name, otherwise an enum value (`empty`, `invalidCharacters`, `startsWithDash`, `tooLong`); the dialog maps it to a localized message. (Returning an enum keeps localization out of the pure function.)
* `static String thconfigContent(String name)`, `thContent(String name)`: the texts of decision 1, with `\n` line endings and a final newline.
* `static String projectName(String folder)` and `static MPNewProjectNameProblem? validateFolderName(String folder)`: the folder's name and its check.
* `static List<String> plannedPaths(String folder)`: the two file paths, for the dialog's preview.
* `static MPNewProjectFolderState folderState(String folder)`: `missing` (not a folder), `usable` or `clashes` (the folder has an entry named like a starter file). Used by the dialog and by `createProject`.
* `static List<String> clashingNames(String folder)`: the starter file names already taken in the folder, by a file, folder or link, for the dialog's message.
* `static bool nameTaken(String parent, String name)` and `static String createFolder(String parent, String name)`: for _Create folder_; `createFolder` checks the name, refuses one already taken and returns the new folder's path.
* `static Future<String> createProject(String folder)`: checks the folder's name and that the folder is `usable` (`folderState`), writes the two files, and returns the `.thconfig` path. On any failure it removes the files it wrote (decision 7) and rethrows an `MPNewProjectException` holding the failed path and the `FileSystemException` message.
* Literal file extensions, the default scrap suffix `-s1` and the maximum name length go in `mp_constants.dart` (`mpNewProjectNameMaxLength`, `mpNewProjectScrapIDSuffix`; reuse the existing `.th2`/`.th`/`.thconfig` extension constants if present, otherwise add them).

### 4.2 Dialog

New `lib/src/widgets/mp_new_project_dialog_widget.dart`, `MPNewProjectDialogWidget`, a `StatefulWidget` shown with `showDialog`:

* Fields: name (`TextField`, key `MPNewProjectDialogName`, autofocus), location (read-only text, key `MPNewProjectDialogLocation`, and _Browse_, key `MPNewProjectDialogBrowse`), preview list (key `MPNewProjectDialogPreview`), error text under the name field.
* Constructor parameters for tests, as other dialogs do: `MPDirectoryPicker? pickDirectory`, `Future<String> Function(String location, String name)? createProject`, `String? initialLocation`.
* Enter in the name field acts as _Create_ when it is enabled; Escape cancels.
* On _Create_: calls `createProject`; on success closes with the `.thconfig` path; on `MPNewProjectException` shows the localized error (decision 7) and stays open.

### 4.3 Wiring

* `MPDialogAux.newProject(BuildContext context, {MPNewProjectDialogOpener? openDialog})`: `confirmDiscardProject()`; then the dialog; if it returns a path, `lastAccessedDirectory = p.dirname(p.dirname(path))` and `await mpLocator.thProjectController.openProject(path, forceConfigShape: true)`. Guarded against opening twice like the project picker (a new `MPFilePickerType.newProject` entry in `_isFilePickerOpen`, or a separate flag).
* `th_project_tree_widget.dart`: the button's `onPressed` calls `MPDialogAux.newProject(context)`, through an optional widget parameter (`MPNewProject? newProject`) for tests, as `pickProjectAndRunTherion` does.
* Remove `projectTreeNewProjectNotImplemented` from both `.arb` files.

### 4.4 Localization and help

* New `.arb` strings (EN and PT), then `flutter gen-l10n`:
  * dialog title _New project_ / _Novo projeto_ (reuse `projectTreeNewProjectButton` if the wording fits);
  * _Project name_ / _Nome do projeto_; _Location_ / _Local_; _Browse_ / _Procurar_; _Files to be created:_ / _Arquivos que serão criados:_; _Create_ / _Criar_; _Cancel_ (reuse the existing key);
  * name problems: _Enter a name._ / _Digite um nome._; _Use only unaccented letters, digits, "_" and "-"._ / _Use apenas letras sem acento, dígitos, "_" e "-"._; _The name can't start with "-"._ / _O nome não pode começar com "-"._; _At most {max} characters._ / _No máximo {max} caracteres._; _The folder "{name}" already exists here and has {files}._ / _A pasta "{name}" já existe aqui e tem {files}._; _The existing folder "{name}" will be used._ / _A pasta existente "{name}" será usada._; _A file with this name already exists here._ / _Já existe um arquivo com este nome aqui._ (when `<location>/<name>` is a file);
  * failure: _Couldn't create the project: {error}_ / _Não foi possível criar o projeto: {error}_;
  * folder picker title _Choose where to create the project_ / _Escolha onde criar o projeto_.
* Help pages `assets/help/{en,pt}/mapiah_home_help.md`:
  * _Project workflow_: a paragraph on **New project**: the dialog, the name rules, the new or existing folder and the three files with their contents, that the project opens afterwards and `<name>.th2` is ready for drawing, and that Run Therion works on it once the drawing has content.
  * _Top bar_ list (or wherever the empty-state actions are listed): a **New project** entry next to **Open project**.
* No keyboard shortcut changes.

## 5. Tests

Write each test first and see it fail (the button test fails today with the snackbar).

* **`MPNewProjectAux.validateName`**: accepts `cave`, `Cave_2`, `a-b`; refuses empty and spaces-only, `a.b`, `.`, `..`, `my cave`, `caverna-ã`, `-cave`, `.`, `..`, `a/b`, `a\b`, 65 characters; trims surrounding spaces.
* **Contents**: the three texts for `cave` are exactly those of decision 1: each starts with `encoding UTF-8`, LF endings and a final newline.
* **`createProject`** (in a temp folder, paths built with `p.join` so it passes on Windows):
  * creates `<tmp>/cave/` with the three files and returns the `.thconfig` path;
  * uses an existing empty folder, and one with other files and subfolders: the three files are written in it and the folder and what was in it are kept;
  * refuses a folder with an entry named like a starter file and leaves it untouched;
  * uses an existing folder holding only `.DS_Store`, `Thumbs.db` or `desktop.ini`, and leaves those in place;
  * refuses an existing folder with any other entry (a file, a subfolder, a hidden file such as `.git`) and leaves it and its contents untouched;
  * refuses when `<location>/<name>` is a file;
  * when a write fails in a folder it created (make the third file's path a folder before calling, or inject a writer), removes the files it wrote and the folder, and rethrows `MPNewProjectException`;
  * when a write fails in an existing folder, removes the files it wrote and keeps the folder and what was in it.
* **`folderState`**: `missing`, `usable` (no entries, or none named like a starter file), `clashes` and `file`; **`clashingNames`** lists the taken names, whatever their kind.
* **The starter project loads cleanly**: `openProject` on the created `.thconfig` gives a tree with the three file nodes, the survey and the scrap, and no project errors. Parsing `<name>.th2` with `TH2FileParser` gives no errors.
* **Dialog widget**: _Create_ is disabled for an empty or invalid name, for an existing folder with entries named like starter files and for an existing file, with the right message; enabled for an existing folder without them, with the "will be used" note; the preview shows the four paths; _Browse_ uses the injected picker and updates the location and preview; _Create_ calls the injected creator and returns the path; an injected failure shows the error and keeps the dialog open; _Cancel_ returns `null`.
* **Button**: tapping _New project_ in the empty state opens the dialog (no snackbar); creating a project with injected collaborators opens it in the tree and sets `lastAccessedDirectory`; cancelling leaves no project open and writes nothing.
* **Help/l10n**: the existing help-page and catalog-parity tests pass with the new keys and without `projectTreeNewProjectNotImplemented`.
* Run `flutter analyze` and the whole suite.

## 6. Documentation

* `CHANGELOG.md`, 1.3.0 (unreleased), when implemented. This makes a placeholder button work by adding a new action, so it goes in **New features**, not **Fixes**: "The project tree's _New project_ button creates a new Therion project: it asks for a name and a location, creates a folder with that name (or uses an empty one that already exists) holding `<name>.thconfig`, `<name>.th` and `<name>.th2` (a survey with one empty scrap), and opens it." A new feature that breaks nothing: MINOR, consistent with 1.3.0 (see Versioning in `AGENTS.md`).
* Mark the `TODO.md` item done.
* Update this plan's **Status** when implemented.

## 7. Risks

* **Therion on an empty drawing:** running Therion on the fresh project, before anything is drawn or any centreline exists, may end with warnings or an error about an empty map. That is Therion's report of an empty project, not a broken one; the help page says Run Therion works once the drawing has content. If it fails outright, consider adding a commented-out `centreline` block to `<name>.th` as a hint.
* **Name rules stricter than the file system:** a user may want spaces or accented letters in the folder name. They are refused because the name is also the survey and scrap id, which Therion restricts. Allowing a free folder name with a separate id can come later if users ask for it.
* **Case-insensitive file systems (macOS, Windows):** `Cave` when `cave` exists resolves to that folder, since `Directory.existsSync` follows the file system's rules; it is then used only if it has no entry named like a starter file, and its name on disk keeps its case (`cave`) while the files are named `Cave.*`. Acceptable; the preview shows the paths as typed.
* **Folder becomes non-empty between the dialog's check and _Create_:** `createProject` checks again just before writing, and each file is created exclusively (decision 7), so nothing is overwritten.
* **Folder picker without a result on some Linux desktops:** `getDirectoryPath` returns `null` on cancel; the location then stays as it was.
