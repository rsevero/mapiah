// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// Finds the words of `.th` files that name a given station: in data lines
/// and `fix`, `station`, `equate`, `extend` and `mark` lines of
/// centrelines, and in `equate` lines of surveys and at the top level. Not
/// tied to any command, so _Rename station…_ and others can use it. See
/// `docs/plans/2026-12-16-rename-station.md`, section 2.
class THStationReferencesAux {
  const THStationReferencesAux._();

  /// The words of [files] that name the station whose full name is
  /// [fullName] (`1@cave.main`), in the order of the files and their lines.
  static List<THStationReference> find({
    required String fullName,
    required List<THStationReferenceFile> files,
  }) {
    final List<THStationReference> references = <THStationReference>[];

    for (final THStationReferenceFile file in files) {
      final THDataFile parsed = THFileParser().parseString(
        file.content,
        filename: file.filePath,
      );
      final List<String> lines = _lines(file.content);

      _visit(parsed.elements, file.namespace, (
        String name,
        List<String> namespace,
        int lineNumber,
        int wordIndex,
        String word,
        THStationNameKind kind,
        String prefix,
        String suffix,
      ) {
        if (THStationIndexAux.fullName(name, namespace) != fullName) {
          return;
        }

        final ({int lineNumber, int start, int end})? place = locateWord(
          lines,
          lineNumber,
          wordIndex,
        );

        if ((place == null) ||
            (lines[place.lineNumber - 1].substring(place.start, place.end) !=
                word)) {
          return;
        }

        references.add(
          THStationReference(
            filePath: file.filePath,
            lineNumber: place.lineNumber,
            start: place.start,
            end: place.end,
            word: word,
            kind: kind,
            prefix: prefix,
            suffix: suffix,
          ),
        );
      }, lines);
    }

    return references;
  }

  static void _visit(
    List<THDataElement> elements,
    List<String> namespace,
    void Function(
      String name,
      List<String> namespace,
      int lineNumber,
      int wordIndex,
      String word,
      THStationNameKind kind,
      String prefix,
      String suffix,
    )
    onName,
    List<String> lines,
  ) {
    for (final THDataElement element in elements) {
      if (element is THSurvey) {
        _visit(
          element.children,
          element.createsNamespace
              ? <String>[element.surveyId, ...namespace]
              : namespace,
          onName,
          lines,
        );
      } else if (element is THCentreline) {
        for (final THCentrelineNameOccurrence occurrence
            in THCentrelineAux.read(element).nameOccurrences) {
          onName(
            occurrence.name,
            namespace,
            occurrence.lineNumber,
            occurrence.wordIndex,
            occurrence.word,
            occurrence.kind,
            occurrence.prefix,
            occurrence.suffix,
          );
        }
      } else if (element is THEquate) {
        final List<String> words = GrammarUtils.lineWords(
          _joinedLine(lines, element.lineNumber),
        );

        for (int index = 1; index < words.length; index++) {
          onName(
            GrammarUtils.argumentValue(words[index]),
            namespace,
            element.lineNumber,
            index,
            words[index],
            THStationNameKind.equate,
            '',
            '',
          );
        }
      }
    }
  }

  /// The lines of [content], without their line endings.
  static List<String> _lines(String content) => content
      .split('\n')
      .map(
        (String line) =>
            line.endsWith('\r') ? line.substring(0, line.length - 1) : line,
      )
      .toList();

  /// The line starting at [lineNumber] with the lines that continue it.
  static String _joinedLine(List<String> lines, int lineNumber) {
    if ((lineNumber < 1) || (lineNumber > lines.length)) {
      return '';
    }

    int index = lineNumber - 1;
    String line = lines[index];

    while (GrammarUtils.isContinuedLine(line) && ((index + 1) < lines.length)) {
      index++;
      line = GrammarUtils.joinContinuedLine(line, lines[index]);
    }

    return line;
  }

  /// Where the [wordIndex]-th word of the line starting at [lineNumber]
  /// (continued lines joined) is written: its physical line and columns.
  /// Null when it can't be found there, such as a word split by a
  /// continuation.
  static ({int lineNumber, int start, int end})? locateWord(
    List<String> lines,
    int lineNumber,
    int wordIndex,
  ) {
    final List<String> words = GrammarUtils.lineWords(
      _joinedLine(lines, lineNumber),
    );

    if ((wordIndex < 0) || (wordIndex >= words.length)) {
      return null;
    }

    int lineIndex = lineNumber - 1;
    int column = 0;

    for (int index = 0; index <= wordIndex; index++) {
      final String word = words[index];

      while (true) {
        if (lineIndex >= lines.length) {
          return null;
        }

        final int found = lines[lineIndex].indexOf(word, column);

        if (found >= 0) {
          if (index == wordIndex) {
            return (
              lineNumber: lineIndex + 1,
              start: found,
              end: found + word.length,
            );
          }

          column = found + word.length;
          break;
        }

        if (!GrammarUtils.isContinuedLine(lines[lineIndex])) {
          return null;
        }

        lineIndex++;
        column = 0;
      }
    }

    return null;
  }
}
