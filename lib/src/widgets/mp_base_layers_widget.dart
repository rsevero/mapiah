// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_recording_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:material_ui/material_ui.dart';

/// The layers under the selected elements, drawn by two painters: one for the
/// images (XVI sketches, raster and SVG images) and the inactive scraps, when
/// there are any, and one over it for the IDE bridge halos (with
/// `--ide_bridge`) and the active scrap's non-selected elements, in this
/// order (see [MPBaseLayersPaintersAux]). Their drawing is recorded once and
/// reused on pans; the drawing becomes images on the first pan, or once it
/// stays the same for [mpCanvasTilesIdleDelay], which the following frames
/// only draw or move. A change of the selection keeps the images of the first
/// painter, and those of the second one away from the elements that change.
/// Any other change records the layers again and throws the images away. The
/// drawing area and the zoom loupe share the recordings (see
/// [MPBaseLayersRecordingAux]), and each one has its own images.
class MPBaseLayersWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;

  /// See `THElementsPainter.magnifiedArea`: null except in the zoom loupe.
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  const MPBaseLayersWidget({
    super.key,
    required this.th2FileEditController,
    this.magnifiedArea,
  });

  @override
  State<MPBaseLayersWidget> createState() => _MPBaseLayersWidgetState();
}

class _MPBaseLayersWidgetState extends State<MPBaseLayersWidget> {
  late final TH2FileEditController th2FileEditController =
      widget.th2FileEditController;

  /// Repaints the layers to draw them into tiles: see [_scheduleTiles].
  final ValueNotifier<int> _tilesNotifier = ValueNotifier<int>(0);
  Timer? _tilesTimer;

  /// The painter in use, which holds the recording and its images.
  THElementsPainter? _painter;

  /// As [_painter], for the images and the inactive scraps, under it. Null when
  /// there are none.
  THElementsPainter? _imagesAndInactiveScrapsPainter;

  @override
  void dispose() {
    _tilesTimer?.cancel();
    _tilesNotifier.dispose();
    _releasePainters();
    super.dispose();
  }

  /// Draws the layers into tiles once they have not been recorded again for
  /// [mpCanvasTilesIdleDelay], so the next frames of the window, such as
  /// those of the mouse pointer's moves, don't draw the whole drawing again.
  void _scheduleTiles() {
    _tilesTimer?.cancel();
    _tilesTimer = Timer(mpCanvasTilesIdleDelay, () => _tilesNotifier.value++);
  }

  void _releasePainters() {
    _painter?.releaseRecording();
    _painter = null;
    _imagesAndInactiveScrapsPainter?.releaseRecording();
    _imagesAndInactiveScrapsPainter = null;
  }

  THElementsPainter _newPainter(MPCanvasRecording recording) {
    final ValueListenable<MPMagnifiedArea>? magnifiedArea =
        widget.magnifiedArea;

    return THElementsPainter(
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

  /// Keeps the painter, with its images, while [recording] is the same.
  void _updateImagesAndInactiveScrapsPainter(MPCanvasRecording recording) {
    final THElementsPainter? old = _imagesAndInactiveScrapsPainter;

    if (recording.painters.isEmpty) {
      old?.releaseRecording();
      _imagesAndInactiveScrapsPainter = null;
    } else if (!identical(old?.recording, recording) ||
        !identical(old?.magnifiedArea, widget.magnifiedArea)) {
      _imagesAndInactiveScrapsPainter = _newPainter(recording);
    }
  }

  Widget _layer(String name, THElementsPainter painter) => RepaintBoundary(
    key: ValueKey<String>(name),
    child: CustomPaint(
      painter: painter,
      size: th2FileEditController.screenSize,
    ),
  );

  @override
  Widget build(BuildContext context) {
    /// The tabs that aren't active stay built: without the painter, their
    /// images, tens of MB for each file, are released.
    if (!Visibility.of(context)) {
      _tilesTimer?.cancel();
      _releasePainters();

      return const SizedBox.shrink();
    }

    return Observer(
      builder: (_) {
        final MPBaseLayersRecordingAux recordingAux =
            th2FileEditController.baseLayersRecordingAux;
        final THElementsPainter painter = _newPainter(recordingAux.recording);

        _painter = painter;
        _updateImagesAndInactiveScrapsPainter(
          recordingAux.imagesAndInactiveScrapsRecording,
        );

        final THElementsPainter? imagesAndInactiveScrapsPainter =
            _imagesAndInactiveScrapsPainter;

        return Stack(
          children: <Widget>[
            if (imagesAndInactiveScrapsPainter != null)
              _layer('imagesAndInactiveScraps', imagesAndInactiveScrapsPainter),
            _layer('activeScrap', painter),
          ],
        );
      },
    );
  }
}
