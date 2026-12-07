// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_adjust_step_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_directional_curve_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_polyline.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';

/// Ports `l_wall_pit_AUT`: the wall in `PenA`, an inner line `0.125u` to its
/// left in `PenC`, and triangles hung off the inner line, pointing further
/// left.
///
/// The inner line runs through points sampled every `0.15u` along the wall
/// (at least `1/1500` of its length), each `0.125u` to the wall's left and
/// leaving in the wall's direction there, joined as MetaPost joins
/// `z{dir}..z{dir}`. Where the wall bends back towards its left (it crosses
/// Therion's `testcircle`, a half circle `0.35u` across centred `0.05u` to
/// the left), samples are dropped until it no longer does, so the inner
/// line cuts the corner.
///
/// Triangles come every `symsize` (`adjust_step` of the inner line's
/// length and `0.5u`) along the inner line, with a base half as wide and an
/// apex `symsize/2` away; one is skipped when it would sit less than
/// `symsize` from the last one drawn, or would cross the wall. From an
/// `ATTR__height` (the line's `-height`) of 10 they are filled; otherwise
/// blanked out and outlined.
class MPWallPitAUTLineDecorator extends MPLineDecorator {
  /// Whether the triangles are filled: the line's height is at least 10.
  final bool filled;

  const MPWallPitAUTLineDecorator({this.filled = false});

  @override
  MPLineDecorator forLineHeight(double? height) =>
      MPWallPitAUTLineDecorator(filled: (height != null) && (height >= 10));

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

    canvas.drawPath(
      path,
      Paint.from(color)
        ..style = PaintingStyle.stroke
        ..strokeWidth = mpTherionPenA * u,
    );

    final double sideSign = isReversed ? -1.0 : 1.0;
    final MPPolyline wall = MPPolyline.fromPath(path, 0.03 * u, 0.5 * u);
    final Paint innerPen = Paint.from(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = mpTherionPenC * u;

    for (final PathMetric metric in path.computeMetrics()) {
      final Path? inner = _innerPath(metric, wall, u, sideSign);

      if (inner == null) {
        continue;
      }

      canvas.drawPath(inner, innerPen);
      _drawTriangles(canvas, inner, wall, color, innerPen, u, sideSign);
    }
  }

  static Offset _left(Offset direction, double sideSign) =>
      Offset(-direction.dy, direction.dx) * sideSign;

  static double _degrees(Offset direction) =>
      math.atan2(direction.dy, direction.dx) * 180 / math.pi;

  /// Whether the wall crosses `testcircle` placed at [tangent].
  static bool _isSharpBend(
    Tangent tangent,
    MPPolyline wall,
    double u,
    double sideSign,
  ) {
    const int arcSegments = 16;
    final double radius = (0.05 * u + (2 * 0.125 * u) + 0.05 * u) / 2;
    final Offset along = tangent.vector / tangent.vector.distance;
    final Offset left = _left(along, sideSign);
    final Offset centre = tangent.position + (left * (0.05 * u));
    final List<Offset> arc = <Offset>[
      for (int index = 0; index <= arcSegments; index++)
        centre +
            (along * (radius * math.cos(math.pi * index / arcSegments))) +
            (left * (radius * math.sin(math.pi * index / arcSegments))),
    ];

    return wall.crosses(arc);
  }

  static Path? _innerPath(
    PathMetric metric,
    MPPolyline wall,
    double u,
    double sideSign,
  ) {
    final double length = metric.length;

    if (length <= 0) {
      return null;
    }

    final double sampling = math.max(0.15 * u, length / 1500);
    final List<Offset> points = <Offset>[];
    final List<Offset> directions = <Offset>[];
    double cur = sampling / 2;

    void addPoint(Tangent tangent) {
      final Offset direction = tangent.vector / tangent.vector.distance;

      points.add(tangent.position + (_left(direction, sideSign) * 0.125 * u));
      directions.add(direction);
    }

    while (true) {
      Tangent? tangent = metric.getTangentForOffset(cur);

      if (tangent == null) {
        break;
      }

      if (_isSharpBend(tangent, wall, u, sideSign)) {
        cur += sampling;

        while (true) {
          tangent = metric.getTangentForOffset(math.min(cur, length));

          if ((tangent == null) || !_isSharpBend(tangent, wall, u, sideSign)) {
            break;
          }

          cur += sampling;

          if (cur >= length) {
            break;
          }
        }

        if ((cur < length) && (tangent != null)) {
          addPoint(tangent);
        }
      } else {
        addPoint(tangent);
        cur += sampling;
      }

      if (cur >= length) {
        break;
      }
    }

    final int count = points.length;

    if (count <= 2) {
      return null;
    }

    final bool isClosed = metric.isClosed;
    final Path inner = Path()..moveTo(points.first.dx, points.first.dy);
    // `inner[0]{d0} .. ... .. inner[count-2]{d}` then `inner[count-1]` with
    // no direction (an open path's curl end), or `cycle`.
    final int last = isClosed ? count - 2 : count - 1;

    for (int index = 0; index < last; index++) {
      final bool toFreeEnd = !isClosed && (index + 1 == last);
      final Offset start = points[index];
      final Offset end = points[index + 1];
      final double startDegrees = _degrees(directions[index]);
      // At a curl end MetaPost's curve leaves the chord at the angle it
      // came in with, mirrored.
      final double endDegrees = toFreeEnd
          ? (2 * _degrees(end - start)) - startDegrees
          : _degrees(directions[index + 1]);

      MPDirectionalCurveAux.appendCurve(
        path: inner,
        start: start,
        end: end,
        startDirectionDegrees: startDegrees,
        endDirectionDegrees: endDegrees,
      );
    }

    if (isClosed) {
      MPDirectionalCurveAux.appendCurve(
        path: inner,
        start: points[last],
        end: points.first,
        startDirectionDegrees: _degrees(directions[last]),
        endDirectionDegrees: _degrees(directions.first),
      );
      inner.close();
    }

    return inner;
  }

  void _drawTriangles(
    Canvas canvas,
    Path inner,
    MPPolyline wall,
    Paint color,
    Paint pen,
    double u,
    double sideSign,
  ) {
    final PathMetric? metric = inner.computeMetrics().firstOrNull;

    if (metric == null) {
      return;
    }

    final double length = metric.length;
    final int count = MPAdjustStepAux.count(length, 0.5 * u);

    if (count == 0) {
      return;
    }

    final double symSize = length / count;
    final Paint fill = Paint.from(color)..style = PaintingStyle.fill;
    final Paint clean = Paint()
      ..color = THPaint.thPaintWhiteBackground.color
      ..style = PaintingStyle.fill;

    (Path, List<Offset>)? triangleAt(double cur) {
      final double d1 = (cur - (symSize / 4)).clamp(0, length).toDouble();
      final double d2 = (cur + (symSize / 4)).clamp(0, length).toDouble();
      final Tangent? middle = metric.getTangentForOffset(cur);

      if ((middle == null) || (d2 <= d1)) {
        return null;
      }

      final Offset direction = middle.vector / middle.vector.distance;
      final Offset apex =
          middle.position + (_left(direction, sideSign) * (symSize / 2));
      final Path triangle = metric.extractPath(d1, d2)
        ..lineTo(apex.dx, apex.dy)
        ..close();
      final List<Offset> outline = <Offset>[
        for (int index = 0; index <= 4; index++)
          metric.getTangentForOffset(d1 + ((d2 - d1) * index / 4))!.position,
        apex,
        metric.getTangentForOffset(d1)!.position,
      ];

      return (triangle, outline);
    }

    final (Path, List<Offset>)? first = triangleAt(symSize / 2);

    if (first == null) {
      return;
    }

    // The first triangle is drawn as it is: filled, or outlined without
    // blanking out.
    canvas.drawPath(first.$1, filled ? fill : pen);

    Offset lastTriangle = metric.getTangentForOffset(symSize / 2)!.position;

    for (double cur = symSize / 2; cur <= length; cur += symSize) {
      final Tangent? tangent = metric.getTangentForOffset(cur);

      if (tangent == null) {
        continue;
      }

      final double distance = (tangent.position - lastTriangle).distance;

      if (((distance - symSize).abs() >= 0.05 * u) && (distance <= symSize)) {
        continue;
      }

      final (Path, List<Offset>)? triangle = triangleAt(cur);

      if ((triangle == null) || wall.crosses(triangle.$2)) {
        continue;
      }

      if (filled) {
        canvas.drawPath(triangle.$1, fill);
      } else {
        canvas.drawPath(triangle.$1, clean);
        canvas.drawPath(triangle.$1, pen);
      }

      lastTriangle = tangent.position;
    }
  }
}
