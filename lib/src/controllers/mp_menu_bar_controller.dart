// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_recent_projects_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

/// The menu bar of macOS, for the active window. The other systems have none.
/// See `docs/plans/2026-12-27-macos-menu-bar.md`.
///
/// What enables a command comes from many places, not all of them observable,
/// but every change of them draws a frame. So the menus are made again
/// shortly after a frame, and sent only when they came out different.
class MPMenuBarController {
  final MPLocator _locator = MPLocator();

  Timer? _refreshTimer;

  /// What was last sent: see [_describe].
  String? _sentDescription;

  /// The menus open now. Sending new ones would close them.
  final Set<PlatformMenu> _openMenus = <PlatformMenu>{};

  AppLocalizations get _texts => _locator.appLocalizations;

  MPWorkspaceWindowController get _window =>
      _locator.mpGeneralController.activeWindow;

  /// Shows the menus from now on, on macOS.
  void start() {
    if (defaultTargetPlatform != TargetPlatform.macOS) {
      return;
    }

    WidgetsBinding.instance.addPersistentFrameCallback(
      (_) => _scheduleRefresh(),
    );

    /// Going to another window may draw nothing.
    reaction<MPWorkspaceWindowController>(
      (_) => _window,
      (_) => _scheduleRefresh(),
    );
  }

  void _scheduleRefresh() {
    if (_refreshTimer?.isActive ?? false) {
      return;
    }

    _refreshTimer = Timer(mpMenuBarRefreshDelay, refresh);
  }

  /// Sends the menus, unless they are the ones shown or one is open.
  void refresh() {
    if (_openMenus.isNotEmpty) {
      return;
    }

    final List<PlatformMenu> menus = buildMenus();
    final String description = _describe(menus);

    if (description == _sentDescription) {
      return;
    }

    _sentDescription = description;
    WidgetsBinding.instance.platformMenuDelegate.setMenus(menus);
    MPDesktopAux.setMenuRoles(
      windowMenuIndex: menus.length - 2,
      helpMenuIndex: menus.length - 1,
    );
  }

  @visibleForTesting
  List<PlatformMenu> buildMenus() => <PlatformMenu>[
    _mapiahMenu(),
    _fileMenu(),
    _editMenu(),
    _viewMenu(),
    _drawMenu(),
    _elementMenu(),
    _projectMenu(),
    _windowMenu(),
    _helpMenu(),
  ];

  PlatformMenu _mapiahMenu() => _menu(_texts.appTitle, <List<PlatformMenuItem>>[
    <PlatformMenuItem>[
      _item(
        _texts.mapiahHomeAboutMapiahDialog,
        _withContext(MPDialogAux.showAboutDialog),
      ),
    ],
    <PlatformMenuItem>[
      _windowItem(MPShortcut.settings, _texts.menuBarSettings),
    ],
    const <PlatformMenuItem>[
      PlatformProvidedMenuItem(
        type: PlatformProvidedMenuItemType.servicesSubmenu,
      ),
    ],
    <PlatformMenuItem>[
      _systemItem(
        MPSystemMenuAction.hide,
        _texts.menuBarHide,
        const SingleActivator(LogicalKeyboardKey.keyH, meta: true),
      ),
      _systemItem(
        MPSystemMenuAction.hideOthers,
        _texts.menuBarHideOthers,
        const SingleActivator(LogicalKeyboardKey.keyH, meta: true, alt: true),
      ),
      _systemItem(MPSystemMenuAction.showAll, _texts.menuBarShowAll),
    ],
    <PlatformMenuItem>[
      // Also with a dialog open, as in every program.
      PlatformMenuItem(
        label: _texts.menuBarQuit,
        shortcut: _activatorOf(MPShortcut.quit),
        onSelected: MPDesktopAux.quit,
      ),
    ],
  ]);

  PlatformMenu _fileMenu() =>
      _menu(_texts.menuBarFile, <List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          _windowItem(MPShortcut.newProject, _texts.menuBarNewProject),
        ],
        <PlatformMenuItem>[
          _windowItem(MPShortcut.openProject, _texts.menuBarOpen),
          _windowItem(
            MPShortcut.openProjectAndRunTherion,
            _texts.menuBarOpenAndRunTherion,
          ),
          _recentMenu(),
        ],
        <PlatformMenuItem>[
          _windowItem(MPShortcut.closeTab, _texts.menuBarCloseTab),
          _item(
            _texts.mapiahCloseProjectButtonTooltip,
            _locator.thProjectController.rootConfigPath.isEmpty
                ? null
                : _withContext(MPDialogAux.closeOpenProject),
          ),
        ],
        <PlatformMenuItem>[
          _windowItem(MPShortcut.save, _texts.mpButtonSave),
          _windowItem(MPShortcut.saveAs, _texts.menuBarSaveAs),
          _windowItem(MPShortcut.saveAll, _texts.mpSaveAllTooltip),
        ],
      ]);

  /// The recent projects and files. Two can have the same name, as most
  /// configuration files do, so each one has its folder.
  PlatformMenu _recentMenu() {
    final List<String> paths = _isBlocked
        ? const <String>[]
        : _locator.mpRecentProjectsController.paths.toList();
    final String openPath = _locator.thProjectController.rootConfigPath;

    return _menu(_texts.menuBarOpenRecent, <List<PlatformMenuItem>>[
      if (paths.isNotEmpty) ...<List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          for (final String path in paths)
            _item(
              '${p.basename(path)} — ${MPRecentProjectsAux.displayFolder(path, home: MPRecentProjectsAux.platformHome)}',
              (path == openPath)
                  ? null
                  : _withContext(
                      (BuildContext context) =>
                          MPDialogAux.openRecentProject(context, path),
                    ),
            ),
        ],
        <PlatformMenuItem>[
          _item(
            _texts.projectTreeRecentProjectsClear,
            _locator.mpRecentProjectsController.clear,
          ),
        ],
      ],
    ]);
  }

  /// Its commands act where the focus is: see `MPEditCommandAux`.
  PlatformMenu _editMenu() => _menu(
    _texts.menuBarEdit,
    <List<PlatformMenuItem>>[
      <PlatformMenuItem>[
        _windowItem(MPShortcut.undo, _texts.textEditorUndoTooltip),
        _windowItem(MPShortcut.redo, _texts.textEditorRedoTooltip),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.cut, _texts.th2ElementTreeCut),
        _windowItem(MPShortcut.copy, _texts.th2ElementTreeCopy),
        _windowItem(MPShortcut.paste, _texts.menuBarPaste),
        _windowItem(MPShortcut.duplicate, _texts.th2ElementTreeDuplicate),
        _windowItem(MPShortcut.remove, _texts.th2ElementTreeDelete),
        _windowItem(MPShortcut.selectAll, _texts.menuBarSelectAll),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.find, _texts.textEditorFindTooltip),
        _windowItem(MPShortcut.findNext, _texts.menuBarFindNext),
        _windowItem(MPShortcut.findPrevious, _texts.menuBarFindPrevious),
        _windowItem(MPShortcut.replace, _texts.textEditorReplaceButton),
        _windowItem(MPShortcut.searchInFiles, _texts.projectSearchOpenTooltip),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.toggleComment, _texts.textEditorToggleComment),
        _windowItem(
          MPShortcut.autocomplete,
          _texts.mpSettingsSettingTextEditorAutocomplete,
        ),
      ],
    ],
  );

  PlatformMenu _viewMenu() =>
      _menu(_texts.menuBarView, <List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          _windowItem(MPShortcut.zoomIn, _texts.th2FileEditPageZoomIn),
          _windowItem(MPShortcut.zoomOut, _texts.th2FileEditPageZoomOut),
          _windowItem(
            MPShortcut.zoomOneToOne,
            _texts.th2FileEditPageZoomOneToOne,
          ),
          _menu(_texts.menuBarZoomTo, <List<PlatformMenuItem>>[
            <PlatformMenuItem>[
              _windowItem(
                MPShortcut.zoomToSelection,
                _texts.th2FileEditPageZoomToSelection,
              ),
              _windowItem(
                MPShortcut.zoomToSelectionWindow,
                _texts.th2FileEditPageZoomToSelectionWindow,
              ),
              _windowItem(
                MPShortcut.zoomToScrap,
                _texts.th2FileEditPageZoomOutScrap,
              ),
              _windowItem(
                MPShortcut.zoomToFile,
                _texts.th2FileEditPageZoomOutFile,
              ),
            ],
          ]),
        ],
        <PlatformMenuItem>[
          _windowItem(
            MPShortcut.panToOtherLineEnd,
            _texts.th2FileEditPagePanToOtherLineEnd,
          ),
        ],
        <PlatformMenuItem>[_showOrHideMenu()],
        <PlatformMenuItem>[
          _windowItem(
            MPShortcut.toggleTextMode,
            (_activeDrawing?.editMode == TH2EditMode.text)
                ? _texts.th2EditModeCanvasTooltip
                : _texts.th2EditModeTextTooltip,
          ),
        ],
        <PlatformMenuItem>[
          PlatformMenuItem(
            label: _texts.menuBarFullScreen,
            shortcut: const SingleActivator(
              LogicalKeyboardKey.keyF,
              meta: true,
              control: true,
            ),
            onSelected: _toggleFullScreen,
          ),
        ],
      ]);

  /// With several windows, macOS would take the one with the focus, which can
  /// be an option window.
  void _toggleFullScreen() {
    if (_locator.mpWindowHost.supportsMultipleWindows) {
      _locator.mpWindowHost.toggleFullScreen(_window);
    } else {
      MPDesktopAux.performSystemMenuAction(MPSystemMenuAction.toggleFullScreen);
    }
  }

  /// The names say what each command does now, as those of the buttons.
  PlatformMenu _showOrHideMenu() {
    final TH2FileEditController? drawing = _activeDrawing;
    final Iterable<MPRuntimeImageInsertConfigMixin> images =
        drawing?.th2File.getImages() ??
        const <MPRuntimeImageInsertConfigMixin>[];
    final bool areImagesVisible = images.every(
      (MPRuntimeImageInsertConfigMixin image) => image.isVisible,
    );
    final bool areGridsVisible = images
        .map((MPRuntimeImageInsertConfigMixin image) => image.asXVIImage)
        .nonNulls
        .every(
          (MPRuntimeXVIImageInsertConfigMixin image) => image.isGridVisible,
        );
    final bool hasSelection =
        drawing?.selectionController.mpSelectedElementsLogical.isNotEmpty ??
        false;

    return _menu(_texts.menuBarShowOrHide, <List<PlatformMenuItem>>[
      <PlatformMenuItem>[
        _windowItem(
          MPShortcut.toggleHidden,
          hasSelection
              ? _texts.th2FileEditPageHideSelectedElements
              : _texts.th2FileEditPageShowAllHiddenElements,
        ),
        _windowItem(
          MPShortcut.toggleImages,
          areImagesVisible
              ? _texts.th2FileEditPageToggleAllImagesVisibilityHideAllTooltip
              : _texts.th2FileEditPageToggleAllImagesVisibilityShowAllTooltip,
        ),
        _windowItem(
          MPShortcut.toggleGrids,
          areGridsVisible
              ? _texts.th2FileEditPageToggleAllGridsVisibilityHideAllTooltip
              : _texts.th2FileEditPageToggleAllGridsVisibilityShowAllTooltip,
        ),
        _windowItem(
          MPShortcut.toggleDirectionTicks,
          _texts.th2FileEditPageToggleDirectionTicks,
        ),
        _windowItem(MPShortcut.toggleLoupe, _texts.th2FileEditPageToggleLoupe),
      ],
    ]);
  }

  PlatformMenu _drawMenu() => _menu(
    _texts.menuBarDraw,
    <List<PlatformMenuItem>>[
      <PlatformMenuItem>[
        _windowItem(MPShortcut.selectTool, _texts.th2FileEditPageSelectTool),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.addPoint, _texts.th2FileEditPageAddPoint),
        _windowItem(MPShortcut.addLine, _texts.th2FileEditPageAddLine),
        _windowItem(
          MPShortcut.addFreehandLine,
          _texts.th2FileEditPageAddFreehandLine,
        ),
        _windowItem(MPShortcut.addArea, _texts.th2FileEditPageAddArea),
        _windowItem(MPShortcut.addImage, _texts.th2FileEditPageAddImageButton),
        _windowItem(MPShortcut.addScrap, _texts.th2FileEditPageAddScrapButton),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.nextScrap, _texts.menuBarNextScrap),
        _windowItem(
          MPShortcut.changeImage,
          _texts.th2FileEditPageChangeImageTool,
        ),
      ],
    ],
  );

  /// What changes the selected elements.
  PlatformMenu _elementMenu() => _menu(
    _texts.menuBarElement,
    <List<PlatformMenuItem>>[
      <PlatformMenuItem>[
        _windowItem(MPShortcut.openOptions, _texts.th2ElementTreeScrapOptions),
        _windowItem(MPShortcut.editLine, _texts.th2FileEditPageNodeEditTool),
      ],
      <PlatformMenuItem>[
        _windowItem(
          MPShortcut.toggleReverse,
          _texts.th2FileEditPageReverseLine,
        ),
        _windowItem(
          MPShortcut.toggleSmooth,
          _texts.th2FileEditPageSmoothLineSegments,
        ),
        _windowItem(
          MPShortcut.toggleClose,
          _texts.th2FileEditPageToggleCloseOption,
        ),
        _windowItem(
          MPShortcut.toggleVisibility,
          _texts.th2FileEditPageToggleVisibilityOption,
        ),
        _windowItem(
          MPShortcut.toggleBorder,
          _texts.th2FileEditPageToggleSlopeBorderOption,
        ),
      ],
      <PlatformMenuItem>[
        _windowItem(
          MPShortcut.joinLines,
          _texts.th2FileEditPageJoinLinesAtCoincidingExtremities,
        ),
        _windowItem(
          MPShortcut.splitLinesAtCrossings,
          _texts.th2FileEditPageSplitLinesAtCrossings,
        ),
        _windowItem(
          MPShortcut.splitLineAtPoints,
          _texts.th2FileEditPageSplitLineAtSelectedEndPoints,
        ),
        _windowItem(
          MPShortcut.addLinePoints,
          _texts.th2FileEditPageAddLineSegments,
        ),
        _menu(_texts.th2FileEditPageSimplifyLines, <List<PlatformMenuItem>>[
          <PlatformMenuItem>[
            _windowItem(
              MPShortcut.simplifyLines,
              _texts.th2FileEditPageSimplifyLines,
            ),
            _windowItem(
              MPShortcut.simplifyLinesToBezier,
              _texts.th2FileEditPageSimplifyLinesForcingBezier,
            ),
            _windowItem(
              MPShortcut.simplifyLinesToStraight,
              _texts.th2FileEditPageSimplifyLinesForcingStraight,
            ),
            _windowItem(
              MPShortcut.simplifyLinesInteractively,
              _texts.th2FileEditPageInteractiveSimplifyLines,
            ),
          ],
        ]),
        _menu(_texts.menuBarConvert, <List<PlatformMenuItem>>[
          <PlatformMenuItem>[
            _windowItem(
              MPShortcut.convertToBezier,
              _texts.th2FileEditPageConvertLineSegmentsToBezier,
            ),
            _windowItem(
              MPShortcut.convertToStraight,
              _texts.th2FileEditPageConvertLineSegmentsToStraight,
            ),
          ],
        ]),
        _windowItem(
          MPShortcut.createMapConnectionLines,
          _texts.th2FileEditPageCreateMapConnectionLines,
        ),
      ],
      <PlatformMenuItem>[
        _windowItem(MPShortcut.mergeAreas, _texts.th2FileEditPageMergeAreas),
      ],
      <PlatformMenuItem>[
        _menu(_texts.menuBarMirror, <List<PlatformMenuItem>>[
          <PlatformMenuItem>[
            _windowItem(
              MPShortcut.mirrorHorizontally,
              _texts.th2FileEditPageMirrorElementsHorizontally,
            ),
            _windowItem(
              MPShortcut.mirrorVertically,
              _texts.th2FileEditPageMirrorElementsVertically,
            ),
          ],
        ]),
        _menu(_texts.menuBarOrder, <List<PlatformMenuItem>>[
          <PlatformMenuItem>[
            _windowItem(
              MPShortcut.bringForward,
              _texts.th2ElementTreeBringForward,
            ),
            _windowItem(
              MPShortcut.sendBackward,
              _texts.th2ElementTreeSendBackward,
            ),
            _windowItem(
              MPShortcut.bringToFront,
              _texts.th2ElementTreeBringToFront,
            ),
            _windowItem(MPShortcut.sendToBack, _texts.th2ElementTreeSendToBack),
          ],
        ]),
      ],
    ],
  );

  /// The commands of the project's row in the project tree.
  PlatformMenu _projectMenu() => _menu(
    _texts.menuBarProject,
    <List<PlatformMenuItem>>[
      <PlatformMenuItem>[
        _windowItem(MPShortcut.runTherion, _texts.projectTreeRunTherionButton),
      ],
      <PlatformMenuItem>[
        _projectItem(
          _texts.projectTreeRenameStation,
          (BuildContext context, THProjectNode root) =>
              MPDialogAux.renameStation(context, node: root),
        ),
        _projectItem(
          _texts.projectTreeRenameSurvey,
          (BuildContext context, THProjectNode _) =>
              MPDialogAux.renameSurvey(context),
        ),
        _projectItem(
          _texts.projectTreeRenameScrap,
          (BuildContext context, THProjectNode root) =>
              MPDialogAux.renameScrap(context, node: root),
        ),
      ],
      <PlatformMenuItem>[
        _projectItem(
          _texts.projectTreeEquateStations,
          (BuildContext context, THProjectNode root) =>
              MPDialogAux.equateStations(context, node: root),
        ),
        _projectItem(
          _texts.projectTreeFixStation,
          (BuildContext context, THProjectNode root) =>
              MPDialogAux.fixStation(context, node: root),
        ),
        _projectItem(
          _texts.projectTreeJoin,
          (BuildContext context, THProjectNode root) =>
              MPDialogAux.join(context, node: root),
        ),
        _projectItem(_texts.projectTreeJoins, (
          BuildContext context,
          THProjectNode _,
        ) {
          final MPWorkspaceWindowController window = _window;

          return MPDialogAux.joins(
            context,
            onShow: (THWrittenJoin written) =>
                THProjectTreeNodeWidget.showJoin(window, written),
          );
        }),
        _projectItem(
          _texts.projectTreeCoordinateSystems,
          (BuildContext context, THProjectNode _) =>
              MPDialogAux.coordinateSystems(context),
        ),
      ],
      <PlatformMenuItem>[
        for (final bool redo in <bool>[false, true])
          if (MPProjectUndoAux.lastCommandItem(redo: redo)
              case final MPProjectUndoItem item)
            _item(item.label, item.onSelected),
      ],
    ].where((List<PlatformMenuItem> group) => group.isNotEmpty).toList(),
  );

  /// The `.th2` file of the active tab, if it is one.
  TH2FileEditController? get _activeDrawing {
    final String? filename = _window.activeFilename;

    return (filename == null)
        ? null
        : _locator.mpGeneralController.getTH2FileEditControllerIfExists(
            filename,
          );
  }

  /// A command for the whole project, disabled without one and while it is
  /// being read.
  PlatformMenuItem _projectItem(
    String label,
    Future<void> Function(BuildContext context, THProjectNode root) action,
  ) {
    final THProjectController project = _locator.thProjectController;

    return _item(
      label,
      (project.isParsing || !project.hasConfigRoot)
          ? null
          : _withContext((BuildContext context) async {
              final THProjectNode? root = project.projectRootNode;

              if (root != null) {
                await action(context, root);
              }
            }),
    );
  }

  /// macOS adds the list of windows to it.
  PlatformMenu _windowMenu() =>
      _menu(_texts.menuBarWindow, <List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          _systemItem(
            MPSystemMenuAction.minimize,
            _texts.menuBarMinimize,
            const SingleActivator(LogicalKeyboardKey.keyM, meta: true),
          ),
          _systemItem(MPSystemMenuAction.zoom, _texts.menuBarZoom),
        ],
        <PlatformMenuItem>[
          _windowItem(MPShortcut.nextTab, _texts.menuBarNextTab),
          _windowItem(MPShortcut.previousTab, _texts.menuBarPreviousTab),
        ],
        <PlatformMenuItem>[
          _systemItem(
            MPSystemMenuAction.bringAllToFront,
            _texts.menuBarBringAllToFront,
          ),
        ],
      ]);

  /// macOS adds the search field to it.
  PlatformMenu _helpMenu() =>
      _menu(_texts.helpDialogTooltip, <List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          _windowItem(MPShortcut.help, _texts.menuBarMapiahHelp),
          _windowItem(
            MPShortcut.keyboardShortcuts,
            _texts.mapiahKeyboardShortcutsTitle,
          ),
        ],
      ]);

  /// Whether the window can't take commands: a dialog, or a page as the
  /// settings, is open over it. The keys of the window don't act then either.
  ///
  /// An option window with its own native window has a navigator of its own,
  /// with the lists opened from it.
  bool get _isBlocked {
    final BuildContext? focused = FocusManager.instance.primaryFocus?.context;

    return (_window.navigatorKey.currentState?.canPop() ?? true) ||
        ((focused != null) &&
            (Navigator.maybeOf(focused, rootNavigator: true)?.canPop() ??
                false));
  }

  /// Each list of [groups] is apart from the next by a line.
  PlatformMenu _menu(String label, List<List<PlatformMenuItem>> groups) {
    late final PlatformMenu menu;

    menu = PlatformMenu(
      label: label,
      onOpen: () => _openMenus.add(menu),
      onClose: () {
        _openMenus.remove(menu);
        // Not at once: the item chosen comes after its menu closes.
        _scheduleRefresh();
      },
      menus: <PlatformMenuItem>[
        for (final List<PlatformMenuItem> members in groups)
          PlatformMenuItemGroup(members: members),
      ],
    );

    return menu;
  }

  /// Disabled without [onSelected], and while the window is blocked.
  PlatformMenuItem _item(
    String label,
    VoidCallback? onSelected, {
    MenuSerializableShortcut? shortcut,
  }) => PlatformMenuItem(
    label: label,
    shortcut: shortcut,
    onSelected: _isBlocked ? null : onSelected,
  );

  /// A command of the active window. What it does is asked for again when it
  /// is chosen.
  PlatformMenuItem _windowItem(MPShortcut command, String label) => _item(
    label,
    (_window.commandAction?.call(command) == null)
        ? null
        : () => _window.commandAction?.call(command)?.call(),
    shortcut: _activatorOf(command),
  );

  /// Something macOS does itself.
  PlatformMenuItem _systemItem(
    MPSystemMenuAction action,
    String label, [
    MenuSerializableShortcut? shortcut,
  ]) => PlatformMenuItem(
    label: label,
    shortcut: shortcut,
    onSelected: () => MPDesktopAux.performSystemMenuAction(action),
  );

  VoidCallback _withContext(FutureOr<void> Function(BuildContext) action) =>
      () {
        final BuildContext? context = _window.navigatorKey.currentContext;

        if (context != null) {
          unawaited(Future<void>.value(action(context)));
        }
      };

  /// The keys of [command] shown in its item, which macOS also obeys when
  /// nothing in Mapiah used them. Not those without ⌘, ⌃ or ⌥, other than the
  /// function keys: a letter would act wherever the focus is.
  static MenuSerializableShortcut? _activatorOf(MPShortcut command) {
    final MPShortcutKeys? keys =
        command.keys
            .where(
              (MPShortcutKeys keys) => keys.main || keys.control || keys.alt,
            )
            .firstOrNull ??
        command.keys
            .where((MPShortcutKeys keys) => _functionKeys.contains(keys.key))
            .firstOrNull;

    if (keys == null) {
      return null;
    }

    final String? character = keys.character;

    if (character != null) {
      return CharacterActivator(
        character,
        meta: keys.main,
        control: keys.control,
        alt: keys.alt,
      );
    }

    return SingleActivator(
      keys.key!,
      meta: keys.main,
      control: keys.control,
      alt: keys.alt,
      shift: keys.shift,
    );
  }

  static final Set<LogicalKeyboardKey> _functionKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.f1,
    LogicalKeyboardKey.f2,
    LogicalKeyboardKey.f3,
    LogicalKeyboardKey.f4,
    LogicalKeyboardKey.f5,
    LogicalKeyboardKey.f6,
    LogicalKeyboardKey.f7,
    LogicalKeyboardKey.f8,
    LogicalKeyboardKey.f9,
    LogicalKeyboardKey.f10,
    LogicalKeyboardKey.f11,
    LogicalKeyboardKey.f12,
  };

  /// Everything of [items] that shows, to tell if they changed.
  static String _describe(List<PlatformMenuItem> items) {
    final StringBuffer buffer = StringBuffer();

    for (final PlatformMenuItem item in items) {
      buffer
        ..write(item.label)
        ..write('|${item.onSelected != null}')
        ..write(
          '|${item.shortcut?.serializeForMenu().toChannelRepresentation()}',
        )
        ..write('(')
        ..write(_describe(item.members))
        ..write(_describe((item is PlatformMenu) ? item.menus : const []))
        ..writeln(')');
    }

    return buffer.toString();
  }
}
