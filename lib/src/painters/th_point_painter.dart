// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

class THPointPainter extends CustomPainter implements MPCullablePainter {
  final Offset position;
  final THPointPaint pointPaint;
  final TH2FileEditController th2FileEditController;

  THPointPainter({
    super.repaint,
    required this.position,
    required this.pointPaint,
    required this.th2FileEditController,
  }) {
    if ((pointPaint.border == null) && (pointPaint.fill == null)) {
      throw ArgumentError(
        "Both pointPaint.border and pointPaint.fill cannot be null at THCirclePointPainter",
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    MPInteractionAux.drawPoint(
      canvas: canvas,
      position: position,
      pointPaint: pointPaint,
      symbolUnit: MPSymbolUnit(
        canvasScale: th2FileEditController.canvasScale,
        devicePixelRatio: th2FileEditController.devicePixelRatio,
        scrapLengthUnitsPerPoint:
            th2FileEditController.scrapLengthUnitsPerPoint,
        scrapLengthUnitType: th2FileEditController.scrapLengthUnitType,
      ),
    );
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    if (!cullArea.contains(position)) {
      return;
    }

    paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant THPointPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    return position != oldDelegate.position ||
        pointPaint != oldDelegate.pointPaint;
  }
}
