// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_command_block_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_name_reference_walker.dart';
import 'package:mapiah/src/auxiliary/th_scrap_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_physical_lines_aux.dart';
import 'package:mapiah/src/elements/th_data/th_centreline.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_inline_scrap.dart';
import 'package:mapiah/src/elements/th_data/th_map.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th2_file.dart';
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
  /// [objectsInData] is what [THObjectIDsAux.objectsInData] gives for
  /// [thFiles], when already known.
  THObjectWithID? objectWithID(
    String id,
    List<String> surveyPath, {
    Map<String, THObjectWithID>? objectsInData,
  }) {
    final List<String> namespace = _namespaceOf(surveyPath);

    for (final TH2NameReferenceFile file in th2Files) {
      if (!THNameReferenceWalker.samePath(
            _namespaceOf(file.surveyPath),
            namespace,
          ) ||
          !file.th2File.isTHIDTaken(id)) {
        continue;
      }

      final THObjectWithIDKind? kind = _kindInTH2File(file.th2File, id);

      if (kind != null) {
        return THObjectWithID(kind: kind, id: id, filePath: file.filePath);
      }
    }

    final THObjectWithID? inData =
        (objectsInData ??
        THObjectIDsAux.objectsInData(
          thFiles: thFiles,
          surveyPath: surveyPath,
          surveysWithoutNamespace: surveysWithoutNamespace,
        ))[id];

    if (inData != null) {
      return inData;
    }

    final THStationIndexEntry? station = stationIndex.stationByFullName(
      THStationIndexAux.fullName(
        id,
        THStationIndexAux.namespaceIn(surveyPath, surveysWithoutNamespace),
      ),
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

  /// What has the ID [id] in [th2File]: an element, or a text the file keeps
  /// without an element.
  static THObjectWithIDKind? _kindInTH2File(TH2File th2File, String id) {
    if (!th2File.hasElementByTHID(id)) {
      return _scrapCommands[th2File.keptTextByTHID(id)?.keptElementType?.name];
    }

    return switch (th2File.elementByTHID(id)) {
      THArea() => THObjectWithIDKind.area,
      THLine() => THObjectWithIDKind.line,
      THPoint() => THObjectWithIDKind.point,
      THScrap() => THObjectWithIDKind.scrap,
      _ => null,
    };
  }

  List<String> _namespaceOf(List<String> surveyPath) =>
      THScrapReferencesAux.namespaceOf(surveyPath, surveysWithoutNamespace);

  /// The first object with each ID, in the `.th` [thFiles], in the namespace
  /// of what is written inside the surveys [surveyPath], nearest first.
  static Map<String, THObjectWithID> objectsInData({
    required List<THNameReferenceFile> thFiles,
    required List<String> surveyPath,
    required Set<String> surveysWithoutNamespace,
  }) {
    final List<String> namespace = THScrapReferencesAux.namespaceOf(
      surveyPath,
      surveysWithoutNamespace,
    );
    final Map<String, THObjectWithID> objects = <String, THObjectWithID>{};

    for (final THNameReferenceFile file in thFiles) {
      _addObjects(
        objects,
        namespace: namespace,
        surveysWithoutNamespace: surveysWithoutNamespace,
        filePath: file.filePath,
        lines: THPhysicalLinesAux.splitLines(file.content),
        elements: THFileParser()
            .parseString(file.content, filename: file.filePath)
            .elements,
        surveyPath: file.surveyPath,
      );
    }

    return objects;
  }

  static void _addObjects(
    Map<String, THObjectWithID> objects, {
    required List<String> namespace,
    required Set<String> surveysWithoutNamespace,
    required String filePath,
    required List<String> lines,
    required List<THDataElement> elements,
    required List<String> surveyPath,
  }) {
    final bool isInNamespace = THNameReferenceWalker.samePath(
      THScrapReferencesAux.namespaceOf(surveyPath, surveysWithoutNamespace),
      namespace,
    );

    void add(THObjectWithIDKind kind, String id, int lineNumber) =>
        objects.putIfAbsent(
          id,
          () => THObjectWithID(
            kind: kind,
            id: id,
            filePath: filePath,
            lineNumber: lineNumber,
          ),
        );

    void addIDOptions(THObjectWithIDKind kind, int lineNumber) {
      for (final String id in _idOptions(_wordsAt(lines, lineNumber))) {
        add(kind, id, lineNumber);
      }
    }

    for (final THDataElement element in elements) {
      if (isInNamespace) {
        final int lineNumber = element.lineNumber;

        if (element is THSurvey) {
          add(THObjectWithIDKind.survey, element.surveyId, lineNumber);
        } else if (element is THMap) {
          add(
            THObjectWithIDKind.map,
            GrammarUtils.argumentValue(element.mapId),
            lineNumber,
          );
        } else if (element is THCentreline) {
          addIDOptions(THObjectWithIDKind.centreline, lineNumber);
        } else if (element is THInlineScrap) {
          add(
            THObjectWithIDKind.scrap,
            GrammarUtils.argumentValue(element.scrapId),
            lineNumber,
          );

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

            if (kind != null) {
              addIDOptions(kind, inside);
            }
          }
        }
      }

      if (element is THSurvey) {
        _addObjects(
          objects,
          namespace: namespace,
          surveysWithoutNamespace: surveysWithoutNamespace,
          filePath: filePath,
          lines: lines,
          elements: element.children,
          surveyPath: <String>[element.surveyId, ...surveyPath],
        );
      }
    }
  }

  static List<String> _wordsAt(List<String> lines, int lineNumber) =>
      GrammarUtils.lineWords(THPhysicalLinesAux.joinedLine(lines, lineNumber));

  /// The values of the `-id` options in [words], those of a line.
  static List<String> _idOptions(List<String> words) => <String>[
    for (int index = 1; index < (words.length - 1); index++)
      if (words[index].toLowerCase() == _idOption)
        GrammarUtils.argumentValue(words[index + 1]),
  ];
}
