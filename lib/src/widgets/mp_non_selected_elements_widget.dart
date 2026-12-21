// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_scrap_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/mixins/th_is_parent_mixin.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/th_scrap_background_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

class MPNonSelectedElementsWidget extends StatelessWidget
    with MPLinePaintingMixin {
  final TH2FileEditController th2FileEditController;
  final TH2FileEditSelectionController selectionController;
  final MPVisualController visualController;
  final TH2File th2File;

  /// See `THElementsPainter.rasterizeRecording`.
  final bool rasterizeRecording;

  MPNonSelectedElementsWidget({
    required super.key,
    required this.th2FileEditController,
    this.rasterizeRecording = false,
  }) : selectionController = th2FileEditController.selectionController,
       visualController = th2FileEditController.visualController,
       th2File = th2FileEditController.th2File;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        th2FileEditController.redrawTriggerAllElementsExceptPan;
        th2FileEditController.redrawTriggerNonSelectedElements;
        th2FileEditController.redrawTriggerSelectedElementsListChanged;
        final int activeScrapID = th2FileEditController.activeScrapID;

        final bool showDirectionTicksOnNonSelected = mpLocator
            .mpSettingsController
            .getBoolWithDefault(
              MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines,
            );
        final List<CustomPainter> painters = [];

        if (activeScrapID > 0) {
          addChildrenPainters(
            parent: th2File.scrapByMPID(activeScrapID),
            painters: painters,
            isFromActiveScrap: true,
            showDirectionTicks: showDirectionTicksOnNonSelected,
          );
        }

        return RepaintBoundary(
          child: CustomPaint(
            painter: THElementsPainter(
              painters: painters,
              th2FileEditController: th2FileEditController,
              reuseRecording: true,
              rasterizeRecording: rasterizeRecording,
            ),
            size: th2FileEditController.screenSize,
          ),
        );
      },
    );
  }

  void addChildrenPainters({
    required THIsParentMixin parent,
    required List<CustomPainter> painters,
    required bool isFromActiveScrap,
    required bool showDirectionTicks,
  }) {
    /// Therion draws the first element of a scrap last, on top of the
    /// following ones (and, with scrap-sort off, the first scrap on top of
    /// the following scraps), so children are painted from the last one to
    /// the first one.
    final Iterable<int> drawableChildrenMPIDs = parent
        .getDrawableChildrenMPIDs()
        .reversed;
    final int? newLineMPID =
        th2FileEditController.areaLineCreationController.newLine?.mpID;

    for (final int drawableChildMPID in drawableChildrenMPIDs) {
      if (isFromActiveScrap &&
          (selectionController.isElementSelectedByMPID(drawableChildMPID) ||
              drawableChildMPID == newLineMPID ||
              !th2FileEditController.hideElementController.isElementVisible(
                drawableChildMPID,
              ))) {
        continue;
      }

      final THElement childElement = th2File.elementByMPID(drawableChildMPID);

      switch (childElement) {
        case THPoint point:
          final THPointPaint pointPaint = visualController
              .getUnselectedPointPaint(
                point: point,
                isFromActiveScrap: isFromActiveScrap,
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
              showLineDirectionTicks: showDirectionTicks,
              isFromActiveScrap: isFromActiveScrap,
              th2FileEditController: th2FileEditController,
            ),
          );
        case THScrap scrap:
          if (scrap.mpID == th2FileEditController.activeScrapID) {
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

          addChildrenPainters(
            parent: scrap,
            painters: painters,
            isFromActiveScrap: false,
            showDirectionTicks: showDirectionTicks,
          );
      }
    }
  }
}
