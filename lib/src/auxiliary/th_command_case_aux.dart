// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// A command word of a `.th` or configuration file line not written in
/// lowercase: see [THCommandCaseAux.find].
class THCommandCaseFinding {
  /// The 1-based line the command starts on.
  final int lineNumber;

  /// The command word, as written.
  final String command;

  const THCommandCaseFinding({required this.lineNumber, required this.command});
}

/// Finds the command words of `.th` and configuration files Mapiah reads in
/// any case but Therion only in lowercase. Therion matches command words
/// with `thmatch_token`, which is case-sensitive, so `INPUT cave.th` is an
/// unknown command for it.
class THCommandCaseAux {
  /// The command words Mapiah's `.th` and configuration grammars and line
  /// scanners match without regard to case.
  static const Set<String> commands = <String>{
    'author',
    'centerline',
    'centreline',
    'copyright',
    'cs',
    'data',
    'date',
    'declination',
    'encoding',
    'endcenterline',
    'endcentreline',
    'endlayout',
    'endmap',
    'endscrap',
    'endsource',
    'endsurface',
    'endsurvey',
    'equate',
    'explo-date',
    'explo-team',
    'export',
    'extend',
    'fix',
    'flags',
    'grade',
    'import',
    'input',
    'join',
    'language',
    'layout',
    'log',
    'lookup',
    'map',
    'maps',
    'maps-offset',
    'require',
    'revise',
    'scrap',
    'scrap-sort',
    'select',
    'setup3d',
    'sketch-colors',
    'sketch-warp',
    'source',
    'station',
    'station-names',
    'surface',
    'survey',
    'system',
    'team',
    'text',
    'title',
    'units',
    'unselect',
  };

  /// Blocks whose lines aren't commands Mapiah reads, by the command that
  /// opens them and the one that closes them: only the closing line is
  /// checked. The lines of a `comment` block aren't checked at all.
  static const Map<String, String> _opaqueBlocks = <String, String>{
    'comment': 'endcomment',
    'layout': 'endlayout',
    'map': 'endmap',
    'scrap': 'endscrap',
  };

  /// The lines of [content] whose command word, the first word of the line
  /// once joined with its continuation lines, is one of [commands] but not
  /// written in lowercase. Lines inside `map`, `scrap` and `layout` blocks,
  /// other than the closing one, and inside `comment` blocks are skipped.
  static List<THCommandCaseFinding> find(String content) {
    final List<String> lines = content.split(RegExp(r'\r?\n'));
    final List<THCommandCaseFinding> findings = <THCommandCaseFinding>[];
    String? blockEnd;
    int lineIndex = 0;

    while (lineIndex < lines.length) {
      final int lineNumber = lineIndex + 1;
      String line = lines[lineIndex];

      while (GrammarUtils.isContinuedLine(line) &&
          ((lineIndex + 1) < lines.length)) {
        lineIndex++;
        line = GrammarUtils.joinContinuedLine(line, lines[lineIndex]);
      }
      lineIndex++;

      final String command = _commandWord(line);

      if (command.isEmpty || command.startsWith(mpCommentChar)) {
        continue;
      }

      final String lowercase = command.toLowerCase();

      if (blockEnd != null) {
        if (lowercase != blockEnd) {
          continue;
        }
        blockEnd = null;
      } else if (_opaqueBlocks.containsKey(lowercase) &&
          ((lowercase == 'comment') || _hasArguments(line))) {
        blockEnd = _opaqueBlocks[lowercase];
      }

      if ((command != lowercase) &&
          commands.contains(lowercase) &&
          (lowercase != 'comment')) {
        findings.add(
          THCommandCaseFinding(lineNumber: lineNumber, command: command),
        );
      }
    }

    return findings;
  }

  /// The first word of [line], up to Therion whitespace.
  static String _commandWord(String line) {
    final String trimmed = GrammarUtils.trimTherion(line);
    int end = 0;

    while ((end < trimmed.length) &&
        (trimmed.codeUnitAt(end) > mpMaxTherionWhitespaceCharCode)) {
      end++;
    }

    return trimmed.substring(0, end);
  }

  /// Whether [line] has a word after its command word, before a comment:
  /// `map` and `scrap` open a block only with their id.
  static bool _hasArguments(String line) {
    final String trimmed = GrammarUtils.trimTherion(line);
    final String rest = GrammarUtils.trimTherion(
      trimmed.substring(_commandWord(line).length),
    );

    return rest.isNotEmpty && !rest.startsWith(mpCommentChar);
  }
}
