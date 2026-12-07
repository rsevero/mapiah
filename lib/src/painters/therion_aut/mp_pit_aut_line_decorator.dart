// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/helpers/mp_adjust_step_aux.dart';

/// Ports `l_pit_AUT` (`l_overhang_AUT` is `let`-aliased straight to the
/// same macro, so [MPPitAUTLineDecorator] is shared by both `pit` and
/// `overhang`): along the line, every `symsize` (`adjust_step(len, 0.5u)`),
/// a triangle whose base is the middle half of the step and whose apex is
/// `symsize/2` to the line's left of the step's centre, then the line
/// itself in `PenC`. From an `ATTR__height` (the line's `-height`) of 10
/// the triangles are filled; below it, and for a line with no `-height`
/// (Therion's `-1`), they are blanked out and their two sides drawn.
class MPPitAUTLineDecorator extends MPLineDecorator {
  /// Whether the triangles are filled: the line's height is at least 10.
  final bool filled;

  const MPPitAUTLineDecorator({this.filled = false});

  @override
  MPLineDecorator forLineHeight(double? height) =>
      MPPitAUTLineDecorator(filled: (height != null) && (height >= 10));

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
    final Paint pen = Paint.from(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = mpTherionPenC * u;
    final Paint fill = Paint.from(color)..style = PaintingStyle.fill;
    final Paint clean = Paint()
      ..color = THPaint.thPaintWhiteBackground.color
      ..style = PaintingStyle.fill;
    final double sideSign = isReversed ? -1.0 : 1.0;

    for (final PathMetric metric in path.computeMetrics()) {
      final double length = metric.length;
      final int count = MPAdjustStepAux.count(length, 0.5 * u);

      if (count == 0) {
        continue;
      }

      final double symSize = length / count;
      final double triangleWidth = symSize / 2;

      for (int index = 0; index < count; index++) {
        final double d1 = (symSize * index) + ((symSize - triangleWidth) / 2);
        final double d2 = d1 + triangleWidth;
        final Tangent? middle = metric.getTangentForOffset((d1 + d2) / 2);
        final Tangent? start = metric.getTangentForOffset(d1);
        final Tangent? end = metric.getTangentForOffset(d2);

        if ((middle == null) || (start == null) || (end == null)) {
          continue;
        }

        final Offset direction = middle.vector / middle.vector.distance;
        final Offset apex =
            middle.position +
            (Offset(-direction.dy, direction.dx) * (sideSign * symSize / 2));
        final Path triangle = metric.extractPath(d1, d2)
          ..lineTo(apex.dx, apex.dy)
          ..close();

        if (filled) {
          canvas.drawPath(triangle, fill);
        } else {
          canvas.drawPath(triangle, clean);
          canvas.drawPath(
            Path()
              ..moveTo(end.position.dx, end.position.dy)
              ..lineTo(apex.dx, apex.dy)
              ..lineTo(start.position.dx, start.position.dy),
            pen,
          );
        }
      }
    }

    canvas.drawPath(path, pen);
  }
}
