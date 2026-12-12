// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';
import 'package:mapiah/src/painters/types/mp_line_paint_type.dart';
import 'package:material_ui/material_ui.dart';

class THLinePaint {
  final Paint? primaryPaint;
  final Paint? secondaryPaint;
  final Paint? fillPaint;
  final List<Paint> highlightBorders;
  final MPLinePaintType type;

  /// True for Therion area patterns whose `.mp` macro calls `thclean`
  /// before filling with the pattern (e.g. `a_water_UIS`), so the erased
  /// background shows through gaps in the pattern instead of whatever was
  /// drawn underneath.
  final bool cleanBeforeFill;

  /// Paints a Therion area from its outline in place of [fillPaint], for
  /// area macros that aren't a repeating pattern.
  final MPTherionAreaPainter? areaPainter;

  /// Opacity the whole fill (the clean, [fillPaint] or [areaPainter]) is
  /// composited with, as one layer; the stroke is not affected. 1.0 draws
  /// the fill as is.
  final double fillOpacity;

  THLinePaint({
    this.primaryPaint,
    this.secondaryPaint,
    this.fillPaint,
    this.highlightBorders = const [],
    this.type = MPLinePaintType.continuous,
    this.cleanBeforeFill = false,
    this.areaPainter,
    this.fillOpacity = 1.0,
  });

  THLinePaint copyWith({
    Paint? primaryPaint,
    bool makePrimaryPaintNull = false,
    Paint? secondaryPaint,
    bool makeSecondaryPaintNull = false,
    Paint? fillPaint,
    bool makeFillPaintNull = false,
    List<Paint>? highlightBorders,
    MPLinePaintType? type,
    bool? cleanBeforeFill,
    MPTherionAreaPainter? areaPainter,
    bool makeAreaPainterNull = false,
    double? fillOpacity,
  }) {
    return THLinePaint(
      primaryPaint: makePrimaryPaintNull
          ? null
          : (primaryPaint ?? this.primaryPaint),
      secondaryPaint: makeSecondaryPaintNull
          ? null
          : (secondaryPaint ?? this.secondaryPaint),
      fillPaint: makeFillPaintNull ? null : (fillPaint ?? this.fillPaint),
      highlightBorders: highlightBorders ?? this.highlightBorders,
      type: type ?? this.type,
      cleanBeforeFill: cleanBeforeFill ?? this.cleanBeforeFill,
      areaPainter: makeAreaPainterNull
          ? null
          : (areaPainter ?? this.areaPainter),
      fillOpacity: fillOpacity ?? this.fillOpacity,
    );
  }

  /// A copy that shares no mutable [Paint] or list with this one: every
  /// paint and the [highlightBorders] list and entries are new objects, so
  /// adjusting the copy cannot change shared or on-screen paints.
  THLinePaint copyWithCopiedPaints() {
    return THLinePaint(
      primaryPaint: (primaryPaint == null) ? null : Paint.from(primaryPaint!),
      secondaryPaint: (secondaryPaint == null)
          ? null
          : Paint.from(secondaryPaint!),
      fillPaint: (fillPaint == null) ? null : Paint.from(fillPaint!),
      highlightBorders: <Paint>[
        for (final Paint highlightBorder in highlightBorders)
          Paint.from(highlightBorder),
      ],
      type: type,
      cleanBeforeFill: cleanBeforeFill,
      areaPainter: areaPainter,
      fillOpacity: fillOpacity,
    );
  }
}
