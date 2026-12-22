// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_data/th_equate.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_reference.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// Finds where `.th` and `.th2` files name a given station: in `.th` files,
/// the data lines and `fix`, `station`, `equate`, `extend` and `mark` lines
/// of centrelines, and the `equate` lines of surveys and of the top level;
/// in `.th2` files, the `-name` of `station` points, the `-from` of points
/// and the `-stations` of scraps. Not
/// tied to any command, so _Rename station…_ and others can use it. See
/// `docs/plans/2026-12-16-rename-station.md`, section 2.
class THStationReferencesAux {
  const THStationReferencesAux._();

  /// Every place of [thFiles] and [th2Files] that names the station whose
  /// full name is [fullName]: the single source of a station's references.
  static THStationReferences findAll({
    required String fullName,
    required List<THStationReferenceFile> thFiles,
    required List<TH2StationReferenceFile> th2Files,
  }) => THStationReferences(
    th: find(fullName: fullName, files: thFiles),
    th2: <TH2StationReference>[
      for (final TH2StationReferenceFile file in th2Files)
        ...findInTH2(
          fullName: fullName,
          filePath: file.filePath,
          th2File: file.th2File,
          namespace: file.namespace,
        ),
    ],
  );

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
      final List<String> lines = splitLines(file.content);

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
          joinedLine(lines, element.lineNumber),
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

  /// The options of [th2File], at [filePath] and read in [namespace] (the
  /// surveys around its `input`, nearest first), that name the station
  /// whose full name is [fullName], with the `-station-names` prefix and
  /// suffix of their scrap, as Therion adds them.
  static List<TH2StationReference> findInTH2({
    required String fullName,
    required String filePath,
    required TH2File th2File,
    required List<String> namespace,
  }) {
    final List<TH2StationReference> references = <TH2StationReference>[];

    for (final THElement element in th2File.elements.values) {
      final (String prefix, String suffix) = _stationNamesOf(element, th2File);

      /// The options keep their words as written: quotes and brackets are
      /// dropped before comparing, as Therion reads them.
      bool names(String word) =>
          THStationIndexAux.fullName(
            '$prefix${GrammarUtils.argumentValue(word)}$suffix',
            namespace,
          ) ==
          fullName;

      void add(THCommandOptionType type, String word, [int index = 0]) {
        references.add(
          TH2StationReference(
            filePath: filePath,
            elementMPID: element.mpID,
            optionType: type,
            word: word,
            index: index,
            prefix: prefix,
            suffix: suffix,
          ),
        );
      }

      if (element is THPoint) {
        final THCommandOption? name = element.getOption(
          THCommandOptionType.station,
        );
        final THCommandOption? from = element.getOption(
          THCommandOptionType.from,
        );

        if ((name is THStationNameCommandOption) && names(name.name)) {
          add(THCommandOptionType.station, name.name);
        }
        if ((from is THFromCommandOption) && names(from.station)) {
          add(THCommandOptionType.from, from.station);
        }
      } else if (element is THScrap) {
        final THCommandOption? stations = element.getOption(
          THCommandOptionType.stations,
        );

        if (stations is THStationsCommandOption) {
          for (int index = 0; index < stations.stations.length; index++) {
            if (names(stations.stations[index])) {
              add(
                THCommandOptionType.stations,
                stations.stations[index],
                index,
              );
            }
          }
        }
      }
    }

    return references;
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

    final (String prefix, String suffix) = _stationNamesOf(point, th2File);

    return THStationIndexAux.fullName('$prefix$value$suffix', namespace);
  }

  /// The `-station-names` prefix and suffix of the scrap [element] is in,
  /// as Therion reads them; empty when it has none.
  static (String, String) _stationNamesOf(THElement element, TH2File th2File) {
    final THCommandOption? stationNames = _scrapOf(
      element,
      th2File,
    )?.getOption(THCommandOptionType.stationNames);

    return (stationNames is THStationNamesCommandOption)
        ? (
            GrammarUtils.argumentValue(stationNames.prefix),
            GrammarUtils.argumentValue(stationNames.suffix),
          )
        : ('', '');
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
