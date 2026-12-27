// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';

/// Picks a folder, starting at the given one; `null` when cancelled.
typedef MPNewProjectDirectoryPicker = Future<String?> Function(
  String initialDirectory,
);

/// Creates a new project's files in the given folder and returns its
/// configuration file path.
typedef MPNewProjectCreator = Future<String> Function(String folder);

/// Asks for a new project's folder, which names the project, and creates the
/// project in it. The folder is picked with _Browse..._ or made with _Create
/// folder_; none is chosen at first. Closes with the configuration file's
/// path, or `null` when cancelled. See
/// `docs/plans/2026-12-07-new-project.md`, §3 decision 3.
class MPNewProjectDialogWidget extends StatefulWidget {
  /// Where _Browse..._ starts and where _Create folder_ makes the folder
  /// while no folder is chosen.
  final String initialLocation;
  final MPNewProjectDirectoryPicker pickDirectory;
  final MPNewProjectCreator createProject;

  const MPNewProjectDialogWidget({
    super.key,
    required this.initialLocation,
    required this.pickDirectory,
    this.createProject = MPNewProjectAux.createProject,
  });

  /// Shows the dialog over [context] and returns the created project's
  /// configuration file path, or `null`.
  static Future<String?> show(
    BuildContext context, {
    required String initialLocation,
    required MPNewProjectDirectoryPicker pickDirectory,
    MPNewProjectCreator createProject = MPNewProjectAux.createProject,
  }) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => MPNewProjectDialogWidget(
        initialLocation: initialLocation,
        pickDirectory: pickDirectory,
        createProject: createProject,
      ),
    );
  }

  @override
  State<MPNewProjectDialogWidget> createState() =>
      _MPNewProjectDialogWidgetState();
}

class _MPNewProjectDialogWidgetState extends State<MPNewProjectDialogWidget> {
  /// The project folder; `null` until one is chosen.
  String? _folder;

  String? _createError;

  bool _isBusy = false;

  /// Where _Browse..._ starts and _Create folder_ makes its folder.
  String get _startFolder => _folder ?? widget.initialLocation;

  /// Why the project can't be created in the chosen folder, or `null` if it
  /// can or no folder is chosen.
  String? _problem(AppLocalizations appLocalizations) {
    final String? folder = _folder;

    if (folder == null) {
      return null;
    }

    final String? nameProblem = _nameProblemText(
      appLocalizations,
      MPNewProjectAux.validateFolderName(folder),
    );

    if (nameProblem != null) {
      return nameProblem;
    }

    switch (_folderState(folder)) {
      case MPNewProjectFolderState.missing:
        return appLocalizations.projectTreeNewProjectFolderMissing;
      case MPNewProjectFolderState.clashes:
        return appLocalizations.projectTreeNewProjectFolderClashes(
          _clashingNames(folder).join(', '),
        );
      case MPNewProjectFolderState.usable:
        return null;
    }
  }

  MPNewProjectFolderState _folderState(String folder) {
    try {
      return MPNewProjectAux.folderState(folder);
    } catch (_) {
      /// A folder that can't be checked isn't used.
      return MPNewProjectFolderState.missing;
    }
  }

  List<String> _clashingNames(String folder) {
    try {
      return MPNewProjectAux.clashingNames(folder);
    } catch (_) {
      return const <String>[];
    }
  }

  Future<void> _browse() async {
    final String? picked = await widget.pickDirectory(_startFolder);

    if (!mounted || (picked == null) || picked.isEmpty) {
      return;
    }

    setState(() {
      _folder = picked;
      _createError = null;
    });
  }

  Future<void> _createFolder() async {
    final String? created = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) =>
          _MPNewProjectCreateFolderDialog(parent: _startFolder),
    );

    if (!mounted || (created == null)) {
      return;
    }

    setState(() {
      _folder = created;
      _createError = null;
    });
  }

  Future<void> _create() async {
    final String? folder = _folder;

    if (_isBusy ||
        (folder == null) ||
        (_problem(MPLocator().appLocalizations) != null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _createError = null;
    });

    try {
      final String configPath = await widget.createProject(folder);

      if (mounted) {
        Navigator.of(context).pop(configPath);
      }
    } catch (error) {
      MPLocator().mpLog.e(
        'Creating the project in $folder failed',
        error: error,
      );

      if (mounted) {
        setState(() {
          _isBusy = false;
          _createError = MPLocator().appLocalizations
              .projectTreeNewProjectCreateFailed('$error');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String? folder = _folder;
    final String? problem = _problem(appLocalizations);
    final List<String> paths = ((folder != null) && (problem == null))
        ? MPNewProjectAux.plannedPaths(folder)
        : const <String>[];
    final bool canCreate = (folder != null) && (problem == null) && !_isBusy;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Focus(
        autofocus: true,
        child: MPDialogKeysWidget(
          child: AlertDialog(
            contentPadding: EdgeInsets.zero,
            content: SizedBox(
              width: mpNewProjectDialogWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            appLocalizations.projectTreeNewProjectButton,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: mpButtonSpace),
                          Text(
                            appLocalizations.projectTreeNewProjectFolderLabel,
                            style: theme.textTheme.labelMedium,
                          ),
                          Text(
                            folder ??
                                appLocalizations.projectTreeNewProjectNoFolder,
                            key: const ValueKey<String>(
                              'MPNewProjectDialogFolder',
                            ),
                            style: (folder == null)
                                ? TextStyle(color: theme.hintColor)
                                : null,
                          ),
                          const SizedBox(height: mpButtonSpace),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: mpButtonSpace,
                            runSpacing: mpButtonSpace,
                            children: [
                              OutlinedButton(
                                key: const ValueKey<String>(
                                  'MPNewProjectDialogBrowse',
                                ),
                                onPressed: _isBusy
                                    ? null
                                    : () => unawaited(_browse()),
                                child: Text(
                                  appLocalizations.projectTreeNewProjectBrowse,
                                ),
                              ),
                              OutlinedButton(
                                key: const ValueKey<String>(
                                  'MPNewProjectDialogCreateFolder',
                                ),
                                onPressed: _isBusy
                                    ? null
                                    : () => unawaited(_createFolder()),
                                child: Text(
                                  appLocalizations
                                      .projectTreeNewProjectCreateFolder,
                                ),
                              ),
                            ],
                          ),
                          if (folder != null) ...[
                            const SizedBox(height: mpButtonSpace),
                            Text(
                              appLocalizations.projectTreeNewProjectNameLabel,
                              style: theme.textTheme.labelMedium,
                            ),
                            Text(
                              MPNewProjectAux.projectName(folder),
                              key: const ValueKey<String>(
                                'MPNewProjectDialogName',
                              ),
                            ),
                          ],
                          if (problem != null) ...[
                            const SizedBox(height: mpButtonSpace),
                            Text(
                              problem,
                              key: const ValueKey<String>(
                                'MPNewProjectDialogProblem',
                              ),
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                          if (paths.isNotEmpty) ...[
                            const SizedBox(height: mpButtonSpace),
                            Text(
                              appLocalizations
                                  .projectTreeNewProjectFilesToBeCreated,
                              style: theme.textTheme.labelMedium,
                            ),
                            Column(
                              key: const ValueKey<String>(
                                'MPNewProjectDialogPreview',
                              ),
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (final String path in paths)
                                  SelectableText(
                                    path,
                                    style: theme.textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ],
                          if (_createError != null) ...[
                            const SizedBox(height: mpButtonSpace),
                            Text(
                              _createError!,
                              key: const ValueKey<String>(
                                'MPNewProjectDialogError',
                              ),
                              style: TextStyle(color: theme.colorScheme.error),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  MPDialogBottomWidget(
                    child: MPDialogButtonsWidget(
                      buttons: <MPDialogButton>[
                        MPDialogButton(
                          key: const ValueKey<String>(
                            'MPNewProjectDialogCancel',
                          ),
                          label: appLocalizations.mpButtonCancel,
                          onPressed: () => Navigator.of(context).pop(),
                          role: MPDialogButtonRole.cancel,
                        ),
                        MPDialogButton(
                          key: const ValueKey<String>(
                            'MPNewProjectDialogCreate',
                          ),
                          label: appLocalizations.mpButtonCreate,
                          onPressed: canCreate
                              ? () => unawaited(_create())
                              : null,
                          role: MPDialogButtonRole.main,
                          style: MPDialogButtonStyle.elevated,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The localized text for a name problem, or `null` for none.
String? _nameProblemText(
  AppLocalizations appLocalizations,
  MPNewProjectNameProblem? problem,
) {
  switch (problem) {
    case MPNewProjectNameProblem.empty:
      return appLocalizations.projectTreeNewProjectNameEmpty;
    case MPNewProjectNameProblem.startsWithDash:
      return appLocalizations.projectTreeNewProjectNameStartsWithDash;
    case MPNewProjectNameProblem.invalidCharacters:
      return appLocalizations.projectTreeNewProjectNameInvalidCharacters;
    case MPNewProjectNameProblem.tooLong:
      return appLocalizations.projectTreeNewProjectNameTooLong(
        mpNewProjectNameMaxLength,
      );
    case null:
      return null;
  }
}

/// Asks for a folder name and creates the folder inside [parent]. Closes
/// with the new folder's path, or `null` when cancelled.
class _MPNewProjectCreateFolderDialog extends StatefulWidget {
  final String parent;

  const _MPNewProjectCreateFolderDialog({required this.parent});

  @override
  State<_MPNewProjectCreateFolderDialog> createState() =>
      _MPNewProjectCreateFolderDialogState();
}

class _MPNewProjectCreateFolderDialogState
    extends State<_MPNewProjectCreateFolderDialog> {
  final TextEditingController _nameController = TextEditingController();

  String? _createError;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.removeListener(_onNameChanged);
    _nameController.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    setState(() {
      _createError = null;
    });
  }

  String get _name => MPNewProjectAux.normalizeName(_nameController.text);

  String? _problem(AppLocalizations appLocalizations) {
    final String? nameProblem = _nameProblemText(
      appLocalizations,
      MPNewProjectAux.validateName(_name),
    );

    if (nameProblem != null) {
      return nameProblem;
    }

    try {
      if (MPNewProjectAux.nameTaken(widget.parent, _name)) {
        return appLocalizations.projectTreeNewProjectFolderNameTaken;
      }
    } catch (_) {
      /// Checked again when creating.
    }

    return null;
  }

  void _create() {
    if (_problem(MPLocator().appLocalizations) != null) {
      return;
    }

    try {
      final String folder = MPNewProjectAux.createFolder(widget.parent, _name);

      Navigator.of(context).pop(folder);
    } catch (error) {
      MPLocator().mpLog.e(
        'Creating the folder $_name in ${widget.parent} failed',
        error: error,
      );
      setState(() {
        _createError = MPLocator().appLocalizations
            .projectTreeNewProjectCreateFolderFailed('$error');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String? problem = _problem(appLocalizations);
    final bool showsProblem =
        (problem != null) && _nameController.text.isNotEmpty;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: MPDialogKeysWidget(
        child: AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: SizedBox(
            width: mpNewProjectDialogWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          appLocalizations.projectTreeNewProjectCreateFolder,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: mpButtonSpace),
                        Text(
                          appLocalizations.projectTreeNewProjectCreateFolderIn(
                            widget.parent,
                          ),
                          key: const ValueKey<String>(
                            'MPNewProjectCreateFolderParent',
                          ),
                        ),
                        const SizedBox(height: mpButtonSpace),
                        TextField(
                          key: const ValueKey<String>(
                            'MPNewProjectCreateFolderName',
                          ),
                          controller: _nameController,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText: appLocalizations
                                .projectTreeNewProjectFolderNameLabel,
                            errorText: showsProblem ? problem : null,
                            helperText: appLocalizations
                                .projectTreeNewProjectFolderNameHelper,
                          ),
                          onSubmitted: (_) => _create(),
                        ),
                        if (_createError != null) ...[
                          const SizedBox(height: mpButtonSpace),
                          Text(
                            _createError!,
                            key: const ValueKey<String>(
                              'MPNewProjectCreateFolderError',
                            ),
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                MPDialogBottomWidget(
                  child: MPDialogButtonsWidget(
                    buttons: <MPDialogButton>[
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPNewProjectCreateFolderCancel',
                        ),
                        label: appLocalizations.mpButtonCancel,
                        onPressed: () => Navigator.of(context).pop(),
                        role: MPDialogButtonRole.cancel,
                      ),
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPNewProjectCreateFolderCreate',
                        ),
                        label: appLocalizations.mpButtonCreate,
                        onPressed: (problem == null) ? _create : null,
                        role: MPDialogButtonRole.main,
                        style: MPDialogButtonStyle.elevated,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
