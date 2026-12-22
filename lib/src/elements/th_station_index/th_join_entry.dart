// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';

/// An item of a `join` being written: one of the project's objects, or text
/// that names none of them, written as typed.
class THJoinEntry {
  final THJoinObject? object;

  /// The line point: a mark, `end` or an index from 0; null for the nearest
  /// end. Already in the text of a typed item.
  final String? mark;

  final String _typedText;

  const THJoinEntry.known(THJoinObject this.object, {this.mark})
    : _typedText = '';

  THJoinEntry.typed(String text)
    : object = null,
      mark = THJoinItem.parse(text.trim()).mark,
      _typedText = text.trim();

  /// The text of an item that names no object of the project.
  String get typedText => _typedText;

  /// What tells two items apart: the object's full name, or the text typed,
  /// with the line point.
  String get identity {
    final THJoinObject? currentObject = object;

    return (currentObject == null)
        ? _typedText
        : THJoinItem.textOf(currentObject.fullName, mark);
  }
}

/// Why a `join` can't be written: Therion would stop with an error on it, or
/// it would join nothing.
enum THJoinProblem {
  /// Fewer than two items.
  tooFewItems,

  /// The same item twice.
  repeatedItems,

  /// Objects of scraps of different projections.
  mixedProjections,

  /// A scrap together with a point or a line.
  scrapsWithOtherObjects,

  /// More than two scraps.
  tooManyScraps,

  /// A line point on an item that isn't a line.
  markWithoutLine,

  /// A line point the line doesn't have.
  unknownMark,

  /// A `-count` that isn't at least 2.
  invalidCount,
}
