// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';

/// Ports `a_pillar_SBE` (`pillar_main_SBE`): the area filled with
/// `uSBE.mp`'s orange, a white band along the inside of its outline, and the
/// outline in orange, `PenA`.
///
/// Therion draws the band as a `0.3u` white tick every `0.01u` along the
/// outline, `PenA`, on the outline's left. Mapiah draws one white stroke
/// along the outline instead, as wide as the ticks reach on each side
/// (`0.3u` plus `PenA`'s round end), clipped to the area: it looks the same,
/// costs one stroke instead of thousands, and is always inside the area,
/// whichever way the outline runs.
class MPPillarSBEAreaPainter extends MPTherionAreaPainter {
  const MPPillarSBEAreaPainter();

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    final double u = symbolUnit.areaCanvasValue;
    final Paint orange = Paint()..color = THPaint.thColorTherionSBEOrange;

    canvas
      ..drawPath(path, Paint.from(orange)..style = PaintingStyle.fill)
      ..save()
      ..clipPath(path)
      ..drawPath(
        path,
        Paint()
          ..color = THPaint.thPaintWhiteBackground.color
          ..style = PaintingStyle.stroke
          ..strokeWidth =
              (mpTherionSBEPillarBandUnits + (mpTherionPenA / 2)) * 2 * u,
      )
      ..restore()
      ..drawPath(path, mpSBELinePen(orange, mpTherionPenA, u));
  }
}
