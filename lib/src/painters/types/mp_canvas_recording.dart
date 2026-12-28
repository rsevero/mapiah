// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:material_ui/material_ui.dart';

/// The drawing commands of [painters], in canvas coordinates, recorded once
/// for an area and drawn again by the `THElementsPainter`s that use it: the
/// canvas and the zoom loupe share one, as both draw the same.
///
/// It is released when its last user is removed: see [addUser].
class MPCanvasRecording {
  final List<CustomPainter> painters;

  ui.Picture? _picture;
  Rect _area = Rect.zero;
  double _canvasScale = 0.0;
  double _pixelRatio = 0.0;
  bool _isHeavy = false;
  int _recordsCount = 0;

  final Set<Object> _users = Set<Object>.identity();

  MPCanvasRecording({required this.painters});

  /// The recorded commands: only after [record].
  ui.Picture get picture => _picture!;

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
    final Rect cullArea = area.inflate(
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

    _picture?.dispose();
    _picture = recorder.endRecording();
    _area = area;
    _canvasScale = canvasScale;
    _pixelRatio = pixelRatio;
    _recordsCount++;

    /// A light recording draws about as fast as tiles would, without the
    /// cost of making them: only heavy ones get tiles.
    _isHeavy =
        _picture!.approximateBytesUsed >= mpCanvasRecordingRasterizeMinBytes;
  }
}
