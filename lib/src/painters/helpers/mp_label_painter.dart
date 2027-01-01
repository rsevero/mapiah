// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_data.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_paint.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/types/th_label_size.dart';
import 'package:material_ui/material_ui.dart';

/// Draws Phase 2.5 text-mode point labels: plain text with a white
/// background box, and the passage-height decorated containers. Two numbers
/// (`process_updownlabel` in Therion) share a capsule split by a divider; a
/// signed single number (`process_uplabel`/`process_downlabel`) gets half of
/// that same capsule, rounded on its sign's side; an unsigned single number
/// (`process_circledlabel`) gets a circle. Therion strokes these containers
/// with its thinnest pen (`PenD`) and never fills them; Mapiah fills them
/// with the same white background as plain-text labels anyway, purely for
/// on-canvas readability over busy scrap content — like the plain-text
/// background box itself, this fill has no equivalent in Therion's own
/// (frameless) output.
abstract final class MPLabelPainter {
  /// Readability floor from the roadmap: font size never shrinks below this
  /// many logical screen pixels, unlike geometric symbols which keep
  /// shrinking with zoom.
  static const double _minFontSizePixels = 8;

  static const double _horizontalMarginFactor = 0.35;
  static const double _verticalMarginFactor = 0.25;
  static const double _lineSpacingFactor = 0.15;

  /// Draws [labelPaint] anchored at [anchor]. The canvas [MPInteractionAux]
  /// hands to point painters is never pre-rotated by a point's own
  /// orientation (unlike the Therion *symbol* path, which wraps its drawing
  /// in `canvas.rotate(pointPaint.rotation)`), so simply not rotating here
  /// already reproduces Therion's `horiz_labels` behaviour: labels always
  /// stay upright regardless of the point's orientation option.
  ///
  /// [TH2FileEditController.transformCanvas] applies a `canvas.scale(1, -1)`
  /// Y-flip ahead of every element painter (Mapiah keeps Therion's Y-down
  /// convention on top of Flutter's Y-down screen space). Symbols and
  /// geometric shapes don't care about that mirroring, but glyph rendering
  /// does — left uncorrected, text paints upside down. Undo it locally for
  /// this subtree only, so label geometry can be authored in normal
  /// (non-flipped) coordinates.
  static void drawTherionLabel({
    required Canvas canvas,
    required MPLabelPaint labelPaint,
    required Offset anchor,
    required MPSymbolUnit symbolUnit,
  }) {
    drawBackground(
      canvas: canvas,
      labelPaint: labelPaint,
      anchor: anchor,
      symbolUnit: symbolUnit,
    );
    drawForeground(
      canvas: canvas,
      labelPaint: labelPaint,
      anchor: anchor,
      symbolUnit: symbolUnit,
    );
  }

  /// Draws only the filled white background every label mode sits on
  /// (readability, not Therion-faithfulness — see the class doc). Callers
  /// that want the anchor circle to sit above this fill but below the
  /// container outlines and text call this first, then draw the circle,
  /// then [drawForeground].
  static void drawBackground({
    required Canvas canvas,
    required MPLabelPaint labelPaint,
    required Offset anchor,
    required MPSymbolUnit symbolUnit,
  }) {
    final double fontSize = _resolveFontSize(labelPaint.size, symbolUnit);

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(1, -1);

    switch (labelPaint.data.mode) {
      case MPLabelMode.plain:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            _plainBox(labelPaint, fontSize),
            Radius.circular(fontSize * _verticalMarginFactor),
          ),
          labelPaint.backgroundFill,
        );
      case MPLabelMode.passageHeightUnsigned:
        canvas.drawOval(
          _circleBox(labelPaint, fontSize, labelPaint.data.plusText ?? ''),
          labelPaint.backgroundFill,
        );
      case MPLabelMode.passageHeightPos:
        canvas.drawPath(
          _halfCapsuleShape(
            labelPaint,
            fontSize,
            labelPaint.data.plusText ?? '',
            roundedTop: true,
          ),
          labelPaint.backgroundFill,
        );
      case MPLabelMode.passageHeightNeg:
        canvas.drawPath(
          _halfCapsuleShape(
            labelPaint,
            fontSize,
            labelPaint.data.minusText ?? '',
            roundedTop: false,
          ),
          labelPaint.backgroundFill,
        );
      case MPLabelMode.passageHeightPosNeg:
        final Rect box = _passageHeightPosNegBox(labelPaint, fontSize);

        canvas.drawRRect(
          RRect.fromRectAndRadius(box, Radius.circular(box.width / 2)),
          labelPaint.backgroundFill,
        );
    }

    canvas.restore();
  }

  /// Draws everything except the filled background: the label text and, for
  /// the passage-height modes, their stroked containers.
  static void drawForeground({
    required Canvas canvas,
    required MPLabelPaint labelPaint,
    required Offset anchor,
    required MPSymbolUnit symbolUnit,
  }) {
    final double fontSize = _resolveFontSize(labelPaint.size, symbolUnit);

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(1, -1);

    switch (labelPaint.data.mode) {
      case MPLabelMode.plain:
        _drawPlainText(canvas, labelPaint, fontSize);
      case MPLabelMode.passageHeightPos:
        _drawPassageHeightPos(canvas, labelPaint, fontSize, symbolUnit);
      case MPLabelMode.passageHeightNeg:
        _drawPassageHeightNeg(canvas, labelPaint, fontSize, symbolUnit);
      case MPLabelMode.passageHeightPosNeg:
        _drawPassageHeightPosNeg(canvas, labelPaint, fontSize, symbolUnit);
      case MPLabelMode.passageHeightUnsigned:
        _drawPassageHeightUnsigned(canvas, labelPaint, fontSize, symbolUnit);
    }

    canvas.restore();
  }

  /// The canvas area of [labelPaint] anchored at [anchor], with its text laid
  /// out as it is drawn, however long it is.
  static Rect bounds({
    required MPLabelPaint labelPaint,
    required Offset anchor,
    required MPSymbolUnit symbolUnit,
  }) {
    final double fontSize = _resolveFontSize(labelPaint.size, symbolUnit);
    final Rect box = switch (labelPaint.data.mode) {
      MPLabelMode.plain => _plainBox(labelPaint, fontSize),
      MPLabelMode.passageHeightUnsigned => _circleBox(
        labelPaint,
        fontSize,
        labelPaint.data.plusText ?? '',
      ),
      MPLabelMode.passageHeightPos => _halfCapsuleBox(
        labelPaint,
        fontSize,
        labelPaint.data.plusText ?? '',
      ),
      MPLabelMode.passageHeightNeg => _halfCapsuleBox(
        labelPaint,
        fontSize,
        labelPaint.data.minusText ?? '',
      ),
      MPLabelMode.passageHeightPosNeg => _passageHeightPosNegBox(
        labelPaint,
        fontSize,
      ),
    };

    /// The box is drawn upright, on a canvas whose Y axis points up.
    return Rect.fromLTRB(
      anchor.dx + box.left,
      anchor.dy - box.bottom,
      anchor.dx + box.right,
      anchor.dy - box.top,
    ).inflate(fontSize);
  }

  static double _resolveFontSize(THLabelSize size, MPSymbolUnit symbolUnit) {
    final double fontSize = symbolUnit.pointCanvasValue * size.multiplier;
    final double minFontSize =
        _minFontSizePixels /
        (symbolUnit.canvasScale * symbolUnit.devicePixelRatio);

    return fontSize < minFontSize ? minFontSize : fontSize;
  }

  static Rect _plainBox(MPLabelPaint labelPaint, double fontSize) {
    final _TextBlock block = _TextBlock.layOut(
      lines: labelPaint.data.lines,
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final double marginX = fontSize * _horizontalMarginFactor;
    final double marginY = fontSize * _verticalMarginFactor;
    final Size boxSize = Size(
      block.width + (marginX * 2),
      block.height + (marginY * 2),
    );
    final Offset boxOrigin = _boxOrigin(labelPaint.align, boxSize);

    return boxOrigin & boxSize;
  }

  static void _drawPlainText(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
  ) {
    final _TextBlock block = _TextBlock.layOut(
      lines: labelPaint.data.lines,
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final double marginX = fontSize * _horizontalMarginFactor;
    final double marginY = fontSize * _verticalMarginFactor;
    final Rect box = _plainBox(labelPaint, fontSize);

    block.paint(canvas, Offset(box.left + marginX, box.top + marginY));
  }

  /// Ceiling-only ("+"): the top half of [_drawPassageHeightPosNeg]'s
  /// capsule — rounded top, flat bottom.
  static void _drawPassageHeightPos(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
  ) {
    _drawSingleNumberHalfCapsule(
      canvas,
      labelPaint,
      fontSize,
      symbolUnit,
      labelPaint.data.plusText ?? '',
      roundedTop: true,
    );
  }

  /// Floor-only ("-"): the bottom half of [_drawPassageHeightPosNeg]'s
  /// capsule — rounded bottom, flat top.
  static void _drawPassageHeightNeg(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
  ) {
    _drawSingleNumberHalfCapsule(
      canvas,
      labelPaint,
      fontSize,
      symbolUnit,
      labelPaint.data.minusText ?? '',
      roundedTop: false,
    );
  }

  static void _drawPassageHeightUnsigned(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
  ) {
    _drawSingleNumberCircle(
      canvas,
      labelPaint,
      fontSize,
      symbolUnit,
      labelPaint.data.plusText ?? '',
    );
  }

  static Rect _circleBox(
    MPLabelPaint labelPaint,
    double fontSize,
    String text,
  ) {
    final _TextBlock block = _TextBlock.layOut(
      lines: [text],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final double marginX = fontSize * _horizontalMarginFactor;
    final double marginY = fontSize * _verticalMarginFactor;
    final double markedWidth = block.width + (marginX * 2);
    final double markedHeight = block.height + (marginY * 2);
    final double diameter = markedWidth > markedHeight
        ? markedWidth
        : markedHeight;
    final Size boxSize = Size(diameter, diameter);
    final Offset boxOrigin = _boxOrigin(labelPaint.align, boxSize);

    return boxOrigin & boxSize;
  }

  /// An unsigned single passage-height number gets a circle just large
  /// enough to hold its (usually square-ish) text block.
  static void _drawSingleNumberCircle(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
    String text,
  ) {
    final _TextBlock block = _TextBlock.layOut(
      lines: [text],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final Rect box = _circleBox(labelPaint, fontSize, text);

    canvas.drawOval(box, _containerStroke(labelPaint, symbolUnit));
    block.paintCentered(canvas, box);
  }

  /// A signed single passage-height number (ceiling-only or floor-only)
  /// gets half of the two-number capsule from [_drawPassageHeightPosNeg]:
  /// rounded on the side matching its sign, flat on the other, so the shape
  /// itself reads as "the top/bottom half" of that capsule.
  ///
  /// The straight segment drops [_verticalMarginFactor]'s padding almost
  /// entirely (the full semicircular cap already gives the text plenty of
  /// room), so the shape doesn't read as an elongated capsule stretched
  /// well past its own text.
  static const double _halfCapsuleStraightMarginFactor = 0.02;

  static Rect _halfCapsuleBox(
    MPLabelPaint labelPaint,
    double fontSize,
    String text,
  ) {
    final _TextBlock block = _TextBlock.layOut(
      lines: [text],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final double marginX = fontSize * _horizontalMarginFactor;
    final double straightMarginY = fontSize * _halfCapsuleStraightMarginFactor;
    final double radius = (block.width + (marginX * 2)) / 2;
    final Size boxSize = Size(
      radius * 2,
      block.height + (straightMarginY * 2) + radius,
    );
    final Offset boxOrigin = _boxOrigin(labelPaint.align, boxSize);

    return boxOrigin & boxSize;
  }

  static Path _halfCapsuleShape(
    MPLabelPaint labelPaint,
    double fontSize,
    String text, {
    required bool roundedTop,
  }) {
    final Rect box = _halfCapsuleBox(labelPaint, fontSize, text);

    return roundedTop ? _capsuleTopHalf(box) : _capsuleBottomHalf(box);
  }

  static void _drawSingleNumberHalfCapsule(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
    String text, {
    required bool roundedTop,
  }) {
    final _TextBlock block = _TextBlock.layOut(
      lines: [text],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final Rect box = _halfCapsuleBox(labelPaint, fontSize, text);
    final Path shape = roundedTop
        ? _capsuleTopHalf(box)
        : _capsuleBottomHalf(box);

    canvas.drawPath(shape, _containerStroke(labelPaint, symbolUnit));
    block.paintCentered(canvas, box);
  }

  /// A semicircular bulge on top (radius = half the box width), flat bottom.
  static Path _capsuleTopHalf(Rect box) {
    final double radius = box.width / 2;
    final double straightTop = box.top + radius;

    return Path()
      ..moveTo(box.left, box.bottom)
      ..lineTo(box.left, straightTop)
      ..arcToPoint(
        Offset(box.right, straightTop),
        radius: Radius.circular(radius),
        clockwise: true,
      )
      ..lineTo(box.right, box.bottom)
      ..close();
  }

  /// A semicircular bulge on the bottom (radius = half the box width), flat
  /// top.
  static Path _capsuleBottomHalf(Rect box) {
    final double radius = box.width / 2;
    final double straightBottom = box.bottom - radius;

    return Path()
      ..moveTo(box.left, box.top)
      ..lineTo(box.left, straightBottom)
      ..arcToPoint(
        Offset(box.right, straightBottom),
        radius: Radius.circular(radius),
        clockwise: false,
      )
      ..lineTo(box.right, box.top)
      ..close();
  }

  /// Two passage-height numbers (ceiling above, floor below) share a
  /// capsule (a stadium: straight sides, semicircular top and bottom caps),
  /// split by a horizontal divider.
  static Rect _passageHeightPosNegBox(
    MPLabelPaint labelPaint,
    double fontSize,
  ) {
    final _TextBlock plusBlock = _TextBlock.layOut(
      lines: [labelPaint.data.plusText ?? ''],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final _TextBlock minusBlock = _TextBlock.layOut(
      lines: [labelPaint.data.minusText ?? ''],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final double marginX = fontSize * _horizontalMarginFactor;
    final double marginY = fontSize * _verticalMarginFactor;
    final double halfHeight =
        (plusBlock.height > minusBlock.height
            ? plusBlock.height
            : minusBlock.height) +
        marginY;
    final double width =
        (plusBlock.width > minusBlock.width
            ? plusBlock.width
            : minusBlock.width) +
        (marginX * 2);
    final Size boxSize = Size(width, halfHeight * 2);
    final Offset boxOrigin = _boxOrigin(labelPaint.align, boxSize);

    return boxOrigin & boxSize;
  }

  static void _drawPassageHeightPosNeg(
    Canvas canvas,
    MPLabelPaint labelPaint,
    double fontSize,
    MPSymbolUnit symbolUnit,
  ) {
    final _TextBlock plusBlock = _TextBlock.layOut(
      lines: [labelPaint.data.plusText ?? ''],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final _TextBlock minusBlock = _TextBlock.layOut(
      lines: [labelPaint.data.minusText ?? ''],
      fontSize: fontSize,
      color: labelPaint.textColor,
    );
    final Rect box = _passageHeightPosNegBox(labelPaint, fontSize);
    final Paint containerStroke = _containerStroke(labelPaint, symbolUnit);

    canvas.drawRRect(
      RRect.fromRectAndRadius(box, Radius.circular(box.width / 2)),
      containerStroke,
    );
    canvas.drawLine(
      Offset(box.left, box.center.dy),
      Offset(box.right, box.center.dy),
      containerStroke,
    );

    plusBlock.paintCentered(
      canvas,
      Rect.fromLTRB(box.left, box.top, box.right, box.center.dy),
    );
    minusBlock.paintCentered(
      canvas,
      Rect.fromLTRB(box.left, box.center.dy, box.right, box.bottom),
    );
  }

  /// Therion's `p_label` dispatcher (`thText.mp`) picks up `PenD`, its
  /// thinnest pen, before stroking any passage-height container.
  static Paint _containerStroke(
    MPLabelPaint labelPaint,
    MPSymbolUnit symbolUnit,
  ) {
    return Paint.from(labelPaint.divider)
      ..strokeWidth = mpTherionPenD * symbolUnit.pointCanvasValue;
  }

  /// Returns the top-left corner of a box of [boxSize] such that the corner
  /// or edge named by [align] sits at the origin (the anchor point), mirroring
  /// Therion's `.urt`/`.ulft`/etc. label alignment macros: e.g. `topRight`
  /// means the text appears up and to the right of the anchor, so the
  /// anchor is the box's bottom-left corner.
  static Offset _boxOrigin(THOptionChoicesAlignType align, Size boxSize) {
    final double width = boxSize.width;
    final double height = boxSize.height;

    switch (align) {
      case THOptionChoicesAlignType.topLeft:
        return Offset(-width, -height);
      case THOptionChoicesAlignType.top:
        return Offset(-width / 2, -height);
      case THOptionChoicesAlignType.topRight:
        return Offset(0, -height);
      case THOptionChoicesAlignType.left:
        return Offset(-width, -height / 2);
      case THOptionChoicesAlignType.center:
        return Offset(-width / 2, -height / 2);
      case THOptionChoicesAlignType.right:
        return Offset(0, -height / 2);
      case THOptionChoicesAlignType.bottomLeft:
        return Offset(-width, 0);
      case THOptionChoicesAlignType.bottom:
        return Offset(-width / 2, 0);
      case THOptionChoicesAlignType.bottomRight:
        return Offset(0, 0);
    }
  }
}

/// Lays out one [TextPainter] per line and exposes the combined block size.
class _TextBlock {
  final List<TextPainter> painters;
  final double width;
  final double height;

  const _TextBlock._(this.painters, this.width, this.height);

  factory _TextBlock.layOut({
    required List<String> lines,
    required double fontSize,
    required Color color,
  }) {
    final TextStyle style = TextStyle(fontSize: fontSize, color: color);
    final List<TextPainter> painters = lines.map((String line) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: line, style: style),
        textDirection: TextDirection.ltr,
      );

      painter.layout();

      return painter;
    }).toList();

    final double width = painters.fold(
      0.0,
      (double previous, TextPainter painter) =>
          previous > painter.width ? previous : painter.width,
    );
    final double lineSpacing = fontSize * MPLabelPainter._lineSpacingFactor;
    final int lineGapCount = painters.isEmpty ? 0 : painters.length - 1;
    final double height =
        painters.fold(
          0.0,
          (double sum, TextPainter painter) => sum + painter.height,
        ) +
        (lineSpacing * lineGapCount);

    return _TextBlock._(painters, width, height);
  }

  void paint(Canvas canvas, Offset topLeft) {
    double dy = topLeft.dy;
    final double lineSpacing = painters.isEmpty
        ? 0.0
        : painters.first.height * MPLabelPainter._lineSpacingFactor;

    for (final TextPainter painter in painters) {
      painter.paint(
        canvas,
        Offset(topLeft.dx + ((width - painter.width) / 2), dy),
      );
      dy += painter.height + lineSpacing;
    }
  }

  void paintCentered(Canvas canvas, Rect box) {
    paint(
      canvas,
      Offset(box.center.dx - (width / 2), box.center.dy - (height / 2)),
    );
  }
}
