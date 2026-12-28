// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/helpers/mp_label_painter.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_paint.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:material_ui/material_ui.dart';

class THPointPainter extends CustomPainter implements MPElementPainter {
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
      symbolUnit: _symbolUnit,
    );
  }

  MPSymbolUnit get _symbolUnit => MPSymbolUnit(
    canvasScale: th2FileEditController.canvasScale,
    devicePixelRatio: th2FileEditController.devicePixelRatio,
    scrapLengthUnitsPerPoint: th2FileEditController.scrapLengthUnitsPerPoint,
    scrapLengthUnitType: th2FileEditController.scrapLengthUnitType,
  );

  @override
  late final Rect cullBounds = _getCullBounds();

  Rect _getCullBounds() {
    final MPSymbolUnit symbolUnit = _symbolUnit;
    final MPLabelPaint? labelPaint = pointPaint.labelPaint;
    final MPTherionPointSymbol? therionSymbol = pointPaint.therionSymbol;
    double reach = pointPaint.radius * mpPointShapeReachInRadii;

    if (therionSymbol != null) {
      reach = math.max(
        reach,
        symbolUnit.pointCanvasValue * mpSymbolReachInSymbolUnits,
      );

      /// Drawn as long as a real distance.
      if (getTherionScaleAwarePointDrawMethod(therionSymbol) != null) {
        reach += symbolUnit.oneMeterInLocalUnits;
      }
    }

    final Rect symbolBounds = mpInflateByReachBeyondMargin(
      bounds: position & Size.zero,
      reach: reach,
      canvasScale: th2FileEditController.canvasScale,
    );

    return (labelPaint == null)
        ? symbolBounds
        : symbolBounds.expandToInclude(
            MPLabelPainter.bounds(
              labelPaint: labelPaint,
              anchor: position,
              symbolUnit: symbolUnit,
            ),
          );
  }

  @override
  void paintWithin(Canvas canvas, Size size, Rect cullArea) {
    /// The bounds of a label need its text laid out: only when they matter.
    if (!cullArea.contains(position) && !cullBounds.overlaps(cullArea)) {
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
