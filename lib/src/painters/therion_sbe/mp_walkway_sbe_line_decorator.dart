// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_walkway_SBE`: in every `0.2u` element, two straight dashes from
/// 1/5 to 4/5, `0.1u` to each side of the line, `PenD`.
class MPWalkwaySBELineDecorator extends MPSBELineDecorator {
  const MPWalkwaySBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path dashes = Path();
    final double offset = mpTherionSBEWalkwayOffsetUnits * u;

    walker.forEachElement(
      step: mpTherionSBEWalkwayElementUnits * u,
      visit: (double cursor, double size) {
        final MPSBELineSample? start = walker.sample(cursor + (size / 5));
        final MPSBELineSample? end = walker.sample(cursor + (size * 4 / 5));

        if ((start == null) || (end == null)) {
          return;
        }

        MPSBELineDecorator.addSegment(
          dashes,
          start.position + (start.left * offset),
          end.position + (end.left * offset),
        );
        MPSBELineDecorator.addSegment(
          dashes,
          start.position - (start.left * offset),
          end.position - (end.left * offset),
        );
      },
    );

    canvas.drawPath(dashes, mpSBELinePen(color, mpTherionPenD, u));
  }
}
