// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_line_tick_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_polyline.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';

/// Ports `l_wall_ice_AUT`: every `adjust_step(len, 0.6u)`, at the middle of
/// each step and `0.25u` to the wall's right, a mark made of a `0.3u`
/// stroke along the wall and a `0.3u` stroke across it `0.25u` further on,
/// then the wall itself, all in `PenC`. The first mark is always drawn;
/// each next one only when its bounding box (pen included) crosses neither
/// the last mark's nor the wall.
class MPWallIceAUTLineDecorator extends MPLineDecorator {
  const MPWallIceAUTLineDecorator();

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
    final Paint strokePaint = Paint.from(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = mpTherionPenC * u;
    final double sideSign = isReversed ? -1.0 : 1.0;
    final MPPolyline wall = MPPolyline.fromPath(path, 0.03 * u, 0.5 * u);
    // `bbox symbol` with `bboxmargin` 0: the two strokes and their pen.
    final double halfPen = mpTherionPenC * u / 2;
    final double backLength = (0.15 * u) + halfPen;
    final double forwardLength = (0.25 * u) + halfPen;
    final double halfHeight = (0.15 * u) + halfPen;
    MPPolyline? lastBound;

    MPLineTickAux.walkSegmentMidpoints(
      path: path,
      step: 0.6 * u,
      reverseOrigin: false,
      visit: (Offset position, Offset tangent, double adjustedStep) {
        final double tangentLength = tangent.distance;

        if (tangentLength == 0) {
          return;
        }

        final Offset along = tangent / tangentLength;
        final Offset outward = Offset(along.dy, -along.dx) * sideSign;
        final Offset center = position + (outward * (0.25 * u));
        final MPPolyline bound = MPPolyline.through(<Offset>[
          center - (along * backLength) - (outward * halfHeight),
          center + (along * forwardLength) - (outward * halfHeight),
          center + (along * forwardLength) + (outward * halfHeight),
          center - (along * backLength) + (outward * halfHeight),
          center - (along * backLength) - (outward * halfHeight),
        ], 0.5 * u);

        if (lastBound != null) {
          final List<Offset> corners = <Offset>[
            for (final (Offset start, Offset _) in bound.segments) start,
            bound.segments.first.$1,
          ];

          if (lastBound!.crosses(corners) || wall.crosses(corners)) {
            return;
          }
        }

        final Offset across = center + (along * (0.25 * u));

        canvas.drawPath(
          Path()
            ..moveTo(
              (center - (along * (0.15 * u))).dx,
              (center - (along * (0.15 * u))).dy,
            )
            ..lineTo(
              (center + (along * (0.15 * u))).dx,
              (center + (along * (0.15 * u))).dy,
            )
            ..moveTo(
              (across - (outward * (0.15 * u))).dx,
              (across - (outward * (0.15 * u))).dy,
            )
            ..lineTo(
              (across + (outward * (0.15 * u))).dx,
              (across + (outward * (0.15 * u))).dy,
            ),
          strokePaint,
        );
        lastBound = bound;
      },
    );

    canvas.drawPath(path, strokePaint);
  }
}
