// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';

/// Ports `l_joint_SBE`: in every `1u` element, the line from 3/22 to 10/22
/// and from 16/22 to 19/22, `PenC`.
class MPJointSBELineDecorator extends MPSBELineDecorator {
  const MPJointSBELineDecorator();

  @override
  void decorateContour({
    required Canvas canvas,
    required MPSBELineWalker walker,
    required Paint color,
    required double u,
  }) {
    final Path marks = Path();

    walker.forEachElement(
      step: mpTherionSBEJointElementUnits * u,
      visit: (double cursor, double size) {
        marks
          ..addPath(
            walker.subpath(cursor + (size * 3 / 22), cursor + (size * 10 / 22)),
            Offset.zero,
          )
          ..addPath(
            walker.subpath(
              cursor + (size * 16 / 22),
              cursor + (size * 19 / 22),
            ),
            Offset.zero,
          );
      },
    );

    canvas.drawPath(marks, mpSBELinePen(color, mpTherionPenC, u));
  }
}
