// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:typed_data';
import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pillar_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_area_shapes.dart';

/// Ports `a_pillarwithcurtains_SBE`: a pillar ([MPPillarSBEAreaPainter])
/// with a small curtain, [MPTherionSBEAreaShapes.curtain], at the middle of
/// every `0.5u` of its outline, hanging into the area, in `uSBE.mp`'s
/// orange, `PenD`.
///
/// Therion hangs the curtains on the outline's left, the inside of a
/// counterclockwise outline. Like the pillar's band, Mapiah always hangs
/// them inside the area: it walks a clockwise outline from its end.
class MPPillarWithCurtainsSBEAreaPainter extends MPPillarSBEAreaPainter {
  const MPPillarWithCurtainsSBEAreaPainter();

  /// The curtain `rotated 180`, as the macro turns it before rotating it to
  /// the outline: it then hangs from the outline to its left.
  static final Path _curtainToTheLeft = MPTherionSBEAreaShapes.curtain
      .transform(
        Float64List.fromList(<double>[
          -1, 0, 0, 0, //
          0, -1, 0, 0, //
          0, 0, 1, 0, //
          0, 0, 0, 1,
        ]),
      );

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    super.paint(canvas: canvas, path: path, symbolUnit: symbolUnit);

    final double u = symbolUnit.areaCanvasValue;
    final Path curtains = Path();

    for (final MPSBELineWalker forward in MPSBELineWalker.walkersFor(
      path,
      isReversed: false,
    )) {
      final MPSBELineWalker walker = forward.isCounterclockwise
          ? forward
          : MPSBELineWalker(forward.metric, isReversed: true);

      walker.forEachElement(
        step: mpTherionSBECurtainElementUnits * u,
        visit: (double cursor, double size) {
          final MPSBELineSample? middle = walker.sample(cursor + (size / 2));

          if (middle != null) {
            curtains.addPath(
              MPSBELineDecorator.placeCurve(_curtainToTheLeft, middle, u),
              Offset.zero,
            );
          }
        },
      );
    }

    canvas.drawPath(
      curtains,
      mpSBELinePen(
        Paint()..color = THPaint.thColorTherionSBEOrange,
        mpTherionPenD,
        u,
      ),
    );
  }
}
