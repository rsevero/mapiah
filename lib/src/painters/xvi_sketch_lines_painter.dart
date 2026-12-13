// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:mapiah/src/painters/xvi_segments_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Draws XVI sketch lines in file order, one canvas call per run of
/// consecutive lines of the same color.
class XVISketchLinesPainter extends CustomPainter implements MPCullablePainter {
  final List<XVISketchLineRun> runs;
  final THLinePaint Function(String color) linePaintForColor;
  final THPointPaint Function(String color) pointPaintForColor;

  XVISketchLinesPainter({
    required this.runs,
    required this.linePaintForColor,
    required this.pointPaintForColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _paint(canvas, null);
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    _paint(canvas, cullArea);
  }

  void _paint(Canvas canvas, Rect? cullArea) {
    for (final XVISketchLineRun run in runs) {
      XVISegmentsPainter.drawSegments(
        canvas,
        run.segments,
        linePaintForColor(run.color),
        cullArea: cullArea,
      );

      if (run.points.isEmpty) {
        continue;
      }

      final THPointPaint pointPaint = pointPaintForColor(run.color);

      for (final Offset point in run.points) {
        if ((cullArea != null) && !cullArea.contains(point)) {
          continue;
        }

        MPInteractionAux.drawPoint(
          canvas: canvas,
          position: point,
          pointPaint: pointPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant XVISketchLinesPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    return true;
  }
}
