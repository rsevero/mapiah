// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' as ui;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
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
  /// the drawing. For the same reason they are made from the first paint, and
  /// from only what reaches them, instead of going through the recording of
  /// the whole screen. The painter repaints when it changes.
  final ValueListenable<MPMagnifiedArea>? magnifiedArea;

  /// Where the drawing is, as the position of one of its points, for a drawing
  /// that may move as a whole, or null. This painter repaints when it changes,
  /// with what it already has, as in a pan: see [_shift].
  final ValueListenable<Offset?>? drawingPosition;

  /// The value of [drawingPosition] the [painters] are for.
  final Offset? _paintersPosition;

  /// The most tiles kept: see [rasterizeRecording].
  final int maxTiles;

  /// Called when a heavy recording was drawn without tiles, with
  /// [rasterizeRecording]. Flutter draws the recording's commands again on
  /// every frame of the window, even one that only moves the loupe, so the
  /// widget should repaint this painter, through [repaintForTiles], once
  /// the drawing stays the same for a while: that paint draws the tiles.
  final VoidCallback? onTilesNeeded;

  /// Whether a heavy recording is drawn into tiles from the first paint, as
  /// after a zoom: drawing it without them first would take as long again.
  final bool makesTilesAtOnce;

  /// Called when the tiles of the sharp drawing after a zoom are made: the
  /// widget repaints this painter. See [_standIn].
  final VoidCallback? onTilesMade;

  /// The painter of before the zoom, whose tiles are drawn, scaled, until this
  /// one has the first piece of its own, or again if another zoom cancels them:
  /// a big drawing takes seconds. This one releases it.
  THElementsPainter? _standIn;

  /// Repaints only this painter, to show the pieces made so far.
  final ValueNotifier<int>? piecesNotifier;

  /// The pieces of the sharp drawing made so far, and their tiles: see
  /// [_makeTilesInPieces].
  ui.Image? _shownPieces;
  _MPTileRange? _shownPiecesRange;

  /// Changes when the tiles being made aren't needed anymore.
  int _makingID = 0;
  bool _isMakingTiles = false;

  /// While a zoom lasts, draws what this painter already has, scaled, instead
  /// of drawing everything again at each step: see [canShowZoom]. The widget
  /// replaces this painter when the zoom ends.
  bool isShowingZoom = false;

  /// The recording of [painters], with [reuseRecording]: its own, or one
  /// shared with other painters that draw the same.
  final MPCanvasRecording recording;

  /// The canvas scale [_tiles] are for, 0 before the first paint.
  double _tilesScale = 0.0;

  /// The device pixel ratio [_tiles] are for.
  double _tilesPixelRatio = 0.0;

  /// The magnification [_tiles] are for.
  double _tilesMagnification = 1.0;

  /// The tiles made, by their column and row: see [_tileRect].
  final Map<(int, int), ui.Image> _tiles = <(int, int), ui.Image>{};

  /// Whether this painter goes on from the tiles of the one it replaced: see
  /// [_takeTilesOf].
  bool _hasTakenTiles = false;

  /// The tiles of the replaced painter that this one draws differently. They
  /// are made from what reaches them, without recording the whole drawing.
  final Set<(int, int)> _changedTiles = <(int, int)>{};

  THElementsPainter({
    required this.painters,
    required this.th2FileEditController,
    this.reuseRecording = false,
    this.rasterizeRecording = false,
    this.maxTiles = mpCanvasTilesMaxCount,
    this.onTilesNeeded,
    this.makesTilesAtOnce = false,
    this.onTilesMade,
    this.piecesNotifier,
    THElementsPainter? replacedAfterZoom,
    this.magnifiedArea,
    this.drawingPosition,
    MPCanvasRecording? recording,
    Listenable? repaintForTiles,
  }) : assert((recording == null) || identical(recording.painters, painters)),
       recording = recording ?? MPCanvasRecording(painters: painters),
       _standIn = replacedAfterZoom?._ownStandIn,
       _paintersPosition = drawingPosition?.value,
       super(
         repaint: reuseRecording
             ? Listenable.merge(<Listenable?>[
                 th2FileEditController.canvasTransformNotifier,
                 repaintForTiles,
                 piecesNotifier,
                 magnifiedArea,
                 drawingPosition,
               ])
             : null,
       );

  /// What can stand in for a painter that replaces this one after a zoom.
  THElementsPainter? get _ownStandIn =>
      _standIn ?? (hasHeavyTiles ? this : null);

  /// Whether its tiles after a zoom are still being made.
  @visibleForTesting
  bool get debugIsMakingTiles => _standIn != null;

  /// Whether the pieces of the sharp drawing made so far are shown.
  @visibleForTesting
  bool get debugIsShowingPieces => _shownPieces != null;

  /// Whether it has images to draw scaled while a zoom lasts, of a drawing that
  /// takes long to draw. The loupe has images of any drawing.
  bool get hasHeavyTiles =>
      (_standIn != null) || (_tiles.isNotEmpty && recording.isHeavy);

  /// Whether what it has can be drawn scaled: its tiles or, without them, a
  /// recording that is light to draw.
  bool get canShowZoom =>
      (_standIn != null) ||
      _tiles.isNotEmpty ||
      (recording.isRecorded && !recording.isHeavy);

  /// How many tiles this painter holds.
  @visibleForTesting
  int get debugTileCount => _tiles.length;

  /// The tiles this painter holds.
  @visibleForTesting
  Map<(int, int), ui.Image> get debugTiles => Map.unmodifiable(_tiles);

  double get _magnification => magnifiedArea?.value.magnification ?? 1.0;

  /// How far the drawing moved since [painters] were made, on the canvas.
  Offset get _shift {
    final Offset? from = _paintersPosition;
    final Offset? to = drawingPosition?.value;

    return ((from == null) || (to == null)) ? Offset.zero : to - from;
  }

  /// The area of the screen, where [painters] draw.
  Rect get _visibleArea =>
      th2FileEditController.visibleCanvasArea.shift(-_shift);

  void _translateByShift(Canvas canvas) {
    final Offset shift = _shift;

    canvas.translate(shift.dx, shift.dy);
  }

  /// The width and height of the tiles, in pixels.
  int get _tileSize =>
      (magnifiedArea == null) ? mpCanvasTileSize : mpLoupeTileSize;

  /// The pixels of the tiles for each canvas unit.
  double get _tilePixelsPerCanvasUnit =>
      _tilesScale * _tilesPixelRatio * _tilesMagnification;

  /// Releases the recording and its images, once this painter is no longer
  /// drawn.
  void releaseRecording() {
    _cancelMakingTiles();
    _releaseStandIn();
    recording.removeUser(this);
    _tilesScale = 0.0;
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

    final Rect visibleArea = _visibleArea;
    final THElementsPainter? standIn = _standIn;

    if (isShowingZoom && canShowZoom) {
      _cancelMakingTiles();
      (standIn ?? this)._paintZoom(canvas);

      return;
    }

    if (standIn != null) {
      if (!_isMakingTiles) {
        unawaited(_makeTilesInPieces(size));
      }

      final ui.Image? pieces = _shownPieces;

      if (pieces == null) {
        standIn._paintZoom(canvas);
      } else {
        final _MPTileRange range = _shownPiecesRange!;

        _translateByShift(canvas);
        _paintTile(
          canvas,
          (range.firstColumn, range.firstRow),
          pieces,
          _tilePixelsPerCanvasUnit,
          _tilePaint(),
        );
      }

      return;
    }

    _translateByShift(canvas);

    final double canvasScale = th2FileEditController.canvasScale;
    final double pixelRatio = th2FileEditController.devicePixelRatio;
    final bool isFirstPaint =
        (_tilesScale != canvasScale) ||
        (_tilesPixelRatio != pixelRatio) ||
        (_tilesMagnification != _magnification);

    recording.addUser(this);

    if (isFirstPaint) {
      _disposeTiles();
      _tilesScale = canvasScale;
      _tilesPixelRatio = pixelRatio;
      _tilesMagnification = _magnification;
    }

    if (isFirstPaint && makesTilesAtOnce) {
      _ensureRecording(
        neededArea: visibleArea,
        visibleArea: visibleArea,
        size: size,
      );
    }

    final bool isDrawnWithTiles =
        (magnifiedArea != null) ||
        ((!isFirstPaint || makesTilesAtOnce) &&
            (_hasTakenTiles || recording.isHeavy));

    if (!rasterizeRecording || !isDrawnWithTiles) {
      /// A zoom records on each step: tiles are only worth making once the
      /// same recording is drawn again, by a pan or by [repaintForTiles].
      _ensureRecording(
        neededArea: visibleArea,
        visibleArea: visibleArea,
        size: size,
      );
      canvas.drawPicture(recording.picture);

      if (isFirstPaint && rasterizeRecording && recording.isHeavy) {
        onTilesNeeded?.call();
      }

      return;
    }

    _paintTiles(canvas: canvas, visibleArea: visibleArea, size: size);
  }

  /// Draws the tiles made before the zoom, scaled. Where there were none, as
  /// around the drawing after zooming out, nothing is drawn until it ends.
  void _paintZoom(Canvas canvas) {
    final Rect visibleArea = _visibleArea;

    _translateByShift(canvas);

    if (_tiles.isEmpty) {
      canvas.drawPicture(recording.picture);

      return;
    }

    final double pixelsPerCanvasUnit = _tilePixelsPerCanvasUnit;
    final Paint tilePaint = Paint()
      ..isAntiAlias = false
      ..filterQuality = FilterQuality.low;

    for (final (int, int) tile in _tiles.keys) {
      if (_tileRect(tile, pixelsPerCanvasUnit).overlaps(visibleArea)) {
        _paintTile(canvas, tile, _tiles[tile]!, pixelsPerCanvasUnit, tilePaint);
      }
    }
  }

  void _cancelMakingTiles() {
    _makingID++;
    _isMakingTiles = false;
    _hidePieces();
  }

  void _hidePieces() {
    _shownPieces?.dispose();
    _shownPieces = null;
    _shownPiecesRange = null;
  }

  void _showPieces(ui.Image block, _MPTileRange range) {
    _hidePieces();
    _shownPieces = block.clone();
    _shownPiecesRange = range;
    piecesNotifier!.value++;
  }

  void _releaseStandIn() {
    _standIn?.releaseRecording();
    _standIn = null;
  }

  /// Makes the tiles of the screen in one image, adding to it one piece of the
  /// drawing after another. Each one is only sent to be drawn when the one
  /// before it is ready, so the window is drawn, and may cancel the others,
  /// between them.
  Future<void> _makeTilesInPieces(Size size) async {
    final int makingID = ++_makingID;

    _isMakingTiles = true;
    recording.addUser(this);
    _tilesScale = th2FileEditController.canvasScale;
    _tilesPixelRatio = th2FileEditController.devicePixelRatio;
    _tilesMagnification = _magnification;

    final double pixelsPerCanvasUnit = _tilePixelsPerCanvasUnit;
    final _MPTileRange range = _tileRange(_shownArea, pixelsPerCanvasUnit);
    final Stopwatch sinceShown = Stopwatch()..start();
    ui.Image? block;

    for (final ui.Picture piece in recording.piecesOf(
      area: _tileRect((range.firstColumn, range.lastRow), pixelsPerCanvasUnit)
          .expandToInclude(
            _tileRect((range.lastColumn, range.firstRow), pixelsPerCanvasUnit),
          ),
      canvasScale: _tilesScale,
      size: size,
    )) {
      final ui.Picture picture = _tilesPicture(
        firstColumn: range.firstColumn,
        firstRow: range.firstRow,
        columns: range.columns,
        rows: range.rows,
        pixelsPerCanvasUnit: pixelsPerCanvasUnit,
        source: piece,
        under: block,
      );
      final ui.Image image = await picture.toImage(
        range.columns * _tileSize,
        range.rows * _tileSize,
      );

      picture.dispose();
      piece.dispose();
      block?.dispose();
      block = image;
      if (makingID != _makingID) {
        block.dispose();

        return;
      }
      if ((piecesNotifier != null) &&
          ((_shownPieces == null) ||
              (sinceShown.elapsed >= mpCanvasPiecesShowInterval))) {
        _showPieces(block, range);
        sinceShown.reset();
      }
    }

    _cutTiles(
      range.tiles,
      block: block!,
      firstColumn: range.firstColumn,
      firstRow: range.firstRow,
    );
    block.dispose();
    recording.markHeavy();
    _isMakingTiles = false;
    _hidePieces();
    _releaseStandIn();
    onTilesMade?.call();
  }

  void _paintTile(
    Canvas canvas,
    (int, int) tile,
    ui.Image image,
    double pixelsPerCanvasUnit,
    Paint tilePaint,
  ) {
    final double tileCanvasSize = _tileSize / pixelsPerCanvasUnit;

    /// The tile's pixels to canvas coordinates: see [_tileRect].
    canvas.save();
    canvas.translate(tile.$1 * tileCanvasSize, -tile.$2 * tileCanvasSize);
    canvas.scale(1 / pixelsPerCanvasUnit, -1 / pixelsPerCanvasUnit);
    canvas.drawImage(image, Offset.zero, tilePaint);
    canvas.restore();
  }

  /// The canvas area this painter shows, where [painters] draw: the one of the
  /// screen or, in the loupe, only the magnified one.
  Rect get _shownArea {
    final Rect? magnifiedScreenRect = magnifiedArea?.value.screenRect;

    return (magnifiedScreenRect == null)
        ? _visibleArea
        : Rect.fromPoints(
            th2FileEditController.offsetScreenToCanvas(
              magnifiedScreenRect.topLeft,
            ),
            th2FileEditController.offsetScreenToCanvas(
              magnifiedScreenRect.bottomRight,
            ),
          ).shift(-_shift);
  }

  /// Draws the screen's tiles, making the missing ones, then makes some of
  /// the ring around them and drops those far away.
  void _paintTiles({
    required Canvas canvas,
    required Rect visibleArea,
    required Size size,
  }) {
    final double pixelsPerCanvasUnit = _tilePixelsPerCanvasUnit;
    final _MPTileRange visibleTiles = _tileRange(
      _shownArea,
      pixelsPerCanvasUnit,
    );
    final List<(int, int)> missingTiles = visibleTiles.tiles
        .where(((int, int) tile) => !_tiles.containsKey(tile))
        .toList();

    if ((magnifiedArea != null) || _changedTiles.containsAll(missingTiles)) {
      _makeChangedTiles(missingTiles, pixelsPerCanvasUnit, size);
      missingTiles.clear();
    }

    if (missingTiles.isNotEmpty) {
      _ensureRecording(
        neededArea: missingTiles
            .map(((int, int) tile) => _tileRect(tile, pixelsPerCanvasUnit))
            .reduce((Rect a, Rect b) => a.expandToInclude(b)),
        visibleArea: visibleArea,
        size: size,
      );
      _makeMissingTiles(missingTiles, pixelsPerCanvasUnit, recording.picture);
    }

    final Paint tilePaint = _tilePaint();

    for (final (int, int) tile in visibleTiles.tiles) {
      _paintTile(canvas, tile, _tiles[tile]!, pixelsPerCanvasUnit, tilePaint);
    }

    if (magnifiedArea == null) {
      _prefetchOneSide(visibleTiles, pixelsPerCanvasUnit);
    }

    _dropFarthestTiles(visibleTiles);
  }

  /// Makes [tiles], in [_changedTiles] or in the loupe, from only the elements
  /// that reach them: each group of tiles side by side on its own, as the elements that
  /// change may be far from each other.
  void _makeChangedTiles(
    List<(int, int)> tiles,
    double pixelsPerCanvasUnit,
    Size size,
  ) {
    final Set<(int, int)> remaining = tiles.toSet();

    while (remaining.isNotEmpty) {
      final List<(int, int)> group = <(int, int)>[remaining.first];

      remaining.remove(group.first);

      for (int i = 0; i < group.length; i++) {
        final (int column, int row) = group[i];

        for (final (int, int) neighbor in <(int, int)>[
          (column - 1, row),
          (column + 1, row),
          (column, row - 1),
          (column, row + 1),
        ]) {
          if (remaining.remove(neighbor)) {
            group.add(neighbor);
          }
        }
      }

      final ui.Picture picture = recording.pictureOf(
        area: group
            .map(((int, int) tile) => _tileRect(tile, pixelsPerCanvasUnit))
            .reduce((Rect a, Rect b) => a.expandToInclude(b)),
        canvasScale: _tilesScale,
        size: size,
      );

      _makeMissingTiles(group, pixelsPerCanvasUnit, picture);
      picture.dispose();
    }
  }

  /// Makes the missing tiles of one side of the ring around [visibleTiles]
  /// (the row above, the row below, the column on the left or the one on
  /// the right, in this order), in one block: going through [recording]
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
                _isRecorded(_tileRect(tile, pixelsPerCanvasUnit)),
          )
          .toList();

      if (missing.isNotEmpty) {
        _makeMissingTiles(missing, pixelsPerCanvasUnit, recording.picture);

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
  /// [_tileSize] pixels: column `i` and row `j` hold the pixels from
  /// `i * _tileSize` (to the right) and from `j * _tileSize`
  /// (downwards, as the canvas' Y axis points up) from the canvas origin.
  Rect _tileRect((int, int) tile, double pixelsPerCanvasUnit) {
    final double tileCanvasSize = _tileSize / pixelsPerCanvasUnit;

    return Rect.fromLTRB(
      tile.$1 * tileCanvasSize,
      -(tile.$2 + 1) * tileCanvasSize,
      (tile.$1 + 1) * tileCanvasSize,
      -tile.$2 * tileCanvasSize,
    );
  }

  /// The tiles that [area] touches.
  _MPTileRange _tileRange(Rect area, double pixelsPerCanvasUnit) {
    final double pixelsPerTile = _tileSize.toDouble();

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

  /// Makes [tiles] from [source], all or part of [recording]: the block of tiles around them is drawn into one image,
  /// going through [source] once, and each tile is cut from it, which
  /// costs about nothing; drawing each tile from the recording goes through
  /// all of it each time.
  void _makeMissingTiles(
    Iterable<(int, int)> tiles,
    double pixelsPerCanvasUnit,
    ui.Picture source,
  ) {
    final List<(int, int)> missing = tiles.toList();

    if (missing.isEmpty) {
      return;
    }

    if (missing.length == 1) {
      _tiles[missing.single] = _makeTile(
        missing.single,
        pixelsPerCanvasUnit,
        source,
      );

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
      source: source,
    );

    _cutTiles(
      missing,
      block: block,
      firstColumn: firstColumn,
      firstRow: firstRow,
    );

    /// The tiles' pictures keep what they draw from it.
    block.dispose();
  }

  /// Cuts [tiles] from [block], which starts at [firstColumn] and [firstRow].
  void _cutTiles(
    Iterable<(int, int)> tiles, {
    required ui.Image block,
    required int firstColumn,
    required int firstRow,
  }) {
    final Paint tilePaint = _tilePaint();
    final Rect tileBounds = Offset.zero & Size.square(_tileSize.toDouble());

    for (final (int, int) tile in tiles) {
      final ui.PictureRecorder recorder = ui.PictureRecorder();

      Canvas(recorder).drawImageRect(
        block,
        tileBounds.shift(
          Offset(
            ((tile.$1 - firstColumn) * _tileSize).toDouble(),
            ((tile.$2 - firstRow) * _tileSize).toDouble(),
          ),
        ),
        tileBounds,
        tilePaint,
      );

      final ui.Picture tilePicture = recorder.endRecording();

      _tiles[tile] = tilePicture.toImageSync(_tileSize, _tileSize);
      tilePicture.dispose();
    }
  }

  /// Draws the part of [source] in [tile] into an image.
  ui.Image _makeTile(
    (int, int) tile,
    double pixelsPerCanvasUnit,
    ui.Picture source,
  ) {
    return _drawTiles(
      firstColumn: tile.$1,
      firstRow: tile.$2,
      columns: 1,
      rows: 1,
      pixelsPerCanvasUnit: pixelsPerCanvasUnit,
      source: source,
    );
  }

  /// Draws the part of [source] in the [columns] by [rows] tiles from
  /// [firstColumn] and [firstRow] into one image.
  ui.Image _drawTiles({
    required int firstColumn,
    required int firstRow,
    required int columns,
    required int rows,
    required double pixelsPerCanvasUnit,
    required ui.Picture source,
  }) {
    final ui.Picture tilesPicture = _tilesPicture(
      firstColumn: firstColumn,
      firstRow: firstRow,
      columns: columns,
      rows: rows,
      pixelsPerCanvasUnit: pixelsPerCanvasUnit,
      source: source,
    );
    final ui.Image image = tilesPicture.toImageSync(
      columns * _tileSize,
      rows * _tileSize,
    );

    tilesPicture.dispose();

    return image;
  }

  /// The commands that draw [source] into the image of [_drawTiles], over
  /// [under], an image of the same tiles.
  ui.Picture _tilesPicture({
    required int firstColumn,
    required int firstRow,
    required int columns,
    required int rows,
    required double pixelsPerCanvasUnit,
    required ui.Picture source,
    ui.Image? under,
  }) {
    final double tileCanvasSize = _tileSize / pixelsPerCanvasUnit;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas tileCanvas = Canvas(recorder);

    if (under != null) {
      tileCanvas.drawImage(under, Offset.zero, _tilePaint());
    }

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
    tileCanvas.drawPicture(source);

    return recorder.endRecording();
  }

  void _disposeTiles() {
    for (final ui.Image image in _tiles.values) {
      image.dispose();
    }

    _tiles.clear();
    _changedTiles.clear();
    _hasTakenTiles = false;
  }

  /// Takes the tiles of [old], the painter this one replaces, that draw the
  /// same, when it is known what changed. Even when all of them change, as
  /// under the loupe, making them needs only what reaches them.
  void _takeTilesOf(THElementsPainter old) {
    final MPCanvasRecordingChange? change = recording.change;

    if (!rasterizeRecording ||
        _hasTakenTiles ||
        (old._tiles.isEmpty && !old._hasTakenTiles) ||
        (change == null) ||
        !identical(change.previousKey, old.recording.key) ||
        (old._tilesMagnification != _magnification)) {
      return;
    }

    _tilesScale = old._tilesScale;
    _tilesPixelRatio = old._tilesPixelRatio;
    _tilesMagnification = old._tilesMagnification;

    final double pixelsPerCanvasUnit = _tilePixelsPerCanvasUnit;
    final List<_MPTileRange> changedRanges = change.areas
        .map((Rect area) => _tileRange(area, pixelsPerCanvasUnit))
        .toList();

    _changedTiles.addAll(old._changedTiles.difference(old._tiles.keys.toSet()));

    for (final (int, int) tile in old._tiles.keys.toList()) {
      if (changedRanges.any((_MPTileRange range) => range.contains(tile))) {
        _changedTiles.add(tile);
      } else {
        _tiles[tile] = old._tiles.remove(tile)!;
      }
    }

    _hasTakenTiles = true;
  }

  /// Whether [recording] has [area], at the scale of the tiles.
  bool _isRecorded(Rect area) => recording.covers(
    area: area,
    canvasScale: _tilesScale,
    pixelRatio: _tilesPixelRatio,
  );

  /// Records again unless [recording] has [neededArea]: the area around
  /// [visibleArea], in whole tiles, so that each tile the screen touches can
  /// be made.
  void _ensureRecording({
    required Rect neededArea,
    required Rect visibleArea,
    required Size size,
  }) {
    if (_isRecorded(neededArea)) {
      return;
    }

    final double horizontalMargin =
        visibleArea.width * mpCanvasRecordingMarginFactor;
    final double verticalMargin =
        visibleArea.height * mpCanvasRecordingMarginFactor;
    Rect area = Rect.fromLTRB(
      visibleArea.left - horizontalMargin,
      visibleArea.top - verticalMargin,
      visibleArea.right + horizontalMargin,
      visibleArea.bottom + verticalMargin,
    ).expandToInclude(neededArea);

    if (rasterizeRecording) {
      /// The canvas' tiles, also in the loupe, so that a recording made by
      /// either one is enough for both.
      final double pixelsPerCanvasUnit = _tilesScale * _tilesPixelRatio;
      final _MPTileRange tiles = _tileRange(area, pixelsPerCanvasUnit);

      area = _tileRect((tiles.firstColumn, tiles.lastRow), pixelsPerCanvasUnit)
          .expandToInclude(
            _tileRect((tiles.lastColumn, tiles.firstRow), pixelsPerCanvasUnit),
          );
    }

    recording.record(
      area: area,
      canvasScale: _tilesScale,
      pixelRatio: _tilesPixelRatio,
      size: size,
    );
  }

  @override
  bool shouldRepaint(covariant THElementsPainter oldDelegate) {
    if (identical(this, oldDelegate)) return false;

    /// The old painter is being replaced: its recording is no longer drawn,
    /// unless this one draws the same.
    if (reuseRecording) {
      recording.addUser(this);
      _takeTilesOf(oldDelegate);
    }

    /// It is still drawn when it stands in for this one, or when both have the
    /// same one standing in for them.
    if (identical(oldDelegate._standIn, _standIn)) {
      oldDelegate._standIn = null;
    }
    if (!identical(oldDelegate, _standIn)) {
      oldDelegate.releaseRecording();
    }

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

  int get columns => lastColumn - firstColumn + 1;

  int get rows => lastRow - firstRow + 1;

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
