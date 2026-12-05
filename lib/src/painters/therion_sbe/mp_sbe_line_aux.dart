// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui';

import 'package:mapiah/src/constants/mp_constants.dart';

/// A point of a line with its unit direction, both in the line's own
/// coordinates (Y up, like MetaPost's).
class MPSBELineSample {
  final Offset position;
  final Offset direction;

  const MPSBELineSample(this.position, this.direction);

  /// The unit vector [direction] `rotated 90`: to the line's left.
  Offset get left => Offset(-direction.dy, direction.dx);
}

/// One contour of a line, walked the way the `l_*_SBE` macros walk their
/// `P`: by arc length from its start. With `-reverse on`, Therion passes the
/// macros the reversed path; here the contour is read from its end instead.
class MPSBELineWalker {
  final PathMetric metric;
  final bool isReversed;

  MPSBELineWalker(this.metric, {required this.isReversed});

  double get length => metric.length;

  /// The point [distance] along `P`, with `P`'s direction there.
  MPSBELineSample? sample(double distance) {
    final double clamped = distance.clamp(0, length);
    final Tangent? tangent = metric.getTangentForOffset(
      isReversed ? (length - clamped) : clamped,
    );

    if (tangent == null) {
      return null;
    }

    final Offset vector = isReversed ? -tangent.vector : tangent.vector;
    final double vectorLength = vector.distance;

    if (vectorLength == 0) {
      return null;
    }

    return MPSBELineSample(tangent.position, vector / vectorLength);
  }

  /// `subpath` of `P` from [start] to [end], as distances along `P`.
  Path subpath(double start, double end) {
    final double from = start.clamp(0, length);
    final double to = end.clamp(0, length);

    return isReversed
        ? metric.extractPath(length - to, length - from)
        : metric.extractPath(from, to);
  }

  /// Calls [visit] with the start of each element, as the macros'
  /// `forever ... cursor := cursor + elementSize; exitif ...` loops do: one
  /// call per element of `adjust_step(length, step)`.
  void forEachElement({
    required double step,
    required void Function(double cursor, double elementSize) visit,
  }) {
    final int count = adjustStepCount(length, step);

    if (count == 0) {
      return;
    }

    final double elementSize = length / count;

    for (int index = 0; index < count; index++) {
      visit(index * elementSize, elementSize);
    }
  }

  /// How many elements Therion's `adjust_step(len, s)` divides a line of
  /// [length] into: `floor(len / s)` when `s <= len / 2`, otherwise 2.
  static int adjustStepCount(double length, double step) {
    if ((length <= 0) || (step <= 0)) {
      return 0;
    }

    if (step <= length / 2) {
      return math.min((length / step).floor(), mpTherionSBEMaximumLineElements);
    }

    return 2;
  }

  /// Whether this contour, closed by a straight segment from its end back to
  /// its start, runs counterclockwise in Mapiah's Y-up canvas coordinates:
  /// then its left, where the macros draw, is its inside. Ignores
  /// [isReversed].
  bool get isCounterclockwise {
    double doubleArea = 0;
    Offset? previous;

    for (int index = 0; index <= mpTherionSBEOrientationSamples; index++) {
      final Tangent? tangent = metric.getTangentForOffset(
        length * index / mpTherionSBEOrientationSamples,
      );

      if (tangent == null) {
        continue;
      }

      if (previous != null) {
        doubleArea +=
            (previous.dx * tangent.position.dy) -
            (tangent.position.dx * previous.dy);
      }

      previous = tangent.position;
    }

    final Tangent? start = metric.getTangentForOffset(0);

    if ((previous != null) && (start != null)) {
      doubleArea +=
          (previous.dx * start.position.dy) - (start.position.dx * previous.dy);
    }

    return doubleArea >= 0;
  }

  /// One walker per contour of [path].
  static List<MPSBELineWalker> walkersFor(
    Path path, {
    required bool isReversed,
  }) {
    return <MPSBELineWalker>[
      for (final PathMetric metric in path.computeMetrics())
        if (metric.length > 0) MPSBELineWalker(metric, isReversed: isReversed),
    ];
  }
}

/// A stroke paint in [color] for MetaPost pen [penUnits] at symbol unit [u].
Paint mpSBELinePen(Paint color, double penUnits, double u) {
  return Paint.from(color)
    ..style = PaintingStyle.stroke
    ..strokeWidth = penUnits * u;
}
