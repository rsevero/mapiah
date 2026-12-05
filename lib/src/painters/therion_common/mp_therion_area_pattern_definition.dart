// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui' as ui;

import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';

/// A resolved Therion area look, keyed by `(MPTherionSymbolSet, THAreaType)`
/// via `getTherionAreaPatternDefinition`: either a pattern tile builder,
/// color and clean flag, or an [MPTherionAreaPainter] that paints the area
/// from its own outline.
class MPTherionAreaPatternDefinition {
  const MPTherionAreaPatternDefinition({
    required ui.Image Function(ui.Color color) this.tileBuilder,
    required this.color,
    required this.cleanBeforeFill,
  }) : painter = null;

  /// An area its macro paints from the area's outline instead of with a
  /// pattern.
  const MPTherionAreaPatternDefinition.painted(
    MPTherionAreaPainter this.painter,
  ) : tileBuilder = null,
      color = const ui.Color(0xFF000000),
      cleanBeforeFill = false;

  /// Builds the pattern tile; null for a [painter] area.
  final ui.Image Function(ui.Color color)? tileBuilder;
  final ui.Color color;
  final bool cleanBeforeFill;

  /// Paints the area from its outline; null for a pattern area.
  final MPTherionAreaPainter? painter;
}
