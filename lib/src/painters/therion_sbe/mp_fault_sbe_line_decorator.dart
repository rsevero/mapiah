// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_fault_SBE`: the whole line in `PenA`; then, `0.2u` to its left
/// in `PenC`, in every `0.5u` element but the first a straight segment from
/// 1/8 to 5/8, and in every element a short dash along the line at 7/8.
class MPFaultSBELineDecorator extends MPSBELineDecorator {
  const MPFaultSBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    canvas.drawPath(
      walker.subpath(0, walker.length),
      mpSBELinePen(color, mpTherionPenA, u),
    );

    final Path marks = Path();
    final double offset = mpTherionSBEFaultOffsetUnits * u;
    final double dotHalf = mpTherionSBEFaultDotHalfUnits * u;

    walker.forEachElement(
      step: mpTherionSBEShortElementUnits * u,
      visit: (double cursor, double size) {
        if (cursor > 0) {
          final MPSBELineSample? start = walker.sample(cursor + (size / 8));
          final MPSBELineSample? end = walker.sample(cursor + (size * 5 / 8));

          if ((start != null) && (end != null)) {
            MPSBELineDecorator.addSegment(
              marks,
              start.position + (start.left * offset),
              end.position + (end.left * offset),
            );
          }
        }

        final MPSBELineSample? dot = walker.sample(cursor + (size * 7 / 8));

        if (dot != null) {
          final Offset center = dot.position + (dot.left * offset);

          MPSBELineDecorator.addSegment(
            marks,
            center + (dot.direction * dotHalf),
            center - (dot.direction * dotHalf),
          );
        }
      },
    );

    canvas.drawPath(marks, mpSBELinePen(color, mpTherionPenC, u));
  }
}
