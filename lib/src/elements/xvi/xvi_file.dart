// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:ui';

import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/mixins/mp_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/mixins/mp_thfile_reference_mixin.dart';
import 'package:mapiah/src/elements/parts/th_length_unit_part.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/parts/types/th_length_unit_type.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/elements/xvi/xvi_grid.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/elements/xvi/xvi_sketchline.dart';
import 'package:mapiah/src/elements/xvi/xvi_station.dart';

class XVIFile with MPTH2FileReferenceMixin, MPBoundingBoxMixin {
  String filename;
  double gridSizeLength;
  THLengthUnitPart gridSizeUnit;
  List<XVIStation> stations;
  List<XVIShot> shots;
  List<XVISketchLine> sketchLines;
  XVIGrid grid;

  /// Runtime-only flag driven by the parent THXTherionImageInsertConfig.
  /// When false, the grid is excluded from bounding box calculations.
  /// Not serialized — restored by syncing with the image config on load.
  bool isGridVisible = true;

  /// Runtime-only cache of the canvas geometry for the last image position
  /// and transform it was asked for. Not serialized.
  XVICanvasGeometry? _canvasGeometry;

  static const _listEquality = ListEquality();

  XVIFile({
    this.filename = '',
    this.gridSizeLength = 0.0,
    THLengthUnitPart? gridSizeUnit,
    this.stations = const [],
    this.shots = const [],
    this.sketchLines = const [],
    XVIGrid? grid,
  }) : gridSizeUnit =
           gridSizeUnit ?? THLengthUnitPart(unit: THLengthUnitType.meter),
       grid = grid ?? XVIGrid();

  /// Returns a map representation of this XVIFile instance
  Map<String, dynamic> toMap() {
    return {
      'filename': filename,
      'gridSizeLength': gridSizeLength,
      'gridSizeUnit': gridSizeUnit.toMap(),
      'stations': stations.map((station) => station.toMap()).toList(),
      'shots': shots.map((shot) => shot.toMap()).toList(),
      'sketchLines': sketchLines
          .map((sketchLine) => sketchLine.toMap())
          .toList(),
      'grid': grid.toMap(),
    };
  }

  /// Creates an XVIFile instance from a map
  static XVIFile fromMap(Map<String, dynamic> map) {
    return XVIFile(
      filename: map['filename'] ?? '',
      gridSizeLength: map['gridSizeLength']?.toDouble() ?? 0.0,
      gridSizeUnit: map['gridSizeUnit'] != null
          ? THLengthUnitPart.fromMap(map['gridSizeUnit'])
          : null,
      stations: map['stations'] != null
          ? (map['stations'] as List<dynamic>)
                .map((station) => XVIStation.fromMap(station))
                .toList()
          : const [],
      shots: map['shots'] != null
          ? (map['shots'] as List<dynamic>)
                .map((shot) => XVIShot.fromMap(shot))
                .toList()
          : const [],
      sketchLines: map['sketchLines'] != null
          ? (map['sketchLines'] as List<dynamic>)
                .map((sketchLine) => XVISketchLine.fromMap(sketchLine))
                .toList()
          : const [],
      grid: map['grid'] != null ? XVIGrid.fromMap(map['grid']) : null,
    );
  }

  /// Creates an XVIFile instance from a JSON string
  static XVIFile fromJson(String source) => fromMap(jsonDecode(source));

  /// Returns a JSON string representation of this XVIFile instance
  String toJson() => jsonEncode(toMap());

  /// Creates a copy of this XVIFile with the given fields replaced with new values
  XVIFile copyWith({
    String? filename,
    double? gridSizeLength,
    THLengthUnitPart? gridSizeUnit,
    bool makeGridSizeUnitNull = false,
    List<XVIStation>? stations,
    List<XVIShot>? shots,
    List<XVISketchLine>? sketchLines,
    XVIGrid? grid,
    bool makeGridNull = false,
  }) {
    return XVIFile(
      filename: filename ?? this.filename,
      gridSizeLength: gridSizeLength ?? this.gridSizeLength,
      gridSizeUnit: makeGridSizeUnitNull
          ? null
          : (gridSizeUnit ?? this.gridSizeUnit),
      stations: stations ?? this.stations,
      shots: shots ?? this.shots,
      sketchLines: sketchLines ?? this.sketchLines,
      grid: makeGridNull ? null : (grid ?? this.grid),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is XVIFile &&
        filename == other.filename &&
        gridSizeLength == other.gridSizeLength &&
        gridSizeUnit == other.gridSizeUnit &&
        _listEquality.equals(stations, other.stations) &&
        _listEquality.equals(shots, other.shots) &&
        _listEquality.equals(sketchLines, other.sketchLines) &&
        grid == other.grid;
  }

  @override
  int get hashCode => Object.hash(
    filename,
    gridSizeLength,
    gridSizeUnit,
    _listEquality.hash(stations),
    _listEquality.hash(shots),
    _listEquality.hash(sketchLines),
    grid,
  );

  /// The canvas geometry of this file drawn from [imageGridOffset] through
  /// [transformPoint], which must be affine. It is built on the first call and
  /// reused while the offset and transform stay the same, as on pan and zoom.
  XVICanvasGeometry getCanvasGeometry({
    required Offset imageGridOffset,
    required Offset Function(Offset) transformPoint,
  }) {
    final XVICanvasGeometry? cachedGeometry = _canvasGeometry;

    if ((cachedGeometry != null) &&
        (cachedGeometry.key ==
            XVICanvasGeometry.keyFor(
              imageGridOffset: imageGridOffset,
              transformPoint: transformPoint,
            ))) {
      return cachedGeometry;
    }

    final XVICanvasGeometry geometry = XVICanvasGeometry.build(
      xviFile: this,
      imageGridOffset: imageGridOffset,
      transformPoint: transformPoint,
    );

    _canvasGeometry = geometry;

    return geometry;
  }

  Rect calculateBoundingBoxWithoutGrid(
    TH2FileEditController th2FileEditController,
  ) {
    final List<Offset> points = [];

    for (final XVIStation station in stations) {
      points.add(station.position.coordinates);
    }

    for (final XVIShot shot in shots) {
      points.add(shot.start.coordinates);
      points.add(shot.end.coordinates);

      for (final THPositionPart corner in shot.outline) {
        points.add(corner.coordinates);
      }
    }

    for (final XVISketchLine sketchLine in sketchLines) {
      for (final THPositionPart point in sketchLine.points) {
        points.add(point.coordinates);
      }
    }

    return MPNumericAux.boundingBoxFromOffsets(points);
  }

  @override
  Rect calculateBoundingBox(TH2FileEditController th2FileEditController) {
    final Rect contentRect = calculateBoundingBoxWithoutGrid(
      th2FileEditController,
    );

    if (!isGridVisible) {
      return MPNumericAux.orderedRectFromRect(contentRect);
    }

    final Rect gridRect = grid.calculateBoundingBox(th2FileEditController);

    return MPNumericAux.orderedRectFromRect(
      contentRect.expandToInclude(gridRect),
    );
  }
}
