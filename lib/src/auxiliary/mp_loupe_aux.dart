// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Geometry of the zoom loupe, the small window over the drawing area with a
/// magnified view centered on the mouse cursor. Every position is in the
/// drawing area's (the canvas widget's) local coordinates.
class MPLoupeAux {
  /// The loupe's usual place: the bottom left corner of the drawing area.
  static Rect defaultRect(Size screenSize) {
    return Rect.fromLTWH(
      mpLoupeMargin,
      screenSize.height - mpLoupeMargin - mpLoupeSize,
      mpLoupeSize,
      mpLoupeSize,
    );
  }

  /// The place the loupe moves to when the cursor gets close to its usual
  /// place: the bottom edge, left of the bottom right action buttons.
  static Rect alternateRect(Size screenSize) {
    return Rect.fromLTWH(
      screenSize.width - mpLoupeRightClearance - mpLoupeSize,
      screenSize.height - mpLoupeMargin - mpLoupeSize,
      mpLoupeSize,
      mpLoupeSize,
    );
  }

  static Rect rect({required Size screenSize, required bool isAlternate}) {
    return isAlternate ? alternateRect(screenSize) : defaultRect(screenSize);
  }

  /// Whether the loupe is at its alternate place after the cursor moved to
  /// [focus]: it leaves the place it is at when the cursor comes within
  /// [mpLoupeAvoidanceMargin] of it, and otherwise stays.
  static bool nextIsAlternate({
    required bool isAlternate,
    required Offset focus,
    required Size screenSize,
  }) {
    final Rect currentRect = rect(
      screenSize: screenSize,
      isAlternate: isAlternate,
    ).inflate(mpLoupeAvoidanceMargin);

    return currentRect.contains(focus) ? !isAlternate : isAlternate;
  }

  /// Whether the drawing area is big enough for the loupe.
  static bool isScreenBigEnough(Size screenSize) {
    final double minimumSize = mpLoupeSize * mpLoupeMinScreenSizeFactor;

    return (screenSize.width >= minimumSize) &&
        (screenSize.height >= minimumSize);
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
