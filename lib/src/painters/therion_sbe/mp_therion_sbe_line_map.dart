// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_definition.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_abyss_entrance_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_dripline_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_fault_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_joint_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_low_ceiling_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pit_chimney_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_rimstone_dam_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_rimstone_pool_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_walkway_sbe_line_decorator.dart';

/// One entry per `l_*_SBE` macro in `uSBE.mp` (Phase 4D). None of them
/// names a color, so all draw in Therion's black. SBE is `thTrans.mp`'s
/// default for every one of these line types.
final Map<THLineType, MPTherionLineDefinition> _sbeLineDefinitions = {
  THLineType.abyssEntrance: MPTherionLineDefinition(
    decorator: const MPAbyssEntranceSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.dripline: MPTherionLineDefinition(
    decorator: const MPDriplineSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.fault: MPTherionLineDefinition(
    decorator: const MPFaultSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.joint: MPTherionLineDefinition(
    decorator: const MPJointSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.lowCeiling: MPTherionLineDefinition(
    decorator: const MPLowCeilingSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.pitChimney: MPTherionLineDefinition(
    decorator: const MPPitChimneySBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.rimstoneDam: MPTherionLineDefinition(
    decorator: const MPRimstoneDamSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.rimstonePool: MPTherionLineDefinition(
    decorator: const MPRimstonePoolSBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
  THLineType.walkway: MPTherionLineDefinition(
    decorator: const MPWalkwaySBELineDecorator(),
    color: THPaint.thPaintTherionBorder,
  ),
};

/// Resolves the SBE line decorator/color for [lineType]. No SBE line
/// depends on its subtype. Returns null for every other line type, letting
/// [getTherionLineDefinition] fall through to `thTrans.mp`'s default set.
MPTherionLineDefinition? getTherionSBELineDefinition({
  required THLineType lineType,
  String? subtype,
}) {
  return _sbeLineDefinitions[lineType];
}
