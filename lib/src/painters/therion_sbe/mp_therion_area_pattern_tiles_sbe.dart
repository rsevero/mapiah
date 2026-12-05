// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_area_shapes.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';

/// Builds Therion's SBE area pattern tiles, with the fixed-resolution,
/// cached-and-scaled tile strategy of the other sets.
abstract final class MPTherionAreaPatternTilesSBE {
  /// `pattern_mudcrack_SBE`: one copy of its picture,
  /// [MPTherionSBEAreaShapes.mudcrack], on a tile the size of the picture's
  /// bounding box, as Therion's `beginpattern` sizes it. The picture keeps
  /// MetaPost's Y-up coordinates, so the tile is stored upside down and
  /// shows the right way up on Mapiah's Y-up canvas.
  static ui.Image buildMudcrackTile(ui.Color color) {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);
    const ui.Rect tile = MPTherionSBEAreaShapes.mudcrackTile;
    const double pixels = mpTherionAreaPatternTileUnitPixels;

    MPTherionSBEAreaShapes.mudcrack.draw(
      canvas,
      ui.Offset(-tile.left * pixels, -tile.top * pixels),
      pixels,
      MPTherionSymbolPaint(border: ui.Paint()..color = color),
    );

    return recorder.endRecording().toImageSync(
      (tile.width * pixels).round(),
      (tile.height * pixels).round(),
    );
  }
}
