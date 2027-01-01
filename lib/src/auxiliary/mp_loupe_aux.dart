// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:material_ui/material_ui.dart';

/// Geometry of the zoom loupe, the small window over the drawing area with a
/// magnified view centered on the mouse cursor. Every position is in the
/// drawing area's (the canvas widget's) local coordinates.
class MPLoupeAux {
  /// The loupe's place. Without a [fraction], its default place: the bottom
  /// left corner of the drawing area, above the scrap scale bar. With one,
  /// where the user dragged it: the fractions of the free room left of and
  /// above the loupe (see [freeRoom]). Either way it doesn't move while the
  /// cursor moves, and it's kept inside the drawing area.
  static Rect rect(Size screenSize, {Offset? fraction}) {
    if (fraction == null) {
      return clampRect(
        Rect.fromLTWH(
          mpLoupeMargin,
          screenSize.height - mpLoupeBottomMargin - mpLoupeSize,
          mpLoupeSize,
          mpLoupeSize,
        ),
        screenSize,
      );
    }

    final Size room = freeRoom(screenSize);

    return Rect.fromLTWH(
      fraction.dx * room.width,
      mpLoupeGripHeight + (fraction.dy * room.height),
      mpLoupeSize,
      mpLoupeSize,
    );
  }

  /// How far the loupe can move in each direction: the drawing area less the
  /// loupe and, above it, its grip.
  static Size freeRoom(Size screenSize) {
    return Size(
      max(0, screenSize.width - mpLoupeSize),
      max(0, screenSize.height - mpLoupeSize - mpLoupeGripHeight),
    );
  }

  /// The fractions of the free room that place the loupe at [loupeRect]: the
  /// inverse of [rect]. A direction with no free room gives 0.
  static Offset fractionFor(Rect loupeRect, Size screenSize) {
    final Size room = freeRoom(screenSize);
    final double x = (room.width > 0) ? loupeRect.left / room.width : 0;
    final double y = (room.height > 0)
        ? (loupeRect.top - mpLoupeGripHeight) / room.height
        : 0;

    return Offset(x.clamp(0, 1), y.clamp(0, 1));
  }

  /// [loupeRect] moved, if needed, so the loupe and its grip are inside the
  /// drawing area.
  static Rect clampRect(Rect loupeRect, Size screenSize) {
    final Size room = freeRoom(screenSize);
    final double left = loupeRect.left.clamp(0, room.width);
    final double top = loupeRect.top.clamp(
      mpLoupeGripHeight,
      mpLoupeGripHeight + room.height,
    );

    return Rect.fromLTWH(left, top, mpLoupeSize, mpLoupeSize);
  }

  /// The grip that drags the loupe: a tab centered on its top edge, above it.
  static Rect gripRect(Rect loupeRect) {
    return Rect.fromLTWH(
      loupeRect.center.dx - (mpLoupeGripWidth / 2),
      loupeRect.top - mpLoupeGripHeight,
      mpLoupeGripWidth,
      mpLoupeGripHeight,
    );
  }

  /// Reads a position stored as `"x,y"` fractions, each clamped to 0..1, or
  /// null when [value] is empty or doesn't parse.
  static Offset? parsePosition(String value) {
    final List<String> parts = value.split(mpLoupePositionSeparator);

    if (parts.length != 2) {
      return null;
    }

    final double? x = double.tryParse(parts[0].trim());
    final double? y = double.tryParse(parts[1].trim());

    if ((x == null) || (y == null) || !x.isFinite || !y.isFinite) {
      return null;
    }

    return Offset(x.clamp(0, 1), y.clamp(0, 1));
  }

  /// The `"x,y"` text [parsePosition] reads.
  static String formatPosition(Offset fraction) {
    return '${fraction.dx}$mpLoupePositionSeparator${fraction.dy}';
  }

  /// Whether the drawing area is big enough for the loupe.
  static bool isScreenBigEnough(Size screenSize) {
    final double minimumSize = mpLoupeSize * mpLoupeMinScreenSizeFactor;

    return (screenSize.width >= minimumSize) &&
        (screenSize.height >= minimumSize);
  }

  /// What the loupe shows: the inverse of [contentTransform].
  static MPMagnifiedArea magnifiedArea({
    required Offset focus,
    required double magnification,
  }) {
    return MPMagnifiedArea(
      screenRect: Rect.fromCenter(
        center: focus,
        width: mpLoupeSize / magnification,
        height: mpLoupeSize / magnification,
      ),
      magnification: magnification,
    );
  }

  /// The transform from the drawing area's coordinates to the loupe's: the
  /// drawing magnified by [magnification] around [focus], which lands at the
  /// loupe's center.
  static Matrix4 contentTransform({
    required Offset focus,
    required double magnification,
  }) {
    const double halfSize = mpLoupeSize / 2;

    return Matrix4.identity()
      ..translateByDouble(halfSize, halfSize, 0, 1)
      ..scaleByDouble(magnification, magnification, 1, 1)
      ..translateByDouble(-focus.dx, -focus.dy, 0, 1);
  }
}
