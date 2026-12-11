// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// Geometry of the zoom loupe, the small window over the drawing area with a
/// magnified view centered on the mouse cursor. Every position is in the
/// drawing area's (the canvas widget's) local coordinates.
class MPLoupeAux {
  /// The loupe's place: the bottom left corner of the drawing area, above
  /// the scrap scale bar. It doesn't move while the cursor moves.
  static Rect rect(Size screenSize) {
    return Rect.fromLTWH(
      mpLoupeMargin,
      screenSize.height - mpLoupeBottomMargin - mpLoupeSize,
      mpLoupeSize,
      mpLoupeSize,
    );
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
