// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/therion_bcra/mp_gradient_bcra_line_decorator.dart';
import 'package:mapiah/src/painters/therion_bcra/mp_slope_bcra_line_decorator.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_definition.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_line_paints.dart';

/// Every `l_*_BCRA` line macro, by line type (Phase 4E). BCRA is
/// `thTrans.mp`'s default for none of them, so they are drawn only when
/// BCRA is the chosen set.
final Map<THLineType, MPTherionLineDefinition> _bcraLineDefinitions = {
  THLineType.gradient: MPTherionLineDefinition(
    decorator: const MPGradientBCRALineDecorator(),
    color: mpTherionLineColors[THLineType.gradient]!,
  ),
  THLineType.slope: MPTherionLineDefinition(
    decorator: const MPSlopeBCRALineDecorator(),
    color: mpTherionLineColors[THLineType.slope]!,
  ),
};

/// Resolves the BCRA line decorator and color for [lineType], or null where
/// BCRA defines none. No BCRA macro depends on the subtype.
MPTherionLineDefinition? getTherionBCRALineDefinition({
  required THLineType lineType,
  String? subtype,
}) => _bcraLineDefinitions[lineType];
