// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';

/// Ports `a_stalagmite_SBE`: the area filled with `uSBE.mp`'s orange.
class MPStalagmiteSBEAreaPainter extends MPTherionAreaPainter {
  const MPStalagmiteSBEAreaPainter();

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    canvas.drawPath(
      path,
      Paint()
        ..color = THPaint.thColorTherionSBEOrange
        ..style = PaintingStyle.fill,
    );
  }
}
