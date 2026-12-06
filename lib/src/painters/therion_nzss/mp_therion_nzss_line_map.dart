// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_definition.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_chimney_nzss_line_decorator.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_wall_presumed_nzss_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_ceiling_meander_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_ceiling_step_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_line_paints.dart';

/// Every `l_*_NZSS` line macro, by line type (Phase 4E). NZSS is
/// `thTrans.mp`'s default for none of them, so they are drawn only when
/// NZSS is the chosen set. `l_ceilingmeander_NZSS` and
/// `l_ceilingstep_NZSS` are `let` aliases of the UIS macros, so they reuse
/// the UIS decorators.
final Map<THLineType, MPTherionLineDefinition> _nzssLineDefinitions = {
  THLineType.ceilingMeander: MPTherionLineDefinition(
    decorator: const MPCeilingMeanderLineDecorator(),
    color: mpTherionLineColors[THLineType.ceilingMeander]!,
  ),
  THLineType.ceilingStep: MPTherionLineDefinition(
    decorator: const MPCeilingStepLineDecorator(),
    color: mpTherionLineColors[THLineType.ceilingStep]!,
  ),
  THLineType.chimney: MPTherionLineDefinition(
    decorator: const MPChimneyNZSSLineDecorator(),
    color: mpTherionLineColors[THLineType.chimney]!,
  ),
};

final MPTherionLineDefinition _wallPresumedNZSS = MPTherionLineDefinition(
  decorator: const MPWallPresumedNZSSLineDecorator(),
  color: mpTherionLineColors[THLineType.wall]!,
);

/// Resolves the NZSS line decorator and color for [lineType]/[subtype], or
/// null where NZSS defines none. Of the `wall` subtypes, NZSS defines only
/// `presumed`.
MPTherionLineDefinition? getTherionNZSSLineDefinition({
  required THLineType lineType,
  String? subtype,
}) {
  if (lineType == THLineType.wall) {
    return (subtype == 'presumed') ? _wallPresumedNZSS : null;
  }

  return _nzssLineDefinitions[lineType];
}
