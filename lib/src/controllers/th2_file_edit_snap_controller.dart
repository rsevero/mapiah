// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/main.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_snap_grid_cell.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_grid.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/elements/xvi/xvi_sketchline.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

part 'th2_file_edit_snap_controller.g.dart';

class TH2FileEditSnapController = TH2FileEditSnapControllerBase
    with _$TH2FileEditSnapController;

abstract class TH2FileEditSnapControllerBase with Store {
  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  TH2FileEditSnapControllerBase(this._th2FileEditController)
    : _th2File = _th2FileEditController.th2File;

  @readonly
  List<THPositionPart> _snapPointTargets = [];

  @readonly
  List<({Offset start, Offset end})> _snapLineTargets = [];

  @readonly
  MPSnapPointTarget _snapPointTargetType = MPSnapPointTarget.none;

  @readonly
  MPSnapLinePointTarget _snapLinePointTargetType = MPSnapLinePointTarget.none;

  @readonly
  Set<String> _pointTargetPLATypes = {};

  @readonly
  Set<String> _linePointTargetPLATypes = {};

  @readonly
  Set<MPSnapXVIFileTarget> _snapXVIFileTargets = {};

  bool _snapPointToInactiveScraps = false;

  bool _snapLinePointToInactiveScraps = false;

  bool get snapPointToInactiveScraps => _snapPointToInactiveScraps;

  bool get snapLinePointToInactiveScraps => _snapLinePointToInactiveScraps;

  @readonly
  Map<MPSnapGridCell, List<THPositionPart>> _snapPointTargetsGrid = {};

  @readonly
  Map<MPSnapGridCell, List<({Offset start, Offset end})>> _snapLineTargetsGrid =
      {};

  /// How many times the snap targets grids were built.
  @visibleForTesting
  int snapTargetsGridBuildCount = 0;

  /// Whether the snap targets grids must be built again before they are
  /// read: see [markSnapTargetsGridDirty].
  bool _isSnapTargetsGridDirty = true;

  /// Whether snapping is on in Mapiah, for the files' snap targets to be used.
  bool get isSnapEnabled {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    settingsController.getTrigger(MPSettingID.TH2Edit_EnableSnap);

    return settingsController.isSnapEnabled;
  }

  bool get isSomeSnapTargetActive => isSnapEnabled && _hasSomeSnapTarget;

  bool get _hasSomeSnapTarget =>
      (_snapPointTargetType != MPSnapPointTarget.none) ||
      (_snapLinePointTargetType != MPSnapLinePointTarget.none) ||
      _snapXVIFileTargets.isNotEmpty;

  @action
  void setSnapPointTargetType(MPSnapPointTarget target) {
    if (target == _snapPointTargetType) {
      return;
    }

    _snapPointTargetType = target;
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void setSnapLinePointTargetType(MPSnapLinePointTarget target) {
    if (target == _snapLinePointTargetType) {
      return;
    }

    _snapLinePointTargetType = target;
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void setSnapTargets({
    MPSnapPointTarget pointTarget = MPSnapPointTarget.none,
    Iterable<String> pointPLATypes = const [],
    MPSnapLinePointTarget linePointTarget = MPSnapLinePointTarget.none,
    Iterable<String> linePointPLATypes = const [],
    Iterable<MPSnapXVIFileTarget> xviTargets = const [],
  }) {
    _snapPointTargetType = pointTarget;
    _pointTargetPLATypes = pointPLATypes.toSet();
    _snapLinePointTargetType = linePointTarget;
    _linePointTargetPLATypes = linePointPLATypes.toSet();
    _snapXVIFileTargets = xviTargets.toSet();

    updateSnapTargets();

    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void setPointTargetPLATypes(Iterable<String> types) {
    _pointTargetPLATypes = types.toSet();
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void setLinePointTargetPLATypes(Iterable<String> types) {
    _linePointTargetPLATypes = types.toSet();
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void clearSnapTargets() {
    _snapPointTargetType = MPSnapPointTarget.none;
    _snapLinePointTargetType = MPSnapLinePointTarget.none;
    _pointTargetPLATypes = {};
    _linePointTargetPLATypes = {};
    _snapXVIFileTargets = {};
    _snapPointToInactiveScraps = false;
    _snapLinePointToInactiveScraps = false;
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void addPointTargetPLAType(String type) {
    _pointTargetPLATypes.add(type);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void removePointTargetPLAType(String type) {
    _pointTargetPLATypes.remove(type);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void addLinePointTargetPLAType(String type) {
    _linePointTargetPLATypes.add(type);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  @action
  void removeLinePointTargetPLAType(String type) {
    _linePointTargetPLATypes.remove(type);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void updateSnapTargets() {
    _snapPointTargets.clear();
    _snapLineTargets.clear();

    if ((_snapLinePointTargetType == MPSnapLinePointTarget.none) &&
        (_snapPointTargetType == MPSnapPointTarget.none) &&
        _snapXVIFileTargets.isEmpty) {
      return;
    }

    for (final THScrap scrap in _th2File.getScraps()) {
      final bool isActiveScrap =
          scrap.mpID == _th2FileEditController.activeScrapID;
      final bool isInactiveScrapEnabled =
          _snapPointToInactiveScraps || _snapLinePointToInactiveScraps;
      final bool isVisibleScrap = _th2FileEditController.hideElementController
          .isScrapVisible(scrap.mpID);

      if (!isActiveScrap && (!isInactiveScrapEnabled || !isVisibleScrap)) {
        continue;
      }

      for (final int elementMPID in scrap.childrenMPIDs) {
        final THElement element = _th2File.elementByMPID(elementMPID);

        if (element is THPoint) {
          if (!isActiveScrap && !_snapPointToInactiveScraps) {
            continue;
          }

          if ((_snapPointTargetType == MPSnapPointTarget.none) ||
              (_snapPointTargetType == MPSnapPointTarget.pointByType &&
                  !_pointTargetPLATypes.contains(element.plaType))) {
            continue;
          }

          _snapPointTargets.add(element.position);
        } else if (element is THLine) {
          if (!isActiveScrap && !_snapLinePointToInactiveScraps) {
            continue;
          }

          if ((_snapLinePointTargetType == MPSnapLinePointTarget.none) ||
              (_snapLinePointTargetType ==
                      MPSnapLinePointTarget.linePointByType &&
                  !_linePointTargetPLATypes.contains(element.plaType))) {
            continue;
          }

          final List<THLineSegment> lineSegments = element.getLineSegments(
            _th2File,
          );

          for (final THLineSegment lineSegment in lineSegments) {
            _snapPointTargets.add(lineSegment.endPoint);
          }
        }
      }
    }

    if (_snapXVIFileTargets.isNotEmpty) {
      final Iterable<MPRuntimeXVIImageInsertConfigMixin> xviImages = _th2File
          .getImages()
          .map((MPRuntimeImageInsertConfigMixin image) => image.asXVIImage)
          .nonNulls;

      for (final MPRuntimeXVIImageInsertConfigMixin imageInsertConfig
          in xviImages) {
        final XVIFile? xviFile = imageInsertConfig.getXVIFile(
          _th2FileEditController,
        );

        if (xviFile == null) {
          continue;
        }

        final double xx = imageInsertConfig.xviRootedXX;
        final double yy = imageInsertConfig.xviRootedYY;
        final Offset imageBaseOffset = Offset(xx, yy);
        // Understanding xTherion variables:
        // shx: The horizontal offset between the image’s position (px) and the grid origin (gx).
        // shy: The vertical offset between the image’s position (py) and the grid origin (gy).
        // These original xTherion variables are used to calculate imageGridOffset.
        final Offset imageOffset =
            imageBaseOffset -
            Offset(xviFile.grid.gx.value, xviFile.grid.gy.value);

        if (_snapXVIFileTargets.contains(MPSnapXVIFileTarget.gridLine)) {
          final XVIGrid grid = xviFile.grid;
          final List<({Offset end, Offset start})> lines = grid
              .calculateGridLines(origin: imageBaseOffset);
          for (final ({Offset end, Offset start}) line in lines) {
            _snapLineTargets.add((start: line.start, end: line.end));
          }
        }

        if (_snapXVIFileTargets.contains(
          MPSnapXVIFileTarget.gridLineIntersection,
        )) {
          final XVIGrid xviGrid = xviFile.grid;
          final List<Offset> intersections = xviGrid
              .calculateGridLineIntersections();

          for (final Offset intersection in intersections) {
            _snapPointTargets.add(
              THPositionPart(coordinates: intersection + imageOffset),
            );
          }
        }

        if (_snapXVIFileTargets.contains(MPSnapXVIFileTarget.shot)) {
          for (final XVIShot xviShot in xviFile.shots) {
            _snapPointTargets.add(
              xviShot.start.copyWith(
                coordinates: xviShot.start.coordinates + imageOffset,
              ),
            );
            _snapPointTargets.add(
              xviShot.end.copyWith(
                coordinates: xviShot.end.coordinates + imageOffset,
              ),
            );
          }
        }

        if (_snapXVIFileTargets.contains(MPSnapXVIFileTarget.sketchLine)) {
          for (final XVISketchLine xviSketchLine in xviFile.sketchLines) {
            final List<THPositionPart> xviSketchLinePoints =
                xviSketchLine.points;

            _snapPointTargets.add(
              xviSketchLine.start.copyWith(
                coordinates: xviSketchLine.start.coordinates + imageOffset,
              ),
            );

            for (final sketchLinePoint in xviSketchLinePoints) {
              _snapPointTargets.add(
                sketchLinePoint.copyWith(
                  coordinates: sketchLinePoint.coordinates + imageOffset,
                ),
              );
            }
          }
        }

        if (_snapXVIFileTargets.contains(MPSnapXVIFileTarget.station)) {
          final List<XVIStation> xviStations = xviFile.stations;

          for (final XVIStation xviStation in xviStations) {
            _snapPointTargets.add(
              xviStation.position.copyWith(
                coordinates: xviStation.position.coordinates + imageOffset,
              ),
            );
          }
        }
      }
    }

    markSnapTargetsGridDirty();
  }

  MPSnapGridCell getSnapGridCellPosition(Offset canvasPosition) {
    final double snapGridSize = _th2FileEditController.currentSnapGridCellSize;

    return MPSnapGridCell(
      (canvasPosition.dx / snapGridSize).floor(),
      (canvasPosition.dy / snapGridSize).floor(),
    );
  }

  /// Marks the snap targets grids to be built again, at the next snap
  /// target lookup. Their cells depend on the zoom, but building them at
  /// each zoom step of a big file makes a zoom slow, and they are only read
  /// when a snap target is looked up.
  void markSnapTargetsGridDirty() {
    _isSnapTargetsGridDirty = true;
  }

  void _buildSnapTargetsGridIfDirty() {
    if (!_isSnapTargetsGridDirty) {
      return;
    }

    _isSnapTargetsGridDirty = false;
    snapTargetsGridBuildCount++;
    _snapPointTargetsGrid.clear();
    _snapLineTargetsGrid.clear();

    for (final THPositionPart snapPointTarget in _snapPointTargets) {
      final MPSnapGridCell cell = getSnapGridCellPosition(
        snapPointTarget.coordinates,
      );

      _snapPointTargetsGrid.putIfAbsent(cell, () => []);
      _snapPointTargetsGrid[cell]!.add(snapPointTarget);
    }

    final double cellSize = _th2FileEditController.currentSnapGridCellSize;

    for (final ({Offset start, Offset end}) snapLineTarget
        in _snapLineTargets) {
      final Iterable<MPSnapGridCell> cells = _cellsCrossedBySegment(
        snapLineTarget.start,
        snapLineTarget.end,
        cellSize,
      );

      for (final MPSnapGridCell cell in cells) {
        _snapLineTargetsGrid.putIfAbsent(cell, () => []);
        _snapLineTargetsGrid[cell]!.add(snapLineTarget);
      }
    }
  }

  Iterable<MPSnapGridCell> _cellsCrossedBySegment(
    Offset a,
    Offset b,
    double cellSize,
  ) sync* {
    // Handle degenerate zero-length segment
    if ((a.dx == b.dx) && (a.dy == b.dy)) {
      yield getSnapGridCellPosition(a);
      return;
    }

    int cellX = (a.dx / cellSize).floor();
    int cellY = (a.dy / cellSize).floor();
    final int endX = (b.dx / cellSize).floor();
    final int endY = (b.dy / cellSize).floor();

    yield MPSnapGridCell(cellX, cellY);

    if (cellX == endX && cellY == endY) {
      return;
    }

    final double dx = b.dx - a.dx;
    final double dy = b.dy - a.dy;

    final int stepX = dx > 0 ? 1 : (dx < 0 ? -1 : 0);
    final int stepY = dy > 0 ? 1 : (dy < 0 ? -1 : 0);

    double tMaxX;
    double tMaxY;
    double tDeltaX;
    double tDeltaY;

    if (stepX != 0) {
      final double nextBoundaryX = (stepX > 0)
          ? (cellX + 1) * cellSize
          : cellX * cellSize;
      tMaxX = (nextBoundaryX - a.dx) / dx;
      tDeltaX = cellSize.abs() / dx.abs();
    } else {
      tMaxX = double.infinity;
      tDeltaX = double.infinity;
    }

    if (stepY != 0) {
      final double nextBoundaryY = (stepY > 0)
          ? (cellY + 1) * cellSize
          : cellY * cellSize;
      tMaxY = (nextBoundaryY - a.dy) / dy;
      tDeltaY = cellSize.abs() / dy.abs();
    } else {
      tMaxY = double.infinity;
      tDeltaY = double.infinity;
    }

    // Traverse through the grid until we reach the end cell
    while (cellX != endX || cellY != endY) {
      if (tMaxX < tMaxY) {
        cellX += stepX;
        tMaxX += tDeltaX;
      } else {
        cellY += stepY;
        tMaxY += tDeltaY;
      }
      yield MPSnapGridCell(cellX, cellY);
    }
  }

  Offset getScreenSnapedOffsetFromScreenOffset(Offset screenPosition) {
    final THPositionPart? snapTarget = getCanvasSnapedPositionFromScreenOffset(
      screenPosition,
    );

    return (snapTarget == null)
        ? screenPosition
        : _th2FileEditController.offsetCanvasToScreen(snapTarget.coordinates);
  }

  Offset getCanvasSnapedOffsetFromScreenOffset(Offset screenPosition) {
    final Offset canvasPosition = _th2FileEditController.offsetScreenToCanvas(
      screenPosition,
    );
    final THPositionPart? snapTarget = getCanvasSnapedPositionFromCanvasOffset(
      canvasPosition,
    );

    return (snapTarget == null) ? canvasPosition : snapTarget.coordinates;
  }

  Offset getCanvasSnapedOffsetFromCanvasOffset(Offset canvasPosition) {
    final THPositionPart? snapTarget = getCanvasSnapedPositionFromCanvasOffset(
      canvasPosition,
    );

    return (snapTarget == null) ? canvasPosition : snapTarget.coordinates;
  }

  THPositionPart? getCanvasSnapedPositionFromScreenOffset(
    Offset screenPosition,
  ) {
    final Offset canvasPosition = _th2FileEditController.offsetScreenToCanvas(
      screenPosition,
    );

    return getCanvasSnapedPositionFromCanvasOffset(canvasPosition);
  }

  THPositionPart? getCanvasSnapedPositionFromCanvasOffset(
    Offset canvasPosition,
  ) {
    if (!isSnapEnabled ||
        (_snapPointTargets.isEmpty && _snapLineTargets.isEmpty)) {
      return null;
    }

    _buildSnapTargetsGridIfDirty();

    double closestDistanceSquared = double.infinity;
    THPositionPart? closestSnapTarget;
    final double currentSnapOnCanvasDistanceSquaredLimit =
        _th2FileEditController.currentSnapOnCanvasDistanceSquaredLimit;
    final MPSnapGridCell centerCell = getSnapGridCellPosition(canvasPosition);
    final int centerCellX = centerCell.x;
    final int centerCellY = centerCell.y;

    for (int dx = -1; dx <= 1; dx++) {
      for (int dy = -1; dy <= 1; dy++) {
        final MPSnapGridCell cellToCheck = MPSnapGridCell(
          centerCellX + dx,
          centerCellY + dy,
        );
        // Check point targets in this cell (if any)
        final List<THPositionPart> cellPointTargets =
            _snapPointTargetsGrid[cellToCheck] ?? const [];

        for (final THPositionPart target in cellPointTargets) {
          final double distanceSquared =
              (target.coordinates - canvasPosition).distanceSquared;

          if ((distanceSquared < currentSnapOnCanvasDistanceSquaredLimit) &&
              (distanceSquared < closestDistanceSquared)) {
            closestDistanceSquared = distanceSquared;
            closestSnapTarget = target;
          }
        }

        // Check line targets in this cell (if any)
        final List<({Offset start, Offset end})> cellLineTargets =
            _snapLineTargetsGrid[cellToCheck] ?? const [];

        for (final ({Offset start, Offset end}) line in cellLineTargets) {
          final Offset projected = _closestPointOnSegment(
            canvasPosition,
            line.start,
            line.end,
          );

          final double distanceSquared =
              (projected - canvasPosition).distanceSquared;

          if ((distanceSquared < currentSnapOnCanvasDistanceSquaredLimit) &&
              (distanceSquared < closestDistanceSquared)) {
            closestDistanceSquared = distanceSquared;
            closestSnapTarget = THPositionPart(coordinates: projected);
          }
        }
      }
    }

    return closestSnapTarget;
  }

  Offset _closestPointOnSegment(Offset p, Offset a, Offset b) {
    final double abx = b.dx - a.dx;
    final double aby = b.dy - a.dy;
    final double len2 = abx * abx + aby * aby;
    if (len2 == 0.0) {
      return a; // Degenerate segment, treat as a point
    }
    final double apx = p.dx - a.dx;
    final double apy = p.dy - a.dy;
    final double t = (apx * abx + apy * aby) / len2;
    final double clampedT = t.clamp(0.0, 1.0);
    return Offset(a.dx + clampedT * abx, a.dy + clampedT * aby);
  }

  THElement? getNearerSelectedElement(Offset canvasCoordinates) {
    final Iterable<MPSelectedElement> mpSelectedElements =
        _th2FileEditController
            .selectionController
            .mpSelectedElementsLogical
            .values;

    THElement? nearerElement;
    double nearerDistanceSquared = double.infinity;

    for (final MPSelectedElement mpSelectedElement in mpSelectedElements) {
      switch (mpSelectedElement) {
        case MPSelectedPoint _:
          final double pointDistanceSquared =
              (mpSelectedElement.originalElementClone.position.coordinates -
                      canvasCoordinates)
                  .distanceSquared;

          if (pointDistanceSquared < nearerDistanceSquared) {
            nearerDistanceSquared = pointDistanceSquared;
            nearerElement = mpSelectedElement.originalElementClone;
          }
        case MPSelectedLine _:
          final ({THLineSegment? lineSegment, double distanceSquared})
          nearerLineSegment = getNearerLineSegmentFromLine(
            canvasCoordinates,
            mpSelectedElement.originalLineClone,
          );

          if ((nearerLineSegment.lineSegment != null) &&
              (nearerLineSegment.distanceSquared < nearerDistanceSquared)) {
            nearerDistanceSquared = nearerLineSegment.distanceSquared;
            nearerElement = nearerLineSegment.lineSegment;
          }
        case MPSelectedArea _:
          final ({THLineSegment? lineSegment, double distanceSquared})
          nearerLineSegment = getNearerLineSegmentFromArea(
            canvasCoordinates,
            mpSelectedElement.originalAreaClone,
          );

          if ((nearerLineSegment.lineSegment != null) &&
              (nearerLineSegment.distanceSquared < nearerDistanceSquared)) {
            nearerDistanceSquared = nearerLineSegment.distanceSquared;
            nearerElement = nearerLineSegment.lineSegment;
          }
        default:
          throw Exception(
            'TH2FileEditSelectionController.getNearerSelectedElement() found unknown selected element type',
          );
      }
    }

    return nearerElement;
  }

  THElement? getNearerSelectedLineSegment(Offset canvasCoordinates) {
    final Iterable<MPSelectedEndControlPoint> mpSelectedEndControlPoints =
        _th2FileEditController
            .selectionController
            .selectedEndControlPoints
            .values;

    THLineSegment? nearerLineSegment;
    double nearerDistanceSquared = double.infinity;

    for (final MPSelectedEndControlPoint mpSelectedEndControlPoint
        in mpSelectedEndControlPoints) {
      final MPEndControlPointType endControlPointType =
          mpSelectedEndControlPoint.type;

      if ((endControlPointType == MPEndControlPointType.endPointBezierCurve) ||
          (endControlPointType == MPEndControlPointType.endPointStraight)) {
        final double pointDistanceSquared =
            (mpSelectedEndControlPoint
                        .originalElementClone
                        .endPoint
                        .coordinates -
                    canvasCoordinates)
                .distanceSquared;

        if (pointDistanceSquared < nearerDistanceSquared) {
          nearerDistanceSquared = pointDistanceSquared;
          nearerLineSegment = mpSelectedEndControlPoint.originalElementClone;
        }
        continue;
      }
    }

    return nearerLineSegment;
  }

  ({THLineSegment? lineSegment, double distanceSquared})
  getNearerLineSegmentFromLine(Offset canvasCoordinates, THLine line) {
    final List<THLineSegment> lineSegments = line.getLineSegments(_th2File);

    if (lineSegments.isEmpty) {
      return (lineSegment: null, distanceSquared: double.infinity);
    }

    THLineSegment nearerElement = lineSegments.first;
    double nearerDistanceSquared =
        (nearerElement.endPoint.coordinates - canvasCoordinates)
            .distanceSquared;

    for (final THLineSegment lineSegment in lineSegments.skip(1)) {
      final double endPointDistanceSquared =
          (lineSegment.endPoint.coordinates - canvasCoordinates)
              .distanceSquared;

      if (endPointDistanceSquared < nearerDistanceSquared) {
        nearerDistanceSquared = endPointDistanceSquared;
        nearerElement = lineSegment;
      }
    }

    return (lineSegment: nearerElement, distanceSquared: nearerDistanceSquared);
  }

  ({THLineSegment? lineSegment, double distanceSquared})
  getNearerLineSegmentFromArea(Offset canvasCoordinates, THArea area) {
    final List<int> areaLineSegments = area.getLineMPIDs(_th2File);

    if (areaLineSegments.isEmpty) {
      return (lineSegment: null, distanceSquared: double.infinity);
    }

    THLineSegment? nearerLineSegmentFinal;
    double nearerDistanceSquaredFinal = double.infinity;
    final Iterable<int> areaLineMPIDs = area.getLineMPIDs(_th2File);

    for (final int lineMPID in areaLineMPIDs) {
      final THLine line = _th2File.lineByMPID(lineMPID);
      final ({double distanceSquared, THLineSegment? lineSegment})
      nearerPerLine = getNearerLineSegmentFromLine(canvasCoordinates, line);

      if (nearerPerLine.distanceSquared < nearerDistanceSquaredFinal) {
        nearerDistanceSquaredFinal = nearerPerLine.distanceSquared;
        nearerLineSegmentFinal = nearerPerLine.lineSegment;
      }
    }

    return (
      lineSegment: nearerLineSegmentFinal,
      distanceSquared: nearerDistanceSquaredFinal,
    );
  }

  void clearSnapXVITargets() {
    _snapXVIFileTargets = {};
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void addSnapXVITarget(MPSnapXVIFileTarget target) {
    if (_snapXVIFileTargets.contains(target)) {
      return;
    }

    _snapXVIFileTargets.add(target);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void removeSnapXVITarget(MPSnapXVIFileTarget target) {
    if (!_snapXVIFileTargets.contains(target)) {
      return;
    }

    _snapXVIFileTargets.remove(target);
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void setSnapXVITargets(Iterable<MPSnapXVIFileTarget> targets) {
    _snapXVIFileTargets = targets.toSet();
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void setSnapPointToInactiveScraps(bool enabled) {
    _snapPointToInactiveScraps = enabled;
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }

  void setSnapLinePointToInactiveScraps(bool enabled) {
    _snapLinePointToInactiveScraps = enabled;
    updateSnapTargets();
    _th2FileEditController.triggerSnapTargetsWindowRedraw();
  }
}

enum MPSnapLinePointTarget { none, linePoint, linePointByType }

enum MPSnapPointTarget { none, point, pointByType }

enum MPSnapXVIFileTarget {
  gridLine,
  gridLineIntersection,
  shot,
  sketchLine,
  station,
}
