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

  void cancelTiles() {
    _tilesTimer?.cancel();
    _zoomTimer?.cancel();
    _isShowingZoom = false;
  }

  /// Ends the zoom being shown: see [showsZoom].
  Timer? _zoomTimer;
  bool _isShowingZoom = false;

  /// The canvas scale of the last call of [showsZoom].
  double _lastScale = 0.0;

  /// What the drawing depended on when it was last built: see [showsZoom].
  Object? _drawingKey;

  /// Whether the next painters are made just after a zoom.
  bool _isAfterZoom = false;

  /// Whether to keep [painters], the ones in use, and let them show a zoom with
  /// the images they have. Drawing a big drawing again takes seconds, too long
  /// for each step of a zoom: it is only drawn once the zoom has stopped for
  /// [mpCanvasZoomEndDelay], and in pieces that a new step interrupts. Call it
  /// inside the `Observer`.
  ///
  /// [drawingKey] has the triggers of the changes of the drawing itself, other
  /// than [TH2FileEditController.redrawTriggerAllElementsExceptPan]: any of
  /// them ends the zoom being shown.
  bool showsZoom({
    required List<THElementsPainter> painters,
    required Object drawingKey,
  }) {
    final double scale = th2FileEditController.canvasScale;
    final Object key = (
      drawingKey,
      th2FileEditController.redrawTriggerAllElementsExceptPan -
          th2FileEditController.zoomsCount,
    );
    final bool isSameDrawing = (key == _drawingKey);
    final bool isZoomStep = (scale != _lastScale);

    _drawingKey = key;
    _lastScale = scale;

    final bool isShowing =
        isSameDrawing &&
        (isZoomStep || _isShowingZoom) &&
        painters.any((THElementsPainter painter) => painter.hasHeavyTiles) &&
        painters.every((THElementsPainter painter) => painter.canShowZoom);

    if (isShowing && isZoomStep) {
      _zoomTimer?.cancel();
      _zoomTimer = Timer(mpCanvasZoomEndDelay, _endZoom);
    } else if (!isShowing) {
      _zoomTimer?.cancel();
    }

    _isShowingZoom = isShowing;

    for (final THElementsPainter painter in painters) {
      painter.isShowingZoom = isShowing;
    }

    return isShowing;
  }

  void _endZoom() {
    if (isDrawingChanging) {
      _zoomTimer = Timer(mpCanvasTilesIdleDelay, _endZoom);

      return;
    }

    setState(() {
      _isShowingZoom = false;
      _isAfterZoom = true;
    });
  }

  /// Call it once the painters of a build are made.
  void endPaintersBuild() => _isAfterZoom = false;

  /// [replaced] is the painter in use that the new one replaces, if any.
  THElementsPainter newTilesPainter(
    MPCanvasRecording recording, {
    ValueListenable<MPMagnifiedArea>? magnifiedArea,
    ValueListenable<Offset?>? drawingPosition,
    THElementsPainter? replaced,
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
    drawingPosition: drawingPosition,
    onTilesNeeded: _scheduleTiles,
    makesTilesAtOnce: _isAfterZoom,
    replacedAfterZoom: _isAfterZoom ? replaced : null,
    onTilesMade: () => _tilesNotifier.value++,
    piecesNotifier: _isAfterZoom ? ValueNotifier<int>(0) : null,
    repaintForTiles: _tilesNotifier,
  );
}
