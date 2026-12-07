// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:typed_data';
import 'dart:ui';

/// Dashes paths as PostScript's `setdash` does.
abstract final class MPDashAux {
  /// Skia measures curves to within half a path unit: [dash] measures
  /// paths scaled up until they span this many units, so that tolerance is
  /// negligible even for a symbol drawn at `u = 1`.
  static const double _measuredSpan = 10000;

  /// [path] cut into [dash]-long pieces [gap] apart, the first starting at
  /// the path's start, along its true arc length.
  static Path dash(Path path, {required double dash, required double gap}) {
    final Rect bounds = path.getBounds();
    final double span = (bounds.width > bounds.height)
        ? bounds.width
        : bounds.height;

    if (span <= 0) {
      return Path();
    }

    final double scale = _measuredSpan / span;
    final Path dashed = Path();

    for (final PathMetric metric
        in path.transform(_scaling(scale)).computeMetrics()) {
      final double length = metric.length / scale;
      double distance = 0;

      while (distance < length) {
        final double end = distance + dash;

        dashed.addPath(
          metric.extractPath(
            distance * scale,
            ((end < length) ? end : length) * scale,
          ),
          Offset.zero,
        );
        distance = end + gap;
      }
    }

    return dashed.transform(_scaling(1 / scale));
  }

  static Float64List _scaling(double factor) {
    return Float64List.fromList(<double>[
      factor, 0, 0, 0, //
      0, factor, 0, 0, //
      0, 0, 1, 0, //
      0, 0, 0, 1, //
    ]);
  }
}
