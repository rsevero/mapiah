// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Every `p_*_NSS` point macro, by point type (Phase 4E). NSS is
/// `thTrans.mp`'s default for all of them but `low-end` (UIS) and
/// `gradient` (SKBB), which are drawn only when NSS is the chosen set.
const Map<THPointType, MPTherionPointSymbol> therionNSSPointSymbols = {
  THPointType.aragonite: MPTherionPointSymbol.aragoniteNSS,
  THPointType.breakdownChoke: MPTherionPointSymbol.breakdownChokeNSS,
  THPointType.flowstoneChoke: MPTherionPointSymbol.flowstoneChokeNSS,
  THPointType.gradient: MPTherionPointSymbol.gradientNSS,
  THPointType.gypsum: MPTherionPointSymbol.gypsumNSS,
  THPointType.gypsumFlower: MPTherionPointSymbol.gypsumFlowerNSS,
  THPointType.lowEnd: MPTherionPointSymbol.lowEndNSS,
  THPointType.raft: MPTherionPointSymbol.raftNSS,
  THPointType.raftCone: MPTherionPointSymbol.raftConeNSS,
};

/// Resolves the NSS point symbol for [pointType], or null where NSS
/// defines none. No NSS macro depends on the subtype.
MPTherionPointSymbol? getTherionNSSPointSymbol({
  required THPointType pointType,
  required String subtype,
}) => therionNSSPointSymbols[pointType];
