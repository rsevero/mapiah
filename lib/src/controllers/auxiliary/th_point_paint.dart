// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_paint.dart';
import 'package:mapiah/src/painters/types/mp_point_shape_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:material_ui/material_ui.dart';

class THPointPaint {
  final double radius;
  final double rotation;
  final MPPointShapeType type;
  final Paint? border;
  final Paint? fill;
  final List<Paint> highlightBorders;

  /// Non-null when the Therion visualization method should draw a faithful
  /// symbol instead of [type]'s abstract placeholder shape.
  final MPTherionPointSymbol? therionSymbol;

  /// Non-null when the Therion visualization method should draw a text
  /// label (Phase 2.5) instead of [type]'s abstract placeholder shape.
  /// Mutually exclusive with [therionSymbol].
  final MPLabelPaint? labelPaint;

  /// Non-null for a selected point: its Therion symbol or label is drawn
  /// tinted with this color (see `MPSelectionTint`), whatever colors it
  /// uses. Placeholder shapes take the selection color from [border] and
  /// [fill] instead.
  final Color? selectionColor;

  THPointPaint({
    this.radius = mpDefaultPointRadius,
    this.rotation = 0,
    this.type = MPPointShapeType.circle,
    this.border,
    this.fill,
    this.highlightBorders = const [],
    this.therionSymbol,
    this.labelPaint,
    this.selectionColor,
  }) : assert(radius > 0, "Radius must be greater than 0"),
       assert(
         (border != null) || (fill != null),
         "At least one of border or fill must be provided",
       );

  THPointPaint copyWith({
    double? radius,
    double? rotation,
    MPPointShapeType? type,
    Paint? border,
    bool makeBorderPaintNull = false,
    Paint? fill,
    bool makeFillPaintNull = false,
    List<Paint>? highlightBorders,
    MPTherionPointSymbol? therionSymbol,
    bool makeTherionSymbolNull = false,
    MPLabelPaint? labelPaint,
    bool makeLabelPaintNull = false,
    Color? selectionColor,
  }) {
    return THPointPaint(
      radius: radius ?? this.radius,
      rotation: rotation ?? this.rotation,
      type: type ?? this.type,
      border: makeBorderPaintNull ? null : (border ?? this.border),
      fill: makeFillPaintNull ? null : (fill ?? this.fill),
      highlightBorders: highlightBorders ?? this.highlightBorders,
      therionSymbol: makeTherionSymbolNull
          ? null
          : (therionSymbol ?? this.therionSymbol),
      labelPaint: makeLabelPaintNull ? null : (labelPaint ?? this.labelPaint),
      selectionColor: selectionColor ?? this.selectionColor,
    );
  }

  /// A copy that shares no mutable [Paint] or list with this one: [border],
  /// [fill] and the [highlightBorders] list and entries are new objects, so
  /// adjusting the copy cannot change shared or on-screen paints.
  THPointPaint copyWithCopiedPaints() {
    return THPointPaint(
      radius: radius,
      rotation: rotation,
      type: type,
      border: (border == null) ? null : Paint.from(border!),
      fill: (fill == null) ? null : Paint.from(fill!),
      highlightBorders: <Paint>[
        for (final Paint highlightBorder in highlightBorders)
          Paint.from(highlightBorder),
      ],
      therionSymbol: therionSymbol,
      labelPaint: labelPaint,
      selectionColor: selectionColor,
    );
  }
}
