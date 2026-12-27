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
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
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
    _viewMenu(),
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

  PlatformMenu _viewMenu() =>
      _menu(_texts.menuBarView, <List<PlatformMenuItem>>[
        <PlatformMenuItem>[
          _systemItem(
            MPSystemMenuAction.toggleFullScreen,
            _texts.menuBarFullScreen,
            const SingleActivator(
              LogicalKeyboardKey.keyF,
              meta: true,
              control: true,
            ),
          ),
        ],
      ]);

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
  bool get _isBlocked => _window.navigatorKey.currentState?.canPop() ?? true;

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
