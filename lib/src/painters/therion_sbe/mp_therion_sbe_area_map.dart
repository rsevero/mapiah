// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pillar_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pillar_with_curtains_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalactite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalactite_stalagmite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalagmite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_area_pattern_tiles_sbe.dart';

/// One entry per `a_*_SBE` macro in `uSBE.mp` (Phase 4D). Only
/// `a_mudcrack_SBE` is a repeating pattern; the others paint the area from
/// its outline. SBE is `thTrans.mp`'s default for every one of these area
/// types.
final Map<THAreaType, MPTherionAreaPatternDefinition>
_sbeAreaDefinitions = <THAreaType, MPTherionAreaPatternDefinition>{
  THAreaType.mudcrack: MPTherionAreaPatternDefinition(
    tileBuilder: MPTherionAreaPatternTilesSBE.buildMudcrackTile,
    color: THPaint.thPaintTherionBorder.color,
    cleanBeforeFill: true,
  ),
  THAreaType.pillar: const MPTherionAreaPatternDefinition.painted(
    MPPillarSBEAreaPainter(),
  ),
  THAreaType.pillarWithCurtains: const MPTherionAreaPatternDefinition.painted(
    MPPillarWithCurtainsSBEAreaPainter(),
  ),
  THAreaType.stalactite: const MPTherionAreaPatternDefinition.painted(
    MPStalactiteSBEAreaPainter(),
  ),
  THAreaType.stalactiteStalagmite: const MPTherionAreaPatternDefinition.painted(
    MPStalactiteStalagmiteSBEAreaPainter(),
  ),
  THAreaType.stalagmite: const MPTherionAreaPatternDefinition.painted(
    MPStalagmiteSBEAreaPainter(),
  ),
};

/// Resolves the SBE area look for [areaType], or null for every area type
/// SBE doesn't define.
MPTherionAreaPatternDefinition? getTherionSBEAreaPatternDefinition(
  THAreaType areaType,
) {
  return _sbeAreaDefinitions[areaType];
}
