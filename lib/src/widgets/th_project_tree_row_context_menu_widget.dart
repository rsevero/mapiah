// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:ui' show ViewFocusEvent, ViewFocusState;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_mac_control_click_widget.dart';
import 'package:mapiah/src/widgets/mp_menu_first_item_focus_widget.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';
import 'package:material_ui/material_ui.dart';

/// Right-click context menu shared by the project tree rows and the file
/// tabs. On macOS, a click with the Control key opens it too.
///
/// The menu contents are computed on each right-click by
/// [menuChildrenBuilder]; an empty result opens no menu. The menu opens after
/// the next frame, at the pointer, only if this is still the latest request
/// for the same row and the builder still returns items, with the items it
/// returns then. It closes when its window loses the focus, as when another
/// window is clicked.
class THProjectTreeRowContextMenuWidget extends StatefulWidget {
  final String rowId;

  final Widget child;

  final List<Widget> Function() menuChildrenBuilder;

  final void Function()? onBeforeOpen;

  /// Called when the menu closes.
  final VoidCallback? onAfterClose;

  /// The menu's look, or null for the theme's.
  final MenuStyle? style;

  const THProjectTreeRowContextMenuWidget({
    super.key,
    required this.rowId,
    required this.child,
    required this.menuChildrenBuilder,
    this.onBeforeOpen,
    this.onAfterClose,
    this.style,
  });

  /// The Reload items for the `.th2` file at [th2FilePath] when it is broken
  /// or failed to load, otherwise none.
  static List<Widget> reloadMenuChildrenIfBrokenOrFailed({
    required String rowId,
    required String th2FilePath,
    required AppLocalizations appLocalizations,
  }) {
    final TH2FileEditController? controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(th2FilePath);
    final bool isBrokenOrFailed =
        (controller != null) &&
        (controller.isBroken || (controller.loadError != null));

    if (!isBrokenOrFailed) {
      return const <Widget>[];
    }

    return <Widget>[
      reloadMenuItem(
        rowId: rowId,
        th2FilePath: th2FilePath,
        appLocalizations: appLocalizations,
      ),
    ];
  }

  /// The Reload entry, which replaces the file's controller with a fresh
  /// load from disk. It never opens or activates a tab.
  static Widget reloadMenuItem({
    required String rowId,
    required String th2FilePath,
    required AppLocalizations appLocalizations,
  }) {
    return MenuItemButton(
      key: ValueKey('THProjectTreeRowContextMenuReload|$rowId'),
      leadingIcon: const Icon(Icons.refresh),
      onPressed: () => unawaited(_reloadTH2File(th2FilePath)),
      child: Text(appLocalizations.th2ElementTreeReload),
    );
  }

  /// Reloads [th2FilePath], asking first if it has unsaved changes; a
  /// failure is logged and shown by the new controller's load-error row.
  static Future<void> _reloadTH2File(String th2FilePath) async {
    try {
      await mpLocator.mpUnsavedChangesGuard.reloadTH2File(th2FilePath);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Reload of $th2FilePath from the project tree failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  State<THProjectTreeRowContextMenuWidget> createState() =>
      _THProjectTreeRowContextMenuWidgetState();
}

class _THProjectTreeRowContextMenuWidgetState
    extends State<THProjectTreeRowContextMenuWidget>
    with WidgetsBindingObserver {
  final MenuController _menuController = MenuController();

  List<Widget> _menuChildren = const <Widget>[];

  int _requestGeneration = 0;

  /// What had the focus when the keyboard opened the menu, to give it back.
  FocusNode? _focusBeforeMenu;

  /// The window of the open menu, watched only on Linux.
  MPWorkspaceWindowController? _watchedWindow;

  /// Flutter's Linux embedder never sends `didChangeViewFocus`, so there the
  /// menu follows its window's activation, and the app's when it has a single
  /// window. Elsewhere they could close the menu before its view loses the
  /// focus, which would give the focus, and the front, back to its window.
  bool get _followsActivation => defaultTargetPlatform == TargetPlatform.linux;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _stopWatchingWindow();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// A menu only closes by itself on a click in its own window, not in
  /// another one.
  @override
  void didChangeViewFocus(ViewFocusEvent event) {
    if ((event.state == ViewFocusState.unfocused) &&
        _menuController.isOpen &&
        (event.viewId == View.of(context).viewId)) {
      _menuController.close();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_followsActivation &&
        (state != AppLifecycleState.resumed) &&
        _menuController.isOpen) {
      _menuController.close();
    }
  }

  void _watchWindow() {
    _stopWatchingWindow();

    if (!_followsActivation) {
      return;
    }

    _watchedWindow = MPWorkspaceWindowScope.maybeOf(context, listen: false)
      ?..isActivatedBySystem.addListener(_onWindowActivationChanged);
  }

  void _stopWatchingWindow() {
    _watchedWindow?.isActivatedBySystem.removeListener(
      _onWindowActivationChanged,
    );
    _watchedWindow = null;
  }

  void _onWindowActivationChanged() {
    final bool isActivated = _watchedWindow?.isActivatedBySystem.value ?? true;

    if (!isActivated && _menuController.isOpen) {
      _menuController.close();
    }
  }

  void _onMenuClosed() {
    _stopWatchingWindow();
    _focusBeforeMenu?.requestFocus();
    _focusBeforeMenu = null;
    widget.onAfterClose?.call();
  }

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      controller: _menuController,
      menuChildren: _menuChildren,
      onClose: _onMenuClosed,
      style: widget.style,
      child: TapRegion(
        onTapInside: _closeOnPress,
        child: MPMacControlClickWidget(
          onControlClick: _openMenuAt,
          child: GestureDetector(
            onSecondaryTapUp: (TapUpDetails details) =>
                _openMenuAt(details.localPosition),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onKeyEvent,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }

  /// The key of the right-click menu, with the focus in the row.
  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if ((event is! KeyDownEvent) ||
        !MPShortcut.openContextMenu.matches(event)) {
      return KeyEventResult.ignored;
    }

    _openMenuAt(
      Offset(mpProjectTreeIndent, context.size?.height ?? 0),
      isFromKeyboard: true,
    );

    return KeyEventResult.handled;
  }

  /// Closes the menu on a press on its own row. [MenuAnchor] only closes it on
  /// a press elsewhere, as it takes the row for a part of the menu.
  void _closeOnPress(PointerDownEvent _) {
    if (_menuController.isOpen) {
      _menuController.close();
    }
  }

  /// Stores the current items and opens the menu after they are built.
  void _openMenuAt(Offset position, {bool isFromKeyboard = false}) {
    widget.onBeforeOpen?.call();
    final List<Widget> menuChildren = widget.menuChildrenBuilder();

    if (menuChildren.isEmpty) {
      return;
    }

    if (_menuController.isOpen) {
      _menuController.close();
    }

    final int generation = ++_requestGeneration;
    final String rowId = widget.rowId;

    setState(() {
      _menuChildren = menuChildren;
    });
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      _openIfStillCurrent(
        generation: generation,
        rowId: rowId,
        position: position,
        isFromKeyboard: isFromKeyboard,
      );
    });
  }

  /// Opens the menu unless the request became stale or the row has nothing
  /// to offer anymore.
  void _openIfStillCurrent({
    required int generation,
    required String rowId,
    required Offset position,
    required bool isFromKeyboard,
  }) {
    final bool isCurrentRequest =
        mounted &&
        (generation == _requestGeneration) &&
        (rowId == widget.rowId);

    if (!isCurrentRequest) {
      return;
    }

    /// Built again, so entries that went stale since the click, as Reload
    /// of a file whose controller was removed, aren't shown.
    final List<Widget> menuChildren = widget.menuChildrenBuilder();

    if (menuChildren.isEmpty) {
      return;
    }

    setState(() {
      _menuChildren = <Widget>[
        if (isFromKeyboard) const MPMenuFirstItemFocusWidget(),
        ...menuChildren,
      ];
    });
    _focusBeforeMenu = isFromKeyboard
        ? FocusManager.instance.primaryFocus
        : null;
    _menuController.open(position: position);
    _watchWindow();
  }
}
