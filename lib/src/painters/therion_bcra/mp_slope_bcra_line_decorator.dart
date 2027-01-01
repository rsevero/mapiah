// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_slope_walker.dart';

/// Ports `l_slope_BCRA`: `l_slope_SKBB` with a filled triangle in place of
/// every other tick and nothing in place of the rest. Each triangle's base
/// lies on the path, `mojkrok / 2.5` to each side of its mark, and its apex
/// is the mark's full length away. [MPTherionSlopeWalker] places the marks.
///
/// Unlike `l_slope_SKBB`, the macro never strokes the path itself, whatever
/// the line's `-border` option says.
class MPSlopeBCRALineDecorator extends MPLineDecorator {
  const MPSlopeBCRALineDecorator();

  @override
  bool get drawsUpToLSize => true;

  /// The triangles `l_slope_BCRA` fills for [samples].
  static Path trianglesFor(MPTherionSlopeSamples samples) {
    final Path triangles = Path();
    final double halfBase = samples.step / mpTherionSlopeBCRABaseDivisor;

    for (final MPTherionSlopeSample sample in samples.samples) {
      if (!sample.isShort) {
        continue;
      }

      // `dir(a+90)`: the mark's direction turned a quarter counterclockwise.
      final Offset side =
          Offset(-sample.direction.dy, sample.direction.dx) * halfBase;
      final Offset left = sample.position + side;
      final Offset apex = sample.position + (sample.direction * sample.length);
      final Offset right = sample.position - side;

      triangles
        ..moveTo(left.dx, left.dy)
        ..lineTo(apex.dx, apex.dy)
        ..lineTo(right.dx, right.dy)
        ..close();
    }

    return triangles;
  }

  @override
  void decorate({
    required Canvas canvas,
    required Path path,
    required Paint color,
    required MPSymbolUnit symbolUnit,
    required bool isReversed,
    int mpID = 0,
    List<THLinePainterLineSegment>? lineSegments,
    bool showBorder = false,
    THOptionChoicesArrowPositionType arrowHead =
        THOptionChoicesArrowPositionType.end,
  }) {
    final MPTherionSlopeSamples? samples = MPTherionSlopeWalker.walk(
      path: path,
      u: symbolUnit.canvasValue,
      isReversed: isReversed,
      lineSegments: lineSegments,
    );

    if (samples == null) {
      return;
    }

    canvas.drawPath(
      trianglesFor(samples),
      Paint.from(color)..style = PaintingStyle.fill,
    );
  }
}
