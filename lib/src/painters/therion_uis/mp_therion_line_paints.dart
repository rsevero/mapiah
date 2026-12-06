// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:material_ui/material_ui.dart';

/// One entry per [THLineType] with a Therion UIS line decorator
/// (`MPVisualControllerBase.getLineDecorator`) — independent of the
/// `THLinePaint` used by Mapiah's unrelated placeholder line renderer.
/// Colors are Therion's own: [THPaint.thPaintTherionBorder], black, never
/// the placeholder palette, except the lines whose macros draw
/// `withcolor red`. Keyed by bare [THLineType] (no subtype): no subtype
/// draws in a color of its own.
///
/// [THLineType.wall]'s entry is used by the UIS `presumed` and
/// `underlying` wall decorators and by the other sets' wall decorators,
/// which share this same map rather than keeping their own color tables.
/// Bare and `bedrock` walls have no decorator: a plain stroke, like
/// `l_wall_bedrock_UIS`.
///
/// [THLineType.ropeLadder]/[THLineType.viaFerrata] are the same: Therion
/// has no separate UIS macro for either (`l_ropeladder`/`l_viaferrata`
/// alias straight to their `_SKBB` definitions in `thTrans.mp`), so these
/// entries are used only by the SKBB decorators.
///
/// [THLineType.slope] is the same again: `l_slope` aliases straight to
/// `l_slope_SKBB` in `thTrans.mp` with no separate UIS macro, so this entry
/// is used only by the SKBB decorator.
///
/// [THLineType.fixedLadder]/[THLineType.handrail]/[THLineType.mapConnection]/
/// [THLineType.rope]/[THLineType.steps] follow the same pattern again:
/// `thTrans.mp` aliases each straight to its `_SKBB` definition with no
/// separate UIS macro, and none of their macros call `withcolor`, so they
/// use Therion's plain default (black), same as [THLineType.slope]/
/// [THLineType.wall]. [THLineType.steps]'s own decorator ignores this
/// entry's color in its "invalid stairs definition" fallback, which is
/// forced red in `thLine.mp` regardless of the line's assigned color.
///
/// [THLineType.border]/[THLineType.arrow] are the same pattern again:
/// `l_border_temporary_SKBB`/`l_border_presumed_SKBB`/`l_arrow_SKBB` don't
/// call `withcolor` either, so they use the plain black default too. This
/// single [THLineType.border] entry also covers `-subtype visible`
/// whenever that gets its own decorator, since `l_border_visible_SKBB`
/// doesn't call `withcolor` either.
final Map<THLineType, Paint> mpTherionLineColors = {
  THLineType.arrow: THPaint.thPaintTherionBorder,
  THLineType.border: THPaint.thPaintTherionBorder,
  THLineType.ceilingMeander: THPaint.thPaintTherionBorder,
  THLineType.ceilingStep: THPaint.thPaintTherionBorder,
  THLineType.chimney: THPaint.thPaintTherionBorder,
  THLineType.contour: THPaint.thPaintTherionBorder,
  THLineType.fixedLadder: THPaint.thPaintTherionBorder,
  THLineType.floorStep: THPaint.thPaintTherionBorder,
  THLineType.handrail: THPaint.thPaintTherionBorder,
  THLineType.mapConnection: THPaint.thPaintTherionBorder,
  THLineType.pit: THPaint.thPaintTherionBorder,
  THLineType.pitch: THPaint.thPaintTherionBorder,
  THLineType.flowstone: THPaint.thPaintTherionBorder,
  THLineType.gradient: THPaint.thPaintTherionBorder,
  THLineType.moonmilk: THPaint.thPaintTherionBorder,
  THLineType.rockEdge: THPaint.thPaintTherionBorder,
  THLineType.rope: THPaint.thPaintTherionBorder,
  THLineType.ropeLadder: THPaint.thPaintMetaPostRed,
  THLineType.slope: THPaint.thPaintTherionBorder,
  THLineType.steps: THPaint.thPaintTherionBorder,
  THLineType.survey: THPaint.thPaintTherionBorder,
  THLineType.viaFerrata: THPaint.thPaintMetaPostRed,
  THLineType.waterFlow: THPaint.thPaintTherionBorder,
  THLineType.wall: THPaint.thPaintTherionBorder,
};
