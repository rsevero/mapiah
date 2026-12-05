// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_abyssentrance_SBE`: in every `0.5u` element, the line from 2/8
/// to 6/8, a tick across it at 1/8 and 7/8, and a tick on its left at 4/8,
/// all `PenD`.
class MPAbyssEntranceSBELineDecorator extends MPSBELineDecorator {
  const MPAbyssEntranceSBELineDecorator();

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
        final double crossTick = mpTherionSBECrossTickHalfUnits * u;

        MPSBELineDecorator.addCrossTick(
          marks,
          walker.sample(cursor + (size / 8)),
          crossTick,
        );
        marks.addPath(
          walker.subpath(cursor + (size * 2 / 8), cursor + (size * 6 / 8)),
          Offset.zero,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 4 / 8)),
          mpTherionSBESideTickUnits * u,
        );
        MPSBELineDecorator.addCrossTick(
          marks,
          walker.sample(cursor + (size * 7 / 8)),
          crossTick,
        );
      },
    );

    canvas.drawPath(marks, mpSBELinePen(color, mpTherionPenD, u));
  }
}
