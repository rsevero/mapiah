// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:material_ui/material_ui.dart';

/// Draws XVI segments, pairs of points (x1, y1, x2, y2), with one canvas call
/// per paint of [linePaint].
class XVISegmentsPainter extends CustomPainter {
  final Float32List segments;
  final THLinePaint linePaint;

  XVISegmentsPainter({required this.segments, required this.linePaint});

  @override
  void paint(Canvas canvas, Size size) {
    drawSegments(canvas, segments, linePaint);
  }

  /// Draws [segments] with the fill, secondary and primary paints of
  /// [linePaint], in that order, as each segment drawn with
  /// `Canvas.drawLine` would be.
  static void drawSegments(
    Canvas canvas,
    Float32List segments,
    THLinePaint linePaint,
  ) {
    if (segments.isEmpty) {
      return;
    }

    for (final Paint? paint in [
      linePaint.fillPaint,
      linePaint.secondaryPaint,
      linePaint.primaryPaint,
    ]) {
      if (paint != null) {
        canvas.drawRawPoints(ui.PointMode.lines, segments, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant XVISegmentsPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    return !identical(segments, oldDelegate.segments) ||
        (linePaint != oldDelegate.linePaint);
  }
}
