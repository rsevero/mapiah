// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:material_ui/material_ui.dart';

class MPPainterAux {
  /// The interior color of the TH2 canvas: white, like Therion's paper,
  /// under every Therion visualization method, since their symbols use
  /// Therion's own colors (mostly black); under
  /// [MPTH2EditVisualizationMethod.mapiahPlaceholder], black when
  /// [brightness] is dark. Element-type previews use it too, so they show
  /// elements on the same background as the canvas.
  static Color canvasInteriorColor(
    Brightness brightness,
    MPTH2EditVisualizationMethod visualizationMethod,
  ) {
    if (visualizationMethod != MPTH2EditVisualizationMethod.mapiahPlaceholder) {
      return Colors.white;
    }

    return (brightness == Brightness.dark) ? Colors.black : Colors.white;
  }

  static Path buildCompassPath({
    required Offset center,
    required double azimuth,
    required double arrowLength,
  }) {
    final double arrowBodyHalfWidth =
        (mpCompassArrowScreenBodyWidth * mpCompassArrowBodyWidthFactor) / 2;
    final double arrowSide =
        mpCompassArrowHeadReferenceLengthOnScreen * mpCompassArrowSideFactor;
    final double arrowSideInsetFromTip =
        mpCompassArrowHeadReferenceLengthOnScreen *
        mpCompassArrowBaseLengthFactor;
    final double arrowTipBaseInsetFromTip =
        mpCompassArrowHeadReferenceLengthOnScreen * mpCompassArrowTipBaseFactor;
    final Offset arrowTip = Offset(0, arrowLength);
    final Offset arrowTipBase = Offset(
      0,
      arrowTip.dy - arrowTipBaseInsetFromTip,
    );
    final Offset arrowSide1 = Offset(
      -arrowSide,
      arrowTip.dy - arrowSideInsetFromTip,
    );
    final Offset arrowSide2 = Offset(
      arrowSide,
      arrowTip.dy - arrowSideInsetFromTip,
    );
    final double azimuthRadians = azimuth * mp1DegreeInRads;
    final double cosAzimuth = math.cos(azimuthRadians);
    final double sinAzimuth = math.sin(azimuthRadians);

    Offset rotateAndTranslate(Offset point) {
      final double rotatedX = (point.dx * cosAzimuth) + (point.dy * sinAzimuth);
      final double rotatedY =
          (-point.dx * sinAzimuth) + (point.dy * cosAzimuth);

      return Offset(rotatedX + center.dx, rotatedY + center.dy);
    }

    final Offset bodyPoint1 = rotateAndTranslate(
      Offset(-arrowBodyHalfWidth, 0),
    );
    final Offset bodyPoint2 = rotateAndTranslate(
      Offset(-arrowBodyHalfWidth, arrowTipBase.dy),
    );
    final Offset bodyPoint3 = rotateAndTranslate(
      Offset(arrowBodyHalfWidth, arrowTipBase.dy),
    );
    final Offset bodyPoint4 = rotateAndTranslate(Offset(arrowBodyHalfWidth, 0));
    final Offset headPoint1 = rotateAndTranslate(arrowTip);
    final Offset headPoint2 = rotateAndTranslate(arrowSide1);
    final Offset headPoint3 = rotateAndTranslate(arrowSide2);

    return Path()
      ..moveTo(bodyPoint2.dx, bodyPoint2.dy)
      ..lineTo(bodyPoint1.dx, bodyPoint1.dy)
      ..lineTo(bodyPoint4.dx, bodyPoint4.dy)
      ..lineTo(bodyPoint3.dx, bodyPoint3.dy)
      ..lineTo(headPoint3.dx, headPoint3.dy)
      ..lineTo(headPoint1.dx, headPoint1.dy)
      ..lineTo(headPoint2.dx, headPoint2.dy)
      ..close();
  }
}
