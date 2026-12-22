// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_text_edit_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_line_edit.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';

/// The `cs` and `fix` lines that fix a station in its centreline, added or
/// edited (`docs/plans/2026-12-16-fix-station-dialog.md`, decisions 4 and
/// 5): every `fix` written gets a `cs` line right before it.
class THFixAux {
  const THFixAux._();

  static const String _fixKeyword = 'fix';

  static const String _csKeyword = 'cs';

  static const String _localSystem = 'local';

  static const String _quote = '"';

  /// The words of a `fix` line before its standard deviations: the keyword,
  /// the station and the three coordinates.
  static const int _fixWordsWithCoordinates = 5;

  /// The first `fix` line of [station], a name as [centreline] names it
  /// (with its `station-names` prefix and suffix), or null.
  static THCentrelineFix? existingFix(
    THCentreline centreline,
    String station,
  ) =>
      THCentrelineAux.read(centreline).fixes
          .firstWhereOrNull((THCentrelineFix fix) => fix.station == station);

  /// What [centreline] says about fixing [station] (as it names it), on
  /// [content], its file's current text: its first `fix` line and values,
  /// how many it has, and the `cs` in effect for that line or where a new
  /// pair goes.
  static THFixStationInfo info({
    required THCentreline centreline,
    required String station,
    required String content,
  }) {
    final THCentrelineContent read = THCentrelineAux.read(centreline);
    final List<THCentrelineFix> fixes = read.fixes
        .where((THCentrelineFix fix) => fix.station == station)
        .toList();
    final THCentrelineFix? existing = fixes.firstOrNull;

    if (existing != null) {
      return THFixStationInfo(
        fixLineNumber: existing.lineNumber,
        fixCount: fixes.length,
        values: values(content, existing),
        cs: existing.cs,
      );
    }

    final int? beforeLine = _addPosition(centreline, read, content)?.beforeLine;
    final THCentrelineCs? csInEffect = (beforeLine == null)
        ? null
        : read.csLines.lastWhereOrNull(
            (THCentrelineCs csLine) => csLine.lineNumber < beforeLine,
          );

    return THFixStationInfo(
      fixLineNumber: null,
      fixCount: 0,
      values: null,
      cs: csInEffect?.system,
    );
  }

  /// The coordinates written on [fix]'s line in [content], or null when that
  /// line isn't a `fix` with three coordinates.
  static ({String x, String y, String z})? values(
    String content,
    THCentrelineFix fix,
  ) {
    final String? line = THProjectTextEditAux.lineAt(content, fix.lineNumber);
    final List<String> words = (line == null)
        ? const <String>[]
        : GrammarUtils.lineWords(line);

    if ((words.length < _fixWordsWithCoordinates) ||
        (words.first.toLowerCase() != _fixKeyword)) {
      return null;
    }

    return (x: words[2], y: words[3], z: words[4]);
  }

  /// The lines fixing [station] (as [centreline] names it) at [x], [y] and
  /// [z] in [system], on [content], the current text of [filePath]: a new
  /// `cs` and `fix` pair after the centreline's last `fix` (or before its
  /// first data line), or, for a station already fixed, its `fix` line
  /// edited in place with a `cs` line right before it. Null when [content]
  /// no longer has the lines [centreline] was read from, or when the
  /// `station-names` in effect where the line goes can't name [station].
  static THFixPlan? plan({
    required THCentreline centreline,
    required String station,
    required String x,
    required String y,
    required String z,
    required String system,
    required String content,
    required String filePath,
  }) {
    final THCentrelineContent read = THCentrelineAux.read(centreline);
    final THCentrelineFix? existing = read.fixes.firstWhereOrNull(
      (THCentrelineFix fix) => fix.station == station,
    );
    final String cs = system.trim();

    return (existing == null)
        ? _planAdd(
            centreline: centreline,
            read: read,
            station: station,
            coordinates: '$x $y $z',
            cs: cs,
            content: content,
            filePath: filePath,
          )
        : _planUpdate(
            centreline: centreline,
            read: read,
            existing: existing,
            coordinates: '$x $y $z',
            cs: cs,
            content: content,
            filePath: filePath,
          );
  }

  static THFixPlan? _planAdd({
    required THCentreline centreline,
    required THCentrelineContent read,
    required String station,
    required String coordinates,
    required String cs,
    required String content,
    required String filePath,
  }) {
    final ({int beforeLine, String indentation})? position = _addPosition(
      centreline,
      read,
      content,
    );

    if (position == null) {
      return null;
    }

    final String? name = _nameAt(read, position.beforeLine, station);

    if (name == null) {
      return null;
    }

    final String csLine = '${position.indentation}$_csKeyword $cs';
    final String fixLine =
        '${position.indentation}$_fixKeyword '
        '${THDirectiveLineAux.argument(name)} $coordinates';
    final String withFix = THProjectTextEditAux.insertLine(
      content: content,
      line: fixLine,
      beforeLine: position.beforeLine,
    );

    return THFixPlan(
      filePath: filePath,
      lines: <String>[csLine, fixLine],
      fixLineNumber:
          THProjectTextEditAux.insertedLineNumber(
            content,
            position.beforeLine,
          ) +
          1,
      newContent: THProjectTextEditAux.insertLine(
        content: withFix,
        line: csLine,
        beforeLine: position.beforeLine,
      ),
      isUpdate: false,
    );
  }

  /// Where a new pair goes: after the last `fix`, at its indentation;
  /// without one, before the first data line, at its indentation; without
  /// data, before `endcentreline`, at the children's indentation. Null when
  /// [content] no longer has the last `fix` line there.
  static ({int beforeLine, String indentation})? _addPosition(
    THCentreline centreline,
    THCentrelineContent read,
    String content,
  ) {
    final THCentrelineFix? lastFix = read.fixes.lastOrNull;

    if (lastFix != null) {
      final String? line = THProjectTextEditAux.lineAt(
        content,
        lastFix.lineNumber,
      );

      if ((line == null) || !_isFixLine(line)) {
        return null;
      }

      return (
        beforeLine: lastFix.lineNumber + 1,
        indentation: GrammarUtils.leadingWhitespace(line),
      );
    }

    final int? firstDataLineNumber = read.firstDataLineNumber;

    if (firstDataLineNumber != null) {
      final String? line = THProjectTextEditAux.lineAt(
        content,
        firstDataLineNumber,
      );

      if (line == null) {
        return null;
      }

      return (
        beforeLine: firstDataLineNumber,
        indentation: GrammarUtils.leadingWhitespace(line),
      );
    }

    final int bodyStart = (centreline.firstDataLineNumber > 0)
        ? centreline.firstDataLineNumber
        : (centreline.lineNumber + 1);

    return (
      beforeLine: bodyStart + centreline.rawDataLines.length,
      indentation: _childIndentation(centreline, content, bodyStart),
    );
  }

  /// The indentation of [centreline]'s first non-empty body line, or its
  /// `centreline` line's plus [mpNewProjectFileChildIndentation].
  static String _childIndentation(
    THCentreline centreline,
    String content,
    int bodyStart,
  ) {
    for (int index = 0; index < centreline.rawDataLines.length; index++) {
      if (centreline.rawDataLines[index].trim().isNotEmpty) {
        final String? line = THProjectTextEditAux.lineAt(
          content,
          bodyStart + index,
        );

        if (line != null) {
          return GrammarUtils.leadingWhitespace(line);
        }
      }
    }

    final String header =
        THProjectTextEditAux.lineAt(content, centreline.lineNumber) ?? '';

    return '${GrammarUtils.leadingWhitespace(header)}'
        '$mpNewProjectFileChildIndentation';
  }

  /// [station] as a line before [beforeLine] names it: without the prefix
  /// and suffix of the `station-names` in effect there, which Therion adds
  /// to it. Null when [station] doesn't have them.
  static String? _nameAt(
    THCentrelineContent read,
    int beforeLine,
    String station,
  ) {
    final THCentrelineStationNames? names = read.stationNames.lastWhereOrNull(
      (THCentrelineStationNames names) => names.lineNumber < beforeLine,
    );

    if (names == null) {
      return station;
    }

    final int affixesLength = names.prefix.length + names.suffix.length;

    if ((station.length <= affixesLength) ||
        !station.startsWith(names.prefix) ||
        !station.endsWith(names.suffix)) {
      return null;
    }

    return station.substring(
      names.prefix.length,
      station.length - names.suffix.length,
    );
  }

  static THFixPlan? _planUpdate({
    required THCentreline centreline,
    required THCentrelineContent read,
    required THCentrelineFix existing,
    required String coordinates,
    required String cs,
    required String content,
    required String filePath,
  }) {
    final int fixLineNumber = existing.lineNumber;
    final String? line = THProjectTextEditAux.lineAt(content, fixLineNumber);

    if ((line == null) || !_isFixLine(line)) {
      return null;
    }

    final List<String> words = GrammarUtils.lineWords(line);

    if (words.length < 2) {
      return null;
    }

    final String indentation = GrammarUtils.leadingWhitespace(line);
    final List<String> deviations = (words.length > _fixWordsWithCoordinates)
        ? words.sublist(_fixWordsWithCoordinates)
        : const <String>[];
    final String fixLine = <String>[
      '$indentation$_fixKeyword',
      words[1],
      coordinates,
      ...deviations,
    ].join(' ');
    final String newFixLine = '$fixLine${_comment(line)}';
    final String csLine = '$indentation$_csKeyword $cs';
    final List<THLineEdit> edits = <THLineEdit>[
      THLineEdit.replace(fixLineNumber, newFixLine),
    ];
    final List<String> lines = <String>[csLine, newFixLine];
    final int previousLineNumber = fixLineNumber - 1;
    final bool isCsBefore =
        (previousLineNumber != centreline.lineNumber) &&
        read.csLines.any(
          (THCentrelineCs csLine) => csLine.lineNumber == previousLineNumber,
        );
    int newFixLineNumber = fixLineNumber;

    if (isCsBefore) {
      final String previous =
          THProjectTextEditAux.lineAt(content, previousLineNumber) ?? '';

      edits.add(
        THLineEdit.replace(
          previousLineNumber,
          '${GrammarUtils.leadingWhitespace(previous)}$_csKeyword $cs'
          '${_comment(previous)}',
        ),
      );
    } else {
      edits.add(THLineEdit.insert(fixLineNumber, csLine));
      newFixLineNumber++;
    }

    final String? restoredCs = _csToRestore(read, existing, cs);

    if (restoredCs != null) {
      final String restoreLine = '$indentation$_csKeyword $restoredCs';

      edits.add(THLineEdit.insert(fixLineNumber + 1, restoreLine));
      lines.add(restoreLine);
    }

    return THFixPlan(
      filePath: filePath,
      lines: lines,
      fixLineNumber: newFixLineNumber,
      newContent: THProjectTextEditAux.applyLineEdits(content, edits),
      isUpdate: true,
    );
  }

  /// The system the `fix` right after [edited] had, when the new [cs] line
  /// before [edited] would change it, so it goes back after [edited]; null
  /// when no `fix` follows under the same `cs`, or its system is [cs].
  static String? _csToRestore(
    THCentrelineContent read,
    THCentrelineFix edited,
    String cs,
  ) {
    final THCentrelineFix? next = read.fixes.firstWhereOrNull(
      (THCentrelineFix fix) => fix.lineNumber > edited.lineNumber,
    );

    if (next == null) {
      return null;
    }

    final bool hasCsBetween = read.csLines.any(
      (THCentrelineCs csLine) =>
          (csLine.lineNumber > edited.lineNumber) &&
          (csLine.lineNumber < next.lineNumber),
    );

    if (hasCsBetween) {
      return null;
    }

    final String nextCs = next.cs ?? _localSystem;

    return (nextCs.toLowerCase() == cs.toLowerCase()) ? null : nextCs;
  }

  static bool _isFixLine(String line) =>
      GrammarUtils.lineWords(line).firstOrNull?.toLowerCase() == _fixKeyword;

  /// The trailing comment of [line], with the whitespace before it, or
  /// empty. A `#` inside a quoted word doesn't start one.
  static String _comment(String line) {
    bool isQuoted = false;

    for (int index = 0; index < line.length; index++) {
      final String char = line[index];

      if (char == _quote) {
        isQuoted = !isQuoted;
      } else if ((char == mpCommentChar) && !isQuoted) {
        final String code = line.substring(0, index);

        return line.substring(code.trimRight().length);
      }
    }

    return '';
  }
}
