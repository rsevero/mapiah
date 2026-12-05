// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Therion SBE point types with a Phase 4D drawing: every `p_*_SBE` macro in
/// `uSBE.mp`. SBE is `thTrans.mp`'s default set for all of them, so they draw
/// the same under every Therion visualization method. Point types absent
/// from this map fall through to `thTrans.mp`'s own default set (via
/// [getTherionPointSymbol]), and only then to UIS.
const Map<THPointType, MPTherionPointSymbol> therionSBEPointSymbols = {
  THPointType.altar: MPTherionPointSymbol.altarSBE,
  THPointType.archeoExcavation: MPTherionPointSymbol.archeoExcavationSBE,
  THPointType.audio: MPTherionPointSymbol.audioSBE,
  THPointType.bat: MPTherionPointSymbol.batSBE,
  THPointType.bones: MPTherionPointSymbol.bonesSBE,
  THPointType.danger: MPTherionPointSymbol.dangerSBE,
  THPointType.electricLight: MPTherionPointSymbol.electricLightSBE,
  THPointType.exVoto: MPTherionPointSymbol.exVotoSBE,
  THPointType.gate: MPTherionPointSymbol.gateSBE,
  THPointType.humanBones: MPTherionPointSymbol.humanBonesSBE,
  THPointType.masonry: MPTherionPointSymbol.masonrySBE,
  THPointType.mud: MPTherionPointSymbol.mudSBE,
  THPointType.mudcrack: MPTherionPointSymbol.mudcrackSBE,
  THPointType.namePlate: MPTherionPointSymbol.namePlateSBE,
  THPointType.noWheelchair: MPTherionPointSymbol.noWheelchairSBE,
  THPointType.pendant: MPTherionPointSymbol.pendantSBE,
  THPointType.photo: MPTherionPointSymbol.photoSBE,
  THPointType.seedGermination: MPTherionPointSymbol.seedGerminationSBE,
  THPointType.treeTrunk: MPTherionPointSymbol.treeTrunkSBE,
  THPointType.volcano: MPTherionPointSymbol.volcanoSBE,
  THPointType.walkway: MPTherionPointSymbol.walkwaySBE,
  THPointType.waterDrip: MPTherionPointSymbol.waterDripSBE,
  THPointType.wheelchair: MPTherionPointSymbol.wheelchairSBE,
};

/// Resolves the SBE-specific point symbol for [pointType]. SBE has no
/// subtype-specific point symbols, so [subtype] is ignored.
MPTherionPointSymbol? getTherionSBEPointSymbol({
  required THPointType pointType,
  required String subtype,
}) {
  return therionSBEPointSymbols[pointType];
}
