// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui';

import 'package:mapiah/src/painters/helpers/mp_adjust_step_aux.dart';

/// MetaPost's `{dir A}..{dir B}` curve between two points, with the control
/// points MetaPost computes for it (Hobby's velocity function at tension 1),
/// used by `l_flowstone_UIS`, `l_moonmilk_UIS` and others to draw curls
/// that leave/arrive at a fixed angle offset from the line's tangent.
abstract final class MPDirectionalCurveAux {
  /// Builds one cubic approximation between two points with fixed endpoint
  /// directions, equivalent to MetaPost's `{dir A}..{dir B}` syntax.
  static Path buildCurvePath({
    required Offset start,
    required Offset end,
    required double startDirectionDegrees,
    required double endDirectionDegrees,
    double? handleLengthFactor,
  }) {
    final Path path = Path()..moveTo(start.dx, start.dy);
    final double startAngle = startDirectionDegrees * math.pi / 180;
    final double endAngle = endDirectionDegrees * math.pi / 180;

    _appendDirectionalCurve(
      path: path,
      start: start,
      end: end,
      startAngle: startAngle,
      endAngle: endAngle,
      handleLengthFactor: handleLengthFactor,
    );

    return path;
  }

  /// Appends MetaPost's `{dir A}..{dir B}` curve from [start], where
  /// [path] must already be, to [end], with the control points MetaPost
  /// computes for it.
  static void appendCurve({
    required Path path,
    required Offset start,
    required Offset end,
    required double startDirectionDegrees,
    required double endDirectionDegrees,
  }) {
    _appendDirectionalCurve(
      path: path,
      start: start,
      end: end,
      startAngle: startDirectionDegrees * math.pi / 180,
      endAngle: endDirectionDegrees * math.pi / 180,
      handleLengthFactor: null,
    );
  }

  static Path buildCurlPath({
    required Path sourcePath,
    required double step,
    required double angleOffsetDegrees,
    double? handleLengthFactor,
    bool isReversed = false,
  }) {
    assert(step > 0);
    assert((handleLengthFactor == null) || (handleLengthFactor > 0));

    final Path result = Path();
    final double angleOffset =
        (isReversed ? -angleOffsetDegrees : angleOffsetDegrees) * math.pi / 180;

    for (final PathMetric metric in sourcePath.computeMetrics()) {
      final double length = metric.length;

      if (length <= 0) {
        continue;
      }

      final int segments = MPAdjustStepAux.count(length, step);
      final double adjustedStep = length / segments;
      Offset? previousPoint;
      double previousAngle = 0;

      for (int index = 0; index <= segments; index++) {
        final double distance = (adjustedStep * index).clamp(0, length);
        final Tangent? tangent = metric.getTangentForOffset(distance);

        if (tangent == null) {
          continue;
        }

        final double angle = math.atan2(tangent.vector.dy, tangent.vector.dx);

        if (previousPoint == null) {
          result.moveTo(tangent.position.dx, tangent.position.dy);
        } else {
          final double startAngle = previousAngle + angleOffset;
          final double endAngle = angle - angleOffset;
          _appendDirectionalCurve(
            path: result,
            start: previousPoint,
            end: tangent.position,
            startAngle: startAngle,
            endAngle: endAngle,
            handleLengthFactor: handleLengthFactor,
          );
        }

        previousPoint = tangent.position;
        previousAngle = angle;
      }
    }

    return result;
  }

  static void _appendDirectionalCurve({
    required Path path,
    required Offset start,
    required Offset end,
    required double startAngle,
    required double endAngle,
    required double? handleLengthFactor,
  }) {
    final double chord = (end - start).distance;
    double startHandle;
    double endHandle;

    if (handleLengthFactor == null) {
      final Offset delta = end - start;
      final double chordAngle = math.atan2(delta.dy, delta.dx);
      final double theta = _normalizedAngle(startAngle - chordAngle);
      final double phi = _normalizedAngle(chordAngle - endAngle);

      startHandle = chord * _hobbyVelocity(theta, phi);
      endHandle = chord * _hobbyVelocity(phi, theta);
    } else {
      startHandle = chord * handleLengthFactor;
      endHandle = startHandle;
    }

    final Offset controlPoint1 =
        start +
        Offset(math.cos(startAngle), math.sin(startAngle)) * startHandle;
    final Offset controlPoint2 =
        end - Offset(math.cos(endAngle), math.sin(endAngle)) * endHandle;

    path.cubicTo(
      controlPoint1.dx,
      controlPoint1.dy,
      controlPoint2.dx,
      controlPoint2.dy,
      end.dx,
      end.dy,
    );
  }

  static double _normalizedAngle(double angle) =>
      math.atan2(math.sin(angle), math.cos(angle));

  /// MetaPost's `velocity(st, ct, sf, cf, t)` at tension 1: a control arm's
  /// length as a fraction of the chord, for a curve leaving at [theta] to the
  /// chord and arriving at [phi] from it (Hobby, "Smooth, easy to compute
  /// interpolating splines", as in METAFONT and MetaPost). MetaPost caps it
  /// at 4.
  static double _hobbyVelocity(double theta, double phi) {
    final double sinTheta = math.sin(theta);
    final double cosTheta = math.cos(theta);
    final double sinPhi = math.sin(phi);
    final double cosPhi = math.cos(phi);
    final double numerator =
        2 +
        (math.sqrt2 *
            (sinTheta - (sinPhi / 16)) *
            (sinPhi - (sinTheta / 16)) *
            (cosTheta - cosPhi));
    final double denominator =
        3 *
        (1 +
            (0.5 * (math.sqrt(5) - 1) * cosTheta) +
            (0.5 * (3 - math.sqrt(5)) * cosPhi));

    return math.min(4, numerator / denominator);
  }
}
