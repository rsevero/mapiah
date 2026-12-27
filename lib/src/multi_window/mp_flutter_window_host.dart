// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:async';
import 'dart:ui' show Offset, Rect, Size, ViewFocusEvent;

import 'package:flutter/foundation.dart'
    show ChangeNotifier, TargetPlatform, VoidCallback, defaultTargetPlatform;
import 'package:flutter/src/widgets/_window_linux.dart'
    show DialogWindowControllerLinux, PopupWindowControllerLinux;
import 'package:flutter/src/widgets/_window_macos.dart'
    show BaseWindowControllerMacOS, DialogWindowControllerMacOS;
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:flutter/src/widgets/_window_win32.dart';
import 'package:flutter/widgets.dart'
    show
        BoxConstraints,
        GlobalKey,
        NavigatorState,
        ValueChanged,
        WidgetBuilder,
        WidgetsBinding,
        WidgetsBindingObserver;
import 'package:flutter/src/widgets/_window.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_window_title.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/multi_window/mp_gtk_panel_frame.dart';
import 'package:mapiah/src/multi_window/mp_gtk_panel_parent.dart';
import 'package:mapiah/src/multi_window/mp_gtk_popup_visibility.dart';
import 'package:mapiah/src/multi_window/mp_gtk_window_closer.dart';
import 'package:mapiah/src/multi_window/mp_macos_panel_placer.dart';
import 'package:mapiah/src/multi_window/mp_multi_window_aux.dart';
import 'package:mapiah/src/multi_window/mp_win32_panel_frame.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mobx/mobx.dart';

/// Creates the native window of a secondary window. Tests give a fake one.
typedef MPWindowControllerFactory = WindowController Function({
  required Size size,
  String? title,
  required WindowControllerDelegate delegate,
});

WindowController _mpCreateWindowController({
  required Size size,
  String? title,
  required WindowControllerDelegate delegate,
}) => WindowController(
  size: MPMultiWindowAux.windowConstraints.constrain(size),
  constraints: MPMultiWindowAux.windowConstraints,
  title: title,
  delegate: delegate,
);

/// Creates the native window of a dialog panel. Tests give a fake one.
typedef MPDialogControllerFactory = DialogWindowController Function({
  required Size size,
  String? title,
  required DialogWindowControllerDelegate delegate,
});

/// Creates the native window of a satellite panel, which fits its content
/// when `size` is null. Tests give a fake one.
typedef MPSatelliteControllerFactory = SatelliteWindowController Function({
  required BaseWindowController parent,
  required WindowPositioner initialPositioner,
  Rect? initialAnchorRect,
  required Size? size,
  String? title,
  required SatelliteWindowControllerDelegate delegate,
});

/// Creates the native window of a popup sub-panel. Tests give a fake one.
typedef MPPopupControllerFactory = PopupWindowController Function({
  required BaseWindowController parent,
  required Rect anchorRect,
  required WindowPositioner positioner,
  required BoxConstraints constraints,
  required PopupWindowControllerDelegate delegate,
});

/// Takes the system's title bar off a panel's window, or returns null when it
/// keeps it. Tests give a fake one.
typedef MPPanelFrameFactory = MPPanelFrame? Function(
  BaseWindowController controller,
);

/// Tells the system that a panel belongs to its owner's window. Tests give a
/// fake one.
typedef MPPanelParentSetter = void Function({
  required BaseWindowController panel,
  required BaseWindowController parent,
});

/// Hides or shows a popup's window, keeping its content. Tests give a fake one.
typedef MPPopupVisibilitySetter = void Function(
  PopupWindowController popup, {
  required bool isVisible,
});

/// Destroys a window, unless it already is. Tests give one that records it.
typedef MPWindowDestroyer = void Function(BaseWindowController controller);

MPPanelFrame? _mpTakeTitleBarOff(BaseWindowController controller) =>
    switch (controller) {
      SatelliteWindowControllerWin32() => MPWin32PanelFrame.withoutTitleBar(
        controller.windowHandle,
      ),
      DialogWindowControllerLinux() => MPGtkPanelFrame.withoutTitleBar(
        controller,
      ),
      DialogWindowControllerMacOS() => MPMacOSPanelFrame.withoutTitleBar(
        controller,
      ),
      _ => null,
    };

PopupWindowController _mpCreatePopupController({
  required BaseWindowController parent,
  required Rect anchorRect,
  required WindowPositioner positioner,
  required BoxConstraints constraints,
  required PopupWindowControllerDelegate delegate,
}) {
  final PopupWindowController controller = PopupWindowController(
    parent: parent,
    anchorRect: anchorRect,
    positioner: positioner,
    constraints: constraints,
    delegate: delegate,
  );

  if (controller is PopupWindowControllerLinux) {
    MPGtkPanelFrame.makeTransparent(controller);
  }

  return controller;
}

/// A modeless dialog window: no parent.
DialogWindowController _mpCreateDialogController({
  required Size size,
  String? title,
  required DialogWindowControllerDelegate delegate,
}) => DialogWindowController(
  size: MPMultiWindowAux.panelConstraints.constrain(size),
  constraints: MPMultiWindowAux.panelConstraints,
  title: title,
  delegate: delegate,
);

SatelliteWindowController _mpCreateSatelliteController({
  required BaseWindowController parent,
  required WindowPositioner initialPositioner,
  Rect? initialAnchorRect,
  required Size? size,
  String? title,
  required SatelliteWindowControllerDelegate delegate,
}) => (size == null)
    ? SatelliteWindowController.shrinkWrap(
        parent: parent,
        initialPositioner: initialPositioner,
        initialAnchorRect: initialAnchorRect,

        /// Its size follows its content's, as when a choice shows a text
        /// field: Flutter stops doing it in a window the user can resize.
        resizable: false,
        title: title,
        delegate: delegate,
      )
    : SatelliteWindowController(
        parent: parent,
        initialPositioner: initialPositioner,
        initialAnchorRect: initialAnchorRect,
        size: size,
        title: title,
        delegate: delegate,
      );

/// The kinds of native window a panel can be (phase 3A, steps 7A to 7F):
/// a modeless dialog window, on every platform, a satellite window, only on
/// Windows so far, or a popup, a sub-panel on Linux (step 7C2).
enum MPPanelKind { dialog, satellite, popup }

/// A panel shown by [MPFlutterWindowHost] in a native window of its own,
/// next to its [owner] workspace window.
class MPFlutterPanel implements MPPanelHandle {
  final MPFlutterWindowHost host;
  final int panelID;
  final MPWorkspaceWindowController owner;
  final MPPanelKind kind;
  final BaseWindowController controller;

  /// The panel this one is a sub-panel of (step 7C2), or null.
  final MPFlutterPanel? parentPanel;

  /// Whether the window always has its content's size: a sub-panel's.
  bool get isContentSized => parentPanel != null;
  final WidgetBuilder builder;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Whether the system had it as its active window at its last change.
  bool wasActivated = false;

  /// What listens to [controller].
  void onControllerChanged() => host._onPanelChanged(this);

  /// Called once if the panel goes away by itself; see
  /// [MPWindowHost.openPanel].
  VoidCallback? onClosed;

  /// The frame of a window without the system's title bar; null for one that
  /// has it, and for the sub-panels of Linux and macOS, which nothing moves.
  final MPPanelFrame? frame;

  /// Told the content's size, for a window that Flutter can't fit to its
  /// content: a sub-panel on macOS. Null for the others.
  final ValueChanged<Size>? onContentSize;

  MPFlutterPanel({
    required this.host,
    required this.panelID,
    required this.owner,
    required this.kind,
    required this.controller,
    required this.builder,
    this.parentPanel,
    this.frame,
    this.onContentSize,
    this.onClosed,
  });

  /// Not a sub-panel, which is attached to its panel and moves with it.
  @override
  bool get isMovedByContent => (frame != null) && (parentPanel == null);

  @override
  void startMove() {
    if (isMovedByContent) {
      frame?.startMove();
    }
  }

  @override
  void move() {
    if (isMovedByContent && !controller.isDestroyed) {
      frame?.move();
    }
  }

  @override
  void close() {
    onClosed = null;
    host.closePanel(this);
  }
}

/// Keeps a popped-out overlay window on the screen: moved into it, or, when
/// it is larger than it, resized.
const WindowPositionerConstraintAdjustment _satelliteConstraintAdjustment =
    WindowPositionerConstraintAdjustment(
      slideX: true,
      slideY: true,
      resizeX: true,
      resizeY: true,
    );

/// A window shown by [MPFlutterWindowHost]: the model's window and the
/// native window that shows it.
class MPFlutterWindow {
  final MPWorkspaceWindowController window;
  final WindowController controller;

  const MPFlutterWindow({required this.window, required this.controller});
}

/// What the host keeps up for a shown window: its activation listener and
/// its title reaction.
class _MPWindowWatch {
  final VoidCallback onControllerChanged;
  bool wasActivated;
  ReactionDisposer? disposeTitle;

  _MPWindowWatch({
    required this.onControllerChanged,
    required this.wasActivated,
  });
}

/// The Mapiah Multiwindow build's host: each of the model's windows is a
/// native window, a [WindowController] of Flutter's multi-window API. See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
///
/// `MPMultiWindowRoot` listens to it to render the windows it shows.
class MPFlutterWindowHost extends ChangeNotifier
    with WidgetsBindingObserver
    implements MPWindowHost {
  final Map<int, MPFlutterWindow> _windows = <int, MPFlutterWindow>{};

  final Map<int, _MPWindowWatch> _watches = <int, _MPWindowWatch>{};

  /// Whether the windows' titles follow their active files: from the first
  /// [updateTitle], the main window page's first build, once the localized
  /// strings are known.
  bool _areTitlesFollowed = false;

  final MPWindowControllerFactory _createController;
  final MPDialogControllerFactory _createDialog;
  final MPSatelliteControllerFactory _createSatellite;
  final MPPopupControllerFactory _createPopup;
  final MPPanelFrameFactory _takeTitleBarOff;
  final MPPanelPlacer _macOSPlacer;
  final MPPanelParentSetter _setGtkParent;
  final MPPopupVisibilitySetter _setPopupVisible;
  final MPWindowDestroyer _destroyWindow;

  /// The popups hidden while another program, or another Mapiah window, is
  /// the active one.
  final Set<int> _hiddenPopupIDs = <int>{};
  Timer? _popupHideTimer;

  final Map<int, MPFlutterPanel> _panels = <int, MPFlutterPanel>{};
  int _nextPanelID = 1;

  MPFlutterWindowHost({
    MPWindowControllerFactory? createController,
    MPDialogControllerFactory? createDialog,
    MPSatelliteControllerFactory? createSatellite,
    MPPopupControllerFactory? createPopup,
    MPPanelFrameFactory? takeTitleBarOff,
    MPPanelPlacer macOSPlacer = const MPMacOSPanelPlacer(),
    MPPanelParentSetter setGtkParent = MPGtkPanelParent.setParent,
    MPPopupVisibilitySetter setPopupVisible = MPGtkPopupVisibility.setVisible,
    MPWindowDestroyer destroyWindow = MPGtkWindowCloser.destroy,
  }) : _createController = createController ?? _mpCreateWindowController,
       _createDialog = createDialog ?? _mpCreateDialogController,
       _createSatellite = createSatellite ?? _mpCreateSatelliteController,
       _createPopup = createPopup ?? _mpCreatePopupController,
       _takeTitleBarOff = takeTitleBarOff ?? _mpTakeTitleBarOff,
       _macOSPlacer = macOSPlacer,
       _setGtkParent = setGtkParent,
       _setPopupVisible = setPopupVisible,
       _destroyWindow = destroyWindow;

  /// The panels shown, in the order they were opened.
  List<MPFlutterPanel> get panels =>
      List<MPFlutterPanel>.unmodifiable(_panels.values);

  /// Whether a panel can be a satellite window: Flutter implements them
  /// only on Windows so far (Flutter 3.50.3).
  bool get supportsSatellitePanels =>
      defaultTargetPlatform == TargetPlatform.windows;

  /// Whether the runner places the panels' windows, which Flutter opens
  /// anywhere: on macOS. Wayland lets no one do it.
  bool get _placesPanels => defaultTargetPlatform == TargetPlatform.macOS;

  @override
  bool get supportsDetachedPanels => true;

  /// A satellite window on Windows, a modeless dialog window elsewhere, at
  /// [anchorRect] on Windows and macOS.
  @override
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) => _openPanel(
    owner: owner,
    kind: supportsSatellitePanels ? MPPanelKind.satellite : MPPanelKind.dialog,
    title: title,
    size: size,
    anchorRect: anchorRect,
    builder: builder,
    onClosed: onClosed,
  );

  MPFlutterPanel _openPanel({
    required MPWorkspaceWindowController owner,
    required MPPanelKind kind,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    VoidCallback? onClosed,
  }) {
    final int panelID = _nextPanelID++;
    final BaseWindowController controller = switch (kind) {
      MPPanelKind.dialog => _createDialog(
        size: size,
        title: title,
        delegate: _MPDialogPanelDelegate(host: this, panelID: panelID),
      ),
      MPPanelKind.satellite => _createSatellite(
        parent: _windows[owner.windowID]!.controller,

        /// At [anchorRect], where the overlay window was; without one, to
        /// the right of the owner window.
        initialPositioner: (anchorRect == null)
            ? const WindowPositioner(
                parentAnchor: WindowPositionerAnchor.right,
                childAnchor: WindowPositionerAnchor.left,
                constraintAdjustment: _satelliteConstraintAdjustment,
              )
            : const WindowPositioner(
                parentAnchor: WindowPositionerAnchor.topLeft,
                childAnchor: WindowPositionerAnchor.topLeft,
                constraintAdjustment: _satelliteConstraintAdjustment,
              ),
        initialAnchorRect: anchorRect,
        size: size,
        title: title,
        delegate: _MPSatellitePanelDelegate(host: this, panelID: panelID),
      ),
      MPPanelKind.popup => throw ArgumentError.value(
        kind,
        'kind',
        'A popup is only a sub-panel: see openSubPanel.',
      ),
    };

    if (defaultTargetPlatform == TargetPlatform.linux) {
      _setGtkParent(
        panel: controller,
        parent: _windows[owner.windowID]!.controller,
      );
    }

    if (_placesPanels && (anchorRect != null)) {
      _macOSPlacer.placePanel(
        panel: controller,
        parent: _windows[owner.windowID]!.controller,
        topLeft: anchorRect.topLeft,
      );
    }

    return _addPanel(
      MPFlutterPanel(
        host: this,
        panelID: panelID,
        owner: owner,
        kind: kind,
        controller: controller,
        frame: _takeTitleBarOff(controller),
        builder: builder,
        onClosed: onClosed,
      ),
    );
  }

  MPFlutterPanel _addPanel(MPFlutterPanel panel) {
    _panels[panel.panelID] = panel;

    if (panel.kind == MPPanelKind.dialog) {
      panel.controller.addListener(panel.onControllerChanged);
    }

    notifyListeners();

    return panel;
  }

  /// A panel the system activates makes its owner the active window, so the
  /// menu bar of macOS acts on the file the panel belongs to.
  void _onPanelChanged(MPFlutterPanel panel) {
    if (panel.controller.isDestroyed) {
      return;
    }

    final BaseWindowController controller = panel.controller;
    final bool isActivated =
        (controller is DialogWindowController) && controller.isActivated;

    if (isActivated && !panel.wasActivated) {
      MPLocator().mpGeneralController.setActiveWindow(panel.owner);
    }

    panel.wasActivated = isActivated;
    _updatePopupsVisibility();
  }

  /// Keeps the popups, sub-panels on Linux, visible only while a window of
  /// their group is active: their workspace window or one of its panels.
  /// The desktop keeps a popup in front of every program's windows, also of
  /// those that cover the window it belongs to. Hidden, not closed: its
  /// content, such as a value being typed, comes back with it.
  void _updatePopupsVisibility() {
    bool isAnyToHide = false;

    for (final MPFlutterPanel panel in panels) {
      final BaseWindowController controller = panel.controller;

      if ((controller is! PopupWindowController) || controller.isDestroyed) {
        continue;
      }

      final bool isHidden = _hiddenPopupIDs.contains(panel.panelID);

      if (_isGroupActive(panel.owner)) {
        if (isHidden) {
          _hiddenPopupIDs.remove(panel.panelID);
          _setPopupVisible(controller, isVisible: true);
        }
      } else if (!isHidden) {
        isAnyToHide = true;
      }
    }

    _popupHideTimer?.cancel();
    _popupHideTimer = isAnyToHide
        ? Timer(mpPopupHideDelay, _hidePopupsOfInactiveGroups)
        : null;
  }

  void _hidePopupsOfInactiveGroups() {
    _popupHideTimer = null;

    for (final MPFlutterPanel panel in panels) {
      final BaseWindowController controller = panel.controller;

      if ((controller is PopupWindowController) &&
          !controller.isDestroyed &&
          !_isGroupActive(panel.owner) &&
          _hiddenPopupIDs.add(panel.panelID)) {
        _setPopupVisible(controller, isVisible: false);
      }
    }
  }

  /// Whether the system has [owner]'s window or one of its panels as its
  /// active window. A popup is never the active one: its panel stays so.
  bool _isGroupActive(MPWorkspaceWindowController owner) {
    final WindowController? ownerController =
        _windows[owner.windowID]?.controller;

    if ((ownerController != null) &&
        !ownerController.isDestroyed &&
        ownerController.isActivated) {
      return true;
    }

    for (final MPFlutterPanel panel in panels) {
      final BaseWindowController controller = panel.controller;

      if ((panel.owner == owner) &&
          (controller is DialogWindowController) &&
          !controller.isDestroyed &&
          controller.isActivated) {
        return true;
      }
    }

    return false;
  }

  @override
  bool get supportsSubPanels => true;

  /// A window attached to [parent], next to the clicked row: without a title
  /// bar, it can't be moved by itself, and follows [parent]. A satellite
  /// window on Windows, a child dialog window on macOS, and a popup on Linux,
  /// which closes on a click outside it. It fits its content.
  ///
  /// Not a popup on macOS: Flutter's popups never take the keyboard there, so
  /// no option value could be typed in one.
  @override
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    final MPFlutterPanel parentPanel = parent as MPFlutterPanel;
    final int panelID = _nextPanelID++;

    /// The sub-panel's left edge's middle at the anchor's center: the
    /// clicked row's edge, as the second-level window opens in the drawing
    /// area.
    const WindowPositioner positioner = WindowPositioner(
      parentAnchor: WindowPositionerAnchor.center,
      childAnchor: WindowPositionerAnchor.left,
      constraintAdjustment: _satelliteConstraintAdjustment,
    );
    final MPPanelKind kind = supportsSatellitePanels
        ? MPPanelKind.satellite
        : (_placesPanels ? MPPanelKind.dialog : MPPanelKind.popup);
    final BaseWindowController controller = switch (kind) {
      MPPanelKind.satellite => _createSatellite(
        parent: parentPanel.controller,
        initialPositioner: positioner,
        initialAnchorRect: anchorRect,
        size: null,
        title: '',
        delegate: _MPSatellitePanelDelegate(host: this, panelID: panelID),
      ),
      MPPanelKind.dialog => _createDialog(
        size: mpSubPanelMaxSize,
        title: '',
        delegate: _MPDialogPanelDelegate(host: this, panelID: panelID),
      ),
      MPPanelKind.popup => _createPopup(
        parent: parentPanel.controller,
        anchorRect: anchorRect,
        positioner: positioner,
        constraints: BoxConstraints.loose(mpSubPanelMaxSize),
        delegate: _MPPopupPanelDelegate(host: this, panelID: panelID),
      ),
    };

    if (kind == MPPanelKind.dialog) {
      _macOSPlacer.hideSubPanel(controller);
    }

    return _addPanel(
      MPFlutterPanel(
        host: this,
        panelID: panelID,
        owner: parentPanel.owner,
        kind: kind,
        controller: controller,
        frame: (kind == MPPanelKind.satellite)
            ? _takeTitleBarOff(controller)
            : null,
        builder: builder,
        parentPanel: parentPanel,
        onContentSize: (kind == MPPanelKind.dialog)
            ? (Size size) => _fitSubPanel(
                controller: controller,
                parent: parentPanel.controller,
                anchor: anchorRect.center,
                size: size,
              )
            : null,
        onClosed: onClosed,
      ),
    );
  }

  void _fitSubPanel({
    required BaseWindowController controller,
    required BaseWindowController parent,
    required Offset anchor,
    required Size size,
  }) {
    if (controller.isDestroyed || parent.isDestroyed) {
      return;
    }

    _macOSPlacer.fitSubPanel(
      panel: controller,
      parent: parent,
      anchor: anchor,
      size: size,
    );
  }

  /// Closes [panel] and its native window, calling its `onClosed` unless
  /// it was closed through [MPFlutterPanel.close].
  void closePanel(MPFlutterPanel panel) {
    _forgetPanel(panel.panelID);

    _destroyWindow(panel.controller);
  }

  /// The panel shown in [controller]'s window, if any: for a panel's own
  /// widgets, which know their window from `WindowScope`.
  MPFlutterPanel? panelShownIn(BaseWindowController controller) {
    for (final MPFlutterPanel panel in panels) {
      if (panel.controller == controller) {
        return panel;
      }
    }

    return null;
  }

  /// Closes the panel shown in [controller]'s window, if any: for a
  /// panel's own close button.
  void closePanelShownIn(BaseWindowController controller) {
    final MPFlutterPanel? panel = panelShownIn(controller);

    if (panel != null) {
      closePanel(panel);
    }
  }

  void _forgetPanel(int panelID) {
    final MPFlutterPanel? panel = _panels[panelID];

    if (panel == null) {
      return;
    }

    /// Its sub-panels go first, as a child window can't outlive its parent.
    for (final MPFlutterPanel subPanel in panels) {
      if (subPanel.parentPanel == panel) {
        closePanel(subPanel);
      }
    }

    _panels.remove(panelID);
    _hiddenPopupIDs.remove(panelID);

    if (panel.kind == MPPanelKind.dialog) {
      panel.controller.removeListener(panel.onControllerChanged);
    }

    final VoidCallback? onClosed = panel.onClosed;

    panel.onClosed = null;
    notifyListeners();
    onClosed?.call();
  }

  /// Closes [owner]'s panels: a modeless dialog window has no parent to
  /// take it along when [owner] closes.
  void _closePanelsOf(MPWorkspaceWindowController owner) {
    for (final MPFlutterPanel panel in panels) {
      if (panel.owner == owner) {
        closePanel(panel);
      }
    }
  }

  /// The panels and the secondary windows, in the order to destroy them when
  /// the application closes: the last panel opened goes first, as a
  /// sub-panel's window can't outlive its panel's.
  List<BaseWindowController> get controllersToCloseOnExit =>
      <BaseWindowController>[
        for (final MPFlutterPanel panel in panels.reversed) panel.controller,
        for (final MPFlutterWindow shown in windows)
          if (!shown.window.isMainWindow) shown.controller,
      ];

  /// The windows shown, in the order they were opened.
  List<MPFlutterWindow> get windows =>
      List<MPFlutterWindow>.unmodifiable(_windows.values);

  /// Shows [window], the main window, in [controller], created at startup.
  void addMainWindow(
    MPWorkspaceWindowController window,
    WindowController controller,
  ) {
    WidgetsBinding.instance.addObserver(this);
    _show(window, controller);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// On macOS a [WindowController] doesn't report that its window was activated
  /// or deactivated (Flutter 3.50.4): only the focus of its view tells it.
  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    for (final MPFlutterWindow shown in windows) {
      _onControllerChanged(shown.window);
    }
  }

  void _show(MPWorkspaceWindowController window, WindowController controller) {
    _windows[window.windowID] = MPFlutterWindow(
      window: window,
      controller: controller,
    );

    final _MPWindowWatch watch = _MPWindowWatch(
      onControllerChanged: () => _onControllerChanged(window),
      wasActivated: controller.isActivated,
    );

    _watches[window.windowID] = watch;
    controller.addListener(watch.onControllerChanged);

    if (_areTitlesFollowed) {
      _followTitle(window);
    }

    notifyListeners();
  }

  /// A window the system activates becomes the active window, with its tab
  /// focused, so the next key acts on it (decision 7).
  void _onControllerChanged(MPWorkspaceWindowController window) {
    final MPFlutterWindow? shown = _windows[window.windowID];
    final _MPWindowWatch? watch = _watches[window.windowID];

    /// A window also reports its own end, after which it can't be asked
    /// whether it is activated. The main one is still shown here then.
    if ((shown == null) || (watch == null) || shown.controller.isDestroyed) {
      return;
    }

    final bool isActivated = shown.controller.isActivated;

    if (isActivated && !watch.wasActivated) {
      MPLocator().mpGeneralController.setActiveWindow(window);
      window.requestTabFocus();
    }

    watch.wasActivated = isActivated;
    window.isActivatedBySystem.value = isActivated;
    _updatePopupsVisibility();
  }

  /// Keeps [window]'s title on its active file (decision 8).
  void _followTitle(MPWorkspaceWindowController window) {
    final _MPWindowWatch? watch = _watches[window.windowID];

    if ((watch == null) || (watch.disposeTitle != null)) {
      return;
    }

    watch.disposeTitle = reaction<MPWindowTitleState>(
      (_) => MPWindowTitleAux.stateOf(window),
      (MPWindowTitleState _) => _updateTitle(window),
      fireImmediately: true,
    );
  }

  void _updateTitle(MPWorkspaceWindowController window) {
    final WindowController? controller = _windows[window.windowID]?.controller;

    if ((controller == null) || controller.isDestroyed) {
      return;
    }

    controller.setTitle(MPWindowTitleAux.multiWindowTitleFor(window));

    final Object nativeWindow = controller;

    if (nativeWindow is BaseWindowControllerMacOS) {
      MPDesktopAux.setDocumentEdited(
        isEdited: MPWindowTitleAux.stateOf(window).hasUnsavedFiles,
        windowAddress: nativeWindow.windowHandle.address,
      );
    }
  }

  @override
  bool get supportsMultipleWindows => true;

  /// Shows [window] in a new native window, [size] or the size of the
  /// active window, titled as the Multiwindow build. Closing it closes its
  /// tabs, asking about unsaved files; _Cancel_ keeps it.
  @override
  Future<void> openWindow(MPWorkspaceWindowController window, {Size? size}) {
    final WindowController controller = _createController(
      size: size ?? _activeWindowSize(),
      title: _areTitlesFollowed
          ? MPWindowTitleAux.multiWindowTitleFor(window)
          : MPLocator().appLocalizations.appTitleMultiWindow,
      delegate: _MPSecondaryWindowDelegate(host: this, window: window),
    );

    _show(window, controller);

    return Future<void>.value();
  }

  /// The size of the active window, or of the main one when it isn't shown,
  /// or the default size.
  Size _activeWindowSize() {
    final MPLocator locator = MPLocator();

    return (_windows[locator.mpGeneralController.activeWindow.windowID] ??
                _windows[locator.mpGeneralController.mainWindow.windowID])
            ?.controller
            .contentSize ??
        mpMultiWindowMainWindowSize;
  }

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {
    final WindowController? controller = _windows[window.windowID]?.controller;

    controller?.setFullscreen(!controller.isFullscreen);
  }

  /// The first call, from the main window page's first build, tells that the
  /// localized strings are ready: from then on the titles follow the windows'
  /// files by themselves. Later ones come after a language change.
  ///
  /// The titles are set just after that build: on Windows a native window
  /// tells its listeners of its new title at once, and `Window`, one of them,
  /// can't be marked to rebuild during a build.
  @override
  void updateTitle(MPWorkspaceWindowController window) {
    scheduleMicrotask(() => _setTitles(window));
  }

  void _setTitles(MPWorkspaceWindowController window) {
    if (!_areTitlesFollowed) {
      _areTitlesFollowed = true;

      for (final MPFlutterWindow shown in _windows.values) {
        _followTitle(shown.window);
      }
    }

    _updateTitle(window);
  }

  @override
  void activate(MPWorkspaceWindowController window) {
    _windows[window.windowID]?.controller.activate();
  }

  /// Closes [window]'s native window, unless the system already did.
  @override
  void destroy(MPWorkspaceWindowController window) {
    final MPFlutterWindow? shown = _forget(window);

    if (shown != null) {
      _destroyWindow(shown.controller);
    }
  }

  MPFlutterWindow? _forget(MPWorkspaceWindowController window) {
    _closePanelsOf(window);

    final MPFlutterWindow? shown = _windows.remove(window.windowID);
    final _MPWindowWatch? watch = _watches.remove(window.windowID);

    if (watch != null) {
      shown?.controller.removeListener(watch.onControllerChanged);
      watch.disposeTitle?.call();
    }

    if (shown != null) {
      notifyListeners();
    }

    return shown;
  }
}

/// A secondary window's native window: its close button closes the
/// window's tabs, through the model, which then asks the host to destroy
/// it. The default close isn't called, so _Cancel_ keeps the window.
class _MPSecondaryWindowDelegate with WindowControllerDelegate {
  final MPFlutterWindowHost host;
  final MPWorkspaceWindowController window;

  _MPSecondaryWindowDelegate({required this.host, required this.window});

  @override
  void onWindowCloseRequested(WindowController controller) {
    MPMultiWindowAux.runForWindowEvent(
      () => MPLocator().mpGeneralController.closeWorkspaceWindow(window),
    );
  }

  /// The native window is gone, by the model's request or the system's:
  /// it is no longer shown.
  @override
  void onWindowDestroyed() {
    host._forget(window);
  }
}

/// A dialog panel's native window: its close button (disabled for a
/// modeless dialog, enabled where a platform doesn't disable it) closes it,
/// and the host forgets it once it is gone.
class _MPDialogPanelDelegate with DialogWindowControllerDelegate {
  final MPFlutterWindowHost host;
  final int panelID;

  _MPDialogPanelDelegate({required this.host, required this.panelID});

  @override
  void onWindowCloseRequested(DialogWindowController controller) {
    host._destroyWindow(controller);
  }

  @override
  void onWindowDestroyed() {
    host._forgetPanel(panelID);
  }
}

/// A popup sub-panel's native window: the host forgets it once it is gone,
/// such as after a click outside it.
class _MPPopupPanelDelegate with PopupWindowControllerDelegate {
  final MPFlutterWindowHost host;
  final int panelID;

  _MPPopupPanelDelegate({required this.host, required this.panelID});

  @override
  void onWindowDestroyed() {
    host._forgetPanel(panelID);
  }
}

/// A satellite panel's native window, as [_MPDialogPanelDelegate].
class _MPSatellitePanelDelegate with SatelliteWindowControllerDelegate {
  final MPFlutterWindowHost host;
  final int panelID;

  _MPSatellitePanelDelegate({required this.host, required this.panelID});

  @override
  void onWindowCloseRequested(SatelliteWindowController controller) {
    host._destroyWindow(controller);
  }

  @override
  void onWindowDestroyed() {
    host._forgetPanel(panelID);
  }
}
