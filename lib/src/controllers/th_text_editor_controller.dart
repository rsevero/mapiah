// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show TextRange;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart' show FocusNode, visibleForTesting;
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_types.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_fold_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_reparse_flush_result.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_find_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_revert_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_as_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/th_text_project_content_snapshot.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'th_text_editor_controller.g.dart';

class THTextEditorController = THTextEditorControllerBase
    with _$THTextEditorController;

/// Durable load state of a [THTextEditorController]. Unlike the transient
/// [THTextEditorControllerBase.isLoading] flag, this distinguishes a controller
/// that has never loaded from one whose load failed, so multi-file search never
/// scans an empty/stale buffer as if it were authoritative content.
enum THTextEditorLoadState { notLoaded, loading, loaded, failed }

/// MobX store owning the state of one open `thconfig`/`.th` text-editor
/// instance: current text, dirty state, cursor/scroll position, fold state,
/// and a diagnostics snapshot filtered from [THProjectController.allDiagnostics].
///
/// This controller is a UI/data bridge, not a replacement for
/// [THProjectController]: parsing and tree mutation stay there. One instance
/// exists per open editor; it is not a locator singleton.
///
/// A project-bound controller captures `(projectEpoch, rootPath)` as an
/// immutable ownership identity for its whole lifetime. Every entry point and
/// delayed callback checks that identity against the project controller before
/// mutating either the editor buffer or project state; loading the same path
/// under a newer epoch requires a fresh controller instance.
/// The Save As file-picker boundary, injected so tests can fake the OS
/// picker without touching platform channels. Mirrors
/// `THProjectControllerOperations`'s constructor-injection pattern.
typedef THSaveAsFilePickerOperation = Future<Uri?> Function({
  required String dialogTitle,
  required String fileName,
  String? initialDirectory,
  required FileType type,
  List<String>? allowedExtensions,
});

abstract class THTextEditorControllerBase
    with Store
    implements THTextEditorControllerHandle, THTextEditorBuffer {
  final THProjectController _projectController;

  final THSaveAsFilePickerOperation _saveAsFilePicker;

  THTextEditorControllerBase({
    THProjectController? projectController,
    THSaveAsFilePickerOperation? saveAsFilePicker,
    MPFileSystem? fileSystem,
  }) : _projectController = projectController ?? mpLocator.thProjectController,
       _saveAsFilePicker = saveAsFilePicker ?? _defaultSaveAsFilePicker,
       _fileSystemOverride = fileSystem;

  /// The file system passed to the constructor, or null.
  final MPFileSystem? _fileSystemOverride;

  /// The files this controller reads and writes: those passed to the
  /// constructor, or `mpLocator.mpFileSystem`.
  MPFileSystem get fileSystem => _fileSystemOverride ?? mpLocator.mpFileSystem;

  static Future<Uri?> _defaultSaveAsFilePicker({
    required String dialogTitle,
    required String fileName,
    String? initialDirectory,
    required FileType type,
    List<String>? allowedExtensions,
  }) {
    /// type and allowedExtensions are not passed on: file_picker deprecated
    /// them in saveFile(), which never used them.
    return FilePicker.saveFile(
      dialogTitle: dialogTitle,
      fileName: fileName,
      initialDirectory: initialDirectory,
      bytes: Uint8List(0),
    );
  }

  @observable
  String canonicalPath = '';

  @override
  @observable
  String content = '';

  @override
  @observable
  bool isDirty = false;

  @observable
  bool isLoading = false;

  @override
  @observable
  int cursorLine = 0;

  @observable
  int cursorColumn = 0;

  @observable
  ObservableSet<int> collapsedFoldStarts = ObservableSet<int>();

  @override
  @observable
  int? pendingScrollToLine;

  /// A pending exact selection to apply once the widget has synchronized the
  /// controller content into its `TextEditingController`. Set by multi-file
  /// search result navigation; consumed and cleared by [THTextEditorWidget].
  @override
  @observable
  TextRange? pendingSelectionRange;

  @override
  @observable
  bool pendingSelectionRequestsFocus = true;

  /// Durable load state; see [THTextEditorLoadState].
  @observable
  THTextEditorLoadState loadState = THTextEditorLoadState.notLoaded;

  /// Logged technical description of the last load failure, or `null`. Not a
  /// localized, user-facing string.
  String? loadFailureTechnicalMessage;

  /// The project content revision this editor currently represents. `0` for a
  /// clean disk-backed load or an unbound editor.
  @observable
  int observedRevision = 0;

  /// Set true when the last [setContent] / [flushPendingReparse] / [save] /
  /// [revert] could not act because the project moved to a newer epoch/root.
  @observable
  bool lastOperationRejectedByProjectChange = false;

  /// The `(projectEpoch, rootPath)` this controller is bound to, or `null`
  /// while it is unbound (path not tracked by any open project). Immutable
  /// once set for the controller's lifetime.
  int? _ownedProjectEpoch;
  String? _ownedRootPath;

  bool get isProjectBound => _ownedProjectEpoch != null;

  /// Whether this controller's immutable ownership identity still matches the
  /// project controller's current epoch/root.
  bool matchesCurrentProject() =>
      isProjectBound &&
      (_ownedProjectEpoch == _projectController.projectEpoch) &&
      (_ownedRootPath == _projectController.rootConfigPath);

  /// Whether a generic project save for `(epoch, rootPath, revision)` may
  /// synchronize this controller's dirty state from its typed result.
  bool matchesProjectSaveRequest(int epoch, String rootPath, int revision) =>
      isProjectBound &&
      (_ownedProjectEpoch == epoch) &&
      (_ownedRootPath == rootPath) &&
      (observedRevision == revision);

  @override
  final FocusNode textEditorFocusNode = FocusNode();

  @override
  final FocusNode textFieldFocusNode = FocusNode();

  @override
  late final THTextEditorFindController find = THTextEditorFindController(this);

  @override
  THTextEditorLanguage get language => THTextEditorLanguage.therion;

  /// `thconfig` for a configuration file of the project, or, outside a
  /// project, for a file named `thconfig` or `*.thconfig`; `.th` otherwise.
  @override
  THTextCompletionDialect get completionDialect {
    final THProjectFileNode? node = _projectController.nodeByCanonicalPath(
      canonicalPath,
    );

    if (node is THConfigFileNode) {
      return THTextCompletionDialect.thConfig;
    }

    if (node is THDataFileNode) {
      return THTextCompletionDialect.thData;
    }

    return ((p.basename(canonicalPath).toLowerCase() == 'thconfig') ||
            (p.extension(canonicalPath).toLowerCase() ==
                mpTherionConfigFileExtension))
        ? THTextCompletionDialect.thConfig
        : THTextCompletionDialect.thData;
  }

  @override
  String get completionFilePath => canonicalPath;

  @override
  String get lineEnding => mpUnixLineBreak;

  @override
  bool get canSave => isDirty;

  @override
  bool get isReadOnly => false;

  @override
  String? get revertTooltip => null;

  @override
  int get baselineRevision => 0;

  @override
  bool get hasTextEdits => true;

  @override
  String get savedContent => !isDirty
      ? content
      : isProjectBound
      ? (_projectController.savedContentOf(canonicalPath) ?? '')
      : _localSavedContent;

  @override
  int get contextLinesAroundChange => 0;

  /// Project tabs keep their scroll behavior: no offset is remembered.
  @override
  double get lastScrollOffset => 0;

  @override
  set lastScrollOffset(double offset) {}

  @override
  bool hasHistory({required bool redo}) =>
      (redo ? canRedo : canUndo) ||
      (isProjectBound &&
          (_projectController.nextFileRenameOf(canonicalPath, redo: redo) !=
              null));

  @override
  bool wantsCanvasHistory({required bool redo}) => false;

  /// Project editors keep their native text undo: never called.
  @override
  Future<void> requestCanvasHistory({required bool redo}) async {}

  @override
  @computed
  List<THTextEditorDiagnostic> get diagnostics => _projectController
      .allDiagnostics
      .where((THProjectParseError error) => error.filePath == canonicalPath)
      .map(THTextEditorDiagnostic.fromProjectParseError)
      .toList();

  /// Only the lines asked for are tokenized: the tokens of a whole large
  /// file took a large part of each key.
  @override
  List<THTextEditorToken> Function(int start, int end) get tokensIn {
    final String text = content;

    return (int start, int end) =>
        tokenizeTherionText(text, start: start, end: end);
  }

  @computed
  List<THTextEditorFoldRegion> get foldRegions => buildFoldRegions(content);

  String get findQuery => find.findQuery;

  String get replaceQuery => find.replaceQuery;

  bool get findCaseSensitive => find.findCaseSensitive;

  bool get isFindBarVisible => find.isFindBarVisible;

  int? get activeMatchIndex => find.activeMatchIndex;

  List<TextRange> get findMatches => find.findMatches;

  Timer? _reparseTimer;

  @action
  Future<void> loadFile(String filePath) async {
    final String resolvedCanonicalPath = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );

    final THTextProjectContentSnapshot snapshot = _projectController
        .textContentSnapshot(resolvedCanonicalPath);

    // A controller already bound to a different project identity must never
    // rebind or replace its buffer. Loading the same path under a newer epoch
    // requires a new controller instance.
    if (isProjectBound &&
        ((_ownedProjectEpoch != snapshot.projectEpoch) ||
            (_ownedRootPath != snapshot.rootPath))) {
      lastOperationRejectedByProjectChange = true;

      return;
    }

    canonicalPath = resolvedCanonicalPath;
    isLoading = true;
    loadState = THTextEditorLoadState.loading;

    try {
      if (snapshot.isProjectTracked) {
        _ownedProjectEpoch = snapshot.projectEpoch;
        _ownedRootPath = snapshot.rootPath;
        content = snapshot.content;
        observedRevision = snapshot.currentRevision;
        isDirty = snapshot.isDirty;
      } else {
        content = THProjectParser.readFileContent(
          resolvedCanonicalPath,
          fileSystem: fileSystem,
        ).content;
        _localSavedContent = content;
        _localUndoHistory.clear();
        observedRevision = 0;
        isDirty = false;
      }

      cursorLine = 0;
      cursorColumn = 0;
      collapsedFoldStarts = ObservableSet<int>();
      lastOperationRejectedByProjectChange = false;
      loadFailureTechnicalMessage = null;
      loadState = THTextEditorLoadState.loaded;
    } catch (error, stackTrace) {
      loadFailureTechnicalMessage =
          '[THTextEditorController] loadFile failed for '
          '$resolvedCanonicalPath: $error';
      loadState = THTextEditorLoadState.failed;
      mpLocator.mpLog.e(
        loadFailureTechnicalMessage,
        error: error,
        stackTrace: stackTrace,
      );

      rethrow;
    } finally {
      isLoading = false;
    }
  }

  /// Records a pending exact selection to apply after the widget synchronizes
  /// content. Analogous to [scrollToLine]/[pendingScrollToLine]; used by
  /// multi-file search result navigation so it never mutates [findQuery].
  @action
  void revealRange(TextRange range, {bool requestFocus = true}) {
    pendingSelectionRange = range;
    pendingSelectionRequestsFocus = requestFocus;
  }

  @override
  @action
  void clearPendingSelectionRange() {
    pendingSelectionRange = null;
    pendingSelectionRequestsFocus = true;
  }

  /// The history of a file outside the project; a project file's is the
  /// project's, which outlives the tab.
  final MPTextUndoHistory _localUndoHistory = MPTextUndoHistory();

  /// The text on disk of a file outside the project, for its unsaved mark.
  String _localSavedContent = '';

  MPTextUndoHistory get _undoHistory => isProjectBound
      ? _projectController.textUndoHistoryOf(canonicalPath)
      : _localUndoHistory;

  @override
  bool get canUndo => _undoHistory.canUndo;

  @override
  bool get canRedo => _undoHistory.canRedo;

  @override
  MPTextUndoResult? undo() => _applyHistory(redo: false);

  @override
  MPTextUndoResult? redo() => _applyHistory(redo: true);

  MPTextUndoResult? _applyHistory({required bool redo}) {
    if (isReadOnly) {
      return null;
    }

    final MPTextUndoHistory history = _undoHistory;
    final MPTextUndoResult? result = redo
        ? history.redo(content)
        : history.undo(content);

    if ((result == null) ||
        !setContent(result.text, undoMode: MPTextUndoMode.none)) {
      return null;
    }

    return result;
  }

  /// [cursorOffset] is the caret after the change, kept in the undo step.
  /// Returns `false` when the project moved to a newer epoch or root.
  @override
  @action
  bool setContent(
    String newContent, {
    int? cursorOffset,
    MPTextUndoMode undoMode = MPTextUndoMode.typing,
    int? undoGroupID,
    MPTextSelection? selectionBefore,
  }) {
    final MPTextSelection? selectionAfter = (cursorOffset == null)
        ? null
        : (start: cursorOffset, end: cursorOffset);

    if (!isProjectBound) {
      // Unbound editor: local text buffer only, no project re-parse; its
      // own history (decision of section 4 of
      // `docs/plans/2026-12-16-text-file-undo-history.md`).
      if (undoMode != MPTextUndoMode.none) {
        _localUndoHistory.record(
          oldText: content,
          newText: newContent,
          selectionBefore: selectionBefore,
          selectionAfter: selectionAfter,
          isCommand: undoMode == MPTextUndoMode.command,
          groupID: undoGroupID,
          isComposing: undoMode == MPTextUndoMode.composing,
        );
      }

      content = newContent;
      isDirty = newContent != _localSavedContent;

      return true;
    }

    final int revision = _projectController.registerTextContentChange(
      canonicalPath: canonicalPath,
      content: newContent,
      expectedProjectEpoch: _ownedProjectEpoch!,
      expectedRootPath: _ownedRootPath!,
      undoMode: undoMode,
      undoGroupID: undoGroupID,
      selectionBefore: selectionBefore,
      selectionAfter: selectionAfter,
    );

    if (revision == -1) {
      lastOperationRejectedByProjectChange = true;

      return false;
    }

    content = newContent;
    isDirty = _projectController.isFileDirty(canonicalPath);
    observedRevision = revision;

    final int capturedEpoch = _ownedProjectEpoch!;
    final String capturedRoot = _ownedRootPath!;

    _reparseTimer?.cancel();
    _reparseTimer = Timer(
      const Duration(milliseconds: mpTextEditorReparseDebounceMilliseconds),
      () {
        unawaited(
          _projectController.reparseFile(
            filePath: canonicalPath,
            updatedContent: content,
            revision: revision,
            expectedProjectEpoch: capturedEpoch,
            expectedRootPath: capturedRoot,
          ),
        );
      },
    );

    return true;
  }

  @override
  @action
  void setCursorPosition({required int line, required int column}) {
    cursorLine = line;
    cursorColumn = column;
  }

  @action
  void scrollToLine(int lineNumber) {
    pendingScrollToLine =
        lineNumber - 1; // THProjectNode.lineNumber is 1-based.
  }

  @override
  @action
  void clearPendingScrollToLine() {
    pendingScrollToLine = null;
  }

  @action
  void toggleFold(int startLine) {
    if (!collapsedFoldStarts.remove(startLine)) {
      collapsedFoldStarts.add(startLine);
    }
  }

  void openFindBar() => find.openFindBar();

  void closeFindBar() => find.closeFindBar();

  void setFindQuery(String query) => find.setFindQuery(query);

  void setReplaceQuery(String query) => find.setReplaceQuery(query);

  void setFindCaseSensitive(bool value) => find.setFindCaseSensitive(value);

  void findNext() => find.findNext();

  void findPrevious() => find.findPrevious();

  void replaceActiveMatch() => find.replaceActiveMatch();

  void replaceAllMatches() => find.replaceAllMatches();

  /// Drains the editor-level `_reparseTimer`, then chains into the
  /// project-level flush so a stale parsed node can never reach the writers.
  /// Returns the project-level typed reparse outcome.
  @action
  Future<THProjectReparseFlushResult> flushPendingReparse() async {
    _reparseTimer?.cancel();

    if (!isProjectBound) {
      return THProjectReparseFlushResult(
        canonicalPath: canonicalPath,
        projectEpoch: -1,
        expectedRevision: observedRevision,
        parsedRevision: observedRevision,
        status: THProjectReparseFlushStatus.alreadyCurrent,
      );
    }

    final int requestedRevision = observedRevision;
    final int capturedEpoch = _ownedProjectEpoch!;
    final String capturedRoot = _ownedRootPath!;

    if (isDirty) {
      await _projectController.reparseFile(
        filePath: canonicalPath,
        updatedContent: content,
        revision: requestedRevision,
        expectedProjectEpoch: capturedEpoch,
        expectedRootPath: capturedRoot,
      );
    }

    return _projectController.flushPendingReparse(
      canonicalPath: canonicalPath,
      expectedRevision: requestedRevision,
      expectedProjectEpoch: capturedEpoch,
      expectedRootPath: capturedRoot,
    );
  }

  @override
  @action
  Future<THTextFileSaveResult> save() async {
    if (!isProjectBound) {
      return THTextFileSaveResult(
        canonicalPath: canonicalPath,
        projectEpoch: -1,
        requestedRevision: observedRevision,
        writtenRevision: null,
        currentRevision: observedRevision,
        status: THTextFileSaveStatus.unknownPath,
      );
    }

    final int capturedEpoch = _ownedProjectEpoch!;
    final String capturedRoot = _ownedRootPath!;
    final int requestedRevision = observedRevision;

    final THProjectReparseFlushResult flush = await flushPendingReparse();

    if (!flush.canProceedToSave) {
      final THTextFileSaveStatus status = switch (flush.status) {
        THProjectReparseFlushStatus.projectChanged =>
          THTextFileSaveStatus.projectChangedBeforeWrite,
        THProjectReparseFlushStatus.superseded =>
          THTextFileSaveStatus.supersededBeforeWrite,
        _ => THTextFileSaveStatus.reparseFailed,
      };

      if (status == THTextFileSaveStatus.projectChangedBeforeWrite) {
        lastOperationRejectedByProjectChange = true;
      }

      return THTextFileSaveResult(
        canonicalPath: canonicalPath,
        projectEpoch: capturedEpoch,
        requestedRevision: requestedRevision,
        writtenRevision: null,
        currentRevision: null,
        status: status,
      );
    }

    final THTextFileSaveResult result = await _projectController
        .saveTextProjectFile(
          canonicalPath: canonicalPath,
          requestedRevision: requestedRevision,
          expectedProjectEpoch: capturedEpoch,
          expectedRootPath: capturedRoot,
        );

    _applySaveResult(result);

    return result;
  }

  @override
  void applyExternalSaveResult(THTextFileSaveResult result) {
    _applySaveResult(result);
  }

  void _applySaveResult(THTextFileSaveResult result) {
    if (result.isCurrentRevisionSaved) {
      isDirty = false;
    } else if (result.status == THTextFileSaveStatus.savedButSuperseded) {
      isDirty = true;
    } else if (result.status ==
        THTextFileSaveStatus.projectChangedBeforeWrite) {
      lastOperationRejectedByProjectChange = true;
    }
  }

  /// Saves this tab's content to a user-chosen destination. Flushes both
  /// debounce layers first; a stale flush aborts before any picker opens. A
  /// cancelled picker changes nothing (disk, controller identity, dirty
  /// state, tab order) and returns [THTextFileSaveAsStatus.cancelled].
  /// Choosing the current path delegates to [save]. A project-tracked
  /// source delegates the graph-aware move to
  /// `THProjectController.saveTextProjectFileAs`; an untracked/standalone
  /// source (no project, or a path outside the loaded project) falls back
  /// to a plain disk write with no directive rewriting, since there is no
  /// project graph to keep consistent.
  @action
  Future<THTextFileSaveAsResult> saveAs() async {
    final THProjectReparseFlushResult flush = await flushPendingReparse();

    if (!flush.canProceedToSave) {
      if (flush.status == THProjectReparseFlushStatus.projectChanged) {
        lastOperationRejectedByProjectChange = true;
      }

      return THTextFileSaveAsResult(
        oldCanonicalPath: canonicalPath,
        newCanonicalPath: canonicalPath,
        projectEpoch: _ownedProjectEpoch ?? -1,
        requestedRevision: observedRevision,
        writtenRevision: null,
        status: switch (flush.status) {
          THProjectReparseFlushStatus.projectChanged =>
            THTextFileSaveAsStatus.projectChangedBeforeWrite,
          THProjectReparseFlushStatus.superseded =>
            THTextFileSaveAsStatus.supersededBeforeWrite,
          _ => THTextFileSaveAsStatus.reparseFailed,
        },
        isRootChange: false,
      );
    }

    final bool isDataShaped = isProjectBound
        ? (_projectController.nodeByCanonicalPath(canonicalPath)
              is THDataFileNode)
        : (p.extension(canonicalPath).toLowerCase() == '.th');

    final String? initialDirectory =
        await MPDirectoryAux.pickerInitialDirectory(
          mpLocator.mpGeneralController.lastAccessedDirectory.isEmpty
              ? (canonicalPath.isEmpty ? null : p.dirname(canonicalPath))
              : mpLocator.mpGeneralController.lastAccessedDirectory,
        );
    final String initialFileName = canonicalPath.isEmpty
        ? 'untitled'
        : p.basename(canonicalPath);

    final Uri? savedFileUri = await _saveAsFilePicker(
      dialogTitle: mpLocator.appLocalizations.textEditorTabSaveAsDialogTitle,
      fileName: initialFileName,
      initialDirectory: initialDirectory,
      type: isDataShaped ? FileType.custom : FileType.any,
      allowedExtensions: isDataShaped ? const <String>['th'] : null,
    );
    final String? pickedPath = savedFileUri?.toFilePath();

    if (pickedPath == null) {
      return THTextFileSaveAsResult(
        oldCanonicalPath: canonicalPath,
        newCanonicalPath: canonicalPath,
        projectEpoch: _ownedProjectEpoch ?? -1,
        requestedRevision: observedRevision,
        writtenRevision: null,
        status: THTextFileSaveAsStatus.cancelled,
        isRootChange: false,
      );
    }

    final String extendedPath =
        (isDataShaped && p.extension(pickedPath).isEmpty)
        ? '$pickedPath.th'
        : pickedPath;
    final String destination = THProjectPathResolver.canonicalize(
      p.absolute(extendedPath),
    );

    mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(
      destination,
    );

    if (destination == canonicalPath) {
      final THTextFileSaveResult saveResult = await save();

      return THTextFileSaveAsResult(
        oldCanonicalPath: canonicalPath,
        newCanonicalPath: canonicalPath,
        projectEpoch: saveResult.projectEpoch,
        requestedRevision: saveResult.requestedRevision,
        writtenRevision: saveResult.writtenRevision,
        status: _mapSaveStatusToSaveAsStatus(saveResult.status),
        isRootChange: false,
      );
    }

    if (!isProjectBound) {
      return _saveAsUntracked(destination);
    }

    final int capturedEpoch = _ownedProjectEpoch!;
    final String capturedRoot = _ownedRootPath!;
    final int requestedRevision = observedRevision;

    final THTextFileSaveAsResult result = await _projectController
        .saveTextProjectFileAs(
          oldCanonicalPath: canonicalPath,
          newCanonicalPath: destination,
          requestedRevision: requestedRevision,
          expectedProjectEpoch: capturedEpoch,
          expectedRootPath: capturedRoot,
        );

    if (result.isComplete) {
      mpLocator.mpGeneralController.renameFileController(
        oldFilename: canonicalPath,
        newFilename: result.newCanonicalPath,
      );

      canonicalPath = result.newCanonicalPath;

      // Non-root Save As stays within the same project identity; a root
      // Save As keeps the same epoch but must refresh the owned root path,
      // since root identity is (epoch, rootPath) and rootPath moved.
      if (result.isRootChange) {
        _ownedRootPath = _projectController.rootConfigPath;
      }

      observedRevision = result.writtenRevision!;
      isDirty = false;
    } else if ((result.status ==
            THTextFileSaveAsStatus.projectChangedBeforeWrite) ||
        (result.status == THTextFileSaveAsStatus.writtenAfterProjectChange)) {
      lastOperationRejectedByProjectChange = true;
    }

    return result;
  }

  /// The project file [oldPath] is now [newPath], and the project's root
  /// [oldRootPath], [newRootPath]: the same one, unless the file is the
  /// root. This editor follows both, still of the same project.
  @action
  void followFileMove({
    required String oldPath,
    required String newPath,
    required String oldRootPath,
    required String newRootPath,
  }) {
    if (canonicalPath == oldPath) {
      canonicalPath = newPath;
    }

    followRootMove(oldRootPath: oldRootPath, newRootPath: newRootPath);
  }

  /// The root [oldRootPath] of the project is now [newRootPath]: this editor
  /// is still of the same project.
  void followRootMove({
    required String oldRootPath,
    required String newRootPath,
  }) {
    if ((_ownedProjectEpoch == _projectController.projectEpoch) &&
        (_ownedRootPath == oldRootPath)) {
      _ownedRootPath = newRootPath;
    }
  }

  THTextFileSaveAsStatus _mapSaveStatusToSaveAsStatus(
    THTextFileSaveStatus status,
  ) {
    return switch (status) {
      THTextFileSaveStatus.saved ||
      THTextFileSaveStatus.alreadySaved => THTextFileSaveAsStatus.saved,
      THTextFileSaveStatus.supersededBeforeWrite ||
      THTextFileSaveStatus.savedButSuperseded =>
        THTextFileSaveAsStatus.supersededBeforeWrite,
      THTextFileSaveStatus.projectChangedBeforeWrite =>
        THTextFileSaveAsStatus.projectChangedBeforeWrite,
      THTextFileSaveStatus.writtenAfterProjectChange =>
        THTextFileSaveAsStatus.writtenAfterProjectChange,
      THTextFileSaveStatus.reparseFailed =>
        THTextFileSaveAsStatus.reparseFailed,
      THTextFileSaveStatus.unknownPath => THTextFileSaveAsStatus.unknownPath,
      THTextFileSaveStatus.unsupportedNode =>
        THTextFileSaveAsStatus.unsupportedNode,
      THTextFileSaveStatus.serializationFailed =>
        THTextFileSaveAsStatus.serializationFailed,
      THTextFileSaveStatus.writeFailed => THTextFileSaveAsStatus.writeFailed,
    };
  }

  /// §5.6 fallback for a source with no project-tracked identity: a plain
  /// disk write plus a local identity update, with no directive rewriting
  /// (there is no project graph entry to rewrite and no dependents to
  /// retarget).
  Future<THTextFileSaveAsResult> _saveAsUntracked(String destination) async {
    try {
      await fileSystem.writeAsBytes(
        destination,
        MPEncodingAux.encode(content, mpDefaultEncoding),
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THTextEditorController] saveAs untracked write failed for $destination',
        error: error,
        stackTrace: stackTrace,
      );

      return THTextFileSaveAsResult(
        oldCanonicalPath: canonicalPath,
        newCanonicalPath: destination,
        projectEpoch: -1,
        requestedRevision: observedRevision,
        writtenRevision: null,
        status: THTextFileSaveAsStatus.writeFailed,
        isRootChange: false,
      );
    }

    final String previousCanonicalPath = canonicalPath;

    mpLocator.mpGeneralController.renameFileController(
      oldFilename: previousCanonicalPath,
      newFilename: destination,
    );
    canonicalPath = destination;
    _localSavedContent = content;
    isDirty = false;

    return THTextFileSaveAsResult(
      oldCanonicalPath: previousCanonicalPath,
      newCanonicalPath: destination,
      projectEpoch: -1,
      requestedRevision: observedRevision,
      writtenRevision: observedRevision,
      status: THTextFileSaveAsStatus.saved,
      isRootChange: false,
    );
  }

  @override
  @action
  Future<void> revert() async {
    _reparseTimer?.cancel();

    if (!isProjectBound) {
      _revertUntrackedFromDisk();

      return;
    }

    if (!isDirty) {
      final THTextProjectContentSnapshot snapshot = _projectController
          .textContentSnapshot(canonicalPath);

      if (snapshot.isProjectTracked) {
        content = snapshot.content;
        observedRevision = snapshot.currentRevision;
        isDirty = snapshot.isDirty;
      }

      return;
    }

    final THTextFileRevertResult result = await _projectController
        .revertTextProjectFile(
          canonicalPath: canonicalPath,
          requestedRevision: observedRevision,
          expectedProjectEpoch: _ownedProjectEpoch!,
          expectedRootPath: _ownedRootPath!,
        );

    final THTextProjectContentSnapshot? snapshot = result.snapshot;

    switch (result.status) {
      case THTextFileRevertStatus.reverted:
      case THTextFileRevertStatus.alreadyClean:
        if (snapshot != null) {
          content = snapshot.content;
          observedRevision = snapshot.currentRevision;
        }
        isDirty = false;
      case THTextFileRevertStatus.superseded:
        if (snapshot != null) {
          content = snapshot.content;
          observedRevision = snapshot.currentRevision;
          isDirty = snapshot.isDirty;
        }
      case THTextFileRevertStatus.projectChanged:
        lastOperationRejectedByProjectChange = true;
      case THTextFileRevertStatus.readFailed:
      case THTextFileRevertStatus.reparseFailed:
      case THTextFileRevertStatus.unknownPath:
        break;
    }
  }

  void _revertUntrackedFromDisk() {
    if (canonicalPath.isEmpty) {
      return;
    }

    try {
      final String diskContent = THProjectParser.readFileContent(
        canonicalPath,
        fileSystem: fileSystem,
      ).content;

      /// Revert is an undo step.
      _localUndoHistory.record(
        oldText: content,
        newText: diskContent,
        isCommand: true,
      );
      content = diskContent;
      _localSavedContent = diskContent;
      observedRevision = 0;
      isDirty = false;
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THTextEditorController] revert disk read failed for $canonicalPath',
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  /// Cancels the pending debounced `reparseFile` call, if any, without
  /// disposing the rest of the controller (unlike `dispose()`, this leaves
  /// `textEditorFocusNode` usable). Exists for tests that call `setContent`
  /// without wanting its debounce to fire later mid-test, and for the project
  /// controller's generic save path.
  @override
  @visibleForTesting
  void cancelPendingReparse() {
    _reparseTimer?.cancel();
  }

  /// Closes this tab. `removeFileTab` disposes this controller (via
  /// `MPGeneralController.removeFileController`), so no separate `dispose()`
  /// call is needed here.
  void close() {
    mpLocator.mpGeneralController.removeFileTab(filename: canonicalPath);
  }

  void dispose() {
    _reparseTimer?.cancel();
    textEditorFocusNode.dispose();
    textFieldFocusNode.dispose();
  }
}
