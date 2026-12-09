// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:path/path.dart' as p;

/// Recovery of the auto save backups of crashed sessions: see
/// `docs/plans/2026-12-08-auto-save-backups.md`, decisions 7, 8 and 11, and
/// step 5.4.

/// What happens to one backup when the recovery dialog is answered.
enum MPAutosaveRowAction {
  /// Its work comes back as unsaved changes.
  recover,

  /// Its backup stays, to be offered again at the next start.
  keep,

  /// Its backup is deleted.
  discard,
}

/// The backed-up file's state on disk, compared with when the backup was
/// taken.
enum MPAutosaveOriginalState { unchanged, changed, missing, newFile }

/// One backup in the recovery dialog.
class MPAutosaveRecoveryRow {
  final MPAutosaveRecoverable session;
  final MPAutosaveRecoverableEntry item;
  final MPAutosaveOriginalState originalState;

  /// False for a project text file whose project can't be opened: only
  /// _Save a copy as…_ can keep its work.
  final bool canRecover;

  MPAutosaveRowAction action;

  MPAutosaveRecoveryRow({
    required this.session,
    required this.item,
    required this.originalState,
    required this.canRecover,
    required this.action,
  });

  MPAutosaveEntry get entry => item.entry;
}

/// The rows of one project, or of the files outside any project.
class MPAutosaveRecoveryGroup {
  /// The project's root file, or null for the files outside any project.
  final String? projectRootPath;

  /// Whether the project's root file exists, so the project can be opened.
  final bool isProjectAvailable;
  final List<MPAutosaveRecoveryRow> rows;

  MPAutosaveRecoveryGroup({
    required this.projectRootPath,
    required this.isProjectAvailable,
    required this.rows,
  });

  bool get isProject => projectRootPath != null;
}

/// The recovery dialog's choices: the backups of every crashed session,
/// grouped by project, with what to do with each one.
class MPAutosaveRecoveryModel {
  final List<MPAutosaveRecoverable> recoverables;

  /// The project groups, in the order their sessions were found, then the
  /// group of the files outside any project, if any.
  final List<MPAutosaveRecoveryGroup> groups;

  MPAutosaveRecoveryModel._(this.recoverables, this.groups);

  /// Groups [recoverables]' backups. The first project and the files
  /// outside any project are recovered by default; the other projects are
  /// kept for later, since only one project opens per start.
  static Future<MPAutosaveRecoveryModel> build(
    List<MPAutosaveRecoverable> recoverables,
  ) async {
    final Map<String, MPAutosaveRecoveryGroup> projectGroups =
        <String, MPAutosaveRecoveryGroup>{};
    final List<MPAutosaveRecoveryRow> outsideRows = <MPAutosaveRecoveryRow>[];

    for (final MPAutosaveRecoverable recoverable in recoverables) {
      final String? root = recoverable.projectRootPath;

      for (final MPAutosaveRecoverableEntry item in recoverable.entries) {
        final MPAutosaveOriginalState state = await _originalState(item.entry);
        final bool isInProject =
            (root != null) && item.entry.belongsToSessionProject;

        if (!isInProject) {
          outsideRows.add(
            MPAutosaveRecoveryRow(
              session: recoverable,
              item: item,
              originalState: state,
              canRecover: true,
              action: MPAutosaveRowAction.recover,
            ),
          );
          continue;
        }

        final bool isFirstProject =
            projectGroups.isEmpty || projectGroups.keys.first == root;
        final MPAutosaveRecoveryGroup group = projectGroups.putIfAbsent(
          root,
          () => MPAutosaveRecoveryGroup(
            projectRootPath: root,
            isProjectAvailable: _isExistingFile(root),
            rows: <MPAutosaveRecoveryRow>[],
          ),
        );
        final bool canRecover =
            group.isProjectAvailable ||
            (item.entry.kind != MPAutosaveEntryKind.text);

        group.rows.add(
          MPAutosaveRecoveryRow(
            session: recoverable,
            item: item,
            originalState: state,
            canRecover: canRecover,
            action: (isFirstProject && canRecover)
                ? MPAutosaveRowAction.recover
                : MPAutosaveRowAction.keep,
          ),
        );
      }
    }

    return MPAutosaveRecoveryModel._(recoverables, <MPAutosaveRecoveryGroup>[
      ...projectGroups.values,
      if (outsideRows.isNotEmpty)
        MPAutosaveRecoveryGroup(
          projectRootPath: null,
          isProjectAvailable: false,
          rows: outsideRows,
        ),
    ]);
  }

  List<MPAutosaveRecoveryRow> get rows => <MPAutosaveRecoveryRow>[
    for (final MPAutosaveRecoveryGroup group in groups) ...group.rows,
  ];

  bool get isEmpty => rows.isEmpty;

  /// Whether more than one project has backups: only one can be recovered
  /// per start.
  bool get hasSeveralProjects =>
      groups.where((MPAutosaveRecoveryGroup group) => group.isProject).length >
      1;

  /// Sets [row]'s action. Recovering a row of a project keeps the other
  /// projects' recovered rows for later instead.
  void setAction(MPAutosaveRecoveryRow row, MPAutosaveRowAction action) {
    if ((action == MPAutosaveRowAction.recover) && !row.canRecover) {
      return;
    }

    row.action = action;

    if (action != MPAutosaveRowAction.recover) {
      return;
    }

    final MPAutosaveRecoveryGroup group = _groupOf(row);

    if (!group.isProject) {
      return;
    }

    for (final MPAutosaveRecoveryGroup other in groups) {
      if (!other.isProject || identical(other, group)) {
        continue;
      }

      for (final MPAutosaveRecoveryRow otherRow in other.rows) {
        if (otherRow.action == MPAutosaveRowAction.recover) {
          otherRow.action = MPAutosaveRowAction.keep;
        }
      }
    }
  }

  /// Sets every row's action to [action] (recover only where possible).
  void setAllActions(MPAutosaveRowAction action) {
    for (final MPAutosaveRecoveryRow row in rows) {
      row.action = ((action == MPAutosaveRowAction.recover) && !row.canRecover)
          ? MPAutosaveRowAction.keep
          : action;
    }
  }

  /// Takes [row] out, once its backup is gone (saved as a copy).
  void remove(MPAutosaveRecoveryRow row) {
    final MPAutosaveRecoveryGroup group = _groupOf(row);

    group.rows.remove(row);

    if (group.rows.isEmpty) {
      groups.remove(group);
    }
  }

  MPAutosaveRecoveryGroup _groupOf(MPAutosaveRecoveryRow row) => groups
      .firstWhere((MPAutosaveRecoveryGroup group) => group.rows.contains(row));

  static Future<MPAutosaveOriginalState> _originalState(
    MPAutosaveEntry entry,
  ) async {
    if (entry.originalPath.isEmpty) {
      return MPAutosaveOriginalState.newFile;
    }

    final FileStat stat = await FileStat.stat(entry.originalPath);

    if (stat.type != FileSystemEntityType.file) {
      return MPAutosaveOriginalState.missing;
    }

    final bool isModifiedTimeChanged =
        (entry.originalModifiedMS != null) &&
        (stat.modified.millisecondsSinceEpoch != entry.originalModifiedMS);
    final bool isSizeChanged =
        (entry.originalSize != null) && (stat.size != entry.originalSize);

    return (isModifiedTimeChanged || isSizeChanged)
        ? MPAutosaveOriginalState.changed
        : MPAutosaveOriginalState.unchanged;
  }

  static bool _isExistingFile(String path) =>
      FileSystemEntity.typeSync(path) == FileSystemEntityType.file;
}

/// What a recovery did.
class MPAutosaveRecoveryResult {
  /// The project the recovery opened, or null.
  final String? openedProjectRootPath;

  /// The rows to recover that couldn't be; their backups are kept.
  final List<MPAutosaveRecoveryRow> failed;

  /// How many rows were recovered.
  final int recoveredCount;

  const MPAutosaveRecoveryResult({
    required this.openedProjectRootPath,
    required this.failed,
    required this.recoveredCount,
  });
}

/// Carries out the recovery dialog's choices.
class MPAutosaveRecoverer {
  final MPAutosaveController autosaveController;
  final MPGeneralController generalController;
  final THProjectController projectController;

  MPAutosaveRecoverer({
    required this.autosaveController,
    required this.generalController,
    required this.projectController,
  });

  /// Recovers, discards and keeps [model]'s rows as their actions say, then
  /// frees the crashed sessions.
  ///
  /// The project with recovered rows opens first (opening a project closes
  /// its open tabs), then its `.th2` files come back in text mode, then its
  /// text files, then the files outside any project. Once this session's
  /// own backups hold the recovered work, the old backups are deleted.
  Future<MPAutosaveRecoveryResult> apply(MPAutosaveRecoveryModel model) async {
    final List<MPAutosaveRecoveryGroup> projectGroups = model.groups
        .where(
          (MPAutosaveRecoveryGroup group) =>
              group.isProject &&
              group.rows.any(
                (MPAutosaveRecoveryRow row) =>
                    row.action == MPAutosaveRowAction.recover,
              ),
        )
        .toList();
    final MPAutosaveRecoveryGroup? projectGroup = projectGroups.isEmpty
        ? null
        : projectGroups.first;
    String? openedProjectRootPath;

    if ((projectGroup != null) && projectGroup.isProjectAvailable) {
      final String root = projectGroup.projectRootPath!;

      await projectController.openProject(root, forceConfigShape: true);

      if (_isProjectOpen(root)) {
        openedProjectRootPath = root;
      }
    }

    bool isToRecover(MPAutosaveRecoveryRow row) =>
        row.action == MPAutosaveRowAction.recover;
    bool isText(MPAutosaveRecoveryRow row) =>
        row.entry.kind == MPAutosaveEntryKind.text;

    final List<MPAutosaveRecoveryRow> projectRows =
        projectGroup?.rows.where(isToRecover).toList() ??
        <MPAutosaveRecoveryRow>[];
    final List<MPAutosaveRecoveryRow> ordered = <MPAutosaveRecoveryRow>[
      ...projectRows.where((MPAutosaveRecoveryRow row) => !isText(row)),
      ...projectRows.where(isText),
      for (final MPAutosaveRecoveryGroup group in model.groups)
        if (!group.isProject) ...group.rows.where(isToRecover),
    ];
    final List<MPAutosaveRecoveryRow> recovered = <MPAutosaveRecoveryRow>[];
    final List<MPAutosaveRecoveryRow> failed = <MPAutosaveRecoveryRow>[];

    for (final MPAutosaveRecoveryRow row in ordered) {
      final bool isRecovered = isText(row)
          ? await _recoverText(row, openedProjectRootPath)
          : await _recoverTH2(row);

      (isRecovered ? recovered : failed).add(row);
    }

    /// Rows of other projects asked to be recovered: only one per start.
    for (final MPAutosaveRecoveryGroup group in projectGroups.skip(1)) {
      failed.addAll(group.rows.where(isToRecover));
    }

    for (final MPAutosaveRecoveryRow row in model.rows) {
      if (row.action == MPAutosaveRowAction.discard) {
        await autosaveController.discardRecovered(row.item);
      }
    }

    if (recovered.isNotEmpty) {
      /// This session's own backups now hold the recovered work.
      await autosaveController.backupNow();

      for (final MPAutosaveRecoveryRow row in recovered) {
        await autosaveController.discardRecovered(row.item);
      }
    }

    await release(model);

    return MPAutosaveRecoveryResult(
      openedProjectRootPath: openedProjectRootPath,
      failed: failed,
      recoveredCount: recovered.length,
    );
  }

  /// Frees [model]'s crashed sessions, keeping their remaining backups for
  /// the next start: the dialog closed without an answer.
  Future<void> release(MPAutosaveRecoveryModel model) async {
    for (final MPAutosaveRecoverable recoverable in model.recoverables) {
      await autosaveController.finishRecoverable(recoverable);
    }
  }

  /// Asks for a file and writes [row]'s backup to it, then deletes the
  /// backup. Returns whether it did; false when the user cancelled or the
  /// write failed (logged).
  Future<bool> saveCopy(MPAutosaveRecoveryRow row) async {
    final MPAutosaveEntry entry = row.entry;
    final String originalPath = entry.originalPath;
    final String? initialDirectory =
        await MPDirectoryAux.pickerInitialDirectory(
          originalPath.isEmpty ? null : p.dirname(originalPath),
        );
    final Uri? picked = await FilePicker.saveFile(
      dialogTitle: MPLocator().appLocalizations.autosaveRecoverySaveCopyTitle,
      fileName: entry.displayName,
      initialDirectory: initialDirectory,
      bytes: Uint8List(0),
    );

    if (picked == null) {
      return false;
    }

    try {
      final Uint8List bytes = await row.item.backupFile.readAsBytes();

      await File(picked.toFilePath()).writeAsBytes(bytes, flush: true);
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't save a copy of the auto save backup "
        '${row.item.backupFile.path}',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }

    await autosaveController.discardRecovered(row.item);

    return true;
  }

  bool _isProjectOpen(String root) =>
      (projectController.rootConfigPath == root) &&
      (projectController.projectRootNode != null) &&
      (projectController.projectRootNode is! THMissingFileNode);

  Future<String?> _readBackup(MPAutosaveRecoveryRow row) async {
    try {
      return MPEncodingAux.decode(
        await row.item.backupFile.readAsBytes(),
        row.entry.encoding,
        escapeInvalidBytes: true,
      );
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't read the auto save backup ${row.item.backupFile.path}",
        error: error,
        stackTrace: stackTrace,
      );

      return null;
    }
  }

  /// Opens the `.th2` file in a tab, in text mode, with the backup's text
  /// as an unsaved edit: the original file when it exists, otherwise a new
  /// file.
  Future<bool> _recoverTH2(MPAutosaveRecoveryRow row) async {
    final String? text = await _readBackup(row);

    if (text == null) {
      return false;
    }

    try {
      final String originalPath = row.entry.originalPath;
      final TH2FileEditController controller;

      if (originalPath.isNotEmpty &&
          MPAutosaveRecoveryModel._isExistingFile(originalPath)) {
        controller = generalController.getTH2FileEditController(
          filename: originalPath,
        );
        generalController.addFileTab(originalPath);
        await controller.load();
      } else {
        controller = generalController.getTH2FileEditControllerForNewFile(
          scrapTHID: mpAutosaveRecoveredNewFileScrapTHID,
          scrapOptions: const [],
          encoding: row.entry.encoding,
        );
        generalController.addFileTab(controller.th2File.filename);
      }

      await controller.enterTextMode();

      final TH2TextEditController? session = controller.textEditController;

      if ((controller.editMode != TH2EditMode.text) ||
          (session == null) ||
          !session.isOpen) {
        return false;
      }

      return session.setContent(text);
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't recover the auto save backup ${row.item.backupFile.path}",
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  /// Puts the backup's text in the project text file's tab, as an unsaved
  /// edit. Only when the file is part of the opened project.
  Future<bool> _recoverText(
    MPAutosaveRecoveryRow row,
    String? openedProjectRootPath,
  ) async {
    final String path = row.entry.originalPath;

    if ((openedProjectRootPath == null) ||
        !projectController.projectOwnedCanonicalPaths.contains(path)) {
      return false;
    }

    final String? text = await _readBackup(row);

    if (text == null) {
      return false;
    }

    try {
      final THTextEditorController controller = generalController
          .getTextEditorController(path);

      generalController.addFileTab(path);
      await controller.loadFile(path);

      if (controller.loadState != THTextEditorLoadState.loaded) {
        return false;
      }

      return controller.setContent(text);
    } on Object catch (error, stackTrace) {
      MPLog.instance.e(
        "Couldn't recover the auto save backup ${row.item.backupFile.path}",
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }
}
