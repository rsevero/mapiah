<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion File Parsing: Remaining Issues

**Date:** 2026-12-03
**Status:** Open. These are the differences from Therion left after the work in [Therion File Parsing: Open Issues](2026-12-03-therion-file-parsing-open-issues.md), which are all fixed or warned about now. Each entry describes the code at `45f6e494`. Recheck the code it names before fixing it.

Therion's behaviour cited below is from its source at `~/devel/therion-rsevero` (`3158dbaf`), mostly `src/therion-core/thinput.cxx` (`read_line`, `open_file`) and `thparse.cxx` (`thsplit_word`, `thsplit_args`, `thmatch_token`).

**How to work on them:** one at a time, in its own branch and worktree. Write the failing test first, then the fix. Where an entry says **Decision**, settle it before writing code.

Mapiah can tell the user about a difference without changing how it reads the line. The `.th2` files have warnings since `274284bf` (`TH2FileWarningAux`: a badge on the file's row in the project tree, and markers in text mode). `.th` and configuration files have warnings as `THProjectParseError`s of severity warning, with localized text since `2a3aa82b` (`THProjectParseErrorKind`, `THProjectParseErrorTextAux`).

## Summary

| # | Issue | Files | Kind | Needs a decision |
|---|---|---|---|---|
| 1 | ~~A control character at the start of a line fails~~ (fixed) | `.th2` | Mapiah rejects what Therion reads | No |
| 2 | ~~A non-ASCII space between point coordinates breaks the file~~ (left as is, decided) | `.th2` | Mapiah stricter in a different way | Yes |
| 3 | Commands with the wrong number of arguments get no error (partly done: see its **Left**) | `.th`, config | Mapiah silent where Therion fails | Yes |
| 4 | ~~Command words are read case-insensitively~~ (warned about; option values left) | `.th`, config, `.th2` | Mapiah accepts what Therion rejects | Yes |
| 5 | ~~Map items keep their trailing comment~~ (fixed) | `.th` | Mapiah reads differently | No |
| 6 | ~~Lines inside blocks aren't joined at a trailing `\`~~ (fixed) | `.th` | Mapiah reads differently | No |
| 7 | ~~Absolute `input` paths in included files~~ (fixed, as Therion) | `.th`, config | Mapiah accepts what Therion breaks | Yes |
| 8 | ~~The `.th2` warning badge refreshes only on some edits~~ (fixed) | `.th2` | Limitation of `274284bf` | No |
| 9 | Rebuilt lines: settings, and code-built `source` blocks | config | Limitation of issue 7 of the earlier list | No |
| 10 | Therion's signed `char` in `read_line()` | Therion | Upstream bug | — |
| 11 | ~~`flutter pub upgrade --major-versions`~~ (done) | Dependencies | Maintenance | No |
| 12 | ~~Check whether the Flatpak release's dependencies need updating~~ (checked) | Flatpak release | Maintenance | No |
| 13 | ~~`.th2` files with warnings should open in text mode~~ (done, as a setting) | `.th2` | Change of behaviour | No |
| 14 | ~~Therion's search path for included files~~ (done, without `therion.ini`) | `.th`, config | Mapiah stricter | No |
| 15 | ~~The configuration file argument in the Flatpak~~ (checked, fixed) | Therion run | To check | No |
| 16 | ~~Setting for the mouse button that pans the drawing~~ (done) | `.th2` | Change of behaviour | No |
| 17 | ~~The `.th` text editor doesn't colour `.5` or `5.` as numbers~~ (fixed) | `.th` | Limitation of the highlighter | No |

Suggested order: 1 and 5, which are plain fixes; then 3, 4 and 7, after their decisions, since they hide errors Therion reports; the rest when convenient.

## Before the next release

Classified on 2026-12-04, with 1.0.4 not yet released. Entries 1 to 10 describe behaviour Mapiah already had in 1.0.3, except 8, which is about a feature new in 1.0.4.

**Must be fixed before the next release:**

* ~~**8. The `.th2` warning badge refreshes only on some edits.**~~ Fixed. The badge is new in 1.0.4 (`274284bf`), so this would ship a new feature that shows a warning an edit just removed, or misses one it added. Fix it, or leave the badge out of the release.
* ~~**12. The Flatpak release's dependencies.**~~ Checked on 2026-12-04: nothing needs updating. Checking them is a release step: the Flatpak is built by a GitHub Action from a manifest that pins its versions, so it isn't updated by anything else.

**Can wait:**

* **2.** Mapiah and Therion both reject the line; only how they report it differs.
* **3, 4 and 7.** They hide errors Therion reports, but Therion still reports them when it compiles the project, and Mapiah has always behaved this way. Each needs a decision first. Do them early in the next cycle, in the order the summary suggests.
* **5 and 6.** Map blocks with trailing comments or continued lines are rare. 5 is a plain, small fix that can go into the release if there is time, and 6 goes well with it.
* **9.** No code path rebuilds these lines today.
* **10.** Upstream Therion bug; Mapiah already warns about it.
* **11.** Major version upgrades can bring breaking changes. Do them at the start of a cycle, not just before a release, so there is time to find regressions.

## 1. A control character at the start of a `.th2` line fails to parse

**Status:** Fixed: the TH2 grammar's entry rules skip `mpWhitespaceChars` before the line's first word, and `TH2FileParser._commandName()` skips the same characters.

**Where:** `TH2Grammar` (`lib/src/mp_file_read_write/th2_grammar.dart`): the `.trim()` of `commandTemplate()` and of the other entry rules, and `TH2FileParser._commandName()` (`th2_file_parser.dart`), which finds the command with `^\s*(\S+)`.

**Problem:** Therion's `thsplit_word` skips every character up to the space before the command word, so a line starting with, say, `\x01` is read like any other. Mapiah's grammar trims with PetitParser's whitespace, which covers the form feed and the Unicode spaces but not most control characters, so such a line fails and the file is broken. Leading control characters other than the form feed are rare, but Mapiah rejects a file Therion reads.

**Constraint:** don't strip the leading whitespace of the line before parsing it. Therion's `read_line` keeps it, and the lines inside `comment ... endcomment` blocks need it: their text is kept as it is. The change belongs in the grammar's trims, or in a skip of Therion whitespace before each entry rule.

**Example:** `\x01  point 1 1 station` inside a scrap.

**Fix idea:** Before the entry rules (`th2Structure`, `scrapStructure`, `lineStructure`, `areaStructure` and the first-line rule), skip `anyOf(mpWhitespaceChars).star()`; leave `multiLineCommentLine()` as it is. Make `_commandName()` skip the same characters (`GrammarUtils.whitespaceRegExpClass`).

**Tests:** In `t3995_th2_line_splitting_like_therion_test.dart`, `whitespace` group: `\u0001  point 1 1 station` and `\u001F  point 2 2 station` give two points. This test was written and dropped from `e906f473`. Also check that a comment block line starting with a control character keeps it.

## 2. A non-ASCII space between `.th2` point coordinates breaks the file

**Status:** Decided on 2026-12-04: left as is. Mapiah and Therion both reject the line, and Mapiah's broken-file page and text mode show it.

**Where:** `TH2Grammar.pointData()`, which splits the coordinates with `anyOf('$mpWhitespaceChars$mpDoubleQuote')`, and the other number lists built the same way.

**Problem:** `point 1<EM SPACE>2 station` makes the file broken in Mapiah. Therion reads `1<EM SPACE>2` as one word, which isn't a number, so it reports an error too. Both reject the line, but elsewhere Mapiah accepts a non-ASCII space between words and warns about it (`TH2FileWarningKind.nonAsciiSpace`, `26d49446`).

**Decision:** leave it (both reject it, and Mapiah's broken-file page shows the line), or accept the space between coordinates and warn, as for the other words.

**Tests:** If changed: a point with a non-breaking space between its coordinates parses, and `TH2FileWarningAux.warningsOf()` gives one `nonAsciiSpace` warning, in `t4003_th2_file_warning_aux_test.dart`.

## 3. Commands with the wrong number of arguments get no error

**Status:** Partly done, as warnings (decided on 2026-12-04); what is left is under **Left** below. Commands that name files: `THProjectParser` adds a `THProjectParseErrorKind.wrongArgumentCount` warning for an `input` or `import` line of a `.th` file, or an `input` or `source` line of a configuration file, kept as an unknown command (`THDataGeneral`, `THConfigSetting`), and for an `import` whose first word after the file name isn't an option. Counts from Therion: `input` exactly one (`thinput.cxx`), `source` none (a block) or one (`thconfig.cxx`), `import` one, then options (`thimport::get_cmd_nargs`). Tests in `t3850_th_project_parser_test.dart` and `t3851`. Missing arguments of `survey`, `map` and `scrap` (an id) and of `equate` and `join` (at least two) get a `THProjectParseErrorKind.missingArguments` warning since 2026-12-04, tests in `t3850` and `t3851`.

Extra arguments of `survey`, `map` and `scrap` (after the id) and of `surface` and `centreline` (any) get a `THProjectParseErrorKind.extraArguments` warning since 2026-12-04, checking only the words before the first option; tests in `t3850` and `t3851`. `join` accepts more items, so it isn't checked.

An `endsurvey` with more than an id gets the same warning; Mapiah keeps such a line as an unknown command, so the survey stays open (unchanged).

**Left:** words after an option's values (`survey s -title x extra`), and extra arguments of the other commands. Therion passes the words after a data command's positional arguments to each class's `set()`, which treats them differently: `join` takes more items (`thjoin::set`, `parse_item`), `endsurvey` takes an optional id, and the others read a word that isn't an option as an invalid one. Check each class before warning about them. Configuration file settings (`select`, `layout`, `export`, ...) are not checked either.

**Where:** `THGrammar` and `THConfigGrammar` (`th_grammar.dart`, `th_config_grammar.dart`), and `THFileParser.parseString` / `THConfigFileParser`, which keep a line no specific rule matches as a `THDataGeneral` (`.th`) or `THConfigSetting` (configuration) without any error.

**Problem:** Therion checks the number of arguments of each command and stops with an error: `input a b`, `input "a"b` (two arguments since issue 4) or `input` alone. Mapiah takes such a line for an unknown command and says nothing, so the file it was meant to include is missing from the project tree with no explanation. The same goes for other commands Mapiah reads (`source`, `import`, `survey`, `equate`, ...).

**Decision:** report it as an error, as Therion does, or as a warning. A warning keeps the project loading as today.

**Fix idea:** Have the rules for the commands Mapiah knows accept any number of arguments, check the count, and add a `THProjectParseErrorKind` (for example `wrongArgumentCount`, with the command and the expected count) instead of falling through to the generic line. Read the expected counts from Therion's command tables (`thinput.cxx` for `input`, the `th*` classes for the rest).

**Tests:** In `t3820_th_data_parser_test.dart` and `t3800_th_config_parser_test.dart`: `input a b` and `input` give the new diagnostic on their line; `input "a b"` doesn't. In `t3850_th_project_parser_test.dart`: the diagnostic reaches the project errors.

## 4. Command words are read case-insensitively

**Status:** Partly done, as a warning (decided on 2026-12-04). Therion matches every command word and option name case-sensitively (`thmatch_token`); only coordinate system names are matched without regard to case (`thcasematch_token` in `thcs.cxx`). `THCommandCaseAux` finds the `.th` and configuration lines whose command word is one Mapiah matches in any case but isn't in lowercase, and `THProjectParser` adds a `THProjectParseErrorKind.commandCase` warning for each. Lines inside `map`, `scrap`, `layout` and `comment` blocks aren't checked, other than the closing line. Tests in `t4007_th_command_case_aux_test.dart`, `t3850` and `t3851`.

`.th2` command words and option names, including line options written on their own lines inside a `line` block, get a `TH2FileWarningKind.nameCase` warning since 2026-12-04 (`TH2FileWarningAux`); tests in `t4003_th2_file_warning_aux_test.dart`. In text mode, the marker of a line option written on its own line goes on the first line its point owns (`TH2TextLineMap.firstOwnLineOf`), since the line map doesn't tell which of a point's lines is the option's.

The values of the multiple-choice options (`-align`, `-clip`, `smooth`, ...; 17 options) get a `TH2FileWarningKind.valueCase` warning since 2026-12-04; tests in `t4003`.

**Left:** other values Mapiah reads in any case but Therion only in lowercase (`-projection plan`, units, `-scrap` and `-walls` keywords not in the list, ...); option names in `.th` and configuration files.

**Bug found, fixed on 2026-12-04:** `TH2FileParser._injectMultipleChoiceCommandOption()` and `_injectMultipleChoiceWithPointChoiceCommandOption()` now lowercase the value before building the option; test in `t4008_th2_option_value_case_test.dart`. It was: `-align TOP` in a `.th2` file makes Mapiah fail to read the file: the grammar accepts the value in any case, but `THAlignCommandOption._setChoiceFromString` looks it up with `EnumByName.byName`, which throws on `TOP`. Other multiple-choice options may do the same. Fix it with a failing test first.

**Where:** `GrammarUtils.stringIgnoreCase()` and `GrammarUtils.commandRegExp()` (`caseSensitive: false`), used by the `.th` and configuration grammars and line scanners; `TH2Grammar.stringIgnoreCase()` and `optionName()` in `.th2` files.

**Problem:** Therion matches command words and option names with `thmatch_token`, which is case-sensitive: `INPUT cave.th`, `Centreline` or `-Text` are unknown, and Therion reports an error. Mapiah reads them as if they were lowercase.

**Decision:** match case-sensitively as Therion does, which makes Mapiah show such lines as unknown or broken, or keep reading them and warn. A warning keeps files Mapiah reads today working, and points at the line Therion will reject.

**Check first:** whether Therion has any case-insensitive tokens (for example in `thmatch_token` tables for values like `on`/`off`), so that the change covers only command words and option names.

**Tests:** For a warning: `INPUT cave.th` in a `.th` file gives a warning on its line (`t3850`), and `POINT 1 2 station` in a `.th2` file gives a `TH2FileWarning` (`t4003`). For case-sensitive matching: both are unknown commands.

## 5. Map items keep their trailing comment

**Status:** Fixed: `THFileParser.parseString` reads each item line with `GrammarUtils.rawArguments()` and `splitArguments()`, and takes the value of the first word, as Therion's `thmap::parse_item` does (an item line has one word, or three: the item, an offset and `above`/`below`/`none`). Test in `t3820_th_data_parser_test.dart`.

**Where:** `THFileParser.parseString` (`th_file_parser.dart`), in the `map ... endmap` block: each item is the whole line, trimmed (`items.add(itemTrimmed)`).

**Problem:** Therion reads each line of a map block as words, so `cave_plan # main plan` is the item `cave_plan` with a comment. Mapiah keeps `cave_plan # main plan` as the item, which no scrap or map has as its id.

**Example:**

```
map m1
  cave_plan # main plan
endmap
```

**Fix idea:** Read each item line with Therion's word splitting (`GrammarUtils.splitArguments()` after `GrammarUtils.rawArguments()`), taking the words before the comment; a line with only a comment adds no item. Check what Therion does with more than one word on an item line (`thmap.cxx`) before deciding how to keep them.

**Tests:** In `t3820_th_data_parser_test.dart`: the map above has the single item `cave_plan`; `# only a comment` inside a map adds none; a quoted item with spaces is one item.

## 6. Lines inside `.th` blocks aren't joined at a trailing `\`

**Status:** Fixed: the block loops of `THFileParser.parseString` read each line with `_readContinuedLine()`, joined at a trailing backslash, and keep the physical lines in the block's raw lines and original text. Test in `t3820_th_data_parser_test.dart`.

**Where:** `THFileParser.parseString` (`th_file_parser.dart`): the loops that collect the lines of `centreline`, `map`, `scrap` and `surface` blocks read physical lines. Top-level lines are joined with `GrammarUtils.isContinuedLine()` / `joinContinuedLine()` since issue 6 of the earlier list.

**Problem:** Therion's `read_line` joins every line ending in a backslash with the next, inside blocks too. In Mapiah a continued line inside a block is read as two lines. This matters most for `map` items (see 5) and for a block's closing line, like `end\` followed by `map`, which Mapiah doesn't see as `endmap`.

**Fix idea:** Join continued lines once, before the block loops, as the top-level scan does, keeping the original physical lines for the elements that keep their text.

**Tests:** In `t3820_th_data_parser_test.dart`: a map item split by a continuation is one item; `end\` + `map` closes the map block.

## 7. Absolute `input` paths in included files

**Status:** Fixed on 2026-12-04, following Therion (decided that day). `THProjectParser` records which files' names, as Therion knows them, have a directory part (`_namesWithDirectory`): the configuration file is given to Therion by name, a `source` file by its path as written, an included file by the including file's directory part followed by its path. An absolute `input` path of a file whose name has a directory part is resolved under that file's folder (`_resolveInputPath`). `source` lines aren't affected: Therion opens each source file as a root, by its path as written. Mapiah now runs Therion with the configuration file's name (`MPTherionRunner.therionFileArgument`), in the Flatpak too since item 15. Files reloaded on their own during an incremental re-parse are taken as named without a directory part. Tests in `t3850_th_project_parser_test.dart` and `t3600_mp_therion_runner_test.dart`.

**Where:** `THProjectParser` (`th_project_parser.dart`), where `input` and `source` paths are resolved; `MPDirectoryAux`.

**Problem:** Therion's `open_file` puts the including file's directory in front of every `input` path, absolute ones too. So in `/project/cave.th`, included by another file, `input /abs/x.th` opens `/project//abs/x.th`, that is `/project/abs/x.th`, not `/abs/x.th`. An absolute `input` works in Therion only in the file Therion starts from, whose directory part is empty. Mapiah resolves the path as absolute, so its project tree shows a file Therion won't open.

**Check first:** whether `source` lines of configuration files go through the same prefixing as `input`, and how it behaves on Windows (drive letters), in `thinput.cxx`.

**Decision:** follow Therion (resolve against the including file's directory) or keep the absolute path and warn that Therion will look elsewhere. A warning seems kinder: following Therion would make the tree show a missing file for a line the user wrote on purpose.

**Tests:** In `t3850_th_project_parser_test.dart`: a `.th` file included from another, with `input /abs/cave.th`, gives the chosen result; the same line in the root file is read as absolute, with no warning.

## 8. The `.th2` warning badge refreshes only on some edits

**Status:** Fixed: `TH2FileEditController.modelRevision` advances on every executed command (`MPCommand.execute`), undo and redo included, and the badge watches it with `structureRevision`.

**Where:** `THProjectTreeNodeWidget._buildTH2WarningBadge()` (`th_project_tree_node_widget.dart`), which recomputes `TH2FileWarningAux.warningsOf()` when the file's `structureRevision` changes or the file's dirty state does.

**Problem:** An option edit that doesn't change the structure, made while the file already has unsaved changes, doesn't refresh the badge until the next structural edit or save. So the badge can show a warning that an edit just removed, or miss one it added. Text mode isn't affected: it computes the warnings on entry and on each validation.

**Fix idea:** Refresh on a cheap signal that every model edit changes, such as a revision counter bumped by `TH2FileEditElementEditController` for each executed command, instead of the redraw triggers, which change on every drag frame. Or compute the warnings in a MobX `@computed` on the controller, tied to such a counter.

**Tests:** In `t3943_th2_element_tree_widget_test.dart`: after an option edit removes the only warning, with the file already dirty, the badge is gone.

## 9. Rebuilt lines: settings, and code-built `source` blocks

**Where:** `THConfigFileWriter._serializeElement` (`th_config_file_writer.dart`).

**Problem:** Since issue 7 of the earlier list, `source`, `input` and `import` lines keep their indentation and trailing comment when the writers build them anew. Settings don't keep either, and a multi-line `source` block rebuilt from its lines writes a bare `source` and `endsource`. No path rebuilds these today: settings are never rebuilt, and a block is rebuilt only when it was built in code. This entry matters only if a feature starts rebuilding them.

**Fix idea:** When that happens, keep the trailing comment and indentation on the elements involved, as `THConfigSource` does, and have the writer use them.

**Tests:** In `t3810_th_config_file_writer_test.dart`: a modified setting parsed with a trailing comment keeps it.

## 10. Not Mapiah: Therion's signed `char` in `read_line()`

`thinput::read_line()` (`thinput.cxx`) strips trailing characters with `while ((lnlen > 0) && (*idxptr < 33))`, where `idxptr` is a plain `char *`. Where `char` is signed (x86-64 Linux, Windows, macOS), every byte from 0x80 up is negative and gets stripped, which drops a trailing UTF-8 character, like the `á` of `input caverná`. Where it is unsigned (ARM Linux), nothing is stripped. `thsplit_word()` and `thsplit_args()` cast to `unsigned char` and don't have the problem. Mapiah warns about a path ending its line in a non-ASCII character since `0453b348`.

The loop further down in `read_line()` that skips leading whitespace before checking for a `#` comment has the same issue, but only runs when `cmd_sensitivity` is off; its effect is inferred from the code and not tried. Confirm it before reporting.

**To do:** report it upstream, with the fix: compare as `unsigned char` in both loops. The report is ready to paste in [Therion bug report: signed `char` in `thinput::read_line()`](2026-12-04-therion-signed-char-bug-report.md).

## 11. `flutter pub upgrade --major-versions`

**Status:** Done on 2026-12-04.

**Where:** `pubspec.yaml` and `pubspec.lock`.

**Problem:** Several dependencies have newer versions than `pubspec.yaml` allows. On 2026-12-04, `flutter pub outdated` showed `xml` held at 7.0.1 (7.2.0 available), and among the dev dependencies `build_runner` 2.16.2 (2.17.1), `mobx_codegen` 2.7.8 (2.8.0) and `cross_file` 0.3.5+5 (0.4.0). Others only need a plain `flutter pub upgrade`: `material_ui`, `petitparser`, `screen_retriever` and `window_manager`.

**To do:** run `flutter pub upgrade --major-versions` in a task worktree, read each package's changelog for breaking changes, regenerate the MobX code if `mobx_codegen` or `build_runner` changed, and run `flutter analyze` and `flutter test`. The macOS and Windows builds check their platforms.

## 12. Check whether the Flatpak release's dependencies need updating

**Where:** the Flatpak manifest (`packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml`) and the GitHub Action that builds it (`.github/workflows/linux.yml`).

**Status:** Checked on 2026-12-04; nothing needs updating for the next release.

- **Flutter** `3.50.1` (the manifest's `tag:` and `flutter-version` in the AppImage job): the latest stable release.
- **Runtime** `org.freedesktop.Platform` / `Sdk` `25.08`: still supported (until about August 2027). `26.08` is out, but moving to it also needs:
  - a newer LLVM extension: `llvm20` isn't built for `26.08`, which has `llvm22` and `llvm23`;
  - the `freedesktop-26.08` tag of the CI container, `ghcr.io/flathub-infra/flatpak-github-actions`, in the Flatpak job of `linux.yml`. It has been available since the job moved from Flatter (whose container had no `26.08`) to the official `flatpak-builder` action.

**To do later:** move to `26.08` and `llvm22` or newer early in a cycle. Recheck before each release.

## 13. `.th2` files with warnings should open in text mode

**Status:** Done on 2026-12-04, as a setting. Checking showed that broken files don't open in text mode either: they open on the broken-file page, with an _Edit as text_ button. The user decided on a new setting, `TH2Edit_OpenFilesWithWarningsInTextMode` (_Open files with warnings in text mode_), disabled by default. When it's on, the tab enters text mode once per load if the file has warnings (`TH2FileEditController.enterTextModeIfOpenedWithWarnings`, called by `TH2FileEditBodyWidget` once the load completes); the drawing stays reachable by leaving text mode. Tests in `t4009_th2_open_with_warnings_in_text_mode_test.dart`.

## 14. Therion's search path for included files

**Status:** Done on 2026-12-05, without `therion.ini` (decided that day: `source-path` isn't read). `THProjectSearchPath.defaultFolders()` gives Therion's default folders (on Windows, the installation folder from the registry, `MPWindowsTherionRunner.probeForTherionInstallDirectory()`). Before building a root configuration file's children, `THProjectParser._collectConfigSearchFolders()` walks it and the configuration files it includes, in line order, and adds the folder of each one whose name has a directory part and that has a single-line `source` line. A data file's `input` (`_resolveInputPath(useSearchPath: true)`) and a `source` line look in those folders when the file isn't where they name it; a `source` line now names its file from the root configuration file's folder, as Therion does, instead of the folder of the configuration file holding it. A file found in a folder has a directory part in its name (item 7). The load result gives the folders (`THProjectLoadResult.searchFolders`), and `THProjectController` passes them to incremental splices; an edit of a non-root configuration file now takes a full re-parse, since its `source` lines change the folders. Tests in `t4011_th_project_search_path_test.dart` and `t3872_th_project_controller_incremental_reparse_test.dart`.

In the Flatpak, `/usr/share/therion` and `/usr/local/share/therion` are the sandbox's, not the host's where Therion runs; not handled.

**Documented on 2026-12-04; not to be done for now** (decided that day; changed on 2026-12-05). Checked against Therion's `master` at `1d7093be`. Mapiah resolves an included path only next to the including file, so it can show as missing a file Therion finds through its search path.

**How Therion finds a file.** `thinput::open_file` (`thinput.cxx`) first tries the path next to the including file (the directory part of its name, as Therion knows it, see item 7), as written and then with each suffix (`.th`, `.th2` for data files). If that fails, it tries each folder of the search path in order, again as written and with each suffix. For a root file (a `source` file) there is no including file, so the path is tried as written, relative to the working directory, before the search path.

**What the search path holds** (`thconfig.cxx`, `thconfig::thconfig` and `thconfig::load`):

* By default: `$HOME/.therion`, then the system folders: `/usr/share/therion` and `/usr/local/share/therion` on Linux and macOS; on Windows, `%HOME%` (or `%HOMEDRIVE%%HOMEPATH%`) `\.therion`, then the installation folder. Without `HOME`, only the system folders.
* Each single-line `source <file>` of a configuration file appends that configuration file's folder, as Therion knows it (`cfg_file.get_cif_path()`). For the root configuration file, given by name from its own folder, that is empty, and empty entries are dropped (`thsplit_paths`); for a configuration file named by an `input` with a folder, it is that folder.
* `source-path` in `therion.ini` (`thinit.cxx`, `TTIC_PATH_SOURCE`) and the `-p` command-line option (`thcmdline.cxx`) replace the whole default list. Mapiah won't follow `-p`, a Therion run option.
* Entries are separated by `:` (`;` on Windows).

**Where it applies.** `therion-main.cxx` reads every source file only after the whole configuration is loaded (`thdbreader.read(..., thcfg.get_search_path(), ...)`), so all the folders appended by `source` lines apply to every source file and to every `input` inside them, at any depth (`sp_scan_on` in `thdatareader.cxx`). The configuration file's own `input` lines don't use the search path (`cfg_file.sp_scan_off()`).

**If it's done later:** resolve a `.th` or `.th2` include that is missing next to the including file against the same folders, in the same order; read `source-path` from `therion.ini` (found through Therion's initialization path) to replace the default list; and leave the configuration file's own `input` lines as they are.

## 15. The configuration file argument in the Flatpak

**Status:** Checked and fixed on 2026-12-05. From inside the release Flatpak (`org.mapiah.mapiah` from `flatpak.mapiah.org`, the 1.0.4 build), `flatpak-spawn --host --directory=<folder>` runs the host command in that folder, where a relative file name opens, and a folder that doesn't exist makes the call fail with an error instead of running elsewhere. The runner already passes the configuration file's folder as `--directory`, so `MPTherionRunner.therionFileArgument` now gives the name alone in the Flatpak too. Run through that Flatpak's `flatpak-spawn` (the Therion installed on the host, called as `therion`, Mapiah's default), a configuration file with an absolute `input` compiled with the name alone and failed with the whole path (`can't open file for input`, as item 7 describes). Test in `t3600_mp_therion_runner_test.dart`. Not tried with a project opened through the document portal (`/run/user/<uid>/doc/...`, which is also mounted on the host), since the Flatpak has `--filesystem=home`.

**Was: to check.** Since item 7, Mapiah runs Therion with the configuration file's name, from its folder, so that Therion reads the configuration file's absolute `input` paths as written. The Flatpak runner still passes the whole path (`MPTherionRunner.therionFileArgument`): the host's working directory goes through `flatpak-spawn --directory` with the portal path, and whether the name alone works there wasn't checked.

## 16. Setting for the mouse button that pans the drawing

**Status:** Done on 2026-12-05. New enum setting `TH2Edit_PanMouseButton` (_Mouse button that pans the drawing_, `MPPanMouseButton`: `right`, the default, or `middle`). `MPTH2FileEditStateMoveCanvasMixin` pans on a right-button drag only when it is `right`, and on a middle-button drag only when it is `middle`; clicks are unchanged, so a right click still opens the options window. Tests in `t4012_th2_pan_mouse_button_setting_test.dart`.

**Decided on 2026-12-04, to do later.** Before, both the right and the middle mouse buttons pan the drawing (`MPListenerWidget`, `kSecondaryButton` and `kTertiaryButton`). Add a TH2 edit setting choosing which one pans, the right button by default; the other button then doesn't pan.

## 17. The `.th` text editor doesn't colour `.5` or `5.` as numbers

**Status:** Fixed on 2026-12-05. `_thTextEditorNumberRegExp` now uses `GrammarUtils.numberRegExpSource`, and the highlighter takes a number only as a whole word: it starts the line or follows whitespace or a `[`, and is followed by whitespace, a `]`, a `#` or the end of the line. A word that starts like a number but isn't one (`2024.01.02`, `5m`, `1.2.3`) is one plain token, and inside a word (`x-1`) nothing is a number. Station references are still matched first, so `1.5@cave` stays whole. Tests in `t3900_th_text_editor_syntax_highlighter_test.dart`.

**Found on 2026-12-05, while making Mapiah read numbers in every form Therion's strtod reads). Mapiah now reads `.5`, `5.`, `1e3` and `1.5E-2` in `.th` and `.th2` files, through `GrammarUtils.number()` and `GrammarUtils.numberRegExpSource`, and the TH2 text editor colours them as numbers. The `.th` text editor's syntax highlighter (`_thTextEditorNumberRegExp` in `th_text_editor_syntax_highlighter.dart`) still knows only `-?\d+(\.\d+)?([eE][+-]?\d+)?`: it colours `1e3`, but not `.5`, `5.` or a leading `+`.

**Why it wasn't just switched to the shared pattern.** That highlighter scans characters, not words: it colours the number at the start of the remaining text, wherever that is. Taking `\.\d+` and `\d+\.` as numbers there would also colour pieces of other words, as `.01` and `.02` in a date like `2024.01.02` or the `.5` in a station name like `1.5`. Doing it means matching numbers only as whole words (preceded by the start of the line or whitespace, and followed by whitespace, a comment or the end of the line), as the TH2 lexer does, with tests for dates, station names and `station@survey` references in `t3900_th_text_editor_syntax_highlighter_test.dart`.
