// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

/// Fills the passage outlines of an XVI image's shots, all at once.
class XVIOutlinesFillPainter extends CustomPainter
    implements MPCullablePainter {
  final Path outlinesPath;
  final Paint fillPaint;

  XVIOutlinesFillPainter({required this.outlinesPath, required this.fillPaint});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(outlinesPath, fillPaint);
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    if (outlinesPath.getBounds().overlaps(cullArea)) {
      canvas.drawPath(outlinesPath, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant XVIOutlinesFillPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    return !identical(outlinesPath, oldDelegate.outlinesPath) ||
        (fillPaint.color != oldDelegate.fillPaint.color);
  }
}
