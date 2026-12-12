// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_therion_area_pattern_tiles_skbb.dart';

/// One entry per [THAreaType] with a Phase 4B Therion SKBB pattern tile.
/// Colors are Therion's own: every SKBB pattern is drawn in black.
/// `THAreaType.bedrock` is intentionally absent: `a_bedrock_SKBB` is a bare
/// `thclean`, i.e. the plain unpatterned fill Mapiah already renders.
final Map<THAreaType, ui.Image Function(ui.Color)> _tileBuilders = {
  THAreaType.water: MPTherionAreaPatternTilesSKBB.buildWaterTile,
  THAreaType.sump: MPTherionAreaPatternTilesSKBB.buildSumpTile,
  THAreaType.clay: MPTherionAreaPatternTilesSKBB.buildClayTile,
  THAreaType.ice: MPTherionAreaPatternTilesSKBB.buildIceTile,
  THAreaType.snow: MPTherionAreaPatternTilesSKBB.buildSnowTile,
  THAreaType.blocks: MPTherionAreaPatternTilesSKBB.buildBlocksTile,
  THAreaType.pebbles: MPTherionAreaPatternTilesSKBB.buildPebblesTile,
  THAreaType.debris: MPTherionAreaPatternTilesSKBB.buildDebrisTile,
};

final Map<THAreaType, ui.Color> mpTherionSKBBAreaPatternColors = {
  THAreaType.water: THPaint.thPaintTherionBorder.color,
  THAreaType.sump: THPaint.thPaintTherionBorder.color,
  THAreaType.clay: THPaint.thPaintTherionBorder.color,
  THAreaType.ice: THPaint.thPaintTherionBorder.color,
  THAreaType.snow: THPaint.thPaintTherionBorder.color,
  THAreaType.blocks: THPaint.thPaintTherionBorder.color,
  THAreaType.pebbles: THPaint.thPaintTherionBorder.color,
  THAreaType.debris: THPaint.thPaintTherionBorder.color,
};

/// Resolves the SKBB-specific area pattern tile definition for [areaType].
/// Returns null for every area type SKBB doesn't define its own tile for
/// (including `bedrock`, which is deliberately unpatterned), letting the
/// caller ([getTherionAreaPatternDefinition]) fall through to `thTrans.mp`'s
/// own default set for this area type, and only then to UIS.
MPTherionAreaPatternDefinition? getTherionSKBBAreaPatternDefinition(
  THAreaType areaType,
) {
  final ui.Image Function(ui.Color)? tileBuilder = _tileBuilders[areaType];
  final ui.Color? color = mpTherionSKBBAreaPatternColors[areaType];

  if (tileBuilder == null || color == null) {
    return null;
  }

  return MPTherionAreaPatternDefinition(
    tileBuilder: tileBuilder,
    color: color,
    // None of these SKBB macros `thclean`s the whole area: they draw their
    // pattern straight over what lies beneath (`a_blocks_SKBB` cleans only
    // each of its own blocks, which its tile does).
    cleanBeforeFill: false,
  );
}
