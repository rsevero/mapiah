// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// Finds where `.th` and `.th2` files name a given station: in `.th` files,
/// the centrelines and the `equate` lines; in `.th2` files, the `-name` of
/// `station` points, the `-from` of points and the `-stations` of scraps.
/// Not tied to any command, so _Rename station…_ and others can use it. See
/// `docs/plans/2026-12-16-rename-station.md`, section 2.
///
/// A station is given by its full name (`1@cave.main`), with only the surveys
/// that make a namespace, as the station index has it.
class THStationReferencesAux {
  static const String _objectSurveySeparator = '@';

  /// The options of `.th2` files that name stations.
  static const Set<THCommandOptionType> _stationOptions = <THCommandOptionType>{
    THCommandOptionType.from,
    THCommandOptionType.station,
    THCommandOptionType.stations,
  };

  final String fullName;

  /// The full names (`off.cave`) of the surveys with `-namespace off`.
  final Set<String> surveysWithoutNamespace;

  const THStationReferencesAux({
    required this.fullName,
    this.surveysWithoutNamespace = const <String>{},
  });

  /// Every place of the project's files that names the station: the single
  /// source of a station's references.
  THNameReferences findAll({
    required List<THNameReferenceFile> thFiles,
    required List<TH2NameReferenceFile> th2Files,
  }) => THNameReferences(
    th: find(thFiles),
    th2: <TH2NameReference>[
      for (final TH2NameReferenceFile file in th2Files) ...findInTH2(file),
    ],
  );

  /// The words of the `.th` [files] that name the station, in the order of
  /// the files and their lines.
  List<THNameReference> find(List<THNameReferenceFile> files) {
    final List<THNameReference> references = <THNameReference>[];

    for (final THNameReferenceFile file in files) {
      final List<String> lines = splitLines(file.content);

      _visit(
        THFileParser()
            .parseString(file.content, filename: file.filePath)
            .elements,
        file.surveyPath,
        lines,
        (
          String word,
          List<String> surveyPath,
          int lineNumber,
          int wordIndex,
          THNameAffixes affixes,
        ) {
          final ({int start, int end})? match = matchOf(
            word,
            surveyPath,
            affixes,
          );
          final ({int lineNumber, int start, int end})? place = (match == null)
              ? null
              : locateWord(lines, lineNumber, wordIndex);

          if ((match == null) ||
              (place == null) ||
              (lines[place.lineNumber - 1].substring(place.start, place.end) !=
                  word)) {
            return;
          }

          references.add(
            THNameReference(
              filePath: file.filePath,
              lineNumber: place.lineNumber,
              start: place.start + match.start,
              end: place.start + match.end,
              word: word,
              kind: THNameReferenceKind.station,
              affixes: affixes,
            ),
          );
        },
      );
    }

    return references;
  }

  static void _visit(
    List<THDataElement> elements,
    List<String> surveyPath,
    List<String> lines,
    void Function(
      String word,
      List<String> surveyPath,
      int lineNumber,
      int wordIndex,
      THNameAffixes affixes,
    )
    onName,
  ) {
    for (final THDataElement element in elements) {
      if (element is THSurvey) {
        _visit(
          element.children,
          <String>[element.surveyId, ...surveyPath],
          lines,
          onName,
        );
      } else if (element is THCentreline) {
        for (final THCentrelineNameOccurrence occurrence
            in THCentrelineAux.read(element).nameOccurrences) {
          onName(
            occurrence.word,
            surveyPath,
            occurrence.lineNumber,
            occurrence.wordIndex,
            (prefix: occurrence.prefix, suffix: occurrence.suffix),
          );
        }
      } else if (element is THEquate) {
        final List<String> words = GrammarUtils.lineWords(
          joinedLine(lines, element.lineNumber),
        );

        for (int index = 1; index < words.length; index++) {
          onName(
            words[index],
            surveyPath,
            element.lineNumber,
            index,
            thNoNameAffixes,
          );
        }
      }
    }
  }

  /// The lines of [content], without their line endings.
  static List<String> splitLines(String content) => content
      .split('\n')
      .map(
        (String line) =>
            line.endsWith('\r') ? line.substring(0, line.length - 1) : line,
      )
      .toList();

  /// The line starting at [lineNumber] with the lines that continue it.
  static String joinedLine(List<String> lines, int lineNumber) {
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
      joinedLine(lines, lineNumber),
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

  /// The options of [file] that name the station, with the `-station-names`
  /// prefix and suffix of their scrap, as Therion adds them.
  List<TH2NameReference> findInTH2(TH2NameReferenceFile file) {
    final TH2File th2File = file.th2File;
    final List<TH2NameReference> references = <TH2NameReference>[];

    THNameReferenceWalker.visitTH2(th2File, (
      THElement element,
      THCommandOptionType? type,
      String word, [
      int index = 0,
    ]) {
      if (!_stationOptions.contains(type)) {
        return;
      }

      final THNameAffixes affixes = _affixesOf(element, th2File);
      final ({int start, int end})? match = matchOf(
        word,
        file.surveyPath,
        affixes,
      );

      if (match == null) {
        return;
      }

      references.add(
        TH2NameReference(
          filePath: file.filePath,
          elementMPID: element.mpID,
          optionType: type,
          elementType: element.elementType,
          word: word,
          start: match.start,
          end: match.end,
          index: index,
          affixes: affixes,
        ),
      );
    });

    return references;
  }

  /// The characters of [word], written inside the surveys [surveyPath], that
  /// are the station's own name; null when it names something else. Therion
  /// adds [affixes] to the whole word, its survey included.
  ({int start, int end})? matchOf(
    String word,
    List<String> surveyPath,
    THNameAffixes affixes,
  ) {
    final String value = GrammarUtils.argumentValue(word);
    final int start = word.indexOf(value);

    if (value.isEmpty || (start < 0)) {
      return null;
    }

    final String named = THStationIndexAux.fullName(
      '${affixes.prefix}$value${affixes.suffix}',
      THStationIndexAux.namespaceIn(surveyPath, surveysWithoutNamespace),
    );

    return (named == fullName)
        ? (
            start: start,
            end: start + value.split(_objectSurveySeparator).first.length,
          )
        : null;
  }

  /// The full name of the station [point] names with its `-name` option,
  /// with its scrap's `-station-names` prefix and suffix, read in
  /// [namespace]; null when it names none.
  static String? fullNameOfPoint({
    required THPoint point,
    required TH2File th2File,
    required List<String> namespace,
  }) {
    final THCommandOption? name = point.getOption(THCommandOptionType.station);

    if (name is! THStationNameCommandOption) {
      return null;
    }

    final String value = GrammarUtils.argumentValue(name.name);

    if (value.isEmpty) {
      return null;
    }

    final THNameAffixes affixes = _affixesOf(point, th2File);

    return THStationIndexAux.fullName(
      '${affixes.prefix}$value${affixes.suffix}',
      namespace,
    );
  }

  /// The `-station-names` prefix and suffix of the scrap [element] is in,
  /// as Therion reads them; empty when it has none.
  static THNameAffixes _affixesOf(THElement element, TH2File th2File) {
    final THCommandOption? stationNames = _scrapOf(
      element,
      th2File,
    )?.getOption(THCommandOptionType.stationNames);

    return (stationNames is THStationNamesCommandOption)
        ? (
            prefix: GrammarUtils.argumentValue(stationNames.prefix),
            suffix: GrammarUtils.argumentValue(stationNames.suffix),
          )
        : thNoNameAffixes;
  }

  /// The scrap [element] is in, or [element] itself when it is one.
  static THScrap? _scrapOf(THElement element, TH2File th2File) {
    THElement? current = element;
    final Set<int> visited = <int>{};

    while ((current != null) && visited.add(current.mpID)) {
      if (current is THScrap) {
        return current;
      }
      current = th2File.elements[current.parentMPID];
    }

    return null;
  }
}
