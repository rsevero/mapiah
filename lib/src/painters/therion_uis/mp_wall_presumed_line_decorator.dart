// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_evenly_dashed_skbb_line_decorator.dart';

/// Ports `l_wall_presumed_UIS`: `thdraw P dashed evenly scaled
/// (2*optical_zoom)` with `PenA`, dashes `0.3u` long and `0.3u` apart.
class MPWallPresumedLineDecorator extends MPEvenlyDashedSKBBLineDecorator {
  const MPWallPresumedLineDecorator()
    : super(dashScaleFactor: 2.0, penUnits: mpTherionPenA);
}
