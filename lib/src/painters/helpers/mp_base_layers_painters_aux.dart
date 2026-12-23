// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter_svg/flutter_svg.dart' as svg;
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_overlay.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_scrap_paint.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/xvi/xvi_canvas_geometry.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/painters/mp_raster_image_painter.dart';
import 'package:mapiah/src/painters/mp_svg_image_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/th_scrap_background_painter.dart';
import 'package:mapiah/src/painters/xvi_outlines_fill_painter.dart';
import 'package:mapiah/src/painters/xvi_segments_painter.dart';
import 'package:mapiah/src/painters/xvi_sketch_lines_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_overlay_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the painters of the layers under the selected elements, in canvas
/// coordinates, bottom first: the images, the inactive scraps, the IDE
/// bridge halos (with `--ide_bridge`) and the active scrap's non-selected
/// elements. `MPBaseLayersWidget` draws them all with one
/// `THElementsPainter`, so a pan draws a single image of all of them.
class MPBaseLayersPaintersAux with MPLinePaintingMixin {
  final TH2FileEditController th2FileEditController;
  final TH2FileEditSelectionController selectionController;
  final MPVisualController visualController;
  final TH2File th2File;

  MPBaseLayersPaintersAux({required this.th2FileEditController})
    : selectionController = th2FileEditController.selectionController,
      visualController = th2FileEditController.visualController,
      th2File = th2FileEditController.th2File;

  /// Every layer's painters, bottom first. [onImageLoading] is called with
  /// each raster or SVG image that isn't loaded yet, which this starts
  /// loading, and the future of its loading: the caller draws again when
  /// it ends.
  List<CustomPainter> painters({
    required MPIDEBridgeController? ideBridgeController,
    required void Function(MPRuntimeImageInsertConfigMixin image, Future<void>)
    onImageLoading,
  }) {
    final List<CustomPainter> painters = <CustomPainter>[];

    addImagesPainters(painters: painters, onImageLoading: onImageLoading);
    addInactiveScrapsPainters(parent: th2File, painters: painters);

    if (ideBridgeController != null) {
      addIDEBridgeHalosPainter(
        ideBridgeController: ideBridgeController,
        painters: painters,
      );
    }

    final int activeScrapID = th2FileEditController.activeScrapID;

    if (activeScrapID > 0) {
      addActiveScrapPainters(
        parent: th2File.scrapByMPID(activeScrapID),
        painters: painters,
        showDirectionTicks: mpLocator.mpSettingsController.getBoolWithDefault(
          MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
        ),
      );
    }

    return painters;
  }

  /// The visible images, in the file's order, as an image operation shows
  /// them while it runs. A raster or SVG image not loaded yet is left out
  /// and passed to [onImageLoading] with the future of its loading.
  void addImagesPainters({
    required List<CustomPainter> painters,
    required void Function(MPRuntimeImageInsertConfigMixin image, Future<void>)
    onImageLoading,
  }) {
    if (!th2FileEditController.showImages) {
      return;
    }

    for (final MPRuntimeImageInsertConfigMixin image in th2File.getImages()) {
      final MPRuntimeImageInsertConfigMixin renderedImage =
          th2FileEditController.stateController
              .getImageOperationRenderedImageForImage(image.mpID) ??
          image;

      if (!renderedImage.isVisible) {
        continue;
      }

      final MPRuntimeXVIImageInsertConfigMixin? xviImage =
          renderedImage.asXVIImage;
      final MPRuntimeRasterImageInsertConfigMixin? rasterImage =
          renderedImage.asRasterImage;
      final MPRuntimeSVGImageInsertConfigMixin? svgImage =
          renderedImage.asSVGImage;

      if (xviImage != null) {
        addXVIPainters(image: xviImage, painters: painters);
      } else if (rasterImage != null) {
        final ui.Image? uiImage = rasterImage.decodedRasterImage;

        if (uiImage == null) {
          final Future<ui.Image>? loading = rasterImage.getRasterImageFrameInfo(
            th2FileEditController,
          );

          if (loading != null) {
            onImageLoading(image, loading);
          }

          continue;
        }

        painters.add(
          MPRasterImagePainter(
            uiImage: uiImage,
            image: rasterImage,
            th2FileEditController: th2FileEditController,
          ),
        );
      } else if (svgImage != null) {
        final svg.PictureInfo? pictureInfo = svgImage.decodedSVGPictureInfo;

        if (pictureInfo == null) {
          final Future<svg.PictureInfo>? loading = svgImage.getSVGPictureInfo(
            th2FileEditController,
          );

          if (loading != null) {
            onImageLoading(image, loading);
          }

          continue;
        }

        painters.add(
          MPSVGImagePainter(
            pictureInfo: pictureInfo,
            image: svgImage as MPSVGImageInsertConfig,
          ),
        );
      }
    }
  }

  /// Adds to [painters] the painters that draw [image].
  void addXVIPainters({
    required MPRuntimeXVIImageInsertConfigMixin image,
    required List<CustomPainter> painters,
  }) {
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

    // As in xtherion, the passage outlines are filled under the grid and
    // their borders are drawn over it, under the shots.
    final Path? outlinesPath = geometry.outlinesPath;

    if (outlinesPath != null) {
      painters.add(
        XVIOutlinesFillPainter(
          outlinesPath: outlinesPath,
          fillPaint: visualController.getXVIOutlineFillPaint(),
        ),
      );
    }

    if (image.isGridVisible) {
      painters.add(
        XVISegmentsPainter(
          segments: geometry.gridSegments,
          linePaint: visualController.getXVIGridLinePaint(),
        ),
      );
    }

    if (geometry.outlineSegments.isNotEmpty) {
      painters.add(
        XVISegmentsPainter(
          segments: geometry.outlineSegments,
          linePaint: visualController.getXVIOutlineLinePaint(),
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

  /// The visible scraps of [parent] other than the active one, with their
  /// backgrounds and elements.
  void addInactiveScrapsPainters({
    required THIsParentMixin parent,
    required List<CustomPainter> painters,
    THScrapPaint? parentScrapPaint,
  }) {
    /// Therion draws the first element of a scrap last, on top of the
    /// following ones (and, with scrap-sort off, the first scrap on top of
    /// the following scraps), so children are painted from the last one to
    /// the first one.
    final Iterable<int> drawableChildrenMPIDs = parent
        .getDrawableChildrenMPIDs()
        .reversed;

    for (final int drawableChildMPID in drawableChildrenMPIDs) {
      final THElement childElement = th2File.elementByMPID(drawableChildMPID);

      switch (childElement) {
        case THPoint point:
          final THPointPaint pointPaint = visualController
              .getUnselectedPointPaint(
                point: point,
                isFromActiveScrap: false,
                parentScrapPaint: parentScrapPaint,
              );

          painters.add(
            THPointPainter(
              position: childElement.position.coordinates,
              pointPaint: pointPaint,
              th2FileEditController: th2FileEditController,
            ),
          );
        case THLine line:
          painters.addAll(
            getLinePainters(
              line: line,
              isLineSelected: false,
              showLineDirectionTicks: false,
              isFromActiveScrap: false,
              parentScrapPaint: parentScrapPaint,
              th2FileEditController: th2FileEditController,
            ),
          );
        case THScrap scrap:
          if (scrap.mpID == th2FileEditController.activeScrapID) {
            continue;
          }

          if (!th2FileEditController.hideElementController.isScrapVisible(
            scrap.mpID,
          )) {
            continue;
          }

          final THScrapPaint scrapPaint = visualController.getScrapPaint(scrap);

          painters.add(
            THScrapBackgroundPainter(
              backgroundArea: MPInteractionAux.getScrapBackgroundRect(
                scrap: scrap,
                th2FileEditController: th2FileEditController,
              ),
              scrapPaint: scrapPaint,
              th2FileEditController: th2FileEditController,
            ),
          );

          addInactiveScrapsPainters(
            parent: scrap,
            painters: painters,
            parentScrapPaint: scrapPaint,
          );
      }
    }
  }

  /// The IDE bridge halos of this file, if it has any.
  void addIDEBridgeHalosPainter({
    required MPIDEBridgeController ideBridgeController,
    required List<CustomPainter> painters,
  }) {
    final Map<int, MPIDEBridgeElementOverlay> overlays = ideBridgeController
        .elementOverlaysOf(th2FileEditController);

    if (overlays.isEmpty) {
      return;
    }

    /// The halos follow the selected elements while they are moved.
    th2FileEditController.redrawTriggerSelectedElements;

    painters.add(
      MPIDEBridgeOverlayPainter(
        halos: MPIDEBridgeHalosAux.halosOf(
          th2FileEditController: th2FileEditController,
          overlays: overlays,
        ),
        th2FileEditController: th2FileEditController,
      ),
    );
  }

  /// The visible, non-selected elements of the active scrap [parent], other
  /// than the line being created.
  void addActiveScrapPainters({
    required THIsParentMixin parent,
    required List<CustomPainter> painters,
    required bool showDirectionTicks,
  }) {
    /// Painted from the last child to the first one: see
    /// [addInactiveScrapsPainters].
    final Iterable<int> drawableChildrenMPIDs = parent
        .getDrawableChildrenMPIDs()
        .reversed;
    final int? newLineMPID =
        th2FileEditController.areaLineCreationController.newLine?.mpID;

    for (final int drawableChildMPID in drawableChildrenMPIDs) {
      if (selectionController.isElementSelectedByMPID(drawableChildMPID) ||
          (drawableChildMPID == newLineMPID) ||
          !th2FileEditController.hideElementController.isElementVisible(
            drawableChildMPID,
          )) {
        continue;
      }

      final THElement childElement = th2File.elementByMPID(drawableChildMPID);

      switch (childElement) {
        case THPoint point:
          final THPointPaint pointPaint = visualController
              .getUnselectedPointPaint(point: point, isFromActiveScrap: true);

          painters.add(
            THPointPainter(
              position: childElement.position.coordinates,
              pointPaint: pointPaint,
              th2FileEditController: th2FileEditController,
            ),
          );
        case THLine line:
          painters.addAll(
            getLinePainters(
              line: line,
              isLineSelected: false,
              showLineDirectionTicks: showDirectionTicks,
              isFromActiveScrap: true,
              th2FileEditController: th2FileEditController,
            ),
          );
      }
    }
  }
}
