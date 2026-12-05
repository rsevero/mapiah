// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Every `p_*_ASF` point macro but the stations, by point type (Phase 4E).
const Map<THPointType, MPTherionPointSymbol> therionASFPointSymbols = {
  THPointType.bedrock: MPTherionPointSymbol.bedrockASF,
  THPointType.rimstoneDam: MPTherionPointSymbol.rimstoneDamASF,
  THPointType.rimstonePool: MPTherionPointSymbol.rimstonePoolASF,
  THPointType.root: MPTherionPointSymbol.rootASF,
  THPointType.vegetableDebris: MPTherionPointSymbol.vegetableDebrisASF,
};

/// Resolves the ASF point symbol for [pointType]/[subtype], or null where
/// ASF defines none. ASF has station macros only for the `fixed`, `natural`
/// and `temporary` subtypes; bare `station` and `station:painted` fall
/// through to `thTrans.mp`'s default, SKBB.
MPTherionPointSymbol? getTherionASFPointSymbol({
  required THPointType pointType,
  required String subtype,
}) {
  if (pointType == THPointType.station) {
    return switch (subtype) {
      'fixed' => MPTherionPointSymbol.stationFixedASF,
      'natural' => MPTherionPointSymbol.stationNaturalASF,
      'temporary' => MPTherionPointSymbol.stationTemporaryASF,
      _ => null,
    };
  }

  return therionASFPointSymbols[pointType];
}
