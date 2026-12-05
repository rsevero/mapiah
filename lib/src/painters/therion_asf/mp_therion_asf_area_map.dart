// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_uis/mp_area_pattern_tiles.dart';

/// `a_flowstone_ASF`, ASF's only area macro: `thclean`, then
/// `pattern_flowstone_ASF`. Mapiah already ports that pattern as the UIS
/// flowstone tile, so ASF reuses it.
MPTherionAreaPatternDefinition? getTherionASFAreaPatternDefinition(
  THAreaType areaType,
) {
  if (areaType != THAreaType.flowstone) {
    return null;
  }

  return MPTherionAreaPatternDefinition(
    tileBuilder: MPTherionAreaPatternTilesUIS.buildFlowstoneTile,
    color: THPaint.thPaintTherionBorder.color,
    cleanBeforeFill: true,
  );
}
