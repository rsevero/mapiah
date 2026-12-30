// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:material_ui/material_ui.dart';

/// For the widgets whose drawing becomes images (tiles) once it stays the same
/// for [mpCanvasTilesIdleDelay], as Flutter draws everything in the window
/// again on each frame: see `THElementsPainter.rasterizeRecording`.
mixin MPCanvasTilesStateMixin<T extends StatefulWidget> on State<T> {
  TH2FileEditController get th2FileEditController;

  /// Repaints the painters to draw them into tiles: see [_scheduleTiles].
  final ValueNotifier<int> _tilesNotifier = ValueNotifier<int>(0);
  Timer? _tilesTimer;

  /// Whether the drawing is about to change again, so that tiles would only
  /// delay it.
  bool get isDrawingChanging => false;

  @override
  void dispose() {
    cancelTiles();
    _tilesNotifier.dispose();
    super.dispose();
  }

  /// Draws the painters into tiles once they have not been recorded again for
  /// [mpCanvasTilesIdleDelay], so the next frames of the window, such as
  /// those of the mouse pointer's moves, don't draw everything again.
  void _scheduleTiles() {
    _tilesTimer?.cancel();
    _tilesTimer = Timer(mpCanvasTilesIdleDelay, () {
      if (isDrawingChanging) {
        _scheduleTiles();
      } else {
        _tilesNotifier.value++;
      }
    });
  }

  void cancelTiles() => _tilesTimer?.cancel();

  THElementsPainter newTilesPainter(
    MPCanvasRecording recording, {
    ValueListenable<MPMagnifiedArea>? magnifiedArea,
  }) => THElementsPainter(
    painters: recording.painters,
    recording: recording,
    th2FileEditController: th2FileEditController,
    reuseRecording: true,
    rasterizeRecording: true,
    maxTiles: (magnifiedArea == null)
        ? mpCanvasTilesMaxCount
        : mpLoupeTilesMaxCount,
    magnifiedArea: magnifiedArea,
    onTilesNeeded: _scheduleTiles,
    repaintForTiles: _tilesNotifier,
  );
}
