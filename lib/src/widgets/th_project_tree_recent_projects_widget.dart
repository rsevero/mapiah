// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_recent_projects_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// One entry of the recent projects/files list, as shown: a `thconfig`
/// project, a `.th` opened as a project or a `.th2` opened on its own.
class _RecentProjectEntry {
  final int index;
  final String path;
  final bool exists;
  final bool isOpen;

  const _RecentProjectEntry({
    required this.index,
    required this.path,
    required this.exists,
    required this.isOpen,
  });

  String get name => p.basename(path);

  /// The icon of the entry's kind: the drawing and text file icons of the
  /// project tree for a `.th2` and a `.th`, the history icon for a
  /// `thconfig`. See `docs/plans/2026-12-09-open-loose-th-th2-files.md`,
  /// decision 5.
  IconData get kindIconData {
    switch (MPOpenFileAux.kindOf(path)) {
      case MPOpenFileKind.th2:
        return Icons.draw_outlined;
      case MPOpenFileKind.data:
        return Icons.description_outlined;
      case MPOpenFileKind.config:
        return Icons.history;
    }
  }

  bool get isEnabled => exists && !isOpen;

  String folderText(AppLocalizations appLocalizations) {
    if (!exists) {
      return appLocalizations.projectTreeRecentProjectNotFound;
    }

    return MPRecentProjectsAux.displayFolder(
      path,
      home: MPRecentProjectsAux.platformHome,
    );
  }

  /// The entries of [paths], checking now whether each file exists.
  static List<_RecentProjectEntry> fromPaths(
    List<String> paths, {
    required String openProjectPath,
  }) {
    return <_RecentProjectEntry>[
      for (int i = 0; i < paths.length; i++)
        _RecentProjectEntry(
          index: i,
          path: paths[i],
          exists: File(paths[i]).existsSync(),
          isOpen: paths[i] == openProjectPath,
        ),
    ];
  }
}

/// The name of a recent project with its folder (or "Not found") below.
class _RecentProjectLabel extends StatelessWidget {
  final _RecentProjectEntry entry;

  const _RecentProjectLabel({required this.entry});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(entry.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(
          entry.folderText(appLocalizations),
          style: textTheme.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// The project tree header's _Open recent project/file_ button and its
/// menu: the recent projects and files, then _Clear list_. Disabled while the list is
/// empty. Whether each file exists is checked when the menu opens.
class THProjectTreeRecentProjectsButton extends StatefulWidget {
  final MPOpenRecentProject? openRecentProject;

  const THProjectTreeRecentProjectsButton({super.key, this.openRecentProject});

  @override
  State<THProjectTreeRecentProjectsButton> createState() =>
      _THProjectTreeRecentProjectsButtonState();
}

class _THProjectTreeRecentProjectsButtonState
    extends State<THProjectTreeRecentProjectsButton> {
  final MenuController _menuController = MenuController();

  List<_RecentProjectEntry> _entries = const <_RecentProjectEntry>[];

  void _toggleMenu() {
    if (_menuController.isOpen) {
      _menuController.close();

      return;
    }

    setState(() {
      _entries = _RecentProjectEntry.fromPaths(
        mpLocator.mpRecentProjectsController.paths.toList(),
        openProjectPath: mpLocator.thProjectController.rootConfigPath,
      );
    });
    _menuController.open();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Observer(
      builder: (_) {
        final bool hasRecentProjects =
            mpLocator.mpRecentProjectsController.paths.isNotEmpty;

        return MenuAnchor(
          controller: _menuController,
          menuChildren: <Widget>[
            for (final _RecentProjectEntry entry in _entries)
              Tooltip(
                message: entry.path,
                child: MenuItemButton(
                  key: ValueKey<String>(
                    'THProjectTreeRecentProjectsMenuItem|${entry.index}',
                  ),
                  leadingIcon: Icon(
                    entry.isOpen ? Icons.check : entry.kindIconData,
                    size: mpSmallIconSize,
                  ),
                  onPressed: entry.isEnabled
                      ? () => unawaited(
                          (widget.openRecentProject ??
                              MPDialogAux.openRecentProject)(
                            context,
                            entry.path,
                          ),
                        )
                      : null,
                  child: _RecentProjectLabel(entry: entry),
                ),
              ),
            const Divider(),
            MenuItemButton(
              key: const ValueKey<String>('THProjectTreeRecentProjectsClear'),
              onPressed: mpLocator.mpRecentProjectsController.clear,
              child: Text(appLocalizations.projectTreeRecentProjectsClear),
            ),
          ],
          child: IconButton(
            key: const ValueKey<String>('THProjectTreeRecentProjectsButton'),
            icon: const Icon(Icons.history),
            iconSize: mpSmallIconSize,
            padding: EdgeInsets.zero,
            style: mpProjectTreeHeaderIconButtonStyle,
            constraints: const BoxConstraints(
              minWidth: mpProjectTreeRowHeight,
              minHeight: mpProjectTreeRowHeight,
            ),
            onPressed: hasRecentProjects ? _toggleMenu : null,
            tooltip: appLocalizations.projectTreeRecentProjectsTooltip,
          ),
        );
      },
    );
  }
}

/// The _Recent projects/files_ section of the empty project tree: one row
/// per entry; clicking one opens it. Nothing when the list is empty.
class THProjectTreeRecentProjectsList extends StatelessWidget {
  final MPOpenRecentProject? openRecentProject;

  const THProjectTreeRecentProjectsList({super.key, this.openRecentProject});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = AppLocalizations.of(context);

    return Observer(
      builder: (_) {
        final List<_RecentProjectEntry> entries = _RecentProjectEntry.fromPaths(
          mpLocator.mpRecentProjectsController.paths.toList(),
          openProjectPath: mpLocator.thProjectController.rootConfigPath,
        );

        if (entries.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: mpOverlayWindowPadding),
            Text(
              appLocalizations.projectTreeRecentProjectsCaption,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: mpButtonSpace),
            for (final _RecentProjectEntry entry in entries)
              Tooltip(
                message: entry.path,
                child: ListTile(
                  key: ValueKey<String>(
                    'THProjectTreeRecentProject|${entry.index}',
                  ),
                  dense: true,
                  enabled: entry.isEnabled,
                  leading: Icon(entry.kindIconData, size: mpSmallIconSize),
                  title: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    entry.folderText(appLocalizations),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onTap: () => unawaited(
                    (openRecentProject ?? MPDialogAux.openRecentProject)(
                      context,
                      entry.path,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
