// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';

/// Every `p_*_BCRA` point macro, by point type (Phase 4E). BCRA is
/// `thTrans.mp`'s default for none of them, so they are drawn only when
/// BCRA is the chosen set.
const Map<THPointType, MPTherionPointSymbol> therionBCRAPointSymbols = {
  THPointType.gradient: MPTherionPointSymbol.gradientBCRA,
};

/// Resolves the BCRA point symbol for [pointType], or null where BCRA
/// defines none. No BCRA macro depends on the subtype.
MPTherionPointSymbol? getTherionBCRAPointSymbol({
  required THPointType pointType,
  required String subtype,
}) => therionBCRAPointSymbols[pointType];
