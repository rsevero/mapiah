// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/xvi_segments_painter.dart';
import 'package:mapiah/src/painters/xvi_sketch_lines_painter.dart';
import 'package:material_ui/material_ui.dart';

class MPXVIImageWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;
  final MPRuntimeXVIImageInsertConfigMixin image;

  /// See `THElementsPainter.rasterizeRecording`.
  final bool rasterizeRecording;

  const MPXVIImageWidget({
    super.key,
    required this.th2FileEditController,
    required this.image,
    this.rasterizeRecording = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!image.isVisible) {
      return SizedBox.shrink();
    }

    return Observer(
      builder: (_) {
        th2FileEditController.redrawTriggerNonSelectedElements;
        th2FileEditController.redrawTriggerImages;

        final List<CustomPainter> painters = [];

        _drawXVIFile(image, painters);

        return CustomPaint(
          painter: THElementsPainter(
            painters: painters,
            th2FileEditController: th2FileEditController,
            reuseRecording: true,
            rasterizeRecording: rasterizeRecording,
          ),
          size: th2FileEditController.screenSize,
        );
      },
    );
  }

  void _drawXVIFile(
    MPRuntimeXVIImageInsertConfigMixin image,
    List<CustomPainter> painters,
  ) {
    final XVIFile? xviFile = image.getXVIFile(th2FileEditController);

    if (xviFile == null) {
      return;
    }

    // Understaing xTherion variables:
    // shx: The horizontal offset between the image’s position (px) and the grid origin (gx).
    // shy: The vertical offset between the image’s position (py) and the grid origin (gy).
    // These original xTherion variables are used to calculate imageGridOffset.
    final Offset imageGridOffset = Offset(image.xviRootedXX, image.xviRootedYY);
    final XVICanvasGeometry geometry = xviFile.getCanvasGeometry(
      imageGridOffset: imageGridOffset,
      transformPoint: image.transformWorldPointFromBaseWorldPoint,
    );
    final MPVisualController visualController =
        th2FileEditController.visualController;

    if (image.isGridVisible) {
      painters.add(
        XVISegmentsPainter(
          segments: geometry.gridSegments,
          linePaint: visualController.getXVIGridLinePaint(),
        ),
      );
    }

    painters.add(
      XVISegmentsPainter(
        segments: geometry.shotSegments,
        linePaint: visualController.getXVIShotLinePaint(),
      ),
    );

    final THPointPaint stationPaint = visualController
        .getXVIStationPointPaint();

    for (final Offset stationPosition in geometry.stationPositions) {
      painters.add(
        THPointPainter(
          position: stationPosition,
          pointPaint: stationPaint,
          th2FileEditController: th2FileEditController,
        ),
      );
    }

    final Map<String, THLinePaint> sketchLinePaints = {};
    final Map<String, THPointPaint> sketchPointPaints = {};

    painters.add(
      XVISketchLinesPainter(
        runs: geometry.sketchLineRuns,
        linePaintForColor: (String color) => sketchLinePaints.putIfAbsent(
          color,
          () => visualController.getXVISketchLinePaint(color),
        ),
        pointPaintForColor: (String color) => sketchPointPaints.putIfAbsent(
          color,
          () => visualController.getXVISketchPointPaint(color),
        ),
      ),
    );
  }
}
