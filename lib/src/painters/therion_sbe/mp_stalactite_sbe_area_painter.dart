// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';

/// Ports `a_stalactite_SBE`: the area filled with `uSBE.mp`'s light orange
/// and outlined in its orange, `PenA`.
class MPStalactiteSBEAreaPainter extends MPTherionAreaPainter {
  const MPStalactiteSBEAreaPainter();

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = THPaint.thColorTherionSBELightOrange
          ..style = PaintingStyle.fill,
      )
      ..drawPath(
        path,
        mpSBELinePen(
          Paint()..color = THPaint.thColorTherionSBEOrange,
          mpTherionPenA,
          symbolUnit.areaCanvasValue,
        ),
      );
  }
}
