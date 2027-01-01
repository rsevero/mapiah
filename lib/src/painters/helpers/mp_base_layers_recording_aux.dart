// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:collection/collection.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

/// The recordings of the base layers of a file (see [MPBaseLayersPaintersAux])
/// that the canvas and the zoom loupe share: a change of the drawing builds
/// their painters, and records them, only once for both. A change of only the
/// selection builds only the painters of the elements that are back in the
/// base layers, and keeps [imagesAndInactiveScrapsRecording].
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

  /// The last recording, and the [_kept] painters it used: only while these
  /// are the same the next one is known to differ in just some elements.
  MPCanvasRecording? _lastRecording;
  MPKeptBaseLayersPainters? _lastKept;

  /// Changes when a move changes elements of the base layers: see
  /// [updateAfterMove].
  final Observable<int> _movesRevision = Observable<int>(0);

  int _recordingsCount = 0;

  MPBaseLayersRecordingAux({required this.th2FileEditController});

  /// How many times the drawing was prepared.
  @visibleForTesting
  int get debugRecordingsCount => _recordingsCount;

  MPBaseLayersPaintersAux get _paintersAux =>
      MPBaseLayersPaintersAux(th2FileEditController: th2FileEditController);

  /// The recording of the images and the inactive scraps, under [recording].
  /// Read inside an `Observer`, it is the same one until something other than
  /// the selection changes.
  MPCanvasRecording get imagesAndInactiveScrapsRecording {
    /// It also updates [_lastKept], and makes the `Observer` depend on what
    /// changes it.
    recording;

    return _lastKept!.imagesAndInactiveScraps;
  }

  /// The recording of the layers over the images and the inactive scraps, for
  /// the drawing as it is now. Read inside an `Observer`, it is the same one
  /// until the drawing changes.
  MPCanvasRecording get recording {
    /// The `Observer` must depend on the triggers by itself too: with only
    /// [_recording] to watch, MobX computes it at the first change, to know
    /// if it changed, and again in the next frame if there are more.
    _readTriggers();
    th2FileEditController.redrawTriggerSelectedElementsListChanged;
    _movesRevision.value;

    return _recording.value;
  }

  /// Updates the base layers after a command that only moved the points and
  /// lines [movedMPIDs], made when the model was at [revisionBefore]. The
  /// selected ones aren't in the base layers, which then stay the same. Of
  /// the others, such as the border lines of a selected area, only what is
  /// around them is drawn again. False when all must be drawn again.
  bool updateAfterMove(Set<int> movedMPIDs, {required int revisionBefore}) {
    final int activeScrapID = th2FileEditController.activeScrapID;

    final MPKeptBaseLayersPainters? kept = _lastKept;

    /// The painters of the inactive scraps are kept all together.
    if (movedMPIDs.any(
          (int mpID) =>
              th2FileEditController.th2File.elementByMPID(mpID).parentMPID !=
              activeScrapID,
        ) ||
        ((kept != null) &&
            (kept.scrapBackgroundPadding !=
                _paintersAux.scrapBackgroundPadding()))) {
      return false;
    }

    /// The other painters are still of the model as it is now, unless a
    /// command before this one wasn't seen yet.
    if (_keptModelRevision == revisionBefore) {
      _keptModelRevision = _modelRevision;
    }

    for (final int mpID in movedMPIDs) {
      kept?.activeScrapElements.remove(mpID);
    }

    if (movedMPIDs.difference(_paintersAux.notDrawnMPIDs()).isNotEmpty) {
      _movesRevision.value++;
    }

    return true;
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
          imagesAndInactiveScraps: MPCanvasRecording(
            painters: paintersAux.imagesAndInactiveScrapsPainters(
              operationImages: _operationImages.value,
              onImageLoading: _waitForImage,
            ),
          ),
          scrapBackgroundPadding: paintersAux.scrapBackgroundPadding(),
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
    _movesRevision.value;
    _recordingsCount++;

    /// A command may have changed any element since they were built.
    if (_keptModelRevision != _modelRevision) {
      _kept = _newKept();
    }

    final MPKeptBaseLayersPainters kept = _kept.value;
    final List<CustomPainter> painters = _paintersAux
        .halosAndActiveScrapPainters(
          /// Only with `--ide_bridge`: see
          /// `docs/plans/2026-12-10-ide-bridge.md`.
          ideBridgeController: MPLocator().mpIDEBridgeControllerIfCreated,
          kept: kept,
        );
    final MPCanvasRecording? previous = identical(kept, _lastKept)
        ? _lastRecording
        : null;
    final MPCanvasRecording recording = MPCanvasRecording(
      painters: painters,
      change: (previous == null) ? null : _changeFrom(previous, painters),
      isHeavy: previous?.isHeavy ?? false,
    );

    _lastKept = kept;
    _lastRecording = recording;

    return recording;
  }

  /// What [painters] draw differently from [previous], or null when the area
  /// of a painter that isn't in both is not known. Those in both are the
  /// kept ones, which are in the same order.
  MPCanvasRecordingChange? _changeFrom(
    MPCanvasRecording previous,
    List<CustomPainter> painters,
  ) {
    final double margin =
        mpElementEdgeMarginOnScreen /
        untracked(() => th2FileEditController.canvasScale);
    final Set<CustomPainter> before = Set<CustomPainter>.identity()
      ..addAll(previous.painters);
    final Set<CustomPainter> after = Set<CustomPainter>.identity()
      ..addAll(painters);
    final List<Rect> areas = <Rect>[];

    for (final CustomPainter painter in <CustomPainter>[
      ...previous.painters.where((CustomPainter p) => !after.contains(p)),
      ...painters.where((CustomPainter p) => !before.contains(p)),
    ]) {
      if (painter is! MPElementPainter) {
        return null;
      }

      areas.add((painter as MPElementPainter).cullBounds.inflate(margin));
    }

    return MPCanvasRecordingChange(previousKey: previous.key, areas: areas);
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
