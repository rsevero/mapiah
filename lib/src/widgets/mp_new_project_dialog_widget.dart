// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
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

/// Creates a new project's files and returns its configuration file path.
typedef MPNewProjectCreator = Future<String> Function(
  String location,
  String name,
);

/// Asks for a new project's name and location and creates it. Closes with
/// the configuration file's path, or `null` when cancelled. See
/// `docs/plans/2026-12-07-new-project.md`, §3 decision 3.
class MPNewProjectDialogWidget extends StatefulWidget {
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
  final TextEditingController _nameController = TextEditingController();

  late String _location;

  String? _createError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _location = widget.initialLocation;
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

  /// Why the project can't be created now, or `null` if it can.
  String? _problem(AppLocalizations appLocalizations) {
    final MPNewProjectNameProblem? nameProblem = MPNewProjectAux.validateName(
      _name,
    );

    switch (nameProblem) {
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
        break;
    }

    switch (_folderState()) {
      case MPNewProjectFolderState.clashes:
        return appLocalizations.projectTreeNewProjectFolderClashes(
          _name,
          _clashingNames().join(', '),
        );
      case MPNewProjectFolderState.file:
        return appLocalizations.projectTreeNewProjectFolderIsFile;
      case MPNewProjectFolderState.missing:
      case MPNewProjectFolderState.usable:
        return null;
    }
  }

  MPNewProjectFolderState _folderState() {
    try {
      return MPNewProjectAux.folderState(_location, _name);
    } catch (_) {
      /// A folder that can't be checked isn't used.
      return MPNewProjectFolderState.clashes;
    }
  }

  List<String> _clashingNames() {
    try {
      return MPNewProjectAux.clashingNames(_location, _name);
    } catch (_) {
      return const <String>[];
    }
  }

  Future<void> _browse() async {
    final String? picked = await widget.pickDirectory(_location);

    if (!mounted || (picked == null) || picked.isEmpty) {
      return;
    }

    setState(() {
      _location = picked;
      _createError = null;
    });
  }

  Future<void> _create() async {
    if (_isBusy || (_problem(MPLocator().appLocalizations) != null)) {
      return;
    }

    setState(() {
      _isBusy = true;
      _createError = null;
    });

    try {
      final String configPath = await widget.createProject(_location, _name);

      if (mounted) {
        Navigator.of(context).pop(configPath);
      }
    } catch (error) {
      MPLocator().mpLog.e(
        'Creating the project $_name in $_location failed',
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
    final String? problem = _problem(appLocalizations);
    final bool showsProblem =
        (problem != null) && _nameController.text.isNotEmpty;
    final bool usesExistingFolder =
        (problem == null) && (_folderState() == MPNewProjectFolderState.usable);
    final List<String> paths = (problem == null)
        ? MPNewProjectAux.plannedPaths(_location, _name)
        : const <String>[];
    final bool canCreate = (problem == null) && !_isBusy;

    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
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
                      TextField(
                        key: const ValueKey<String>('MPNewProjectDialogName'),
                        controller: _nameController,
                        autofocus: true,
                        decoration: InputDecoration(
                          labelText:
                              appLocalizations.projectTreeNewProjectNameLabel,
                          errorText: showsProblem ? problem : null,
                          helperText: usesExistingFolder
                              ? appLocalizations
                                    .projectTreeNewProjectFolderWillBeUsed(
                                      _name,
                                    )
                              : null,
                        ),
                        onSubmitted: (_) => unawaited(_create()),
                      ),
                      const SizedBox(height: mpButtonSpace),
                      Text(
                        appLocalizations.projectTreeNewProjectLocationLabel,
                        style: theme.textTheme.labelMedium,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _location,
                              key: const ValueKey<String>(
                                'MPNewProjectDialogLocation',
                              ),
                            ),
                          ),
                          const SizedBox(width: mpButtonSpace),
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
                        ],
                      ),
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
                            for (final String path in paths.skip(1))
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
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: mpButtonSpace,
                  runSpacing: mpButtonSpace,
                  children: [
                    TextButton(
                      key: const ValueKey<String>('MPNewProjectDialogCancel'),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(appLocalizations.mpButtonCancel),
                    ),
                    ElevatedButton(
                      key: const ValueKey<String>('MPNewProjectDialogCreate'),
                      onPressed: canCreate ? () => unawaited(_create()) : null,
                      child: Text(appLocalizations.mpButtonCreate),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
