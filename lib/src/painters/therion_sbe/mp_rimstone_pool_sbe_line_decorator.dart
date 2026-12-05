// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_line_curves.dart';

/// Ports `l_rimstonepool_SBE`: at the middle of every `0.9u` element, the
/// fill between its wave and a straight line,
/// [MPTherionSBELineCurves.rimstonePoolFill], and the wave itself,
/// [MPTherionSBELineCurves.rimstonePoolWave], `PenC`.
class MPRimstonePoolSBELineDecorator extends MPSBELineDecorator {
  const MPRimstonePoolSBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path fills = Path();
    final Path waves = Path();

    walker.forEachElement(
      step: mpTherionSBERimstoneElementUnits * u,
      visit: (double cursor, double size) {
        final MPSBELineSample? middle = walker.sample(cursor + (size / 2));

        if (middle == null) {
          return;
        }

        fills.addPath(
          MPSBELineDecorator.placeCurve(
            MPTherionSBELineCurves.rimstonePoolFill,
            middle,
            u,
          ),
          Offset.zero,
        );
        waves.addPath(
          MPSBELineDecorator.placeCurve(
            MPTherionSBELineCurves.rimstonePoolWave,
            middle,
            u,
          ),
          Offset.zero,
        );
      },
    );

    canvas
      ..drawPath(fills, Paint.from(color)..style = PaintingStyle.fill)
      ..drawPath(waves, mpSBELinePen(color, mpTherionPenC, u));
  }
}
