// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/painters/helpers/mp_segments_culling_aux.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Draws XVI segments, pairs of points (x1, y1, x2, y2), with one canvas call
/// per paint of [linePaint].
class XVISegmentsPainter extends CustomPainter implements MPCullablePainter {
  final Float32List segments;
  final THLinePaint linePaint;

  XVISegmentsPainter({required this.segments, required this.linePaint});

  @override
  void paint(Canvas canvas, Size size) {
    drawSegments(canvas, segments, linePaint);
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    drawSegments(canvas, segments, linePaint, cullArea: cullArea);
  }

  /// Draws [segments] with the fill, secondary and primary paints of
  /// [linePaint], in that order, as each segment drawn with
  /// `Canvas.drawLine` would be. With [cullArea], leaves out segments that
  /// lie outside it.
  static void drawSegments(
    Canvas canvas,
    Float32List segments,
    THLinePaint linePaint, {
    Rect? cullArea,
  }) {
    if (segments.isEmpty) {
      return;
    }

    for (final Paint? paint in [
      linePaint.fillPaint,
      linePaint.secondaryPaint,
      linePaint.primaryPaint,
    ]) {
      if (paint != null) {
        MPSegmentsCullingAux.drawSegments(
          canvas: canvas,
          segments: segments,
          paint: paint,
          cullArea: cullArea,
        );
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
