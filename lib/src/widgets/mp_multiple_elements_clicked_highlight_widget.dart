// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/widgets/auxiliary/th_line_painter_line_info.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

class MPMultipleElementsClickedHighlightWidget extends StatelessWidget
    with MPLinePaintingMixin {
  final TH2FileEditController th2FileEditController;
  final TH2File th2File;
  final MPVisualController visualController;

  MPMultipleElementsClickedHighlightWidget({
    required super.key,
    required this.th2FileEditController,
  }) : th2File = th2FileEditController.th2File,
       visualController = th2FileEditController.visualController;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        {
          final TH2FileEditSelectionController selectionController =
              th2FileEditController.selectionController;
          final int? highlightedMPID =
              selectionController.multipleElementsClickedHighlightedMPID;

          if (highlightedMPID == null) {
            return const SizedBox.shrink();
          }

          final List<THElement> highlightedElements = (highlightedMPID == 0)
              ? selectionController.clickedElements.values.toList()
              : [th2File.elementByMPID(highlightedMPID)];

          final List<CustomPainter> painters = [];

          final THLinePaint areaPaint = visualController
              .getMultipleElementsClickedHighlightedFillPaint();

          for (final highlightedElement in highlightedElements) {
            switch (highlightedElement) {
              case THPoint _:
                final THPointPaint pointPaint = visualController
                    .getSelectedPointPaint(highlightedElement);

                painters.add(
                  THPointPainter(
                    position: highlightedElement.position.coordinates,
                    pointPaint: pointPaint,
                    th2FileEditController: th2FileEditController,
                  ),
                );
              case THLine _:
                final (
                  LinkedHashMap<int, THLinePainterLineSegment> segmentsMap,
                  _,
                ) = getLineSegmentsAndEndpointsMaps(
                  line: highlightedElement,
                  th2File: th2File,
                  returnLineSegments: false,
                );
                final THLinePaint linePaint = visualController
                    .getMultipleElementsClickedHighlightedBorderPaint(
                      highlightedElement,
                    );
                final THLinePainterLineInfo lineInfo = THLinePainterLineInfo(
                  line: highlightedElement,
                  showLineDirectionTicks: true,
                  showMarksOnLineSegments: true,
                  showSizeOrientationOnLineSegments: false,
                  th2FileEditController: th2FileEditController,
                );

                painters.add(
                  THLinePainter(
                    lineInfo: lineInfo,
                    lineSegmentsMap: segmentsMap,
                    linePaint: linePaint,
                    th2FileEditController: th2FileEditController,
                  ),
                );
              case THArea _:
                final List<int> areaLineMPIDs = highlightedElement.getLineMPIDs(
                  th2File,
                );

                for (final int lineMPID in areaLineMPIDs) {
                  final THLine highlightedElement = th2File.lineByMPID(
                    lineMPID,
                  );
                  final (
                    LinkedHashMap<int, THLinePainterLineSegment> segmentsMap,
                    _,
                  ) = getLineSegmentsAndEndpointsMaps(
                    line: highlightedElement,
                    th2File: th2File,
                    returnLineSegments: false,
                  );
                  final THLinePainterLineInfo lineInfo = THLinePainterLineInfo(
                    line: highlightedElement,
                    showLineDirectionTicks: false,
                    showMarksOnLineSegments: true,
                    showSizeOrientationOnLineSegments: false,
                    th2FileEditController: th2FileEditController,
                  );
                  final THLinePainter linePainter = THLinePainter(
                    lineInfo: lineInfo,
                    lineSegmentsMap: segmentsMap,
                    linePaint: areaPaint,
                    th2FileEditController: th2FileEditController,
                  );

                  painters.add(linePainter);
                }
            }
          }

          return RepaintBoundary(
            child: CustomPaint(
              painter: THElementsPainter(
                painters: painters,
                th2FileEditController: th2FileEditController,
              ),
              size: th2FileEditController.screenSize,
            ),
          );
        }
      },
    );
  }
}
