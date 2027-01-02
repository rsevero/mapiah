// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show TextRange;

import 'package:intl/intl.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_log.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:path/path.dart' as p;

/// Recovery of the auto save backups of crashed sessions: see
/// `docs/plans/2026-12-08-auto-save-backups.md`, decisions 7, 8 and 11, and
/// step 5.4.
///
/// Recovery is one decision, Recover or Discard, for all the backups it
/// offers: those of one crashed project, the most recent one, and those of
/// the files outside any project. Other crashed projects' backups are left
/// untouched, to be offered at the next starts, one project each time.

/// The backed-up file's state on disk, compared with when the backup was
/// taken.
enum MPAutosaveOriginalState { unchanged, changed, missing, newFile }

/// One backup the recovery dialog lists.
class MPAutosaveRecoveryRow {
  final MPAutosaveRecoverable session;
  final MPAutosaveRecoverableEntry item;
  final MPAutosaveOriginalState originalState;

  const MPAutosaveRecoveryRow({
    required this.session,
    required this.item,
    required this.originalState,
  });

  MPAutosaveEntry get entry => item.entry;

  bool get isText => entry.kind == MPAutosaveEntryKind.text;
}

/// What the recovery dialog offers: one crashed project's backups and the
/// backups of the files outside any project.
class MPAutosaveRecoveryModel {
  /// The crashed sessions whose backups were found, offered or not.
  final List<MPAutosaveRecoverable> recoverables;

  /// The offered project's root file, or null when only files outside any
  /// project are offered.
  final String? projectRootPath;

  /// Whether the offered project's root file exists, so it can be opened.
  final bool isProjectAvailable;

  final List<MPAutosaveRecoveryRow> projectRows;
  final List<MPAutosaveRecoveryRow> outsideRows;

  /// How many other crashed projects have backups, left for later starts.
  final int otherProjectCount;

  const MPAutosaveRecoveryModel._({
    required this.recoverables,
    required this.projectRootPath,
    required this.isProjectAvailable,
    required this.projectRows,
    required this.outsideRows,
    required this.otherProjectCount,
  });

  /// Picks what to offer from [recoverables]: the project whose latest
  /// backup is the most recent, and every file outside any project.
  static Future<MPAutosaveRecoveryModel> build(
    List<MPAutosaveRecoverable> recoverables,
  ) async {
    final Map<String, List<MPAutosaveRecoveryRow>> projectRows =
        <String, List<MPAutosaveRecoveryRow>>{};
    final Map<String, int> latestBackupTimes = <String, int>{};
    final List<MPAutosaveRecoveryRow> outsideRows = <MPAutosaveRecoveryRow>[];

    for (final MPAutosaveRecoverable recoverable in recoverables) {
      final String? root = recoverable.projectRootPath;

      for (final MPAutosaveRecoverableEntry item in recoverable.entries) {
        final MPAutosaveRecoveryRow row = MPAutosaveRecoveryRow(
          session: recoverable,
          item: item,
          originalState: await _originalState(item.entry),
        );

        if ((root == null) || !item.entry.belongsToSessionProject) {
          outsideRows.add(row);
          continue;
        }

        projectRows.putIfAbsent(root, () => <MPAutosaveRecoveryRow>[]).add(row);

        final int backupTime = item.entry.backupTimeMS;
        final int? latest = latestBackupTimes[root];

        if ((latest == null) || (backupTime > latest)) {
          latestBackupTimes[root] = backupTime;
        }
      }
    }

    String? offeredRoot;

    for (final MapEntry<String, int> latest in latestBackupTimes.entries) {
      if ((offeredRoot == null) ||
          (latest.value > latestBackupTimes[offeredRoot]!)) {
        offeredRoot = latest.key;
      }
    }

    return MPAutosaveRecoveryModel._(
      recoverables: recoverables,
      projectRootPath: offeredRoot,
      isProjectAvailable: (offeredRoot != null) && _isExistingFile(offeredRoot),
      projectRows: (offeredRoot == null)
          ? const <MPAutosaveRecoveryRow>[]
          : projectRows[offeredRoot]!,
      outsideRows: outsideRows,
      otherProjectCount: projectRows.length - ((offeredRoot == null) ? 0 : 1),
    );
  }

  /// Every offered row: the project's, then the files outside any project.
  List<MPAutosaveRecoveryRow> get rows => <MPAutosaveRecoveryRow>[
    ...projectRows,
    ...outsideRows,
  ];

  bool get isEmpty => projectRows.isEmpty && outsideRows.isEmpty;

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

  /// The text files of a project that couldn't be opened, written next to
  /// their originals instead: the paths written.
  final List<String> writtenCopies;

  /// The rows that couldn't be recovered; their backups are kept, to be
  /// offered again at the next start.
  final List<MPAutosaveRecoveryRow> failed;

  const MPAutosaveRecoveryResult({
    required this.openedProjectRootPath,
    required this.writtenCopies,
    required this.failed,
  });
}

/// Carries out the recovery dialog's answer.
class MPAutosaveRecoverer {
  final MPAutosaveController autosaveController;
  final MPGeneralController generalController;
  final THProjectController projectController;

  /// The `encoding` line of a text file, up to its encoding name: only
  /// comments and empty lines may come before it.
  static final RegExp _encodingLineRegex = RegExp(
    r'^((?:\s|#[^\n]*\n)*encoding\s+)[a-zA-Z0-9-]+',
    caseSensitive: false,
  );

  MPAutosaveRecoverer({
    required this.autosaveController,
    required this.generalController,
    required this.projectController,
  });

  /// Recovers every row [model] offers, then frees the crashed sessions.
  ///
  /// The project opens first (opening a project closes its open tabs), then
  /// its `.th2` files come back in text mode, then its text files in their
  /// tabs, then the files outside any project. A text file that can't come
  /// back in the opened project (its project couldn't be opened, or it is
  /// no longer part of it) is written next to its original with a
  /// `.recovered-<backup time>` name. Once this session's own backups hold
  /// the recovered work, the old backups are deleted.
  Future<MPAutosaveRecoveryResult> recover(
    MPAutosaveRecoveryModel model,
  ) async {
    final String? root = model.projectRootPath;
    String? openedProjectRootPath;

    if ((root != null) && model.isProjectAvailable) {
      await projectController.openProject(
        root,
        rootShape: MPOpenFileAux.shapeForPath(root),
      );

      if (_isProjectOpen(root)) {
        openedProjectRootPath = root;
      }
    }

    final List<MPAutosaveRecoveryRow> ordered = <MPAutosaveRecoveryRow>[
      ...model.projectRows.where((MPAutosaveRecoveryRow row) => !row.isText),
      ...model.projectRows.where((MPAutosaveRecoveryRow row) => row.isText),
      ...model.outsideRows,
    ];
    final List<MPAutosaveRecoveryRow> recovered = <MPAutosaveRecoveryRow>[];
    final List<MPAutosaveRecoveryRow> failed = <MPAutosaveRecoveryRow>[];
    final List<String> writtenCopies = <String>[];

    for (final MPAutosaveRecoveryRow row in ordered) {
      bool isRecovered;

      if (!row.isText) {
        isRecovered = await _recoverTH2(row);
      } else if (_isInOpenedProject(row, openedProjectRootPath)) {
        isRecovered = await _recoverText(row);
      } else {
        final String? copyPath = await _writeRecoveredCopy(row);

        isRecovered = copyPath != null;

        if (copyPath != null) {
          writtenCopies.add(copyPath);
        }
      }

      (isRecovered ? recovered : failed).add(row);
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
      writtenCopies: writtenCopies,
      failed: failed,
    );
  }

  /// Deletes the backup of every row [model] offers, then frees the crashed
  /// sessions. Other projects' backups stay for the next start.
  Future<void> discard(MPAutosaveRecoveryModel model) async {
    for (final MPAutosaveRecoveryRow row in model.rows) {
      await autosaveController.discardRecovered(row.item);
    }

    await release(model);
  }

  /// Frees [model]'s crashed sessions, deleting the folders left without
  /// backups. Alone, when nothing was decided, it keeps every backup.
  Future<void> release(MPAutosaveRecoveryModel model) async {
    for (final MPAutosaveRecoverable recoverable in model.recoverables) {
      await autosaveController.finishRecoverable(recoverable);
    }
  }

  bool _isProjectOpen(String root) =>
      (projectController.rootConfigPath == root) &&
      (projectController.projectRootNode != null) &&
      (projectController.projectRootNode is! THMissingFileNode);

  bool _isInOpenedProject(
    MPAutosaveRecoveryRow row,
    String? openedProjectRootPath,
  ) =>
      (openedProjectRootPath != null) &&
      projectController.projectOwnedCanonicalPaths.contains(
        row.entry.originalPath,
      );

  Future<String?> _readBackup(MPAutosaveRecoveryRow row) async {
    try {
      return MPEncodingAux.decode(
        await row.item.backupFile.readAsBytes(),
        row.entry.encoding,
        escapeInvalidBytes: true,
      );
    } on Object catch (error, stackTrace) {
      _logFailure(row, error, stackTrace);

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
          encoding: row.entry.fileEncoding,
        );

        /// A deleted original: Save As suggests its name and folder.
        if (originalPath.isNotEmpty) {
          controller.saveAsSuggestedPath = originalPath;
        }

        generalController.addFileTab(controller.th2File.filename);
      }

      await controller.enterTextMode();

      final TH2TextEditController? session = controller.textEditController;

      if ((controller.editMode != TH2EditMode.text) ||
          (session == null) ||
          !session.isOpen) {
        return false;
      }

      if (!session.setContent(text)) {
        return false;
      }

      _placeCursorOnFirstScrap(session, text);

      return true;
    } on Object catch (error, stackTrace) {
      _logFailure(row, error, stackTrace);

      return false;
    }
  }

  /// Puts the text cursor on the first `scrap` line of the recovered [text],
  /// as text mode entry does with the active scrap (the first one after a
  /// load): the cursor text mode entry placed points into the file's text on
  /// disk, which the recovered text replaced. Leaving text mode without
  /// moving the cursor then keeps the first scrap active, as a normal open
  /// does. Lines inside a `comment` … `endcomment` block are skipped.
  void _placeCursorOnFirstScrap(TH2TextEditController session, String text) {
    final RegExp scrapLine = RegExp(r'^\s*scrap(\s|$)');
    final RegExp commentStart = RegExp(r'^\s*comment(\s|$)');
    final RegExp commentEnd = RegExp(r'^\s*endcomment(\s|$)');
    final List<String> lines = text.split('\n');
    bool isInComment = false;
    int offset = 0;

    for (int line = 0; line < lines.length; line++) {
      final String content = lines[line];

      if (isInComment) {
        isInComment = !commentEnd.hasMatch(content);
      } else if (commentStart.hasMatch(content)) {
        isInComment = true;
      } else if (scrapLine.hasMatch(content)) {
        final int column = content.length - content.trimLeft().length;

        session.setCursorPosition(line: line, column: column);
        session.revealRange(TextRange.collapsed(offset + column));

        return;
      }

      offset += content.length + 1;
    }
  }

  /// Puts the backup's text in the project text file's tab, as an unsaved
  /// edit.
  Future<bool> _recoverText(MPAutosaveRecoveryRow row) async {
    final String path = row.entry.originalPath;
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

      return controller.setContent(text, undoMode: MPTextUndoMode.command);
    } on Object catch (error, stackTrace) {
      _logFailure(row, error, stackTrace);

      return false;
    }
  }

  /// The bytes of a recovered copy with this [text]: in the encoding the text
  /// names, as saving the file writes it, so Therion and Mapiah read it back.
  /// When that encoding lacks a character of the text, in UTF-8, which the
  /// `encoding` line of the copy then names.
  static Uint8List _recoveredCopyBytes(String text) {
    try {
      return MPEncodingAux.encode(
        text,
        THProjectParser.encodingOfContent(text),
      );
    } on Object {
      return MPEncodingAux.encode(
        text.replaceFirstMapped(
          _encodingLineRegex,
          (Match match) => '${match[1]}$mpDefaultEncoding',
        ),
        mpDefaultEncoding,
      );
    }
  }

  /// Writes the backup next to its original as
  /// `<name>.recovered-<backup time>`, never over an existing file, and
  /// returns the path written; null when its folder is gone, or the backup
  /// can't be read or the copy written (logged).
  Future<String?> _writeRecoveredCopy(MPAutosaveRecoveryRow row) async {
    final String originalPath = row.entry.originalPath;

    if (originalPath.isEmpty ||
        !await Directory(p.dirname(originalPath)).exists()) {
      return null;
    }

    final String? text = await _readBackup(row);

    if (text == null) {
      return null;
    }

    final String stamp = DateFormat(mpAutosaveRecoveredCopyTimestampFormat)
        .format(DateTime.fromMillisecondsSinceEpoch(row.entry.backupTimeMS));
    final String basePath = '$originalPath$mpAutosaveRecoveredCopySuffix$stamp';
    String path = basePath;

    for (int counter = 2; await File(path).exists(); counter++) {
      path = '$basePath-$counter';
    }

    try {
      await File(path).writeAsBytes(_recoveredCopyBytes(text), flush: true);

      return path;
    } on Object catch (error, stackTrace) {
      _logFailure(row, error, stackTrace);

      return null;
    }
  }

  void _logFailure(
    MPAutosaveRecoveryRow row,
    Object error,
    StackTrace stackTrace,
  ) {
    MPLog.instance.e(
      "Couldn't recover the auto save backup ${row.item.backupFile.path}",
      error: error,
      stackTrace: stackTrace,
    );
  }
}
