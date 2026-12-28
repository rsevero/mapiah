// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

class MPTH2FileEditStateMovingElements extends MPTH2FileEditState
    with
        MPTH2FileEditPageAltClickMixin,
        MPTH2FileEditStateClearSelectionOnExitMixin,
        MPTH2FileEditStateGetSelectedElementsMixin,
        MPTH2FileEditStateMoveModifiersMixin {
  THElement? _clickedElementAtPointerDown;
  bool _searchedForClickedElementAtPointerDown = false;

  MPTH2FileEditStateMovingElements({required super.th2FileEditController});

  @override
  void setCursor() {
    th2FileEditController.setCanvasCursor(SystemMouseCursors.grabbing);
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    updateStatusBarMessage();
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    if (nextState.type != MPTH2FileEditStateType.selectionWindowZoom) {
      onStateExitClearSelectionOnExit(nextState);
    }
    th2FileEditController.setStatusBarMessage('');
  }

  @override
  void updateStatusBarMessage() {
    final List<int> selectedElementsCount = getSelectedElementsCount();

    final String statusBarMessage = mpLocator.appLocalizations
        .mpMovingElementsStateAreasLinesAndPointsStatusBarMessage(
          selectedElementsCount[0],
          selectedElementsCount[1],
          selectedElementsCount[2],
        );

    th2FileEditController.setStatusBarMessage(statusBarMessage);
  }

  /// 1. Clicked on an object?
  /// 1.1. Yes. Was the object already selected?
  /// 1.1.1. Yes. Is the main modifier pressed?
  /// 1.1.1.1. Yes. Remove the object from the selection. Is the selection empty?
  /// 1.1.1.1.1. Yes. Change to [MPTH2FileEditStateType.selectEmptySelection];
  /// 1.1.1.1.2. No. Do nothing;
  /// 1.1.1.2. No. Do nothing.
  /// 1.1.2. No. Is the main modifier pressed?
  /// 1.1.2.1. Yes. Add object to the selection;
  /// 1.1.2.2. No. Replace current selection with the clicked object.
  /// 1.2. No. Is the main modifier pressed?
  /// 1.2.1. Yes. Do nothing;
  /// 1.2.2. No. Clear selection. Change to
  /// [MPTH2FileEditStateType.selectEmptySelection];
  ///
  /// On the border line of an area, Shift chooses between the area and its
  /// border lines instead. The choice replaces the selection or, with the main
  /// modifier too, only the previous choice.
  @override
  Future<void> onPrimaryButtonClick(PointerUpEvent event) async {
    if (onAltPrimaryButtonClick(event)) {
      return Future.value();
    }

    final bool isToggle = MPInteractionAux.isSelectionToggleModifierPressed();
    final List<THElement> clickedElements =
        (await selectionController.getSelectableElementsClickedWithDialog(
          screenCoordinates: event.localPosition,
          selectionType: THSelectionType.pla,
          canBeMultiple: true,
          presentMultipleElementsClickedWidget: true,
        )).values.toList();

    selectionController.clearClickedElementsAtPointerDown();

    if (selectionController.isAreaBorderCycleClick) {
      selectionController.selectAreaBorderCycleChoice(
        clickedElements,
        keepsOthers: isToggle,
      );

      return;
    }

    if (clickedElements.isNotEmpty) {
      bool clickedElementAlreadySelected = true;

      for (final clickedElement in clickedElements) {
        if (!selectionController.isElementSelected(clickedElement)) {
          clickedElementAlreadySelected = false;
          break;
        }
      }

      if (clickedElementAlreadySelected) {
        if (isToggle) {
          selectionController.removeSelectedElementsByElements(clickedElements);
        }

        return;
      } else {
        if (isToggle) {
          selectionController.addSelectedElements(
            clickedElements,
            setState: true,
          );
        } else {
          selectionController.setSelectedElements(
            clickedElements,
            setState: true,
          );
        }

        return;
      }
    } else {
      if (!isToggle) {
        selectionController.clearSelectedElements();
        th2FileEditController.stateController.setState(
          MPTH2FileEditStateType.selectEmptySelection,
        );
      }
    }

    return;
  }

  /// 1. Moves all selected objects by the distance indicated by [event].
  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    final Offset canvasOffset = _resolvedMoveCanvasPosition(
      th2FileEditController.offsetScreenToCanvas(event.localPosition),
    );

    _searchForClickedElementAtPointerDown();

    th2FileEditController.moveScaleRotateElementController
        .moveSelectedElementsToCanvasCoordinates(canvasOffset);
    th2FileEditController.setMovingMousePosition(canvasOffset);
  }

  /// 1. Records an MPCommand that moves the entire selection by the distance
  /// indicated by [event].
  /// 2. Update cloned copies inside TH2FileEditController.selectedElements.
  /// 3. Trigger redraw of selected elements.
  /// 4. Changes to [MPTH2FileEditStateType.selectNonEmptySelection].
  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    _searchForClickedElementAtPointerDown();

    final int selectedCount =
        selectionController.mpSelectedElementsLogical.length;
    final Offset canvasOffset = _resolvedMoveCanvasPosition(
      th2FileEditController.offsetScreenToCanvas(event.localPosition),
    );
    late MPCommand moveCommand;

    if (selectedCount == 0) {
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.selectEmptySelection,
      );

      return;
    } else {
      final THElement referenceElement = _clickedElementAtPointerDown!;
      final Offset referenceElementStartPosition =
          _referenceElementCanvasPosition(referenceElement);
      final Offset dragDelta =
          canvasOffset - selectionController.dragStartCanvasCoordinates;
      final THPositionPart finalPosition = THPositionPart(
        coordinates: referenceElementStartPosition + dragDelta,
        decimalPositions: th2FileEditController.currentDecimalPositions,
      );

      moveCommand =
          MPCommandFactory.moveElementsFromReferenceElementExactPosition(
            mpSelectedElements:
                selectionController.mpSelectedElementsLogical.values,
            referenceElement: referenceElement,
            referenceElementFinalPosition: finalPosition,
          );
      th2FileEditController.execute(moveCommand);
      th2FileEditController.setMovingMousePosition(null);
      selectionController.updateAllSelectedElementsClones();
    }

    th2FileEditController.triggerSelectedElementsRedraw(setState: true);
  }

  @override
  MPTH2FileEditStateType get type => MPTH2FileEditStateType.movingElements;

  /// Finds the element the drag started on, once in each drag. A short drag may
  /// end without any [onPrimaryButtonDragUpdate], as the first one is used up by
  /// the state that started the move.
  void _searchForClickedElementAtPointerDown() {
    if (_searchedForClickedElementAtPointerDown) {
      return;
    }

    _searchedForClickedElementAtPointerDown = true;
    _clickedElementAtPointerDown = snapController.getNearerSelectedElement(
      selectionController.dragStartCanvasCoordinates,
    );
    if ((_clickedElementAtPointerDown != null) &&
        !MPInteractionAux.isAltPressed()) {
      switch (_clickedElementAtPointerDown) {
        case THPoint _:
          selectionController.setDragStartCoordinatesFromCanvasCoordinates(
            (_clickedElementAtPointerDown as THPoint).position.coordinates,
          );
        case THLineSegment _:
          selectionController.setDragStartCoordinatesFromCanvasCoordinates(
            (_clickedElementAtPointerDown as THLineSegment)
                .endPoint
                .coordinates,
          );
      }
    }
  }

  Offset _resolvedMoveCanvasPosition(Offset canvasOffset) {
    return resolveMoveCanvasOffset(
      canvasOffset: canvasOffset,
      dragStartCanvasCoordinates:
          selectionController.dragStartCanvasCoordinates,
    );
  }

  Offset _referenceElementCanvasPosition(THElement referenceElement) {
    switch (referenceElement) {
      case THPoint point:
        return point.position.coordinates;
      case THLineSegment lineSegment:
        return lineSegment.endPoint.coordinates;
      default:
        throw Exception(
          'Unsupported reference element ${referenceElement.runtimeType} in MPTH2FileEditStateMovingElements._referenceElementCanvasPosition().',
        );
    }
  }
}
