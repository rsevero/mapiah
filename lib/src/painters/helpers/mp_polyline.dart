// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:math' as math;
import 'dart:ui';

/// A path flattened into segments, indexed on a grid, to find whether
/// another polyline crosses it, as the Therion macros test with MetaPost's
/// `intersectiontimes`.
class MPPolyline {
  final List<(Offset, Offset)> segments;
  final double cellSize;
  final Map<(int, int), List<int>> cells = <(int, int), List<int>>{};

  /// The polyline through [points], on a grid of [cellSize] cells.
  factory MPPolyline.through(List<Offset> points, double cellSize) =>
      MPPolyline(<(Offset, Offset)>[
        for (int index = 1; index < points.length; index++)
          (points[index - 1], points[index]),
      ], cellSize);

  MPPolyline(this.segments, this.cellSize) {
    for (int index = 0; index < segments.length; index++) {
      for (final (int, int) cell in _cellsOf(segments[index])) {
        cells.putIfAbsent(cell, () => <int>[]).add(index);
      }
    }
  }

  /// [path] flattened into segments about [step] long, on a grid of
  /// [cellSize] cells.
  factory MPPolyline.fromPath(Path path, double step, double cellSize) {
    final List<(Offset, Offset)> segments = <(Offset, Offset)>[];

    for (final PathMetric metric in path.computeMetrics()) {
      final int count = math.max(1, (metric.length / step).ceil());
      Offset? previous;

      for (int index = 0; index <= count; index++) {
        final Offset point = metric
            .getTangentForOffset(metric.length * index / count)!
            .position;

        if (previous != null) {
          segments.add((previous, point));
        }

        previous = point;
      }
    }

    return MPPolyline(segments, cellSize);
  }

  Iterable<(int, int)> _cellsOf((Offset, Offset) segment) sync* {
    final int x0 = (math.min(segment.$1.dx, segment.$2.dx) / cellSize).floor();
    final int x1 = (math.max(segment.$1.dx, segment.$2.dx) / cellSize).floor();
    final int y0 = (math.min(segment.$1.dy, segment.$2.dy) / cellSize).floor();
    final int y1 = (math.max(segment.$1.dy, segment.$2.dy) / cellSize).floor();

    for (int x = x0; x <= x1; x++) {
      for (int y = y0; y <= y1; y++) {
        yield (x, y);
      }
    }
  }

  /// Whether the polyline through [points] crosses or touches this one.
  bool crosses(List<Offset> points) {
    for (int index = 1; index < points.length; index++) {
      final (Offset, Offset) probe = (points[index - 1], points[index]);
      final Set<int> seen = <int>{};

      for (final (int, int) cell in _cellsOf(probe)) {
        for (final int candidate in cells[cell] ?? const <int>[]) {
          if (seen.add(candidate) && _intersect(probe, segments[candidate])) {
            return true;
          }
        }
      }
    }

    return false;
  }

  static double _cross(Offset a, Offset b) => (a.dx * b.dy) - (a.dy * b.dx);

  static bool _intersect((Offset, Offset) a, (Offset, Offset) b) {
    final Offset r = a.$2 - a.$1;
    final Offset s = b.$2 - b.$1;
    final double denominator = _cross(r, s);

    if (denominator == 0) {
      return false;
    }

    final Offset q = b.$1 - a.$1;
    final double t = _cross(q, s) / denominator;
    final double v = _cross(q, r) / denominator;

    return (t >= 0) && (t <= 1) && (v >= 0) && (v <= 1);
  }
}
