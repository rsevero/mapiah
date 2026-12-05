// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';

/// Ports `a_stalactitestalagmite_SBE`: the area's bounding box is split by
/// its diagonal from the upper-left to the lower-right corner; the area is
/// filled with `uSBE.mp`'s orange below the diagonal (the stalagmite) and
/// its light orange above it (the stalactite), and outlined in orange,
/// `PenA`.
///
/// The macro also calls `thclean`, but the two fills together cover the
/// whole area, so there's nothing left for it to clean.
class MPStalactiteStalagmiteSBEAreaPainter extends MPTherionAreaPainter {
  const MPStalactiteStalagmiteSBEAreaPainter();

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    final Rect bounds = path.getBounds();

    // Y points up: `ulcorner` is (left, bottom) in Flutter's Rect terms.
    final Path lowerTriangle = Path()
      ..moveTo(bounds.left, bounds.bottom)
      ..lineTo(bounds.left, bounds.top)
      ..lineTo(bounds.right, bounds.top)
      ..close();
    final Path upperTriangle = Path()
      ..moveTo(bounds.left, bounds.bottom)
      ..lineTo(bounds.right, bounds.bottom)
      ..lineTo(bounds.right, bounds.top)
      ..close();

    canvas
      ..save()
      ..clipPath(lowerTriangle)
      ..drawPath(
        path,
        Paint()
          ..color = THPaint.thColorTherionSBEOrange
          ..style = PaintingStyle.fill,
      )
      ..restore()
      ..save()
      ..clipPath(upperTriangle)
      ..drawPath(
        path,
        Paint()
          ..color = THPaint.thColorTherionSBELightOrange
          ..style = PaintingStyle.fill,
      )
      ..restore()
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
