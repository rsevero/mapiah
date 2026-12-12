// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/painters/therion_aut/mp_therion_area_pattern_tiles_aut.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';

/// One entry per [THAreaType] with a Phase 4C Therion AUT pattern tile.
/// Colors are Therion's own: every AUT pattern is drawn in black. The light
/// blue `col_water_bg` under the water and sump patterns is part of their
/// tiles.
final Map<THAreaType, ui.Image Function(ui.Color)> _tileBuilders = {
  THAreaType.water: MPTherionAreaPatternTilesAUT.buildWaterTile,
  THAreaType.sump: MPTherionAreaPatternTilesAUT.buildSumpTile,
  THAreaType.sand: MPTherionAreaPatternTilesAUT.buildSandTile,
  THAreaType.clay: MPTherionAreaPatternTilesAUT.buildSandTile,
  THAreaType.pebbles: MPTherionAreaPatternTilesAUT.buildPebblesTile,
  THAreaType.debris: MPTherionAreaPatternTilesAUT.buildDebrisTile,
  THAreaType.ice: MPTherionAreaPatternTilesAUT.buildIceTile,
  THAreaType.snow: MPTherionAreaPatternTilesAUT.buildSnowTile,
  THAreaType.blocks: MPTherionAreaPatternTilesAUT.buildBlocksTile,
  THAreaType.flowstone: MPTherionAreaPatternTilesAUT.buildFlowstoneTile,
};

final Map<THAreaType, ui.Color> mpTherionAUTAreaPatternColors = {
  THAreaType.water: THPaint.thPaintTherionBorder.color,
  THAreaType.sump: THPaint.thPaintTherionBorder.color,
  THAreaType.sand: THPaint.thPaintTherionBorder.color,
  THAreaType.clay: THPaint.thPaintTherionBorder.color,
  THAreaType.pebbles: THPaint.thPaintTherionBorder.color,
  THAreaType.debris: THPaint.thPaintTherionBorder.color,
  THAreaType.ice: THPaint.thPaintTherionBorder.color,
  THAreaType.snow: THPaint.thPaintTherionBorder.color,
  THAreaType.blocks: THPaint.thPaintTherionBorder.color,
  THAreaType.flowstone: THPaint.thPaintTherionBorder.color,
};

/// The AUT areas whose `uAUT.mp` macro `thclean`s the whole area before
/// filling it. The others draw their pattern straight over what lies
/// beneath (`a_debris_AUT` and `a_blocks_AUT` clean only each of their own
/// blocks, which their tiles do).
const Set<THAreaType> _autAreaPatternClean = <THAreaType>{
  THAreaType.water,
  THAreaType.sump,
  THAreaType.ice,
  THAreaType.flowstone,
};

/// Resolves the AUT-specific area pattern tile definition for [areaType].
/// Returns null for every area type AUT doesn't define its own tile for,
/// letting the caller ([getTherionAreaPatternDefinition]) fall through to
/// `thTrans.mp`'s own default set for this area type, and only then to
/// UIS.
MPTherionAreaPatternDefinition? getTherionAUTAreaPatternDefinition(
  THAreaType areaType,
) {
  final ui.Image Function(ui.Color)? tileBuilder = _tileBuilders[areaType];
  final ui.Color? color = mpTherionAUTAreaPatternColors[areaType];

  if (tileBuilder == null || color == null) {
    return null;
  }

  return MPTherionAreaPatternDefinition(
    tileBuilder: tileBuilder,
    color: color,
    cleanBeforeFill: _autAreaPatternClean.contains(areaType),
  );
}
