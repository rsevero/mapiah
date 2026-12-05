// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:material_ui/material_ui.dart';

/// One entry per [THAreaType] with a Therion UIS pattern tile
/// (`MPVisualControllerBase._getTherionUISAreaPatternPaint`) — independent
/// of the `THLinePaint` used by Mapiah's unrelated placeholder area
/// renderer. Colors are Therion's own: every UIS pattern is drawn in black,
/// never in the placeholder palette.
final Map<THAreaType, Color> mpTherionAreaPatternColors = {
  THAreaType.water: THPaint.thPaintTherionBorder.color,
  THAreaType.sump: THPaint.thPaintTherionBorder.color,
  THAreaType.debris: THPaint.thPaintTherionBorder.color,
  THAreaType.flowstone: THPaint.thPaintTherionBorder.color,
  THAreaType.moonmilk: THPaint.thPaintTherionBorder.color,
  THAreaType.sand: THPaint.thPaintTherionBorder.color,
};
