// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';

/// One mark of a slope line: where it starts on the path, the unit vector it
/// points along, its full interpolated length (`l` in `thLine.mp`) and
/// whether it is one of the alternate marks (`par` in `thLine.mp`), the
/// short ticks of `l_slope_SKBB` and the triangles of `l_slope_BCRA`.
class MPTherionSlopeSample {
  final Offset position;
  final Offset direction;
  final double length;
  final bool isShort;

  const MPTherionSlopeSample({
    required this.position,
    required this.direction,
    required this.length,
    required this.isShort,
  });
}

/// The marks of a slope line and the distance between two of them along the
/// path (`mojkrok` in `thLine.mp`).
class MPTherionSlopeSamples {
  final double step;
  final List<MPTherionSlopeSample> samples;

  const MPTherionSlopeSamples({required this.step, required this.samples});
}

/// Places the marks of a slope line the way `l_slope_SKBB` and
/// `l_slope_BCRA` do: the two macros are the same but for what they draw at
/// each mark.
///
/// Marks are spaced roughly `0.7u` apart (half of `adjust_step`'s `1.4u`),
/// with `0.3u` left free at each end of a line longer than `3u` and `0.1u`
/// at each end of one longer than `u`.
///
/// Each line point's `l-size` sets the mark length there and `orientation`
/// sets the mark's compass direction there (Therion's `direction` line
/// point attribute, exposed as [THLinePainterLineSegment.orientation]);
/// unset points interpolate between the nearest defined neighbours by arc
/// length, same as `thLine.mp`. The two endpoints always count as defined:
/// `thLine.mp` defaults an unset endpoint direction to perpendicular and
/// an unset endpoint length to a fixed fallback (`1cm` there; Mapiah reuses
/// [mpSlopeLinePointDefaultLSize], its own established slope-line default,
/// rather than inventing a paper/world unit conversion for that literal
/// `1cm`). When no point on the whole line has an explicit `orientation`
/// (the common case), every mark is simply perpendicular to the path at
/// that point — `alw_perpendicular` in `thLine.mp`.
abstract final class MPTherionSlopeWalker {
  /// The marks for [path], whose line points are [lineSegments], with a
  /// symbol unit of [u] canvas units. Null when there is nothing to draw.
  static MPTherionSlopeSamples? walk({
    required Path path,
    required double u,
    required bool isReversed,
    required List<THLinePainterLineSegment>? lineSegments,
  }) {
    if ((lineSegments == null) || (lineSegments.length < 2)) {
      return null;
    }

    final List<PathMetric> metrics = path.computeMetrics().toList();

    if (metrics.isEmpty) {
      return null;
    }

    final PathMetric metric = metrics.first;
    final double totalLength = metric.length;

    if (totalLength <= 0) {
      return null;
    }

    final int pointCount = lineSegments.length;
    final List<Offset> vertexPositions = [
      for (final THLinePainterLineSegment segment in lineSegments)
        Offset(segment.x, segment.y),
    ];

    // Arc-length position of each vertex along [path], approximated from
    // chord distances (exact for straight segments, a close approximation
    // when a segment is a Bézier curve).
    final List<double> chordDistance = [0.0];

    for (int i = 1; i < pointCount; i++) {
      chordDistance.add(
        chordDistance[i - 1] +
            (vertexPositions[i] - vertexPositions[i - 1]).distance,
      );
    }

    final double totalChord = chordDistance.last;

    if (totalChord <= 0) {
      return null;
    }

    final double chordToArc = totalLength / totalChord;
    final List<double> vertexArc = [
      for (final double distance in chordDistance)
        (distance * chordToArc).clamp(0.0, totalLength),
    ];

    double tangentAngleAt(double distance) {
      final Tangent? tangent = metric.getTangentForOffset(
        distance.clamp(0.0, totalLength),
      );

      if ((tangent == null) || (tangent.vector.distance == 0)) {
        return 0.0;
      }

      return math.atan2(tangent.vector.dy, tangent.vector.dx);
    }

    // Direction breakpoints: every point with an explicit `orientation`,
    // plus both endpoints (defaulted to perpendicular when unset there).
    final List<double> directionArc = [];
    final List<double> directionAngle = [];
    bool anyExplicitDirection = false;

    for (int i = 0; i < pointCount; i++) {
      final double? azimuth = lineSegments[i].orientation;
      double? angle;

      if (azimuth != null) {
        // Therion azimuth (0=north, clockwise) to this path's plain
        // atan2(dy,dx) angle: `angle(dy,dx) = 90 - azimuth`, the same
        // identity `thLine.mp` itself relies on (`90-dirs[i]`).
        angle = (90.0 - azimuth) * mp1DegreeInRads;
        anyExplicitDirection = true;
      } else if ((i == 0) || (i == (pointCount - 1))) {
        angle =
            tangentAngleAt(vertexArc[i]) +
            (isReversed ? -(math.pi / 2) : (math.pi / 2));
      }

      if (angle != null) {
        directionArc.add(vertexArc[i]);
        directionAngle.add(angle);
      }
    }

    // Length breakpoints: every point with an explicit `l-size`, plus both
    // endpoints (defaulted to `mpSlopeLinePointDefaultLSize` when unset).
    final List<double> lengthArc = [];
    final List<double> lengthValue = [];

    for (int i = 0; i < pointCount; i++) {
      final double? lSize =
          lineSegments[i].lSize ??
          (((i == 0) || (i == (pointCount - 1)))
              ? mpSlopeLinePointDefaultLSize
              : null);

      if (lSize != null) {
        lengthArc.add(vertexArc[i]);
        lengthValue.add(lSize);
      }
    }

    double interpolate(List<double> arcs, List<double> values, double at) {
      if (at <= arcs.first) {
        return values.first;
      }
      if (at >= arcs.last) {
        return values.last;
      }

      for (int i = 0; i < (arcs.length - 1); i++) {
        if ((at >= arcs[i]) && (at <= arcs[i + 1])) {
          final double span = arcs[i + 1] - arcs[i];
          final double weight = (span > 0) ? ((at - arcs[i]) / span) : 0.0;

          return values[i] + (weight * (values[i + 1] - values[i]));
        }
      }

      return values.last;
    }

    final double offset = (totalLength > (3 * u))
        ? (0.3 * u)
        : ((totalLength > u) ? (0.1 * u) : 0.0);
    final double effectiveLength = totalLength - (2 * offset);

    if (effectiveLength <= 0) {
      return null;
    }

    final double nominalStep = 1.4 * u;
    final double fullStep = (nominalStep <= (effectiveLength / 2))
        ? (effectiveLength / (effectiveLength / nominalStep).floor())
        : (effectiveLength / 2);
    final double halfStep = fullStep / 2;

    if (halfStep <= 0) {
      return null;
    }

    final List<MPTherionSlopeSample> samples = [];
    final double lastDistance = effectiveLength + offset;
    double distance = offset;
    bool isShort = false;

    while (distance <= (lastDistance + mpDoubleComparisonEpsilon)) {
      final double clampedDistance = distance.clamp(0.0, totalLength);
      final Tangent? tangent = metric.getTangentForOffset(clampedDistance);

      if (tangent != null) {
        final double angle = anyExplicitDirection
            ? interpolate(directionArc, directionAngle, clampedDistance)
            : (tangentAngleAt(clampedDistance) +
                  (isReversed ? -(math.pi / 2) : (math.pi / 2)));

        samples.add(
          MPTherionSlopeSample(
            position: tangent.position,
            direction: Offset(math.cos(angle), math.sin(angle)),
            length: interpolate(lengthArc, lengthValue, clampedDistance),
            isShort: isShort,
          ),
        );
      }

      isShort = !isShort;
      distance += halfStep;
    }

    return MPTherionSlopeSamples(step: halfStep, samples: samples);
  }
}
