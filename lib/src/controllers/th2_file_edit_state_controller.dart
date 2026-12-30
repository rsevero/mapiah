// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/types/mp_button_type.dart';
import 'package:mapiah/src/widgets/interfaces/mp_actuator_interface.dart';
import 'package:mobx/mobx.dart';

part 'th2_file_edit_state_controller.g.dart';

class TH2FileEditStateController = TH2FileEditStateControllerBase
    with _$TH2FileEditStateController;

abstract class TH2FileEditStateControllerBase
    with Store
    implements MPActuatorInterface {
  int? _imageOperationImageMPID;

  /// The keys held now whose press was used.
  final Set<LogicalKeyboardKey> _usedPressedKeys = <LogicalKeyboardKey>{};

  /// The command of the last key pressed, when it repeats while held.
  MPShortcut? _heldShortcut;

  /// Whether what [_heldShortcut] last did isn't on the screen yet.
  bool _isHeldShortcutWaitingForFrame = false;

  @readonly
  TH2FileEditController _th2FileEditController;

  @readonly
  MPTH2FileEditState _state;

  TH2FileEditStateControllerBase(this._th2FileEditController)
    : _state = MPTH2FileEditState.getState(
        type: MPTH2FileEditStateType.selectEmptySelection,
        th2FileEditController: _th2FileEditController,
      );

  int? get imageOperationImageMPID => _imageOperationImageMPID;

  @action
  bool setState(MPTH2FileEditStateType type) {
    assert(
      !MPTH2FileEditState.isImageOperationType(type),
      'Use setImageOperationState() for image operation states.',
    );

    /// New elements need a parent scrap: in a file without one, ask for a
    /// scrap first and only then enter the requested add element state.
    if (MPTH2FileEditState.isAddElementType(type) &&
        (_th2FileEditController.activeScrapID <= 0)) {
      _th2FileEditController.elementEditController.addScrap(
        onScrapCreated: () => setState(type),
      );

      return false;
    }

    return _setState(type: type);
  }

  @action
  bool setImageOperationState({
    required MPTH2FileEditStateType type,
    required int imageMPID,
  }) {
    assert(
      MPTH2FileEditState.isImageOperationType(type),
      'setImageOperationState() only supports image operation states.',
    );

    return _setState(type: type, imageMPID: imageMPID);
  }

  bool _setState({required MPTH2FileEditStateType type, int? imageMPID}) {
    final bool previousIsImageOperationType =
        MPTH2FileEditState.isImageOperationType(_state.type);
    final int? previousImageOperationImageMPID = _imageOperationImageMPID;
    final bool isImageOperationType = MPTH2FileEditState.isImageOperationType(
      type,
    );

    if (_state.type == type) {
      if (!isImageOperationType) {
        return false;
      }

      if (_imageOperationImageMPID == imageMPID) {
        return false;
      }
    }

    final MPTH2FileEditState previousState = _state;

    _imageOperationImageMPID = isImageOperationType ? imageMPID : null;

    _state = MPTH2FileEditState.getState(
      type: type,
      th2FileEditController: _th2FileEditController,
      imageMPID: _imageOperationImageMPID,
    );

    previousState.onStateExit(_state);

    _state.onStateEnter(previousState);
    _state.setCursor();
    _state.updateStatusBarMessage();

    if (_shouldTriggerSelectedElementsRedraw(
      previousStateType: previousState.type,
      nextStateType: _state.type,
    )) {
      /// The start of a drag draws the handles again, but the elements are the
      /// same.
      if ((previousState.type ==
              MPTH2FileEditStateType.selectNonEmptySelection) &&
          (_state.type == MPTH2FileEditStateType.movingElements)) {
        _th2FileEditController.triggerSelectedElementsMoveRedraw();
      } else {
        _th2FileEditController.triggerSelectedElementsRedraw();
      }
    }

    if (_shouldTriggerEditLineRedraw(
      previousStateType: previousState.type,
      nextStateType: _state.type,
    )) {
      _th2FileEditController.triggerEditLineRedraw();
    }

    if (previousIsImageOperationType ||
        isImageOperationType ||
        (previousImageOperationImageMPID != _imageOperationImageMPID)) {
      _th2FileEditController.triggerImagesRedraw();
    }

    return true;
  }

  bool _shouldTriggerSelectedElementsRedraw({
    required MPTH2FileEditStateType previousStateType,
    required MPTH2FileEditStateType nextStateType,
  }) {
    const Set<MPTH2FileEditStateType> selectedElementMovementStates =
        <MPTH2FileEditStateType>{
          MPTH2FileEditStateType.elementRotate,
          MPTH2FileEditStateType.selectNonEmptySelection,
          MPTH2FileEditStateType.movingElements,
        };

    return selectedElementMovementStates.contains(previousStateType) ||
        selectedElementMovementStates.contains(nextStateType);
  }

  bool _shouldTriggerEditLineRedraw({
    required MPTH2FileEditStateType previousStateType,
    required MPTH2FileEditStateType nextStateType,
  }) {
    return MPTH2FileEditStateEditSingleLine.singleLineEditModes.contains(
          previousStateType,
        ) ||
        MPTH2FileEditStateEditSingleLine.singleLineEditModes.contains(
          nextStateType,
        );
  }

  void updateStatusBarMessage() {
    _state.updateStatusBarMessage();
  }

  bool isImageOperationActiveForImage(int imageMPID) {
    if (!MPTH2FileEditState.isImageOperationType(_state.type)) {
      return false;
    }

    return _imageOperationImageMPID == imageMPID;
  }

  Offset getImageOperationPreviewOffsetForImage(int imageMPID) {
    if (!isImageOperationActiveForImage(imageMPID)) {
      return Offset.zero;
    }

    final MPTH2FileEditState currentState = _state;

    if (currentState is! MPTH2FileEditStateImageOperation) {
      return Offset.zero;
    }

    return currentState.previewOffset;
  }

  MPRuntimeImageInsertConfigMixin? getImageOperationRenderedImageForImage(
    int imageMPID,
  ) {
    if (!isImageOperationActiveForImage(imageMPID)) {
      return null;
    }

    final MPTH2FileEditState currentState = _state;

    if (currentState is! MPTH2FileEditStateImageOperation) {
      return null;
    }

    return currentState.renderedImageConfig;
  }

  String? getImageOperationOverlayLabelForImage(int imageMPID) {
    if (!isImageOperationActiveForImage(imageMPID)) {
      return null;
    }

    final MPTH2FileEditState currentState = _state;

    if (currentState is! MPTH2FileEditStateImageOperation) {
      return null;
    }

    return currentState.overlayLabel;
  }

  void clearImageOperationState() {
    setState(MPTH2FileEditStateType.selectEmptySelection);
  }

  @override
  Future<void> onPrimaryButtonPointerDown(PointerDownEvent event) {
    _state.onPrimaryButtonPointerDown(event);

    return Future.value();
  }

  @override
  void onSecondaryButtonPointerDown(PointerDownEvent event) {
    _state.onSecondaryButtonPointerDown(event);
  }

  @override
  void onTertiaryButtonPointerDown(PointerDownEvent event) {
    _state.onTertiaryButtonPointerDown(event);
  }

  @override
  void onPrimaryButtonDragUpdate(PointerMoveEvent event) {
    _state.onPrimaryButtonDragUpdate(event);
  }

  @override
  void onSecondaryButtonDragUpdate(PointerMoveEvent event) {
    _state.onSecondaryButtonDragUpdate(event);
  }

  @override
  void onTertiaryButtonDragUpdate(PointerMoveEvent event) {
    _state.onTertiaryButtonDragUpdate(event);
  }

  @override
  void onPrimaryButtonDragEnd(PointerUpEvent event) {
    _state.onPrimaryButtonDragEnd(event);
    _th2FileEditController.performSetMousePositionAfterDrag(
      event.localPosition,
    );
  }

  @override
  void onPrimaryButtonPointerCancel(PointerCancelEvent event) {
    _state.onPrimaryButtonPointerCancel(event);
  }

  @override
  void onSecondaryButtonDragEnd(PointerUpEvent event) {
    _state.onSecondaryButtonDragEnd(event);
  }

  @override
  void onTertiaryButtonDragEnd(PointerUpEvent event) {
    _state.onTertiaryButtonDragEnd(event);
  }

  @override
  Future<void> onPrimaryButtonClick(PointerUpEvent event) async {
    await _state.onPrimaryButtonClick(event);
  }

  @override
  Future<void> onPrimaryButtonDoubleClick(PointerUpEvent event) async {
    await _state.onPrimaryButtonDoubleClick(event);
  }

  @override
  void onSecondaryButtonClick(PointerUpEvent event) {
    _state.onSecondaryButtonClick(event);
  }

  @override
  void onSelectAll() {
    _state.onSelectAll();
  }

  @override
  void onTertiaryButtonClick(PointerUpEvent event) {
    _state.onTertiaryButtonClick(event);
  }

  @override
  void onTertiaryButtonScroll(PointerScrollEvent event) {
    _state.onTertiaryButtonScroll(event);
  }

  @override
  void onTrackpadPanZoomStart(PointerPanZoomStartEvent event) {
    _state.onTrackpadPanZoomStart(event);
  }

  @override
  void onTrackpadPanZoomUpdate(PointerPanZoomUpdateEvent event) {
    _state.onTrackpadPanZoomUpdate(event);
  }

  @override
  void onTrackpadPanZoomEnd(PointerPanZoomEndEvent event) {
    _state.onTrackpadPanZoomEnd(event);
  }

  @override
  void onDeselectAll() {
    _state.onDeselectAll();
  }

  @override
  bool onKeyDownEvent(KeyDownEvent event) {
    final MPShortcut? repeatingShortcut = MPShortcut.values
        .where(
          (MPShortcut shortcut) =>
              shortcut.isRepeating && shortcut.matches(event),
        )
        .firstOrNull;
    final bool isUsed = _useKeyDownEvent(event);

    _heldShortcut = isUsed ? repeatingShortcut : null;

    if (_heldShortcut != null) {
      _holdRepetitionsUntilFrame();
    }

    if (isUsed) {
      _usedPressedKeys.add(event.logicalKey);
    } else {
      _usedPressedKeys.remove(event.logicalKey);
    }

    return isUsed;
  }

  /// Nothing is removed with an option window open in the drawing area. A
  /// popped-out one keeps the keys pressed in it.
  bool get _isRemovingAllowed => !_th2FileEditController
      .overlayWindowController
      .isOptionWindowOpenInDrawingArea;

  /// Whether [command] applies now: the drawing area has it in its current
  /// state, and it has something to act on.
  bool canPerformCommand(MPShortcut command) =>
      ((command != MPShortcut.remove) || _isRemovingAllowed) &&
      (_state.commandAction(command) != null) &&
      _state.isCommandUseful(command);

  /// Does what the keys of [command] do, without them, if it applies now.
  void performCommand(MPShortcut command) {
    if (canPerformCommand(command)) {
      _state.commandAction(command)!();
    }
  }

  bool _useKeyDownEvent(KeyDownEvent event) {
    /// Esc only closes the option windows, in the drawing area or popped out,
    /// while there is one. The next Esc does what it does in the current state.
    if ((event.logicalKey == LogicalKeyboardKey.escape) &&
        !MPInteractionAux.isAnyModifierPressed() &&
        _th2FileEditController.overlayWindowController
            .closeOverlayWindowsOnEscape()) {
      return true;
    }

    /// What a click with the right mouse button does.
    if (MPShortcut.openContextMenu.matches(event)) {
      _th2FileEditController.overlayWindowController
          .closeAutoDismissOverlayWindows();
      _state.onSecondaryButtonClick(const PointerUpEvent());

      return true;
    }

    if (((event.logicalKey == LogicalKeyboardKey.delete) ||
            (event.logicalKey == LogicalKeyboardKey.backspace)) &&
        !_isRemovingAllowed) {
      return false;
    }

    return _state.onKeyDownEvent(event);
  }

  @override
  bool onKeyRepeatEvent(KeyRepeatEvent event) {
    if (_heldShortcut?.matches(event) ?? false) {
      _repeatHeldShortcut(event);

      return true;
    }

    final bool isUsed = _state.onKeyRepeatEvent(event);

    return isUsed || _usedPressedKeys.contains(event.logicalKey);
  }

  void _repeatHeldShortcut(KeyRepeatEvent event) {
    if (_isHeldShortcutWaitingForFrame) {
      return;
    }

    _useKeyDownEvent(
      KeyDownEvent(
        physicalKey: event.physicalKey,
        logicalKey: event.logicalKey,
        character: event.character,
        timeStamp: event.timeStamp,
        deviceType: event.deviceType,
      ),
    );
    _holdRepetitionsUntilFrame();
  }

  /// Drops the repetitions that come before the last one is on the screen. In
  /// a big drawing, they would otherwise pile up and go on after the key is
  /// released.
  void _holdRepetitionsUntilFrame() {
    _isHeldShortcutWaitingForFrame = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _isHeldShortcutWaitingForFrame = false)
      ..ensureVisualUpdate();
  }

  @override
  bool onKeyUpEvent(KeyUpEvent event) {
    _state.onKeyUpEvent(event);

    if (_heldShortcut?.keys.any(
          (MPShortcutKeys keys) =>
              (keys.key == null) || (keys.key == event.logicalKey),
        ) ??
        false) {
      _heldShortcut = null;
    }

    return _usedPressedKeys.remove(event.logicalKey);
  }

  static const Set<MPButtonType> _noAutoCloseButtonTypes = {
    MPButtonType.addLineToArea,
    MPButtonType.zoomAllFile,
    MPButtonType.zoomAllScrap,
    MPButtonType.zoomIn,
    MPButtonType.zoomOneToOne,
    MPButtonType.zoomOptions,
    MPButtonType.zoomOut,
    MPButtonType.zoomSelection,
    MPButtonType.zoomSelectionWindow,
  };

  void onButtonPressed(MPButtonType buttonType) {
    if (!_noAutoCloseButtonTypes.contains(buttonType)) {
      _th2FileEditController.overlayWindowController
          .closeAutoDismissOverlayWindows();
    }
    _state.onButtonPressed(buttonType);
  }
}
