// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/types/mp_cullable_painter.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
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
  /// [mpCanvasRecordingRasterizeMinBytes]) is drawn into tiles, images of
  /// [mpCanvasTileSize] pixels at the screen's resolution, from the first
  /// pan after it was recorded, or from when the drawing has stayed the same
  /// for a while (see [onTilesNeeded]), and the following pans draw those tiles
  /// instead of the recording's drawing commands: a pan frame then costs
  /// about the same however big the drawing is. Each pan frame makes the
  /// screen's missing tiles and the missing ones of one side of the ring
  /// around it, so a pan finds them made: each in one block, as going
  /// through the recording costs about the same for one tile as for many. The tiles stay until a
  /// zoom or a change of the drawing (a new painter), so a pan back over
  /// them costs nothing, unless there are more than [maxTiles]: then those
  /// farthest from the screen are dropped. The drawing is only recorded
  /// again when a tile to make lies outside the recorded area. Content shown
  /// magnified, as in the zoom loupe, needs [magnifiedArea], or the tiles
  /// would be blurry.
  final bool rasterizeRecording;

  /// The area shown magnified, in the zoom loupe, or null on the canvas.
  /// The tiles are then made at the magnified resolution and only where
  /// this area is, with none beforehand around it, as they cover little of
  /// the drawing. The painter repaints when it changes.
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  /// The most tiles kept: see [rasterizeRecording].
  final int maxTiles;

  /// Called when a heavy recording was drawn without tiles, with
  /// [rasterizeRecording]. Flutter draws the recording's commands again on
  /// every frame of the window, even one that only moves the loupe, so the
  /// widget should repaint this painter, through [repaintForTiles], once
  /// the drawing stays the same for a while: that paint draws the tiles.
  final VoidCallback? onTilesNeeded;

  ui.Picture? _recording;

  /// The canvas area [_recording] holds.
  Rect _recordedArea = Rect.zero;

  /// The canvas scale [_recording] was made at.
  double _recordedScale = 0.0;

  /// The device pixel ratio [_recording] was made at.
  double _recordedPixelRatio = 0.0;

  /// Whether [_recording] is heavy enough to be drawn into tiles: see
  /// [rasterizeRecording].
  bool _isHeavy = false;

  /// The magnification [_tiles] and [_recordedArea] were made for.
  double _recordedMagnification = 1.0;

  /// The tiles made, by their column and row: see [_tileRect].
  final Map<(int, int), ui.Image> _tiles = <(int, int), ui.Image>{};

  THElementsPainter({
    required this.painters,
    required this.th2FileEditController,
    this.reuseRecording = false,
    this.rasterizeRecording = false,
    this.maxTiles = mpCanvasTilesMaxCount,
    this.onTilesNeeded,
    this.magnifiedArea,
    Listenable? repaintForTiles,
  }) : super(
         repaint: reuseRecording
             ? Listenable.merge(<Listenable?>[
                 th2FileEditController.canvasTransformNotifier,
                 repaintForTiles,
                 magnifiedArea,
               ])
             : null,
       );

  /// How many tiles this painter holds.
  @visibleForTesting
  int get debugTileCount => _tiles.length;

  double get _magnification => magnifiedArea?.value.magnification ?? 1.0;

  /// The pixels of the tiles for each canvas unit.
  double get _tilePixelsPerCanvasUnit =>
      _recordedScale * _recordedPixelRatio * _recordedMagnification;

  /// Releases the recording and its images, once this painter is no longer
  /// drawn.
  void releaseRecording() {
    _recording?.dispose();
    _recording = null;
    _disposeTiles();
  }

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

    if ((_recording == null) ||
        (_recordedScale != canvasScale) ||
        (_recordedPixelRatio != pixelRatio) ||
        (_recordedMagnification != _magnification)) {
      /// A zoom records on each step: tiles are only worth making once the
      /// same recording is drawn again, by a pan or by [repaintForTiles].
      _disposeTiles();
      _record(
        visibleArea: visibleArea,
        canvasScale: canvasScale,
        pixelRatio: pixelRatio,
        size: size,
      );
      canvas.drawPicture(_recording!);

      if (rasterizeRecording && _isHeavy) {
        onTilesNeeded?.call();
      }

      return;
    }

    if (!rasterizeRecording || !_isHeavy) {
      if (!_contains(_recordedArea, visibleArea)) {
        _record(
          visibleArea: visibleArea,
          canvasScale: canvasScale,
          pixelRatio: pixelRatio,
          size: size,
        );
      }

      canvas.drawPicture(_recording!);

      return;
    }

    _paintTiles(canvas: canvas, visibleArea: visibleArea, size: size);
  }

  /// Draws the screen's tiles, making the missing ones, then makes some of
  /// the ring around them and drops those far away.
  void _paintTiles({
    required Canvas canvas,
    required Rect visibleArea,
    required Size size,
  }) {
    final double pixelsPerCanvasUnit = _tilePixelsPerCanvasUnit;
    final Rect? magnifiedScreenRect = magnifiedArea?.value.screenRect;
    final _MPTileRange visibleTiles = _tileRange(
      (magnifiedScreenRect == null)
          ? visibleArea
          : Rect.fromPoints(
              th2FileEditController.offsetScreenToCanvas(
                magnifiedScreenRect.topLeft,
              ),
              th2FileEditController.offsetScreenToCanvas(
                magnifiedScreenRect.bottomRight,
              ),
            ),
      pixelsPerCanvasUnit,
    );
    final bool needsRecording = visibleTiles.tiles.any(
      ((int, int) tile) =>
          !_tiles.containsKey(tile) &&
          !_contains(_recordedArea, _tileRect(tile, pixelsPerCanvasUnit)),
    );

    if (needsRecording) {
      _record(
        visibleArea: visibleArea,
        canvasScale: _recordedScale,
        pixelRatio: _recordedPixelRatio,
        size: size,
      );
    }

    final Paint tilePaint = _tilePaint();
    final double tileCanvasSize = mpCanvasTileSize / pixelsPerCanvasUnit;

    _makeMissingTiles(
      visibleTiles.tiles.where(((int, int) tile) => !_tiles.containsKey(tile)),
      pixelsPerCanvasUnit,
    );

    for (final (int, int) tile in visibleTiles.tiles) {
      final ui.Image image = _tiles[tile]!;

      /// The tile's pixels to canvas coordinates: see [_tileRect].
      canvas.save();
      canvas.translate(tile.$1 * tileCanvasSize, -tile.$2 * tileCanvasSize);
      canvas.scale(1 / pixelsPerCanvasUnit, -1 / pixelsPerCanvasUnit);
      canvas.drawImage(image, Offset.zero, tilePaint);
      canvas.restore();
    }

    if (magnifiedArea == null) {
      _prefetchOneSide(visibleTiles, pixelsPerCanvasUnit);
    }

    _dropFarthestTiles(visibleTiles);
  }

  /// Makes the missing tiles of one side of the ring around [visibleTiles]
  /// (the row above, the row below, the column on the left or the one on
  /// the right, in this order), in one block: going through [_recording]
  /// once for the whole side, rather than once for each tile.
  void _prefetchOneSide(_MPTileRange visibleTiles, double pixelsPerCanvasUnit) {
    final _MPTileRange ring = visibleTiles.inflate(1);
    final List<_MPTileRange> sides = <_MPTileRange>[
      _MPTileRange(
        firstColumn: ring.firstColumn,
        lastColumn: ring.lastColumn,
        firstRow: ring.firstRow,
        lastRow: ring.firstRow,
      ),
      _MPTileRange(
        firstColumn: ring.firstColumn,
        lastColumn: ring.lastColumn,
        firstRow: ring.lastRow,
        lastRow: ring.lastRow,
      ),
      _MPTileRange(
        firstColumn: ring.firstColumn,
        lastColumn: ring.firstColumn,
        firstRow: visibleTiles.firstRow,
        lastRow: visibleTiles.lastRow,
      ),
      _MPTileRange(
        firstColumn: ring.lastColumn,
        lastColumn: ring.lastColumn,
        firstRow: visibleTiles.firstRow,
        lastRow: visibleTiles.lastRow,
      ),
    ];

    for (final _MPTileRange side in sides) {
      final List<(int, int)> missing = side.tiles
          .where(
            ((int, int) tile) =>
                !_tiles.containsKey(tile) &&
                _contains(_recordedArea, _tileRect(tile, pixelsPerCanvasUnit)),
          )
          .toList();

      if (missing.isNotEmpty) {
        _makeMissingTiles(missing, pixelsPerCanvasUnit);

        return;
      }
    }
  }

  /// Drops the tiles farthest from [visibleTiles] beyond [maxTiles].
  void _dropFarthestTiles(_MPTileRange visibleTiles) {
    final int excess = _tiles.length - maxTiles;

    if (excess <= 0) {
      return;
    }

    final List<(int, int)> farthestFirst = _tiles.keys.toList()
      ..sort(
        ((int, int) a, (int, int) b) =>
            visibleTiles.distanceTo(b).compareTo(visibleTiles.distanceTo(a)),
      );

    for (final (int, int) tile in farthestFirst.take(excess)) {
      if (visibleTiles.contains(tile)) {
        break;
      }

      _tiles.remove(tile)!.dispose();
    }
  }

  /// The canvas area of [tile]. Tiles split the canvas, at
  /// [pixelsPerCanvasUnit] pixels per canvas unit, into squares of
  /// [mpCanvasTileSize] pixels: column `i` and row `j` hold the pixels from
  /// `i * mpCanvasTileSize` (to the right) and from `j * mpCanvasTileSize`
  /// (downwards, as the canvas' Y axis points up) from the canvas origin.
  static Rect _tileRect((int, int) tile, double pixelsPerCanvasUnit) {
    final double tileCanvasSize = mpCanvasTileSize / pixelsPerCanvasUnit;

    return Rect.fromLTRB(
      tile.$1 * tileCanvasSize,
      -(tile.$2 + 1) * tileCanvasSize,
      (tile.$1 + 1) * tileCanvasSize,
      -tile.$2 * tileCanvasSize,
    );
  }

  /// The tiles that [area] touches.
  static _MPTileRange _tileRange(Rect area, double pixelsPerCanvasUnit) {
    final double pixelsPerTile = mpCanvasTileSize.toDouble();

    return _MPTileRange(
      firstColumn: ((area.left * pixelsPerCanvasUnit) / pixelsPerTile).floor(),
      lastColumn:
          ((area.right * pixelsPerCanvasUnit) / pixelsPerTile).ceil() - 1,
      firstRow: ((-area.bottom * pixelsPerCanvasUnit) / pixelsPerTile).floor(),
      lastRow: ((-area.top * pixelsPerCanvasUnit) / pixelsPerTile).ceil() - 1,
    );
  }

  static Paint _tilePaint() => Paint()
    ..isAntiAlias = false
    ..filterQuality = FilterQuality.none;

  /// Makes [tiles]: the block of tiles around them is drawn into one image,
  /// going through [_recording] once, and each tile is cut from it, which
  /// costs about nothing; drawing each tile from the recording goes through
  /// all of it each time.
  void _makeMissingTiles(
    Iterable<(int, int)> tiles,
    double pixelsPerCanvasUnit,
  ) {
    final List<(int, int)> missing = tiles.toList();

    if (missing.isEmpty) {
      return;
    }

    if (missing.length == 1) {
      _tiles[missing.single] = _makeTile(missing.single, pixelsPerCanvasUnit);

      return;
    }

    int firstColumn = missing.first.$1;
    int lastColumn = firstColumn;
    int firstRow = missing.first.$2;
    int lastRow = firstRow;

    for (final (int, int) tile in missing) {
      firstColumn = (tile.$1 < firstColumn) ? tile.$1 : firstColumn;
      lastColumn = (tile.$1 > lastColumn) ? tile.$1 : lastColumn;
      firstRow = (tile.$2 < firstRow) ? tile.$2 : firstRow;
      lastRow = (tile.$2 > lastRow) ? tile.$2 : lastRow;
    }

    final ui.Image block = _drawTiles(
      firstColumn: firstColumn,
      firstRow: firstRow,
      columns: lastColumn - firstColumn + 1,
      rows: lastRow - firstRow + 1,
      pixelsPerCanvasUnit: pixelsPerCanvasUnit,
    );
    final Paint tilePaint = _tilePaint();
    const Rect tileBounds = Rect.fromLTWH(
      0,
      0,
      mpCanvasTileSize * 1.0,
      mpCanvasTileSize * 1.0,
    );

    for (final (int, int) tile in missing) {
      final ui.PictureRecorder recorder = ui.PictureRecorder();

      Canvas(recorder).drawImageRect(
        block,
        tileBounds.shift(
          Offset(
            ((tile.$1 - firstColumn) * mpCanvasTileSize).toDouble(),
            ((tile.$2 - firstRow) * mpCanvasTileSize).toDouble(),
          ),
        ),
        tileBounds,
        tilePaint,
      );

      final ui.Picture tilePicture = recorder.endRecording();

      _tiles[tile] = tilePicture.toImageSync(
        mpCanvasTileSize,
        mpCanvasTileSize,
      );
      tilePicture.dispose();
    }

    /// The tiles' pictures keep what they draw from it.
    block.dispose();
  }

  /// Draws the part of [_recording] in [tile] into an image.
  ui.Image _makeTile((int, int) tile, double pixelsPerCanvasUnit) {
    return _drawTiles(
      firstColumn: tile.$1,
      firstRow: tile.$2,
      columns: 1,
      rows: 1,
      pixelsPerCanvasUnit: pixelsPerCanvasUnit,
    );
  }

  /// Draws the part of [_recording] in the [columns] by [rows] tiles from
  /// [firstColumn] and [firstRow] into one image.
  ui.Image _drawTiles({
    required int firstColumn,
    required int firstRow,
    required int columns,
    required int rows,
    required double pixelsPerCanvasUnit,
  }) {
    final double tileCanvasSize = mpCanvasTileSize / pixelsPerCanvasUnit;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas tileCanvas = Canvas(recorder);

    /// Canvas coordinates to the image's pixels: see [_tileRect].
    tileCanvas.scale(pixelsPerCanvasUnit, -pixelsPerCanvasUnit);
    tileCanvas.translate(
      -firstColumn * tileCanvasSize,
      firstRow * tileCanvasSize,
    );

    /// Only the recording's drawing commands that reach the tiles.
    tileCanvas.clipRect(
      _tileRect((
        firstColumn,
        firstRow + rows - 1,
      ), pixelsPerCanvasUnit).expandToInclude(
        _tileRect((firstColumn + columns - 1, firstRow), pixelsPerCanvasUnit),
      ),
    );
    tileCanvas.drawPicture(_recording!);

    final ui.Picture tilesPicture = recorder.endRecording();
    final ui.Image image = tilesPicture.toImageSync(
      columns * mpCanvasTileSize,
      rows * mpCanvasTileSize,
    );

    tilesPicture.dispose();

    return image;
  }

  void _disposeTiles() {
    for (final ui.Image image in _tiles.values) {
      image.dispose();
    }

    _tiles.clear();
  }

  void _record({
    required Rect visibleArea,
    required double canvasScale,
    required double pixelRatio,
    required Size size,
  }) {
    final double horizontalMargin =
        visibleArea.width * mpCanvasRecordingMarginFactor;
    final double verticalMargin =
        visibleArea.height * mpCanvasRecordingMarginFactor;
    Rect recordedArea = Rect.fromLTRB(
      visibleArea.left - horizontalMargin,
      visibleArea.top - verticalMargin,
      visibleArea.right + horizontalMargin,
      visibleArea.bottom + verticalMargin,
    );

    if (rasterizeRecording) {
      /// Whole tiles, so that each tile the screen touches can be made.
      final double pixelsPerCanvasUnit =
          canvasScale * pixelRatio * _magnification;
      final _MPTileRange tiles = _tileRange(recordedArea, pixelsPerCanvasUnit);

      recordedArea =
          _tileRect((
            tiles.firstColumn,
            tiles.lastRow,
          ), pixelsPerCanvasUnit).expandToInclude(
            _tileRect((tiles.lastColumn, tiles.firstRow), pixelsPerCanvasUnit),
          );
    }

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
    _recordedPixelRatio = pixelRatio;
    _recordedMagnification = _magnification;

    /// A light recording draws about as fast as tiles would, without the
    /// cost of making them: only heavy ones get tiles.
    _isHeavy =
        _recording!.approximateBytesUsed >= mpCanvasRecordingRasterizeMinBytes;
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
    oldDelegate.releaseRecording();

    return painters.length != oldDelegate.painters.length ||
        !const ListEquality<CustomPainter>().equals(
          painters,
          oldDelegate.painters,
        );
  }
}

/// A rectangle of tiles: see `THElementsPainter._tileRect`.
class _MPTileRange {
  final int firstColumn;
  final int lastColumn;
  final int firstRow;
  final int lastRow;

  const _MPTileRange({
    required this.firstColumn,
    required this.lastColumn,
    required this.firstRow,
    required this.lastRow,
  });

  Iterable<(int, int)> get tiles sync* {
    for (int row = firstRow; row <= lastRow; row++) {
      for (int column = firstColumn; column <= lastColumn; column++) {
        yield (column, row);
      }
    }
  }

  bool contains((int, int) tile) =>
      (tile.$1 >= firstColumn) &&
      (tile.$1 <= lastColumn) &&
      (tile.$2 >= firstRow) &&
      (tile.$2 <= lastRow);

  /// How many tiles away from this range [tile] is, 0 inside it.
  int distanceTo((int, int) tile) {
    final int columns = (tile.$1 < firstColumn)
        ? (firstColumn - tile.$1)
        : ((tile.$1 > lastColumn) ? (tile.$1 - lastColumn) : 0);
    final int rows = (tile.$2 < firstRow)
        ? (firstRow - tile.$2)
        : ((tile.$2 > lastRow) ? (tile.$2 - lastRow) : 0);

    return (columns > rows) ? columns : rows;
  }

  _MPTileRange inflate(int tiles) => _MPTileRange(
    firstColumn: firstColumn - tiles,
    lastColumn: lastColumn + tiles,
    firstRow: firstRow - tiles,
    lastRow: lastRow + tiles,
  );
}
