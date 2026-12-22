// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/painting.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';

/// What a line has that matters to a `join`.
class THJoinLine {
  final THLineType type;

  /// The line's points, in the order of its file.
  final int pointCount;

  /// The names its `mark` options give its points, in the order of its file.
  final List<String> marks;

  /// Whether it has `-reverse on`.
  final bool isReversed;

  /// Its first and last points as its file has them, in the coordinates of
  /// its scrap.
  final Offset start;

  final Offset end;

  const THJoinLine({
    required this.type,
    required this.pointCount,
    required this.marks,
    required this.isReversed,
    required this.start,
    required this.end,
  });
}

/// A scrap, or a point or line with an id, that a `join` can name. See
/// `docs/plans/2026-12-22-join-command.md`, phase 2.
class THJoinObject {
  final THElementType type;

  /// The object's id.
  final String name;

  /// The id from the top of the project: `name@leaf.….top`, with only the
  /// surveys that make a namespace.
  final String fullName;

  /// The project tree node the object is in, or is: what gives its surveys.
  final THProjectNode node;

  /// The canonical path of the file holding the object.
  final String filePath;

  /// The id of the object's scrap; its own for a scrap.
  final String scrapID;

  /// What tells the scrap's projection from others, as Therion does: its
  /// type, index and angle. Null when Mapiah doesn't know it.
  final String? projection;

  /// Whether the scrap has a `-flip` other than `none`.
  final bool isScrapFlipped;

  /// The line's details; null for scraps and points.
  final THJoinLine? line;

  /// The element in its `.th2` file; null for a scrap written in a `.th`
  /// file.
  final int? mpID;

  /// Whether [name] is an id the object doesn't have yet, given to it once
  /// a `join` names it.
  final bool isNewID;

  const THJoinObject({
    required this.type,
    required this.name,
    required this.fullName,
    required this.node,
    required this.filePath,
    required this.scrapID,
    required this.projection,
    required this.isScrapFlipped,
    required this.line,
    required this.mpID,
    this.isNewID = false,
  });

  bool get isScrap => (type == THElementType.scrap);
}

/// The project's objects a `join` can name, built by `THJoinIndexAux.build`.
class THJoinIndex {
  /// In project order; each scrap comes before its points and lines.
  final List<THJoinObject> objects;

  /// The `.th2` files that couldn't be read, whose objects are missing.
  final List<String> unreadablePaths;

  final Map<String, THJoinObject> _objectsByFullName;

  THJoinIndex({required this.objects, this.unreadablePaths = const <String>[]})
    : _objectsByFullName = <String, THJoinObject>{
        for (final THJoinObject object in objects.reversed)
          object.fullName: object,
      };

  /// The first object whose full name is [fullName], or null.
  THJoinObject? objectByFullName(String fullName) =>
      _objectsByFullName[fullName];
}
