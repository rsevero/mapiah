// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mobx/mobx.dart';

/// The recording of the base layers of a file (see [MPBaseLayersPaintersAux])
/// that the canvas and the zoom loupe share: a change of the drawing builds
/// their painters, and records them, only once for both. A change of only the
/// selection builds only the painters of the elements that are back in the
/// base layers.
class MPBaseLayersRecordingAux {
  final TH2FileEditController th2FileEditController;

  /// The images whose loading this waits for, or that failed to load, by
  /// MPID: each one is waited for once.
  final Set<int> _loadingImageMPIDs = <int>{};

  late final Computed<MPCanvasRecording> _recording =
      Computed<MPCanvasRecording>(_newRecording);

  /// The images as a running image operation shows them. Apart, so that a
  /// change of the state, as each selection makes, only changes [_kept] when
  /// it changes an image.
  late final Computed<Map<int, MPRuntimeImageInsertConfigMixin>>
  _operationImages = Computed<Map<int, MPRuntimeImageInsertConfigMixin>>(() {
    th2FileEditController.redrawTriggerImages;

    return _paintersAux.operationImages();
  }, equals: const MapEquality<int, MPRuntimeImageInsertConfigMixin>().equals);

  /// The painters that a change of only the selection keeps. Building them
  /// here makes any other observable they depend on, such as the point
  /// radius, build them all again.
  late Computed<MPKeptBaseLayersPainters> _kept = _newKept();

  /// The revision of the model that the painters in [_kept] are of.
  int _keptModelRevision = 0;

  int _recordingsCount = 0;

  MPBaseLayersRecordingAux({required this.th2FileEditController});

  /// How many times the drawing was prepared.
  @visibleForTesting
  int get debugRecordingsCount => _recordingsCount;

  MPBaseLayersPaintersAux get _paintersAux =>
      MPBaseLayersPaintersAux(th2FileEditController: th2FileEditController);

  /// The recording for the drawing as it is now. Read inside an `Observer`,
  /// it is the same one until the drawing changes.
  MPCanvasRecording get recording {
    /// The `Observer` must depend on the triggers by itself too: with only
    /// [_recording] to watch, MobX computes it at the first change, to know
    /// if it changed, and again in the next frame if there are more.
    _readTriggers();
    th2FileEditController.redrawTriggerSelectedElementsListChanged;

    return _recording.value;
  }

  /// The triggers of the changes that build all the painters again. A pan
  /// only repaints the painter, through its `repaint`: the drawing, in canvas
  /// coordinates, stays the same.
  void _readTriggers() {
    th2FileEditController.redrawTriggerAllElementsExceptPan;
    th2FileEditController.redrawTriggerNonSelectedElements;
    th2FileEditController.redrawTriggerImages;
    th2FileEditController.activeScrapID;
  }

  Computed<MPKeptBaseLayersPainters> _newKept() =>
      Computed<MPKeptBaseLayersPainters>(() {
        _readTriggers();
        _keptModelRevision = _modelRevision;

        final MPBaseLayersPaintersAux paintersAux = _paintersAux;
        final MPKeptBaseLayersPainters kept = MPKeptBaseLayersPainters(
          imagesAndInactiveScraps: paintersAux.imagesAndInactiveScrapsPainters(
            operationImages: _operationImages.value,
            onImageLoading: _waitForImage,
          ),
        );

        /// Without depending on the selection.
        paintersAux.activeScrapPainters(
          kept: kept,
          notDrawnMPIDs: untracked(paintersAux.notDrawnMPIDs),
        );

        return kept;
      });

  /// Without depending on it: a command that asks for no redraw, such as the
  /// move of a selected element, doesn't change the base layers.
  int get _modelRevision =>
      untracked(() => th2FileEditController.modelRevision);

  MPCanvasRecording _newRecording() {
    _readTriggers();
    th2FileEditController.redrawTriggerSelectedElementsListChanged;
    _recordingsCount++;

    /// A command may have changed any element since they were built.
    if (_keptModelRevision != _modelRevision) {
      _kept = _newKept();
    }

    return MPCanvasRecording(
      painters: _paintersAux.painters(
        /// Only with `--ide_bridge`: see
        /// `docs/plans/2026-12-10-ide-bridge.md`.
        ideBridgeController: MPLocator().mpIDEBridgeControllerIfCreated,
        onImageLoading: _waitForImage,
        kept: _kept.value,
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
