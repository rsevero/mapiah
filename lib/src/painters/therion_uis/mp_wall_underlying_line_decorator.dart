// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_evenly_dashed_skbb_line_decorator.dart';

/// Ports `l_wall_underlying_UIS`: `thdraw P dashed evenly scaled
/// optical_zoom` with `PenA`, dashes `0.15u` long and `0.15u` apart.
class MPWallUnderlyingLineDecorator extends MPEvenlyDashedSKBBLineDecorator {
  const MPWallUnderlyingLineDecorator() : super(penUnits: mpTherionPenA);
}
