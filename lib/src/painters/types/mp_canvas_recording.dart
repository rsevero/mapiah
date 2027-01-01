// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

/// What a [MPCanvasRecording] draws differently from the one before it.
class MPCanvasRecordingChange {
  /// The [MPCanvasRecording.key] of the one before it.
  final Object previousKey;

  /// The canvas areas that have all the differences.
  final List<Rect> areas;

  const MPCanvasRecordingChange({
    required this.previousKey,
    required this.areas,
  });
}

/// The drawing commands of [painters], in canvas coordinates, recorded once
/// for an area and drawn again by the `THElementsPainter`s that use it: the
/// canvas and the zoom loupe share one, as both draw the same.
///
/// It is released when its last user is removed: see [addUser].
class MPCanvasRecording {
  final List<CustomPainter> painters;

  /// Identifies this recording in [MPCanvasRecordingChange], which would keep
  /// all the recordings before it in memory with a reference to this one.
  final Object key = Object();

  /// The difference from the recording before it, or null when it isn't
  /// known: then anything may be different.
  final MPCanvasRecordingChange? change;

  ui.Picture? _picture;
  Rect _area = Rect.zero;
  double _canvasScale = 0.0;
  double _pixelRatio = 0.0;
  bool _isHeavy;
  int _recordsCount = 0;

  final Set<Object> _users = Set<Object>.identity();

  /// [isHeavy] is the one of the recording before it, when they differ in just
  /// some elements: this one may never be recorded, if its tiles come from the
  /// other one.
  MPCanvasRecording({required this.painters, this.change, bool isHeavy = false})
    : _isHeavy = isHeavy;

  /// The recorded commands: only after [record].
  ui.Picture get picture => _picture!;

  bool get isRecorded => _picture != null;

  /// Whether it is heavy enough to be drawn into tiles: at least
  /// [mpCanvasRecordingRasterizeMinBytes].
  bool get isHeavy => _isHeavy;

  /// How many times [painters] were recorded.
  @visibleForTesting
  int get debugRecordsCount => _recordsCount;

  @visibleForTesting
  bool get debugIsReleased => _picture == null;

  /// Keeps the recording until [user] is removed with [removeUser].
  void addUser(Object user) {
    _users.add(user);
  }

  void removeUser(Object user) {
    if (_users.remove(user) && _users.isEmpty) {
      _picture?.dispose();
      _picture = null;
    }
  }

  /// Whether what was recorded can be drawn at [canvasScale] and
  /// [pixelRatio], and has all of [area].
  bool covers({
    required Rect area,
    required double canvasScale,
    required double pixelRatio,
  }) =>
      (_picture != null) &&
      (_canvasScale == canvasScale) &&
      (_pixelRatio == pixelRatio) &&
      (area.left >= _area.left) &&
      (area.top >= _area.top) &&
      (area.right <= _area.right) &&
      (area.bottom <= _area.bottom);

  /// Records [painters] for [area], instead of what was recorded before.
  void record({
    required Rect area,
    required double canvasScale,
    required double pixelRatio,
    required Size size,
  }) {
    _picture?.dispose();
    _picture = pictureOf(area: area, canvasScale: canvasScale, size: size);
    _area = area;
    _canvasScale = canvasScale;
    _pixelRatio = pixelRatio;
    _recordsCount++;

    /// A light recording draws about as fast as tiles would, without the
    /// cost of making them: only heavy ones get tiles.
    _isHeavy =
        _picture!.approximateBytesUsed >= mpCanvasRecordingRasterizeMinBytes;
  }

  /// The commands of [painters] that reach [area], recorded apart from what
  /// [record] keeps. The caller disposes of it.
  ui.Picture pictureOf({
    required Rect area,
    required double canvasScale,
    required Size size,
  }) {
    final Rect cullArea = area.inflate(
      mpCanvasCullingMarginOnScreen / canvasScale,
    );
    final Rect elementsCullArea = area.inflate(
      mpElementEdgeMarginOnScreen / canvasScale,
    );
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas recordingCanvas = Canvas(recorder);

    for (final CustomPainter painter in painters) {
      _paintWithin(
        painter,
        canvas: recordingCanvas,
        size: size,
        cullArea: cullArea,
        elementsCullArea: elementsCullArea,
      );
    }

    return recorder.endRecording();
  }

  void _paintWithin(
    CustomPainter painter, {
    required Canvas canvas,
    required Size size,
    required Rect cullArea,
    required Rect elementsCullArea,
  }) {
    if (painter is MPCullablePainter) {
      (painter as MPCullablePainter).paintWithin(
        canvas,
        size,
        (painter is MPElementPainter) ? elementsCullArea : cullArea,
      );
    } else {
      painter.paint(canvas, size);
    }
  }

  /// As [pictureOf], in pieces that take about the same time to be drawn, each
  /// recorded when it is asked for: drawn in order, they draw the same. They
  /// are not split by area, as most of a zoomed out drawing may be in a few
  /// pixels. The caller disposes of them.
  Iterable<ui.Picture> piecesOf({
    required Rect area,
    required double canvasScale,
    required Size size,
  }) sync* {
    final Rect cullArea = area.inflate(
      mpCanvasCullingMarginOnScreen / canvasScale,
    );
    final Rect elementsCullArea = area.inflate(
      mpElementEdgeMarginOnScreen / canvasScale,
    );
    ui.PictureRecorder recorder = ui.PictureRecorder();
    Canvas recordingCanvas = Canvas(recorder);
    int weight = 0;

    for (final CustomPainter painter in painters) {
      final Iterable<(CustomPainter, int)> parts = switch (painter) {
        final MPSplittablePainter splittable => splittable.split(
          mpCanvasPieceMaxWeight,
        ),
        final MPElementPainter element => <(CustomPainter, int)>[
          if (element.cullBounds.overlaps(elementsCullArea))
            (painter, mpElementDrawingWeight),
        ],
        _ => <(CustomPainter, int)>[(painter, mpElementDrawingWeight)],
      };

      for (final (CustomPainter part, int partWeight) in parts) {
        if ((weight > 0) && (weight + partWeight > mpCanvasPieceMaxWeight)) {
          yield recorder.endRecording();
          recorder = ui.PictureRecorder();
          recordingCanvas = Canvas(recorder);
          weight = 0;
        }
        _paintWithin(
          part,
          canvas: recordingCanvas,
          size: size,
          cullArea: cullArea,
          elementsCullArea: elementsCullArea,
        );
        weight += partWeight;
      }
    }

    yield recorder.endRecording();
  }

  /// For a drawing drawn into tiles without [record]: see [isHeavy].
  void markHeavy() => _isHeavy = true;
}
