// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_nzss_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_wall_presumed_NZSS`: in every `1.5u` element of `adjust_step`,
/// the line from 1/5 to 4/5, `PenA`, and at the element's middle a V,
/// `(-0.2u,-0.4u)--(0,0)--(0.2u,-0.4u)` rotated to the line: its apex on
/// the line, its arms `0.4u` to the line's right, `PenC`.
class MPWallPresumedNZSSLineDecorator extends MPSBELineDecorator {
  const MPWallPresumedNZSSLineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path dashes = Path();
    final Path vs = Path();
    final double halfWidth = mpTherionNZSSWallPresumedVHalfWidthUnits * u;
    final double depth = mpTherionNZSSWallPresumedVDepthUnits * u;

    walker.forEachElement(
      step: mpTherionNZSSWallPresumedStepUnits * u,
      visit: (double cursor, double size) {
        dashes.addPath(
          walker.subpath(cursor + (size / 5), cursor + (size * 4 / 5)),
          Offset.zero,
        );

        final MPSBELineSample? sample = walker.sample(cursor + (size / 2));

        if (sample == null) {
          return;
        }

        final Offset back = mpNZSSLinePoint(sample, -halfWidth, -depth);
        final Offset ahead = mpNZSSLinePoint(sample, halfWidth, -depth);

        vs
          ..moveTo(back.dx, back.dy)
          ..lineTo(sample.position.dx, sample.position.dy)
          ..lineTo(ahead.dx, ahead.dy);
      },
    );

    canvas
      ..drawPath(dashes, mpNZSSLinePen(color, mpTherionPenA, u))
      ..drawPath(vs, mpNZSSLinePen(color, mpTherionPenC, u));
  }
}
