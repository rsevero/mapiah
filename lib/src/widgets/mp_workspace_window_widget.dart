// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_edit_command_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_command_start.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_context_menu_aux.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_location_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/pages/th2_file_properties_page.dart';
import 'package:mapiah/src/widgets/help_button_widget.dart';
import 'package:mapiah/src/widgets/mp_file_tab_widget.dart';
import 'package:mapiah/src/widgets/mp_responsive_app_bar.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';
import 'package:mapiah/src/widgets/th2_file_edit_body_widget.dart';
import 'package:mapiah/src/widgets/th_missing_file_view_widget.dart';
import 'package:mapiah/src/widgets/th_project_search_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_resize_divider_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_row_context_menu_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_tab_body_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' hide Listener;
import 'package:path/path.dart' as p;

/// The look of a tab's context menu and of its _Move to window_ submenu.
const MenuStyle _tabContextMenuStyle = MenuStyle(
  shape: WidgetStatePropertyAll<OutlinedBorder>(
    RoundedRectangleBorder(
      borderRadius: BorderRadius.all(
        Radius.circular(mpTabContextMenuCornerRadius),
      ),
    ),
  ),
);

enum _MPWorkspaceWindowAction {
  save,
  saveAs,
  saveAll,
  runTherion,
  closeProject,
  settings,
  keyboardShortcuts,
  help,
  about,
}

typedef _TH2FileLoad = ({
  TH2FileEditController controller,
  Future<TH2FileEditControllerCreateResult> future,
});

/// One workspace window's UI: the app bar with its tab bar, the sidebar, the
/// tab bodies and the shortcuts, all acting on [window], never on the active
/// window. See
/// `docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`.
///
/// It puts an [MPWorkspaceWindowScope] above everything it builds, so the
/// widgets below, the sidebar's included, find [window].
class MPWorkspaceWindowWidget extends StatelessWidget {
  final MPWorkspaceWindowController window;
  final MPPickProjectAndRunTherion? pickProjectAndRunTherion;
  final MPRerunTherionForOpenProject? rerunTherionForOpenProject;

  /// Replaces the request to the system to quit, in tests.
  final VoidCallback? quit;

  const MPWorkspaceWindowWidget({
    super.key,
    required this.window,
    this.pickProjectAndRunTherion,
    this.rerunTherionForOpenProject,
    this.quit,
  });

  @override
  Widget build(BuildContext context) {
    return MPWorkspaceWindowScope(
      window: window,
      child: _MPWorkspaceWindowBody(
        window: window,
        pickProjectAndRunTherion: pickProjectAndRunTherion,
        rerunTherionForOpenProject: rerunTherionForOpenProject,
        quit: quit,
      ),
    );
  }
}

class _MPWorkspaceWindowBody extends StatefulWidget {
  final MPWorkspaceWindowController window;
  final MPPickProjectAndRunTherion? pickProjectAndRunTherion;
  final MPRerunTherionForOpenProject? rerunTherionForOpenProject;

  /// Replaces the request to the system to quit, in tests.
  final VoidCallback? quit;

  const _MPWorkspaceWindowBody({
    required this.window,
    this.pickProjectAndRunTherion,
    this.rerunTherionForOpenProject,
    this.quit,
  });

  @override
  State<_MPWorkspaceWindowBody> createState() => _MPWorkspaceWindowBodyState();
}

class _MPWorkspaceWindowBodyState extends State<_MPWorkspaceWindowBody> {
  late ReactionDisposer _activeTabFocusReaction;
  final Map<String, _TH2FileLoad> _fileLoads = <String, _TH2FileLoad>{};
  late final ScrollController _tabScrollController;

  /// Keep the content of each tab, with its focus, when it changes place, as
  /// when a tab before it closes: `IndexedStack` alone builds it again. With
  /// each key, the controller of the file, by which [_followRenamedTabs]
  /// knows a file whose name changed.
  final Map<String, ({GlobalKey key, Object? controller})> _tabContentKeys =
      <String, ({GlobalKey key, Object? controller})>{};

  /// The window's own focus, for its shortcuts when it has no tab.
  final FocusNode _windowFocusNode = FocusNode(debugLabel: 'MPWorkspaceWindow');

  /// The project tree or the search beside it, as a pane.
  final FocusNode _sidebarFocusNode = FocusNode(
    debugLabel: 'MPWorkspaceWindowSidebar',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// What had the focus in each pane when it last left it.
  final Map<FocusNode, FocusNode> _lastFocusInPane = <FocusNode, FocusNode>{};

  bool _isProjectCommandRunning = false;
  int _dragOverTabIndex = -1;

  @override
  void initState() {
    super.initState();

    _tabScrollController = ScrollController();
    widget.window.moveToPane = _moveToPane;
    widget.window.commandAction = _commandAction;

    /// Give keyboard focus to the active tab each time the window asks for
    /// it (a tab switch, a click on a tab or on a file's tree row, also when
    /// that tab was already active), so that keyboard shortcuts (e.g.
    /// Ctrl+V) are delivered to the visible canvas and not to an offstage
    /// one.
    _activeTabFocusReaction = reaction(
      (_) => widget.window.focusRequest,
      (_) => _scheduleActiveTabFocus(),
    );

    /// Tabs opened before this widget was built asked for focus with nobody
    /// listening yet.
    _scheduleActiveTabFocus();
  }

  void _scheduleActiveTabFocus() {
    final int index = widget.window.activeTabIndex;
    final List<String> order = widget.window.openFileOrder;

    if ((index < 0) || (index >= order.length)) {
      return;
    }

    final String filename = order[index];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (isTH2Tab(filename)) {
        mpLocator.mpGeneralController
            .getTH2FileEditControllerIfExists(filename)
            ?.activeFocusNode
            .requestFocus();
      } else {
        mpLocator.mpGeneralController
            .getTextEditorControllerIfExists(filename)
            ?.textFieldFocusNode
            .requestFocus();
      }
    });

    /// A key that only moves the focus asks for no frame by itself.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    _tabScrollController.dispose();
    _windowFocusNode.dispose();
    _sidebarFocusNode.dispose();
    if (widget.window.moveToPane == _moveToPane) {
      widget.window.moveToPane = null;
    }
    if (widget.window.commandAction == _commandAction) {
      widget.window.commandAction = null;
    }
    _activeTabFocusReaction();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final MPSettingsController mpSettingsController =
        mpLocator.mpSettingsController;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final Widget actionsSeparator = SizedBox(
      height: 24,
      child: VerticalDivider(
        width: 8,
        thickness: 1,
        color: colorScheme.outlineVariant,
      ),
    );

    final Scaffold scaffold = Scaffold(
      appBar: MPResponsiveAppBar(
        automaticallyImplyLeading: false,
        elevation: 4,
        title: const SizedBox.shrink(),
        compactAction: _buildOverflowMenu(
          appLocalizations: appLocalizations,
          mpSettingsController: mpSettingsController,
        ),
        expandedActions: <Widget>[
          Observer(
            builder: (_) {
              final List<String> openFileOrder = widget.window.openFileOrder;
              final int activeTabIndex = widget.window.activeTabIndex;
              final Widget? saveAll = _buildSaveAllButton(
                appLocalizations,
                colorScheme,
              );

              if (openFileOrder.isEmpty ||
                  activeTabIndex >= openFileOrder.length) {
                return saveAll ?? const SizedBox.shrink();
              }

              final String activeFilename = openFileOrder[activeTabIndex];
              final bool isTH2 = isTH2Tab(activeFilename);
              final TH2FileEditController? controller = isTH2
                  ? mpLocator.mpGeneralController
                        .getTH2FileEditControllerIfExists(activeFilename)
                  : null;
              final THTextEditorController? textController = isTH2
                  ? null
                  : mpLocator.mpGeneralController
                        .getTextEditorControllerIfExists(activeFilename);

              final bool canSave = isTH2
                  ? (controller?.canSave ?? false)
                  : (textController?.canSave ?? false);

              return Row(
                children: <Widget>[
                  IconButton(
                    icon: Icon(
                      Icons.save_outlined,
                      color: canSave
                          ? colorScheme.onSecondaryContainer
                          : colorScheme.onSecondaryContainer.withAlpha(100),
                    ),
                    onPressed: canSave
                        ? () => unawaited(
                            _saveActiveTab(mpLocator.mpGeneralController),
                          )
                        : null,
                    tooltip: MPShortcut.save.tooltip(
                      appLocalizations.th2FileEditPageSave,
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.save_as_outlined,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    onPressed: isTH2
                        ? (((controller?.isBroken ?? false) &&
                                  (controller?.editMode != TH2EditMode.text))
                              ? null
                              : () => unawaited(
                                  _saveActiveTabAs(
                                    mpLocator.mpGeneralController,
                                  ),
                                ))
                        : () => unawaited(textController?.saveAs()),
                    tooltip: isTH2
                        ? MPShortcut.saveAs.tooltip(
                            appLocalizations.th2FileEditPageSaveAs,
                          )
                        : MPShortcut.saveAs.tooltip(
                            appLocalizations.textEditorTabSaveAs,
                          ),
                  ),
                  ?saveAll,
                ],
              );
            },
          ),
          actionsSeparator,
          Observer(
            builder: (_) {
              final bool therionAvailable =
                  mpSettingsController.isTherionAvailable;
              final bool isLooseFile = mpLocator.mpGeneralController
                  .isActiveTabLooseFile(widget.window);
              final VoidCallback? onPressed = _canRunTherionForOpenProject
                  ? _rerunTherionForOpenProject
                  : null;

              return IconButton(
                key: const ValueKey('TH2FileTabsPageRunTherionButton'),
                icon: const Icon(Icons.play_arrow_outlined),
                color: therionAvailable
                    ? colorScheme.onSecondaryContainer
                    : mpTherionRunStatusBackgroundErrorColor,
                onPressed: onPressed,
                tooltip: !therionAvailable
                    ? ((mpSettingsController.therionRunFailure == null)
                          ? appLocalizations.mpNoTherionFound
                          : appLocalizations.mpTherionFailsToRun)
                    : (isLooseFile
                          ? appLocalizations.mapiahRunTherionLooseFileTooltip
                          : MPShortcut.runTherion.tooltip(
                              appLocalizations.mapiahRunTherionButtonTooltip,
                            )),
              );
            },
          ),
          actionsSeparator,
          IconButton(
            key: const ValueKey('TH2FileTabsPageSettingsButton'),
            icon: const Icon(Icons.settings_outlined),
            color: colorScheme.onSecondaryContainer,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (BuildContext context) => const MPSettingsPage(),
                ),
              );
            },
            tooltip: MPShortcut.settings.tooltip(
              appLocalizations.mpSettingsPageTitle,
            ),
          ),
          Observer(
            builder: (_) => MPHelpButtonWidget(
              context,
              _keyboardShortcutsPage,
              appLocalizations.mapiahKeyboardShortcutsTitle,
              iconData: Icons.keyboard_alt_outlined,
              tooltip: MPShortcut.keyboardShortcuts.tooltip(
                appLocalizations.mapiahKeyboardShortcutsTooltip,
              ),
            ),
          ),
          Observer(
            builder: (_) => MPHelpButtonWidget(
              context,
              _helpPage,
              _helpPageTitle(appLocalizations),
            ),
          ),
          IconButton(
            key: const ValueKey('TH2FileTabsPageAboutButton'),
            icon: const Icon(Icons.info_outline),
            color: colorScheme.onSecondaryContainer,
            onPressed: () => MPDialogAux.showAboutDialog(context),
            tooltip: appLocalizations.mapiahHomeAboutMapiahDialog,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(mpTabBarHeight),
          child: Observer(
            builder: (_) {
              final List<String> openFileOrder = widget.window.openFileOrder;
              final int activeTabIndex = widget.window.activeTabIndex;

              return _buildTabBarEndDropTarget(
                openFileOrder: openFileOrder,
                child: Align(
                  alignment: Alignment.topLeft,
                  child: MouseRegion(
                    onEnter: (_) {
                      // Focus the SingleChildScrollView to receive mouse wheel events
                    },
                    child: Listener(
                      onPointerSignal: (PointerSignalEvent event) {
                        if (event is PointerScrollEvent) {
                          final double newOffset =
                              (_tabScrollController.offset +
                              event.scrollDelta.dy);
                          _tabScrollController.jumpTo(
                            newOffset.clamp(
                              0.0,
                              _tabScrollController.position.maxScrollExtent,
                            ),
                          );
                        }
                      },
                      child: GestureDetector(
                        onHorizontalDragUpdate: (DragUpdateDetails details) {
                          _tabScrollController.jumpTo(
                            _tabScrollController.offset - details.delta.dx,
                          );
                        },
                        child: SingleChildScrollView(
                          controller: _tabScrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (
                                int tabIndex = 0;
                                tabIndex < openFileOrder.length;
                                tabIndex++
                              )
                                _buildDraggableTab(
                                  filename: openFileOrder[tabIndex],
                                  tabIndex: tabIndex,
                                  openFileOrder: openFileOrder,
                                  activeTabIndex: activeTabIndex,
                                ),
                              if (openFileOrder.isNotEmpty &&
                                  (_dragOverTabIndex == openFileOrder.length))
                                _buildTabDropMarker(),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return Observer(
            builder: (_) {
              final List<String> openFileOrder = widget.window.openFileOrder;
              final int activeTabIndex = widget.window.activeTabIndex;
              final bool sidebarCollapsed =
                  widget.window.isSidebarCollapsed ||
                  (constraints.maxWidth <
                      (mpProjectTreeSidebarMinWidth +
                          mpProjectTreeMinimumWorkspaceWidth));

              /// A wide sidebar gives way in a narrow window, without
              /// changing its own width, which comes back with the room.
              final double sidebarWidth = math.min(
                widget.window.sidebarWidth,
                math.max(
                  mpProjectTreeSidebarMinWidth,
                  constraints.maxWidth -
                      mpProjectTreeMinimumWorkspaceWidth -
                      mpProjectTreeResizeDividerWidth,
                ),
              );
              final Widget workspace;

              _followRenamedTabs(openFileOrder);

              if (openFileOrder.isEmpty) {
                workspace = Center(
                  child: Text(appLocalizations.initialPagePresentation),
                );
              } else {
                workspace = PopScope(
                  canPop: false,
                  child: IndexedStack(
                    index: activeTabIndex,
                    children: <Widget>[
                      for (String filename in openFileOrder)
                        KeyedSubtree(
                          key: _tabContentKeys[filename]!.key,
                          child: _buildTabContentWidget(filename),
                        ),
                    ],
                  ),
                );
              }

              return Row(
                children: <Widget>[
                  if (!sidebarCollapsed)
                    SizedBox(
                      width: sidebarWidth,
                      child: Focus(
                        focusNode: _sidebarFocusNode,
                        onKeyEvent: _onSidebarKey,
                        child:
                            widget.window.sidebarMode ==
                                THProjectSidebarMode.projectSearch
                            ? const THProjectSearchWidget()
                            : THProjectTreeWidget(
                                pickProjectAndRunTherion:
                                    widget.pickProjectAndRunTherion,
                              ),
                      ),
                    ),
                  if (!sidebarCollapsed)
                    THProjectTreeResizeDividerWidget(
                      shownSidebarWidth: sidebarWidth,
                    ),
                  if (sidebarCollapsed)
                    SizedBox(
                      width: mpProjectTreeRailWidth,
                      child: IconButton(
                        key: const ValueKey('THProjectTreeExpandButton'),
                        icon: const Icon(Icons.chevron_right),
                        tooltip:
                            appLocalizations.projectTreeExpandSidebarTooltip,
                        onPressed: () {
                          widget.window.setSidebarCollapsed(false);
                        },
                      ),
                    ),
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        workspace,
                        const THMissingFileViewWidget(),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );

    return _withShortcuts(
      Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: _closeOverlayWindowsOnClickOutsideDrawingArea,
        child: scaffold,
      ),
    );
  }

  /// Closes the overlay windows opened over the active drawing area when the
  /// pointer goes down anywhere else in the page (app bar, tabs, project tree,
  /// status bar...). Clicks on the overlay windows themselves never reach this
  /// listener as they live in the root overlay above this page.
  void _closeOverlayWindowsOnClickOutsideDrawingArea(PointerDownEvent event) {
    final TH2FileEditController? controller = _getActiveController();

    if (controller == null) {
      return;
    }

    final RenderObject? renderObject = controller
        .getTH2FileWidgetGlobalKey()
        .currentContext
        ?.findRenderObject();

    if ((renderObject is RenderBox) && renderObject.hasSize) {
      final Offset localPosition = renderObject.globalToLocal(event.position);

      if (renderObject.paintBounds.contains(localPosition)) {
        return;
      }
    }

    controller.overlayWindowController
        .performCloseOverlayWindowsOnOutsideClick();
  }

  /// Builds the compact menu used when the file editor app bar is narrow.
  Widget _buildOverflowMenu({
    required AppLocalizations appLocalizations,
    required MPSettingsController mpSettingsController,
  }) {
    return Observer(
      builder: (BuildContext context) {
        final bool therionAvailable = mpSettingsController.isTherionAvailable;

        return PopupMenuButton<_MPWorkspaceWindowAction>(
          key: const ValueKey('TH2FileTabsPageMoreActionsButton'),
          icon: Icon(
            Icons.more_vert_outlined,
            color: therionAvailable
                ? Theme.of(context).colorScheme.onSecondaryContainer
                : mpTherionRunStatusBackgroundErrorColor,
          ),
          tooltip: MPShortcut.openMainMenu.tooltip(
            appLocalizations.mpMoreActionsTooltip,
          ),
          onSelected: _handleOverflowMenuAction,
          itemBuilder: (_) => _buildMainMenuEntries(appLocalizations),
        );
      },
    );
  }

  List<PopupMenuEntry<_MPWorkspaceWindowAction>> _buildMainMenuEntries(
    AppLocalizations appLocalizations,
  ) {
    return <PopupMenuEntry<_MPWorkspaceWindowAction>>[
      ..._buildFileMenuEntries(
        appLocalizations,
        _getActiveController(),
        _getActiveTextEditorController(),
      ),
      const PopupMenuDivider(),
      ..._buildTherionMenuEntries(
        appLocalizations,
        hasOpenProject: mpLocator.thProjectController.rootConfigPath.isNotEmpty,
        canRunTherion: _canRunTherionForOpenProject,
      ),
      const PopupMenuDivider(),
      ..._buildSupportMenuEntries(appLocalizations),
    ];
  }

  /// Opens the menu of [_buildOverflowMenu], also in a wide window, where its
  /// button isn't shown.
  Future<void> _openMainMenu() async {
    final RenderBox overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final _MPWorkspaceWindowAction? action =
        await showMenu<_MPWorkspaceWindowAction>(
          context: context,
          position: RelativeRect.fromSize(
            Offset(overlay.size.width, kToolbarHeight) & Size.zero,
            overlay.size,
          ),
          items: _buildMainMenuEntries(AppLocalizations.of(context)),
        );

    if ((action != null) && mounted) {
      _handleOverflowMenuAction(action);
    }
  }

  /// _Save all_, shown while any file has unsaved changes, with or without
  /// a tab: a project command such as _Equate stations…_ changes files
  /// that have none. Null otherwise.
  Widget? _buildSaveAllButton(
    AppLocalizations appLocalizations,
    ColorScheme colorScheme,
  ) {
    if (mpLocator.mpGeneralController.unsavedFiles().isEmpty) {
      return null;
    }

    return IconButton(
      key: const ValueKey<String>('MPWorkspaceWindowSaveAllButton'),
      icon: Icon(
        Icons.save_alt_outlined,
        color: colorScheme.onSecondaryContainer,
      ),
      onPressed: () => unawaited(_saveAll()),
      tooltip: MPShortcut.saveAll.tooltip(appLocalizations.mpSaveAllTooltip),
    );
  }

  Future<void> _saveAll() async {
    try {
      await mpLocator.mpUnsavedChangesGuard.saveAll();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[MPWorkspaceWindowWidget] _saveAll failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Creates the file-related entries for the compact app bar menu. [controller]
  /// backs the active tab when it is a `.th2` tab; [textController] backs it
  /// when it is a `thconfig`/`.th` text-editor tab. Save and Save As act on
  /// whichever controller is non-null.
  List<PopupMenuEntry<_MPWorkspaceWindowAction>> _buildFileMenuEntries(
    AppLocalizations appLocalizations,
    TH2FileEditController? controller,
    THTextEditorController? textController,
  ) {
    return <PopupMenuEntry<_MPWorkspaceWindowAction>>[
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.save,
        label: MPShortcut.save.tooltip(appLocalizations.th2FileEditPageSave),
        enabled: _isCommandUseful(MPShortcut.save),
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.saveAs,
        label: (controller != null)
            ? MPShortcut.saveAs.tooltip(appLocalizations.th2FileEditPageSaveAs)
            : MPShortcut.saveAs.tooltip(appLocalizations.textEditorTabSaveAs),
        enabled: _isCommandUseful(MPShortcut.saveAs),
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.saveAll,
        label: MPShortcut.saveAll.tooltip(appLocalizations.mpSaveAllTooltip),
        enabled: _isCommandUseful(MPShortcut.saveAll),
      ),
    ];
  }

  /// Creates the Therion entries for the compact app bar menu.
  List<PopupMenuEntry<_MPWorkspaceWindowAction>> _buildTherionMenuEntries(
    AppLocalizations appLocalizations, {
    required bool hasOpenProject,
    required bool canRunTherion,
  }) {
    return <PopupMenuEntry<_MPWorkspaceWindowAction>>[
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.runTherion,
        label: MPShortcut.runTherion.tooltip(
          appLocalizations.mapiahRunTherionButtonTooltip,
        ),
        enabled: canRunTherion,
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.closeProject,
        label: appLocalizations.mapiahCloseProjectButtonTooltip,
        enabled: hasOpenProject,
      ),
    ];
  }

  /// Creates the support entries for the compact app bar menu.
  List<PopupMenuEntry<_MPWorkspaceWindowAction>> _buildSupportMenuEntries(
    AppLocalizations appLocalizations,
  ) {
    return <PopupMenuEntry<_MPWorkspaceWindowAction>>[
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.settings,
        label: MPShortcut.settings.tooltip(
          appLocalizations.mpSettingsPageTitle,
        ),
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.keyboardShortcuts,
        label: MPShortcut.keyboardShortcuts.tooltip(
          appLocalizations.mapiahKeyboardShortcutsTooltip,
        ),
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.help,
        label: MPShortcut.help.tooltip(appLocalizations.helpDialogTooltip),
      ),
      _overflowMenuItem(
        action: _MPWorkspaceWindowAction.about,
        label: appLocalizations.mapiahHomeAboutMapiahDialog,
      ),
    ];
  }

  /// Builds one compact file editor app bar menu entry.
  PopupMenuItem<_MPWorkspaceWindowAction> _overflowMenuItem({
    required _MPWorkspaceWindowAction action,
    required String label,
    bool enabled = true,
  }) {
    return PopupMenuItem<_MPWorkspaceWindowAction>(
      value: action,
      enabled: enabled,
      child: Text(label),
    );
  }

  /// Returns the active file controller when the active tab is valid.
  TH2FileEditController? _getActiveController() {
    final List<String> openFileOrder = widget.window.openFileOrder;
    final int activeTabIndex = widget.window.activeTabIndex;

    if (openFileOrder.isEmpty ||
        (activeTabIndex < 0) ||
        (activeTabIndex >= openFileOrder.length)) {
      return null;
    }

    return mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(
      openFileOrder[activeTabIndex],
    );
  }

  /// Returns the active text-editor controller when the active tab is a
  /// `thconfig`/`.th` text-editor tab.
  THTextEditorController? _getActiveTextEditorController() {
    final List<String> openFileOrder = widget.window.openFileOrder;
    final int activeTabIndex = widget.window.activeTabIndex;

    if (openFileOrder.isEmpty ||
        (activeTabIndex < 0) ||
        (activeTabIndex >= openFileOrder.length)) {
      return null;
    }

    return mpLocator.mpGeneralController.getTextEditorControllerIfExists(
      openFileOrder[activeTabIndex],
    );
  }

  /// Runs the action selected from the compact file editor app bar menu.
  void _handleOverflowMenuAction(_MPWorkspaceWindowAction action) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final TH2FileEditController? controller = _getActiveController();
    final THTextEditorController? textController =
        _getActiveTextEditorController();

    switch (action) {
      case _MPWorkspaceWindowAction.save:
        unawaited(_saveActiveTab(mpLocator.mpGeneralController));
      case _MPWorkspaceWindowAction.saveAs:
        if (controller != null) {
          unawaited(_saveActiveTabAs(mpLocator.mpGeneralController));
        } else {
          unawaited(textController?.saveAs());
        }
      case _MPWorkspaceWindowAction.saveAll:
        unawaited(_saveAll());
      case _MPWorkspaceWindowAction.runTherion:
        _rerunTherionForOpenProject();
      case _MPWorkspaceWindowAction.closeProject:
        unawaited(MPDialogAux.closeOpenProject(context));
      case _MPWorkspaceWindowAction.settings:
        _openSettings();
      case _MPWorkspaceWindowAction.keyboardShortcuts:
        _showKeyboardShortcuts(appLocalizations);
      case _MPWorkspaceWindowAction.help:
        _showHelp(appLocalizations);
      case _MPWorkspaceWindowAction.about:
        MPDialogAux.showAboutDialog(context);
    }
  }

  /// Gives a key to the content of each tab of [openFileOrder]. A tab whose
  /// file was renamed keeps the one it had, and its load, so its content
  /// stays as it was; those of closed tabs are forgotten.
  void _followRenamedTabs(List<String> openFileOrder) {
    final MPGeneralController generalController = mpLocator.mpGeneralController;

    for (final String filename in openFileOrder) {
      final Object? controller = isTH2Tab(filename)
          ? generalController.getTH2FileEditControllerIfExists(filename)
          : generalController.getTextEditorControllerIfExists(filename);
      GlobalKey? key = _tabContentKeys[filename]?.key;

      if ((key == null) && (controller != null)) {
        final String? oldFilename = _tabContentKeys.entries
            .where(
              (MapEntry<String, ({GlobalKey key, Object? controller})> entry) =>
                  identical(entry.value.controller, controller),
            )
            .firstOrNull
            ?.key;

        if (oldFilename != null) {
          final _TH2FileLoad? load = _fileLoads.remove(oldFilename);

          key = _tabContentKeys.remove(oldFilename)!.key;

          if (load != null) {
            _fileLoads[filename] = load;
          }
        }
      }

      _tabContentKeys[filename] = (
        key: key ?? GlobalKey(debugLabel: filename),
        controller: controller,
      );
    }

    _tabContentKeys.removeWhere(
      (String filename, _) => !openFileOrder.contains(filename),
    );
  }

  Widget _buildTabContentWidget(String filename) {
    if (!isTH2Tab(filename)) {
      final THTextEditorController? textEditorController = mpLocator
          .mpGeneralController
          .getTextEditorControllerIfExists(filename);

      if (textEditorController == null) {
        return Center(
          child: Text(mpLocator.appLocalizations.mpTabControllerNotFound),
        );
      }

      return THTextEditorTabBodyWidget(
        key: ObjectKey(textEditorController),
        controller: textEditorController,
        filePath: filename,
      );
    }

    final TH2FileEditController? controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(filename);

    if (controller == null) {
      return Center(
        child: Text(mpLocator.appLocalizations.mpTabControllerNotFound),
      );
    }

    final _TH2FileLoad? existingLoad = _fileLoads[filename];

    if ((existingLoad == null) ||
        !identical(existingLoad.controller, controller)) {
      final Future<TH2FileEditControllerCreateResult> loadFuture;

      if (filename.startsWith(mpNewFilePrefix) || controller.isFileLoaded) {
        loadFuture = Future<TH2FileEditControllerCreateResult>.value(
          TH2FileEditControllerCreateResult(true, <String>[]),
        );
      } else {
        loadFuture = controller.load();
      }

      _fileLoads[filename] = (controller: controller, future: loadFuture);
    }

    final Future<TH2FileEditControllerCreateResult> future =
        _fileLoads[filename]!.future;

    return TH2FileEditBodyWidget(
      key: ObjectKey(controller),
      th2FileEditController: controller,
      loadFuture: future,
      onLoadFailed: () =>
          _discardFailedFileLoad(filename: filename, controller: controller),
      onReload: () => unawaited(_reloadTH2File(filename)),
    );
  }

  /// Reloads [filename] from disk, asking first if it has unsaved changes.
  /// The tab-content observer rebuilds the tab for the replacement
  /// controller, whose body shows any load failure.
  Future<void> _reloadTH2File(String filename) async {
    try {
      await mpLocator.mpUnsavedChangesGuard.reloadTH2File(filename);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Reload of $filename failed',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Evicts only the load state owned by the controller that failed.
  void _discardFailedFileLoad({
    required String filename,
    required TH2FileEditController controller,
  }) {
    final _TH2FileLoad? failedLoad = _fileLoads[filename];

    if ((failedLoad != null) && identical(failedLoad.controller, controller)) {
      _fileLoads.remove(filename);
    }

    final TH2FileEditController? cachedController = mpLocator
        .mpGeneralController
        .getTH2FileEditControllerIfExists(filename);

    if (identical(cachedController, controller) &&
        !mpLocator.mpGeneralController.shouldKeepTablessTH2Controller(
          filename,
        )) {
      mpLocator.mpGeneralController.removeFileController(filename: filename);
    }
  }

  /// A tab released outside this window's view, where no tab bar took it,
  /// moves into a new window (phase 3A, step 6). Not with
  /// `MPSingleWindowHost`, nor for the only tab of a secondary window,
  /// which already has a window of its own.
  void _detachIfReleasedOutside(String filename, Offset globalPosition) {
    final MPWorkspaceWindowController window = widget.window;

    if (!mounted ||
        !mpLocator.mpWindowHost.supportsMultipleWindows ||
        (!window.isMainWindow && (window.openFileOrder.length <= 1))) {
      return;
    }

    final ui.FlutterView view = View.of(context);
    final Rect viewRect =
        Offset.zero & (view.physicalSize / view.devicePixelRatio);

    if (viewRect.contains(globalPosition)) {
      return;
    }

    unawaited(mpLocator.mpGeneralController.detachFileTab(filename));
  }

  /// The items of [filename]'s tab context menu: the ones that move the tab
  /// between windows, where several can show, then _Copy path_ and
  /// _Open containing folder_.
  List<Widget> _tabContextMenuChildren(String filename) {
    final List<Widget> moveChildren = _tabMoveMenuChildren(filename);

    return <Widget>[
      ...moveChildren,
      if (moveChildren.isNotEmpty) const Divider(),
      ...MPFileLocationAux.menuItems(
        rowId: filename,
        path: filename,
        appLocalizations: AppLocalizations.of(context),
      ),
    ];
  }

  /// The items that move [filename]'s tab between windows (phase 3A, step 5).
  /// Only where several windows can show: none with `MPSingleWindowHost`.
  List<Widget> _tabMoveMenuChildren(String filename) {
    if (!mpLocator.mpWindowHost.supportsMultipleWindows) {
      return const <Widget>[];
    }

    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final MPGeneralController general = mpLocator.mpGeneralController;
    final MPWorkspaceWindowController window = widget.window;
    final List<MPWorkspaceWindowController> otherWindows = general.windows
        .where((MPWorkspaceWindowController other) => other != window)
        .toList();

    return <Widget>[
      MenuItemButton(
        onPressed: (window.isMainWindow || (window.openFileOrder.length > 1))
            ? () => _runAfterFrame(
                () => unawaited(general.detachFileTab(filename)),
              )
            : null,
        child: Text(appLocalizations.mpMoveToNewWindow),
      ),
      if (!window.isMainWindow)
        MenuItemButton(
          onPressed: () => _runAfterFrame(
            () => _moveTabToWindow(filename, general.mainWindow),
          ),
          child: Text(appLocalizations.mpMoveToMainWindow),
        ),

      /// With another secondary window to move to: _Move to main window_
      /// already covers the main one. Hovering it opens the list.
      if (otherWindows.any(
        (MPWorkspaceWindowController other) => !other.isMainWindow,
      ))
        SubmenuButton(
          menuStyle: _tabContextMenuStyle,
          menuChildren: <Widget>[
            for (final MPWorkspaceWindowController other in otherWindows)
              MenuItemButton(
                onPressed: () =>
                    _runAfterFrame(() => _moveTabToWindow(filename, other)),
                child: Text(_windowLabel(other, appLocalizations)),
              ),
          ],
          child: Text(appLocalizations.mpMoveToWindow),
        ),
    ];
  }

  /// Runs a tab context menu's [action] once the current frame is over. A
  /// menu item runs its action at the end of a frame, and the actions create,
  /// close or activate native windows, which on Windows can start a frame at
  /// once: one inside another fails.
  void _runAfterFrame(VoidCallback action) {
    Timer.run(action);
  }

  /// Moves [filename]'s tab to [target], unless it closed meanwhile.
  void _moveTabToWindow(String filename, MPWorkspaceWindowController target) {
    final MPGeneralController general = mpLocator.mpGeneralController;

    if (general.windows.contains(target)) {
      general.moveFileTab(filename: filename, targetWindow: target);
    }
  }

  /// A window in the _Move to window_ list: the main window by that name,
  /// the others by their active file, as their titles show them.
  String _windowLabel(
    MPWorkspaceWindowController window,
    AppLocalizations appLocalizations,
  ) {
    final String? activeFilename = window.activeFilename;

    if (window.isMainWindow || (activeFilename == null)) {
      return appLocalizations.mpMainWindow;
    }

    return p.basename(activeFilename);
  }

  /// The tab bar as a drop target: a tab dropped on it off the other tabs,
  /// which are targets of their own, moves to the end. Not the last tab,
  /// already there.
  Widget _buildTabBarEndDropTarget({
    required List<String> openFileOrder,
    required Widget child,
  }) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (DragTargetDetails<String> details) {
        if (!openFileOrder.contains(details.data) ||
            (openFileOrder.last == details.data)) {
          return false;
        }

        setState(() {
          _dragOverTabIndex = openFileOrder.length;
        });

        return true;
      },
      onLeave: (_) {
        setState(() {
          _dragOverTabIndex = -1;
        });
      },
      onAcceptWithDetails: (DragTargetDetails<String> details) {
        setState(() {
          _dragOverTabIndex = -1;
        });
        _moveTabTo(
          filename: details.data,
          newIndex: openFileOrder.length - 1,
          openFileOrder: openFileOrder,
        );
      },
      builder: (BuildContext _, List<String?> _, List<dynamic> _) =>
          SizedBox(width: double.infinity, child: child),
    );
  }

  /// Moves [filename]'s tab to [newIndex] of this window's tab bar.
  void _moveTabTo({
    required String filename,
    required int newIndex,
    required List<String> openFileOrder,
  }) {
    final int oldIndex = openFileOrder.indexOf(filename);

    if ((oldIndex == -1) || (oldIndex == newIndex)) {
      return;
    }

    final List<String> newOrder = List<String>.from(openFileOrder)
      ..removeAt(oldIndex)
      ..insert(newIndex, filename);

    mpLocator.mpGeneralController.reorderFileTabs(
      newOrder,
      window: widget.window,
    );
  }

  /// Shows where a dragged tab lands.
  Widget _buildTabDropMarker() {
    return SizedBox(
      key: const ValueKey<String>('MPWorkspaceWindowTabDropMarker'),
      width: mpTabDropMarkerSpace,
      height: mpTabDropMarkerSpace,
      child: Center(
        child: Container(
          width: mpTabDropMarkerWidth,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildDraggableTab({
    required String filename,
    required int tabIndex,
    required List<String> openFileOrder,
    required int activeTabIndex,
  }) {
    return Draggable<String>(
      data: filename,
      onDraggableCanceled: (Velocity _, Offset offset) =>
          _detachIfReleasedOutside(filename, offset),
      feedback: ClipRRect(
        borderRadius: BorderRadius.circular(24.0),
        child: Material(
          color: Colors.grey.withAlpha(200),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12.0,
              vertical: 10.0,
            ),
            child: Text(
              filename
                  .split('/')
                  .last
                  .replaceAll(RegExp(r'\.th2$', caseSensitive: false), ''),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
      child: DragTarget<String>(
        onWillAcceptWithDetails: (details) {
          setState(() {
            _dragOverTabIndex = tabIndex;
          });
          return true;
        },
        onLeave: (_) {
          setState(() {
            _dragOverTabIndex = -1;
          });
        },
        onAcceptWithDetails: (DragTargetDetails<String> details) {
          setState(() {
            _dragOverTabIndex = -1;
          });

          _moveTabTo(
            filename: details.data,
            newIndex: tabIndex,
            openFileOrder: openFileOrder,
          );
        },
        builder: (context, candidateData, rejectedData) {
          /// Not over itself: it would stay where it is.
          final bool isDragOver =
              (_dragOverTabIndex == tabIndex) &&
              !candidateData.contains(filename);

          /// A tab coming from the left takes this one's place, which moves
          /// to the left: it lands after it.
          final bool landsAfter =
              candidateData.isNotEmpty &&
              openFileOrder.take(tabIndex).contains(candidateData.first);

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isDragOver && !landsAfter) _buildTabDropMarker(),
              THProjectTreeRowContextMenuWidget(
                rowId: filename,
                style: _tabContextMenuStyle,
                menuChildrenBuilder: () => _tabContextMenuChildren(filename),
                child: GestureDetector(
                  onTap: () {
                    mpLocator.mpGeneralController.setActiveTab(
                      tabIndex,
                      window: widget.window,
                    );
                  },
                  child: Observer(
                    builder: (_) => MPFileTabWidget(
                      filename: filename,
                      propertiesEnabled:
                          !isTH2Tab(filename) ||
                          (mpLocator.mpGeneralController
                                  .getTH2FileEditControllerIfExists(filename)
                                  ?.editMode !=
                              TH2EditMode.text),
                      isActive:
                          (activeTabIndex < openFileOrder.length) &&
                          (openFileOrder[activeTabIndex] == filename),
                      onClose: () => unawaited(_closeTab(filename)),
                      onProperties: isTH2Tab(filename)
                          ? () {
                              final TH2FileEditController? controller =
                                  mpLocator.mpGeneralController
                                      .getTH2FileEditControllerIfExists(
                                        filename,
                                      );

                              if (controller == null) {
                                return;
                              }

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TH2FilePropertiesPage(
                                    th2FileEditController: controller,
                                  ),
                                ),
                              );
                            }
                          : null,
                    ),
                  ),
                ),
              ),
              if (isDragOver && landsAfter) _buildTabDropMarker(),
            ],
          );
        },
      ),
    );
  }

  /// Whether this window has a file open: without one, the help and the
  /// keyboard shortcuts are those of the main page.
  bool get _hasOpenFile => widget.window.openFileOrder.isNotEmpty;

  String get _helpPage =>
      _hasOpenFile ? mpHelpPageTh2FileEdit : mpHelpPageMapiahHome;

  String get _keyboardShortcutsPage => _hasOpenFile
      ? mpHelpPageKeyboardShortcutsEdit
      : mpHelpPageKeyboardShortcutsMain;

  String _helpPageTitle(AppLocalizations appLocalizations) => _hasOpenFile
      ? appLocalizations.th2FileEditPageHelpDialogTitle
      : appLocalizations.mapiahHomeHelpDialogTitle;

  void _showHelp(AppLocalizations appLocalizations) {
    MPDialogAux.showHelpDialog(
      context,
      _helpPage,
      _helpPageTitle(appLocalizations),
    );
  }

  void _showKeyboardShortcuts(AppLocalizations appLocalizations) {
    MPDialogAux.showHelpDialog(
      context,
      _keyboardShortcutsPage,
      appLocalizations.mapiahKeyboardShortcutsTitle,
    );
  }

  /// What each command of the window does.
  Map<MPShortcut, VoidCallback> _commands() {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final MPGeneralController generalController = mpLocator.mpGeneralController;

    return <MPShortcut, VoidCallback>{
      for (final MPShortcut command in _projectCommands)
        command: () => unawaited(_runProjectCommand(command)),
      MPShortcut.closeTab: _closeActiveTab,
      MPShortcut.help: () => _showHelp(appLocalizations),
      MPShortcut.keyboardShortcuts: () =>
          _showKeyboardShortcuts(appLocalizations),
      MPShortcut.newProject: () => unawaited(MPDialogAux.newProject(context)),
      MPShortcut.nextPane: () => _moveToPane(1),
      MPShortcut.nextTab: () => _activateTabAtOffset(1),
      MPShortcut.openMainMenu: () => unawaited(_openMainMenu()),
      MPShortcut.openProject: () => MPDialogAux.pickProjectFile(context),
      MPShortcut.openProjectAndRunTherion: () =>
          _pickProjectAndRunTherionIfNoProject(),
      MPShortcut.previousPane: () => _moveToPane(-1),
      MPShortcut.previousTab: () => _activateTabAtOffset(-1),
      MPShortcut.quit: widget.quit ?? MPDesktopAux.quit,
      MPShortcut.save: () => unawaited(_saveActiveTab(generalController)),
      // All files with unsaved changes, with or without a tab
      MPShortcut.saveAll: () => unawaited(_saveAll()),
      MPShortcut.saveAs: () => unawaited(_saveActiveTabAs(generalController)),
      // Multi-file search (the search in a single file stays editor-local in
      // THTextEditorWidget).
      MPShortcut.searchInFiles: () => widget.window.showProjectSearch(),
      MPShortcut.settings: _openSettings,
      MPShortcut.toggleFullScreen: () =>
          mpLocator.mpWindowHost.toggleFullScreen(widget.window),
      MPShortcut.toggleProjectTreeView: () =>
          widget.window.toggleProjectTreeView(),
      // Canvas/text mode of the active TH2 tab
      MPShortcut.toggleTextMode: () =>
          _toggleActiveTH2TabEditMode(generalController),
    };
  }

  /// What [command] does, or null when it has nothing to act on: see
  /// [MPWorkspaceWindowController.commandAction].
  VoidCallback? _commandAction(MPShortcut command) {
    if (!mounted) {
      return null;
    }

    if (command == MPShortcut.runTherion) {
      return _canRunTherionForOpenProject
          ? () => unawaited(_rerunTherionForOpenProject())
          : null;
    }

    final VoidCallback? windowAction = _commands()[command];

    if (windowAction != null) {
      return _isCommandUseful(command) ? windowAction : null;
    }

    if (((command == MPShortcut.undo) || (command == MPShortcut.redo)) &&
        _isProjectUndoFocused) {
      final bool redo = command == MPShortcut.redo;

      return (mpLocator.thProjectController.nextUndoGroup(redo: redo) == null)
          ? null
          : () => unawaited(_askProjectUndo(redo: redo));
    }

    final TH2FileEditController? controller = _getActiveController();
    final TH2FileEditController? drawing =
        ((controller != null) &&
            !controller.isBroken &&
            (controller.editMode == TH2EditMode.canvas))
        ? controller
        : null;

    if (_editMenuCommands.contains(command)) {
      return MPEditCommandAux.actionOf(
        command,
        textBuffer:
            _getActiveTextEditorController() ?? controller?.openTextBuffer,
        drawing: drawing,
      );
    }

    return (drawing?.stateController.canPerformCommand(command) ?? false)
        ? () => drawing!.stateController.performCommand(command)
        : null;
  }

  /// The commands for the whole project, which open a dialog.
  static const Set<MPShortcut> _projectCommands = <MPShortcut>{
    MPShortcut.coordinateSystems,
    MPShortcut.equateStations,
    MPShortcut.fixStation,
    MPShortcut.join,
    MPShortcut.joins,
    MPShortcut.renameFile,
    MPShortcut.renameScrap,
    MPShortcut.renameStation,
    MPShortcut.renameSurvey,
  };

  /// Without a project, or while it is being read, they have nothing to act
  /// on.
  bool get _canRunProjectCommand =>
      mpLocator.thProjectController.hasConfigRoot &&
      !mpLocator.thProjectController.isParsing;

  /// Opens the dialog of [command], one of the [_projectCommands], starting
  /// from what is selected or has the focus: see [MPProjectCommandStart].
  /// _Joins…_ and _Coordinate systems…_ are always of the whole project.
  Future<void> _runProjectCommand(MPShortcut command) async {
    if (_isProjectCommandRunning || !_isCommandUseful(command)) {
      return;
    }

    /// Some dialogs only open after files are read: a second press meanwhile
    /// must not open another one.
    _isProjectCommandRunning = true;
    try {
      if (command == MPShortcut.renameFile) {
        await MPDialogAux.renameFile(
          context,
          filePath: MPProjectCommandStart.renameableFile(widget.window)!,
        );

        return;
      }

      final MPProjectCommandStart? start = await MPProjectCommandStart.find(
        widget.window,
      );

      if ((start == null) || !mounted) {
        return;
      }

      await switch (command) {
        MPShortcut.coordinateSystems => MPDialogAux.coordinateSystems(context),
        MPShortcut.equateStations => MPDialogAux.equateStations(
          context,
          node: start.node,
        ),
        MPShortcut.fixStation => MPDialogAux.fixStation(
          context,
          node: start.node,
        ),
        MPShortcut.join => MPDialogAux.join(
          context,
          node: start.node,
          mpIDs: start.joinMPIDs,
        ),
        MPShortcut.joins => MPDialogAux.joins(
          context,
          onShow: (THWrittenJoin written) =>
              THProjectTreeNodeWidget.showJoin(widget.window, written),
        ),
        MPShortcut.renameScrap => MPDialogAux.renameScrap(
          context,
          node: start.scrapNode,
          th2FilePath: start.th2FilePath,
          scrapMPID: start.scrapMPID,
        ),
        MPShortcut.renameStation => MPDialogAux.renameStation(
          context,
          node: (start.station == null) ? start.node : null,
          station: start.station,
        ),
        MPShortcut.renameSurvey => MPDialogAux.renameSurvey(
          context,
          survey: start.survey,
        ),
        _ => throw ArgumentError.value(command, 'command'),
      };
    } finally {
      _isProjectCommandRunning = false;
    }
  }

  /// The commands that act where the focus is: see [MPEditCommandAux].
  static const Set<MPShortcut> _editMenuCommands = <MPShortcut>{
    MPShortcut.autocomplete,
    MPShortcut.copy,
    MPShortcut.cut,
    MPShortcut.duplicate,
    MPShortcut.find,
    MPShortcut.findNext,
    MPShortcut.findPrevious,
    MPShortcut.paste,
    MPShortcut.redo,
    MPShortcut.remove,
    MPShortcut.replace,
    MPShortcut.selectAll,
    MPShortcut.toggleComment,
    MPShortcut.undo,
  };

  bool _isCommandUseful(MPShortcut command) {
    if (command == MPShortcut.renameFile) {
      return MPProjectCommandStart.renameableFile(widget.window) != null;
    }

    if (_projectCommands.contains(command)) {
      return _canRunProjectCommand;
    }

    final TH2FileEditController? controller = _getActiveController();
    final THTextEditorController? textController =
        _getActiveTextEditorController();

    switch (command) {
      case MPShortcut.closeTab:
        return widget.window.activeFilename != null;
      case MPShortcut.nextTab:
      case MPShortcut.previousTab:
        return widget.window.openFileOrder.length > 1;
      case MPShortcut.openProjectAndRunTherion:
        return mpLocator.thProjectController.rootConfigPath.isEmpty;
      case MPShortcut.save:
        return (controller?.canSave ?? false) ||
            (textController?.canSave ?? false);
      case MPShortcut.saveAll:
        return mpLocator.mpGeneralController.unsavedFiles().isNotEmpty;
      case MPShortcut.saveAs:
        return ((controller != null) &&
                (!controller.isBroken ||
                    (controller.editMode == TH2EditMode.text))) ||
            (textController != null);
      case MPShortcut.toggleProjectTreeView:
        return mpLocator.thProjectController.rootConfigPath.isNotEmpty;
      case MPShortcut.toggleTextMode:
        return controller != null;
      default:
        return true;
    }
  }

  /// Whether undo and redo act on the project commands: with the focus in the
  /// project tree but not in its filter, or with no file open in a tab.
  bool get _isProjectUndoFocused =>
      !_isTextInputFocused() &&
      ((_sidebarFocusNode.hasFocus &&
              (widget.window.sidebarMode !=
                  THProjectSidebarMode.projectSearch)) ||
          (_windowFocusNode.hasPrimaryFocus &&
              (widget.window.activeFilename == null)));

  /// The keys of the sidebar: the one that closes the project search, when it
  /// is shown, and those of undo and redo.
  KeyEventResult _onSidebarKey(FocusNode node, KeyEvent event) {
    if ((event is KeyDownEvent) &&
        (widget.window.sidebarMode == THProjectSidebarMode.projectSearch) &&
        MPShortcut.close.matches(event)) {
      _closeProjectSearch();

      return KeyEventResult.handled;
    }

    return _onProjectUndoKey(node, event);
  }

  /// Goes back to the project tree. The focus of the search goes away with it,
  /// so it goes to the active tab or, with no tab, to the window.
  void _closeProjectSearch() {
    widget.window.showTree();

    if (widget.window.activeFilename == null) {
      _windowFocusNode.requestFocus();
    } else {
      _scheduleActiveTabFocus();
    }
  }

  /// The keys of undo and redo, for the last project command.
  KeyEventResult _onProjectUndoKey(FocusNode node, KeyEvent event) {
    if ((event is KeyUpEvent) || !_isProjectUndoFocused) {
      return KeyEventResult.ignored;
    }

    for (final MPShortcut command in <MPShortcut>[
      MPShortcut.redo,
      MPShortcut.undo,
    ]) {
      if (command.matches(event)) {
        /// Held, it asks only once.
        if (event is KeyDownEvent) {
          unawaited(_askProjectUndo(redo: command == MPShortcut.redo));
        }

        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  Future<void> _askProjectUndo({required bool redo}) async {
    final bool isInSidebar = _sidebarFocusNode.hasFocus;

    await MPProjectUndoAux.askLastCommand(context, redo: redo);
    await WidgetsBinding.instance.endOfFrame;

    /// The row that had the focus is gone when its file was renamed.
    if (mounted &&
        isInSidebar &&
        !_sidebarFocusNode.hasFocus &&
        (_sidebarFocusNode.parent != null) &&
        (FocusManager.instance.primaryFocus is FocusScopeNode)) {
      _focusPane(_sidebarFocusNode);
    }
  }

  Widget _withShortcuts(Widget child) {
    final Map<MPShortcut, VoidCallback> commands = _commands();

    return Focus(
      focusNode: _windowFocusNode,
      autofocus: true,
      onKeyEvent: (FocusNode node, KeyEvent event) {
        if (event is KeyUpEvent) {
          return KeyEventResult.ignored;
        }

        // Only while no text field (e.g. a thconfig editor) has focus:
        // otherwise plain "T" keeps typing the letter.
        if ((event is KeyDownEvent) &&
            MPShortcut.runTherion.matches(event) &&
            !_isTextInputFocused() &&
            _canRunTherionForOpenProject) {
          _rerunTherionForOpenProject();

          return KeyEventResult.handled;
        }

        final EditableTextState? field = MPTextContextMenuAux.focusedField;

        if ((event is KeyDownEvent) &&
            (field != null) &&
            MPShortcut.openContextMenu.matches(event)) {
          unawaited(MPTextContextMenuAux.open(field));

          return KeyEventResult.handled;
        }

        if (_onProjectUndoKey(node, event) == KeyEventResult.handled) {
          return KeyEventResult.handled;
        }

        for (final MapEntry<MPShortcut, VoidCallback> command
            in commands.entries) {
          if (command.key.matches(event)) {
            // A held key that doesn't repeat is still used up here.
            if ((event is KeyDownEvent) || command.key.isRepeating) {
              command.value();
            }

            return KeyEventResult.handled;
          }
        }

        return KeyEventResult.ignored;
      },
      child: child,
    );
  }

  void _openSettings() {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => const MPSettingsPage(),
        ),
      ),
    );
  }

  /// Closes the active tab, asking first if its file has unsaved changes.
  void _closeActiveTab() {
    final String? filename = widget.window.activeFilename;

    if (filename != null) {
      unawaited(_closeTab(filename));
    }
  }

  /// Closes the tab of [filename], asking first if it has unsaved changes.
  /// The focus of the last tab goes away with it, and the shortcuts need one:
  /// it goes to the window.
  Future<void> _closeTab(String filename) async {
    if (!await mpLocator.mpUnsavedChangesGuard.closeFileTab(filename) ||
        !mounted) {
      return;
    }

    if (widget.window.activeFilename == null) {
      _windowFocusNode.requestFocus();
    }
  }

  /// Moves the focus to the pane [offset] panes after the one that has it,
  /// going around at both ends. The panes are the sidebar, the active tab and
  /// the option windows open in its drawing area, but not those in windows of
  /// their own.
  void _moveToPane(int offset) {
    /// Null is the active tab.
    final List<FocusNode?> panes = <FocusNode?>[
      if (_sidebarFocusNode.parent != null) _sidebarFocusNode,
      if (widget.window.activeFilename != null) null,
      ...?_getActiveController()?.overlayWindowController.paneFocusNodes,
    ];

    if (panes.isEmpty) {
      return;
    }

    int current = panes.indexWhere(
      (FocusNode? pane) => pane?.hasFocus ?? false,
    );

    if (current >= 0) {
      _lastFocusInPane[panes[current]!] = FocusManager.instance.primaryFocus!;
    } else {
      current = panes.indexOf(null);
    }

    /// Nothing has the focus: the first pane comes next, or the last one.
    if ((current < 0) && (offset < 0)) {
      current = 0;
    }

    _lastFocusInPane.removeWhere((FocusNode pane, _) => !panes.contains(pane));

    final FocusNode? pane = panes[(current + offset) % panes.length];

    if (pane == null) {
      _scheduleActiveTabFocus();
    } else {
      _focusPane(pane);
    }
  }

  /// Focuses what had the focus in [pane] or, the first time, the selected row
  /// of the project tree, its first row, or the first thing that can have it.
  void _focusPane(FocusNode pane) {
    final List<FocusNode> nodes = pane.traversalDescendants.toList();
    final FocusNode? last = _lastFocusInPane[pane];

    if (nodes.isEmpty) {
      pane.requestFocus();

      return;
    }

    FocusTraversalPolicy.defaultTraversalRequestFocusCallback(
      ((last != null) && nodes.contains(last))
          ? last
          : nodes.firstWhere(
              (FocusNode node) =>
                  node.context
                      ?.findAncestorWidgetOfExactType<THProjectTreeNodeWidget>()
                      ?.isSelected ??
                  false,
              orElse: () => nodes.firstWhere(
                (FocusNode node) =>
                    node.context
                        ?.findAncestorWidgetOfExactType<
                          THProjectTreeNodeWidget
                        >() !=
                    null,
                orElse: () => nodes.first,
              ),
            ),
    );
  }

  /// Activates the tab [offset] tabs after the active one, going around at
  /// both ends.
  void _activateTabAtOffset(int offset) {
    final int tabCount = widget.window.openFileOrder.length;

    if (tabCount > 1) {
      mpLocator.mpGeneralController.setActiveTab(
        (widget.window.activeTabIndex + offset) % tabCount,
        window: widget.window,
      );
    }
  }

  /// Whether the currently focused widget is a text-editing field (e.g. a
  /// thconfig editor, a search box, a rename dialog), so that global,
  /// unmodified single-letter shortcuts (like plain "T") should not fire.
  bool _isTextInputFocused() {
    final BuildContext? focusedContext =
        FocusManager.instance.primaryFocus?.context;

    return focusedContext != null &&
        focusedContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  Future<void> _pickProjectAndRunTherion() {
    final MPPickProjectAndRunTherion pickProjectAndRunTherion =
        widget.pickProjectAndRunTherion ??
        MPDialogAux.pickProjectFileAndRunTherion;

    return pickProjectAndRunTherion(context);
  }

  /// Opens and runs a project only while the workspace has no loaded project.
  Future<void> _pickProjectAndRunTherionIfNoProject() {
    if (mpLocator.thProjectController.rootConfigPath.isNotEmpty) {
      return Future<void>.value();
    }

    return _pickProjectAndRunTherion();
  }

  /// Reruns Therion for the loaded project through the configured callback.
  /// Whether _Run Therion_ can run the open project: one is open, it has a
  /// configuration file, and the active tab isn't a loose file. See
  /// `docs/plans/2026-12-09-open-loose-th-th2-files.md`, decision 7.
  bool get _canRunTherionForOpenProject =>
      mpLocator.thProjectController.hasConfigRoot &&
      !mpLocator.mpGeneralController.isActiveTabLooseFile(widget.window);

  Future<void> _rerunTherionForOpenProject() {
    final MPRerunTherionForOpenProject rerunTherionForOpenProject =
        widget.rerunTherionForOpenProject ??
        MPDialogAux.rerunTherionForOpenProject;

    return rerunTherionForOpenProject(context);
  }

  /// Save As for the active tab's `Ctrl/Cmd+Shift+S` binding, routing to
  /// whichever controller type backs it.
  ///
  /// A TH2 result of `textHasProblems` is already shown by the text
  /// editor's banner, and `cancelled` reports nothing.
  Future<void> _saveActiveTabAs(MPGeneralController generalController) async {
    final List<String> openFileOrder = widget.window.openFileOrder;
    final int activeTabIndex = widget.window.activeTabIndex;

    if (openFileOrder.isEmpty ||
        (activeTabIndex < 0) ||
        (activeTabIndex >= openFileOrder.length)) {
      return;
    }

    final String activeFilename = openFileOrder[activeTabIndex];

    try {
      if (isTH2Tab(activeFilename)) {
        await generalController
            .getTH2FileEditControllerIfExists(activeFilename)
            ?.saveAsTH2File();
      } else {
        await generalController
            .getTextEditorControllerIfExists(activeFilename)
            ?.saveAs();
      }
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[MPWorkspaceWindowWidget] _saveActiveTabAs failed for $activeFilename',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Switches the active TH2 tab between the canvas and text mode. Does
  /// nothing on other tabs.
  void _toggleActiveTH2TabEditMode(MPGeneralController generalController) {
    final List<String> openFileOrder = widget.window.openFileOrder;
    final int activeTabIndex = widget.window.activeTabIndex;

    if (openFileOrder.isEmpty ||
        (activeTabIndex < 0) ||
        (activeTabIndex >= openFileOrder.length)) {
      return;
    }

    final String activeFilename = openFileOrder[activeTabIndex];

    if (!isTH2Tab(activeFilename)) {
      return;
    }

    generalController
        .getTH2FileEditControllerIfExists(activeFilename)
        ?.requestToggleEditMode();
  }

  /// Saves whichever controller type backs the active tab.
  Future<void> _saveActiveTab(MPGeneralController generalController) async {
    final List<String> openFileOrder = widget.window.openFileOrder;
    final int activeTabIndex = widget.window.activeTabIndex;

    if (openFileOrder.isEmpty ||
        (activeTabIndex < 0) ||
        (activeTabIndex >= openFileOrder.length)) {
      return;
    }

    final String activeFilename = openFileOrder[activeTabIndex];

    try {
      if (isTH2Tab(activeFilename)) {
        final TH2FileEditController? controller = generalController
            .getTH2FileEditControllerIfExists(activeFilename);

        if ((controller != null) && controller.canSave) {
          await controller.saveTH2File();
        }
      } else {
        await generalController
            .getTextEditorControllerIfExists(activeFilename)
            ?.save();
      }
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[MPWorkspaceWindowWidget] _saveActiveTab failed for $activeFilename',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
