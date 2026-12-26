// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

class MPTH2FileEditStateSelectEmptySelection extends MPTH2FileEditState
    with
        MPTH2FileEditPageAltClickMixin,
        MPTH2FileEditStateClearSelectionOnExitMixin,
        MPTH2FileEditStateGetSelectedElementsMixin,
        MPTH2FileEditStateMoveCanvasMixin,
        MPTH2FileEditStateKeyDownMixin,
        MPTH2FileEditStateOptionsEditMixin,
        MPTH2FileEditStateResetAreaBorderCtrlMetaCycleMixin {
  MPTH2FileEditStateSelectEmptySelection({
    required super.th2FileEditController,
  });

  @override
  void onSelectAll() {
    selectionController.selectAllElements();
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    if (previousState.type != MPTH2FileEditStateType.selectionWindowZoom) {
      selectionController.clearSelectedElements();
      selectionController.clearSelectedEndControlPoints();
      selectionController.clearSelectedLineSegments();
    }
    updateStatusBarMessage();
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    if (nextState.type != MPTH2FileEditStateType.selectionWindowZoom) {
      selectionController.clearSelectedScraps();
      onStateExitClearSelectionOnExit(nextState);
    }
    th2FileEditController.setStatusBarMessage('');
  }

  @override
  void updateStatusBarMessage() {
    th2FileEditController.setStatusBarMessage(
      mpLocator.appLocalizations.th2FileEditPageEmptySelectionStatusBarMessage,
    );
  }

  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    if (handleDrawingOrderShortcut(
      event,
      selectionController.selectedScrapMPIDsInFileOrder,
    )) {
      return true;
    }
    final bool isAltPressed = MPInteractionAux.isAltPressed();
    final bool isCtrlPressed = MPInteractionAux.isCtrlPressed();
    final bool isMetaPressed = MPInteractionAux.isMetaPressed();
    final bool isShiftPressed = MPInteractionAux.isShiftPressed();

    bool keyProcessed = false;

    switch (event.logicalKey) {
      case LogicalKeyboardKey.keyA:
        if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          onSelectAll();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyO:
        if (!isAltPressed &&
            !isCtrlPressed &&
            !isMetaPressed &&
            !isShiftPressed) {
          openOptionEditOverlayWindowOnSelected();
          keyProcessed = true;
        }
      case LogicalKeyboardKey.keyV:
        if ((isCtrlPressed || isMetaPressed) &&
            !isAltPressed &&
            !isShiftPressed) {
          th2FileEditController.copyPasteController.pasteElements();
          keyProcessed = true;
        }
    }

    if (keyProcessed) {
      return true;
    }

    return _onKeyDownEvent(event);
  }

  /// 1. Clicked on an object?
  /// 1.1. If yes, select object. Change to [MPTH2FileEditStateType.selectNonEmptySelection];
  /// 1.2. If no, do nothing.
  @override
  Future<void> onPrimaryButtonClick(PointerUpEvent event) async {
    if (onAltPrimaryButtonClick(event)) {
      return Future.value();
    }

    final Map<int, THElement> clickedElements = await selectionController
        .getSelectableElementsClickedWithDialog(
          screenCoordinates: event.localPosition,
          selectionType: THSelectionType.pla,
          canBeMultiple: true,
          presentMultipleElementsClickedWidget: true,
        );

    selectionController.clearClickedElementsAtPointerDown();

    if (clickedElements.isEmpty) {
      selectionController.clearSelectedScraps();
    } else {
      selectionController.setSelectedElements(
        clickedElements.values,
        setState: true,
      );
    }

    return Future.value();
  }

  /// Marks the start point of the pan.
  @override
  void onPrimaryButtonPointerDown(PointerDownEvent event) {
    selectionController.setDragStartCoordinatesFromScreenCoordinates(
      event.localPosition,
    );
  }

  @override
  Future<void> onPrimaryButtonDoubleClick(PointerUpEvent event) async {
    final Map<int, THElement> clickedLineSegments = selectionController
        .getSelectableElementsClickedWithoutDialog(
          screenCoordinates: event.localPosition,
          selectionType: THSelectionType.lineSegment,
        );

    if (clickedLineSegments.isNotEmpty) {
      final THLineSegment clickedLineSegment =
          clickedLineSegments.values.first as THLineSegment;
      final THLine parentLine = th2File.lineByMPID(
        clickedLineSegment.parentMPID,
      );

      selectionController.setSelectedElements(<THElement>[parentLine]);
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );

      return;
    }

    final Map<int, THElement> clickedElements = selectionController
        .getSelectableElementsClickedWithoutDialog(
          screenCoordinates: event.localPosition,
          selectionType: THSelectionType.pla,
        );

    for (final THElement clickedElement in clickedElements.values) {
      if (clickedElement is! THLine) {
        continue;
      }

      selectionController.setSelectedElements(<THElement>[clickedElement]);
      th2FileEditController.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );

      return;
    }
  }

  /// Draws the selection window.
  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    selectionController.setSelectionWindowScreenEndCoordinates(
      event.localPosition,
    );
  }

  /// 1. Create a list of objects inside the selection window.
  /// 2. Clear the selection window.
  /// 3. Is the list empty?
  /// 3.1. Yes. Do nothing;
  /// 3.2. No. Add objects from the list inside the selection window to the
  /// current selection. Change to
  /// [MPTH2FileEditStateType.selectNonEmptySelection];
  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    final List<THElement> elementsInsideSelectionWindow =
        getObjectsInsideSelectionWindow(event.localPosition);

    selectionController.clearSelectionWindow();

    if (elementsInsideSelectionWindow.isNotEmpty) {
      selectionController.setSelectedElements(
        getSelectedElementsWithLineSegmentsConvertedToLines(
          elementsInsideSelectionWindow,
        ),
        setState: true,
      );
    }
  }

  @override
  MPTH2FileEditStateType get type =>
      MPTH2FileEditStateType.selectEmptySelection;
}
