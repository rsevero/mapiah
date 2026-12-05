// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_pitchimney_SBE`: in every `0.5u` element, the line from 1/6 to
/// 5/6 and ticks on its left at 2/6 (`0.1u`), 3/6 (`0.175u`) and 4/6
/// (`0.1u`), all `PenD`.
class MPPitChimneySBELineDecorator extends MPSBELineDecorator {
  const MPPitChimneySBELineDecorator();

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
        final double smallTick = mpTherionSBESideTickUnits * u;

        marks.addPath(
          walker.subpath(cursor + (size / 6), cursor + (size * 5 / 6)),
          Offset.zero,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 2 / 6)),
          smallTick,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 3 / 6)),
          mpTherionSBEPitChimneyLongTickUnits * u,
        );
        MPSBELineDecorator.addSideTick(
          marks,
          walker.sample(cursor + (size * 4 / 6)),
          smallTick,
        );
      },
    );

    canvas.drawPath(marks, mpSBELinePen(color, mpTherionPenD, u));
  }
}
