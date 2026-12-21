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

  /// When true, with [reuseRecording], a heavy recording (at least
  /// [mpCanvasRecordingRasterizeMinBytes]) is drawn into an image, at the
  /// screen's resolution, on the first pan after it was recorded, and the
  /// following pans draw that image instead of the recording's drawing
  /// commands: a pan frame then costs about the same however big the
  /// drawing is. Not for content shown magnified, as in the zoom loupe,
  /// where the image would be blurry.
  final bool rasterizeRecording;

  ui.Picture? _recording;

  /// The drawing of [_recordedArea], made from [_recording] (which it
  /// replaces) as [rasterizeRecording] says.
  ui.Image? _image;

  /// The canvas area [_recording] holds.
  Rect _recordedArea = Rect.zero;

  /// The canvas scale [_recording] was made at.
  double _recordedScale = 0.0;

  /// The device pixel ratio [_recording] was made at.
  double _recordedPixelRatio = 0.0;

  /// Whether the next pan should draw [_recording] into [_image]: see
  /// [rasterizeRecording].
  bool _canRasterize = false;

  THElementsPainter({
    required this.painters,
    required this.th2FileEditController,
    this.reuseRecording = false,
    this.rasterizeRecording = false,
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
    final double pixelRatio = th2FileEditController.devicePixelRatio;

    if (((_recording == null) && (_image == null)) ||
        (_recordedScale != canvasScale) ||
        (rasterizeRecording && (_recordedPixelRatio != pixelRatio)) ||
        !_contains(_recordedArea, visibleArea)) {
      _record(
        visibleArea: visibleArea,
        canvasScale: canvasScale,
        pixelRatio: pixelRatio,
        size: size,
      );
    } else if (_canRasterize) {
      /// Not on the frame that records: a zoom records on each step, and
      /// only a pan, which draws the same recording again, gains from it.
      _rasterize();
    }

    final ui.Image? image = _image;

    if (image == null) {
      canvas.drawPicture(_recording!);

      return;
    }

    /// The image's top left corner is the recorded area's left and top
    /// edges (the Y axis points up on the canvas): undo the canvas' scale
    /// and its Y reflection there.
    final double pixelsPerCanvasUnit = _recordedScale * _recordedPixelRatio;

    canvas.save();
    canvas.translate(_recordedArea.left, _recordedArea.bottom);
    canvas.scale(1 / pixelsPerCanvasUnit, -1 / pixelsPerCanvasUnit);
    canvas.drawImage(image, Offset.zero, Paint());
    canvas.restore();
  }

  /// The margin factor, at most [mpCanvasRecordingMarginFactor], that keeps
  /// [screenLength] (in logical pixels) plus a margin on each side within
  /// [mpCanvasRecordingImageMaxDimension] physical pixels; negative when
  /// even the screen alone doesn't fit.
  static double _imageMarginFactor(double screenLength, double pixelRatio) {
    final double screenPixels = screenLength * pixelRatio;

    if (screenPixels <= 0) {
      return -1;
    }

    final double fittingFactor =
        ((mpCanvasRecordingImageMaxDimension / screenPixels) - 1) / 2;

    return (fittingFactor < mpCanvasRecordingMarginFactor)
        ? fittingFactor
        : mpCanvasRecordingMarginFactor;
  }

  void _record({
    required Rect visibleArea,
    required double canvasScale,
    required double pixelRatio,
    required Size size,
  }) {
    double horizontalMarginFactor = mpCanvasRecordingMarginFactor;
    double verticalMarginFactor = mpCanvasRecordingMarginFactor;
    bool imageFits = rasterizeRecording;

    if (imageFits) {
      horizontalMarginFactor = _imageMarginFactor(size.width, pixelRatio);
      verticalMarginFactor = _imageMarginFactor(size.height, pixelRatio);

      if ((horizontalMarginFactor < 0) || (verticalMarginFactor < 0)) {
        imageFits = false;
        horizontalMarginFactor = mpCanvasRecordingMarginFactor;
        verticalMarginFactor = mpCanvasRecordingMarginFactor;
      }
    }

    final double horizontalMargin = visibleArea.width * horizontalMarginFactor;
    final double verticalMargin = visibleArea.height * verticalMarginFactor;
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
    _image?.dispose();
    _image = null;
    _recordedArea = recordedArea;
    _recordedScale = canvasScale;
    _recordedPixelRatio = pixelRatio;

    /// A light recording draws about as fast as an image would, and making
    /// the image costs much more than one frame: only heavy ones get one.
    _canRasterize =
        imageFits &&
        (_recording!.approximateBytesUsed >=
            mpCanvasRecordingRasterizeMinBytes);
  }

  /// Draws [_recording] into [_image], at the screen's resolution, and
  /// drops the recording.
  void _rasterize() {
    final ui.Picture recording = _recording!;
    final double pixelsPerCanvasUnit = _recordedScale * _recordedPixelRatio;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas imageCanvas = Canvas(recorder);

    /// Canvas coordinates to the image's pixels: the recorded area's left
    /// and top edges (the Y axis points up) at the image's top left corner.
    imageCanvas.scale(pixelsPerCanvasUnit);
    imageCanvas.translate(-_recordedArea.left, _recordedArea.bottom);
    imageCanvas.scale(1, -1);
    imageCanvas.drawPicture(recording);

    final ui.Picture transformedRecording = recorder.endRecording();

    _image = transformedRecording.toImageSync(
      (_recordedArea.width * pixelsPerCanvasUnit).ceil(),
      (_recordedArea.height * pixelsPerCanvasUnit).ceil(),
    );
    transformedRecording.dispose();
    recording.dispose();
    _recording = null;
    _canRasterize = false;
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
    oldDelegate._image?.dispose();
    oldDelegate._image = null;

    return painters.length != oldDelegate.painters.length ||
        !const ListEquality<CustomPainter>().equals(
          painters,
          oldDelegate.painters,
        );
  }
}
