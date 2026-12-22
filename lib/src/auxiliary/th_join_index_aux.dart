// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';

/// Builds the [THJoinIndex] of a project. See
/// `docs/plans/2026-12-22-join-command.md`, phase 2.
class THJoinIndexAux {
  const THJoinIndexAux._();

  static const String _projectionPartSeparator = ':';

  /// The index of the project whose tree starts at [root], with the content
  /// [th2FileOf] gives for each of its `.th2` files, null for one that
  /// couldn't be read. A point or line without an id is listed only when
  /// [newTHIDs] has one for it.
  static THJoinIndex build({
    required THProjectNode? root,
    required TH2File? Function(TH2FileNode node) th2FileOf,
    Map<THElement, String> newTHIDs = const <THElement, String>{},
  }) {
    final List<THJoinObject> objects = <THJoinObject>[];
    final List<String> unreadablePaths = <String>[];
    final Set<THProjectNode> visited = Set<THProjectNode>.identity();

    void visit(THProjectNode node) {
      if (!visited.add(node)) {
        return;
      }

      if (node is TH2FileNode) {
        final TH2File? th2File = th2FileOf(node);

        if (th2File == null) {
          unreadablePaths.add(node.absolutePath);
        } else {
          _addTH2Objects(objects, node, th2File, newTHIDs);
        }
      } else if ((node is THScrapNode) && !node.isFromTH2File) {
        objects.add(_inlineScrap(node));
      }

      node.children.forEach(visit);
    }

    if (root != null) {
      visit(root);
    }

    return THJoinIndex(objects: objects, unreadablePaths: unreadablePaths);
  }

  /// A scrap written in a `.th` file, whose options and contents Mapiah
  /// doesn't read.
  static THJoinObject _inlineScrap(THScrapNode node) => THJoinObject(
    type: THElementType.scrap,
    name: node.scrapId,
    fullName: THStationIndexAux.fullName(
      node.scrapId,
      THStationIndexAux.namespaceOf(node),
    ),
    node: node,
    filePath: node.sourceFilePath,
    scrapID: node.scrapId,
    projection: null,
    isScrapFlipped: false,
    line: null,
    mpID: null,
  );

  static void _addTH2Objects(
    List<THJoinObject> objects,
    TH2FileNode node,
    TH2File th2File,
    Map<THElement, String> newTHIDs,
  ) {
    final List<String> namespace = THStationIndexAux.namespaceOf(node);
    final String filePath = THProjectPathResolver.canonicalize(
      node.absolutePath,
    );

    for (final int scrapMPID in th2File.scrapMPIDs) {
      final THScrap scrap = th2File.scrapByMPID(scrapMPID);
      final String projection = projectionOf(scrap);
      final bool isScrapFlipped = _isFlipped(scrap);

      void add(THElement element, String name, THJoinLine? line) => objects.add(
        THJoinObject(
          type: element.elementType,
          name: name,
          fullName: THStationIndexAux.fullName(name, namespace),
          node: node,
          filePath: filePath,
          scrapID: scrap.thID,
          projection: projection,
          isScrapFlipped: isScrapFlipped,
          line: line,
          mpID: element.mpID,
          isNewID: newTHIDs.containsKey(element),
        ),
      );

      add(scrap, scrap.thID, null);

      for (final int childMPID in scrap.childrenMPIDs) {
        final THElement element = th2File.elementByMPID(childMPID);
        final String? name =
            MPCommandOptionAux.getID(element) ?? newTHIDs[element];

        if (name == null) {
          continue;
        }

        if (element is THPoint) {
          add(element, name, null);
        } else if (element is THLine) {
          final THJoinLine? line = _lineOf(element, th2File);

          if (line != null) {
            add(element, name, line);
          }
        }
      }
    }
  }

  /// The names the `mark` options of a line's [points] give them.
  static List<String> marksOf(List<THLineSegment> points) => <String>[
    for (final THLineSegment point in points)
      if (point.hasOption(THCommandOptionType.mark))
        (point.getOption(THCommandOptionType.mark)! as THMarkCommandOption)
            .mark,
  ];

  /// [line]'s details; null for a line without points, which has no end to
  /// join.
  static THJoinLine? _lineOf(THLine line, TH2File th2File) {
    final List<THLineSegment> points = line.getLineSegments(th2File);

    if (points.isEmpty) {
      return null;
    }

    return THJoinLine(
      type: line.lineType,
      pointCount: points.length,
      marks: marksOf(points),
      isReversed: MPCommandOptionAux.isReversed(line),
      start: points.first.endPoint.coordinates,
      end: points.last.endPoint.coordinates,
    );
  }

  /// What tells [scrap]'s projection from others, as Therion's
  /// `thdb2d::parse_projection` does: `plan`, `extended:a`,
  /// `elevation::10`.
  static String projectionOf(THScrap scrap) {
    final THCommandOption? option =
        scrap.hasOption(THCommandOptionType.projection)
        ? scrap.getOption(THCommandOptionType.projection)
        : null;

    if (option is! THProjectionCommandOption) {
      return THProjectionModeType.plan.name;
    }

    final String? angle = option.elevationAngle?.toString();

    return <String>[
      option.mode.name,
      if (option.index.isNotEmpty || (angle != null)) option.index,
      ?angle,
    ].join(_projectionPartSeparator);
  }

  static bool _isFlipped(THScrap scrap) {
    final THCommandOption? option = scrap.hasOption(THCommandOptionType.flip)
        ? scrap.getOption(THCommandOptionType.flip)
        : null;

    return (option is THFlipCommandOption) &&
        (option.choice != THOptionChoicesFlipType.none);
  }
}
