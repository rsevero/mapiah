// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';

class XVIShot {
  final THPositionPart start;
  final THPositionPart end;

  /// The corners of the passage's outline, in the order Therion writes them:
  /// left of the start, left of the end, right of the end and right of the
  /// start (up and down instead of left and right in elevations). Empty when
  /// the shot has no passage dimensions.
  final List<THPositionPart> outline;

  static const ListEquality<THPositionPart> _outlineEquality =
      ListEquality<THPositionPart>();

  XVIShot({required this.start, required this.end, this.outline = const []});

  /// Returns a map representation of this XVIShot instance
  Map<String, dynamic> toMap() {
    return {
      'start': start.toMap(),
      'end': end.toMap(),
      'outline': outline.map((corner) => corner.toMap()).toList(),
    };
  }

  /// Creates an XVIShot instance from a map
  static XVIShot fromMap(Map<String, dynamic> map) {
    return XVIShot(
      start: THPositionPart.fromMap(map['start']),
      end: THPositionPart.fromMap(map['end']),
      outline: map['outline'] != null
          ? (map['outline'] as List<dynamic>)
                .map((corner) => THPositionPart.fromMap(corner))
                .toList()
          : const [],
    );
  }

  /// Creates an XVIShot instance from a JSON string
  static XVIShot fromJson(String source) => fromMap(jsonDecode(source));

  /// Returns a JSON string representation of this XVIShot instance
  String toJson() => jsonEncode(toMap());

  /// Creates a copy of this XVIShot with the given fields replaced with new values
  XVIShot copyWith({
    THPositionPart? start,
    THPositionPart? end,
    List<THPositionPart>? outline,
  }) {
    return XVIShot(
      start: start ?? this.start,
      end: end ?? this.end,
      outline: outline ?? this.outline,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      ((other is XVIShot) &&
          (start == other.start) &&
          (end == other.end) &&
          _outlineEquality.equals(outline, other.outline));

  @override
  int get hashCode => Object.hash(start, end, _outlineEquality.hash(outline));
}
