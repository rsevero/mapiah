<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Open Generated Files From the Run Therion Dialog

**Date:** 2026-12-13
**Status:** Implemented on 2026-12-13. Differences from the plan: Therion's source (`thexport::get_output`) resolves a relative output against the folder of the configuration file holding the `export` line, not the working folder, so decision 1 does that; the default name depends on the export's format, so `THConfigExport` now also records `-fmt`/`-format` (`format`); the failure snack bar is shown from the dialog's own context; the keyboard shortcut pages got a _Run Therion dialog_ section, listing T and Esc too; the tests are `t4078` (detection) and `t4079` (dialog), with a format test added to `t3800`; the bottom buttons are in an end-aligned `Wrap`, so in a window narrower than the dialog's 900 pixels they move to a second line instead of overflowing, and the older dialog tests of `t3610` and `t3916` now use a desktop-size window (1280×900), as the rest of `t3610` does. All decisions in [section 3](#3-decisions) confirmed by the user on 2026-12-13; the user also settled the open questions then: confirm before opening many files (decision 6), `O` as the shortcut (decision 9) and no _Open folder_ (decision 10). Checked against `main` at `a61aac37`.

## 1. Goal

The _Run Therion_ dialog gets an _Open generated files_ button. After a run, it opens each file that run produced (the PDF map, the Loch `.lox` model, the SVG, the KML…) with the operating system's default application for its type. Log files (`therion.log` and any other `.log`) are never opened.

Today the user must leave Mapiah, find the output folder and open each file by hand after every run.

## 2. What exists today

| Piece | Where | What it does now |
|---|---|---|
| The dialog | `MPRunTherionDialogWidget` (`lib/src/widgets/mp_therion_run_dialog_widget.dart`) | Runs Therion on open and on _Run_ (shortcut `T`); bottom row (`MPDialogBottomWidget`): help button, spacer, _Run_, _Close_. |
| Run start time | `_startTime`, set by `_updateStartTime` | The run's start minus `mpTherionLogOlderLimitDuration` (1.5 s). `_readTherionLogLines` uses it to ignore a `therion.log` older than the run. |
| End of run | `_onTherionRunFinished` | Reads `therion.log`, feeds diagnostics to the project, rewrites the output pane. The natural place to detect outputs. |
| Running state | `MPTherionRunner.isRunningNotifier`, `statusNotifier` | Already drive the _Run_ button's enablement. |
| Working directory | `MPTherionRunner.start` | Therion runs in the directory of the configuration file, with its basename as argument (`therionFileArgument`). |
| Export commands | `THConfigExport` (`lib/src/elements/th_config/th_config_export.dart`), `THConfigFile.exports` | Parsed `export <type> [options]`; `outputFilePath` holds `-o`/`-output` (later one wins, as Therion reads it), `null` when absent. |
| Config parser | `THConfigFileParser().parseString(content, filename:)` | Already used outside the project parser (`th_project_new_file_aux.dart`). `THProjectParser` follows a configuration file's `input` lines. |
| Opening things externally | `MPUrlLauncher.openUrl(Uri)` (`mp_url_launcher_io.dart`) | Linux: `gio open` with `GIO_USE_PORTAL=1` (works in the Flatpak, which has `--filesystem=host` and talks to `org.freedesktop.portal.OpenURI`), falls back to `url_launcher`'s `launchUrl(…, externalApplication)`; macOS/Windows: `launchUrl`. Used for web links only so far. |
| `open_file` package | `pubspec.yaml` | Declared but unused. |

## 3. Decisions

1. **How outputs are found**: from the export commands, not by scanning the folder. Mapiah parses the configuration file that was run (and the configuration files it reads with `input`, resolved as `THProjectParser` resolves them) and takes each `export`'s output path: `-o`/`-output` when present, Therion's default name for that export type otherwise (step 4.1 lists them, taken from Therion's sources). A relative path is resolved against the folder of the configuration file that holds the `export` line, as `thexport::get_output` does; an absolute one is kept. The configuration file is parsed fresh from disk when the run ends, so it matches what Therion just read, whether or not the run targets the loaded project.
2. **Only this run's files**: a candidate counts only when it exists, is a regular file and its modification time is after `_startTime`, the same freshness rule as `therion.log`. A file left over from an earlier run, or one Therion failed to rewrite, is not opened.
3. **Never logs**: files named `therion.log` (`mpTherionLogFileName`) or with a `.log` extension are dropped, whatever export produced them. A directory output (the `esri` shapefile export writes a folder) is dropped too: it isn't a file to open with an application.
4. **Duplicates**: the same path from two exports is opened once; order follows the configuration file.
5. **The button**: _Open generated files_, in the bottom row, between the spacer and _Run_. Enabled when the run is not running and at least one file was found; disabled otherwise (while running, before the first run ends, and after a run that produced nothing). Its tooltip lists the file names when enabled (_Open cave.pdf, cave.lox with their default applications_) and says why when disabled (_Therion generated no files in this run_). The detection runs again after every rerun.
6. **Opening**: one default-application launch per file, all at once. When there are more than `mpTherionGeneratedFilesConfirmThreshold` files (5, in `mp_constants.dart`), Mapiah asks first: _Open 8 generated files?_, listing them, with _Open_ / _Cancel_; at 5 or fewer it opens them without asking. A file the system can't open (no default application, launch failure) doesn't stop the others; Mapiah lists the failures in a snack bar (_Couldn't open cave.3d: no application is set for this file type._). The dialog stays open.
7. **Errors and warnings**: the button doesn't depend on the run status. A run with errors that still wrote a fresh PDF can open it; decision 2 keeps stale files out.
8. **How files are launched**: through `MPUrlLauncher.openUrl(Uri.file(path))`, adding a thin `MPUrlLauncher.openFile(String path)` that builds the URI (so Windows drive letters and spaces are encoded right). It already handles the Flatpak through the portal. The unused `open_file` package is not used; removing it from `pubspec.yaml` is left out of this task.
9. **Keyboard shortcut** (confirmed by the user): `O` in the dialog, beside `T` for _Run_, through the same `Shortcuts`/`Actions` pair. Listed in the keyboard shortcut pages.
10. **Out of scope**: opening files automatically after each run (a setting could come later); choosing which file to open (a menu per file); opening the output folder, or a folder output such as the shapefile export's (set by the user); detecting files Therion writes without an `export` (e.g. `-l` log options, `.tmp` files).

## 4. Steps

### 4.1 Detection

* Therion's default output names, from its sources (`get_output` calls in `thexpmap.cxx`, `thexpmodel.cxx`, `thexpdb.cxx`, `thexptable.cxx`, `thexpuni.cxx`, `thexpshp.cxx`), depend on the export type and its `-fmt`/`-format` value: `map` defaults to `pdf` (`cave.pdf`; `svg` → `cave.svg`, `survex` → `cave.3d`…), `atlas` is only `cave.pdf`, `model` defaults to `loch` (`cave.lox`; VRML is `cave.wrl` on Windows, `cave.vrml` elsewhere), `database` has no default format (`sql` → `cave.sql`, `csv` → `cave.csv`), and `cave-list`, `continuation-list` and `survey-list` default to `html` (`table.html`). They live in `MPTherionGeneratedFilesAux`. An unknown export type or format with no `-o` yields no candidate, as Therion writes nothing then.
* `THConfigFileParser` records the `-fmt`/`-format` value in `THConfigExport.format`.
* New `MPTherionGeneratedFilesAux` (`lib/src/auxiliary/mp_therion_generated_files_aux.dart`), pure and testable:
  * `candidatePaths({required String thConfigFilePath, required THConfigFile configFile, required List<THConfigFile> inputConfigFiles})`: absolute, normalized, deduplicated output paths in file order (decisions 1 and 4), logs removed (decision 3).
  * `Future<List<String>> generatedFiles({required List<String> candidates, required DateTime since})`: those that exist as regular files modified after `since` (decisions 2 and 3).
  * `Future<List<String>> detect({required String thConfigFilePath, required DateTime since})`: reads and parses the configuration file and the configuration files it `input`s, then the two above. A configuration file that can't be read or parsed gives an empty list and a log entry, never an exception.

### 4.2 Dialog

* `_MPRunTherionDialogWidgetState`: a `ValueNotifier<List<String>> _generatedFilesNotifier`, cleared in `_startTherionRun` and filled at the end of `_onTherionRunFinished` with `MPTherionGeneratedFilesAux.detect(thConfigFilePath: widget.thConfigFilePath, since: _startTime)`; disposed in `dispose`.
* The button of decision 5, built from `isRunningNotifier` and `_generatedFilesNotifier` (a `ListenableBuilder` over both, or nested `ValueListenableBuilder`s as the _Run_ button does).
* `_openGeneratedFiles()`: above the threshold, shows the question of decision 6 (an `AlertDialog` whose content scrolls, buttons in `MPDialogBottomWidget`) and stops on _Cancel_; then calls `MPUrlLauncher.openFile` for each file, collects the failures and shows the snack bar of decision 6.
* `_OpenGeneratedFilesIntent` bound to `O` (decision 9), invoking the same method only when the button is enabled.
* Let the dialog take an optional file opener (`Future<bool> Function(String path)`) for tests, defaulting to `MPUrlLauncher.openFile`, as it already takes an optional `therionRunner`.

### 4.3 Launcher

* `MPUrlLauncher.openFile(String path)` → `openUrl(Uri.file(path))`, with the stub version returning `false`.
* Check on each platform (in `2026-12-09-platform-manual-checks.md`) that a PDF, a `.lox` and an SVG open: Linux native, Linux Flatpak (portal), macOS, Windows (`launchUrl` with a `file:` URI and a path with spaces and non-ASCII letters).

### 4.4 Localization and help

* New `.arb` strings (EN and PT), sorted, then `flutter gen-l10n`: the button _Open generated files_ / _Abrir arquivos gerados_; its tooltips (enabled, with the file list: _Open {files} with their default applications_ / _Abrir {files} com seus aplicativos padrão_; disabled: _Therion generated no files in this run_ / _O Therion não gerou arquivos nesta execução_); the failure snack bar _Couldn't open {file}._ / _Não foi possível abrir {file}._; the question _Open {count} generated files?_ / _Abrir {count} arquivos gerados?_ (plural forms) and its _Open_ / _Abrir_ button.
* Help pages `assets/help/{en,pt}/run_therion_help.md`: a paragraph on the button: which files it opens (those the configuration file's `export` commands wrote in this run), that logs are never opened, that each opens with the system's default application, and the `O` shortcut.
* Keyboard shortcut pages `assets/help/{en,pt}/keyboard_shortcuts_main.md` (and `keyboard_shortcuts_edit.md` if it lists the dialog's `T`): `O`, _Open generated files (Run Therion dialog)_, in alphabetical order.

## 5. Tests

* `MPTherionGeneratedFilesAux` unit tests (new file, next free `t36xx` number):
  * `-o` and `-output`, relative and absolute, the later option winning; paths resolved against the configuration file's directory.
  * An export without `-o` uses the default name of its type; an unknown type without `-o` gives nothing.
  * Exports in a configuration file read through `input` are included.
  * `therion.log`, `something.log` (any case of the extension) and a directory output are dropped.
  * Duplicate outputs appear once, in file order.
  * Freshness: a file older than `since` is dropped, a newer one kept, a missing one dropped (with real files in a temporary directory, setting times with `File.setLastModified`).
  * An unreadable configuration file gives an empty list.
  * Paths built with `p.join` so the tests pass on Windows (coding guidelines, "Test-Specific Rules").
* Dialog widget tests (extending `t3610_ui_therion_run_dialog_test.dart`, with an injected runner and file opener):
  * The button is disabled while running and when nothing was generated, enabled after a run that wrote a file.
  * Pressing it, or `O`, calls the opener once per generated file and never for the log.
  * A failing opener shows the snack bar and the dialog stays open.
  * With 5 generated files they open without a question; with 6 the question appears, _Cancel_ opens nothing and _Open_ opens all 6.
  * A rerun clears the list until the new run ends.
