// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// A Therion UIS point symbol's own paint definition — independent of
/// `THPointPaint`, which belongs to Mapiah's placeholder renderer. Exactly
/// the fields a symbol's `.mp` macro actually uses (`thfill`/`thdraw`) are
/// non-null, so a draw method never has to guess which pass it's in.
class MPTherionSymbolPaint {
  const MPTherionSymbolPaint({this.border, this.fill});

  final Paint? border;
  final Paint? fill;
}

/// One entry per [MPTherionPointSymbol], transcribed from `thPoint.mp`:
/// [MPTherionSymbolPaint.border] is set whenever the macro `thdraw`s,
/// [MPTherionSymbolPaint.fill] whenever it `thfill`s (directly or, for
/// [MPTherionPointSymbol.waterFlowIntermittentUIS], by delegating to
/// [MPTherionPointSymbol.waterFlowPermanentUIS]). Colors are Therion's own:
/// [THPaint.thPaintTherionBorder] and [THPaint.thPaintTherionFill], black,
/// never the placeholder palette. Parts a macro gives a color of its own
/// (red, white, grey, `col_water_bg`) keep it in the draw method.
final Map<MPTherionPointSymbol, MPTherionSymbolPaint> mpTherionSymbolPaints = {
  MPTherionPointSymbol.airDraughtUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.airDraughtWinterUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.airDraughtSummerUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.anastomosisUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.archeoMaterialUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.blocksUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.campUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.continuationUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.crystalUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.curtainUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.curtainsUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.debrisUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discPillarUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discPillarsUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discStalactiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discStalactitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discStalagmiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.discStalagmitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.diskUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.digUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.entranceUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.flowstoneUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.fluteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gradientUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.guanoUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.helictiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.helictitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.iceUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.karrenUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.lowEndUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.moonmilkUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.narrowEndUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  // Fill-only: p_paleomaterial_UIS has no thdraw at all.
  MPTherionPointSymbol.paleoMaterialUIS: MPTherionSymbolPaint(
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.pebblesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pillarUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pillarsUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pillarWithCurtainsUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pillarsWithCurtainsUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.popcornUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.sandUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.scallopUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.sodaStrawUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalactiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalactitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalactiteStalagmiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalactitesStalagmitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalagmiteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalagmitesUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.wallCalciteUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  // p_waterflow_intermittent_UIS delegates its fill behaviour to
  // p_waterflow_permanent_UIS (thdrawoptions(dashed ...); p_waterflow_
  // permanent_UIS(...)), so it's fill-and-border too, not border-only.
  MPTherionPointSymbol.waterFlowIntermittentUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.waterFlowPaleoUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.waterFlowPermanentUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.waterUIS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),

  // SKBB (Phase 4B): border/fill only where the p_*_SKBB macro actually
  // thdraw/thfill's.
  MPTherionPointSymbol.anchorSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.boreholeSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.bridgeSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.campSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.cavePearlSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.claySKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.fixedLadderSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gradientSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.handrailSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.noEquipmentSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.ropeLadderSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.ropeSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.sinkSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.snowSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.springSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stationPaintedSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stepsSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.traverseSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.viaFerrataSKBB: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),

  // AUT (Phase 4C), same convention as UIS/SKBB above.
  MPTherionPointSymbol.airDraughtAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.blocksAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.breakdownChokeAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.clayAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.clayChokeAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.clayTreeAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.crystalAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.debrisAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.entranceAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.gradientAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.iceAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.icePillarAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.iceStalactiteAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.iceStalagmiteAUT: MPTherionSymbolPaint(
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.pebblesAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pillarAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.sandAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.sinkAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.springAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalactiteAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stalagmiteAUT: MPTherionSymbolPaint(
    fill: THPaint.thPaintTherionFill,
  ),
  MPTherionPointSymbol.stationTemporaryAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.waterAUT: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
    fill: THPaint.thPaintTherionFill,
  ),

  // SBE (Phase 4D): every `p_*_SBE` macro draws one MetaPost picture whose
  // black fills and strokes take this border color (see [MPSBEPicture]).
  MPTherionPointSymbol.altarSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.archeoExcavationSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.audioSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.batSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.bonesSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.dangerSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.electricLightSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.exVotoSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gateSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.humanBonesSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.masonrySBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.mudSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.mudcrackSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.nameplateSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.noWheelchairSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.pendantSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.photoSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.seedGerminationSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.treeTrunkSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.volcanoSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.walkwaySBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.waterDripSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.wheelchairSBE: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),

  // ASF (Phase 4E): every `p_*_ASF` macro draws in Therion's black.
  MPTherionPointSymbol.bedrockASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.rimstoneDamASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.rimstonePoolASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.rootASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stationFixedASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stationNaturalASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.stationTemporaryASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.vegetableDebrisASF: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),

  // BCRA (Phase 4E): `p_gradient_BCRA` fills in Therion's black.
  MPTherionPointSymbol.gradientBCRA: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),

  // NSS (Phase 4E): every `p_*_NSS` macro strokes in Therion's black.
  MPTherionPointSymbol.aragoniteNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.breakdownChokeNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.flowstoneChokeNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gradientNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gypsumFlowerNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.gypsumNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.lowEndNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.raftConeNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
  MPTherionPointSymbol.raftNSS: MPTherionSymbolPaint(
    border: THPaint.thPaintTherionBorder,
  ),
};
