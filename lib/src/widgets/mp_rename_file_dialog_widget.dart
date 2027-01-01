// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_result.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';
import 'package:mapiah/src/widgets/mp_project_command_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_name_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// What renaming the file to the name given changes.
typedef MPFileRenamePlanner = THFileRenamePlan Function(String newName);

/// Renames the file to the name given.
typedef MPFileRenameApplier = Future<THFileRenameResult> Function(
  String newName,
);

/// Asks for the new name of a file of the project, lists the lines that
/// change, and renames it. Closes with true when renamed. See
/// `docs/plans/2026-12-27-rename-project-file.md`, step 6.
class MPRenameFileDialogWidget extends StatefulWidget {
  final String filePath;

  /// The extension the file keeps, shown beside the name; empty when the
  /// name is edited whole.
  final String fixedExtension;

  final MPFileRenamePlanner planFor;

  final MPFileRenameApplier apply;

  const MPRenameFileDialogWidget({
    super.key,
    required this.filePath,
    required this.fixedExtension,
    required this.planFor,
    required this.apply,
  });

  /// Shows the dialog over [context]; true when the file was renamed.
  static Future<bool?> show(
    BuildContext context, {
    required String filePath,
    required String fixedExtension,
    required MPFileRenamePlanner planFor,
    required MPFileRenameApplier apply,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPRenameFileDialogWidget(
        filePath: filePath,
        fixedExtension: fixedExtension,
        planFor: planFor,
        apply: apply,
      ),
    );
  }

  @override
  State<MPRenameFileDialogWidget> createState() =>
      _MPRenameFileDialogWidgetState();
}

class _MPRenameFileDialogWidgetState extends State<MPRenameFileDialogWidget> {
  late final TextEditingController _nameController;

  /// The plan of the name typed; null until the user changes the name.
  THFileRenamePlan? _plan;

  late String _name;

  String? _applyError;

  bool _isBusy = false;

  String get _oldBasename => p.basename(widget.filePath);

  @override
  void initState() {
    super.initState();

    _name = _oldBasename.substring(
      0,
      _oldBasename.length - widget.fixedExtension.length,
    );
    _nameController = TextEditingController.fromValue(
      TextEditingValue(
        text: _name,
        selection: TextSelection(baseOffset: 0, extentOffset: _name.length),
      ),
    );
    _nameController.addListener(_onNameChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    /// The selection also changes, as when the field gets the focus.
    if (!mounted || (_nameController.text == _name)) {
      return;
    }

    _name = _nameController.text;
    setState(() {
      _plan = widget.planFor(_name);
      _applyError = null;
    });
  }

  bool get _canRename => !_isBusy && (_plan?.canRename ?? false);

  Future<void> _rename() async {
    if (!_canRename) {
      return;
    }

    setState(() {
      _isBusy = true;
      _applyError = null;
    });

    final THFileRenameResult result = await widget.apply(_name);

    if (!mounted) {
      return;
    }

    if (result.status == THFileRenameStatus.renamed) {
      Navigator.of(context).pop(true);

      return;
    }

    setState(() {
      _isBusy = false;

      /// Something changed since the name was typed: the field says why the
      /// name is refused now.
      if (result.status == THFileRenameStatus.refused) {
        _plan = result.plan;
      }
      _applyError = _errorOfResult(result);
    });
  }

  String? _errorOfResult(THFileRenameResult result) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return switch (result.status) {
      THFileRenameStatus.renamed || THFileRenameStatus.refused => null,
      THFileRenameStatus.busy => appLocalizations.renameFileBusy,
      THFileRenameStatus.notRenamedOnDisk =>
        appLocalizations.renameFileNotRenamedOnDisk(result.errorMessage ?? ''),
      THFileRenameStatus.projectChanged =>
        appLocalizations.projectTreeNewFileProjectChanged,
      THFileRenameStatus.notParsed => appLocalizations.renameFileNotParsed,
      THFileRenameStatus.notRenamedBack =>
        appLocalizations.projectFileLeftRenamedMessage(
          _oldBasename,
          p.basename(result.plan?.newPath ?? ''),
        ),
    };
  }

  /// Why the file can't have the name typed.
  String? _errorOfPlan(THFileRenamePlan? plan) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THIncludeLine? line = plan?.includeLine;
    final String place = (line == null)
        ? ''
        : MPRenameNameDialogWidget.placeOf(line.includingPath, line.firstLine);

    return switch (plan?.problem) {
      null => null,
      THFileRenameProblem.notRenameable =>
        appLocalizations.renameFileNotRenameable,
      THFileRenameProblem.empty => appLocalizations.renameFileEmptyName,
      THFileRenameProblem.sameName => appLocalizations.renameFileSameName,
      THFileRenameProblem.invalidName => appLocalizations.renameFileInvalidName,
      THFileRenameProblem.otherKindOfFile =>
        appLocalizations.renameFileOtherKind,
      THFileRenameProblem.nameTaken => appLocalizations.renameFileNameTaken,
      THFileRenameProblem.notInEncoding =>
        appLocalizations.renameFileNotInEncoding(place),
      THFileRenameProblem.readsAnotherFile =>
        appLocalizations.renameFileReadsAnotherFile(place),
      THFileRenameProblem.lineNotUnderstood =>
        appLocalizations.renameFileLineNotUnderstood(place),
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return MPProjectCommandDialogWidget(
      width: mpRenameNameDialogWidth,
      title: appLocalizations.renameFileDialogTitle(_oldBasename),
      cancelKey: const ValueKey<String>('MPRenameFileDialogCancel'),
      actionButton: MPDialogButton(
        key: const ValueKey<String>('MPRenameFileDialogRename'),
        label: appLocalizations.renameStationRenameButton,
        onPressed: _canRename ? () => unawaited(_rename()) : null,
        role: MPDialogButtonRole.main,
        style: MPDialogButtonStyle.filled,
      ),
      children: <Widget>[
        const SizedBox(height: mpButtonSpace),
        TextField(
          key: const ValueKey<String>('MPRenameFileDialogNewName'),
          controller: _nameController,
          autofocus: true,
          enabled: !_isBusy,
          decoration: InputDecoration(
            labelText: appLocalizations.renameFileNewNameLabel,
            suffixText: widget.fixedExtension,
            errorText: _errorOfPlan(_plan),
            errorMaxLines: mpFixStationErrorMaxLines,
          ),
          onSubmitted: (_) => unawaited(_rename()),
        ),
        ..._buildPreview(appLocalizations),
        ..._buildApplyError(),
      ],
    );
  }

  /// What the rename does on disk, and the lines it changes.
  List<Widget> _buildPreview(AppLocalizations appLocalizations) {
    final THFileRenamePlan? plan = _plan;

    if ((plan == null) || !plan.canRename) {
      return const <Widget>[];
    }

    final TextStyle? small = Theme.of(context).textTheme.bodySmall;
    final TextStyle? monospace = small?.copyWith(
      fontFamily: mpMonospaceFontFamily,
    );

    return <Widget>[
      const SizedBox(height: mpButtonSpace),
      Column(
        key: const ValueKey<String>('MPRenameFileDialogPreview'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            appLocalizations.projectUndoDialogFileRename(
              _oldBasename,
              p.basename(plan.newPath),
            ),
          ),
          if (plan.edits.isNotEmpty) ...<Widget>[
            const SizedBox(height: mpButtonSpace),
            Text(
              appLocalizations.renameStationPreview(plan.edits.length),
              style: small,
            ),
            for (final THFileRenameEdit edit in plan.edits)
              Text(
                '${_placeOf(edit)}  ${edit.newText.trim()}',
                style: monospace,
              ),
            const SizedBox(height: mpButtonSpace),
            Text(appLocalizations.renameFileUnsaved),
          ],
        ],
      ),
    ];
  }

  /// The file and line of [edit].
  static String _placeOf(THFileRenameEdit edit) =>
      MPRenameNameDialogWidget.placeOf(
        edit.includeLine.includingPath,
        edit.includeLine.firstLine,
      );

  List<Widget> _buildApplyError() {
    final String? applyError = _applyError;

    return <Widget>[
      if (applyError != null) ...<Widget>[
        const SizedBox(height: mpButtonSpace),
        Text(
          applyError,
          key: const ValueKey<String>('MPRenameFileDialogError'),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ],
    ];
  }
}
