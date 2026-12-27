// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of 'mp_th2_file_edit_state.dart';

class MPTH2FileEditStateAddLine extends MPTH2FileEditState
    with
        MPTH2FileEditStateMoveCanvasMixin,
        MPTH2FileEditStateKeyDownMixin,
        MPTH2FileEditStateMoveModifiersMixin {
  MPTH2FileEditStateAddLine({required super.th2FileEditController});

  @override
  void setCursor() {
    th2FileEditController.setCanvasCursor(SystemMouseCursors.precise);
  }

  @override
  void onStateEnter(MPTH2FileEditState previousState) {
    final MPPLATypeSubtype lineTypeSubtype = elementEditController
        .getLineTypeAndSubtypeForNewLine();

    th2FileEditController.setStatusBarMessage(
      mpLocator.appLocalizations.th2FileEditPageAddLineStatusBarMessage(
        lineTypeSubtype.typeSubtypeID,
      ),
    );
  }

  @override
  void onStateExit(MPTH2FileEditState nextState) {
    if (nextState.type != MPTH2FileEditStateType.selectionWindowZoom) {
      th2FileEditController.areaLineCreationController
          .finalizeNewLineCreation();
    }
    th2FileEditController.setStatusBarMessage('');
  }

  @override
  void onPrimaryButtonPointerDown(PointerDownEvent event) {
    final Offset snapedScreenOffset = snapController
        .getScreenSnapedOffsetFromScreenOffset(event.localPosition);

    th2FileEditController.areaLineCreationController.addNewLineLineSegment(
      snapedScreenOffset,
    );
  }

  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    th2FileEditController.setCanvasCursor(SystemMouseCursors.grabbing);
    th2FileEditController.areaLineCreationController.updateBezierLineSegment(
      event.localPosition,
    );
  }

  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    setCursor();
    th2FileEditController.areaLineCreationController.endNewLineDrag();
  }

  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    if (_handleArrowMoveKey(event.logicalKey)) {
      return true;
    }

    final bool isAltPressed = MPInteractionAux.isAltPressed();
    final bool isCtrlOrMetaPressed = MPInteractionAux.isCtrlOrMetaPressed();
    final bool isShiftPressed = MPInteractionAux.isShiftPressed();

    switch (event.logicalKey) {
      case LogicalKeyboardKey.escape:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          if (th2FileEditController.areaLineCreationController
              .canCancelUnfinishedXTherionLineCreation()) {
            th2FileEditController.areaLineCreationController
                .cancelUnfinishedXTherionLineCreation();

            return true;
          }

          if (th2FileEditController.areaLineCreationController
              .canCancelUnfinishedQuadraticLineCreation()) {
            th2FileEditController.areaLineCreationController
                .cancelUnfinishedQuadraticLineCreation();

            return true;
          }
        }
      case LogicalKeyboardKey.backspace:
      case LogicalKeyboardKey.delete:
        if (_canRemoveLastCreatedInteractiveLineNode(
          isAltPressed: isAltPressed,
          isCtrlOrMetaPressed: isCtrlOrMetaPressed,
          isShiftPressed: isShiftPressed,
        )) {
          th2FileEditController.areaLineCreationController
              .removeLastCreatedLineNode();

          return true;
        }
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (!isAltPressed && !isCtrlOrMetaPressed && !isShiftPressed) {
          th2FileEditController.areaLineCreationController
              .finalizeNewLineCreation();

          return true;
        }
    }

    /// Before the others, as these keys do something else in other states.
    for (final MPShortcut command in const <MPShortcut>[
      MPShortcut.lastSegmentToStraight,
      MPShortcut.lastSegmentToCurve,
    ]) {
      final VoidCallback? action = command.matches(event)
          ? commandAction(command)
          : null;

      if (action != null) {
        action();

        return true;
      }
    }

    return performCommandOfKeys(event);
  }

  @override
  VoidCallback? commandAction(MPShortcut command) {
    final TH2FileEditAreaLineCreationController creationController =
        th2FileEditController.areaLineCreationController;

    switch (command) {
      case MPShortcut.lastSegmentToStraight
          when creationController.canChangeLastSegmentToStraight():
        return creationController.changeLastSegmentToStraight;
      case MPShortcut.lastSegmentToCurve
          when creationController.canChangeLastSegmentToCurve():
        return creationController.changeLastSegmentToCurve;
      default:
        return super.commandAction(command);
    }
  }

  @override
  bool onKeyRepeatEvent(KeyRepeatEvent event) {
    /// Held, Backspace goes on removing the points of the line, and stops at
    /// the last one it can remove.
    if ((event.logicalKey == LogicalKeyboardKey.backspace) &&
        _canRemoveLastCreatedInteractiveLineNode(
          isAltPressed: MPInteractionAux.isAltPressed(),
          isCtrlOrMetaPressed: MPInteractionAux.isCtrlOrMetaPressed(),
          isShiftPressed: MPInteractionAux.isShiftPressed(),
        )) {
      th2FileEditController.areaLineCreationController
          .removeLastCreatedLineNode();

      return true;
    }

    return _handleArrowMoveKey(event.logicalKey);
  }

  bool _handleArrowMoveKey(LogicalKeyboardKey logicalKey) {
    if (!th2FileEditController.areaLineCreationController
        .canNudgeLastCreatedLineNode()) {
      return false;
    }

    return handleArrowMoveKey(
      logicalKey: logicalKey,
      onMove: (Offset deltaOnCanvas) {
        th2FileEditController.areaLineCreationController
            .nudgeLastCreatedLineNodeByDeltaOnCanvas(deltaOnCanvas);
      },
    );
  }

  bool _canRemoveLastCreatedInteractiveLineNode({
    required bool isAltPressed,
    required bool isCtrlOrMetaPressed,
    required bool isShiftPressed,
  }) {
    if (isAltPressed || isCtrlOrMetaPressed || isShiftPressed) {
      return false;
    }

    if (!th2FileEditController.areaLineCreationController
        .canRemoveLastCreatedLineNode()) {
      return false;
    }

    return true;
  }

  @override
  void onSelectAll() {
    selectionController.selectAllElements();
  }

  @override
  MPTH2FileEditStateType get type => MPTH2FileEditStateType.addLine;
}
