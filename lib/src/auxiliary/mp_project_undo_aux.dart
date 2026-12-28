// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_project_undo_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// An item of a menu that undoes or redoes a project command; without
/// [onSelected], it is disabled.
typedef MPProjectUndoItem = ({String label, VoidCallback? onSelected});

/// The undo and redo asked for in one file, when the next step belongs to a
/// project command that changed several files. See
/// `docs/plans/2026-12-26-project-undo.md`.
class MPProjectUndoAux {
  static bool _isAsking = false;

  /// Undoes, or with [redo] redoes, the next step of the file [filePath].
  /// [onlyHere] does it in that file. When the step is part of a command that
  /// changed several files, asks first whether to do it in all of them;
  /// [onTextChanged] then gets the file's new text, if it is a text file.
  ///
  /// When another of those files changed since, does it only in this one, and
  /// tells the user why.
  ///
  /// When the last thing done to the file was to rename it, asks whether to
  /// undo the rename, or the change before it.
  static void undoOrRedo({
    required String filePath,
    required bool redo,
    required void Function() onlyHere,
    void Function(MPTextUndoResult result)? onTextChanged,
  }) {
    if (_isAsking) {
      return;
    }

    final THProjectController project = MPLocator().thProjectController;
    final MPProjectUndoGroup? ownRename = project.nextFileRenameOf(
      filePath,
      redo: redo,
    );

    if (ownRename != null) {
      _undoOrRedoOwnRename(
        ownRename,
        filePath: filePath,
        redo: redo,
        onlyHere: onlyHere,
        onTextChanged: onTextChanged,
      );

      return;
    }

    final MPProjectUndoGroup? group = project.nextUndoGroupOf(
      filePath,
      redo: redo,
    );

    if (group == null) {
      onlyHere();

      return;
    }

    final List<String> blockingPaths = project.filesBlockingUndoGroup(
      group,
      redo: redo,
    );

    if (!project.canUndoGroup(group, redo: redo)) {
      final AppLocalizations appLocalizations = MPLocator().appLocalizations;
      final String command = commandNameOf(group.type);
      final String files = _namesOf(blockingPaths).join(', ');

      project.splitUndoGroup(group);
      onlyHere();

      final String? fileName = _namesOfRename(group, redo: redo)?.from;

      _showMessage(
        filePath,
        (fileName != null)
            ? (redo
                  ? appLocalizations.projectRedoKeepsFileNameMessage(fileName)
                  : appLocalizations.projectUndoKeepsFileNameMessage(fileName))
            : redo
            ? appLocalizations.projectRedoOnlyHereMessage(command, files)
            : appLocalizations.projectUndoOnlyHereMessage(command, files),
      );

      return;
    }

    final BuildContext? context = _contextFor(filePath);

    /// Without a window, nothing can be asked.
    if (context == null) {
      project.splitUndoGroup(group);
      onlyHere();

      return;
    }

    unawaited(
      _ask(
        context,
        group: group,
        filePath: filePath,
        redo: redo,
        onlyHere: onlyHere,
        onTextChanged: onTextChanged,
      ),
    );
  }

  /// Undoes, or redoes, [group], the rename of the file [filePath] itself.
  static void _undoOrRedoOwnRename(
    MPProjectUndoGroup group, {
    required String filePath,
    required bool redo,
    required void Function() onlyHere,
    required void Function(MPTextUndoResult result)? onTextChanged,
  }) {
    final THProjectController project = MPLocator().thProjectController;
    final bool canUndo = project.canUndoGroup(group, redo: redo);
    final BuildContext? context = _contextFor(filePath);

    if (canUndo && (context != null)) {
      unawaited(
        _ask(
          context,
          group: group,
          filePath: filePath,
          redo: redo,
          onlyHere: onlyHere,
          onTextChanged: onTextChanged,
          isOwnRename: true,
        ),
      );

      return;
    }

    _passOverRename(
      filePath,
      redo: redo,
      onlyHere: onlyHere,
      onTextChanged: onTextChanged,
    );

    if (!canUndo) {
      _showMessage(
        filePath,
        MPLocator().appLocalizations.projectUndoFileKeepsNameMessage(
          _namesOfRename(group, redo: redo)!.from,
        ),
      );
    }
  }

  /// Undoes, or redoes, the change of the file [filePath] next to its rename,
  /// which stays.
  static void _passOverRename(
    String filePath, {
    required bool redo,
    required void Function() onlyHere,
    required void Function(MPTextUndoResult result)? onTextChanged,
  }) {
    final THProjectController project = MPLocator().thProjectController;
    final bool hasOwnStep = project.hasOwnStepOf(filePath, redo: redo);

    project.passOverFileRenames(filePath);

    /// The change before the rename may be of another project command.
    if (hasOwnStep) {
      undoOrRedo(
        filePath: filePath,
        redo: redo,
        onlyHere: onlyHere,
        onTextChanged: onTextChanged,
      );
    }
  }

  static Future<void> _ask(
    BuildContext context, {
    required MPProjectUndoGroup group,
    required String filePath,
    required bool redo,
    required void Function() onlyHere,
    required void Function(MPTextUndoResult result)? onTextChanged,
    bool isOwnRename = false,
  }) async {
    final THProjectController project = MPLocator().thProjectController;

    bool passesOver = false;

    _isAsking = true;

    try {
      final MPProjectUndoDecision decision = await MPProjectUndoDialog.show(
        context,
        commandName: commandNameOf(group.type),
        fileNames: _namesOf(group.filePaths),
        fileRename: _namesOfRename(group, redo: redo),
        canChooseOnlyHere: isOwnRename
            ? project.hasOwnStepOf(filePath, redo: redo)
            : (group.fileRename == null),
        redo: redo,
      );

      switch (decision) {
        case MPProjectUndoDecision.cancel:
          break;
        case MPProjectUndoDecision.onlyThisFile when isOwnRename:

          /// The file may have changed while the question was open.
          passesOver = identical(
            project.nextFileRenameOf(filePath, redo: redo),
            group,
          );
        case MPProjectUndoDecision.onlyThisFile:

          /// The file may have changed while the question was open.
          if (identical(project.nextUndoGroupOf(filePath, redo: redo), group)) {
            project.splitUndoGroup(group);
            onlyHere();
          }
        case MPProjectUndoDecision.allFiles:
          final THProjectUndoResult result = await undoInAllFiles(
            group,
            redo: redo,
            messageFilePath: filePath,
          );
          final MPTextUndoResult? textResult =
              result.textResults[THProjectPathResolver.canonicalize(
                p.absolute(filePath),
              )];

          if (textResult != null) {
            onTextChanged?.call(textResult);
          }
      }
    } catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'Undoing or redoing a project command failed',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isAsking = false;
    }

    /// Only now, as it may ask again.
    if (passesOver) {
      _passOverRename(
        filePath,
        redo: redo,
        onlyHere: onlyHere,
        onTextChanged: onTextChanged,
      );
    }
  }

  /// Asks whether to undo, or with [redo] redo, the last project command in
  /// all its files, as [lastCommandItem] does without asking: for the keys,
  /// which don't name the command. When it can't be done, says why.
  static Future<void> askLastCommand(
    BuildContext context, {
    required bool redo,
  }) async {
    final THProjectController project = MPLocator().thProjectController;
    final MPProjectUndoGroup? group = project.nextUndoGroup(redo: redo);

    if (_isAsking || (group == null)) {
      return;
    }

    /// Nothing is asked about what can't be done.
    if (project.isParsing || !project.canUndoGroup(group, redo: redo)) {
      _showLastCommandRefusal(group, redo: redo);

      return;
    }

    _isAsking = true;

    try {
      final MPProjectUndoDecision decision = await MPProjectUndoDialog.show(
        context,
        commandName: commandNameOf(group.type),
        fileNames: _namesOf(group.filePaths),
        fileRename: _namesOfRename(group, redo: redo),
        canChooseOnlyHere: false,
        redo: redo,
      );

      if (decision == MPProjectUndoDecision.allFiles) {
        await undoInAllFiles(
          group,
          redo: redo,
          messageFilePath: project.rootConfigPath,
        );
      }
    } catch (error, stackTrace) {
      MPLocator().mpLog.e(
        'Undoing or redoing the last project command failed',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isAsking = false;
    }
  }

  static void _showLastCommandRefusal(
    MPProjectUndoGroup group, {
    required bool redo,
  }) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THProjectController project = MPLocator().thProjectController;
    final List<String> blockingPaths = project.filesBlockingUndoGroup(
      group,
      redo: redo,
    );

    _showMessage(
      project.rootConfigPath,
      project.isParsing
          ? appLocalizations.projectUndoNotNowMessage
          : blockingPaths.isNotEmpty
          ? appLocalizations.projectUndoBlockedMessage(
              _namesOf(blockingPaths).join(', '),
            )
          : appLocalizations.projectUndoFileNotRenamedMessage(
              _namesOfRename(group, redo: redo)!.from,
            ),
    );
  }

  /// Undoes, or redoes, [group] in all its files. When it can't, changes
  /// nothing and says why in the window of [messageFilePath].
  static Future<THProjectUndoResult> undoInAllFiles(
    MPProjectUndoGroup group, {
    required bool redo,
    required String messageFilePath,
  }) async {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final ({String from, String to})? fileRename = _namesOfRename(
      group,
      redo: redo,
    );
    final THProjectUndoResult result = await MPLocator().thProjectController
        .undoProjectCommand(group, redo: redo);

    switch (result.status) {
      case THProjectUndoStatus.done:
        break;
      case THProjectUndoStatus.blocked:
        _showMessage(
          messageFilePath,
          appLocalizations.projectUndoBlockedMessage(
            _namesOf(result.blockingPaths).join(', '),
          ),
        );
      case THProjectUndoStatus.notNow:
        _showMessage(
          messageFilePath,
          appLocalizations.projectUndoNotNowMessage,
        );
      case THProjectUndoStatus.fileNotRenamed:
        _showMessage(
          messageFilePath,
          appLocalizations.projectUndoFileNotRenamedMessage(fileRename!.from),
        );
      case THProjectUndoStatus.fileLeftRenamed:
        _showMessage(
          messageFilePath,
          appLocalizations.projectFileLeftRenamedMessage(
            fileRename!.from,
            fileRename.to,
          ),
        );
    }

    return result;
  }

  /// The item that undoes, or with [redo] redoes, the last project command
  /// that changed several files, or renamed one, in all of them; null when
  /// there is none. Disabled when one of its files changed since, or the file
  /// it renamed can't have its other name. The project tree and the
  /// menu bar of macOS have it.
  static MPProjectUndoItem? lastCommandItem({required bool redo}) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;
    final THProjectController project = MPLocator().thProjectController;
    final MPProjectUndoGroup? group = project.nextUndoGroup(redo: redo);

    if (group == null) {
      return null;
    }

    final bool isEnabled =
        !project.isParsing && project.canUndoGroup(group, redo: redo);
    final String command = commandNameOf(group.type);

    return (
      label: redo
          ? appLocalizations.projectTreeRedoCommand(command)
          : appLocalizations.projectTreeUndoCommand(command),
      onSelected: isEnabled
          ? () => unawaited(
              undoInAllFiles(
                group,
                redo: redo,
                messageFilePath: project.rootConfigPath,
              ),
            )
          : null,
    );
  }

  /// The name of the command [type], as the interface shows it.
  static String commandNameOf(MPProjectUndoGroupType type) {
    final AppLocalizations appLocalizations = MPLocator().appLocalizations;

    return switch (type) {
      MPProjectUndoGroupType.coordinateSystems =>
        appLocalizations.coordinateSystemsDialogTitle,
      MPProjectUndoGroupType.editJoin => appLocalizations.joinEditDialogTitle,
      MPProjectUndoGroupType.join => appLocalizations.joinDialogTitle,
      MPProjectUndoGroupType.renameFile =>
        appLocalizations.mpCommandDescriptionRenameFile,
      MPProjectUndoGroupType.renameScrap =>
        appLocalizations.mpCommandDescriptionRenameScrap,
      MPProjectUndoGroupType.renameStation =>
        appLocalizations.mpCommandDescriptionRenameStation,
      MPProjectUndoGroupType.renameSurvey =>
        appLocalizations.mpCommandDescriptionRenameSurvey,
      MPProjectUndoGroupType.replaceAll =>
        appLocalizations.projectSearchReplaceConfirmTitle,
    };
  }

  /// The names undoing [group], or with [redo] redoing it, takes the file it
  /// renamed from and to; null when it renamed none.
  static ({String from, String to})? _namesOfRename(
    MPProjectUndoGroup group, {
    required bool redo,
  }) {
    final MPFileRename? rename = group.fileRename;

    if (rename == null) {
      return null;
    }

    final String oldName = p.basename(rename.oldPath);
    final String newName = p.basename(rename.newPath);

    return redo ? (from: oldName, to: newName) : (from: newName, to: oldName);
  }

  /// The paths from the project's folder, which tell apart files with the
  /// same name.
  static List<String> _namesOf(Iterable<String> paths) {
    final String projectFolder = p.dirname(
      MPLocator().thProjectController.rootConfigPath,
    );

    return <String>[
      for (final String path in paths) p.relative(path, from: projectFolder),
    ];
  }

  static BuildContext? _contextFor(String filePath) {
    final BuildContext? context = MPLocator().mpGeneralController
        .navigatorKeyForFile(filePath)
        .currentContext;

    return ((context != null) && context.mounted) ? context : null;
  }

  static void _showMessage(String filePath, String message) {
    final BuildContext? context = _contextFor(filePath);

    if (context != null) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
