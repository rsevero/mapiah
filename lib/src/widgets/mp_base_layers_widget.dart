// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:material_ui/material_ui.dart';

/// The layers under the selected elements, drawn by one painter: the images
/// (XVI sketches, raster and SVG images), the inactive scraps, the IDE
/// bridge halos (with `--ide_bridge`) and the active scrap's non-selected
/// elements, in this order (see [MPBaseLayersPaintersAux]). Their drawing
/// is recorded once and reused on pans; the
/// drawing becomes images on the first pan, or once it stays the same for
/// [mpCanvasTilesIdleDelay], which the following frames only draw or move.
/// Any change to any of the layers records them again and throws the images
/// away.
class MPBaseLayersWidget extends StatefulWidget {
  final TH2FileEditController th2FileEditController;
  final MPIDEBridgeController? ideBridgeController;

  /// See `THElementsPainter.magnifiedArea`: null except in the zoom loupe.
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  const MPBaseLayersWidget({
    super.key,
    required this.th2FileEditController,
    required this.ideBridgeController,
    this.magnifiedArea,
  });

  @override
  State<MPBaseLayersWidget> createState() => _MPBaseLayersWidgetState();
}

class _MPBaseLayersWidgetState extends State<MPBaseLayersWidget> {
  late final TH2FileEditController th2FileEditController =
      widget.th2FileEditController;

  /// The images whose loading this widget waits for, or that failed to
  /// load, by MPID: each one is waited for once.
  final Set<int> _loadingImageMPIDs = <int>{};

  /// Repaints the layers to draw them into tiles: see [_scheduleTiles].
  final ValueNotifier<int> _tilesNotifier = ValueNotifier<int>(0);
  Timer? _tilesTimer;

  /// The painter in use, which holds the recording and its images.
  THElementsPainter? _painter;

  @override
  void dispose() {
    _tilesTimer?.cancel();
    _tilesNotifier.dispose();
    _releasePainter();
    super.dispose();
  }

  /// Draws the layers into tiles once they have not been recorded again for
  /// [mpCanvasTilesIdleDelay], so the next frames of the window, such as
  /// those of the mouse pointer's moves, don't draw the whole drawing again.
  void _scheduleTiles() {
    _tilesTimer?.cancel();
    _tilesTimer = Timer(mpCanvasTilesIdleDelay, () => _tilesNotifier.value++);
  }

  void _releasePainter() {
    _painter?.releaseRecording();
    _painter = null;
  }

  @override
  Widget build(BuildContext context) {
    /// The tabs that aren't active stay built: without the painter, their
    /// images, tens of MB for each file, are released.
    if (!Visibility.of(context)) {
      _tilesTimer?.cancel();
      _releasePainter();

      return const SizedBox.shrink();
    }

    return Observer(
      builder: (_) {
        /// A pan only repaints the painter, through its `repaint`: the
        /// drawing, in canvas coordinates, stays the same.
        th2FileEditController.redrawTriggerAllElementsExceptPan;
        th2FileEditController.redrawTriggerNonSelectedElements;
        th2FileEditController.redrawTriggerSelectedElementsListChanged;
        th2FileEditController.redrawTriggerImages;
        th2FileEditController.activeScrapID;

        final List<CustomPainter> painters =
            MPBaseLayersPaintersAux(
              th2FileEditController: th2FileEditController,
            ).painters(
              ideBridgeController: widget.ideBridgeController,
              onImageLoading: _waitForImage,
            );

        final ValueListenable<MPMagnifiedArea>? magnifiedArea =
            widget.magnifiedArea;
        final THElementsPainter painter = THElementsPainter(
          painters: painters,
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

        _painter = painter;

        return RepaintBoundary(
          child: CustomPaint(
            painter: painter,
            size: th2FileEditController.screenSize,
          ),
        );
      },
    );
  }

  /// Draws the layers again when [image] has loaded. An image that fails
  /// to load is logged once and left out.
  void _waitForImage(
    MPRuntimeImageInsertConfigMixin image,
    Future<void> loading,
  ) {
    final int imageMPID = image.mpID;

    if (!_loadingImageMPIDs.add(imageMPID)) {
      return;
    }

    unawaited(
      loading
          .then((_) {
            _loadingImageMPIDs.remove(imageMPID);

            if (mounted) {
              th2FileEditController.triggerImagesRedraw();
            }
          })
          .catchError((Object error, StackTrace stackTrace) {
            mpLocator.mpLog.e(
              'Failed to load image',
              error: error,
              stackTrace: stackTrace,
            );
          }),
    );
  }
}
