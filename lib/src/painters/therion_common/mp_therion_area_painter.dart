// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui';

import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';

/// Paints a Therion area from its own outline, for the area macros that
/// aren't a repeating pattern: they fill, stroke or decorate the area's path
/// (`uSBE.mp`'s stalactite, stalagmite and pillar areas, for example).
///
/// Mapiah paints an area one border line at a time, so [paint] gets one
/// border line's path, which a fill closes implicitly.
abstract class MPTherionAreaPainter {
  const MPTherionAreaPainter();

  /// Paints the area inside [path], in canvas coordinates (Y up), at
  /// [symbolUnit]'s area unit, [MPSymbolUnit.areaCanvasValue]. Replaces the area's plain or pattern fill; Mapiah's
  /// own outline stroke is still drawn on top.
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  });
}
