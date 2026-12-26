// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_global_key_widget_type.dart';
import 'package:mapiah/src/controllers/types/mp_window_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/widgets/factories/mp_overlay_window_factory.dart';
import 'package:mapiah/src/widgets/mp_popped_out_overlay_window_scope.dart';
import 'package:mapiah/src/widgets/types/mp_widget_position_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';

part 'th2_file_edit_overlay_window_controller.g.dart';

class TH2FileEditOverlayWindowController = TH2FileEditOverlayWindowControllerBase
    with _$TH2FileEditOverlayWindowController;

abstract class TH2FileEditOverlayWindowControllerBase with Store {
  @readonly
  TH2File _th2File;

  @readonly
  TH2FileEditController _th2FileEditController;

  TH2FileEditOverlayWindowControllerBase(this._th2FileEditController)
    : _th2File = _th2FileEditController.th2File {
    for (MPWindowType type in MPWindowType.values) {
      _isOverlayWindowShown[type] = false;
    }

    for (MPGlobalKeyWidgetType type in MPGlobalKeyWidgetType.values) {
      _globalKeyWidgetKeyByType[type] = GlobalKey();
    }
  }

  @readonly
  Map<MPGlobalKeyWidgetType, GlobalKey> _globalKeyWidgetKeyByType = {};

  @readonly
  Map<MPWindowType, bool> _isOverlayWindowShown = {};

  @readonly
  MPWindowType _activeWindow = MPWindowType.mainTH2FileEditWindow;

  @readonly
  ObservableMap<MPWindowType, OverlayEntry> _overlayWindows =
      ObservableMap<MPWindowType, OverlayEntry>();

  @readonly
  MPWindowType? _secondLevelOptionOpenedOverlayWindow;

  @readonly
  bool _isChangeImageWindowShown = false;

  @computed
  bool get showChangeImageOverlayWindow => _isChangeImageWindowShown;

  @readonly
  bool _isDefaultOptionsWindowShown = false;

  @computed
  bool get showDefaultOptionsOverlayWindow => _isDefaultOptionsWindowShown;

  @readonly
  bool _isAutoDismissWindowOpen = false;

  /// The focus of each overlay window in the drawing area, in the order they
  /// opened, for the keys that go through the panes of the window.
  final List<FocusNode> paneFocusNodes = <FocusNode>[];

  final autoDismissOverlayWindowTypes = {
    MPWindowType.changeImage,
    MPWindowType.commandOptions,
    MPWindowType.defaultOptions,
    MPWindowType.lineSegmentOptions,
    MPWindowType.lineSegmentTypes,
    MPWindowType.multipleElementsClicked,
    MPWindowType.multipleEndControlPointsClicked,
    MPWindowType.optionChoices,
    MPWindowType.plaTypes,
    MPWindowType.scrapOptions,
  };

  THElementType? _currentPLATypeShown;

  /// The overlay windows that open in a panel, a native window of their own,
  /// instead of in the drawing area, where the host shows panels (phase 3A,
  /// steps 7A to 7F of
  /// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`,
  /// question 1): the option panels and the quick pickers opened at the
  /// click, not the second-level option choices, attached to their panel.
  static const Set<MPWindowType> poppableOverlayWindowTypes = <MPWindowType>{
    MPWindowType.changeImage,
    MPWindowType.commandOptions,
    MPWindowType.defaultOptions,
    MPWindowType.lineSegmentOptions,
    MPWindowType.lineSegmentTypes,
    MPWindowType.multipleElementsClicked,
    MPWindowType.multipleEndControlPointsClicked,
    MPWindowType.plaTypes,
    MPWindowType.scrapOptions,
    MPWindowType.snapTargets,
  };

  /// The popped-out overlay windows and their panels. A type stays here,
  /// with a null panel, from the moment its panel goes away by itself until
  /// the overlay window is hidden: its `OverlayEntry` isn't in the drawing
  /// area's `Overlay` then either.
  final Map<MPWindowType, MPPanelHandle?> _poppedOutPanels =
      <MPWindowType, MPPanelHandle?>{};

  /// The popped-out overlay windows that are second-level windows of
  /// another one's panel (step 7C2), not panels of their own.
  final Set<MPWindowType> _subPanelTypes = <MPWindowType>{};

  /// The overlay window each second-level window (an option's choices, the
  /// element or line segment types) was opened from: it closes with it.
  final Map<MPWindowType, MPWindowType> _openers =
      <MPWindowType, MPWindowType>{};

  /// Whether [type]'s overlay window is shown in a panel.
  bool isPoppedOut(MPWindowType type) => _poppedOutPanels.containsKey(type);

  /// The panel of [type]'s popped-out overlay window, if any.
  MPPanelHandle? panelOf(MPWindowType type) => _poppedOutPanels[type];

  /// Whether [type]'s overlay window is shown as a second-level window of
  /// another one's panel, attached to it.
  bool isSubPanel(MPWindowType type) => _subPanelTypes.contains(type);

  /// Whether [type]'s overlay window opens in a panel: the host shows panels
  /// (the Multiwindow build where it shows several windows) and the type is
  /// one of [poppableOverlayWindowTypes].
  bool opensInPanel(MPWindowType type) =>
      MPLocator().mpWindowHost.supportsDetachedPanels &&
      poppableOverlayWindowTypes.contains(type);

  /// Whether [type]'s overlay window can pop out now: it [opensInPanel] and
  /// is in the drawing area, where it is measured first.
  bool canPopOut(MPWindowType type) =>
      opensInPanel(type) &&
      _overlayWindows.containsKey(type) &&
      !isPoppedOut(type);

  /// Moves [type]'s overlay window out of the drawing area into a panel
  /// titled [title], opened at [rect], its place in the drawing area, in the
  /// workspace window's coordinates, with [size], or [rect]'s size without
  /// it. `MPOverlayWindowWidget` calls it as soon as it knows its place and
  /// size, before it is ever seen in the drawing area. The panel shows the
  /// same widget, which fills it (`MPPoppedOutOverlayWindowScope`). The
  /// overlay window still closes by itself (question 2), closing its panel.
  void popOutOverlayWindow(
    MPWindowType type, {
    required Rect rect,
    Size? size,
    required String title,
  }) {
    if (!canPopOut(type)) {
      return;
    }

    final OverlayEntry entry = _overlayWindows[type]!;
    final MPLocator locator = MPLocator();
    final MPWorkspaceWindowController owner =
        locator.mpGeneralController.windowForFile(
          _th2FileEditController.filename,
        ) ??
        locator.mpGeneralController.activeWindow;

    entry.remove();
    _poppedOutPanels[type] = locator.mpWindowHost.openPanel(
      owner: owner,
      title: title,
      size: size ?? rect.size,
      anchorRect: rect,
      builder: (BuildContext context) => _buildPanelContent(type, entry),
      onClosed: () => _onPanelClosed(type),
    );
  }

  /// What a panel of [type]'s overlay window shows: its [entry]'s widget,
  /// filling the panel, with the keys it doesn't use going to the drawing
  /// (step 7E).
  Widget _buildPanelContent(MPWindowType type, OverlayEntry entry) {
    return MPPoppedOutOverlayWindowScope(
      type: type,
      child: MPPanelKeyForwardingWidget(
        actuator: _th2FileEditController.stateController,
        onEscape: () => closeOverlayWindowsOnEscape(panelType: type),
        onKeyboardShortcuts: _showKeyboardShortcuts,
        child: Builder(builder: entry.builder),
      ),
    );
  }

  /// Shows the drawing editor's keyboard shortcuts in the drawing's window.
  void _showKeyboardShortcuts() {
    final BuildContext? context = _th2FileEditController
        .getTH2FileWidgetGlobalKey()
        .currentContext;

    if (context == null) {
      return;
    }

    MPDialogAux.showHelpDialog(
      context,
      mpHelpPageKeyboardShortcutsEdit,
      MPLocator().appLocalizations.mapiahKeyboardShortcutsTitle,
    );
  }

  /// A panel gone by itself (its window or the system closed it) hides its
  /// overlay window.
  void _onPanelClosed(MPWindowType type) {
    if (!isPoppedOut(type)) {
      return;
    }

    _poppedOutPanels[type] = null;
    setShowOverlayWindow(type, false);
  }

  /// Takes [type]'s overlay window off the screen: out of the drawing
  /// area's `Overlay`, or its panel closed.
  void _removeOverlayWindowView(MPWindowType type) {
    if (isPoppedOut(type)) {
      _poppedOutPanels.remove(type)?.close();
      _subPanelTypes.remove(type);

      return;
    }

    _overlayWindows[type]?.remove();
  }

  void setSecondLevelOptionOpenedOverlayWindow(
    MPWindowType? secondLevelOptionOpenedOverlayWindow,
  ) {
    _secondLevelOptionOpenedOverlayWindow =
        secondLevelOptionOpenedOverlayWindow;
  }

  void toggleOverlayWindow(MPWindowType type) {
    setShowOverlayWindow(type, !_isOverlayWindowShown[type]!);
  }

  Set<MPWindowType> _getMutuallyExclusiveOverlayWindowTypes(MPWindowType type) {
    switch (type) {
      case MPWindowType.changeImage:
        return <MPWindowType>{};
      default:
        return <MPWindowType>{};
    }
  }

  void _showOverlayWindow(
    MPWindowType type, {
    Offset? outerAnchorPosition,
    MPWidgetPositionType? innerAnchorType,
  }) {
    if (autoDismissOverlayWindowTypes.contains(type)) {
      _isAutoDismissWindowOpen = true;
    }

    if (_overlayWindows.containsKey(type) && isPoppedOut(type)) {
      /// Already shown, in its panel.
      _activeWindow = type;

      return;
    }

    if (_overlayWindows.containsKey(type)) {
      final OverlayEntry overlayWindow = _overlayWindows[type]!;

      _overlayWindows[type]!.remove();
      _overlayWindows.remove(type);
      _overlayWindows[type] = overlayWindow;
    } else {
      switch (type) {
        case MPWindowType.optionChoices:
          throw UnimplementedError(
            'Call showOptionChoicesOverlayWindow() to create option choices widgets.',
          );
        default:
          _overlayWindows[type] = MPOverlayWindowFactory.createOverlayWindow(
            th2FileEditController: _th2FileEditController,
            outerAnchorPosition:
                outerAnchorPosition ?? getPositionFromSelectedElements(),
            innerAnchorType: innerAnchorType,
            type: type,
          );
      }
    }

    _activeWindow = type;

    BuildContext? context = _th2FileEditController
        .getTH2FileWidgetGlobalKey()
        .currentContext;

    if (context == null) {
      throw StateError(
        "The context of the TH2FileWidget is null. Can't create options overlay window in TH2FileEditOverlayWindowController._showOverlayWindow().",
      );
    }

    Overlay.of(context, rootOverlay: true).insert(_overlayWindows[type]!);
  }

  /// [fromPoppedOutType]: the popped-out overlay window whose row opened
  /// it, if any, with [outerAnchorPosition] in that panel's window (phase
  /// 3A, step 7C2). [openerType]: the overlay window whose row opened it,
  /// popped out or not, which closes it too.
  @action
  void showOptionChoicesOverlayWindow({
    required Offset outerAnchorPosition,
    required MPOptionInfo optionInfo,
    MPWindowType? fromPoppedOutType,
    MPWindowType? openerType,
  }) {
    const MPWindowType overlayWindowType = MPWindowType.optionChoices;

    if (_secondLevelOptionOpenedOverlayWindow != null) {
      setShowOverlayWindow(_secondLevelOptionOpenedOverlayWindow!, false);
    }

    if (isPoppedOut(overlayWindowType)) {
      _removeOverlayWindowView(overlayWindowType);
    }

    if (_overlayWindows.containsKey(overlayWindowType)) {
      _overlayWindows.remove(overlayWindowType);
    }

    _overlayWindows[overlayWindowType] =
        MPOverlayWindowFactory.createOptionChoices(
          th2FileEditController: _th2FileEditController,
          outerAnchorPosition: _secondLevelAnchor(
            outerAnchorPosition,
            fromPoppedOutType,
          ),
          optionInfo: optionInfo,
        );

    _activeWindow = overlayWindowType;
    _isAutoDismissWindowOpen = true;
    _isOverlayWindowShown[overlayWindowType] = true;
    _secondLevelOptionOpenedOverlayWindow = overlayWindowType;
    _setOpener(overlayWindowType, openerType ?? fromPoppedOutType);

    _showSecondLevelOverlayWindow(
      overlayWindowType,
      outerAnchorPosition: outerAnchorPosition,
      fromPoppedOutType: fromPoppedOutType,
    );
  }

  void _setOpener(MPWindowType type, MPWindowType? openerType) {
    if (openerType == null) {
      _openers.remove(type);
    } else {
      _openers[type] = openerType;
    }
  }

  /// Closes the second-level windows opened from [openerType]'s overlay
  /// window, popped out or not.
  void _hideOverlayWindowsOpenedFrom(MPWindowType openerType) {
    final List<MPWindowType> openedTypes = <MPWindowType>[
      for (final MapEntry<MPWindowType, MPWindowType> entry in _openers.entries)
        if (entry.value == openerType) entry.key,
    ];

    for (final MPWindowType openedType in openedTypes) {
      setShowOverlayWindow(openedType, false);
    }
  }

  /// The popped-out overlay window [fromPoppedOutType]'s panel, when a
  /// second-level window opened from it can be its sub-panel (phase 3A,
  /// step 7C2).
  MPPanelHandle? _subPanelParent(MPWindowType? fromPoppedOutType) {
    if ((fromPoppedOutType == null) ||
        !MPLocator().mpWindowHost.supportsSubPanels) {
      return null;
    }

    return _poppedOutPanels[fromPoppedOutType];
  }

  /// Where a second-level window opens in the drawing area: at
  /// [outerAnchorPosition], or at the drawing area's center when it was
  /// opened from a popped-out overlay window but can't be its sub-panel,
  /// as [outerAnchorPosition] is then in the panel's window.
  Offset _secondLevelAnchor(
    Offset outerAnchorPosition,
    MPWindowType? fromPoppedOutType,
  ) {
    if ((fromPoppedOutType == null) ||
        (_subPanelParent(fromPoppedOutType) != null)) {
      return outerAnchorPosition;
    }

    return _th2FileEditController.screenBoundingBox.center;
  }

  /// Shows [type]'s second-level overlay window, just created: as a
  /// sub-panel of [fromPoppedOutType]'s panel, at [outerAnchorPosition],
  /// where it can be one, or in the drawing area.
  void _showSecondLevelOverlayWindow(
    MPWindowType type, {
    required Offset outerAnchorPosition,
    required MPWindowType? fromPoppedOutType,
  }) {
    final OverlayEntry entry = _overlayWindows[type]!;
    final MPPanelHandle? parent = _subPanelParent(fromPoppedOutType);

    if (parent != null) {
      _subPanelTypes.add(type);
      _poppedOutPanels[type] = MPLocator().mpWindowHost.openSubPanel(
        parent: parent,
        anchorRect: Rect.fromPoints(outerAnchorPosition, outerAnchorPosition),
        builder: (BuildContext context) => _buildPanelContent(type, entry),
        onClosed: () => _onPanelClosed(type),
      );

      return;
    }

    final BuildContext? context = _th2FileEditController
        .getTH2FileWidgetGlobalKey()
        .currentContext;

    if (context == null) {
      throw StateError(
        "The context of the TH2FileWidget is null. Can't create the ${type.name} overlay window in TH2FileEditOverlayWindowController._showSecondLevelOverlayWindow().",
      );
    }

    Overlay.of(context, rootOverlay: true).insert(entry);
  }

  void _hideOverlayWindow(MPWindowType type) {
    if (_isAutoDismissWindowOpen) {
      /// Is there still an auto dismissable overlay window open?
      bool autoDismiss = false;

      for (MPWindowType autoDismissType in autoDismissOverlayWindowTypes) {
        if (_isOverlayWindowShown[autoDismissType]!) {
          autoDismiss = true;
          break;
        }
      }
      _isAutoDismissWindowOpen = autoDismiss;
    }

    if (_secondLevelOptionOpenedOverlayWindow == type) {
      _secondLevelOptionOpenedOverlayWindow = null;
    }

    /// Track whether this call is actually closing an open overlay so that
    /// we only restore focus to the canvas when a real overlay was dismissed.
    final bool wasOpen = _overlayWindows.containsKey(type);

    _removeOverlayWindowView(type);
    if (type == MPWindowType.optionChoices) {
      _th2FileEditController.optionEditController.clearCurrentOptionType();
    }
    if (type == MPWindowType.defaultOptions) {
      _th2FileEditController.optionEditController.exitDefaultOptionsMode();
    }
    _overlayWindows.remove(type);
    if (_activeWindow == type) {
      _activeWindow = _overlayWindows.isEmpty
          ? MPWindowType.mainTH2FileEditWindow
          : _overlayWindows.keys.last;
    }

    if (((type == MPWindowType.multipleElementsClicked) ||
            (type == MPWindowType.multipleEndControlPointsClicked)) &&
        (!_th2FileEditController
            .selectionController
            .multipleClickedSemaphore
            .isCompleted)) {
      _th2FileEditController.selectionController.multipleClickedSemaphore
          .complete();
    }

    if (type == MPWindowType.plaTypes) {
      _currentPLATypeShown = null;
    }

    /// Only restore focus to the canvas when an overlay was actually open.
    /// Without this guard, clearOverlayWindows() would steal focus to this
    /// controller's canvas on every MPWindowType iteration, even when no
    /// overlays were open — breaking keyboard delivery to the incoming tab.
    if (wasOpen && (_activeWindow == MPWindowType.mainTH2FileEditWindow)) {
      _th2FileEditController.th2FileFocusNode.requestFocus();
    }

    _openers.remove(type);
    _hideOverlayWindowsOpenedFrom(type);
  }

  @action
  void setShowOverlayWindow(
    MPWindowType type,
    bool show, {
    Offset? outerAnchorPosition,
    MPWidgetPositionType? innerAnchorType,
  }) {
    if (_isOverlayWindowShown[type] == show && outerAnchorPosition == null) {
      return;
    }

    if (show) {
      final Set<MPWindowType> mutuallyExclusiveTypes =
          _getMutuallyExclusiveOverlayWindowTypes(type);

      for (final MPWindowType exclusiveType in mutuallyExclusiveTypes) {
        if (_isOverlayWindowShown[exclusiveType]!) {
          setShowOverlayWindow(exclusiveType, false);
        }
      }
    }

    _isOverlayWindowShown[type] = show;

    if (type == MPWindowType.defaultOptions) {
      _isDefaultOptionsWindowShown = show;
    }

    if ((type == MPWindowType.scrapOptions) && !show) {
      _th2FileEditController.optionEditController.setOptionsScrapMPID(-1);
    }

    if (type == MPWindowType.changeImage) {
      _isChangeImageWindowShown = show;
    }

    if (show) {
      _showOverlayWindow(
        type,
        outerAnchorPosition: outerAnchorPosition,
        innerAnchorType: innerAnchorType,
      );
    } else {
      _hideOverlayWindow(type);
    }
  }

  @action
  void closeAutoDismissOverlayWindows() {
    for (MPWindowType type in autoDismissOverlayWindowTypes) {
      if (_isOverlayWindowShown[type]!) {
        setShowOverlayWindow(type, false);
      }
    }
  }

  /// Whether an overlay window that a click on the canvas closes is shown in
  /// the drawing area, not popped out.
  bool get isOptionWindowOpenInDrawingArea => autoDismissOverlayWindowTypes.any(
    (MPWindowType type) => _isOverlayWindowShown[type]! && !isPoppedOut(type),
  );

  /// Closes the option windows on Esc, with [panelType], the popped-out
  /// overlay window Esc was pressed in, if any. Returns false when there was
  /// nothing to close, or in a state that keeps them open, such as an image
  /// operation: Esc then goes to the state.
  bool closeOverlayWindowsOnEscape({MPWindowType? panelType}) {
    final bool isPanelShown =
        (panelType != null) && getIsOverlayWindowShown(panelType);

    if ((!_isAutoDismissWindowOpen && !isPanelShown) ||
        _th2FileEditController
            .stateController
            .state
            .keepOverlayOpenOnCanvasClick) {
      return false;
    }

    closeAutoDismissOverlayWindows();
    if (isPanelShown) {
      setShowOverlayWindow(panelType, false);
    }

    return true;
  }

  Offset getPositionFromSelectedElements() {
    if (_th2FileEditController
        .selectionController
        .mpSelectedElementsLogical
        .isEmpty) {
      return _th2FileEditController.screenBoundingBox.center;
    } else {
      final Rect selectedElementsBoundingBoxOnCanvas = _th2FileEditController
          .selectionController
          .getSelectionHandlesBoundingBox();
      final Offset selectedElementsCenterOnScreen =
          _th2FileEditController.offsetCanvasToScreen(
            selectedElementsBoundingBoxOnCanvas.centerRight,
          ) +
          Offset(mpOverlayWindowOuterAnchorMargin, 0);

      return selectedElementsCenterOnScreen;
    }
  }

  Offset getPositionFromClickedElements() {
    if (_th2FileEditController.selectionController.clickedElements.isEmpty) {
      return _th2FileEditController.screenBoundingBox.center;
    } else {
      final Rect clickedElementsBoundingBoxOnCanvas = _th2FileEditController
          .selectionController
          .getSelectedElementsBoundingBoxOnCanvas();
      final Offset clickedElementsCenterOnScreen = _th2FileEditController
          .offsetCanvasToScreen(clickedElementsBoundingBoxOnCanvas.center);

      return clickedElementsCenterOnScreen;
    }
  }

  @action
  void clearOverlayWindows({Set<MPWindowType> except = const {}}) {
    for (final MPWindowType type in MPWindowType.values) {
      if (!except.contains(type)) {
        setShowOverlayWindow(type, false);
      }
    }
  }

  /// Closes every overlay window opened over the drawing area. Called when
  /// the user clicks anywhere in the page outside the drawing area.
  void performCloseOverlayWindowsOnOutsideClick() {
    if (_overlayWindows.isEmpty) {
      return;
    }

    if (getIsOverlayWindowShown(MPWindowType.changeImage) &&
        _th2FileEditController
            .stateController
            .state
            .keepOverlayOpenOnCanvasClick) {
      _th2FileEditController.stateController.clearImageOperationState();
    }

    clearOverlayWindows();
  }

  /// [fromPoppedOutType]: as in [showOptionChoicesOverlayWindow].
  @action
  void performToggleShowPLATypeOverlayWindow({
    required Offset outerAnchorPosition,
    required THElementType elementType,
    required String? selectedPLAType,
    MPWindowType? fromPoppedOutType,
    MPWindowType? openerType,
  }) {
    if (elementType == _currentPLATypeShown) {
      _currentPLATypeShown = null;
      setShowOverlayWindow(MPWindowType.plaTypes, false);
    } else {
      _currentPLATypeShown = elementType;
      showPLATypeOverlayWindow(
        outerAnchorPosition: outerAnchorPosition,
        elementType: elementType,
        selectedPLAType: selectedPLAType,
        fromPoppedOutType: fromPoppedOutType,
        openerType: openerType,
      );
    }
  }

  /// [fromPoppedOutType]: as in [showOptionChoicesOverlayWindow].
  @action
  void showPLATypeOverlayWindow({
    required Offset outerAnchorPosition,
    required THElementType elementType,
    required String? selectedPLAType,
    MPWindowType? fromPoppedOutType,
    MPWindowType? openerType,
  }) {
    const MPWindowType overlayWindowType = MPWindowType.plaTypes;

    if (isPoppedOut(overlayWindowType)) {
      /// The types of another element replace the popped-out ones.
      _removeOverlayWindowView(overlayWindowType);
    }

    if (_overlayWindows.containsKey(overlayWindowType)) {
      _overlayWindows.remove(overlayWindowType);
    }

    _overlayWindows[overlayWindowType] =
        MPOverlayWindowFactory.createPLATypeOptions(
          th2FileEditController: _th2FileEditController,
          outerAnchorPosition: _secondLevelAnchor(
            outerAnchorPosition,
            fromPoppedOutType,
          ),
          elementType: elementType,
          selectedPLAType: selectedPLAType,
        );

    _activeWindow = overlayWindowType;
    _isAutoDismissWindowOpen = true;
    _isOverlayWindowShown[overlayWindowType] = true;
    _setOpener(overlayWindowType, openerType ?? fromPoppedOutType);

    _showSecondLevelOverlayWindow(
      overlayWindowType,
      outerAnchorPosition: outerAnchorPosition,
      fromPoppedOutType: fromPoppedOutType,
    );
  }

  void performShowScrapOptionsOverlayWindow({
    required int scrapMPID,
    required Offset outerAnchorPosition,
    required MPWidgetPositionType innerAnchorType,
  }) {
    if (_isOverlayWindowShown[MPWindowType.scrapOptions]!) {
      setShowOverlayWindow(MPWindowType.scrapOptions, false);
    }
    _th2FileEditController.optionEditController.setOptionsScrapMPID(scrapMPID);
    _th2FileEditController.optionEditController.updateElementOptionMapByMPID(
      scrapMPID,
    );
    setShowOverlayWindow(
      MPWindowType.scrapOptions,
      true,
      outerAnchorPosition: outerAnchorPosition,
      innerAnchorType: innerAnchorType,
    );
  }

  void perfomToggleLineSegmentOptionsOverlayWindow() {
    if (_th2FileEditController
        .selectionController
        .selectedEndControlPoints
        .isEmpty) {
      return;
    }

    final bool shouldShowLineSegmentOptions =
        !_isOverlayWindowShown[MPWindowType.lineSegmentOptions]!;

    if (shouldShowLineSegmentOptions) {
      _th2FileEditController.optionEditController
          .updateElementOptionMapForLineSegments();
    }

    setShowOverlayWindow(
      MPWindowType.lineSegmentOptions,
      shouldShowLineSegmentOptions,
    );
  }

  /// [fromPoppedOutType] and [openerType]: as in
  /// [showOptionChoicesOverlayWindow].
  @action
  void perfomToggleLineSegmentTypeOptionsOverlayWindow({
    required Offset outerAnchorPosition,
    MPWindowType? fromPoppedOutType,
    MPWindowType? openerType,
  }) {
    const MPWindowType overlayWindowType = MPWindowType.lineSegmentTypes;

    if (_isOverlayWindowShown[overlayWindowType]!) {
      setShowOverlayWindow(overlayWindowType, false);

      return;
    }

    /// The factory closes the other second-level window first.
    _overlayWindows[overlayWindowType] =
        MPOverlayWindowFactory.createOverlayWindow(
          th2FileEditController: _th2FileEditController,
          outerAnchorPosition: _secondLevelAnchor(
            outerAnchorPosition,
            fromPoppedOutType,
          ),
          type: overlayWindowType,
        );
    _activeWindow = overlayWindowType;
    _isAutoDismissWindowOpen = true;
    _isOverlayWindowShown[overlayWindowType] = true;
    _setOpener(overlayWindowType, openerType ?? fromPoppedOutType);

    _showSecondLevelOverlayWindow(
      overlayWindowType,
      outerAnchorPosition: outerAnchorPosition,
      fromPoppedOutType: fromPoppedOutType,
    );
  }

  bool getIsOverlayWindowShown(MPWindowType type) {
    return _isOverlayWindowShown[type] ?? false;
  }
}
