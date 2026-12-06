// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/painters/helpers/mp_symbol_transform.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Faithful Dart ports of Therion's `p_*_BCRA` MetaPost point symbols, all in
/// `thPoint.mp` (Phase 4E). Same conventions as the other sets: unit space,
/// canvas pre-translated and scaled by [MPSymbolTransform], MetaPost's Y-up
/// coordinates negated.
abstract final class MPTherionPointSymbolsBCRA {
  static const Map<
    MPTherionPointSymbol,
    void Function(Canvas, Offset, double, MPTherionSymbolPaint)
  >
  drawMethods = {MPTherionPointSymbol.gradientBCRA: _drawGradientBCRA};

  /// `p_gradient_BCRA`: a filled isosceles triangle `1.4u` tall and `.5u`
  /// wide at its base, pointing up, with no stroke.
  static void _drawGradientBCRA(
    Canvas canvas,
    Offset position,
    double u,
    MPTherionSymbolPaint paint,
  ) {
    final Path triangle = Path()
      ..moveTo(-0.25, 0.7)
      ..lineTo(0, -0.7)
      ..lineTo(0.25, 0.7)
      ..close();

    MPSymbolTransform.draw(
      canvas: canvas,
      position: position,
      rotation: 0.0,
      scale: u,
      drawUnitSymbol: () {
        canvas.drawPath(
          triangle,
          Paint.from(paint.border!)..style = PaintingStyle.fill,
        );
      },
    );
  }
}
