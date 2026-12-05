// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_lowceiling_SBE`: in every `0.5u` element, the line from 1/7 to
/// 6/7 and ticks on its left at 3/7 and 4/7, all `PenD`.
class MPLowCeilingSBELineDecorator extends MPSBELineDecorator {
  const MPLowCeilingSBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path marks = Path();

    walker.forEachElement(
      step: mpTherionSBEShortElementUnits * u,
      visit: (double cursor, double size) {
        final double sideTick = mpTherionSBESideTickUnits * u;

        marks.addPath(
          walker.subpath(cursor + (size / 7), cursor + (size * 6 / 7)),
          Offset.zero,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 3 / 7)),
          sideTick,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 4 / 7)),
          sideTick,
        );
      },
    );

    canvas.drawPath(marks, mpSBELinePen(color, mpTherionPenD, u));
  }
}
