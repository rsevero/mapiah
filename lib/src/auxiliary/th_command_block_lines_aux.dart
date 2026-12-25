// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Finds the lines inside the multi-line commands Mapiah's parsers don't
/// read as blocks, `revise` and `lookup`, whose lines name objects. Shared
/// by the finders of the rename commands. See
/// `docs/plans/2026-12-25-rename-scrap.md`, step 1.
class THCommandBlockLinesAux {
  const THCommandBlockLinesAux._();

  static const String reviseCommand = 'revise';

  static const String lookupCommand = 'lookup';

  static const String _endreviseCommand = 'endrevise';

  static const String _endlookupCommand = 'endlookup';

  static const String _endsurveyCommand = 'endsurvey';

  /// Separates a `lookup`'s type from its index: `scrap:mine`.
  static const String _lookupIndexSeparator = ':';

  /// The `lookup` types whose rows start with the name of an object.
  static const Set<String> _objectLookupTypes = <String>{
    'map',
    'scrap',
    'survey',
  };

  /// The first physical line (1-based) of each logical line inside the
  /// `revise` at [lineNumber]; empty for one without an `endrevise`, as
  /// Therion only reads one for objects with a block of their own, such as
  /// maps.
  static List<int> reviseBody(List<String> lines, int lineNumber) => _body(
    lines,
    lineNumber,
    endCommand: _endreviseCommand,
    stopCommands: const <String>{reviseCommand, _endsurveyCommand},
  );

  /// The first physical line (1-based) of each row of the `lookup` at
  /// [lineNumber]; empty when its rows don't name objects, as those of
  /// `lookup altitude`, or when its `endlookup` is missing.
  static List<int> objectLookupRows(List<String> lines, int lineNumber) {
    final List<String> words = _wordsAt(lines, lineNumber);

    if (words.length < 2) {
      return const <int>[];
    }

    final String type = GrammarUtils.argumentValue(words[1])
        .split(_lookupIndexSeparator)
        .first
        .toLowerCase();

    if (!_objectLookupTypes.contains(type)) {
      return const <int>[];
    }

    return _body(
      lines,
      lineNumber,
      endCommand: _endlookupCommand,
      stopCommands: const <String>{lookupCommand},
    );
  }

  /// The line after the logical line starting at [lineNumber].
  static int afterContinuations(List<String> lines, int lineNumber) {
    int index = lineNumber - 1;

    while ((index < lines.length) &&
        GrammarUtils.isContinuedLine(lines[index])) {
      index++;
    }

    return index + 2;
  }

  static List<int> _body(
    List<String> lines,
    int lineNumber, {
    required String endCommand,
    required Set<String> stopCommands,
  }) {
    final List<int> body = <int>[];
    int current = afterContinuations(lines, lineNumber);

    while (current <= lines.length) {
      final List<String> words = _wordsAt(lines, current);
      final String command = words.isEmpty ? '' : words.first.toLowerCase();

      if (command == endCommand) {
        return body;
      }
      if (stopCommands.contains(command)) {
        return const <int>[];
      }

      body.add(current);
      current = afterContinuations(lines, current);
    }

    return const <int>[];
  }

  static List<String> _wordsAt(List<String> lines, int lineNumber) =>
      GrammarUtils.lineWords(
        THStationReferencesAux.joinedLine(lines, lineNumber),
      );
}
