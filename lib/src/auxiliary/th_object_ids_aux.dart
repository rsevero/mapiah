// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_command_block_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_scrap_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// Finds the object that has an ID in a namespace. Therion stops when two
/// objects of a namespace have the same one, whatever they are: surveys,
/// scraps, maps, centrelines, points, lines, areas or stations.
class THObjectIDsAux {
  static const String _idOption = '-id';

  static const String _surveyPathSeparator = '.';

  static const Map<String, THObjectWithIDKind> _scrapCommands =
      <String, THObjectWithIDKind>{
        'area': THObjectWithIDKind.area,
        'line': THObjectWithIDKind.line,
        'point': THObjectWithIDKind.point,
      };

  final List<THNameReferenceFile> thFiles;

  final List<TH2NameReferenceFile> th2Files;

  final THStationIndex stationIndex;

  /// The full names (`off.cave`) of the surveys with `-namespace off`.
  final Set<String> surveysWithoutNamespace;

  const THObjectIDsAux({
    required this.thFiles,
    required this.th2Files,
    required this.stationIndex,
    this.surveysWithoutNamespace = const <String>{},
  });

  /// The object with the ID [id] in the namespace of what is written inside
  /// the surveys [surveyPath], nearest first; null when the ID is free.
  THObjectWithID? objectWithID(String id, List<String> surveyPath) {
    final List<String> namespace = _namespaceOf(surveyPath);

    for (final TH2NameReferenceFile file in th2Files) {
      if (!THNameReferenceWalker.samePath(
            _namespaceOf(file.surveyPath),
            namespace,
          ) ||
          !file.th2File.hasElementByTHID(id)) {
        continue;
      }

      final THObjectWithIDKind? kind = switch (file.th2File.elementByTHID(id)) {
        THArea() => THObjectWithIDKind.area,
        THLine() => THObjectWithIDKind.line,
        THPoint() => THObjectWithIDKind.point,
        THScrap() => THObjectWithIDKind.scrap,
        _ => null,
      };

      if (kind != null) {
        return THObjectWithID(kind: kind, id: id, filePath: file.filePath);
      }
    }

    for (final THNameReferenceFile file in thFiles) {
      final THObjectWithID? found = _findInData(
        id: id,
        namespace: namespace,
        filePath: file.filePath,
        lines: THStationReferencesAux.splitLines(file.content),
        elements: THFileParser()
            .parseString(file.content, filename: file.filePath)
            .elements,
        surveyPath: file.surveyPath,
      );

      if (found != null) {
        return found;
      }
    }

    final THStationIndexEntry? station = stationIndex.stationByFullName(
      THStationIndexAux.fullName(id, _namespaceSurveysOf(surveyPath)),
    );

    return (station == null)
        ? null
        : THObjectWithID(
            kind: THObjectWithIDKind.station,
            id: id,
            filePath: station.filePath,
            lineNumber: station.lineNumber,
          );
  }

  List<String> _namespaceOf(List<String> surveyPath) =>
      THScrapReferencesAux.namespaceOf(surveyPath, surveysWithoutNamespace);

  /// The surveys of [surveyPath] that make a namespace, as the station index
  /// names stations.
  List<String> _namespaceSurveysOf(List<String> surveyPath) => <String>[
    for (int index = 0; index < surveyPath.length; index++)
      if (!surveysWithoutNamespace.contains(
        surveyPath.sublist(index).join(_surveyPathSeparator),
      ))
        surveyPath[index],
  ];

  THObjectWithID? _findInData({
    required String id,
    required List<String> namespace,
    required String filePath,
    required List<String> lines,
    required List<THDataElement> elements,
    required List<String> surveyPath,
  }) {
    final bool isInNamespace = THNameReferenceWalker.samePath(
      _namespaceOf(surveyPath),
      namespace,
    );

    THObjectWithID found(THObjectWithIDKind kind, int lineNumber) =>
        THObjectWithID(
          kind: kind,
          id: id,
          filePath: filePath,
          lineNumber: lineNumber,
        );

    for (final THDataElement element in elements) {
      if (isInNamespace) {
        final int lineNumber = element.lineNumber;

        if ((element is THSurvey) && (element.surveyId == id)) {
          return found(THObjectWithIDKind.survey, lineNumber);
        }
        if ((element is THMap) &&
            (GrammarUtils.argumentValue(element.mapId) == id)) {
          return found(THObjectWithIDKind.map, lineNumber);
        }
        if ((element is THCentreline) && _hasID(lines, lineNumber, id)) {
          return found(THObjectWithIDKind.centreline, lineNumber);
        }
        if (element is THInlineScrap) {
          if (GrammarUtils.argumentValue(element.scrapId) == id) {
            return found(THObjectWithIDKind.scrap, lineNumber);
          }

          final int end = (element.endLineNumber > 0)
              ? element.endLineNumber
              : lines.length + 1;

          for (
            int inside = THCommandBlockLinesAux.afterContinuations(
              lines,
              lineNumber,
            );
            inside < end;
            inside = THCommandBlockLinesAux.afterContinuations(lines, inside)
          ) {
            final List<String> words = _wordsAt(lines, inside);
            final THObjectWithIDKind? kind = words.isEmpty
                ? null
                : _scrapCommands[words.first.toLowerCase()];

            if ((kind != null) && _hasID(lines, inside, id)) {
              return found(kind, inside);
            }
          }
        }
      }

      if (element is THSurvey) {
        final THObjectWithID? inside = _findInData(
          id: id,
          namespace: namespace,
          filePath: filePath,
          lines: lines,
          elements: element.children,
          surveyPath: <String>[element.surveyId, ...surveyPath],
        );

        if (inside != null) {
          return inside;
        }
      }
    }

    return null;
  }

  static List<String> _wordsAt(List<String> lines, int lineNumber) =>
      GrammarUtils.lineWords(
        THStationReferencesAux.joinedLine(lines, lineNumber),
      );

  /// Whether the line at [lineNumber] has the option `-id` [id].
  static bool _hasID(List<String> lines, int lineNumber, String id) {
    final List<String> words = _wordsAt(lines, lineNumber);

    for (int index = 1; index < (words.length - 1); index++) {
      if ((words[index].toLowerCase() == _idOption) &&
          (GrammarUtils.argumentValue(words[index + 1]) == id)) {
        return true;
      }
    }

    return false;
  }
}
