// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:mapiah/src/widgets/mp_new_project_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The include line for a new file at the given path, or `null` when it has
/// no place.
typedef MPNewProjectFilePlanner = THProjectIncludePlan? Function(
  String newFilePath,
);

/// Writes a new file with the given content and adds its include line.
typedef MPNewProjectFileCreator = Future<THProjectAddFileResult> Function(
  String newFilePath,
  String content,
);

/// Asks for a new `.th` or `.th2` file's name and folder and creates it,
/// with the line that includes it. Closes with the new file's path, or
/// `null` when cancelled. See
/// `docs/plans/2026-12-11-new-files-in-project.md`, decision 4.
class MPNewProjectFileDialogWidget extends StatefulWidget {
  final MPNewProjectFileType type;
  final String initialFolder;
  final MPNewProjectDirectoryPicker pickDirectory;
  final MPNewProjectFilePlanner planFor;
  final MPNewProjectFileCreator createFile;

  const MPNewProjectFileDialogWidget({
    super.key,
    required this.type,
    required this.initialFolder,
    required this.pickDirectory,
    required this.planFor,
    required this.createFile,
  });

  /// Shows the dialog over [context] and returns the new file's path, or
  /// `null`.
  static Future<String?> show(
    BuildContext context, {
    required MPNewProjectFileType type,
    required String initialFolder,
    required MPNewProjectDirectoryPicker pickDirectory,
    required MPNewProjectFilePlanner planFor,
    required MPNewProjectFileCreator createFile,
  }) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => MPNewProjectFileDialogWidget(
        type: type,
        initialFolder: initialFolder,
        pickDirectory: pickDirectory,
        planFor: planFor,
        createFile: createFile,
      ),
    );
  }

  @override
  State<MPNewProjectFileDialogWidget> createState() =>
      _MPNewProjectFileDialogWidgetState();
}

class _MPNewProjectFileDialogWidgetState
    extends State<MPNewProjectFileDialogWidget> {
  final TextEditingController _nameController = TextEditingController();

  late String _folder;

  String? _createError;

  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    _folder = widget.initialFolder;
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

  String get _path =>
      p.join(_folder, '$_name${MPNewProjectFileAux.extensionOf(widget.type)}');

  /// The include line, or `null` when it has no place or the name is
  /// invalid.
  THProjectIncludePlan? _plan() {
    if (MPNewProjectAux.validateName(_name) != null) {
      return null;
    }

    return widget.planFor(_path);
  }

  /// Why the file can't be created now, or `null` if it can.
  String? _problem(
    AppLocalizations appLocalizations,
    THProjectIncludePlan? plan,
  ) {
    switch (MPNewProjectAux.validateName(_name)) {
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

    if (plan == null) {
      return appLocalizations.projectTreeNewFileNoPlace;
    }

    switch (MPNewProjectFileAux.fileProblem(
      _path,
      plan.includedCanonicalPaths,
    )) {
      case MPNewProjectFileProblem.fileExists:
        return appLocalizations.projectTreeNewFileExists;
      case MPNewProjectFileProblem.alreadyIncluded:
        return appLocalizations.projectTreeNewFileAlreadyIncluded;
      case null:
        return null;
    }
  }

  String? _scrapID(THProjectIncludePlan plan) =>
      (widget.type == MPNewProjectFileType.th2)
      ? MPNewProjectFileAux.freeScrapID(_name, plan.takenScrapIDs)
      : null;

  Future<void> _browse() async {
    final String? picked = await widget.pickDirectory(_folder);

    if (!mounted || (picked == null) || picked.isEmpty) {
      return;
    }

    setState(() {
      _folder = picked;
      _createError = null;
    });
  }

  Future<void> _create() async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THProjectIncludePlan? plan = _plan();

    if (_isBusy ||
        (plan == null) ||
        (_problem(appLocalizations, plan) != null)) {
      return;
    }

    final String path = _path;
    final String content = MPNewProjectFileAux.starterContent(
      widget.type,
      _name,
      scrapID: _scrapID(plan),
    );

    setState(() {
      _isBusy = true;
      _createError = null;
    });

    final THProjectAddFileResult result = await widget.createFile(
      path,
      content,
    );

    if (!mounted) {
      return;
    }

    switch (result.status) {
      case THProjectAddFileStatus.added:
        Navigator.of(context).pop(path);
      case THProjectAddFileStatus.failed:
        setState(() {
          _isBusy = false;
          _createError = (result.message == null)
              ? appLocalizations.projectTreeNewFileNoPlace
              : appLocalizations.projectTreeNewFileCreateFailed(
                  result.message!,
                );
        });
      case THProjectAddFileStatus.projectChanged:
        setState(() {
          _isBusy = false;
          _createError = appLocalizations.projectTreeNewFileProjectChanged;
        });
      case THProjectAddFileStatus.alreadyIncluded:
        setState(() {
          _isBusy = false;
          _createError = appLocalizations.projectTreeNewFileAlreadyIncluded;
        });
      case THProjectAddFileStatus.fileMissing:
        setState(() {
          _isBusy = false;
          _createError = appLocalizations.projectTreeNewFileNoPlace;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ThemeData theme = Theme.of(context);
    final THProjectIncludePlan? plan = _plan();
    final String? problem = _problem(appLocalizations, plan);
    final bool showsProblem =
        (problem != null) && _nameController.text.isNotEmpty;
    final bool showsPreview = (problem == null) && (plan != null);
    final String? scrapID = showsPreview ? _scrapID(plan) : null;
    final bool canCreate = (problem == null) && !_isBusy;
    final String extension = MPNewProjectFileAux.extensionOf(widget.type);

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
                          appLocalizations.projectTreeNewFileDialogTitle(
                            extension,
                          ),
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: mpButtonSpace),
                        TextField(
                          key: const ValueKey<String>(
                            'MPNewProjectFileDialogName',
                          ),
                          controller: _nameController,
                          autofocus: true,
                          decoration: InputDecoration(
                            labelText:
                                appLocalizations.projectTreeNewFileNameLabel,
                            suffixText: extension,
                            errorText: showsProblem ? problem : null,
                          ),
                          onSubmitted: (_) => unawaited(_create()),
                        ),
                        const SizedBox(height: mpButtonSpace),
                        Text(
                          appLocalizations.projectTreeNewFileFolderLabel,
                          style: theme.textTheme.labelMedium,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _folder,
                                key: const ValueKey<String>(
                                  'MPNewProjectFileDialogFolder',
                                ),
                              ),
                            ),
                            const SizedBox(width: mpButtonSpace),
                            OutlinedButton(
                              key: const ValueKey<String>(
                                'MPNewProjectFileDialogBrowse',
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
                        if (showsPreview) ...[
                          const SizedBox(height: mpButtonSpace),
                          Column(
                            key: const ValueKey<String>(
                              'MPNewProjectFileDialogPreview',
                            ),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appLocalizations.projectTreeNewFileToBeCreated,
                                style: theme.textTheme.labelMedium,
                              ),
                              SelectableText(
                                _path,
                                style: theme.textTheme.bodySmall,
                              ),
                              if (scrapID != null)
                                Text(
                                  appLocalizations.projectTreeNewFileScrapID(
                                    scrapID,
                                  ),
                                  style: theme.textTheme.bodySmall,
                                ),
                              const SizedBox(height: mpButtonSpace),
                              Text(
                                appLocalizations.projectTreeNewFileIncludeLine(
                                  plan.line,
                                  p.basename(plan.includingFilePath),
                                  plan.lineNumber,
                                ),
                                style: theme.textTheme.bodySmall,
                              ),
                              Text(
                                appLocalizations
                                    .projectTreeNewFileIncludeLineUnsaved(
                                      p.basename(plan.includingFilePath),
                                    ),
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
                              'MPNewProjectFileDialogError',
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
                          'MPNewProjectFileDialogCancel',
                        ),
                        label: appLocalizations.mpButtonCancel,
                        onPressed: () => Navigator.of(context).pop(),
                        role: MPDialogButtonRole.cancel,
                      ),
                      MPDialogButton(
                        key: const ValueKey<String>(
                          'MPNewProjectFileDialogCreate',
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
    );
  }
}
