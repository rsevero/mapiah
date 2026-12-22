// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/elements/th_config/th_config_layout.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_map_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';

/// Builds the [THTextCompletionNames] of a file of a project. See
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 4.
abstract final class THTextCompletionNamesAux {
  static const String _surveyNameSeparator = '@';

  static const String _surveyPathSeparator = '.';

  /// The names of the project whose tree starts at [root], for the file of
  /// [fileNode] (`null` for a file outside the project).
  ///
  /// Nothing is read until the names are: the tree is walked once, when
  /// the first of the surveys, maps, scraps, points, lines or layouts is
  /// read, and [stationIndex] is called when the stations are. [th2Ids]
  /// gives the IDs of a `.th2` file, which the tree doesn't hold, or `null`
  /// while they are not known.
  static THTextCompletionNames build({
    required THProjectNode? root,
    required THProjectNode? fileNode,
    required THStationIndex Function() stationIndex,
    THTextCompletionTH2Ids? Function(String th2Path)? th2Ids,
    THTextCompletionFolderLister? listFolder,
  }) {
    late final _THTextCompletionProjectNames tree =
        _THTextCompletionProjectNames(root, th2Ids);

    return THTextCompletionNames(
      fileNamespace: () => (fileNode == null)
          ? const <String>[]
          : THStationIndexAux.namespaceOf(fileNode),
      stations: () => <String>{
        for (final THStationIndexEntry station in stationIndex().stations)
          station.fullName,
      }.toList(),
      surveys: () => tree.surveys.toList(),
      maps: () => tree.maps.toList(),
      scraps: () => tree.scraps.toList(),
      points: () => tree.points.toList(),
      lineMarks: () => tree.lineMarks,
      layouts: () => tree.layouts.toList(),
      listFolder: listFolder,
    );
  }

  /// `id@leaf.….top` for an object [id] inside the surveys around [node],
  /// or just [id] outside any.
  static String _fullName(String id, THProjectNode node) {
    final List<String> namespace = THStationIndexAux.namespaceOf(node);

    return namespace.isEmpty
        ? id
        : '$id$_surveyNameSeparator${namespace.join(_surveyPathSeparator)}';
  }
}

/// The surveys, maps, scraps, points, lines and layouts of a project tree,
/// in tree order.
class _THTextCompletionProjectNames {
  final Set<String> surveys = <String>{};

  final Set<String> maps = <String>{};

  final Set<String> scraps = <String>{};

  final Set<String> points = <String>{};

  final Map<String, List<String>> lineMarks = <String, List<String>>{};

  final Set<String> layouts = <String>{};

  final Set<THProjectNode> _visited = Set<THProjectNode>.identity();

  final THTextCompletionTH2Ids? Function(String th2Path)? _th2Ids;

  _THTextCompletionProjectNames(
    THProjectNode? root,
    THTextCompletionTH2Ids? Function(String th2Path)? th2Ids,
  ) : _th2Ids = th2Ids {
    if (root != null) {
      _visit(root);
    }
  }

  void _visit(THProjectNode node) {
    if (!_visited.add(node)) {
      return;
    }

    switch (node) {
      case THSurveyNode():
        if (node.survey.createsNamespace) {
          surveys.add(
            <String>[
              node.survey.surveyId,
              ...THStationIndexAux.namespaceOf(node),
            ].join(THTextCompletionNamesAux._surveyPathSeparator),
          );
        }
      case THMapNode():
        maps.add(THTextCompletionNamesAux._fullName(node.map.mapId, node));
      case THScrapNode():
        scraps.add(THTextCompletionNamesAux._fullName(node.scrapId, node));
      case TH2FileNode():
        final THTextCompletionTH2Ids? ids = _th2Ids?.call(node.absolutePath);

        if (ids != null) {
          String fullName(String id) =>
              THTextCompletionNamesAux._fullName(id, node);

          scraps.addAll(ids.scraps.map(fullName));
          points.addAll(ids.points.map(fullName));
          ids.lineMarks.forEach(
            (String id, List<String> marks) =>
                lineMarks.putIfAbsent(fullName(id), () => marks),
          );
        }
      case THConfigFileNode():
        for (final THConfigLayout layout
            in node.configFile.elements.whereType<THConfigLayout>()) {
          layouts.add(layout.layoutId);
        }
      default:
        break;
    }

    for (final THProjectNode child in node.children) {
      _visit(child);
    }
  }
}
