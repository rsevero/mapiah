// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_nzss_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_chimney_NZSS`: a dot every `0.25u` of `adjust_step`, from the
/// line's start to its end, both included, `0.2u` ahead and `0.2u` to the
/// right of the line, `PenC`; then the whole line, `PenB`.
///
/// Each dot is MetaPost's `(0.20u,-0.20u) -- (0.21u,-0.21u)` rotated to the
/// line, a segment `0.014u` long drawn with a round pen, so it reads as a
/// dot.
class MPChimneyNZSSLineDecorator extends MPSBELineDecorator {
  const MPChimneyNZSSLineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final int count = MPSBELineWalker.adjustStepCount(
      walker.length,
      mpTherionNZSSChimneyStepUnits * u,
    );
    final Path dots = Path();

    if (count > 0) {
      final double elementSize = walker.length / count;

      // `forever: ... cas := cas + mojkrok; exitif cas > dlzka + mojkrok/3`
      // draws `count + 1` dots, the last one at the line's end.
      for (int index = 0; index <= count; index++) {
        final MPSBELineSample? sample = walker.sample(index * elementSize);

        if (sample == null) {
          continue;
        }

        MPSBELineDecorator.addSegment(
          dots,
          mpNZSSLinePoint(
            sample,
            mpTherionNZSSChimneyDotStartUnits * u,
            -mpTherionNZSSChimneyDotStartUnits * u,
          ),
          mpNZSSLinePoint(
            sample,
            mpTherionNZSSChimneyDotEndUnits * u,
            -mpTherionNZSSChimneyDotEndUnits * u,
          ),
        );
      }
    }

    canvas
      ..drawPath(dots, mpNZSSLinePen(color, mpTherionPenC, u))
      ..drawPath(
        walker.subpath(0, walker.length),
        mpNZSSLinePen(color, mpTherionPenB, u),
      );
  }
}
