// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_renameable_entry.dart';

/// A survey station of the project. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, section 4.1.
class THStationIndexEntry implements THRenameableEntry {
  /// The station's name in its centreline, as Therion reads it (with its
  /// `station-names` prefix and suffix); for a fixed station, it may name a
  /// station of another survey (`1@side`).
  final String name;

  /// The name from the top of the project: `name@leaf.….top`, with only the
  /// surveys that make a namespace; just `name` outside any survey.
  @override
  final String fullName;

  /// The nearest survey around the centreline that makes a namespace; null
  /// outside any.
  final THSurveyNode? survey;

  final THCentrelineNode centreline;

  /// The canonical path of the file holding the line.
  @override
  final String filePath;

  /// The 1-based line where the station is first named.
  @override
  final int lineNumber;

  const THStationIndexEntry({
    required this.name,
    required this.fullName,
    required this.survey,
    required this.centreline,
    required this.filePath,
    required this.lineNumber,
  });

  @override
  String get id => name;
}

/// The `fix` lines of one centreline that share the same `cs` line (or have
/// none).
class THFixedStationGroup {
  final THCentrelineNode centreline;

  /// The coordinate system in effect for the group's `fix` lines, as
  /// written; null when there is none.
  final String? cs;

  /// The line of that `cs` (the `centreline` line for a `-cs` option);
  /// null when there is none.
  final int? csLineNumber;

  /// The fixed stations, each at the line of its `fix`. Never empty.
  final List<THStationIndexEntry> fixedStations;

  THFixedStationGroup({
    required this.centreline,
    required this.cs,
    required this.csLineNumber,
    required this.fixedStations,
  }) : assert(fixedStations.isNotEmpty);

  /// The line of the group's first `fix`.
  int get firstFixLineNumber => fixedStations.first.lineNumber;
}

enum THLocationCsKind {
  /// A top-level `cs` of a configuration file: Therion's output system.
  output,

  /// A `cs` line of a configuration file's `layout` block.
  layout,

  /// A `cs` line of a `surface` block.
  surface,

  /// The `-cs` option of an `import` line.
  import,
}

/// A coordinate system set outside a centreline.
class THLocationCs {
  final THLocationCsKind kind;

  final String system;

  /// The canonical path of the file holding the line.
  final String filePath;

  final int lineNumber;

  const THLocationCs({
    required this.kind,
    required this.system,
    required this.filePath,
    required this.lineNumber,
  });
}

/// The project's stations and location data, built from its parsed tree by
/// `THStationIndexAux.build`.
class THStationIndex {
  /// Every station, once, at its first definition, in project order.
  final List<THStationIndexEntry> stations;

  final List<THFixedStationGroup> fixedStationGroups;

  /// The configuration files' top-level `cs` lines, in order. Therion uses
  /// the last one.
  final List<THLocationCs> outputCsLines;

  /// `cs` of layouts, surfaces and imports.
  final List<THLocationCs> otherLocationCs;

  final Map<String, THStationIndexEntry> _stationsByFullName;

  THStationIndex({
    required this.stations,
    required this.fixedStationGroups,
    required this.outputCsLines,
    required this.otherLocationCs,
  }) : _stationsByFullName = <String, THStationIndexEntry>{
         for (final THStationIndexEntry station in stations)
           station.fullName: station,
       };

  /// An index without anything, as for no open project.
  THStationIndex.empty()
    : this(
        stations: const <THStationIndexEntry>[],
        fixedStationGroups: const <THFixedStationGroup>[],
        outputCsLines: const <THLocationCs>[],
        otherLocationCs: const <THLocationCs>[],
      );

  /// The station whose full name is [fullName], or null.
  THStationIndexEntry? stationByFullName(String fullName) =>
      _stationsByFullName[fullName];
}
