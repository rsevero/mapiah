// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

class THElementsPainter extends CustomPainter {
  final List<CustomPainter> painters;
  final TH2FileEditController th2FileEditController;

  /// When true, [painters] are recorded once, for the area around the
  /// screen, and the recording is drawn again on each pan that keeps the
  /// screen inside that area. A zoom or a screen leaving the area records
  /// again. The painter repaints on
  /// [TH2FileEditController.canvasTransformNotifier], so its widget must
  /// not rebuild it on pans: it observes
  /// [TH2FileEditController.redrawTriggerAllElementsExceptPan].
  ///
  /// Only for painters whose drawing doesn't change while this painter
  /// lives, other than through the canvas zoom.
  final bool reuseRecording;

  ui.Picture? _recording;

  /// The canvas area [_recording] holds.
  Rect _recordedArea = Rect.zero;

  /// The canvas scale [_recording] was made at.
  double _recordedScale = 0.0;

  THElementsPainter({
    required this.painters,
    required this.th2FileEditController,
    this.reuseRecording = false,
  }) : super(
         repaint: reuseRecording
             ? th2FileEditController.canvasTransformNotifier
             : null,
       );

  @override
  void paint(Canvas canvas, Size size) {
    th2FileEditController.transformCanvas(canvas);

    if (!reuseRecording) {
      for (final CustomPainter painter in painters) {
        painter.paint(canvas, size);
      }

      return;
    }

    final Rect visibleArea = th2FileEditController.visibleCanvasArea;
    final double canvasScale = th2FileEditController.canvasScale;

    if ((_recording == null) ||
        (_recordedScale != canvasScale) ||
        !_contains(_recordedArea, visibleArea)) {
      _record(visibleArea: visibleArea, canvasScale: canvasScale, size: size);
    }

    canvas.drawPicture(_recording!);
  }

  void _record({
    required Rect visibleArea,
    required double canvasScale,
    required Size size,
  }) {
    final double horizontalMargin =
        visibleArea.width * mpCanvasRecordingMarginFactor;
    final double verticalMargin =
        visibleArea.height * mpCanvasRecordingMarginFactor;
    final Rect recordedArea = Rect.fromLTRB(
      visibleArea.left - horizontalMargin,
      visibleArea.top - verticalMargin,
      visibleArea.right + horizontalMargin,
      visibleArea.bottom + verticalMargin,
    );
    final Rect cullArea = recordedArea.inflate(
      mpCanvasCullingElementMarginOnScreen / canvasScale,
    );
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas recordingCanvas = Canvas(recorder);

    for (final CustomPainter painter in painters) {
      if (painter is MPCullablePainter) {
        (painter as MPCullablePainter).paintWithin(
          recordingCanvas,
          size,
          cullArea,
        );
      } else {
        painter.paint(recordingCanvas, size);
      }
    }

    _recording?.dispose();
    _recording = recorder.endRecording();
    _recordedArea = recordedArea;
    _recordedScale = canvasScale;
  }

  static bool _contains(Rect outer, Rect inner) {
    return (inner.left >= outer.left) &&
        (inner.top >= outer.top) &&
        (inner.right <= outer.right) &&
        (inner.bottom <= outer.bottom);
  }

  @override
  bool shouldRepaint(covariant THElementsPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    /// The old painter is being replaced: its recording is no longer drawn.
    oldDelegate._recording?.dispose();
    oldDelegate._recording = null;

    return painters.length != oldDelegate.painters.length ||
        !const ListEquality<CustomPainter>().equals(
          painters,
          oldDelegate.painters,
        );
  }
}
