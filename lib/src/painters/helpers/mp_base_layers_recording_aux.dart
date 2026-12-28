// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mobx/mobx.dart';

/// The recording of the base layers of a file (see [MPBaseLayersPaintersAux])
/// that the canvas and the zoom loupe share: a change of the drawing builds
/// their painters, and records them, only once for both.
class MPBaseLayersRecordingAux {
  final TH2FileEditController th2FileEditController;

  /// The images whose loading this waits for, or that failed to load, by
  /// MPID: each one is waited for once.
  final Set<int> _loadingImageMPIDs = <int>{};

  late final Computed<MPCanvasRecording> _recording =
      Computed<MPCanvasRecording>(_newRecording);

  MPBaseLayersRecordingAux({required this.th2FileEditController});

  /// The recording for the drawing as it is now. Read inside an `Observer`,
  /// it is the same one until the drawing changes.
  MPCanvasRecording get recording => _recording.value;

  MPCanvasRecording _newRecording() {
    /// A pan only repaints the painter, through its `repaint`: the drawing,
    /// in canvas coordinates, stays the same.
    th2FileEditController.redrawTriggerAllElementsExceptPan;
    th2FileEditController.redrawTriggerNonSelectedElements;
    th2FileEditController.redrawTriggerSelectedElementsListChanged;
    th2FileEditController.redrawTriggerImages;
    th2FileEditController.activeScrapID;

    return MPCanvasRecording(
      painters:
          MPBaseLayersPaintersAux(th2FileEditController: th2FileEditController)
              .painters(
                /// Only with `--ide_bridge`: see
                /// `docs/plans/2026-12-10-ide-bridge.md`.
                ideBridgeController: MPLocator().mpIDEBridgeControllerIfCreated,
                onImageLoading: _waitForImage,
              ),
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

            if (!th2FileEditController.isDisposed) {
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
