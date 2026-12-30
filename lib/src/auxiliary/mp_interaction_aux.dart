// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_global_key_widget_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/helpers/mp_label_painter.dart';
import 'package:mapiah/src/painters/helpers/mp_selection_tint.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_point_shape_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/widgets/mp_overlay_window_block_widget.dart';
import 'package:mapiah/src/widgets/mp_popped_out_overlay_window_scope.dart';
import 'package:mapiah/src/widgets/types/mp_overlay_window_block_type.dart';
import 'package:material_ui/material_ui.dart';

class MPInteractionAux {
  static Set<LogicalKeyboardKey>? debugPressedKeysOverride;

  static const Map<
    MPPointShapeType,
    void Function(Canvas, Offset, double, Paint)
  >
  _pointShapeDrawMethods = {
    MPPointShapeType.arrow: _drawArrowPoint,
    MPPointShapeType.asterisk: _drawAsteriskPoint,
    MPPointShapeType.circle: _drawCirclePoint,
    MPPointShapeType.exclamation: _drawExclamationPoint,
    MPPointShapeType.horizontalDiamond: _drawHorizontalDiamondPoint,
    MPPointShapeType.invertedT: _drawInvertedTPoint,
    MPPointShapeType.invertedTriangle: _drawInvertedTrianglePoint,
    MPPointShapeType.plus: _drawPlusPoint,
    MPPointShapeType.square: _drawSquarePoint,
    MPPointShapeType.star: _drawStarPoint,
    MPPointShapeType.t: _drawTPoint,
    MPPointShapeType.triangle: _drawTrianglePoint,
    MPPointShapeType.triangleWithCenterCircle:
        _drawTriangleWithCenterCirclePoint,
    MPPointShapeType.verticalDiamond: _drawVerticalDiamondPoint,
    MPPointShapeType.x: _drawXPoint,
  };

  static bool isAltPressed() {
    final Set<LogicalKeyboardKey> pressed = _logicalKeysPressed();

    return pressed.contains(LogicalKeyboardKey.altLeft) ||
        pressed.contains(LogicalKeyboardKey.altRight) ||
        pressed.contains(LogicalKeyboardKey.altGraph);
  }

  static bool isCtrlPressed() {
    final Set<LogicalKeyboardKey> pressed = _logicalKeysPressed();

    return pressed.contains(LogicalKeyboardKey.controlLeft) ||
        pressed.contains(LogicalKeyboardKey.controlRight);
  }

  static bool isMetaPressed() {
    final Set<LogicalKeyboardKey> pressed = _logicalKeysPressed();

    return pressed.contains(LogicalKeyboardKey.metaLeft) ||
        pressed.contains(LogicalKeyboardKey.metaRight);
  }

  /// Whether the system's main modifier is held, alone: Command on macOS, Ctrl
  /// on the others. The other one of the two never takes its place, as each
  /// system keeps it for itself, and with both held this is false.
  ///
  /// A command that asks for no modifier checks [isCtrlOrMetaPressed] instead,
  /// so that a key of the system, such as Super+A, isn't taken for a plain A.
  static bool isMainModifierPressed() {
    return MPShortcutAux.isMetaMainModifier
        ? (isMetaPressed() && !isCtrlPressed())
        : (isCtrlPressed() && !isMetaPressed());
  }

  /// Whether the main modifier is held, without Shift nor Alt.
  static bool isOnlyMainModifierPressed() {
    return isMainModifierPressed() && !isShiftPressed() && !isAltPressed();
  }

  /// Whether a click adds to the selection or takes out of it, and a selection
  /// window adds to it: with the main modifier, also with Shift, but not with
  /// Alt.
  static bool isSelectionToggleModifierPressed() {
    return isMainModifierPressed() && !isAltPressed();
  }

  /// Whether Ctrl or Meta (Command, Super or the Windows key) is held.
  static bool isCtrlOrMetaPressed() {
    return isCtrlPressed() || isMetaPressed();
  }

  /// Whether any modifier is held: a key that asks for none, such as Esc or
  /// Delete, does nothing with one.
  static bool isAnyModifierPressed() {
    return isCtrlOrMetaPressed() || isAltPressed() || isShiftPressed();
  }

  /// Whether a held modifier makes a key a shortcut instead of typing its
  /// character. Shift doesn't, nor does AltGr (Option on macOS), as some
  /// keyboard layouts need them, for example to type a `/`. Windows reports
  /// AltGr as Ctrl and the right Alt together.
  static bool isNonTypingModifierPressed() {
    if (MPShortcutAux.isMetaMainModifier) {
      return isCtrlOrMetaPressed();
    }

    final Set<LogicalKeyboardKey> pressed = _logicalKeysPressed();
    final bool isAltGrPressed =
        pressed.contains(LogicalKeyboardKey.altGraph) ||
        pressed.contains(LogicalKeyboardKey.altRight);

    return isAltGrPressed
        ? isMetaPressed()
        : (isCtrlOrMetaPressed() || isAltPressed());
  }

  static bool isShiftPressed() {
    final Set<LogicalKeyboardKey> pressed = _logicalKeysPressed();

    return pressed.contains(LogicalKeyboardKey.shiftLeft) ||
        pressed.contains(LogicalKeyboardKey.shiftRight);
  }

  /// Whether the currently focused widget is a text-editing field (e.g. a
  /// thconfig editor, an option's text field, a search box, a rename
  /// dialog), so that global, unmodified single-letter shortcuts should not
  /// fire and swallow the keystroke instead of letting it reach the field.
  static bool isTextInputFocused() {
    final BuildContext? focusedContext =
        FocusManager.instance.primaryFocus?.context;

    return focusedContext != null &&
        focusedContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  static Set<LogicalKeyboardKey> _logicalKeysPressed() {
    return debugPressedKeysOverride ??
        HardwareKeyboard.instance.logicalKeysPressed;
  }

  static Rect? getWidgetRectFromGlobalKey({
    required GlobalKey widgetGlobalKey,
    GlobalKey? ancestorGlobalKey,
  }) {
    if (widgetGlobalKey.currentContext == null) {
      return null;
    }

    return getWidgetRectFromContext(
      widgetContext: widgetGlobalKey.currentContext!,
      ancestorGlobalKey: ancestorGlobalKey,
    );
  }

  /// The rect of [widgetContext]'s widget, relative to [ancestorGlobalKey]'s
  /// widget or, without it, to its window. A widget in a popped-out overlay
  /// window (phase 3A, step 7C) is in a native window of its own, not under
  /// the ancestor: its rect is relative to that window, where its
  /// second-level windows open (step 7C2).
  static Rect? getWidgetRectFromContext({
    required BuildContext widgetContext,
    GlobalKey? ancestorGlobalKey,
  }) {
    final bool isInPanel =
        MPPoppedOutOverlayWindowScope.typeOf(widgetContext) != null;
    final RenderObject? ancestor = isInPanel
        ? null
        : ancestorGlobalKey?.currentContext?.findRenderObject();

    final RenderBox renderBox = widgetContext.findRenderObject() as RenderBox;
    final Offset position = renderBox.localToGlobal(
      Offset.zero,
      ancestor: ancestor,
    );
    final Size size = renderBox.size;

    return MPNumericAux.orderedRectFromLTWH(
      top: position.dy,
      left: position.dx,
      width: size.width,
      height: size.height,
    );
  }

  static bool ignoreClick(
    Map<int, Rect> overlayWindowRects,
    int zOrder,
    Offset position,
  ) {
    for (final entry in overlayWindowRects.entries) {
      if (zOrder >= entry.key) {
        continue;
      }

      if (entry.value.contains(position)) {
        return true;
      }
    }

    return false;
  }

  static List<Widget> getOverlayWindowBlockWithTopSpace({
    required BuildContext context,
    String? title,
    required List<Widget> children,
    required MPOverlayWindowBlockType overlayWindowBlockType,
    EdgeInsetsGeometry? padding,
  }) {
    return [
      const SizedBox(height: mpButtonSpace),
      MPOverlayWindowBlockWidget(
        children: children,
        title: title,
        overlayWindowBlockType: overlayWindowBlockType,
        padding: padding,
      ),
    ];
  }

  static double calculateTextFieldWidth(int maxDigits) {
    return (maxDigits * 10.0) + 24;
  }

  static double calculateWarningMessageWidth(int messageLength) {
    return (messageLength * 6.5) + 24;
  }

  static int insideRange({
    required int value,
    required int min,
    required int max,
  }) {
    if (value < min) {
      return min;
    } else if (value > max) {
      return max;
    }

    return value;
  }

  static bool isValidID(String id) {
    final RegExp validIDRegex = RegExp(r'^[A-Za-z0-9_/][A-Za-z0-9_\-/]*$');

    return validIDRegex.hasMatch(id);
  }

  static void addWidgetWithTopSpace(
    List<Widget> widgetsList,
    Widget newWidget,
  ) {
    widgetsList.add(const SizedBox(height: mpButtonSpace));
    widgetsList.add(newWidget);
  }

  static Offset getButtonOuterAnchor(
    MPGlobalKeyWidgetType buttonType,
    TH2FileEditController th2FileEditController,
  ) {
    final GlobalKey buttonGlobalKey = th2FileEditController
        .overlayWindowController
        .globalKeyWidgetKeyByType[buttonType]!;
    final Rect? buttonBoundingBox = MPInteractionAux.getWidgetRectFromGlobalKey(
      widgetGlobalKey: buttonGlobalKey,
      ancestorGlobalKey: th2FileEditController.getTH2FileWidgetGlobalKey(),
    );
    final Offset outerAnchorPosition = (buttonBoundingBox == null)
        ? Offset.zero
        : Offset(
            buttonBoundingBox.left - mpButtonSpace,
            buttonBoundingBox.center.dy,
          );

    return outerAnchorPosition;
  }

  static void drawPoint({
    required Canvas canvas,
    required Offset position,
    required THPointPaint pointPaint,
    MPSymbolUnit? symbolUnit,
  }) {
    final MPLabelPaint? labelPaint = pointPaint.labelPaint;

    if ((labelPaint != null) && (symbolUnit != null)) {
      MPSelectionTint.paint(canvas, pointPaint.selectionColor, () {
        MPLabelPainter.drawBackground(
          canvas: canvas,
          labelPaint: labelPaint,
          anchor: position,
          symbolUnit: symbolUnit,
        );
        _drawHighlightBorders(
          canvas: canvas,
          position: position,
          pointPaint: pointPaint,
          drawMethod: _drawCirclePoint,
        );
        canvas.drawCircle(
          position,
          labelPaint.anchorRadius,
          labelPaint.anchorFill,
        );
        MPLabelPainter.drawForeground(
          canvas: canvas,
          labelPaint: labelPaint,
          anchor: position,
          symbolUnit: symbolUnit,
        );
      });

      return;
    }

    final MPTherionPointSymbol? therionSymbol = pointPaint.therionSymbol;

    if ((therionSymbol != null) && (symbolUnit != null)) {
      MPSelectionTint.paint(canvas, pointPaint.selectionColor, () {
        _drawTherionPoint(
          canvas: canvas,
          position: position,
          pointPaint: pointPaint,
          therionSymbol: therionSymbol,
          symbolUnit: symbolUnit,
        );
      });

      return;
    }

    final void Function(Canvas, Offset, double, Paint) customDrawMethod =
        _pointShapeDrawMethods.containsKey(pointPaint.type)
        ? _pointShapeDrawMethods[pointPaint.type]!
        : _drawCirclePoint;

    _drawPoint(
      canvas: canvas,
      position: position,
      pointPaint: pointPaint,
      customDrawMethod: customDrawMethod,
    );
  }

  /// Draws a Therion symbol: highlight halos still use a plain circle at
  /// [THPointPaint.radius] (a symbol-shaped halo isn't meaningful for
  /// arbitrary custom paths), while the actual fill/border passes dispatch
  /// to the faithful set-aware symbol drawing resolved via
  /// [getTherionPointDrawMethod].
  static void _drawTherionPoint({
    required Canvas canvas,
    required Offset position,
    required THPointPaint pointPaint,
    required MPTherionPointSymbol therionSymbol,
    required MPSymbolUnit symbolUnit,
  }) {
    _drawHighlightBorders(
      canvas: canvas,
      position: position,
      pointPaint: pointPaint,
      drawMethod: _drawCirclePoint,
    );

    final MPTherionSymbolPaint symbolPaint =
        mpTherionSymbolPaints[therionSymbol]!;
    final double u = symbolUnit.pointCanvasValue;
    final MPTherionScaleAwarePointDrawMethod? scaleAwareDrawMethod =
        getTherionScaleAwarePointDrawMethod(therionSymbol);

    canvas.save();
    canvas.translate(position.dx, position.dy);
    // Faithful symbol paths already convert MetaPost's Y-up coordinates to
    // Flutter's Y-down coordinates. Cancel the editor canvas's ambient Y
    // reflection so orientation rotates the converted symbol without mirroring.
    canvas.scale(1, -1);
    canvas.rotate(pointPaint.rotation);

    if (scaleAwareDrawMethod != null) {
      scaleAwareDrawMethod(
        canvas,
        Offset.zero,
        u,
        symbolUnit.oneMeterInLocalUnits,
        symbolPaint,
      );
    } else {
      final void Function(Canvas, Offset, double, MPTherionSymbolPaint)
      drawMethod = getTherionPointDrawMethod(therionSymbol)!;

      drawMethod(canvas, Offset.zero, u, symbolPaint);
    }

    canvas.restore();
  }

  static void _drawStarPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double enlargedRadius = radius * 1.5;
    final double halfEnlargedRadius = enlargedRadius * 0.5;
    final double horizontalDistance = enlargedRadius * mpSqrt3Over2;

    // Vertices of the first triangle (upward)
    final Offset t1_1 = Offset(position.dx, position.dy - enlargedRadius);
    final Offset t1_2 = Offset(
      position.dx + horizontalDistance,
      position.dy + halfEnlargedRadius,
    );
    final Offset t1_3 = Offset(
      position.dx - horizontalDistance,
      position.dy + halfEnlargedRadius,
    );

    // Vertices of the second triangle (downward)
    final Offset t2_1 = Offset(position.dx, position.dy + enlargedRadius);
    final Offset t2_2 = Offset(
      position.dx + horizontalDistance,
      position.dy - halfEnlargedRadius,
    );
    final Offset t2_3 = Offset(
      position.dx - horizontalDistance,
      position.dy - halfEnlargedRadius,
    );

    final List<Offset> intersectionPoints = [];
    final List<List<Offset>> segmentsForIntersections = [
      [t1_1, t1_2, t2_2, t2_3],
      [t2_2, t2_1, t1_1, t1_2],
      [t1_2, t1_3, t2_1, t2_2],
      [t2_1, t2_3, t1_2, t1_3],
      [t1_3, t1_1, t2_3, t2_1],
      [t2_3, t2_2, t1_3, t1_1],
    ];

    // Find intersection points between pairs of sides
    for (final segments in segmentsForIntersections) {
      Offset? intersection = getLineSegmentIntersection(
        lineSegment1Point1: segments[0],
        lineSegment1Point2: segments[1],
        lineSegment2Point1: segments[2],
        lineSegment2Point2: segments[3],
      );
      if (intersection != null) {
        intersectionPoints.add(intersection);
      }
    }

    Path trianglePath = Path()
      ..moveTo(t1_1.dx, t1_1.dy)
      ..lineTo(intersectionPoints[0].dx, intersectionPoints[0].dy)
      ..lineTo(t2_2.dx, t2_2.dy)
      ..lineTo(intersectionPoints[1].dx, intersectionPoints[1].dy)
      ..lineTo(t1_2.dx, t1_2.dy)
      ..lineTo(intersectionPoints[2].dx, intersectionPoints[2].dy)
      ..lineTo(t2_1.dx, t2_1.dy)
      ..lineTo(intersectionPoints[3].dx, intersectionPoints[3].dy)
      ..lineTo(t1_3.dx, t1_3.dy)
      ..lineTo(intersectionPoints[4].dx, intersectionPoints[4].dy)
      ..lineTo(t2_3.dx, t2_3.dy)
      ..lineTo(intersectionPoints[5].dx, intersectionPoints[5].dy)
      ..close();

    canvas.drawPath(trianglePath, paint);
  }

  static Offset? getLineSegmentIntersection({
    required Offset lineSegment1Point1,
    required Offset lineSegment1Point2,
    required Offset lineSegment2Point1,
    required Offset lineSegment2Point2,
  }) {
    final double x1 = lineSegment1Point1.dx;
    final double y1 = lineSegment1Point1.dy;
    final double x2 = lineSegment1Point2.dx;
    final double y2 = lineSegment1Point2.dy;
    final double x3 = lineSegment2Point1.dx;
    final double y3 = lineSegment2Point1.dy;
    final double x4 = lineSegment2Point2.dx;
    final double y4 = lineSegment2Point2.dy;

    final double denominator = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    if (denominator == 0) {
      return null; // Lines are parallel or collinear
    }

    final double tNumerator = (x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4);
    final double uNumerator = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3));

    final double t = tNumerator / denominator;
    final double u = uNumerator / denominator;

    if (t >= 0 && t <= 1 && u >= 0 && u <= 1) {
      return Offset(x1 + t * (x2 - x1), y1 + t * (y2 - y1));
    }

    return null; // No intersection within the line segments
  }

  static void _drawSquarePoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final Rect squareRect = Rect.fromCenter(
      center: position,
      width: radius * 2,
      height: radius * 2,
    );

    canvas.drawRect(squareRect, paint);
  }

  static void _drawInvertedTrianglePoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double halfRadius = radius * 0.5;
    final double horizontalDistance = radius * mpSqrt3Over2;

    final Path trianglePath = Path()
      ..moveTo(position.dx, position.dy - radius)
      ..lineTo(position.dx + horizontalDistance, position.dy + halfRadius)
      ..lineTo(position.dx - horizontalDistance, position.dy + halfRadius)
      ..close();

    canvas.drawPath(trianglePath, paint);
  }

  static void _drawTriangleWithCenterCirclePoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    _drawTrianglePoint(canvas, position, radius, paint);

    _drawCirclePoint(
      canvas,
      position,
      radius * 0.2,
      THPaint.thPaintBlackBackground,
    );
  }

  static void _drawArrowPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double halfRadius = radius * 0.5;
    final double oneAndAHalfRadius = radius + halfRadius;

    final Path arrowPath = Path()
      ..moveTo(position.dx, position.dy + oneAndAHalfRadius)
      ..lineTo(position.dx + radius, position.dy - oneAndAHalfRadius)
      ..lineTo(position.dx, position.dy)
      ..lineTo(position.dx - radius, position.dy - oneAndAHalfRadius)
      ..close();

    canvas.drawPath(arrowPath, paint);
  }

  static void _drawTrianglePoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double halfRadius = radius * 0.5;
    final double horizontalDistance = radius * mpSqrt3Over2;

    final Path trianglePath = Path()
      ..moveTo(position.dx, position.dy + radius)
      ..lineTo(position.dx + horizontalDistance, position.dy - halfRadius)
      ..lineTo(position.dx - horizontalDistance, position.dy - halfRadius)
      ..close();

    canvas.drawPath(trianglePath, paint);
  }

  static void _drawCirclePoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    canvas.drawCircle(position, radius, paint);
  }

  /// How far strokes reach from the path they are drawn along, with each of
  /// [highlightBorders] as wide as it is drawn: wider than the ones inside it.
  static double strokesReach({
    required Iterable<Paint?> strokes,
    required List<Paint> highlightBorders,
  }) {
    double widest = 0;

    for (final Paint? stroke in strokes) {
      widest = math.max(widest, stroke?.strokeWidth ?? 0);
    }
    for (final Paint highlightBorder in highlightBorders) {
      widest = math.max(
        widest,
        highlightBorder.strokeWidth * ((highlightBorders.length * 2) + 1),
      );
    }

    /// The tip of a sharp corner is the farthest a stroke reaches.
    return widest * mpDefaultStrokeMiterLimit / 2;
  }

  /// How far the shape of [pointPaint] reaches from its point, or the circle
  /// drawn around a Therion symbol or under a label.
  static double pointShapeReach(THPointPaint pointPaint) =>
      (pointPaint.radius * mpPointShapeReachInRadii) +
      strokesReach(
        strokes: <Paint?>[pointPaint.border, pointPaint.fill],
        highlightBorders: pointPaint.highlightBorders,
      );

  /// Draws each of the point's highlight borders wider than the ones inside
  /// it. The widened paints are copies: a painter paints again on each new
  /// recording of the canvas, and widening its own paints would make the
  /// borders grow.
  static void _drawHighlightBorders({
    required Canvas canvas,
    required Offset position,
    required THPointPaint pointPaint,
    required void Function(Canvas, Offset, double, Paint) drawMethod,
  }) {
    int highlightBorderCount = pointPaint.highlightBorders.length;

    for (final Paint highlightBorder in pointPaint.highlightBorders.reversed) {
      drawMethod(
        canvas,
        position,
        pointPaint.radius,
        Paint.from(highlightBorder)
          ..strokeWidth =
              highlightBorder.strokeWidth * ((highlightBorderCount * 2) + 1),
      );

      highlightBorderCount--;
    }
  }

  static void _drawPoint({
    required Canvas canvas,
    required Offset position,
    required THPointPaint pointPaint,
    required void Function(Canvas, Offset, double, Paint) customDrawMethod,
  }) {
    _drawHighlightBorders(
      canvas: canvas,
      position: position,
      pointPaint: pointPaint,
      drawMethod: customDrawMethod,
    );

    if (pointPaint.fill != null) {
      customDrawMethod(canvas, position, pointPaint.radius, pointPaint.fill!);
    }

    if (pointPaint.border != null) {
      customDrawMethod(canvas, position, pointPaint.radius, pointPaint.border!);
    }
  }

  static void _drawTPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    canvas.drawLine(
      Offset(position.dx - radius, position.dy + radius),
      Offset(position.dx + radius, position.dy + radius),
      paint,
    );
    canvas.drawLine(
      Offset(position.dx, position.dy - radius),
      Offset(position.dx, position.dy + radius),
      paint,
    );
  }

  static void _drawInvertedTPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    canvas.drawLine(
      Offset(position.dx - radius, position.dy - radius),
      Offset(position.dx + radius, position.dy - radius),
      paint,
    );
    canvas.drawLine(
      Offset(position.dx, position.dy - radius),
      Offset(position.dx, position.dy + radius),
      paint,
    );
  }

  static void _drawVerticalDiamondPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double verticalRadius = radius * mpDiamondLongerDiagonalRatio;
    final Path diamondPath = Path()
      ..moveTo(position.dx, position.dy - verticalRadius) // Top point
      ..lineTo(position.dx + radius, position.dy) // Right point
      ..lineTo(position.dx, position.dy + verticalRadius) // Bottom point
      ..lineTo(position.dx - radius, position.dy) // Left point
      ..close();

    canvas.drawPath(diamondPath, paint);
  }

  static void _drawHorizontalDiamondPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double horizontalRadius = radius * mpDiamondLongerDiagonalRatio;
    final Path diamondPath = Path()
      ..moveTo(position.dx, position.dy - radius) // Top point
      ..lineTo(position.dx + horizontalRadius, position.dy) // Right point
      ..lineTo(position.dx, position.dy + radius) // Bottom point
      ..lineTo(position.dx - horizontalRadius, position.dy) // Left point
      ..close();

    canvas.drawPath(diamondPath, paint);
  }

  static void _drawExclamationPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    // radius *= 2;
    final Path exclamationPath = Path()
      ..moveTo(position.dx, position.dy + radius) // Top point
      ..lineTo(position.dx, position.dy - radius * 0.1) // Low end bar
      ..moveTo(position.dx, position.dy - radius * 0.6) // Top point point
      ..lineTo(position.dx, position.dy - radius) // Low end point
      ..close();

    canvas.drawPath(exclamationPath, paint);
  }

  static void _drawPlusPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    canvas.drawLine(
      Offset(position.dx - radius, position.dy),
      Offset(position.dx + radius, position.dy),
      paint,
    );
    canvas.drawLine(
      Offset(position.dx, position.dy - radius),
      Offset(position.dx, position.dy + radius),
      paint,
    );
  }

  static void _drawXPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    final double radius45Degrees = radius * mp45DegreesInRad;

    canvas.drawLine(
      Offset(position.dx - radius45Degrees, position.dy - radius45Degrees),
      Offset(position.dx + radius45Degrees, position.dy + radius45Degrees),
      paint,
    );
    canvas.drawLine(
      Offset(position.dx - radius45Degrees, position.dy + radius45Degrees),
      Offset(position.dx + radius45Degrees, position.dy - radius45Degrees),
      paint,
    );
  }

  static void _drawAsteriskPoint(
    Canvas canvas,
    Offset position,
    double radius,
    Paint paint,
  ) {
    _drawPlusPoint(canvas, position, radius, paint);
    _drawXPoint(canvas, position, radius, paint);
  }

  static Rect getScrapBackgroundRect({
    required THScrap scrap,
    required TH2FileEditController th2FileEditController,
  }) {
    final Rect boundingBox = scrap.getBoundingBox(th2FileEditController)!;

    return MPNumericAux.orderedRectExpandedByDelta(
      rect: boundingBox,
      delta: th2FileEditController.getScrapBackgroundPaddingOnCanvas(),
    );
  }
}
