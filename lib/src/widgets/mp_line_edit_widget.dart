// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_lsize_orientation_aux.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_element_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/elements/auxiliary/mp_line_segment_size_orientation_info.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/painters/th_control_point_painter.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_end_point_painter.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/th_lsize_orientation_painter.dart';
import 'package:mapiah/src/painters/types/mp_lsize_orientation_info.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/widgets/auxiliary/th_line_painter_line_info.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

class MPLineEditWidget extends StatelessWidget with MPLinePaintingMixin {
  final TH2FileEditController th2FileEditController;
  final TH2FileEditSelectionController selectionController;
  final TH2FileEditElementEditController elementEditController;
  final MPVisualController visualController;
  final TH2File th2File;

  MPLineEditWidget({required this.th2FileEditController, required super.key})
    : selectionController = th2FileEditController.selectionController,
      elementEditController = th2FileEditController.elementEditController,
      visualController = th2FileEditController.visualController,
      th2File = th2FileEditController.th2File;

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        th2FileEditController.redrawTriggerAllElements;
        th2FileEditController.redrawTriggerEditLine;
        elementEditController.linePointLSize;
        elementEditController.linePointOrientation;
        elementEditController.highlightedLinePointArrowMPID;

        final Iterable<MPSelectedElement> logicalSelectedElements =
            selectionController.mpSelectedElementsLogical.values;

        if ((logicalSelectedElements.length != 1) ||
            (logicalSelectedElements.first is! MPSelectedLine)) {
          return SizedBox.shrink();
        }

        final THPointPaint selectedEndPointPaint = visualController
            .getSelectedEndPointPaint();
        final THPointPaint unselectedStraightEndPointPaint = visualController
            .getUnselectedStraightEndPointPaint();
        final THPointPaint unselectedBezierCurveEndPointPaint = visualController
            .getUnselectedBezierCurveEndPointPaint();
        final THPointPaint unselectedControlPointPaint = visualController
            .getUnselectedControlPointPaint();
        final THPointPaint selectedControlPointPaint = visualController
            .getSelectedControlPointPaint();
        final Paint controlPointLinePaint = visualController
            .getControlPointLinePaint();
        final THLinePaint linePaint = visualController.getEditLinePaint();
        final MPSelectedEndControlPoint? selectedControlPoint;

        if (selectionController.selectedEndControlPoints.length == 1) {
          final MPSelectedEndControlPoint selectEndControlPoint =
              selectionController.selectedEndControlPoints.values.first;
          final MPEndControlPointType selectEndControlPointType =
              selectEndControlPoint.type;

          selectedControlPoint =
              ((selectEndControlPointType ==
                      MPEndControlPointType.controlPoint1) ||
                  (selectEndControlPointType ==
                      MPEndControlPointType.controlPoint2))
              ? selectEndControlPoint
              : null;
        } else {
          selectedControlPoint = null;
        }

        final List<CustomPainter> painters = [];
        final THLine line =
            (logicalSelectedElements.first.originalElementClone as THLine)
              ..setTH2File(th2File);
        final (
          LinkedHashMap<int, THLinePainterLineSegment> segmentsMap,
          _,
        ) = getLineSegmentsAndEndpointsMaps(
          line: line,
          th2File: th2File,
          returnLineSegments: false,
        );
        final THLinePainterLineInfo lineInfo = THLinePainterLineInfo(
          line: line,
          showLineDirectionTicks: true,
          showMarksOnLineSegments: true,
          showSizeOrientationOnLineSegments: true,
          th2FileEditController: th2FileEditController,
        );
        final MPLSizeOrientationInfo? selectedPointArrow =
            MPLSizeOrientationAux.selectedLinePointArrow(th2FileEditController);
        final Map<int, MPLineSegmentSizeOrientationInfo>
        lineSegmentsWithSizeOrientation =
            lineInfo.lineSegmentsWithLSizeOrientation;

        CustomPainter painter = THLinePainter(
          lineInfo: lineInfo,
          lineSegmentsMap: segmentsMap,
          linePaint: linePaint,
          th2FileEditController: th2FileEditController,
        );

        painters.add(painter);

        final List<THControlPointPainter> controlPointPainters = [];
        final List<THEndPointPainter> endPointPainters = [];
        final Set<MPSelectableEndControlPoint> endControlPoints =
            selectionController.selectableEndControlPoints;
        late MPSelectableEndControlPoint lastEndpoint;

        for (final MPSelectableEndControlPoint point in endControlPoints) {
          switch (point.type) {
            case MPEndControlPointType.endPointBezierCurve:
            case MPEndControlPointType.endPointStraight:
              final THLineSegment lineSegment = point.element as THLineSegment;

              /// End points should only be painted as selected when end points
              /// are being selected. If there is a control point selected, it
              /// takes precedence.
              final THPointPaint pointPaint;
              final bool noControlPointSelected =
                  (selectedControlPoint == null);
              final bool lineSegmentSelected = selectionController
                  .getIsLineSegmentSelected(lineSegment);

              if (noControlPointSelected && lineSegmentSelected) {
                pointPaint = selectedEndPointPaint;
              } else {
                if (lineSegment is THStraightLineSegment) {
                  pointPaint = unselectedStraightEndPointPaint;
                } else {
                  pointPaint = unselectedBezierCurveEndPointPaint;
                }
              }

              final MPLineSegmentSizeOrientationInfo? sizeOrientationInfo =
                  lineSegmentsWithSizeOrientation[lineSegment.mpID];

              if ((sizeOrientationInfo != null) &&
                  (lineSegment.mpID != selectedPointArrow?.lineSegmentMPID)) {
                painters.add(
                  _getArrowPainter(
                    MPLSizeOrientationInfo(
                      lineSegmentMPID: lineSegment.mpID,
                      offset: point.position,
                      lSize: sizeOrientationInfo.lSize,
                      orientation: sizeOrientationInfo.orientation,
                    ),
                  ),
                );
              }

              final THEndPointPainter endPointPainter = THEndPointPainter(
                position: point.position,
                pointPaint: pointPaint,
                isSmooth: MPCommandOptionAux.isSmooth(lineSegment),
                th2FileEditController: th2FileEditController,
              );

              endPointPainters.add(endPointPainter);
              lastEndpoint = point;
            case MPEndControlPointType.controlPoint1:
            case MPEndControlPointType.controlPoint2:
              final bool isSelected =
                  (selectedControlPoint != null) &&
                  (point.element.mpID ==
                      selectedControlPoint.originalElementClone.mpID) &&
                  (point.type == selectedControlPoint.type);
              final THControlPointPainter controlPointPainter =
                  THControlPointPainter(
                    controlPointPosition: point.position,
                    endPointPosition: lastEndpoint.position,
                    pointPaint: isSelected
                        ? selectedControlPointPaint
                        : unselectedControlPointPaint,
                    controlLinePaint: controlPointLinePaint,
                    th2FileEditController: th2FileEditController,
                  );

              controlPointPainters.add(controlPointPainter);
          }
        }

        /// In the order a press picks them, from the last one: the arrow of the
        /// selected line point is over the others, and the points over it.
        if (selectedPointArrow != null) {
          painters.add(_getArrowPainter(selectedPointArrow));
        }

        painters.addAll(controlPointPainters);
        painters.addAll(endPointPainters);

        return RepaintBoundary(
          child: CustomPaint(
            painter: THElementsPainter(
              painters: painters,
              th2FileEditController: th2FileEditController,
            ),
            size: th2FileEditController.screenSize,
          ),
        );
      },
    );
  }

  THLSizeOrientationPainter _getArrowPainter(MPLSizeOrientationInfo arrow) {
    return THLSizeOrientationPainter(
      lSizeOrientationInfo: arrow,
      th2FileEditController: th2FileEditController,
      isHighlighted:
          arrow.lineSegmentMPID ==
          elementEditController.highlightedLinePointArrowMPID,
    );
  }
}
