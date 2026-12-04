<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion File Parsing: Open Issues

**Date:** 2026-12-03
**Status:** Done. Every issue below is fixed, or warned about, with tests; each entry's **Status** or **Progress** says how. What is left is listed in [Therion File Parsing: Remaining Issues](2026-12-03-therion-file-parsing-remaining-issues.md). The entries describe the issues as read from the code at `ba25f5e7`, before the fixes.

**Context:** These issues came up while fixing the trailing-spaces problem of issue [#49](https://github.com/rsevero/mapiah/issues/49) and the follow-up work on `main`:

- `b82760b3`: trailing spaces after `input` and similar commands.
- `f5ea9f39`: control characters count as whitespace.
- `1491ff49`: the contents of multi-line `source` blocks appear in the project tree.
- `ba25f5e7`: Save As rewrites only the path, and continued lines are kept.

Therion's behaviour cited below is from its source at `~/devel/therion-rsevero` (`3158dbaf`), in `src/therion-core/thinput.cxx` and `thparse.cxx`.

Suggested order: 1 first, since `1491ff49` made it more visible; then 3, if projects are shared between platforms; the rest when convenient.

## Needs checking before fixing

All entries come from reading the code, and none has a failing test yet. Write the test first in every case. For these, it is also open whether the issue exists, or matters, as described:

- **3 (backslashes on Windows):** whether Therion on Windows accepts `\` in paths, and whether `/` works on every platform. This decides whether there is anything to fix.
- **5 (`#` in quoted options):** which features actually read the options it cuts short. The project tree uses only ids, so check whether anything shown to the user depends on `_parseExportOptions` or `THConfigExport.rawOptions` before deciding how urgent it is.
- **6 (line scanner whitespace):** whether a real file can make the line scanners and the grammars disagree in a way the user notices, beyond the edge cases described.
- **7 (rebuilt lines lose comments):** whether any path still rebuilds a line in practice, now that Save As keeps the original line.
- **8 (warning on trailing non-ASCII whitespace):** a decision, not a check: whether the warning is wanted at all.
- **Therion's signed `char`:** the effect of the second loop (leading whitespace before a `#` comment) is inferred from the code and not tried. It only runs when `cmd_sensitivity` is off. Confirm it before reporting upstream.

Items 1, 2 and 4 are clear from the code. They need only a reproducing test.

## 1. Save As doesn't update paths inside multi-line `source` blocks

**Status:** Fixed. `THDirectiveRewriteAux` now parses the block's lines as `.th` data, rewrites them as a data file's directives and puts each rewritten line back in `inlineCommands` and the block's original line. Tests in `t3933_th_directive_rewrite_aux_test.dart`.

**Where:** `THDirectiveRewriteAux` (`lib/src/mp_file_read_write/th_directive_rewrite_aux.dart`). Its class comment documents this limitation, and every rewrite skips `THConfigSource` elements with `isMultiLine`.

**Problem:** Since `1491ff49`, the project tree reads a `source ... endsource` block's lines as `.th` data, so the `input` lines in it show up in the tree. When Save As moves the configuration file, or a file such a line points to, those paths aren't rewritten. Relative ones then point to the wrong place, and the tree shows them as missing files.

**Example:** `/project/thconfig` holds `source` / `  input cave.th` / `endsource`. After Save As to `/project/sub/thconfig`, the block still says `input cave.th`, which now resolves to `/project/sub/cave.th`.

**Fix idea:** The block's lines are kept raw in `THConfigSource.inlineCommands`. For each line, parse it with the `.th` statement parser (as `THProjectParser._buildInlineSourceChildren` does for the whole block). When it is an `input`, or an `import` inside the block, replace its path with `THDirectiveLineAux.replaceFirstArgument()`. Then set the block's `originalLine` from the updated lines, keeping the `source` and `endsource` lines as they were. Inputs nested in a `survey` inside the block need the same treatment.

**Tests:** `t3933_th_directive_rewrite_aux_test.dart`: own-outgoing and incoming rewrites of `input` lines in a block, including one nested in a survey and one with a trailing comment, and the serialized output.

## 2. Parse errors inside multi-line `source` blocks are dropped

**Status:** Fixed. `_buildInlineSourceChildren` attaches the block's parse errors to the configuration file's node. Test in `t3850_th_project_parser_test.dart`.

**Where:** `THProjectParser._buildInlineSourceChildren` (`lib/src/mp_file_read_write/th_project_parser.dart`).

**Problem:** The block's lines are parsed with `THFileParser.parseString`, but the resulting `THDataFile.parseErrors` are ignored. An error in a block gets no marker in the tree or the text editor. A configuration file's own parse never looks inside the block either.

**Fix idea:** Attach the block's parse errors to the configuration file's node, the way `_attachParseErrors` does for a file. The line numbers already match the configuration file, because the parsed content is padded with empty lines up to the block.

**Tests:** `t3850_th_project_parser_test.dart`: a block with a malformed line reports an error on the configuration file's node, at that line.

## 3. Rewritten absolute paths use backslashes on Windows

**Status:** Fixed. Checked in Therion: `thinput::open_file` opens a config `source` path as given, so `\` opens on Windows, but `thsplit_fpath` takes an included file's directory only up to its last `/`, so the relative `input` paths inside a file named with `\` resolve against the wrong folder. `/` works on every platform. `THDirectiveRewriteAux` now writes absolute paths, and paths to another drive, through the new `MPDirectoryAux.forwardSlashPath()`. Tests in `t0816_mp_directory_aux_test.dart` and `t3933_th_directive_rewrite_aux_test.dart`.

**Found while checking:** `open_file` prefixes every `input` path with the including file's directory, absolute or not, so an absolute `input` in a file opened with a directory part doesn't work in Therion: `/project//abs/cave.th` is `/project/abs/cave.th`. Mapiah resolves it as absolute. Not changed here.

**Where:** `THDirectiveRewriteAux._rebasedRawPath`, which returns `THProjectPathResolver.canonicalize(newTargetCanonicalPath)` for an absolute path.

**Problem:** On Windows the canonical form uses `\`, so Save As writes an absolute path like `C:\caves\cave.th` into the file. Not checked yet: whether Therion on Windows accepts that, and whether it matters for projects opened on several platforms. A path written with `/` in the original becomes `\` after a rewrite.

**Fix idea:** Check Therion's path handling first (`thinput::open_file` and its callers). If `/` works everywhere, write absolute paths with `/` (for example `p.posix` separators after canonicalizing), or keep the separator style the original path used.

**Tests:** A rewrite test that runs on Windows (see "Test-Specific Rules" in `coding-guidelines.md`) checking the separator written.

## 4. A `"` inside a word ends Mapiah's unquoted word, unlike Therion

**Status:** Fixed. Checking `thsplit_args` turned up more differences in how a word is split, fixed along with it in `GrammarUtils` and `THDirectiveLineAux`: `""` in a quoted word wasn't read as `"`, a quoted word left open wasn't read to the end of the line, brackets didn't nest, a word couldn't follow a closing quote or bracket without whitespace, and an unquoted word could start with `#`. Tests in `t3800`, `t3820` and `t3831`.

**Left as they are:** Therion keeps the `""` of a quoted word left open as read, and Mapiah does the same. For a bracket left open, `thsplit_args` adds an empty argument after the text, so the command never has the single argument `input` needs; Mapiah doesn't read such a word either. A command with the wrong number of arguments, like `input a b` or `input "a"b`, is an error in Therion, but Mapiah takes it for an unknown command with no error. The `.th2` grammar has its own word parsers and wasn't changed.

**Where:** `GrammarUtils.unquotedString()` (`lib/src/mp_file_read_write/grammar_utils.dart`), used by the `.th` and configuration grammars: `noneOf('$mpWhitespaceChars$mpDoubleQuote')`.

**Problem:** Therion (`thsplit_args`) opens a quoted string only at the start of a word. A `"` inside a word is part of it. Mapiah ends the word there, so `input a"b.th` gives the path `a` and leaves `"b.th` over. The `.th2` grammar already follows Therion (its `unquotedString()` takes `"` after the first character). `THDirectiveLineAux.argument()` quotes paths that hold a `"`, so Mapiah's own writes are safe meanwhile.

**Fix idea:** Make `GrammarUtils.unquotedString()` match the `.th2` grammar: a first character that is neither whitespace nor `"`, then any non-whitespace characters. Then `THDirectiveLineAux.argument()` no longer needs to quote paths for an inner `"`, and its `_argumentEnd` should stop treating `"` as the end of an unquoted word.

**Tests:** `t3820_th_data_parser_test.dart` and `t3800_th_config_parser_test.dart`: `input a"b.th` gives the path `a"b.th`.

## 5. `#` inside quoted options cuts them short

**Status:** Fixed. Checked first: nothing shown to the user reads the options today. The export's output, layout and projection and the select options are stored but only written back when a line is rebuilt, `import` options are used only when its line is rebuilt, and survey, map and scrap options are dropped by `THFileParser`. The new `GrammarUtils.rawArguments()`, used by both grammars, follows `thsplit_args`, and `GrammarUtils.splitArguments()` replaces the whitespace `split` of options. `_parseExportOptions` follows Therion's option tables (`thexport.h`, `thexpmap.h`): case-sensitive, `-layout` and `-proj`/`-projection` only for `map` and `atlas`, the last occurrence winning; it accepted `-l`, which isn't a Therion option. Tests in `t3800` and `t3820`.

**Where:** `THGrammar.rawArguments()` and `THConfigGrammar.rawArguments()`: `any().starLazy((thWhitespaceOptional() & char('#')) | ...)`.

**Problem:** The arguments end at whitespace followed by `#` even inside a quoted string. `survey s -title "Cave #2"` gets the raw options `-title "Cave`. Nothing is lost when saving, because unchanged elements are written from their original line, and the project tree only uses ids. It matters to anything that reads the options: `THConfigFileParser._parseExportOptions` extracts `-output`, `-layout` and `-projection` from an export's options, and `THConfigExport.rawOptions` comes from them.

**Fix idea:** Make `rawArguments()` aware of quoted and bracketed strings, as Therion's `thsplit_args` is: a `#` starts a comment only at the start of a word outside quotes and brackets.

**Tests:** `survey s -title "Cave #2" # comment` keeps `-title "Cave #2"` as its options, and `export map -o "a #1.pdf"` gives the output `a #1.pdf`.

## 6. Line scanners use different whitespace from the grammars

**Status:** Fixed. Checked in Therion's `thinput::read_line` and `thsplit_word`, which also showed that Therion joins a continued line with nothing in between, where Mapiah put a space, and that a block keyword has to be the whole command word, where Mapiah's `\b` accepted `centreline-x`. Both line scanners now use `GrammarUtils.trimTherion()`, `isContinuedLine()`, `joinContinuedLine()` and `commandRegExp()`, built on the Therion whitespace characters. `THDirectiveLineAux.replaceFirstArgument()` returns null for a path a continuation splits. Tests in `t3800`, `t3820` and `t3831`.

**Left as they are:** Therion matches command words case-sensitively (`thmatch_token`), so `INPUT` or `Centreline` is an unknown command there, but Mapiah's scanners and grammars ignore case. A map's items are its trimmed lines, comment included, where Therion reads each line's words. The lines inside a block aren't joined at a trailing backslash.

**Where:** `THFileParser.parseString` and `THConfigFileParser.parseString`: `currentLine.trim()`, `trimRight()` for continuations, and the block-detection regexes using `\s` (`^\s*cent(?:re|er)line\b`, `^\s*source\s*(#.*)?$`, `^\s*map\s+([^\s#]+)` and others). Also the `split(RegExp(r'\s+'))` of options.

**Problem:** Since `f5ea9f39` the grammars treat U+0000–U+0020 (except the line feed) as whitespace, as Therion does. Dart's `trim()` and `\s` also cover NBSP and other Unicode spaces, but not most control characters. So a line holding only a control character isn't seen as empty by the scanner, and an NBSP before a keyword is ignored by block detection but not by the grammar. These are edge cases, but the two layers can disagree about the same line.

**Fix idea:** Add a helper (for example in `GrammarUtils`) that trims and splits on the same characters as `mpWhitespaceChars`, and use it, plus regexes built from that character set, in both line scanners.

**Tests:** A form feed before `centreline` still starts a block. An NBSP before `centreline` doesn't, matching the grammar.

## 7. Lines rebuilt by the writers lose their trailing comment

**Status:** Fixed. Checked first: only `THDirectiveRewriteAux` makes the writers rebuild a line, when `THDirectiveLineAux.replaceFirstArgument()` can't find the path in it, which since issue 6 happens when a continuation splits the keyword or the path. `THConfigSource`, `THConfigInput`, `THDataInput` and `THImport` now keep their trailing comment, with the whitespace before it, and their indentation, from the shared `GrammarUtils.trailingComment()`; the writers use them when rebuilding a line, and `THDirectiveRewriteAux` carries them over. Tests in `t3810`, `t3830` and `t3933`.

**Left as they are:** settings and other elements aren't rebuilt by any path, so they keep neither. A multi-line `source` block rebuilt from its lines, which happens only for a block built in code, writes a bare `source` and `endsource`.

**Where:** `THConfigFileWriter._serializeElement` and `THFileWriter._serializeElement`.

**Problem:** When an element has no original line or is marked modified, its line is built from its fields, and no element keeps its trailing comment. Since `ba25f5e7`, Save As builds a line this way only when it can't find the path in the original line, so this should be rare. The same applies to indentation in configuration files. `forceReformat` is never set to `true` in `lib/`, so it doesn't trigger this today.

**Fix idea:** Keep the trailing comment on the elements that can be rebuilt (`source`, `input`, `import`, settings), and have the writers append it when they rebuild a line.

**Tests:** The writer tests (`t3810`, `t3830`): a modified element parsed with a trailing comment keeps it.

## 8. Optional: warn about a path ending in non-ASCII whitespace

**Status:** Done. The warning was wanted. As Therion drops any non-ASCII character ending a line, not only whitespace, `THProjectParser` warns on the include site of a `source`, `input` or `import` path that ends its line in any non-ASCII character, as in `input caverná`, suggesting quotes or a comment after it. Test in `t3850_th_project_parser_test.dart`.

**Where:** `THProjectParser`, where `input` and `source` paths are resolved.

**Problem:** At the end of a line, Therion's `thinput::read_line()` compares bytes as signed `char`. Where `char` is signed (x86-64 Linux, Windows, macOS), a trailing NBSP (`C2 A0`) is stripped, as is any trailing non-ASCII character, such as the `á` of `endsurvey caverná`. On ARM Linux, where `char` is unsigned, the NBSP stays part of the path. Mapiah keeps it everywhere, which matches Therion except in that signed-`char` case. The difference comes from a Therion bug (see the next section), so Mapiah shouldn't copy it.

**Fix idea:** Add a warning on the include site when a path ends in a non-ASCII whitespace character, saying Therion's result depends on the platform.

## 9. `.th2` parsing doesn't follow Therion's word and line rules everywhere

**Where:** `TH2Grammar` (`lib/src/mp_file_read_write/th2_grammar.dart`) and `TH2FileParser` (`lib/src/mp_file_read_write/th2_file_parser.dart`).

**Problem:** Therion reads `.th2` files with the same code as `.th` files (`thdatareader` sets the suffixes `.th:.th2`), so `thinput::read_line`, `thsplit_word` and `thsplit_args` apply to them too. Issues 4, 5 and 6 fixed Mapiah's `.th` and configuration parsing to follow them, but the `.th2` grammar and parser are separate code and weren't changed. Already like Therion: a `"` inside a word is part of it, a quoted word left open runs to the end of the line, and brackets nest, an unclosed one running to the end of the line. Not checked yet:

- A word right after a closing quote or bracket without whitespace, like `"a"-x`.
- A `#` inside option words, like `-text "a # b"` or `-text a#b`, which matters more here, since point and line options carry text.
- How a line continued with a trailing `\` is joined (`th2_file_parser.dart`, around line 3597): Therion drops the backslash and puts nothing in between.
- Therion whitespace (every character up to the space, and nothing else) in the line handling, trims and block detection.

**Needs a decision:** in a quoted word, the `.th2` grammar keeps each `""` as two quotes on purpose (its `quotedString()` comment: the user sees `""`), where Therion reads one `"`. Following Therion means separating the text shown and edited from the value read.

**Progress:**

- Fixed: lines are scanned with Therion's whitespace at their end. A trailing control character, like a DOS end-of-file character, no longer makes a line fail to parse, a line holding only such characters is empty, and a `\` before them continues the line, in the parser and the text editor's highlighting. Left as it is: a control character other than a form feed at the start of a line still fails, where Therion's `thsplit_word` skips it. Therion's `read_line` keeps a line's leading whitespace, which lines in `comment ... endcomment` blocks need, so the fix belongs in the grammar's trims.

- Fixed: an `-attr` value holding a double quote is written with it doubled when its element's line is written anew. Before, `-attr k "c""d"`, read right as `c"d`, was written as `"c"d"`.
- Not needed: the decision on `""` above. The parser already reads `""` in a quoted value as `"`, as Therion does, for `-text`, `-title`, `-attr`, `-copyright` and `-sketch`, and writes it back doubled. The grammar's `quotedString()` comment, which said otherwise, now says so.

- Warned about: lines Mapiah accepts but Therion reads differently, usually reporting an error, get a warning instead of being read Therion's way, so Mapiah can still open and repair them. A comment Therion reads elsewhere, as in `station#x` (none for Therion) or `-text #b` (one for Therion), is warned about in the project tree, on the `.th2` file's row, and in text mode. A non-ASCII space, like a non-breaking space, inside a word outside quotes and brackets, as in `point<NBSP>1 2 station`, which Therion reads as one word, is warned about too. Mapiah rejects one between a point's coordinates, which it splits only at ASCII whitespace, so that file is broken instead. A `"` in a station name or scrap reference, which Therion rejects, is warned about too, also after Mapiah writes the line anew.

**Fix idea:** As for issues 4 to 6: compare each rule with Therion's code, write the failing test first, and fix one rule per commit, reusing the `GrammarUtils` helpers where the `.th2` grammar can.

**Tests:** `.th2` parser tests for each rule above, and round trips through the `.th2` writer for the lines whose parsing changes.

## Not Mapiah: Therion's signed `char` in `read_line()`

`thinput::read_line()` (`thinput.cxx`) strips trailing characters with `while ((lnlen > 0) && (*idxptr < 33))`, where `idxptr` is a plain `char *`. On platforms where `char` is signed, every byte from 0x80 up counts as negative and is stripped, which drops a trailing UTF-8 character. `thsplit_word()` and `thsplit_args()` cast to `unsigned char` and don't have this problem. The loop further down in `read_line()` that skips leading whitespace before checking for a `#` comment has the same issue, so a line starting with a non-ASCII character could be misread there too. Fixing it means comparing as `unsigned char` in both loops. This could be reported upstream.
