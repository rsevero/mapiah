// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_line_curves.dart';

/// Ports `l_rimstonedam_SBE`: at the middle of every `0.9u` element, the
/// fixed wave [MPTherionSBELineCurves.rimstoneDam], `PenC`.
class MPRimstoneDamSBELineDecorator extends MPSBELineDecorator {
  const MPRimstoneDamSBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path waves = Path();

    walker.forEachElement(
      step: mpTherionSBERimstoneElementUnits * u,
      visit: (double cursor, double size) {
        final MPSBELineSample? middle = walker.sample(cursor + (size / 2));

        if (middle != null) {
          waves.addPath(
            MPSBELineDecorator.placeCurve(
              MPTherionSBELineCurves.rimstoneDam,
              middle,
              u,
            ),
            Offset.zero,
          );
        }
      },
    );

    canvas.drawPath(waves, mpSBELinePen(color, mpTherionPenC, u));
  }
}
