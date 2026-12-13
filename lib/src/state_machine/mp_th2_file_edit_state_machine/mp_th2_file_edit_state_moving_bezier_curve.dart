// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

/// Dragging a Bézier curve line segment of the line being edited by a point on
/// the curve itself: the segment bends so that point follows the cursor while
/// its end points stay fixed.
class MPTH2FileEditStateMovingBezierCurve extends MPTH2FileEditState
    with
        MPTH2FileEditStateMoveCanvasMixin,
        MPTH2FileEditStateKeyDownMixin,
        MPTH2FileEditStateClearSelectionOnExitMixin,
        MPTH2FileEditStateMoveModifiersMixin {
  MPTH2FileEditStateMovingBezierCurve({required super.th2FileEditController});

  @override
  void setCursor() {
    th2FileEditController.setCanvasCursor(SystemMouseCursors.grabbing);
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    th2FileEditController.setStatusBarMessage(
      mpLocator.appLocalizations.mpMovingBezierCurveStateBarMessage,
    );
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    final MPTH2FileEditStateType nextStateType = nextState.type;

    th2FileEditController.setStatusBarMessage('');

    if (nextStateType != MPTH2FileEditStateType.selectionWindowZoom) {
      if (MPTH2FileEditStateClearSelectionOnExitMixin.selectionStatesTypes
          .contains(nextStateType)) {
        if (!MPTH2FileEditStateEditSingleLine.singleLineEditModes.contains(
          nextStateType,
        )) {
          selectionController.clearSelectedLineSegments();
        }
        return;
      } else {
        clearAllSelections();
      }
      selectionController.clearSelectedEndControlPoints();
    }
  }

  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    final Offset canvasOffset = resolveMoveCanvasOffset(
      canvasOffset: th2FileEditController.offsetScreenToCanvas(
        event.localPosition,
      ),
      dragStartCanvasCoordinates:
          selectionController.dragStartCanvasCoordinates,
    );

    th2FileEditController.moveScaleRotateElementController
        .moveBezierCurveToCanvasCoordinates(canvasOffset);
    th2FileEditController.setMovingMousePosition(canvasOffset);
  }

  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    final int? lineSegmentMPID = th2FileEditController
        .moveScaleRotateElementController
        .bezierCurveDragLineSegmentMPID;

    th2FileEditController.moveScaleRotateElementController
        .finalizeBezierCurveMove();
    th2FileEditController.setMovingMousePosition(null);

    if (lineSegmentMPID != null) {
      _selectDraggedLineSegmentEndPoints(lineSegmentMPID);
    }

    th2FileEditController.stateController.setState(
      MPTH2FileEditStateType.editSingleLine,
    );
  }

  /// Selects the end points of the dragged line segment, as clicking on it
  /// does.
  void _selectDraggedLineSegmentEndPoints(int lineSegmentMPID) {
    final THLine line = selectionController.getSelectedLine();
    final THLineSegment lineSegment = th2File.lineSegmentByMPID(
      lineSegmentMPID,
    );
    final THLineSegment? previousLineSegment = line.getPreviousLineSegment(
      lineSegment,
      th2File,
    );

    selectionController.setSelectedEndPoints(<THLineSegment>[
      ?previousLineSegment,
      lineSegment,
    ]);
    selectionController.updateSelectableEndAndControlPoints();
    th2FileEditController.triggerEditLineRedraw();
  }

  @override
  MPTH2FileEditStateType get type => MPTH2FileEditStateType.movingBezierCurve;
}
