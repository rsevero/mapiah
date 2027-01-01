// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_centreline_aux.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_layout.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_import.dart';
import 'package:mapiah/src/elements/th_data/th_surface.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_centreline_content.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';

/// Builds the [THStationIndex] of a parsed project tree. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, section 4.1.
class THStationIndexAux {
  const THStationIndexAux._();

  static const String _csKeyword = 'cs';

  static const String _csOption = '-cs';

  static const String _stationSurveySeparator = '@';

  static const String _surveyPathSeparator = '.';

  /// The index of the project whose tree starts at [root]; empty for null.
  static THStationIndex build(THProjectNode? root) {
    if (root == null) {
      return THStationIndex.empty();
    }

    final _THStationIndexBuilder builder = _THStationIndexBuilder();

    builder.visit(root);

    return builder.index();
  }

  /// The ids of the surveys around [node] that make a namespace, nearest
  /// first, crossing the files that include each other.
  static List<String> namespaceOf(THProjectNode node) =>
      namespaceSurveysOf(node)
          .map((THSurveyNode s) => s.survey.surveyId)
          .toList();

  /// The ids of every survey around [node], nearest first, `-namespace off`
  /// ones included, as Therion's full survey names have them, crossing the
  /// files that include each other.
  static List<String> surveyPathOf(THProjectNode node) {
    final List<String> path = <String>[];
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();
    THProjectNode? current = node.parent;

    while ((current != null) && visited.add(current)) {
      if (current is THSurveyNode) {
        path.add(current.survey.surveyId);
      }
      current = current.parent;
    }

    return path;
  }

  /// The surveys of [surveyPath], as [surveyPathOf] gives it, that make a
  /// namespace: those whose full name (`off.cave`) isn't in
  /// [surveysWithoutNamespace].
  static List<String> namespaceIn(
    List<String> surveyPath,
    Set<String> surveysWithoutNamespace,
  ) => <String>[
    for (int index = 0; index < surveyPath.length; index++)
      if (!surveysWithoutNamespace.contains(
        surveyPath.sublist(index).join(_surveyPathSeparator),
      ))
        surveyPath[index],
  ];

  /// The survey nodes around [node] that make a namespace, nearest first.
  /// The walk up the tree is bounded by its number of ancestors, as each
  /// node has one parent.
  static List<THSurveyNode> namespaceSurveysOf(THProjectNode node) {
    final List<THSurveyNode> surveys = <THSurveyNode>[];
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();
    THProjectNode? current = node.parent;

    while ((current != null) && visited.add(current)) {
      if ((current is THSurveyNode) && current.survey.createsNamespace) {
        surveys.add(current);
      }
      current = current.parent;
    }

    return surveys;
  }

  /// The full name of the station [name], as written in a centreline (it
  /// may name a station of a subsurvey, `1@b`), whose surveys are
  /// [namespace], nearest first: `1@b.a.cave`.
  static String fullName(String name, List<String> namespace) {
    final int separatorIndex = name.indexOf(_stationSurveySeparator);
    final String station = (separatorIndex < 0)
        ? name
        : name.substring(0, separatorIndex);
    final List<String> path = <String>[
      if (separatorIndex >= 0) name.substring(separatorIndex + 1),
      ...namespace,
    ];

    if (path.isEmpty) {
      return station;
    }

    return '$station$_stationSurveySeparator${path.join(_surveyPathSeparator)}';
  }

  /// The `cs` lines among [rawLines], the body of a block whose first line
  /// is [firstLineNumber].
  static List<(String, int)> csLinesIn(
    List<String> rawLines,
    int firstLineNumber,
  ) {
    final List<(String, int)> result = <(String, int)>[];

    for (int index = 0; index < rawLines.length; index++) {
      final List<String> words = GrammarUtils.lineWords(rawLines[index]);
      final bool isCsLine =
          (words.length >= 2) && (words.first.toLowerCase() == _csKeyword);

      if (isCsLine) {
        result.add((
          GrammarUtils.argumentValue(words[1]),
          firstLineNumber + index,
        ));
      }
    }

    return result;
  }

  /// The value of the `-cs` option among [options], or null.
  static String? csOptionIn(List<String> options) {
    for (int index = 0; index < (options.length - 1); index++) {
      if (options[index].toLowerCase() == _csOption) {
        return GrammarUtils.argumentValue(options[index + 1]);
      }
    }

    return null;
  }

  static bool isCsSetting(THConfigElement element) =>
      (element is THConfigSetting) &&
      (element.keyword.toLowerCase() == _csKeyword) &&
      element.arguments.isNotEmpty;
}

/// Collects the index while visiting the tree once, in project order.
class _THStationIndexBuilder {
  final Set<THProjectNode> _visited = Set<THProjectNode>.identity();

  final Set<String> _visitedFiles = <String>{};

  final List<THStationIndexEntry> _stations = <THStationIndexEntry>[];

  final Set<String> _stationFullNames = <String>{};

  final List<THFixedStationGroup> _fixedStationGroups = <THFixedStationGroup>[];

  final List<THLocationCs> _outputCsLines = <THLocationCs>[];

  final List<THLocationCs> _otherLocationCs = <THLocationCs>[];

  THStationIndex index() => THStationIndex(
    stations: _stations,
    fixedStationGroups: _fixedStationGroups,
    outputCsLines: _outputCsLines,
    otherLocationCs: _otherLocationCs,
  );

  /// Visits [node] and its descendants, each node once.
  void visit(THProjectNode node) {
    if (!_visited.add(node)) {
      return;
    }

    if (node is THCentrelineNode) {
      _addCentreline(node);
    } else if (node is THDataFileNode) {
      _addDataFileLocations(node);
    } else if (node is THConfigFileNode) {
      _addConfigFileLocations(node);
    }

    for (final THProjectNode child in node.children) {
      visit(child);
    }
  }

  void _addCentreline(THCentrelineNode node) {
    final THCentrelineContent content = THCentrelineAux.read(node.centreline);
    final List<THSurveyNode> surveys = THStationIndexAux.namespaceSurveysOf(
      node,
    );
    final List<String> namespace = surveys
        .map((THSurveyNode s) => s.survey.surveyId)
        .toList();
    final THSurveyNode? survey = surveys.isEmpty ? null : surveys.first;

    THStationIndexEntry entryFor(String name, int lineNumber) =>
        THStationIndexEntry(
          name: name,
          fullName: THStationIndexAux.fullName(name, namespace),
          survey: survey,
          centreline: node,
          filePath: node.sourceFilePath,
          lineNumber: lineNumber,
        );

    for (final THCentrelineStation station in content.stations) {
      final THStationIndexEntry entry = entryFor(
        station.name,
        station.lineNumber,
      );

      if (_stationFullNames.add(entry.fullName)) {
        _stations.add(entry);
      }
    }

    _addFixedStationGroups(node, content.fixes, entryFor);
  }

  /// Adds the [fixes] of the centreline [node] as groups of consecutive
  /// fixes under the same `cs` line.
  void _addFixedStationGroups(
    THCentrelineNode node,
    List<THCentrelineFix> fixes,
    THStationIndexEntry Function(String name, int lineNumber) entryFor,
  ) {
    final Map<int?, List<THCentrelineFix>> fixesByCsLine =
        <int?, List<THCentrelineFix>>{};

    for (final THCentrelineFix fix in fixes) {
      fixesByCsLine
          .putIfAbsent(fix.csLineNumber, () => <THCentrelineFix>[])
          .add(fix);
    }

    for (final List<THCentrelineFix> group in fixesByCsLine.values) {
      _fixedStationGroups.add(
        THFixedStationGroup(
          centreline: node,
          cs: group.first.cs,
          csLineNumber: group.first.csLineNumber,
          fixedStations: group
              .map((THCentrelineFix f) => entryFor(f.station, f.lineNumber))
              .toList(),
        ),
      );
    }
  }

  void _addDataFileLocations(THDataFileNode node) {
    final String filePath = THProjectPathResolver.canonicalize(
      node.absolutePath,
    );

    if (!_visitedFiles.add(filePath)) {
      return;
    }

    _addDataElementLocations(node.dataFile.elements, filePath);
  }

  /// Adds the `cs` of the surfaces and imports among [elements] and inside
  /// their surveys.
  void _addDataElementLocations(List<THDataElement> elements, String filePath) {
    for (final THDataElement element in elements) {
      if (element is THSurvey) {
        _addDataElementLocations(element.children, filePath);
      } else if (element is THSurface) {
        _addBlockCs(
          kind: THLocationCsKind.surface,
          rawLines: element.rawLines,
          firstLineNumber: element.lineNumber + 1,
          filePath: filePath,
        );
      } else if (element is THImport) {
        _addImportCs(element, filePath);
      }
    }
  }

  void _addImportCs(THImport element, String filePath) {
    final String? system = THStationIndexAux.csOptionIn(element.rawOptions);

    if (system == null) {
      return;
    }

    _otherLocationCs.add(
      THLocationCs(
        kind: THLocationCsKind.import,
        system: system,
        filePath: filePath,
        lineNumber: element.lineNumber,
      ),
    );
  }

  void _addConfigFileLocations(THConfigFileNode node) {
    final String filePath = THProjectPathResolver.canonicalize(
      node.absolutePath,
    );

    if (!_visitedFiles.add(filePath)) {
      return;
    }

    for (final THConfigElement element in node.configFile.elements) {
      if (THStationIndexAux.isCsSetting(element)) {
        _outputCsLines.add(
          THLocationCs(
            kind: THLocationCsKind.output,
            system: GrammarUtils.argumentValue(
              (element as THConfigSetting).arguments.first,
            ),
            filePath: filePath,
            lineNumber: element.lineNumber,
          ),
        );
      } else if (element is THConfigLayout) {
        _addBlockCs(
          kind: THLocationCsKind.layout,
          rawLines: element.rawLines,
          firstLineNumber: element.lineNumber + 1,
          filePath: filePath,
        );
      }
    }
  }

  void _addBlockCs({
    required THLocationCsKind kind,
    required List<String> rawLines,
    required int firstLineNumber,
    required String filePath,
  }) {
    for (final (String system, int lineNumber) in THStationIndexAux.csLinesIn(
      rawLines,
      firstLineNumber,
    )) {
      _otherLocationCs.add(
        THLocationCs(
          kind: kind,
          system: system,
          filePath: filePath,
          lineNumber: lineNumber,
        ),
      );
    }
  }
}
