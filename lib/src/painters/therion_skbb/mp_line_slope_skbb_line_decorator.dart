// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_slope_walker.dart';

/// Ports `l_slope_SKBB`: a row of short perpendicular ticks straddling the
/// path, alternating full-length and one-third-length, spaced roughly
/// `1.4u` apart (half that between a long and its following short tick).
/// The path itself is only stroked when `showBorder` is set — `line slope
/// -border on` — confirmed against a real `therion` run: unlike every
/// other line, a bare `line slope` (no `-border` at all) draws no baseline
/// stroke, despite `border`'s own doc comment claiming "default is on".
///
/// [MPTherionSlopeWalker] places the ticks and documents how each line
/// point's `l-size` and `orientation` shape them.
class MPLineSlopeSKBBLineDecorator extends MPLineDecorator {
  const MPLineSlopeSKBBLineDecorator();

  @override
  bool get drawsUpToLSize => true;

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
    final double u = symbolUnit.canvasValue;
    final MPTherionSlopeSamples? samples = MPTherionSlopeWalker.walk(
      path: path,
      u: u,
      isReversed: isReversed,
      lineSegments: lineSegments,
    );

    if (samples == null) {
      return;
    }

    final Path ticks = Path();

    for (final MPTherionSlopeSample sample in samples.samples) {
      final Offset end =
          sample.position +
          (sample.direction *
              (sample.length * (sample.isShort ? mpTherionSlopeShortTick : 1)));

      ticks
        ..moveTo(sample.position.dx, sample.position.dy)
        ..lineTo(end.dx, end.dy);
    }

    canvas.drawPath(
      ticks,
      Paint.from(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = mpTherionPenD * u,
    );

    if (showBorder) {
      canvas.drawPath(
        path,
        Paint.from(color)
          ..style = PaintingStyle.stroke
          ..strokeWidth = mpTherionPenC * u,
      );
    }
  }
}
