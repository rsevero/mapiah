// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io' show FileSystemException;
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/mp_create_thids_aux.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/auxiliary/th_file_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_join_index_aux.dart';
import 'package:mapiah/src/auxiliary/th_object_ids_aux.dart';
import 'package:mapiah/src/auxiliary/th_parsed_text_cache.dart';
import 'package:mapiah/src/auxiliary/th_scrap_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_scrap_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_survey_references_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_references_search.dart';
import 'package:mapiah/src/auxiliary/th_survey_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_written_join_aux.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/commands/types/mp_command_description_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_data/th_data_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_edit_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_coordinate_system_aux.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_file_move_aux.dart';
import 'package:mapiah/src/auxiliary/th_fix_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_undo_redo_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller_operations.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_reparse_aux.dart';
import 'package:mapiah/src/controllers/th_project_reparse_flush_result.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_revert_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_as_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/th_text_project_content_snapshot.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_result.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_station_index/th_coordinate_systems_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_rewrite_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

part 'th_project_controller.g.dart';

class THProjectController = THProjectControllerBase with _$THProjectController;

/// MobX store that loads, holds, reloads, and closes a whole Therion
/// project starting from a root `thconfig` or root `.th` file.
///
/// This is a non-UI layer: it owns the project's file/logical tree,
/// dependency indexes, revisioned pending-content tracking, and debounced
/// single-file re-parsing so that a project tree widget and text editor
/// widget can observe it.
///
/// Every lifecycle transition (`openProject`, explicit disk `reloadProject`,
/// `closeProject`) reserves exactly one new [projectEpoch] before it cancels
/// timers or clears state; every asynchronous operation captures
/// `(projectEpoch, rootConfigPath)` and refuses to mutate the project once
/// either has moved on. [THProjectController] is the sole allocator of the
/// monotonically increasing per-path content revision.
abstract class THProjectControllerBase with Store {
  /// The files are read from and written to [fileSystem], which defaults to
  /// `mpLocator.mpFileSystem`. [operations] replaces the default operations,
  /// which use it.
  THProjectControllerBase({
    THProjectControllerOperations? operations,
    MPFileSystem? fileSystem,
  }) : _operations =
           operations ??
           THProjectControllerOperations.defaults(fileSystem: fileSystem),
       _fileSystemOverride = fileSystem;

  /// The file system passed to the constructor, or null.
  final MPFileSystem? _fileSystemOverride;

  /// The files this controller reads and writes: those passed to the
  /// constructor, or `mpLocator.mpFileSystem`.
  MPFileSystem get fileSystem => _fileSystemOverride ?? mpLocator.mpFileSystem;

  THProjectControllerOperations _operations;

  /// Replaces the controller's I/O and parsing operations, so tests can
  /// drive the real lifecycle of the app-wide controller with fake loads.
  @visibleForTesting
  void setOperationsForTesting(THProjectControllerOperations operations) {
    _operations = operations;
  }

  @observable
  String rootConfigPath = '';

  @observable
  THProjectFileNode? projectRootNode;

  @observable
  bool isParsing = false;

  @observable
  ObservableList<THProjectParseError> projectErrors =
      ObservableList<THProjectParseError>();

  @observable
  String? activeSelectedNodeId;

  @observable
  ObservableMap<String, String> fileContentsCache =
      ObservableMap<String, String>();

  @observable
  ObservableSet<String> dirtyFilePaths = ObservableSet<String>();

  /// Monotonically increasing project lifecycle epoch. Advanced by exactly one
  /// at the start of every non-no-op `openProject` / explicit disk
  /// `reloadProject` / `closeProject`, before timers are cancelled or state is
  /// cleared. Read-only to the outside.
  @readonly
  int _projectEpoch = 0;

  /// Diagnostics parsed from a finished Therion run (see
  /// `th_project_therion_diagnostics_aux.dart`), kept separate from
  /// [projectErrors] because that list is fully reassigned on every
  /// `openProject`/`reloadProject`/`reparseFile`, which would silently wipe
  /// compiler diagnostics on the next keystroke if they were merged into it
  /// directly.
  @observable
  ObservableList<THProjectParseError> compilerErrors =
      ObservableList<THProjectParseError>();

  @computed
  List<THProjectParseError> get allDiagnostics => <THProjectParseError>[
    ...projectErrors,
    ...compilerErrors,
  ];

  @computed
  bool get hasUnsavedChanges => dirtyFilePaths.isNotEmpty;

  /// The index of [projectRootNode], built when first asked for after each
  /// parse; null when out of date.
  THStationIndex? _stationIndex;

  /// The project's stations and location data (see
  /// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, section
  /// 4.1), empty with no project open. Built on first use after each parse,
  /// which drops it, so it always matches the current tree.
  THStationIndex get stationIndex =>
      _stationIndex ??= THStationIndexAux.build(projectRootNode);

  /// Whether a project is open whose root is a configuration file, which
  /// Therion needs to run: anything but a data root, the root of a project
  /// opened from a `.th`. A project still loading counts, as before, so the
  /// Therion actions don't flicker while it loads. See
  /// `docs/plans/2026-12-09-open-loose-th-th2-files.md`, decision 7.
  bool get hasConfigRoot =>
      rootConfigPath.isNotEmpty && (projectRootNode is! THDataFileNode);

  /// Replaces [compilerErrors] with the diagnostics from a just-finished
  /// Therion run. Always a full replacement (never an append), so calling
  /// this with a fresh full parse result at the end of every run naturally
  /// clears diagnostics that no longer reproduce.
  @action
  void applyTherionRunDiagnostics(List<THProjectParseError> diagnostics) {
    compilerErrors = ObservableList<THProjectParseError>.of(diagnostics);
  }

  List<THProjectParseError> compilerErrorsForPath(String canonicalPath) =>
      compilerErrors
          .where((THProjectParseError error) => error.filePath == canonicalPath)
          .toList();

  final Map<String, Set<String>> _fileDependencies = <String, Set<String>>{};

  final Map<String, Set<String>> _reverseDependencies = <String, Set<String>>{};

  /// Therion's search path for the project, from its last full load
  /// ([THProjectLoadResult.searchFolders]), for incremental re-parses.
  List<String> _searchFolders = const <String>[];

  /// The files whose name has a directory part
  /// ([THProjectLoadResult.namesWithDirectory]), kept across re-parses.
  Set<String> _namesWithDirectory = const <String>{};

  final Map<String, THProjectFileNode> _nodesByCanonicalPath =
      <String, THProjectFileNode>{};

  final Map<String, THProjectNode> _nodesById = <String, THProjectNode>{};

  final Map<String, Timer> _reparseTimers = <String, Timer>{};

  /// Per-epoch count of in-flight asynchronous operations. `isParsing` is
  /// derived from the current epoch's entry, so a stale project-A completion
  /// can never clear project B's progress flag.
  final Map<int, int> _activeOpsByEpoch = <int, int>{};

  /// Coalescing map for concurrent flush callers targeting the same
  /// `path@epoch@revision`.
  final Map<String, Future<THProjectReparseFlushResult>> _inFlightReparse =
      <String, Future<THProjectReparseFlushResult>>{};

  /// Never-decremented last-allocated revision per canonical text path.
  final Map<String, int> _allocationCounter = <String, int>{};

  /// Current content revision per canonical text path.
  final Map<String, int> _currentRevision = <String, int>{};

  /// Revision represented by the currently parsed writable node per path.
  final Map<String, int> _parsedRevision = <String, int>{};

  /// Pending content per canonical text path: the text the next parse
  /// reads instead of the disk's. A path is dirty when its pending text
  /// differs from [_savedContent]'s, so undoing back to the saved text
  /// clears the unsaved mark (`docs/plans/2026-12-16-text-file-undo-history.md`).
  final Map<String, String> _pendingContent = <String, String>{};

  /// The text on disk of each project text file, as last read or saved.
  final Map<String, String> _savedContent = <String, String>{};

  /// The undo history of each project text file, while the project is open
  /// (`docs/plans/2026-12-16-text-file-undo-history.md`, decision 2).
  final Map<String, MPTextUndoHistory> _textUndoHistories =
      <String, MPTextUndoHistory>{};

  int _undoGroupCounter = 0;

  final MPProjectUndoGroups _undoGroups = MPProjectUndoGroups();

  /// Changes with what [nextFileRenameOf] gives, which isn't observable.
  @observable
  int _renamePositionsRevision = 0;

  bool _isUndoingProjectCommand = false;

  /// The last search for what names a station, a survey or a scrap.
  THTextReferencesSearch? _referencesSearch;

  /// The shape the current project's root was opened with (`null`: detected
  /// from its content); carried into reloads and dirty-preserving full
  /// re-parses.
  THProjectShape? _rootShape;

  /// Project-level diagnostics that are not attached to any tree node, such
  /// as cycle-detection warnings. Kept separately because [projectErrors] is
  /// otherwise rebuilt from a tree walk after every incremental re-parse.
  final List<THProjectParseError> _looseProjectErrors = <THProjectParseError>[];

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Opens [configFilePath] as the project's root. [rootShape] says how its
  /// root is read: [THProjectShape.config] for a `thconfig` with any name,
  /// [THProjectShape.data] for a `.th` opened without a configuration file
  /// (see `MPOpenFileAux.shapeForPath`); `null` detects it from the content.
  @action
  Future<void> openProject(
    String configFilePath, {
    THProjectShape? rootShape,
  }) async {
    final String canonicalRootPath = THProjectPathResolver.canonicalize(
      p.absolute(configFilePath),
    );

    final int epoch = _beginProjectLifecycleTransition();
    _clearProjectState();

    rootConfigPath = canonicalRootPath;
    _rootShape = rootShape;
    _beginActivity(epoch);

    try {
      final THProjectLoadResult result = await _operations.loadProject(
        canonicalRootPath,
        expectedShape: rootShape,
      );

      if (!_isCurrent(epoch, canonicalRootPath)) {
        return;
      }

      _applyFreshLoadResult(result);
      _syncSelectionToActiveTab();

      // A missing root file didn't open a project: don't remember it.
      if (result.rootNode is! THMissingFileNode) {
        mpLocator.mpRecentProjectsController.recordOpened(canonicalRootPath);
      }
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] openProject failed for $canonicalRootPath',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(epoch, canonicalRootPath)) {
        projectErrors.add(
          THProjectParseError(
            message: mpLocator.appLocalizations.thProjectOpenFailed('$error'),
            severity: THProjectParseErrorSeverity.error,
            filePath: canonicalRootPath,
            lineNumber: 0,
          ),
        );
      }
    } finally {
      _endActivity(epoch);
    }
  }

  @action
  Future<void> reloadProject() async {
    if (rootConfigPath.isEmpty) {
      return;
    }

    final String canonicalRootPath = rootConfigPath;
    final THProjectShape? rootShape = _rootShape;
    final int epoch = _beginProjectLifecycleTransition();

    _beginActivity(epoch);

    try {
      final THProjectLoadResult result = await _operations.loadProject(
        canonicalRootPath,
        expectedShape: rootShape,
      );

      if (!_isCurrent(epoch, canonicalRootPath)) {
        return;
      }

      _applyFreshLoadResult(result);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] reloadProject failed for $canonicalRootPath',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(epoch, canonicalRootPath)) {
        projectErrors.add(
          THProjectParseError(
            message: mpLocator.appLocalizations.thProjectReloadFailed('$error'),
            severity: THProjectParseErrorSeverity.error,
            filePath: canonicalRootPath,
            lineNumber: 0,
          ),
        );
      }
    } finally {
      _endActivity(epoch);
    }
  }

  @action
  void closeProject() {
    _beginProjectLifecycleTransition();
    _clearProjectState();
    _syncSelectionToActiveTab();
  }

  /// Reserves exactly one new epoch, disposes the outgoing project's file
  /// tabs/controllers, and cancels queued timers. Called once by every
  /// non-no-op public lifecycle entry point, before its first `await` and
  /// before any state reset/replacement. Never advances the epoch more than
  /// once, and never calls another public lifecycle method.
  int _beginProjectLifecycleTransition() {
    final List<String> outgoingPaths = _projectOwnedCanonicalPaths();

    _projectEpoch++;
    _cancelAllReparseTimers();
    _inFlightReparse.clear();
    _resetActivityOwnershipForCurrentEpoch();

    if (outgoingPaths.isNotEmpty) {
      mpLocator.mpGeneralController.closeProjectFileTabs(outgoingPaths);
      mpLocator.mpGeneralController.disposeTablessTH2Controllers(outgoingPaths);
    }

    return _projectEpoch;
  }

  /// Clears root/tree, indexes, diagnostics, caches, and dirty/revision state.
  /// Does not advance the epoch or cancel work.
  void _clearProjectState() {
    rootConfigPath = '';
    projectRootNode = null;
    _stationIndex = null;
    projectErrors = ObservableList<THProjectParseError>();
    compilerErrors = ObservableList<THProjectParseError>();
    activeSelectedNodeId = null;
    fileContentsCache = ObservableMap<String, String>();
    dirtyFilePaths = ObservableSet<String>();
    _fileDependencies.clear();
    _reverseDependencies.clear();
    _searchFolders = const <String>[];
    _namesWithDirectory = const <String>{};
    _nodesByCanonicalPath.clear();
    _nodesById.clear();
    _looseProjectErrors.clear();
    _allocationCounter.clear();
    _currentRevision.clear();
    _parsedRevision.clear();
    _pendingContent.clear();
    _savedContent.clear();
    _textUndoHistories.clear();
    _undoGroups.clear();
    _referencesSearch = null;
    THParsedTextCache.clear();
    _rootShape = null;
    _updateIsParsing();
    _notifyProjectFilesChanged();
  }

  /// Lets the list of files the project doesn't read follow the tree.
  void _notifyProjectFilesChanged() {
    mpLocator.thProjectUnincludedFilesController.projectFilesChanged(
      this as THProjectController,
    );
  }

  List<String> _projectOwnedCanonicalPaths() =>
      _nodesByCanonicalPath.keys.toList(growable: false);

  /// The canonical paths of every file the open project includes, the files
  /// whose tabs and controllers a lifecycle transition drops.
  List<String> get projectOwnedCanonicalPaths => _projectOwnedCanonicalPaths();

  bool _isCurrent(int epoch, String rootPath) =>
      (epoch == _projectEpoch) && (rootPath == rootConfigPath);

  void _resetActivityOwnershipForCurrentEpoch() {
    _activeOpsByEpoch.removeWhere((int epoch, _) => epoch != _projectEpoch);
    _updateIsParsing();
  }

  void _beginActivity(int epoch) {
    _activeOpsByEpoch[epoch] = (_activeOpsByEpoch[epoch] ?? 0) + 1;
    _updateIsParsing();
  }

  void _endActivity(int epoch) {
    final int next = (_activeOpsByEpoch[epoch] ?? 0) - 1;

    if (next <= 0) {
      _activeOpsByEpoch.remove(epoch);
    } else {
      _activeOpsByEpoch[epoch] = next;
    }

    _updateIsParsing();
  }

  void _updateIsParsing() {
    isParsing = (_activeOpsByEpoch[_projectEpoch] ?? 0) > 0;
  }

  // ---------------------------------------------------------------------------
  // Revisioned pending content
  // ---------------------------------------------------------------------------

  /// Synchronous, atomic allocation of the next content revision for
  /// [canonicalPath] and registration of its pending [content]. Returns the
  /// allocated revision, or `-1` when the captured project identity is stale
  /// (no project state is mutated in that case).
  ///
  /// The change enters the file's undo history as [undoMode] says, with
  /// [undoGroupID] for a project command's run.
  @action
  int registerTextContentChange({
    required String canonicalPath,
    required String content,
    required int expectedProjectEpoch,
    required String expectedRootPath,
    MPTextUndoMode undoMode = MPTextUndoMode.typing,
    int? undoGroupID,
    MPTextSelection? selectionBefore,
    MPTextSelection? selectionAfter,
  }) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return -1;
    }

    final String? oldContent = fileContentsCache[path];

    if ((undoMode != MPTextUndoMode.none) && (oldContent != null)) {
      textUndoHistoryOf(path).record(
        oldText: oldContent,
        newText: content,
        selectionBefore: selectionBefore,
        selectionAfter: selectionAfter,
        isCommand: undoMode == MPTextUndoMode.command,
        groupID: undoGroupID,
        isComposing: undoMode == MPTextUndoMode.composing,
      );
    }

    final int next = (_allocationCounter[path] ?? 0) + 1;

    _allocationCounter[path] = next;
    _currentRevision[path] = next;
    _setPending(path, content);

    return next;
  }

  /// The undo history of the project text file [canonicalPath].
  MPTextUndoHistory textUndoHistoryOf(String canonicalPath) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );

    return _textUndoHistories.putIfAbsent(path, () => MPTextUndoHistory());
  }

  /// A new id for the steps of one project command run, in every file it
  /// changes (decision 7).
  int nextUndoGroupID() => ++_undoGroupCounter;

  /// The project commands that can be undone or redone in all their files,
  /// the oldest first.
  List<MPProjectUndoGroup> get undoGroups => _undoGroups.all;

  /// The next command to undo, or to [redo], in all its files; null when
  /// there is none. [filesBlockingUndoGroup] says whether it still can be.
  MPProjectUndoGroup? nextUndoGroup({required bool redo}) =>
      _undoGroups.next(redo: redo);

  /// Registers the run [id] of a project command, once it changed its files:
  /// those of [filePaths] whose last step it is. A run that changed only one
  /// file isn't a group, unless it renamed a file ([fileRename]).
  void registerUndoGroup(
    int id,
    MPProjectUndoGroupType type,
    Iterable<String> filePaths, {
    MPFileRename? fileRename,
  }) {
    final Set<String> changedPaths = <String>{
      for (final String filePath in filePaths)
        THProjectPathResolver.canonicalize(p.absolute(filePath)),
    }..removeWhere((String path) => _nextUndoGroupIDOf(path) != id);

    if ((changedPaths.length > 1) || (fileRename != null)) {
      _undoGroups.add(
        MPProjectUndoGroup(
          id: id,
          type: type,
          filePaths: changedPaths,
          fileRename: fileRename,
        ),
      );
    }

    if (fileRename != null) {
      _keepRenamePosition(_undoGroups.byID(id)!, fileRename.newPath);
    }
  }

  /// The file [group] renamed, now [path], has just got its name: undo and
  /// redo in the file itself reach the rename at this point of its history.
  /// When the rename also changed lines of the file, their step does it.
  @action
  void _keepRenamePosition(MPProjectUndoGroup group, String path) {
    if (!isTH2Tab(path)) {
      textUndoHistoryOf(path).seal();
    }

    group.renamePosition = group.filePaths.contains(path)
        ? null
        : _undoPositionOf(path);
    _renamePositionsRevision++;
  }

  /// Where the own undo history of the file [canonicalPath] is.
  MPFileUndoPosition _undoPositionOf(String canonicalPath) {
    if (isTH2Tab(canonicalPath)) {
      return mpLocator.mpGeneralController
              .getTH2FileEditControllerIfExists(canonicalPath)
              ?.undoPosition ??
          const MPFileUndoPosition(drawingState: 0);
    }

    final MPTextUndoHistory? history = _textUndoHistories[canonicalPath];

    return MPFileUndoPosition(
      undoStep: history?.undoSteps.lastOrNull,
      redoStep: history?.redoSteps.firstOrNull,
    );
  }

  /// The rename of the file [filePath] itself, when it is the next thing to
  /// undo, or to [redo], in that file; null when it isn't.
  MPProjectUndoGroup? nextFileRenameOf(String filePath, {required bool redo}) {
    /// Read first, so that what observes this is always told.
    if ((_renamePositionsRevision == 0) || filePath.isEmpty) {
      return null;
    }

    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );

    return _undoGroups.nextRenameOf(
      path,
      position: _undoPositionOf(path),
      redo: redo,
    );
  }

  /// Whether the file [filePath] has a change of its own to undo, or to
  /// [redo], besides its rename.
  bool hasOwnStepOf(String filePath, {required bool redo}) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );

    if (isTH2Tab(path)) {
      return mpLocator.mpGeneralController
              .getTH2FileEditControllerIfExists(path)
              ?.hasOwnStep(redo: redo) ??
          false;
    }

    final MPTextUndoHistory? history = _textUndoHistories[path];

    return (history != null) && (redo ? history.canRedo : history.canUndo);
  }

  /// From now on, undo and redo in the file [filePath] itself pass over its
  /// renames, which the menus of the project still undo.
  @action
  void passOverFileRenames(String filePath) {
    _undoGroups.forgetRenamePositionsOf(
      THProjectPathResolver.canonicalize(p.absolute(filePath)),
    );
    _renamePositionsRevision++;
  }

  /// The project command run the next step to undo, or to [redo], of the file
  /// [canonicalPath] belongs to; null when it belongs to none, or when the
  /// file has none.
  int? _nextUndoGroupIDOf(String canonicalPath, {bool redo = false}) {
    if (!isTH2Tab(canonicalPath)) {
      final String? content = fileContentsCache[canonicalPath];

      return (content == null)
          ? null
          : _textUndoHistories[canonicalPath]
                ?.nextStep(content, redo: redo)
                ?.groupID;
    }

    final TH2FileEditController? controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(canonicalPath);

    if ((controller == null) ||
        !controller.isFileLoaded ||
        controller.isBroken ||
        (controller.textEditController?.isDirty ?? false)) {
      return null;
    }

    final MPUndoRedoController undoRedoController =
        controller.undoRedoController;

    if (!redo) {
      return undoRedoController.nextUndo?.groupID;
    }

    /// Text typed and undone is redone first.
    return undoRedoController.undoneText.isEmpty
        ? undoRedoController.nextRedo?.groupID
        : null;
  }

  /// The project command that changed several files whose step is the next one
  /// to undo, or to [redo], in the file [filePath]; null when there is none.
  MPProjectUndoGroup? nextUndoGroupOf(String filePath, {required bool redo}) =>
      _undoGroups.byID(
        _nextUndoGroupIDOf(
          THProjectPathResolver.canonicalize(p.absolute(filePath)),
          redo: redo,
        ),
      );

  /// The files that prevent [group] from being undone, or with [redo] redone,
  /// in all its files: those that changed since, or whose undo history was
  /// lost. For a file it renamed, also those that read it only since then:
  /// they would read a name that is gone.
  List<String> filesBlockingUndoGroup(
    MPProjectUndoGroup group, {
    required bool redo,
  }) => <String>[
    for (final String path in group.filePaths)
      if (_nextUndoGroupIDOf(path, redo: redo) != group.id) path,
    if (group.fileRename != null)
      ...dependentsOf(_undoRenameOf(group.fileRename!, redo: redo).oldPath)
          .difference(group.filePaths),
  ];

  /// What undoing [rename], or with [redo] redoing it, renames.
  static MPFileRename _undoRenameOf(
    MPFileRename rename, {
    required bool redo,
  }) => redo ? rename : (oldPath: rename.newPath, newPath: rename.oldPath);

  /// Whether [group] can be undone, or with [redo] redone, in all its files.
  bool canUndoGroup(MPProjectUndoGroup group, {required bool redo}) =>
      filesBlockingUndoGroup(group, redo: redo).isEmpty &&
      _canUndoRenameOf(group, redo: redo);

  /// Whether the file [group] renamed, if any, is there and can have its
  /// other name.
  bool _canUndoRenameOf(MPProjectUndoGroup group, {required bool redo}) {
    final MPFileRename? fileRename = group.fileRename;

    if (fileRename == null) {
      return true;
    }

    final MPFileRename rename = _undoRenameOf(fileRename, redo: redo);
    final THProjectFileNode? node = nodeByCanonicalPath(rename.oldPath);

    return (node != null) &&
        (node is! THMissingFileNode) &&
        !_isFileNameTaken(rename.oldPath, rename.newPath);
  }

  /// Undoes [group], or with [redo] redoes it, in all its files, or in none
  /// of them when one can't follow. The files change as unsaved edits, also
  /// those without a tab. A drawing in text mode leaves it and goes back to
  /// it after.
  Future<THProjectUndoResult> undoProjectCommand(
    MPProjectUndoGroup group, {
    bool redo = false,
  }) async {
    const THProjectUndoResult notNow = THProjectUndoResult(
      THProjectUndoStatus.notNow,
    );

    if (_isUndoingProjectCommand) {
      return notNow;
    }

    if (group.fileRename != null) {
      return _undoFileRename(group, redo: redo);
    }

    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;

    /// Null when nothing prevents it.
    THProjectUndoResult? refusal() {
      if (!_isCurrent(epoch, rootPath) ||
          !identical(_undoGroups.byID(group.id), group)) {
        return notNow;
      }

      final List<String> blockingPaths = filesBlockingUndoGroup(
        group,
        redo: redo,
      );

      return blockingPaths.isEmpty
          ? null
          : THProjectUndoResult(
              THProjectUndoStatus.blocked,
              blockingPaths: blockingPaths,
            );
    }

    final THProjectUndoResult? firstRefusal = refusal();

    if (firstRefusal != null) {
      return firstRefusal;
    }

    final List<TH2FileEditController> drawings = <TH2FileEditController>[
      for (final String path in group.filePaths)
        if (isTH2Tab(path))
          mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(path)!,
    ];
    final List<TH2FileEditController> leftTextMode = <TH2FileEditController>[];

    _isUndoingProjectCommand = true;

    try {
      for (final TH2FileEditController drawing in drawings) {
        if (drawing.editMode != TH2EditMode.text) {
          continue;
        }

        await drawing.leaveTextMode();

        if (drawing.editMode == TH2EditMode.text) {
          return notNow;
        }

        leftTextMode.add(drawing);
      }

      for (final TH2FileEditController drawing in drawings) {
        if (!drawing.prepareForProjectUndo()) {
          return notNow;
        }
      }

      /// The files may have changed since the first check.
      final THProjectUndoResult? lastRefusal = refusal();

      if (lastRefusal != null) {
        return lastRefusal;
      }

      /// No wait from here until every file changed.
      group.isUndone = !redo;

      for (final TH2FileEditController drawing in drawings) {
        if (redo) {
          drawing.redo();
        } else {
          drawing.undo();
        }
      }

      final List<String> textPaths = <String>[
        for (final String path in group.filePaths)
          if (!isTH2Tab(path)) path,
      ];

      final Map<String, MPTextUndoResult> textResults =
          <String, MPTextUndoResult>{};

      for (final String path in textPaths) {
        final MPTextUndoResult? textResult = _undoTextOf(path, redo: redo);

        if (textResult != null) {
          textResults[path] = textResult;
        }
      }

      for (final String path in textPaths) {
        await _flushTextOf(path, epoch: epoch, rootPath: rootPath);
      }

      return THProjectUndoResult(
        THProjectUndoStatus.done,
        textResults: textResults,
      );
    } finally {
      await _reenterTextMode(leftTextMode);
      _isUndoingProjectCommand = false;
    }
  }

  /// Undoes, or redoes, the rename of a file: on disk at once, and as
  /// unsaved edits in the files that read it. All or nothing, as
  /// [undoProjectCommand].
  Future<THProjectUndoResult> _undoFileRename(
    MPProjectUndoGroup group, {
    required bool redo,
  }) async {
    const THProjectUndoResult notNow = THProjectUndoResult(
      THProjectUndoStatus.notNow,
    );

    if (!identical(_undoGroups.byID(group.id), group)) {
      return notNow;
    }

    _isUndoingProjectCommand = true;

    try {
      return await _whileRenamingFile(
        _undoRenameOf(group.fileRename!, redo: redo).oldPath,
        () => _undoFileRenameNow(group, redo: redo),
        busy: notNow,
      );
    } finally {
      _isUndoingProjectCommand = false;
    }
  }

  Future<THProjectUndoResult> _undoFileRenameNow(
    MPProjectUndoGroup group, {
    required bool redo,
  }) async {
    final List<String> blockingPaths = filesBlockingUndoGroup(
      group,
      redo: redo,
    );

    if (blockingPaths.isNotEmpty) {
      return THProjectUndoResult(
        THProjectUndoStatus.blocked,
        blockingPaths: blockingPaths,
      );
    }

    if (!_canUndoRenameOf(group, redo: redo)) {
      return const THProjectUndoResult(THProjectUndoStatus.fileNotRenamed);
    }

    final MPFileRename rename = _undoRenameOf(group.fileRename!, redo: redo);
    final _THFileRenameOutcome outcome = await _renameOnDiskAndParse(
      rename: rename,
      newContents: <String, String>{
        for (final String path in group.filePaths)
          path: textUndoHistoryOf(path)
              .textAfterNextStep(fileContentsCache[path] ?? '', redo: redo)!,
      },
    );

    switch (outcome.status) {
      case THFileRenameStatus.renamed:
        return THProjectUndoResult(
          THProjectUndoStatus.done,
          textResults: _applyFileRenameUndo(
            group,
            rename: rename,
            outcome: outcome,
            redo: redo,
          ),
        );
      case THFileRenameStatus.notRenamedOnDisk:
      case THFileRenameStatus.notParsed:
      case THFileRenameStatus.refused:
        return const THProjectUndoResult(THProjectUndoStatus.fileNotRenamed);
      case THFileRenameStatus.notRenamedBack:
        return const THProjectUndoResult(THProjectUndoStatus.fileLeftRenamed);
      case THFileRenameStatus.busy:
      case THFileRenameStatus.projectChanged:
        return const THProjectUndoResult(THProjectUndoStatus.notNow);
    }
  }

  @action
  Map<String, MPTextUndoResult> _applyFileRenameUndo(
    MPProjectUndoGroup group, {
    required MPFileRename rename,
    required _THFileRenameOutcome outcome,
    required bool redo,
  }) {
    group.isUndone = !redo;
    applyFileMove(
      oldPath: rename.oldPath,
      newPath: rename.newPath,
      result: outcome.result!,
      overrides: outcome.overrides,
    );

    final Map<String, MPTextUndoResult> textResults =
        <String, MPTextUndoResult>{};

    for (final String path in group.filePaths) {
      final String currentPath = (path == rename.oldPath)
          ? rename.newPath
          : path;
      final MPTextUndoResult? textResult = _undoTextOf(currentPath, redo: redo);

      if (textResult != null) {
        textResults[currentPath] = textResult;
      }
    }

    _keepRenamePosition(_undoGroups.byID(group.id)!, rename.newPath);

    return textResults;
  }

  /// The controller of the project file [path]'s text tab; null when it has
  /// none.
  THTextEditorController? _textTabOf(String path) {
    final THTextEditorController? editor = mpLocator.mpGeneralController
        .getTextEditorControllerIfExists(path);

    return ((editor != null) && editor.matchesCurrentProject()) ? editor : null;
  }

  /// Undoes or redoes the last step of the project text file [path], through
  /// its tab when it has one, without parsing the project again.
  MPTextUndoResult? _undoTextOf(String path, {required bool redo}) {
    final THTextEditorController? editor = _textTabOf(path);

    if (editor != null) {
      return redo ? editor.redo() : editor.undo();
    }

    final MPTextUndoHistory history = textUndoHistoryOf(path);
    final String content = fileContentsCache[path] ?? '';
    final MPTextUndoResult? result = redo
        ? history.redo(content)
        : history.undo(content);

    if (result != null) {
      registerTextContentChange(
        canonicalPath: path,
        content: result.text,
        expectedProjectEpoch: _projectEpoch,
        expectedRootPath: rootConfigPath,
        undoMode: MPTextUndoMode.none,
      );
    }

    return result;
  }

  /// Parses the project again with the current text of [path].
  Future<void> _flushTextOf(
    String path, {
    required int epoch,
    required String rootPath,
  }) async {
    final THTextEditorController? editor = _textTabOf(path);

    if (editor != null) {
      await editor.flushPendingReparse();
    } else {
      await flushPendingReparse(
        canonicalPath: path,
        expectedRevision: _currentRevision[path] ?? 0,
        expectedProjectEpoch: epoch,
        expectedRootPath: rootPath,
      );
    }
  }

  /// From now on, the steps of [group] are ordinary ones of their files.
  @action
  void splitUndoGroup(MPProjectUndoGroup group) {
    _undoGroups.split(group.id);
    _renamePositionsRevision++;
  }

  /// The undo history of a file went with it from [oldPath] to [newPath], in
  /// a _Save as_.
  void renameFileInUndoGroups(String oldPath, String newPath) {
    _undoGroups.renameFile(oldPath, newPath);
  }

  /// Undoes ([redo] false) or redoes the last step of the project text file
  /// [canonicalPath] without a tab: the text changes as an unsaved edit, and
  /// the project is parsed again. Null when there is nothing to undo or
  /// redo, or the project changed.
  Future<MPTextUndoResult?> undoTextFile(
    String canonicalPath, {
    bool redo = false,
  }) async {
    final THTextProjectContentSnapshot snapshot = textContentSnapshot(
      canonicalPath,
    );

    if (!snapshot.isProjectTracked) {
      return null;
    }

    final MPTextUndoHistory history = textUndoHistoryOf(snapshot.canonicalPath);
    final MPTextUndoResult? result = redo
        ? history.redo(snapshot.content)
        : history.undo(snapshot.content);

    if (result == null) {
      return null;
    }

    final int revision = registerTextContentChange(
      canonicalPath: snapshot.canonicalPath,
      content: result.text,
      expectedProjectEpoch: snapshot.projectEpoch,
      expectedRootPath: snapshot.rootPath,
      undoMode: MPTextUndoMode.none,
    );

    if (revision == -1) {
      return null;
    }

    await flushPendingReparse(
      canonicalPath: snapshot.canonicalPath,
      expectedRevision: revision,
      expectedProjectEpoch: snapshot.projectEpoch,
      expectedRootPath: snapshot.rootPath,
    );

    return result;
  }

  /// One synchronous project-content snapshot for [canonicalPath]: content,
  /// current revision, dirty/pending status, project epoch, and root path.
  /// When the project does not track the path, returns an explicitly untracked
  /// snapshot and the caller falls back to its own disk read.
  THTextProjectContentSnapshot textContentSnapshot(String canonicalPath) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );
    final THProjectFileNode? node = _nodesByCanonicalPath[path];
    final bool tracked = (node is THConfigFileNode) || (node is THDataFileNode);

    if (!tracked) {
      return THTextProjectContentSnapshot.untracked(
        canonicalPath: path,
        content: '',
      );
    }

    return THTextProjectContentSnapshot(
      canonicalPath: path,
      content: fileContentsCache[path] ?? '',
      currentRevision: _currentRevision[path] ?? 0,
      isDirty: dirtyFilePaths.contains(path),
      projectEpoch: _projectEpoch,
      rootPath: rootConfigPath,
      isProjectTracked: true,
    );
  }

  /// Each project text file with unsaved changes and its unsaved text, by
  /// canonical path: a read-only view, for auto save backups.
  Map<String, String> get pendingTextContents =>
      UnmodifiableMapView<String, String>(_pendingContent);

  /// The current content revision of the text file [canonicalPath]: it
  /// advances with every change of its text.
  int textRevisionOf(String canonicalPath) =>
      _currentRevision[THProjectPathResolver.canonicalize(
        p.absolute(canonicalPath),
      )] ??
      0;

  void _setPending(String path, String content) {
    _pendingContent[path] = content;
    fileContentsCache[path] = content;
    _markDirtyIfChanged(path, content);
  }

  /// Marks [path] unsaved when [content] differs from its saved text.
  void _markDirtyIfChanged(String path, String content) {
    final String? saved = _savedContent[path];

    if ((saved != null) && (saved == content)) {
      dirtyFilePaths.remove(path);
    } else {
      dirtyFilePaths.add(path);
    }
  }

  void _clearPending(String path) {
    _pendingContent.remove(path);
    dirtyFilePaths.remove(path);
  }

  // ---------------------------------------------------------------------------
  // Re-parse
  // ---------------------------------------------------------------------------

  /// Editor-timer entry point. Accepts only a revision previously allocated
  /// for the same epoch/path, refuses to replace a path's pending record with
  /// an older revision or different content, and schedules the project-level
  /// debounce that drains into [flushPendingReparse].
  @action
  Future<void> reparseFile({
    required String filePath,
    required String updatedContent,
    required int revision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return;
    }

    if (revision > (_allocationCounter[path] ?? 0)) {
      // Not an allocated revision; the controller never allocates here.
      return;
    }

    final int? current = _currentRevision[path];
    if ((current != null) && (revision < current)) {
      return;
    }

    // A late callback for a revision that is already parsed and no longer
    // pending (saved or reverted) is idempotent: it must not recreate
    // pending/dirty state.
    if ((revision == current) &&
        (_parsedRevision[path] == revision) &&
        !_pendingContent.containsKey(path)) {
      return;
    }

    if ((current != null) &&
        (revision == current) &&
        _pendingContent.containsKey(path) &&
        (_pendingContent[path] != updatedContent)) {
      return;
    }

    _currentRevision[path] = revision;
    _setPending(path, updatedContent);

    _reparseTimers[path]?.cancel();
    _reparseTimers[path] = Timer(
      const Duration(milliseconds: mpProjectReparseDebounceMilliseconds),
      () {
        unawaited(
          flushPendingReparse(
            canonicalPath: path,
            expectedRevision: _currentRevision[path] ?? revision,
            expectedProjectEpoch: expectedProjectEpoch,
            expectedRootPath: expectedRootPath,
          ),
        );
      },
    );
  }

  /// Drains the project-level re-parse timer for [canonicalPath] and awaits
  /// the actual work needed for [expectedRevision], using the dirty-preserving
  /// in-memory full-project re-parse whenever the incremental splice cannot be
  /// used. Returns a typed outcome; only [THProjectReparseFlushStatus.reparsed]
  /// / [THProjectReparseFlushStatus.alreadyCurrent] with a matching parsed
  /// revision permit the save boundary to proceed.
  @action
  Future<THProjectReparseFlushResult> flushPendingReparse({
    required String canonicalPath,
    required int expectedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) async {
    final Future<void>? fileRename = _fileRename;

    if (fileRename != null) {
      await fileRename;
    }

    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return _flushResult(
        path,
        expectedProjectEpoch,
        expectedRevision,
        null,
        THProjectReparseFlushStatus.projectChanged,
      );
    }

    _reparseTimers.remove(path)?.cancel();

    final int? currentRevision = _currentRevision[path];
    final int? parsedRevision = _parsedRevision[path];

    if (!_pendingContent.containsKey(path)) {
      return _flushResult(
        path,
        _projectEpoch,
        expectedRevision,
        parsedRevision,
        (parsedRevision == expectedRevision)
            ? THProjectReparseFlushStatus.alreadyCurrent
            : THProjectReparseFlushStatus.superseded,
      );
    }

    if ((currentRevision != null) && (currentRevision > expectedRevision)) {
      unawaited(
        flushPendingReparse(
          canonicalPath: path,
          expectedRevision: currentRevision,
          expectedProjectEpoch: _projectEpoch,
          expectedRootPath: rootConfigPath,
        ),
      );

      return _flushResult(
        path,
        _projectEpoch,
        expectedRevision,
        parsedRevision,
        THProjectReparseFlushStatus.superseded,
      );
    }

    if (parsedRevision == expectedRevision) {
      return _flushResult(
        path,
        _projectEpoch,
        expectedRevision,
        parsedRevision,
        THProjectReparseFlushStatus.alreadyCurrent,
      );
    }

    final String key = '$path@$_projectEpoch@$expectedRevision';
    final Future<THProjectReparseFlushResult>? existing = _inFlightReparse[key];
    if (existing != null) {
      return existing;
    }

    final Future<THProjectReparseFlushResult> work = _doReparse(
      path,
      _projectEpoch,
      expectedRevision,
    );
    _inFlightReparse[key] = work;

    try {
      return await work;
    } finally {
      _inFlightReparse.remove(key);
    }
  }

  Future<THProjectReparseFlushResult> _doReparse(
    String path,
    int epoch,
    int targetRevision,
  ) async {
    _beginActivity(epoch);

    try {
      final THProjectFileNode? existingNode = _nodesByCanonicalPath[path];

      if (existingNode is TH2FileNode) {
        return _flushResult(
          path,
          epoch,
          targetRevision,
          _parsedRevision[path],
          THProjectReparseFlushStatus.failed,
        );
      }

      // A configuration file's `source` lines change Therion's search path,
      // which only a full re-parse rebuilds.
      final bool mustFullReparse =
          (projectRootNode == null) ||
          (path == rootConfigPath) ||
          (existingNode == null) ||
          (existingNode is THConfigFileNode) ||
          (existingNode.parent == null);

      if (!mustFullReparse) {
        final bool incrementalDone = await _tryIncrementalReparse(
          path,
          epoch,
          targetRevision,
          existingNode,
        );

        if (!_isCurrent(epoch, rootConfigPath)) {
          return _flushResult(
            path,
            epoch,
            targetRevision,
            null,
            THProjectReparseFlushStatus.projectChanged,
          );
        }

        if (incrementalDone) {
          return _flushResult(
            path,
            epoch,
            targetRevision,
            _parsedRevision[path],
            THProjectReparseFlushStatus.reparsed,
          );
        }
      }

      return await _fullDirtyPreservingReparse(path, epoch, targetRevision);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] reparse failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return _flushResult(
        path,
        epoch,
        targetRevision,
        _parsedRevision[path],
        THProjectReparseFlushStatus.failed,
      );
    } finally {
      _endActivity(epoch);
    }
  }

  /// Attempts the local shallow-parse + splice path. Returns `true` on
  /// success (tree spliced, parsed revision updated), `false` when a full
  /// dirty-preserving re-parse is required instead (root/parent moved,
  /// reference-role/expected-shape conflict).
  Future<bool> _tryIncrementalReparse(
    String path,
    int epoch,
    int targetRevision,
    THProjectFileNode existingNode,
  ) async {
    final THProjectNode? parent = existingNode.parent;
    if (parent == null) {
      return false;
    }

    final THProjectShape shape = existingNode is THConfigFileNode
        ? THProjectShape.config
        : THProjectShape.data;
    final String content = _pendingContent[path]!;

    final THProjectFileNode freshNode = await _operations.parseFileContent(
      canonicalPath: path,
      content: content,
      shape: shape,
      sourceFilePath: existingNode.sourceFilePath,
      lineNumber: existingNode.lineNumber,
    );

    if (!_isCurrent(epoch, rootConfigPath)) {
      return false;
    }

    final Map<String, THProjectFileNode> reuseCache =
        collectDescendantFileNodes(existingNode);
    final String projectRootDirectory = p.dirname(rootConfigPath);

    final THProjectSpliceResult spliceResult = await _operations
        .spliceFileNodeChildren(
          targetNode: freshNode,
          canonicalPath: path,
          projectRootDirectory: projectRootDirectory,
          reuseByCanonicalPath: reuseCache,
          searchFolders: _searchFolders,
          namesWithDirectory: _namesWithDirectory,
        );

    if (!_isCurrent(epoch, rootConfigPath)) {
      return false;
    }

    if (spliceResult.shapeConflictPath != null) {
      return false;
    }

    final int childIndex = parent.children.indexOf(existingNode);
    if (childIndex == -1) {
      return false;
    }

    _namesWithDirectory = spliceResult.namesWithDirectory;
    parent.children[childIndex] = freshNode;
    freshNode.parent = parent;

    _reindexAfterTreeChange(spliceResult.projectErrors);
    _parsedRevision[path] = targetRevision;

    return true;
  }

  Future<THProjectReparseFlushResult> _fullDirtyPreservingReparse(
    String path,
    int epoch,
    int targetRevision,
  ) async {
    final Map<String, THProjectContentOverride> overrides = _buildOverrideMap();

    final THProjectLoadResult result;
    try {
      result = await _operations.loadProject(
        rootConfigPath,
        expectedShape: _rootShape,
        contentOverrides: overrides,
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] full dirty-preserving reparse failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return _flushResult(
        path,
        epoch,
        targetRevision,
        _parsedRevision[path],
        THProjectReparseFlushStatus.failed,
      );
    }

    if (!_isCurrent(epoch, rootConfigPath)) {
      return _flushResult(
        path,
        epoch,
        targetRevision,
        null,
        THProjectReparseFlushStatus.projectChanged,
      );
    }

    _applyDirtyPreservingReparseResult(result, overridesUsed: overrides);

    final int? parsedRevision = _parsedRevision[path];

    return _flushResult(
      path,
      epoch,
      targetRevision,
      parsedRevision,
      (parsedRevision == targetRevision)
          ? THProjectReparseFlushStatus.reparsed
          : THProjectReparseFlushStatus.superseded,
    );
  }

  Map<String, THProjectContentOverride> _buildOverrideMap() {
    final Map<String, THProjectContentOverride> overrides =
        <String, THProjectContentOverride>{};

    for (final MapEntry<String, String> entry in _pendingContent.entries) {
      overrides[entry.key] = THProjectContentOverride(
        content: entry.value,
        revision: _currentRevision[entry.key] ?? 0,
      );
    }

    return Map<String, THProjectContentOverride>.unmodifiable(overrides);
  }

  THProjectReparseFlushResult _flushResult(
    String path,
    int epoch,
    int expectedRevision,
    int? parsedRevision,
    THProjectReparseFlushStatus status,
  ) {
    return THProjectReparseFlushResult(
      canonicalPath: path,
      projectEpoch: epoch,
      expectedRevision: expectedRevision,
      parsedRevision: parsedRevision,
      status: status,
    );
  }

  // ---------------------------------------------------------------------------
  // Revert
  // ---------------------------------------------------------------------------

  /// Revision-aware revert of one project-tracked text file to its on-disk
  /// content. Reserves a fresh revision for the disk content, parses it under
  /// the captured epoch/root, and only publishes it as clean while
  /// [requestedRevision] is still current. Read/re-parse failure, project
  /// replacement, or a newer edit preserves the pending revision.
  Future<THTextFileRevertResult> revertTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) => _asFileOperation(
    () => _revertTextProjectFile(
      canonicalPath: canonicalPath,
      requestedRevision: requestedRevision,
      expectedProjectEpoch: expectedProjectEpoch,
      expectedRootPath: expectedRootPath,
    ),
  );

  @action
  Future<THTextFileRevertResult> _revertTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );

    THTextFileRevertResult result(
      THTextFileRevertStatus status, {
      int? reservedRevision,
      THTextProjectContentSnapshot? snapshot,
    }) {
      return THTextFileRevertResult(
        canonicalPath: path,
        projectEpoch: expectedProjectEpoch,
        requestedRevision: requestedRevision,
        reservedRevision: reservedRevision,
        status: status,
        snapshot: snapshot,
      );
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return result(THTextFileRevertStatus.projectChanged);
    }

    final THProjectFileNode? node = _nodesByCanonicalPath[path];
    if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
      return result(THTextFileRevertStatus.unknownPath);
    }

    final int currentRevision = _currentRevision[path] ?? 0;
    if (currentRevision != requestedRevision) {
      return result(
        THTextFileRevertStatus.superseded,
        snapshot: textContentSnapshot(path),
      );
    }

    if (!_pendingContent.containsKey(path)) {
      return result(
        THTextFileRevertStatus.alreadyClean,
        snapshot: textContentSnapshot(path),
      );
    }

    final ({String content, String encoding}) disk;
    try {
      disk = _operations.readFileContent(path);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] revert read failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return result(THTextFileRevertStatus.readFailed);
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return result(THTextFileRevertStatus.projectChanged);
    }
    if ((_currentRevision[path] ?? 0) != requestedRevision) {
      return result(
        THTextFileRevertStatus.superseded,
        snapshot: textContentSnapshot(path),
      );
    }

    final int reservedRevision = (_allocationCounter[path] ?? 0) + 1;
    _allocationCounter[path] = reservedRevision;

    final Map<String, THProjectContentOverride> overrides =
        <String, THProjectContentOverride>{
          ..._buildOverrideMap(),
          path: THProjectContentOverride(
            content: disk.content,
            revision: reservedRevision,
          ),
        };

    final THProjectLoadResult loadResult;
    try {
      loadResult = await _operations.loadProject(
        rootConfigPath,
        expectedShape: _rootShape,
        contentOverrides: Map<String, THProjectContentOverride>.unmodifiable(
          overrides,
        ),
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] revert reparse failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return result(
        THTextFileRevertStatus.reparseFailed,
        reservedRevision: reservedRevision,
      );
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return result(
        THTextFileRevertStatus.projectChanged,
        reservedRevision: reservedRevision,
      );
    }
    if ((_currentRevision[path] ?? 0) != requestedRevision) {
      return result(
        THTextFileRevertStatus.superseded,
        reservedRevision: reservedRevision,
        snapshot: textContentSnapshot(path),
      );
    }

    _applyDirtyPreservingReparseResult(loadResult, overridesUsed: overrides);

    // Publish the reserved disk revision as the clean current/parsed revision
    // for the target only.
    _currentRevision[path] = reservedRevision;
    _parsedRevision[path] = reservedRevision;

    /// Revert is an undo step (section 4 of
    /// `docs/plans/2026-12-16-text-file-undo-history.md`).
    final String? revertedContent = fileContentsCache[path];

    if (revertedContent != null) {
      textUndoHistoryOf(path).record(
        oldText: revertedContent,
        newText: disk.content,
        isCommand: true,
      );
    }

    fileContentsCache[path] = disk.content;
    _savedContent[path] = disk.content;
    _clearPending(path);

    return result(
      THTextFileRevertStatus.reverted,
      reservedRevision: reservedRevision,
      snapshot: textContentSnapshot(path),
    );
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------

  /// Typed, revision-aware persistence of one writable text (config/data)
  /// file. Callers consume the result directly and never infer success from
  /// observable state or diagnostics.
  Future<THTextFileSaveResult> saveTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) => _asFileOperation(
    () => _saveTextProjectFile(
      canonicalPath: canonicalPath,
      requestedRevision: requestedRevision,
      expectedProjectEpoch: expectedProjectEpoch,
      expectedRootPath: expectedRootPath,
    ),
  );

  @action
  Future<THTextFileSaveResult> _saveTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );

    THTextFileSaveResult make(
      THTextFileSaveStatus status, {
      int? writtenRevision,
      int? currentRevision,
    }) {
      return THTextFileSaveResult(
        canonicalPath: path,
        projectEpoch: expectedProjectEpoch,
        requestedRevision: requestedRevision,
        writtenRevision: writtenRevision,
        currentRevision: currentRevision,
        status: status,
      );
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(THTextFileSaveStatus.projectChangedBeforeWrite);
    }

    final THProjectFileNode? node = _nodesByCanonicalPath[path];
    if (node == null) {
      return make(THTextFileSaveStatus.unknownPath);
    }
    if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
      return make(THTextFileSaveStatus.unsupportedNode);
    }

    if (_parsedRevision[path] != requestedRevision) {
      return make(
        THTextFileSaveStatus.reparseFailed,
        currentRevision: _currentRevision[path],
      );
    }

    final int? currentRevision = _currentRevision[path];
    final bool hasPending = _pendingContent.containsKey(path);

    if ((currentRevision != null) && (currentRevision != requestedRevision)) {
      return make(
        THTextFileSaveStatus.supersededBeforeWrite,
        currentRevision: currentRevision,
      );
    }
    if ((currentRevision == requestedRevision) && !hasPending) {
      return make(
        THTextFileSaveStatus.alreadySaved,
        currentRevision: currentRevision,
      );
    }

    final Uint8List bytes;
    try {
      bytes = _operations.serializeNode(node);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTextProjectFile serialize failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return make(
        THTextFileSaveStatus.serializationFailed,
        currentRevision: currentRevision,
      );
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(THTextFileSaveStatus.projectChangedBeforeWrite);
    }

    try {
      await _operations.writeBytes(path, bytes);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTextProjectFile write failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(expectedProjectEpoch, expectedRootPath)) {
        projectErrors.add(
          THProjectParseError(
            message: mpLocator.appLocalizations.thProjectSaveFailed(
              path,
              '$error',
            ),
            severity: THProjectParseErrorSeverity.error,
            filePath: path,
            lineNumber: 0,
          ),
        );

        return make(
          THTextFileSaveStatus.writeFailed,
          currentRevision: _currentRevision[path],
        );
      }

      return make(THTextFileSaveStatus.writeFailed);
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(
        THTextFileSaveStatus.writtenAfterProjectChange,
        writtenRevision: requestedRevision,
      );
    }

    final int? latestRevision = _currentRevision[path];
    if (latestRevision == requestedRevision) {
      _savedContent[path] = fileContentsCache[path] ?? '';
      _clearPending(path);

      return make(
        THTextFileSaveStatus.saved,
        writtenRevision: requestedRevision,
        currentRevision: latestRevision,
      );
    }

    return make(
      THTextFileSaveStatus.savedButSuperseded,
      writtenRevision: requestedRevision,
      currentRevision: latestRevision,
    );
  }

  // ---------------------------------------------------------------------------
  // Save As
  // ---------------------------------------------------------------------------

  /// Moves a writable text (config/data) file to [newCanonicalPath], keeping
  /// the project graph meaning-preserving: this file's own relative
  /// `source`/`input`/`import` directives are rewritten to keep resolving to
  /// their pre-move targets, and every currently loaded file with an
  /// incoming reference to [oldCanonicalPath] is rewritten to reach the new
  /// location. The old file is retained on disk untouched (copy semantics);
  /// rewritten referencing files become dirty and are saved only through the
  /// normal Save/Save All path. Mirrors [saveTextProjectFile]'s validation
  /// discipline; does not itself flush pending edits (the caller must, per
  /// [saveTextProjectFile]'s own contract).
  Future<THTextFileSaveAsResult> saveTextProjectFileAs({
    required String oldCanonicalPath,
    required String newCanonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) => _asFileOperation(
    () => _saveTextProjectFileAs(
      oldCanonicalPath: oldCanonicalPath,
      newCanonicalPath: newCanonicalPath,
      requestedRevision: requestedRevision,
      expectedProjectEpoch: expectedProjectEpoch,
      expectedRootPath: expectedRootPath,
    ),
  );

  @action
  Future<THTextFileSaveAsResult> _saveTextProjectFileAs({
    required String oldCanonicalPath,
    required String newCanonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) async {
    final String oldPath = THProjectPathResolver.canonicalize(
      p.absolute(oldCanonicalPath),
    );
    final String newPath = THProjectPathResolver.canonicalize(
      p.absolute(newCanonicalPath),
    );
    final bool isRootChange = oldPath == rootConfigPath;

    THTextFileSaveAsResult make(
      THTextFileSaveAsStatus status, {
      int? writtenRevision,
    }) {
      return THTextFileSaveAsResult(
        oldCanonicalPath: oldPath,
        newCanonicalPath: newPath,
        projectEpoch: expectedProjectEpoch,
        requestedRevision: requestedRevision,
        writtenRevision: writtenRevision,
        status: status,
        isRootChange: isRootChange,
      );
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(THTextFileSaveAsStatus.projectChangedBeforeWrite);
    }

    final THProjectFileNode? node = _nodesByCanonicalPath[oldPath];
    if (node == null) {
      return make(THTextFileSaveAsStatus.unknownPath);
    }
    if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
      return make(THTextFileSaveAsStatus.unsupportedNode);
    }

    if (_parsedRevision[oldPath] != requestedRevision) {
      return make(THTextFileSaveAsStatus.reparseFailed);
    }

    final int? currentRevision = _currentRevision[oldPath];
    if ((currentRevision != null) && (currentRevision != requestedRevision)) {
      return make(THTextFileSaveAsStatus.supersededBeforeWrite);
    }

    if (_hasSaveAsDestinationCollision(newPath)) {
      projectErrors.add(
        THProjectParseError(
          message: mpLocator
              .appLocalizations
              .textEditorTabSaveAsDestinationCollision,
          severity: THProjectParseErrorSeverity.error,
          filePath: oldPath,
          lineNumber: 0,
        ),
      );

      return make(THTextFileSaveAsStatus.destinationCollision);
    }

    final _THSaveAsRewritePlan plan;
    try {
      plan = await _buildSaveAsRewritePlan(
        node: node,
        oldPath: oldPath,
        newPath: newPath,
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTextProjectFileAs rewrite/serialize failed for $oldPath -> $newPath',
        error: error,
        stackTrace: stackTrace,
      );

      return make(THTextFileSaveAsStatus.serializationFailed);
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(THTextFileSaveAsStatus.projectChangedBeforeWrite);
    }

    try {
      await _operations.writeBytes(newPath, plan.destinationBytes);
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTextProjectFileAs write failed for $newPath',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(expectedProjectEpoch, expectedRootPath)) {
        projectErrors.add(
          THProjectParseError(
            message: mpLocator.appLocalizations.thProjectSaveAsFailed(
              oldPath,
              newPath,
              '$error',
            ),
            severity: THProjectParseErrorSeverity.error,
            filePath: oldPath,
            lineNumber: 0,
          ),
        );
      }

      return make(THTextFileSaveAsStatus.writeFailed);
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(
        THTextFileSaveAsStatus.writtenAfterProjectChange,
        writtenRevision: requestedRevision,
      );
    }

    final Map<String, THProjectContentOverride> overrides =
        Map<String, THProjectContentOverride>.of(_buildOverrideMap())
          ..remove(oldPath)
          ..[newPath] = THProjectContentOverride(
            content: plan.destinationContent,
            revision: 0,
          );

    for (final MapEntry<String, String> entry
        in plan.dependentRewrittenContent.entries) {
      overrides[entry.key] = _overrideOfNewText(entry.key, entry.value);
    }

    final THProjectLoadResult loadResult;
    try {
      loadResult = await _operations.loadProject(
        isRootChange ? newPath : rootConfigPath,
        expectedShape: _rootShape,
        contentOverrides: Map<String, THProjectContentOverride>.unmodifiable(
          overrides,
        ),
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTextProjectFileAs rebuild failed for $oldPath -> $newPath',
        error: error,
        stackTrace: stackTrace,
      );

      if (_isCurrent(expectedProjectEpoch, expectedRootPath)) {
        projectErrors.add(
          THProjectParseError(
            message: mpLocator.appLocalizations.thProjectSaveAsFailed(
              oldPath,
              newPath,
              '$error',
            ),
            severity: THProjectParseErrorSeverity.error,
            filePath: oldPath,
            lineNumber: 0,
          ),
        );
      }

      return make(THTextFileSaveAsStatus.rebuildFailed);
    }

    if (!_isCurrent(expectedProjectEpoch, expectedRootPath)) {
      return make(
        THTextFileSaveAsStatus.writtenAfterProjectChange,
        writtenRevision: requestedRevision,
      );
    }

    if (isRootChange) {
      rootConfigPath = newPath;
      mpLocator.mpProjectTreeViewController.copyChoice(oldPath, newPath);
      mpLocator.mpGeneralController.moveProjectRootInControllers(
        oldRootPath: oldPath,
        newRootPath: newPath,
      );
    }

    _applyDirtyPreservingReparseResult(loadResult, overridesUsed: overrides);

    // The rebuild's dirty-preserving pass above may have re-marked
    // [oldPath] dirty from its still-present pending record (it no longer
    // has a node in the rebuilt tree); retire its bookkeeping now that the
    // move has committed. MobX action batching means no observer sees the
    // transient state in between.
    _allocationCounter.remove(oldPath);
    _currentRevision.remove(oldPath);
    _parsedRevision.remove(oldPath);
    _pendingContent.remove(oldPath);
    dirtyFilePaths.remove(oldPath);
    fileContentsCache.remove(oldPath);
    _savedContent.remove(oldPath);

    /// The rebuild caches only the texts it reads from the disk, and it got
    /// this one as an override. The file's tab loads it from the cache.
    fileContentsCache[newPath] = plan.destinationContent;
    _savedContent[newPath] = plan.destinationContent;

    /// _Save as_ moves the history with the file (section 4 of
    /// `docs/plans/2026-12-16-text-file-undo-history.md`).
    final MPTextUndoHistory? movedHistory = _textUndoHistories.remove(oldPath);

    if (movedHistory != null) {
      _textUndoHistories[newPath] = movedHistory;
    }

    renameFileInUndoGroups(oldPath, newPath);

    // Make every rewritten dependent visibly dirty, exactly like a normal
    // edit; the user still saves it explicitly through Save/Save All.
    _setTextsByCommand(
      plan.dependentRewrittenContent,
      undoGroupID: nextUndoGroupID(),
    );

    return make(
      THTextFileSaveAsStatus.saved,
      writtenRevision: requestedRevision,
    );
  }

  /// The rename of a project file being done, if any: what reads or writes
  /// the project's files waits for it.
  Future<void>? _fileRename;

  /// How many saves and reverts are being done.
  int _fileOperationCount = 0;

  /// Runs [operation], a save or a revert, once no file is being renamed.
  Future<T> _asFileOperation<T>(Future<T> Function() operation) async {
    final Future<void>? fileRename = _fileRename;

    if (fileRename != null) {
      await fileRename;
    }

    _fileOperationCount++;

    try {
      return await operation();
    } finally {
      _fileOperationCount--;
    }
  }

  /// Renames the project file [filePath] to [newName], on disk at once, and
  /// changes the lines that read it as unsaved edits, all in one command
  /// run. See `docs/plans/2026-12-27-rename-project-file.md`, step 4.
  ///
  /// When it can't be done nothing changes: a file already renamed on disk
  /// gets its old name back.
  Future<THFileRenameResult> renameProjectFile({
    required String filePath,
    required String newName,
  }) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );

    return _whileRenamingFile(
      path,
      () => _renameProjectFile(path, newName),
      busy: const THFileRenameResult(THFileRenameStatus.busy),
    );
  }

  /// Runs [rename], which renames the project file [path], while nothing
  /// else reads or writes the project's files; gives [busy], without running
  /// it, when something already does.
  Future<T> _whileRenamingFile<T extends Object>(
    String path,
    Future<T> Function() rename, {
    required T busy,
  }) async {
    final TH2FileEditController? drawing = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(path);

    if ((_fileRename != null) ||
        isParsing ||
        MPTherionRunner.isAnyRunning ||
        (_fileOperationCount > 0) ||
        (drawing?.isLoading ?? false)) {
      return busy;
    }

    final int epoch = _projectEpoch;
    final Completer<void> done = Completer<void>();

    _fileRename = done.future;
    _beginActivity(epoch);

    try {
      /// The drawing isn't saved meanwhile either.
      return (drawing == null)
          ? await rename()
          : (await drawing.runGatedOperation(rename) ?? busy);
    } finally {
      _endActivity(epoch);
      _fileRename = null;
      done.complete();
    }
  }

  Future<THFileRenameResult> _renameProjectFile(
    String path,
    String newName,
  ) async {
    final THFileRenamePlan plan = planFileRename(
      filePath: path,
      newName: newName,
    );

    if (!plan.canRename) {
      return THFileRenameResult(THFileRenameStatus.refused, plan: plan);
    }

    final _THFileRenameOutcome outcome = await _renameOnDiskAndParse(
      rename: (oldPath: path, newPath: plan.newPath),
      newContents: plan.newContents,
    );

    if (outcome.status == THFileRenameStatus.renamed) {
      _applyFileRename(path: path, plan: plan, outcome: outcome);
    }

    return THFileRenameResult(
      outcome.status,
      plan: plan,
      errorMessage: outcome.errorMessage,
    );
  }

  /// Renames a file on disk and parses the project with it and
  /// [newContents], the new texts of the files that read it. Nothing else
  /// changes: the caller applies the outcome. When it isn't
  /// [THFileRenameStatus.renamed], the file has its old name back, unless it
  /// is [THFileRenameStatus.notRenamedBack].
  Future<_THFileRenameOutcome> _renameOnDiskAndParse({
    required MPFileRename rename,
    required Map<String, String> newContents,
  }) async {
    final (:String oldPath, :String newPath) = rename;
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;

    try {
      fileSystem.renameFileSync(source: oldPath, destination: newPath);
    } on FileSystemException catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] renaming $oldPath to $newPath failed',
        error: error,
        stackTrace: stackTrace,
      );

      return _THFileRenameOutcome(
        THFileRenameStatus.notRenamedOnDisk,
        errorMessage: error.osError?.message ?? error.message,
      );
    }

    final Map<String, int> revisions = Map<String, int>.of(_currentRevision);
    final Map<String, THProjectContentOverride> overrides = fileMoveOverrides(
      oldPath: oldPath,
      newPath: newPath,
      newContents: newContents,
    );
    THProjectLoadResult? result;

    try {
      result = await _operations.loadProject(
        (oldPath == rootPath) ? newPath : rootPath,
        expectedShape: _rootShape,
        contentOverrides: overrides,
      );
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] parsing with $oldPath renamed to $newPath '
        'failed',
        error: error,
        stackTrace: stackTrace,
      );
    }

    /// A text changed or the project closed while it was parsed: [result]
    /// is outdated.
    final bool isChanged =
        !_isCurrent(epoch, rootPath) ||
        !const MapEquality<String, int>().equals(revisions, _currentRevision);

    if ((result == null) || isChanged) {
      return _THFileRenameOutcome(
        !_renameFileBack(oldPath, newPath)
            ? THFileRenameStatus.notRenamedBack
            : isChanged
            ? THFileRenameStatus.projectChanged
            : THFileRenameStatus.notParsed,
      );
    }

    return _THFileRenameOutcome(
      THFileRenameStatus.renamed,
      result: result,
      overrides: overrides,
    );
  }

  /// The open file follows its new name and the lines that read it change,
  /// in one action.
  @action
  void _applyFileRename({
    required String path,
    required THFileRenamePlan plan,
    required _THFileRenameOutcome outcome,
  }) {
    final int undoGroupID = nextUndoGroupID();

    applyFileMove(
      oldPath: path,
      newPath: plan.newPath,
      result: outcome.result!,
      overrides: outcome.overrides,
    );

    _setTextsByCommand(<String, String>{
      for (final MapEntry<String, String> file in plan.newContents.entries)
        ((file.key == path) ? plan.newPath : file.key): file.value,
    }, undoGroupID: undoGroupID);

    registerUndoGroup(
      undoGroupID,
      MPProjectUndoGroupType.renameFile,
      <String>[
        for (final String filePath in plan.newContents.keys)
          (filePath == path) ? plan.newPath : filePath,
      ],
      fileRename: (oldPath: path, newPath: plan.newPath),
    );
  }

  /// Gives each project file its new text in [contents], by canonical path,
  /// as an unsaved edit of a command, through its tab when it has one. Each
  /// gets the revision of [_overrideOfNewText], so a text the project was
  /// parsed with isn't parsed again.
  void _setTextsByCommand(
    Map<String, String> contents, {
    required int undoGroupID,
  }) {
    for (final MapEntry<String, String> file in contents.entries) {
      final THTextEditorController? editor = _textTabOf(file.key);

      if (editor != null) {
        editor.setContent(
          file.value,
          undoMode: MPTextUndoMode.command,
          undoGroupID: undoGroupID,
        );
      } else {
        registerTextContentChange(
          canonicalPath: file.key,
          content: file.value,
          expectedProjectEpoch: _projectEpoch,
          expectedRootPath: rootConfigPath,
          undoMode: MPTextUndoMode.command,
          undoGroupID: undoGroupID,
        );
      }
    }
  }

  /// Gives the file renamed to [newPath] its name [oldPath] back, unless
  /// another file took it meanwhile, and returns whether it could.
  bool _renameFileBack(String oldPath, String newPath) {
    try {
      if (_isTakenOnDisk(newPath, oldPath)) {
        return false;
      }

      fileSystem.renameFileSync(source: newPath, destination: oldPath);

      return true;
    } on FileSystemException catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] renaming $newPath back to $oldPath failed',
        error: error,
        stackTrace: stackTrace,
      );

      return false;
    }
  }

  /// How many project files changed their path while open
  /// ([applyFileMove]).
  @readonly
  int _fileMoveCount = 0;

  /// The texts to parse the project with once the file [oldPath] is
  /// [newPath]: those with unsaved changes, and [newContents], the new ones
  /// of the files that read it, with the revision they will have once
  /// registered as edits. The paths are canonical ones.
  Map<String, THProjectContentOverride> fileMoveOverrides({
    required String oldPath,
    required String newPath,
    Map<String, String> newContents = const <String, String>{},
  }) {
    final Map<String, THProjectContentOverride> overrides =
        Map<String, THProjectContentOverride>.of(_buildOverrideMap());

    for (final MapEntry<String, String> entry in newContents.entries) {
      overrides[entry.key] = _overrideOfNewText(entry.key, entry.value);
    }

    THFileMoveAux.moveKey(overrides, oldPath, newPath);

    return Map<String, THProjectContentOverride>.unmodifiable(overrides);
  }

  /// The override of [content], the new text of the file at [path], with the
  /// revision it gets once registered as an edit.
  THProjectContentOverride _overrideOfNewText(String path, String content) =>
      THProjectContentOverride(
        content: content,
        revision: (_allocationCounter[path] ?? 0) + 1,
      );

  /// The project file [oldPath] is now [newPath], in the same folder, on
  /// disk too: everything kept by its path goes to the new one, with its
  /// unsaved changes, undo history and tab, and the project's tree becomes
  /// [result], parsed with [overrides] ([fileMoveOverrides]). The paths are
  /// canonical ones. See `docs/plans/2026-12-27-rename-project-file.md`,
  /// step 3.
  ///
  /// The caller checks that nothing changed since [overrides] was made.
  @action
  void applyFileMove({
    required String oldPath,
    required String newPath,
    required THProjectLoadResult result,
    required Map<String, THProjectContentOverride> overrides,
  }) {
    final String oldRootPath = rootConfigPath;
    final String? selectedNodeId = activeSelectedNodeId;

    if (oldPath == rootConfigPath) {
      rootConfigPath = newPath;
    }

    _moveFileRecords(oldPath, newPath);
    mpLocator.thProjectUnincludedFilesController.moveFile(oldPath, newPath);
    mpLocator.thProjectTreeUIController.moveFileRows(oldPath, newPath);
    _applyDirtyPreservingReparseResult(result, overridesUsed: overrides);

    mpLocator.mpGeneralController
      ..moveFileInControllers(
        oldPath: oldPath,
        newPath: newPath,
        oldRootPath: oldRootPath,
        newRootPath: rootConfigPath,
      )
      ..renameFileController(oldFilename: oldPath, newFilename: newPath);

    /// Moving the tab selects the file's row: the row selected, such as a
    /// survey of the file, stays.
    if (selectedNodeId != null) {
      selectNode(THFileMoveAux.movedRowId(selectedNodeId, oldPath, newPath));
    }

    mpLocator.mpRecentProjectsController.moveFile(oldPath, newPath);
    mpLocator.mpProjectTreeViewController.moveChoice(oldPath, newPath);
    mpLocator.thProjectSearchController.moveFile(oldPath, newPath);
    _fileMoveCount++;
  }

  /// Moves what this controller keeps by the path [oldPath] to [newPath].
  void _moveFileRecords(String oldPath, String newPath) {
    /// The project was just parsed with the file's current text.
    _reparseTimers.remove(oldPath)?.cancel();

    THFileMoveAux.moveKey(fileContentsCache, oldPath, newPath);
    THFileMoveAux.moveKey(_savedContent, oldPath, newPath);
    THFileMoveAux.moveKey(_pendingContent, oldPath, newPath);
    THFileMoveAux.moveKey(_allocationCounter, oldPath, newPath);
    THFileMoveAux.moveKey(_currentRevision, oldPath, newPath);
    THFileMoveAux.moveKey(_parsedRevision, oldPath, newPath);
    THFileMoveAux.moveKey(_textUndoHistories, oldPath, newPath);
    THFileMoveAux.movePath(dirtyFilePaths, oldPath, newPath);
    _undoGroups.moveFile(oldPath, newPath);

    compilerErrors = ObservableList<THProjectParseError>.of(
      compilerErrors.map(
        (THProjectParseError error) =>
            (error.filePath == oldPath) ? error.withFilePath(newPath) : error,
      ),
    );
  }

  bool _hasSaveAsDestinationCollision(String canonicalPath) {
    if (_nodesByCanonicalPath.containsKey(canonicalPath)) {
      return true;
    }

    if (mpLocator.mpGeneralController.getTextEditorControllerIfExists(
          canonicalPath,
        ) !=
        null) {
      return true;
    }

    if (mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(
          canonicalPath,
        ) !=
        null) {
      return true;
    }

    return false;
  }

  /// Builds the destination bytes/content for the moved file and the
  /// rewritten content of every other file with lines that need it, so all
  /// the lines keep reading the same files ([THDirectiveMove]). A moved
  /// configuration file, the root above all, can change where the lines of
  /// any file look for theirs; a moved data file, only those that read it.
  /// The files either one reads can also get a name with a folder, which their
  /// absolute `input` paths depend on, and so can those they read in turn.
  /// Operates on freshly
  /// shallow-parsed copies of each file's *effective* (pending-if-dirty)
  /// content, never on the live tree's nodes, so nothing is mutated before
  /// the caller has decided to commit.
  Future<_THSaveAsRewritePlan> _buildSaveAsRewritePlan({
    required THProjectFileNode node,
    required String oldPath,
    required String newPath,
  }) async {
    // Read before any wait, as it must be the text of the requested revision.
    final String ownText = fileContentsCache[oldPath] ?? '';

    final THIncludePathResolver resolver = includePathResolver();
    final String newRootPath = (oldPath == rootConfigPath)
        ? newPath
        : rootConfigPath;
    final THDirectiveMove move = THDirectiveMove(
      oldPath: oldPath,
      newPath: newPath,
      newRootPath: newRootPath,
      oldResolver: resolver,
      newResolver: resolver.afterMove(
        oldPath: oldPath,
        newPath: newPath,
        isConfig: node is THConfigFileNode,
        newProjectRootDirectory: p.dirname(newRootPath),
      ),
    );

    final Map<String, String> dependentRewrittenContent = <String, String>{};
    _THRewrittenFile? destination;

    // The lines that read a file say whether its name has a folder, which its
    // own lines depend on: the files that read the copy come first, and a file
    // whose name gains a folder is read again. It gains it once, so no file is
    // read more than twice.
    final Set<String> waitingPaths = <String>{
      ...dependentsOf(oldPath),
      oldPath,
      if (node is THConfigFileNode) ...writableTextFileCanonicalPaths(),
    };

    while (waitingPaths.isNotEmpty) {
      final String path = waitingPaths.first;

      waitingPaths.remove(path);

      final THProjectFileNode? fileNode = (path == oldPath)
          ? node
          : _nodesByCanonicalPath[path];

      if ((fileNode is! THConfigFileNode) && (fileNode is! THDataFileNode)) {
        continue;
      }

      final Set<String> namesWithDirectory =
          move.newResolver.namesWithDirectory;

      final _THRewrittenFile rewrittenFile = await _rewriteFileAfterMove(
        text: (path == oldPath) ? ownText : (fileContentsCache[path] ?? ''),
        canonicalPath: path,
        isConfig: fileNode is THConfigFileNode,
        move: move,
      );

      if (path == oldPath) {
        destination = rewrittenFile;
      } else if (rewrittenFile.rewrittenCount == 0) {
        dependentRewrittenContent.remove(path);
      } else {
        dependentRewrittenContent[path] = rewrittenFile.content;
      }

      waitingPaths.addAll(
        move.newResolver.namesWithDirectory
            .difference(namesWithDirectory)
            .map((String name) => (name == newPath) ? oldPath : name),
      );
    }

    if (destination == null) {
      throw StateError(
        'THProjectController: unsupported node type '
        '${node.runtimeType} for Save As rewrite.',
      );
    }

    return _THSaveAsRewritePlan(
      destinationBytes: destination.toBytes(),
      destinationContent: destination.content,
      dependentRewrittenContent: dependentRewrittenContent,
    );
  }

  /// Parses [text], of the file at [canonicalPath], a configuration file when
  /// [isConfig] and a `.th` file otherwise, and writes it again with the paths
  /// that [move] changes.
  Future<_THRewrittenFile> _rewriteFileAfterMove({
    required String text,
    required String canonicalPath,
    required bool isConfig,
    required THDirectiveMove move,
  }) async {
    final THProjectFileNode parsedNode = await _operations.parseFileContent(
      canonicalPath: canonicalPath,
      content: text,
      shape: isConfig ? THProjectShape.config : THProjectShape.data,
      sourceFilePath: canonicalPath,
      lineNumber: 0,
    );

    switch (parsedNode) {
      case THConfigFileNode(:final THConfigFile configFile):
        final int rewrittenCount =
            THDirectiveRewriteAux.rewriteConfigDirectives(
              configFile: configFile,
              canonicalPath: canonicalPath,
              move: move,
            );

        return (
          content: THConfigFileWriter().serialize(configFile),
          rewrittenCount: rewrittenCount,
          toBytes: () => THConfigFileWriter().serializeToBytes(configFile),
        );
      case THDataFileNode(:final THDataFile dataFile):
        final int rewrittenCount = THDirectiveRewriteAux.rewriteDataDirectives(
          dataFile: dataFile,
          canonicalPath: canonicalPath,
          move: move,
        );

        return (
          content: THFileWriter().serialize(dataFile),
          rewrittenCount: rewrittenCount,
          toBytes: () => THFileWriter().serializeToBytes(dataFile),
        );
      default:
        throw StateError(
          'THProjectController: unsupported node type '
          '${parsedNode.runtimeType} for Save As rewrite.',
        );
    }
  }

  // ---------------------------------------------------------------------------
  // New files (docs/plans/2026-12-11-new-files-in-project.md)
  // ---------------------------------------------------------------------------

  /// Writes a new file at [newFilePath] with [newFileContent] and adds the
  /// line that includes it next to or inside [node], as [anchor] says.
  ///
  /// The new file is written at once, never over an existing one. The line
  /// is an unsaved edit of the including file, made on its current content:
  /// through its open text tab when there is one, so the tab stays in step.
  /// The project is then reparsed, keeping every unsaved edit.
  Future<THProjectAddFileResult> addFileToProject({
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required String newFilePath,
    required String newFileContent,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final String newPath = THProjectPathResolver.canonicalize(
      p.absolute(newFilePath),
    );
    final THProjectIncludePlan? plan = THProjectNewFileAux.plan(
      controller: this as THProjectController,
      node: node,
      anchor: anchor,
      newFilePath: newPath,
    );

    if (plan == null) {
      return const THProjectAddFileResult(THProjectAddFileStatus.failed);
    }

    try {
      await MPNewProjectFileAux.writeNewFile(newPath, newFileContent);
    } on MPNewProjectException catch (error) {
      return THProjectAddFileResult(
        THProjectAddFileStatus.failed,
        message: '$error',
      );
    }

    final THProjectAddFileResult result = await _addIncludeLine(
      plan,
      epoch: epoch,
      rootPath: rootPath,
      filePath: newPath,
    );

    if (result.status == THProjectAddFileStatus.projectChanged) {
      _removeUnchangedNewFile(newPath, newFileContent);
    }

    return result;
  }

  /// Includes the existing file at [filePath] next to or inside [node], as
  /// [anchor] says: the line is added as [addFileToProject] adds it, and the
  /// file itself is not changed. See
  /// `docs/plans/2026-12-13-unincluded-project-files.md`, decisions 8 and 9.
  Future<THProjectAddFileResult> includeExistingFile({
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required String filePath,
  }) async {
    final THProjectIncludeFilesResult result = await includeExistingFiles(
      node: node,
      anchor: anchor,
      filePaths: <String>[filePath],
    );
    final String? path = <String>[
      ...result.includedPaths,
      ...result.alreadyIncludedPaths,
      ...result.missingPaths,
    ].firstOrNull;

    return THProjectAddFileResult(result.status, newFilePath: path);
  }

  /// Includes the existing files at [filePaths] next to or inside [node], as
  /// [anchor] says, with one line each, in that order, added in one edit of
  /// the including file and one reparse. Files that no longer exist or that
  /// the including file already reads are left out. See
  /// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
  Future<THProjectIncludeFilesResult> includeExistingFiles({
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required List<String> filePaths,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final List<String> missing = <String>[];
    final List<String> existing = <String>[];

    for (final String filePath in filePaths) {
      final String path = THProjectPathResolver.canonicalize(
        p.absolute(filePath),
      );

      if (existing.contains(path) || missing.contains(path)) {
        continue;
      }

      if (fileSystem.fileExistsSync(path)) {
        existing.add(path);
      } else {
        missing.add(path);
      }
    }

    if (existing.isEmpty) {
      return THProjectIncludeFilesResult(
        missing.isEmpty
            ? THProjectAddFileStatus.failed
            : THProjectAddFileStatus.fileMissing,
        missingPaths: missing,
      );
    }

    final THProjectIncludePlan? probe = THProjectNewFileAux.planSeveral(
      controller: this as THProjectController,
      node: node,
      anchor: anchor,
      newFilePaths: existing,
    );

    if (probe == null) {
      return THProjectIncludeFilesResult(
        THProjectAddFileStatus.failed,
        missingPaths: missing,
      );
    }

    final List<String> alreadyIncluded = existing
        .where(probe.includedCanonicalPaths.contains)
        .toList();
    final List<String> toInclude = existing
        .where((String path) => !alreadyIncluded.contains(path))
        .toList();

    if (toInclude.isEmpty) {
      return THProjectIncludeFilesResult(
        THProjectAddFileStatus.alreadyIncluded,
        alreadyIncludedPaths: alreadyIncluded,
        missingPaths: missing,
      );
    }

    final THProjectIncludePlan plan = (toInclude.length == existing.length)
        ? probe
        : THProjectNewFileAux.planSeveral(
            controller: this as THProjectController,
            node: node,
            anchor: anchor,
            newFilePaths: toInclude,
          )!;
    final THProjectAddFileResult added = await _addIncludeLine(
      plan,
      epoch: epoch,
      rootPath: rootPath,
      filePath: toInclude.first,
    );

    return THProjectIncludeFilesResult(
      added.status,
      includedPaths: (added.status == THProjectAddFileStatus.added)
          ? toInclude
          : const <String>[],
      alreadyIncludedPaths: alreadyIncluded,
      missingPaths: missing,
    );
  }

  /// Adds [plan]'s line to its including file, through its open text tab
  /// when there is one, and reparses the project keeping every unsaved
  /// edit.
  Future<THProjectAddFileResult> _addIncludeLine(
    THProjectIncludePlan plan, {
    required int epoch,
    required String rootPath,
    required String filePath,
  }) async {
    if (!await _applyIncludingFileEdit(
      plan.includingFilePath,
      plan.newContent,
      epoch: epoch,
      rootPath: rootPath,
    )) {
      return const THProjectAddFileResult(
        THProjectAddFileStatus.projectChanged,
      );
    }

    return THProjectAddFileResult(
      THProjectAddFileStatus.added,
      newFilePath: filePath,
    );
  }

  /// Replaces the content of the project file [includingPath] with
  /// [newContent] as an unsaved edit, through its open text tab when there
  /// is one (so Undo there reverts it), then reparses the project keeping
  /// every unsaved edit. False when the project changed meanwhile.
  ///
  /// The edit is one undo step of the file, in the command run
  /// [undoGroupID], a new one when not given (decision 7 of
  /// `docs/plans/2026-12-16-text-file-undo-history.md`).
  Future<bool> _applyIncludingFileEdit(
    String includingPath,
    String newContent, {
    required int epoch,
    required String rootPath,
    int? undoGroupID,
  }) async {
    final int groupID = undoGroupID ?? nextUndoGroupID();

    if (!_isCurrent(epoch, rootPath)) {
      return false;
    }

    final THTextEditorController? editor = mpLocator.mpGeneralController
        .getTextEditorControllerIfExists(includingPath);

    if ((editor != null) && editor.matchesCurrentProject()) {
      if (!editor.setContent(
        newContent,
        undoMode: MPTextUndoMode.command,
        undoGroupID: groupID,
      )) {
        return false;
      }

      await editor.flushPendingReparse();
    } else {
      final int revision = registerTextContentChange(
        canonicalPath: includingPath,
        content: newContent,
        expectedProjectEpoch: epoch,
        expectedRootPath: rootPath,
        undoMode: MPTextUndoMode.command,
        undoGroupID: groupID,
      );

      if (revision == -1) {
        return false;
      }

      await flushPendingReparse(
        canonicalPath: includingPath,
        expectedRevision: revision,
        expectedProjectEpoch: epoch,
        expectedRootPath: rootPath,
      );
    }

    return true;
  }

  /// Applies [newContents], the new content of each file by its path, in
  /// their order, as [_applyIncludingFileEdit] does, all in the command run
  /// [undoGroupID].
  /// False when the project changed meanwhile: the files already changed keep
  /// their changes.
  Future<bool> _applyFileEdits(
    Map<String, String> newContents, {
    required int epoch,
    required String rootPath,
    required int undoGroupID,
  }) async {
    for (final MapEntry<String, String> file in newContents.entries) {
      if (!await _applyIncludingFileEdit(
        file.key,
        file.value,
        epoch: epoch,
        rootPath: rootPath,
        undoGroupID: undoGroupID,
      )) {
        return false;
      }
    }

    return true;
  }

  /// The current text of the file at [path], pending edits included; null
  /// when it isn't a text file of the project.
  String? _projectTextOf(String path) {
    final THTextProjectContentSnapshot snapshot = textContentSnapshot(path);

    return snapshot.isProjectTracked ? snapshot.content : null;
  }

  // ---------------------------------------------------------------------------
  // Equate stations (docs/plans/2026-12-13-project-commands-equate-and-cs.md)
  // ---------------------------------------------------------------------------

  /// The `equate` line of [stations] at [place], on the current content of
  /// [place]'s file, pending edits included. Null when the file isn't a
  /// project text file or the place can't hold the line.
  THProjectCommandPlan? planEquate({
    required List<THEquateStation> stations,
    required THProjectCommandPlace place,
  }) {
    final String? content = _projectTextOf(place.filePath);

    if (content == null) {
      return null;
    }

    return THEquateAux.plan(stations: stations, place: place, content: content);
  }

  /// Adds the `equate` line of [stations] at [place] as an unsaved edit of
  /// its file, through its open text tab when there is one (so Undo there
  /// removes it), and reparses the project keeping every unsaved edit.
  Future<THProjectCommandStatus> addEquate({
    required List<THEquateStation> stations,
    required THProjectCommandPlace place,
  }) => _addPlannedLine(planEquate(stations: stations, place: place));

  // ---------------------------------------------------------------------------
  // Join (docs/plans/2026-12-22-join-command.md)
  // ---------------------------------------------------------------------------

  /// The project's scraps, points and lines a `join` can name. Loads the
  /// `.th2` files not loaded yet; those that can't be read are listed in the
  /// index. Null when the project changed meanwhile.
  ///
  /// The points and lines [newIDMPIDs] of [newIDNode]'s file that have no id
  /// are listed too, with the one [addJoin] gives them.
  Future<THJoinIndex?> joinIndex({
    TH2FileNode? newIDNode,
    Iterable<int> newIDMPIDs = const <int>[],
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final Map<TH2FileNode, TH2File> th2Files =
        Map<TH2FileNode, TH2File>.identity();
    final List<TH2FileNode> nodes = _nodesByCanonicalPath.values
        .whereType<TH2FileNode>()
        .toList();

    for (final TH2FileNode node in nodes) {
      final TH2FileEditController? controller = await _loadedTH2File(node);

      if (!_isCurrent(epoch, rootPath)) {
        return null;
      }

      if (controller != null) {
        th2Files[node] = controller.th2File;
      }
    }

    final TH2File? newIDFile = th2Files[newIDNode];
    final Map<THElement, String> newTHIDs = <THElement, String>{
      if (newIDFile != null)
        for (final MPPlannedTHID planned in MPCreateTHIDsAux.plan(
          th2File: newIDFile,

          /// A scrap would stand for everything in it.
          mpIDs: newIDMPIDs.where(
            (int mpID) => newIDFile.tryElementByMPID(mpID) is! THScrap,
          ),
        ))
          planned.element: planned.thID,
    };

    return THJoinIndexAux.build(
      root: projectRootNode,
      th2FileOf: (TH2FileNode node) => th2Files[node],
      newTHIDs: newTHIDs,
    );
  }

  /// The `join` line of [entries] at [place], on the current content of
  /// [place]'s file, pending edits included. Null when the file isn't a
  /// project text file, the place can't hold the line or the items can't be
  /// joined.
  THProjectCommandPlan? planJoin({
    required List<THJoinEntry> entries,
    required THProjectCommandPlace place,
    bool isSmooth = true,
    int? count,
  }) {
    final String? content = _projectTextOf(place.filePath);

    if (content == null) {
      return null;
    }

    return THJoinAux.plan(
      entries: entries,
      place: place,
      content: content,
      isSmooth: isSmooth,
      count: count,
    );
  }

  /// Adds the `join` line of [entries] at [place], as [addEquate] adds an
  /// `equate` line, and then gives their new ids to the points and lines
  /// that had none, as one undo step of each `.th2` file. Changes nothing
  /// when one of those ids can't be given anymore.
  Future<THProjectCommandStatus> addJoin({
    required List<THJoinEntry> entries,
    required THProjectCommandPlace place,
    bool isSmooth = true,
    int? count,
  }) async {
    final Map<TH2FileEditController, List<MPPlannedTHID>>? newTHIDs =
        _newTHIDsOf(entries);

    if (newTHIDs == null) {
      return THProjectCommandStatus.projectChanged;
    }

    final THProjectCommandPlan? plan = planJoin(
      entries: entries,
      place: place,
      isSmooth: isSmooth,
      count: count,
    );
    final int undoGroupID = nextUndoGroupID();
    final THProjectCommandStatus status = await _addPlannedLine(
      plan,
      undoGroupID: undoGroupID,
    );

    if (status == THProjectCommandStatus.added) {
      newTHIDs.forEach(
        (TH2FileEditController controller, List<MPPlannedTHID> planned) =>
            controller.elementEditController.prepareCreatePlannedTHIDs(
              planned,
              undoGroupID: undoGroupID,
            ),
      );
      registerUndoGroup(undoGroupID, MPProjectUndoGroupType.join, <String>[
        plan!.filePath,
        for (final TH2FileEditController controller in newTHIDs.keys)
          controller.th2File.filename,
      ]);
    }

    return status;
  }

  /// The ids [entries] need created, by file; null when an element is gone,
  /// got another id or its file can't be edited on the canvas now, or when
  /// the id was taken meanwhile.
  Map<TH2FileEditController, List<MPPlannedTHID>>? _newTHIDsOf(
    List<THJoinEntry> entries,
  ) {
    final Map<TH2FileEditController, List<MPPlannedTHID>> newTHIDs =
        <TH2FileEditController, List<MPPlannedTHID>>{};

    for (final THJoinEntry entry in entries) {
      final THJoinObject? object = entry.object;
      final THProjectNode? node = object?.node;
      final int? mpID = object?.mpID;

      if ((object == null) || !object.isNewID) {
        continue;
      }

      final TH2FileEditController? controller = (node is TH2FileNode)
          ? mpLocator.mpGeneralController.getTH2FileEditControllerIfExists(
              node.absolutePath,
            )
          : null;

      if ((controller == null) ||
          (mpID == null) ||
          !controller.elementEditController.canCreateTHIDs(
            mpIDs: <int>[mpID],
          ) ||
          controller.th2File.isTHIDTaken(object.name)) {
        return null;
      }

      newTHIDs.putIfAbsent(controller, () => <MPPlannedTHID>[]).add((
        element: controller.th2File.elementByMPID(mpID),
        thID: object.name,
      ));
    }

    return newTHIDs;
  }

  /// The `join` lines of the project's `.th` files; with [survey], only
  /// those written in it. [survey] may be a node of the project tree as it
  /// was before an edit: it is found again by its file and full name.
  List<THWrittenJoin> writtenJoins({THSurveyNode? survey}) =>
      THWrittenJoinAux.list(_currentJoinsNode(survey));

  /// The `join` lines of the project's `.th2` files, which it loads; with
  /// [survey], only those of the files in it. Lists the files that couldn't
  /// be read in `unreadablePaths`.
  Future<({List<THWrittenJoin> joins, List<String> unreadablePaths})>
  writtenTH2Joins({THSurveyNode? survey}) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final List<THWrittenJoin> joins = <THWrittenJoin>[];
    final List<String> unreadablePaths = <String>[];

    for (final TH2FileNode node in THWrittenJoinAux.th2NodesOf(
      _currentJoinsNode(survey),
    )) {
      final TH2FileEditController? controller = await _loadedTH2File(node);

      if (!_isCurrent(epoch, rootPath)) {
        break;
      }

      if (controller == null) {
        unreadablePaths.add(node.absolutePath);
      } else {
        late final TH2TextLineMap? lineMap = controller.savedLineMap();

        joins.addAll(
          THWrittenJoinAux.listTH2(
            node: node,
            th2File: controller.th2File,
            lineOf: (int mpID) {
              final int? line = lineMap?.firstOwnLineOf(mpID);

              return (line == null) ? 0 : line + 1;
            },
          ),
        );
      }
    }

    return (joins: joins, unreadablePaths: unreadablePaths);
  }

  /// The current node of [survey], or the project's root without one.
  THProjectNode? _currentJoinsNode(THSurveyNode? survey) {
    if (survey == null) {
      return projectRootNode;
    }

    return _projectNodes().whereType<THSurveyNode>().firstWhereOrNull(
      (THSurveyNode node) =>
          (node.sourceFilePath == survey.sourceFilePath) &&
          (node.fullNamespace == survey.fullNamespace) &&
          (node.survey.surveyId == survey.survey.surveyId),
    );
  }

  /// [written]'s line changed to join [entries], on the current content of
  /// the files, pending edits included: see [THWrittenJoinAux.planEdit].
  THJoinEditPlan? planJoinEdit({
    required THWrittenJoin written,
    required List<THJoinEntry> entries,
    required bool isSmooth,
    required int? count,
  }) => THWrittenJoinAux.planEdit(
    written: written,
    entries: entries,
    root: projectRootNode,
    contentOf: _projectTextOf,
    isSmooth: isSmooth,
    count: count,
  );

  /// Changes [written]'s line, or moves it, as an unsaved edit of its file.
  /// A line that moves to another file is an edit of both, of one command
  /// run, the file that gets it first, so the line is never lost.
  Future<THProjectCommandStatus> editJoin({
    required THWrittenJoin written,
    required List<THJoinEntry> entries,
    required bool isSmooth,
    required int? count,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final THJoinEditPlan? plan = planJoinEdit(
      written: written,
      entries: entries,
      isSmooth: isSmooth,
      count: count,
    );

    if (plan == null) {
      return THProjectCommandStatus.failed;
    }

    final ({String filePath, String newContent})? leftFile = plan.leftFile;
    final Map<String, String> newContents = <String, String>{
      plan.filePath: plan.newContent,
      if (leftFile != null) leftFile.filePath: leftFile.newContent,
    };
    final int undoGroupID = nextUndoGroupID();
    final bool isApplied = await _applyFileEdits(
      newContents,
      epoch: epoch,
      rootPath: rootPath,
      undoGroupID: undoGroupID,
    );

    if (isApplied) {
      registerUndoGroup(
        undoGroupID,
        MPProjectUndoGroupType.editJoin,
        newContents.keys,
      );
    }

    return isApplied
        ? THProjectCommandStatus.added
        : THProjectCommandStatus.projectChanged;
  }

  /// Removes [written]'s line, as an unsaved edit of its file. False,
  /// changing nothing, when the file no longer has it as it was read.
  Future<bool> removeJoin(THWrittenJoin written) async {
    final String? content = _projectTextOf(written.filePath);
    final String? newContent = (content == null)
        ? null
        : THWrittenJoinAux.contentWithout(written, content);

    return (newContent != null) &&
        await _applyIncludingFileEdit(
          written.filePath,
          newContent,
          epoch: _projectEpoch,
          rootPath: rootConfigPath,
        );
  }

  /// Writes [plan] as an unsaved edit of its file, right after it was made.
  Future<THProjectCommandStatus> _addPlannedLine(
    THProjectCommandPlan? plan, {
    int? undoGroupID,
  }) async {
    if (plan == null) {
      return THProjectCommandStatus.failed;
    }

    final bool isApplied = await _applyIncludingFileEdit(
      plan.filePath,
      plan.newContent,
      epoch: _projectEpoch,
      rootPath: rootConfigPath,
      undoGroupID: undoGroupID,
    );

    return isApplied
        ? THProjectCommandStatus.added
        : THProjectCommandStatus.projectChanged;
  }

  // ---------------------------------------------------------------------------
  // Fix station (docs/plans/2026-12-16-fix-station-dialog.md)
  // ---------------------------------------------------------------------------

  /// The `cs` and `fix` lines fixing [station] at [x], [y] and [z] in
  /// [system], on the current content of its file, pending edits included:
  /// added, or its `fix` line edited when it has one. Null when the file
  /// isn't a project text file or no longer has the lines the index read.
  THFixPlan? planFix({
    required THStationIndexEntry station,
    required String x,
    required String y,
    required String z,
    required String system,
  }) {
    final THTextProjectContentSnapshot snapshot = textContentSnapshot(
      station.filePath,
    );

    if (!snapshot.isProjectTracked) {
      return null;
    }

    return THFixAux.plan(
      centreline: station.centreline.centreline,
      station: station.name,
      x: x,
      y: y,
      z: z,
      system: system,
      content: snapshot.content,
      filePath: snapshot.canonicalPath,
    );
  }

  /// What [station]'s centreline says about fixing it, on the current
  /// content of its file; null when the file isn't a project text file.
  THFixStationInfo? fixInfo(THStationIndexEntry station) {
    final String? content = _projectTextOf(station.filePath);

    if (content == null) {
      return null;
    }

    return THFixAux.info(
      centreline: station.centreline.centreline,
      station: station.name,
      content: content,
    );
  }

  /// Writes the lines of [planFix] as an unsaved edit of the station's file,
  /// through its open text tab when there is one (so Undo there reverts
  /// it), and reparses the project keeping every unsaved edit.
  Future<THFixStatus> setFix({
    required THStationIndexEntry station,
    required String x,
    required String y,
    required String z,
    required String system,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final THFixPlan? plan = planFix(
      station: station,
      x: x,
      y: y,
      z: z,
      system: system,
    );

    if (plan == null) {
      return THFixStatus.failed;
    }

    final bool isApplied = await _applyIncludingFileEdit(
      plan.filePath,
      plan.newContent,
      epoch: epoch,
      rootPath: rootPath,
    );

    if (!isApplied) {
      return THFixStatus.projectChanged;
    }

    return plan.isUpdate ? THFixStatus.updated : THFixStatus.added;
  }

  // ---------------------------------------------------------------------------
  // Rename station (docs/plans/2026-12-16-rename-station.md)
  // ---------------------------------------------------------------------------

  /// The `.th2` files of the project with their edit controllers, loading
  /// those not loaded yet, as opening a tab does. A file that can't be read
  /// gives its path in `failedPath`.
  Future<
    ({List<(TH2FileNode, TH2FileEditController)> files, String? failedPath})
  >
  _loadedTH2Files() async {
    final List<(TH2FileNode, TH2FileEditController)> files =
        <(TH2FileNode, TH2FileEditController)>[];

    for (final THProjectFileNode node in _nodesByCanonicalPath.values) {
      if (node is! TH2FileNode) {
        continue;
      }

      final TH2FileEditController? controller = await _loadedTH2File(node);

      if (controller == null) {
        return (files: files, failedPath: node.absolutePath);
      }

      files.add((node, controller));
    }

    return (files: files, failedPath: null);
  }

  /// The edit controller of [node]'s file, loading it if it isn't loaded
  /// yet, as opening a tab does; null when it can't be read.
  Future<TH2FileEditController?> _loadedTH2File(TH2FileNode node) async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(filename: node.absolutePath);

    try {
      final TH2FileEditControllerCreateResult result = await controller.load();

      return result.isSuccessful ? controller : null;
    } on Object {
      /// Logged and kept as the controller's load error by the load itself.
      return null;
    }
  }

  /// The project's `.th2` file node at [path], or null.
  TH2FileNode? th2FileNodeAt(String path) {
    final THProjectFileNode? node =
        _nodesByCanonicalPath[THProjectPathResolver.canonicalize(path)];

    return (node is TH2FileNode) ? node : null;
  }

  /// The station of the project the station point [point] of the `.th2`
  /// file at [th2Path] names, or null.
  THStationIndexEntry? stationOfTH2Point({
    required String th2Path,
    required THPoint point,
    required TH2File th2File,
  }) {
    final TH2FileNode? node = th2FileNodeAt(th2Path);

    if (node == null) {
      return null;
    }

    final String? fullName = THStationReferencesAux.fullNameOfPoint(
      point: point,
      th2File: th2File,
      namespace: THStationIndexAux.namespaceOf(node),
    );

    return (fullName == null) ? null : stationIndex.stationByFullName(fullName);
  }

  /// Every place of the project that names [station], in `.th` and `.th2`
  /// files. Loads the `.th2` files not loaded yet; null when one of them
  /// can't be read.
  Future<THNameReferences?> stationReferences(
    THStationIndexEntry station,
  ) async {
    final _THFoundReferences found = await _findStationReferences(station);

    return (found.files.failedPath == null) ? found.references : null;
  }

  Future<_THFoundReferences> _findStationReferences(
    THStationIndexEntry station,
  ) {
    final THStationReferencesAux aux = THStationReferencesAux(
      fullName: station.fullName,
      surveysWithoutNamespace: _surveysWithoutNamespace(),
    );

    return _findReferences(
      target: <Object>[
        'station',
        station.fullName,
        aux.surveysWithoutNamespace,
      ],
      find: THStationReferencesAux.finderOf(aux),
      findInTH2: aux.findInAllTH2,
    );
  }

  /// What renaming [station] to [newName] changes, on the current content
  /// of the project's files.
  Future<THStationRenamePlan> planStationRename({
    required THStationIndexEntry station,
    required String newName,
  }) async {
    final _THFoundReferences found = await _findStationReferences(station);
    final _THReferenceFiles files = found.files;

    if (files.failedPath != null) {
      return THStationRenamePlan.failed(
        THStationRenameProblem.th2NotLoaded,
        problemFilePath: files.failedPath,
      );
    }

    return THStationRenameAux.plan(
      fullName: station.fullName,
      newName: newName,
      references: found.references,
      contents: files.contents,
      existingFullNames: <String>{
        for (final THStationIndexEntry entry in stationIndex.stations)
          entry.fullName,
      },
    );
  }

  /// Renames [station] to [newName] in every file of the project: each
  /// `.th` file as one unsaved edit, through its open text tab when there is
  /// one, and each `.th2` file as one undoable command. A `.th2` file in text
  /// mode leaves it first, applying its text, and goes back to it after
  /// (the user's choice); text with problems stops the rename before any
  /// change.
  Future<THStationRenameResult> renameStation({
    required THStationIndexEntry station,
    required String newName,
  }) async {
    THStationRenameProblem? problem;

    final ({THNameRenameStatus status, String? filePath}) result =
        await _applyNameRename(
          descriptionType: MPCommandDescriptionType.renameStation,
          undoGroupType: MPProjectUndoGroupType.renameStation,
          planOf: () async {
            final THStationRenamePlan plan = await planStationRename(
              station: station,
              newName: newName,
            );

            problem = plan.problem;

            return plan.canRename
                ? (newContents: plan.newContents, th2Edits: plan.th2Edits)
                : null;
          },
        );

    return THStationRenameResult(
      result.status,
      filePath: result.filePath,
      problem: problem,
    );
  }

  /// Takes the `.th2` [files] in text mode out of it, applying their text,
  /// as the _Back to the drawing_ button does. On text with problems, puts
  /// the files already taken out back in text mode and gives that file's
  /// path in `failedPath`.
  Future<({List<TH2FileEditController> left, String? failedPath})>
  _leaveTH2TextMode(List<(TH2FileNode, TH2FileEditController)> files) async {
    final List<TH2FileEditController> left = <TH2FileEditController>[];

    for (final (TH2FileNode node, TH2FileEditController controller) in files) {
      if (controller.editMode != TH2EditMode.text) {
        continue;
      }

      await controller.leaveTextMode();

      if (controller.editMode == TH2EditMode.text) {
        await _reenterTextMode(left);

        return (left: <TH2FileEditController>[], failedPath: node.absolutePath);
      }

      left.add(controller);
    }

    return (left: left, failedPath: null);
  }

  Future<void> _reenterTextMode(List<TH2FileEditController> controllers) async {
    for (final TH2FileEditController controller in controllers) {
      await controller.enterTextMode();
    }
  }

  /// Executes [edits] as one command per `.th2` file, described as
  /// [descriptionType]: the options of each element changed together,
  /// `-stations` lists with every renamed entry.
  void _applyTH2Renames(
    List<TH2NameRenameEdit> edits,
    List<(TH2FileNode, TH2FileEditController)> files,
    MPCommandDescriptionType descriptionType, {
    required int undoGroupID,
  }) {
    final Map<String, TH2FileEditController> controllers =
        <String, TH2FileEditController>{
          for (final (TH2FileNode node, TH2FileEditController controller)
              in files)
            node.absolutePath: controller,
        };
    final Map<String, Map<(int, THCommandOptionType?), List<TH2NameRenameEdit>>>
    byFile =
        <String, Map<(int, THCommandOptionType?), List<TH2NameRenameEdit>>>{};

    for (final TH2NameRenameEdit edit in edits) {
      byFile
          .putIfAbsent(
            edit.reference.filePath,
            () => <(int, THCommandOptionType?), List<TH2NameRenameEdit>>{},
          )
          .putIfAbsent((
            edit.reference.elementMPID,
            edit.reference.optionType,
          ), () => <TH2NameRenameEdit>[])
          .add(edit);
    }

    for (final MapEntry<
          String,
          Map<(int, THCommandOptionType?), List<TH2NameRenameEdit>>
        >
        file
        in byFile.entries) {
      final TH2FileEditController? controller = controllers[file.key];

      if (controller == null) {
        continue;
      }

      final List<MPCommand> commands = <MPCommand>[];

      for (final MapEntry<(int, THCommandOptionType?), List<TH2NameRenameEdit>>
          option
          in file.value.entries) {
        final THElement element = controller.th2File.elementByMPID(
          option.key.$1,
        );
        final THCommandOptionType? optionType = option.key.$2;

        if (optionType == null) {
          if (element is THScrap) {
            commands.add(
              MPEditScrapTHIDCommand(
                scrapMPID: element.mpID,
                newTHID: option.value.single.newWord,
                newEndscrapTHID: _newEndscrapTHID(
                  element,
                  edits: file.value,
                  th2File: controller.th2File,
                ),
                descriptionType: descriptionType,
              ),
            );
          } else if (element is TH2Join) {
            commands.addAll(
              _renamedJoinCommands(
                element,
                option.value,
                controller.th2File,
                descriptionType,
              ),
            );
          }

          continue;
        }

        final THCommandOption? renamed = _renamedOption(
          element,
          optionType,
          option.value,
        );

        if (renamed != null) {
          commands.add(
            MPSetOptionToElementCommand(
              toOption: renamed,
              descriptionType: descriptionType,
            ),
          );
        }
      }

      if (commands.isEmpty) {
        continue;
      }

      controller.execute(
        (commands.length == 1)
            ? commands.single
            : MPMultipleElementsCommand.forCWJM(
                commandsList: commands,
                completionType:
                    commands.any(
                      (MPCommand command) => command is MPRemoveElementCommand,
                    )
                    ? MPMultipleElementsCommandCompletionType
                          .elementsListChanged
                    : MPMultipleElementsCommandCompletionType.optionsEdited,
                descriptionType: descriptionType,
              ),
        undoGroupID: undoGroupID,
      );
    }
  }

  /// The new ID of the `endscrap` of [scrap] in the [edits] of its file;
  /// null when it stays as it is. It is changed together with the scrap.
  String? _newEndscrapTHID(
    THScrap scrap, {
    required Map<(int, THCommandOptionType?), List<TH2NameRenameEdit>> edits,
    required TH2File th2File,
  }) {
    for (final int childMPID in scrap.childrenMPIDs) {
      if (th2File.elementByMPID(childMPID) is THEndscrap) {
        return edits[(childMPID, null)]?.single.newWord;
      }
    }

    return null;
  }

  /// The commands that put the `join` line [join] with the words of [edits]
  /// in its own place.
  List<MPCommand> _renamedJoinCommands(
    TH2Join join,
    List<TH2NameRenameEdit> edits,
    TH2File th2File,
    MPCommandDescriptionType descriptionType,
  ) => <MPCommand>[
    MPRemoveElementCommand(
      elementMPID: join.mpID,
      preCommand: null,
      descriptionType: descriptionType,
    ),
    MPAddElementCommand(
      newElement: join.withWords(<int, String>{
        for (final TH2NameRenameEdit edit in edits)
          edit.reference.index: edit.newWord,
      }),
      elementPositionInParent: join
          .parent(th2File: th2File)
          .getChildPosition(join),
      posCommand: null,
      descriptionType: descriptionType,
    ),
  ];

  /// The option [type] of [element] with the words of [edits] replaced:
  /// the value of `-name`, `-from` and `-scrap`, the entries of `-stations`
  /// by their index, and the prefix (index 0) and suffix (index 1) of
  /// `-station-names`.
  THCommandOption? _renamedOption(
    THElement element,
    THCommandOptionType type,
    List<TH2NameRenameEdit> edits,
  ) {
    if (element is! THHasOptionsMixin) {
      return null;
    }

    final THCommandOption? option = element.getOption(type);

    String? newWordAt(int index) => edits
        .where((TH2NameRenameEdit edit) => edit.reference.index == index)
        .firstOrNull
        ?.newWord;

    return switch (option) {
      THStationNameCommandOption() => option.copyWith(
        name: edits.first.newWord,
        originalLineInTH2File: '',
      ),
      THFromCommandOption() => option.copyWith(
        station: edits.first.newWord,
        originalLineInTH2File: '',
      ),
      THScrapCommandOption() => option.copyWith(
        reference: edits.first.newWord,
        originalLineInTH2File: '',
      ),
      THStationsCommandOption() => option.copyWith(
        stations: <String>[
          for (int index = 0; index < option.stations.length; index++)
            newWordAt(index) ?? option.stations[index],
        ],
        originalLineInTH2File: '',
      ),
      THStationNamesCommandOption() => option.copyWith(
        prefix: newWordAt(0) ?? option.prefix,
        suffix: newWordAt(1) ?? option.suffix,
        originalLineInTH2File: '',
      ),
      _ => null,
    };
  }

  // ---------------------------------------------------------------------------
  // Rename survey (docs/plans/2026-12-21-rename-survey.md)
  // ---------------------------------------------------------------------------

  /// The full path of the survey [node], nearest first (`['main', 'cave']`),
  /// with every survey around it, as Therion's full survey names have them.
  List<String> surveyFullPathOf(THSurveyNode node) => <String>[
    node.survey.surveyId,
    ...THStationIndexAux.surveyPathOf(node),
  ];

  /// Every node of the project tree, each once, in its order.
  List<THProjectNode> _projectNodes() =>
      projectRootNode?.withDescendants() ?? const <THProjectNode>[];

  /// The surveys of the project, each once, by full name.
  List<THSurveyEntry> projectSurveys() {
    final Map<String, THSurveyEntry> surveys = <String, THSurveyEntry>{};
    for (final THProjectNode node in _projectNodes()) {
      if (node is THSurveyNode) {
        final THSurveyEntry entry = THSurveyEntry(
          fullPath: surveyFullPathOf(node),
          filePath: node.sourceFilePath,
          lineNumber: node.lineNumber,
        );

        surveys.putIfAbsent(entry.fullName, () => entry);
      }
    }

    return surveys.values.toList()..sort(
      (THSurveyEntry a, THSurveyEntry b) => a.fullName.compareTo(b.fullName),
    );
  }

  /// The full names of the project's surveys (`main.cave`), as
  /// `THSurveyRenameAux.fullNameOf` writes them.
  Set<String> _surveyFullNames() => <String>{
    for (final THSurveyEntry survey in projectSurveys()) survey.fullName,
  };

  /// The project's `.th` files ([configFiles] false) or thconfig files
  /// ([configFiles] true), each once, with their current content (pending
  /// edits included) and the surveys around them.
  List<THNameReferenceFile> _nameReferenceFiles({required bool configFiles}) {
    final List<THNameReferenceFile> files = <THNameReferenceFile>[];

    for (final MapEntry<String, THProjectFileNode> entry
        in _nodesByCanonicalPath.entries) {
      final bool wanted = configFiles
          ? (entry.value is THConfigFileNode)
          : (entry.value is THDataFileNode);

      if (!wanted) {
        continue;
      }

      final THTextProjectContentSnapshot snapshot = textContentSnapshot(
        entry.key,
      );

      if (!snapshot.isProjectTracked) {
        continue;
      }

      files.add(
        THNameReferenceFile(
          filePath: snapshot.canonicalPath,
          content: snapshot.content,
          surveyPath: configFiles
              ? const <String>[]
              : THStationIndexAux.surveyPathOf(entry.value),
        ),
      );
    }

    return files;
  }

  /// The files of the project the references to an object are looked for in,
  /// loading the `.th2` files not loaded yet. One that can't be read gives its
  /// path in `failedPath`, and then the lists are empty.
  Future<_THReferenceFiles> _referenceFiles() async {
    final ({
      List<(TH2FileNode, TH2FileEditController)> files,
      String? failedPath,
    })
    th2 = await _loadedTH2Files();

    if (th2.failedPath != null) {
      return _THReferenceFiles(failedPath: th2.failedPath);
    }

    return _THReferenceFiles(
      thFiles: _nameReferenceFiles(configFiles: false),
      configFiles: _nameReferenceFiles(configFiles: true),
      th2Files: <TH2NameReferenceFile>[
        for (final (TH2FileNode node, TH2FileEditController controller)
            in th2.files)
          TH2NameReferenceFile(
            filePath: node.absolutePath,
            th2File: controller.th2File,
            surveyPath: THStationIndexAux.surveyPathOf(node),
          ),
      ],
    );
  }

  /// What names [target] in the current content of the project's files: the
  /// text files by [find], in another isolate when they are big, and the
  /// `.th2` files by [findInTH2]. The last search of the text files is used
  /// again while [target] and their content are the same.
  Future<_THFoundReferences> _findReferences({
    required List<Object> target,
    required THTextReferencesFinder find,
    required List<TH2NameReference> Function(List<TH2NameReferenceFile> files)
    findInTH2,
  }) async {
    final String targetKey = target.toString();

    while (true) {
      final _THReferenceFiles files = await _referenceFiles();

      if (files.failedPath != null) {
        return _THFoundReferences(files: files);
      }

      THTextReferencesSearch? search = _referencesSearch;

      if ((search == null) ||
          !search.answers(
            target: targetKey,
            thFiles: files.thFiles,
            configFiles: files.configFiles,
          )) {
        search = THTextReferencesSearch(
          target: targetKey,
          thFiles: files.thFiles,
          configFiles: files.configFiles,
          find: find,
        );
        _referencesSearch = search;
      }

      final THTextReferencesFound found;

      try {
        found = await search.found;
      } on Object {
        /// Not kept, so that the next plan searches again.
        if (identical(_referencesSearch, search)) {
          _referencesSearch = null;
        }
        rethrow;
      }

      /// The files may have changed during a search in another isolate.
      if (search.answers(
        target: targetKey,
        thFiles: _nameReferenceFiles(configFiles: false),
        configFiles: _nameReferenceFiles(configFiles: true),
      )) {
        return _THFoundReferences(
          files: files,
          references: THNameReferences(
            th: found.references,
            th2: findInTH2(files.th2Files),
          ),
          objectsByID: found.objectsByID,
        );
      }
    }
  }

  /// Every place of the project that names the survey [surveyFullPath], in
  /// `.th`, thconfig and `.th2` files. Loads the `.th2` files not loaded
  /// yet; null when one of them can't be read.
  Future<THNameReferences?> surveyReferences(
    List<String> surveyFullPath,
  ) async {
    final _THFoundReferences found = await _findSurveyReferences(
      surveyFullPath,
    );

    return (found.files.failedPath == null) ? found.references : null;
  }

  Future<_THFoundReferences> _findSurveyReferences(
    List<String> surveyFullPath,
  ) => _findReferences(
    target: <Object>['survey', surveyFullPath],
    find: THSurveyReferencesAux.finderOf(surveyFullPath),
    findInTH2: (List<TH2NameReferenceFile> files) =>
        THSurveyReferencesAux.findInAllTH2(
          surveyFullPath: surveyFullPath,
          files: files,
        ),
  );

  /// What renaming the survey [surveyFullPath] to [newName] changes, on the
  /// current content of the project's files.
  Future<THSurveyRenamePlan> planSurveyRename({
    required List<String> surveyFullPath,
    required String newName,
  }) async {
    final _THFoundReferences found = await _findSurveyReferences(
      surveyFullPath,
    );
    final _THReferenceFiles files = found.files;

    if (files.failedPath != null) {
      return THSurveyRenamePlan.failed(
        THSurveyRenameProblem.th2NotLoaded,
        filePath: files.failedPath,
      );
    }

    return THSurveyRenameAux.plan(
      surveyFullPath: surveyFullPath,
      newName: newName,
      references: found.references,
      contents: files.contents,
      existingFullNames: _surveyFullNames(),
    );
  }

  /// Renames the survey [surveyFullPath] to [newName] in every file of the
  /// project: each `.th` and thconfig file as one unsaved edit, through its
  /// open text tab when there is one, and each `.th2` file as one undoable
  /// command. `.th2` files in text mode are handled as in [renameStation].
  Future<THSurveyRenameResult> renameSurvey({
    required List<String> surveyFullPath,
    required String newName,
  }) async {
    THSurveyRenameProblem? problem;

    final ({THNameRenameStatus status, String? filePath}) result =
        await _applyNameRename(
          descriptionType: MPCommandDescriptionType.renameSurvey,
          undoGroupType: MPProjectUndoGroupType.renameSurvey,
          planOf: () async {
            final THSurveyRenamePlan plan = await planSurveyRename(
              surveyFullPath: surveyFullPath,
              newName: newName,
            );

            problem = plan.problem;

            return plan.canRename
                ? (newContents: plan.newContents, th2Edits: plan.th2Edits)
                : null;
          },
        );

    return THSurveyRenameResult(
      result.status,
      filePath: result.filePath,
      problem: problem,
    );
  }

  /// Applies to every file of the project the rename [planOf] gives, null
  /// when it can't be done. The plan is made once the `.th2` files are
  /// loaded and out of text mode, where they go back at the end.
  Future<({THNameRenameStatus status, String? filePath})> _applyNameRename({
    required MPCommandDescriptionType descriptionType,
    required MPProjectUndoGroupType undoGroupType,
    required Future<
      ({Map<String, String> newContents, List<TH2NameRenameEdit> th2Edits})?
    >
    Function()
    planOf,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final ({
      List<(TH2FileNode, TH2FileEditController)> files,
      String? failedPath,
    })
    th2 = await _loadedTH2Files();

    if (th2.failedPath != null) {
      return (
        status: THNameRenameStatus.th2NotLoaded,
        filePath: th2.failedPath,
      );
    }

    final ({List<TH2FileEditController> left, String? failedPath}) textMode =
        await _leaveTH2TextMode(th2.files);

    if (textMode.failedPath != null) {
      return (
        status: THNameRenameStatus.th2TextHasProblems,
        filePath: textMode.failedPath,
      );
    }

    try {
      final ({
        Map<String, String> newContents,
        List<TH2NameRenameEdit> th2Edits,
      })?
      plan = await planOf();

      if (plan == null) {
        return (status: THNameRenameStatus.failed, filePath: null);
      }

      final int undoGroupID = nextUndoGroupID();

      if (!await _applyFileEdits(
        plan.newContents,
        epoch: epoch,
        rootPath: rootPath,
        undoGroupID: undoGroupID,
      )) {
        return (status: THNameRenameStatus.projectChanged, filePath: null);
      }

      _applyTH2Renames(
        plan.th2Edits,
        th2.files,
        descriptionType,
        undoGroupID: undoGroupID,
      );
      registerUndoGroup(undoGroupID, undoGroupType, <String>[
        ...plan.newContents.keys,
        for (final (TH2FileNode node, _) in th2.files) node.absolutePath,
      ]);

      return (status: THNameRenameStatus.renamed, filePath: null);
    } finally {
      await _reenterTextMode(textMode.left);
    }
  }

  // ---------------------------------------------------------------------------
  // Rename scrap (docs/plans/2026-12-25-rename-scrap.md)
  // ---------------------------------------------------------------------------

  /// The full names (`off.cave`) of the project's surveys with
  /// `-namespace off`, whose objects are in the namespace around them.
  Set<String> _surveysWithoutNamespace() {
    final Set<String> fullNames = <String>{};
    for (final THProjectNode node in _projectNodes()) {
      if ((node is THSurveyNode) && !node.survey.createsNamespace) {
        fullNames.add(THSurveyRenameAux.fullNameOf(surveyFullPathOf(node)));
      }
    }

    return fullNames;
  }

  /// The scraps of the project, by full name, in `.th` and `.th2` files.
  /// Loads the `.th2` files not loaded yet, and leaves out those that can't
  /// be read.
  Future<List<THScrapEntry>> projectScraps() async {
    final Set<String> surveysWithoutNamespace = _surveysWithoutNamespace();
    final List<THScrapEntry> scraps = <THScrapEntry>[];

    void add({
      required String id,
      required THProjectNode node,
      required String filePath,
      required int? lineNumber,
      int? elementMPID,
    }) {
      final List<String> surveyPath = THStationIndexAux.surveyPathOf(node);

      scraps.add(
        THScrapEntry(
          id: id,
          surveyPath: surveyPath,
          namespace: THScrapReferencesAux.namespaceOf(
            surveyPath,
            surveysWithoutNamespace,
          ),
          filePath: filePath,
          lineNumber: lineNumber,
          elementMPID: elementMPID,
        ),
      );
    }

    for (final THProjectNode node in _projectNodes()) {
      if ((node is THScrapNode) && !node.isFromTH2File) {
        add(
          id: GrammarUtils.argumentValue(node.scrapId),
          node: node,
          filePath: node.sourceFilePath,
          lineNumber: node.lineNumber,
        );
      }
    }

    for (final TH2FileNode node
        in _nodesByCanonicalPath.values.whereType<TH2FileNode>().toList()) {
      final TH2FileEditController? controller = await _loadedTH2File(node);

      if (controller == null) {
        continue;
      }

      final TH2TextLineMap? lineMap = controller.savedLineMap();

      for (final THScrap scrap in controller.th2File.getScraps()) {
        final int? line = lineMap?.firstOwnLineOf(scrap.mpID);

        add(
          id: scrap.thID,
          node: node,
          filePath: node.absolutePath,
          lineNumber: (line == null) ? null : line + 1,
          elementMPID: scrap.mpID,
        );
      }
    }

    return scraps..sort(
      (THScrapEntry a, THScrapEntry b) => a.fullName.compareTo(b.fullName),
    );
  }

  /// What renaming the scrap [scrapID], written inside the surveys
  /// [surveyPath] (nearest first), to [newID] changes, on the current
  /// content of the project's files.
  Future<THScrapRenamePlan> planScrapRename({
    required String scrapID,
    required List<String> surveyPath,
    required String newID,
  }) async {
    final THScrapReferencesAux aux = THScrapReferencesAux(
      scrapID: scrapID,
      surveyPath: surveyPath,
      surveysWithoutNamespace: _surveysWithoutNamespace(),
    );
    final _THFoundReferences found = await _findReferences(
      target: <Object>[
        'scrap',
        scrapID,
        surveyPath,
        aux.surveysWithoutNamespace,
      ],
      find: THScrapReferencesAux.finderOf(aux),
      findInTH2: aux.findInAllTH2,
    );
    final _THReferenceFiles files = found.files;

    if (files.failedPath != null) {
      return THScrapRenamePlan.failed(
        THScrapRenameProblem.th2NotLoaded,
        filePath: files.failedPath,
      );
    }

    final THObjectIDsAux objectIDs = THObjectIDsAux(
      thFiles: files.thFiles,
      th2Files: files.th2Files,
      stationIndex: stationIndex,
      surveysWithoutNamespace: aux.surveysWithoutNamespace,
    );

    return THScrapRenameAux.plan(
      addsEndscrapID: mpLocator.mpSettingsController.writeScrapIDOnEndscrap,
      scrapID: scrapID,
      newID: newID,
      references: found.references,
      contents: files.contents,
      objectWithID: (String id) => objectIDs.objectWithID(
        id,
        surveyPath,
        objectsInData: found.objectsByID,
      ),
    );
  }

  /// Renames the scrap [scrapID], written inside the surveys [surveyPath],
  /// to [newID] in every file of the project, as [renameSurvey] does.
  Future<THScrapRenameResult> renameScrap({
    required String scrapID,
    required List<String> surveyPath,
    required String newID,
  }) async {
    THScrapRenameProblem? problem;

    final ({THNameRenameStatus status, String? filePath}) result =
        await _applyNameRename(
          descriptionType: MPCommandDescriptionType.renameScrap,
          undoGroupType: MPProjectUndoGroupType.renameScrap,
          planOf: () async {
            final THScrapRenamePlan plan = await planScrapRename(
              scrapID: scrapID,
              surveyPath: surveyPath,
              newID: newID,
            );

            problem = plan.problem;

            return plan.canRename
                ? (newContents: plan.newContents, th2Edits: plan.th2Edits)
                : null;
          },
        );

    return THScrapRenameResult(
      result.status,
      filePath: result.filePath,
      problem: problem,
    );
  }

  // ---------------------------------------------------------------------------
  // Coordinate systems
  // (docs/plans/2026-12-13-project-commands-equate-and-cs.md)
  // ---------------------------------------------------------------------------

  /// The file changes that make [outputCs] Therion's output `cs` (null
  /// leaves it alone) and each of [inputCs] the `cs` of its group's `fix`
  /// lines, on the files' current content, pending edits included. Null
  /// when a file isn't a project text file or no longer has the lines the
  /// station index found.
  THCoordinateSystemsPlan? planCoordinateSystems({
    required String? outputCs,
    required Map<THFixedStationGroup, String?> inputCs,
  }) {
    return THCoordinateSystemAux.plan(
      index: stationIndex,
      outputCs: outputCs,
      rootConfigPath: rootConfigPath,
      inputCs: inputCs,
      contentOf: _projectTextOf,
    );
  }

  /// Writes the changes of [planCoordinateSystems] as unsaved edits of their
  /// files, each through its open text tab when there is one (so Undo there
  /// reverts it), reparsing the project after each file.
  Future<THCoordinateSystemsStatus> setCoordinateSystems({
    required String? outputCs,
    required Map<THFixedStationGroup, String?> inputCs,
  }) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final THCoordinateSystemsPlan? plan = planCoordinateSystems(
      outputCs: outputCs,
      inputCs: inputCs,
    );

    if (plan == null) {
      return THCoordinateSystemsStatus.failed;
    }

    final int undoGroupID = nextUndoGroupID();
    final bool isApplied = await _applyFileEdits(
      plan.newContents,
      epoch: epoch,
      rootPath: rootPath,
      undoGroupID: undoGroupID,
    );

    if (isApplied) {
      registerUndoGroup(
        undoGroupID,
        MPProjectUndoGroupType.coordinateSystems,
        plan.newContents.keys,
      );
    }

    return isApplied
        ? THCoordinateSystemsStatus.applied
        : THCoordinateSystemsStatus.projectChanged;
  }

  /// Comments out the `source` or `input` line of [node]'s row, as an
  /// unsaved edit of the including file, and reparses the project. The file
  /// stays on disk. See `docs/plans/2026-12-13-remove-from-project.md`.
  Future<THProjectRemoveFileResult> removeFileFromProject(
    THProjectNode node,
  ) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final THProjectRemovalPlan? plan = THProjectNewFileAux.removalPlan(
      this as THProjectController,
      node,
    );

    if ((plan == null) || (node is! THProjectFileNode)) {
      return const THProjectRemoveFileResult(THProjectRemoveFileStatus.failed);
    }

    final String targetPath = THProjectPathResolver.canonicalize(
      node.absolutePath,
    );

    if (!await _applyIncludingFileEdit(
      plan.includingFilePath,
      plan.newContent,
      epoch: epoch,
      rootPath: rootPath,
    )) {
      return const THProjectRemoveFileResult(
        THProjectRemoveFileStatus.projectChanged,
      );
    }

    if (!_isCurrent(epoch, rootPath)) {
      return const THProjectRemoveFileResult(
        THProjectRemoveFileStatus.projectChanged,
      );
    }

    for (final String reader in (dependentsOf(targetPath).toList()..sort())) {
      final List<THIncludeLine> sites = THProjectNewFileAux.includeSitesIn(
        this as THProjectController,
        includingPath: reader,
        targetPath: targetPath,
      );

      if (sites.isNotEmpty) {
        return THProjectRemoveFileResult(
          THProjectRemoveFileStatus.stillIncluded,
          includingFilePath: plan.includingFilePath,
          stillReadBy: reader,
          stillReadAtLine: sites.first.firstLine,
        );
      }
    }

    return THProjectRemoveFileResult(
      THProjectRemoveFileStatus.removed,
      includingFilePath: plan.includingFilePath,
    );
  }

  /// The existing files that leave the project with [canonicalPath] when its
  /// include line goes: those every reader of which leaves too. Missing
  /// files are left out.
  Set<String> filesReadOnlyThrough(String canonicalPath) {
    final Set<String> leaving = <String>{canonicalPath};
    bool changed = true;

    while (changed) {
      changed = false;

      for (final String path in List<String>.of(leaving)) {
        for (final String read in dependenciesOf(path)) {
          if (!leaving.contains(read) &&
              dependentsOf(read).every(leaving.contains)) {
            leaving.add(read);
            changed = true;
          }
        }
      }
    }

    leaving.remove(canonicalPath);
    leaving.removeWhere((String path) {
      final THProjectFileNode? node = nodeByCanonicalPath(path);

      return (node == null) || (node is THMissingFileNode);
    });

    return leaving;
  }

  /// Writes the `.th` or `.th2` file a missing-file row stands for, with
  /// its starter content, creating missing folders on the way. No other
  /// file changes: its include line is already there. The project is then
  /// reparsed, keeping every unsaved edit.
  Future<THProjectAddFileResult> createMissingFile(
    THMissingFileNode node,
  ) async {
    final int epoch = _projectEpoch;
    final String rootPath = rootConfigPath;
    final String path = THProjectPathResolver.canonicalize(node.absolutePath);
    final MPNewProjectFileType? type = MPNewProjectFileAux.typeOfPath(path);

    if (type == null) {
      return const THProjectAddFileResult(THProjectAddFileStatus.failed);
    }

    try {
      await MPNewProjectFileAux.writeNewFile(
        path,
        MPNewProjectFileAux.starterContent(
          type,
          p.basenameWithoutExtension(path),
        ),
        createFolders: true,
      );
    } on MPNewProjectException catch (error) {
      return THProjectAddFileResult(
        THProjectAddFileStatus.failed,
        message: '$error',
      );
    }

    await _reparsePreservingEdits(epoch, rootPath);

    return THProjectAddFileResult(
      THProjectAddFileStatus.added,
      newFilePath: path,
    );
  }

  /// Reparses the project, keeping every unsaved edit, when a file one of
  /// its missing-file rows stands for exists by now, created outside
  /// Mapiah, so its row and "file not found" error go away. Called when the
  /// app's window gets the focus back. Does nothing while the project is
  /// parsing, or when its root itself is missing.
  Future<void> recheckMissingFiles() async {
    final THProjectFileNode? root = projectRootNode;

    if ((root == null) || (root is THMissingFileNode) || isParsing) {
      return;
    }

    final bool anyMissingFileAppeared = _nodesByCanonicalPath.values.any(
      (THProjectFileNode node) =>
          (node is THMissingFileNode) &&
          fileSystem.fileExistsSync(node.absolutePath),
    );

    if (!anyMissingFileAppeared) {
      return;
    }

    await _reparsePreservingEdits(_projectEpoch, rootConfigPath);
  }

  /// Reparses the whole project with every unsaved edit as an override, as
  /// after a change on disk that no text edit stands for.
  Future<void> _reparsePreservingEdits(int epoch, String rootPath) async {
    final Future<void>? fileRename = _fileRename;

    if (fileRename != null) {
      await fileRename;
    }

    if (!_isCurrent(epoch, rootPath)) {
      return;
    }

    _beginActivity(epoch);

    try {
      final Map<String, THProjectContentOverride> overrides =
          _buildOverrideMap();
      final THProjectLoadResult result = await _operations.loadProject(
        rootPath,
        expectedShape: _rootShape,
        contentOverrides: overrides,
      );

      if (_isCurrent(epoch, rootPath)) {
        _applyDirtyPreservingReparseResult(result, overridesUsed: overrides);
      }
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] reparse after a new file failed for $rootPath',
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _endActivity(epoch);
    }
  }

  /// Removes the new file at [path] when it still holds only
  /// [starterContent]: nothing includes it.
  void _removeUnchangedNewFile(String path, String starterContent) {
    try {
      if (fileSystem.fileExistsSync(path) &&
          (fileSystem.readAsStringSync(path) == starterContent)) {
        fileSystem.deleteFileSync(path);
      }
    } on FileSystemException {
      // The file stays; nothing reads it.
    }
  }

  /// Generic per-file save. Returns a sealed text/TH2/rejected result.
  @action
  Future<THProjectFileSaveResult> saveProjectFile(String filePath) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );
    final int epoch = _projectEpoch;
    final String root = rootConfigPath;

    if (p.extension(path).toLowerCase() == '.th2') {
      return _saveTH2ProjectFile(path, epoch, root);
    }

    final THProjectFileNode? node = _nodesByCanonicalPath[path];
    if (node == null) {
      return THProjectRejectedFileSaveResult(
        canonicalPath: path,
        reason: THTextFileSaveStatus.unknownPath,
      );
    }
    if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
      return THProjectRejectedFileSaveResult(
        canonicalPath: path,
        reason: THTextFileSaveStatus.unsupportedNode,
      );
    }

    final int requestedRevision = _currentRevision[path] ?? 0;

    final THTextEditorControllerHandle? editor = mpLocator.mpGeneralController
        .textEditorHandleForProjectSave(path, epoch, root, requestedRevision);
    editor?.cancelPendingReparse();

    final THProjectReparseFlushResult flush = await flushPendingReparse(
      canonicalPath: path,
      expectedRevision: requestedRevision,
      expectedProjectEpoch: epoch,
      expectedRootPath: root,
    );

    if (!flush.canProceedToSave) {
      final THTextFileSaveResult mapped = THTextFileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        requestedRevision: requestedRevision,
        writtenRevision: null,
        currentRevision: _isCurrent(epoch, root)
            ? _currentRevision[path]
            : null,
        status: switch (flush.status) {
          THProjectReparseFlushStatus.projectChanged =>
            THTextFileSaveStatus.projectChangedBeforeWrite,
          THProjectReparseFlushStatus.superseded =>
            THTextFileSaveStatus.supersededBeforeWrite,
          _ => THTextFileSaveStatus.reparseFailed,
        },
      );

      return THProjectTextFileSaveResult(mapped);
    }

    final THTextFileSaveResult saveResult = await saveTextProjectFile(
      canonicalPath: path,
      requestedRevision: requestedRevision,
      expectedProjectEpoch: epoch,
      expectedRootPath: root,
    );

    editor?.applyExternalSaveResult(saveResult);

    return THProjectTextFileSaveResult(saveResult);
  }

  Future<THProjectTH2FileSaveResult> _saveTH2ProjectFile(
    String path,
    int epoch,
    String root,
  ) async {
    if (!_isCurrent(epoch, root)) {
      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: TH2FileSaveStatus.projectChanged,
      );
    }

    final TH2FileEditController? th2Controller = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(path);

    if (th2Controller == null) {
      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: TH2FileSaveStatus.noOpenEditor,
      );
    }

    if (!th2Controller.canSave) {
      dirtyFilePaths.remove(path);

      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: TH2FileSaveStatus.alreadySaved,
      );
    }

    final TH2FileSaveStatus saveStatus;

    try {
      saveStatus = await th2Controller.saveTH2File();
    } catch (error, stackTrace) {
      mpLocator.mpLog.e(
        '[THProjectController] saveTH2File failed for $path',
        error: error,
        stackTrace: stackTrace,
      );

      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: TH2FileSaveStatus.saveFailed,
      );
    }

    /// A rejected text, a dropped request or a failure keeps the dirty
    /// path.
    if (saveStatus != TH2FileSaveStatus.saved) {
      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: saveStatus,
      );
    }

    /// The project may have changed while the save awaited.
    if (!_isCurrent(epoch, root)) {
      return THProjectTH2FileSaveResult(
        canonicalPath: path,
        projectEpoch: epoch,
        rootPath: root,
        status: TH2FileSaveStatus.projectChanged,
      );
    }

    dirtyFilePaths.remove(path);

    return THProjectTH2FileSaveResult(
      canonicalPath: path,
      projectEpoch: epoch,
      rootPath: root,
      status: TH2FileSaveStatus.saved,
    );
  }

  /// Saves the project text file [canonicalPath] with its unsaved edits,
  /// for a file that has no tab, as after _Equate stations…_. True when its
  /// current content is on disk.
  Future<bool> saveProjectTextFile(String canonicalPath) async {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(canonicalPath),
    );
    final int epoch = _projectEpoch;
    final String root = rootConfigPath;
    final int revision = _currentRevision[path] ?? 0;
    final THProjectReparseFlushResult flush = await flushPendingReparse(
      canonicalPath: path,
      expectedRevision: revision,
      expectedProjectEpoch: epoch,
      expectedRootPath: root,
    );

    if (!flush.canProceedToSave) {
      return false;
    }

    final THTextFileSaveResult result = await saveTextProjectFile(
      canonicalPath: path,
      requestedRevision: revision,
      expectedProjectEpoch: epoch,
      expectedRootPath: root,
    );

    return result.isCurrentRevisionSaved;
  }

  @action
  Future<THSaveAllModifiedFilesResult> saveAllModifiedFiles() async {
    final int epoch = _projectEpoch;
    final String root = rootConfigPath;

    final List<String> sortedDirty = dirtyFilePaths.toList()..sort();
    final List<_SaveDescriptor> descriptors = <_SaveDescriptor>[
      for (final String path in sortedDirty)
        _SaveDescriptor(
          canonicalPath: path,
          requestedRevision: _currentRevision[path] ?? 0,
          isTH2: p.extension(path).toLowerCase() == '.th2',
        ),
    ];

    final List<THProjectFileSaveResult> results = <THProjectFileSaveResult>[];

    for (final _SaveDescriptor descriptor in descriptors) {
      if (descriptor.isTH2) {
        results.add(
          await _saveTH2ProjectFile(descriptor.canonicalPath, epoch, root),
        );
        continue;
      }

      final THProjectReparseFlushResult flush = await flushPendingReparse(
        canonicalPath: descriptor.canonicalPath,
        expectedRevision: descriptor.requestedRevision,
        expectedProjectEpoch: epoch,
        expectedRootPath: root,
      );

      if (!flush.canProceedToSave) {
        results.add(
          THProjectTextFileSaveResult(
            THTextFileSaveResult(
              canonicalPath: descriptor.canonicalPath,
              projectEpoch: epoch,
              requestedRevision: descriptor.requestedRevision,
              writtenRevision: null,
              currentRevision: _isCurrent(epoch, root)
                  ? _currentRevision[descriptor.canonicalPath]
                  : null,
              status: switch (flush.status) {
                THProjectReparseFlushStatus.projectChanged =>
                  THTextFileSaveStatus.projectChangedBeforeWrite,
                THProjectReparseFlushStatus.superseded =>
                  THTextFileSaveStatus.supersededBeforeWrite,
                _ => THTextFileSaveStatus.reparseFailed,
              },
            ),
          ),
        );
        continue;
      }

      results.add(
        THProjectTextFileSaveResult(
          await saveTextProjectFile(
            canonicalPath: descriptor.canonicalPath,
            requestedRevision: descriptor.requestedRevision,
            expectedProjectEpoch: epoch,
            expectedRootPath: root,
          ),
        ),
      );
    }

    return THSaveAllModifiedFilesResult(
      results: results,
      remainingDirtyPaths: dirtyFilePaths.toList()..sort(),
    );
  }

  @action
  void selectNode(String nodeId) {
    activeSelectedNodeId = nodeId;
  }

  @action
  void clearSelection() {
    activeSelectedNodeId = null;
  }

  void _syncSelectionToActiveTab() {
    final String? tab =
        mpLocator.mpGeneralController.activeWindow.activeFilename;
    if (tab != null) {
      final THProjectFileNode? node = nodeByCanonicalPath(tab);
      if (node != null) {
        selectNode(node.id);
      } else if (isTH2Tab(tab)) {
        selectNode(
          mpLocator.thProjectUnincludedFilesController.rowIdForFileOutsideTree(
            tab,
          ),
        );
      }
    }
  }

  THProjectFileNode? nodeByCanonicalPath(String canonicalPath) =>
      _nodesByCanonicalPath[canonicalPath];

  /// The node whose row in the project tree is [id], or null when it is of
  /// another kind, such as a folder's.
  THProjectNode? nodeById(String id) => _nodesById[id];

  /// Canonical paths of the project's files in the order the project tree
  /// shows them with every row expanded: a depth-first walk from the root,
  /// ignoring collapsed rows and the tree's filter. A file the project
  /// includes more than once appears once, at its first place. Empty when no
  /// project is open.
  List<String> get projectFileOrder {
    final Set<String> order = <String>{};
    final THProjectFileNode? root = projectRootNode;

    if (root == null) {
      return const <String>[];
    }

    void visit(THProjectNode node) {
      if (node is THProjectFileNode) {
        order.add(node.absolutePath);
      }

      for (final THProjectNode child in node.children) {
        visit(child);
      }
    }

    visit(root);

    return order.toList(growable: false);
  }

  /// Whether [canonicalPath] is a file of the loaded project.
  bool isProjectFile(String canonicalPath) =>
      _nodesByCanonicalPath.containsKey(canonicalPath);

  /// Canonical paths of every writable `THConfigFileNode`/`THDataFileNode`
  /// currently in the project tree, deduplicated. This is the authoritative
  /// "Project files" source set for multi-file search; unlike
  /// `fileContentsCache.keys`, it never lags a freshly added include waiting
  /// for its reparse. Empty when no project is loaded.
  List<String> writableTextFileCanonicalPaths() => _nodesByCanonicalPath.entries
      .where(
        (MapEntry<String, THProjectFileNode> entry) =>
            (entry.value is THConfigFileNode) ||
            (entry.value is THDataFileNode),
      )
      .map((MapEntry<String, THProjectFileNode> entry) => entry.key)
      .toList(growable: false);

  /// A resolver of the files the project's `source` and `input` lines read,
  /// by the rules of the last parse. An unsaved file counts as existing.
  THIncludePathResolver includePathResolver() => THIncludePathResolver(
    projectRootDirectory: p.dirname(rootConfigPath),
    fileExists: (String path) =>
        _pendingContent.containsKey(
          THProjectPathResolver.canonicalize(p.absolute(path)),
        ) ||
        fileSystem.fileExistsSync(path),
    searchFolders: _searchFolders,
    namesWithDirectory: _namesWithDirectory,
  );

  /// The lines of the project file [filePath] that read other files, in its
  /// current text, unsaved edits included. Empty for a file that isn't a
  /// configuration or `.th` file of the project.
  List<THIncludeLine> includeLinesOf(String filePath) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );
    final THProjectFileNode? node = nodeByCanonicalPath(path);
    final String? content = _projectTextOf(path);

    if (content == null) {
      return const <THIncludeLine>[];
    }

    return (node is THConfigFileNode)
        ? THIncludeLinesAux.ofConfigFile(
            configFile: THConfigFileParser().parseString(
              content,
              filename: path,
            ),
            canonicalPath: path,
            resolver: includePathResolver(),
          )
        : THIncludeLinesAux.ofDataFile(
            dataFile: THFileParser().parseString(content, filename: path),
            canonicalPath: path,
            resolver: includePathResolver(),
          );
  }

  /// Every line of the project that reads the file [targetPath], in the
  /// current text of its files. It parses all of them: for one file, use
  /// [includeLinesOf].
  List<THIncludeLine> includeLinesReading(String targetPath) {
    final String target = THProjectPathResolver.canonicalize(
      p.absolute(targetPath),
    );

    return allIncludeLines()
        .where((THIncludeLine line) => line.targetPath == target)
        .toList();
  }

  /// Every line of the project that reads a file, in the current text of its
  /// files. It parses all of them.
  List<THIncludeLine> allIncludeLines() => <THIncludeLine>[
    for (final String path in writableTextFileCanonicalPaths())
      ...includeLinesOf(path),
  ];

  /// Whether [node] is a file _Rename file…_ works on: a configuration,
  /// `.th` or `.th2` file that isn't missing.
  static bool isRenameableNode(THProjectNode? node) =>
      (node is THConfigFileNode) ||
      (node is THDataFileNode) ||
      (node is TH2FileNode);

  /// What renaming the project file [filePath] to [newName] changes, or why
  /// it can't be done. Changes nothing. [includeLines] are those of
  /// [allIncludeLines], for a caller that plans again at each letter typed.
  /// See `docs/plans/2026-12-27-rename-project-file.md`, step 2.
  THFileRenamePlan planFileRename({
    required String filePath,
    required String newName,
    List<THIncludeLine>? includeLines,
  }) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(filePath),
    );
    final THProjectFileNode? node = nodeByCanonicalPath(path);

    if (!isRenameableNode(node)) {
      return const THFileRenamePlan.failed(THFileRenameProblem.notRenameable);
    }

    final List<String> textPaths = writableTextFileCanonicalPaths();

    return THFileRenameAux.plan(
      filePath: path,
      isConfig: node is THConfigFileNode,
      newName: newName,
      includeLines: includeLines ?? allIncludeLines(),
      resolver: includePathResolver(),
      contents: <String, String>{
        for (final String textPath in textPaths)
          textPath: _projectTextOf(textPath) ?? '',
      },
      encodings: <String, String>{
        for (final String textPath in textPaths)
          textPath: nodeByCanonicalPath(textPath)!.encoding,
      },
      isTaken: (String newPath) => _isFileNameTaken(path, newPath),
      isWindows: MPPlatform.isWindows,
    );
  }

  /// Whether another file has the path [newPath], which the file at
  /// [oldPath] would get: a file of the project, missing ones included, an
  /// open one, or anything on disk. Where file names ignore case, a name
  /// that only changes the case of the file's own isn't taken.
  bool _isFileNameTaken(String oldPath, String newPath) {
    return _hasSaveAsDestinationCollision(newPath) ||
        _isTakenOnDisk(oldPath, newPath);
  }

  /// Whether anything on disk, other than the file at [oldPath] itself, has
  /// the path [newPath].
  bool _isTakenOnDisk(String oldPath, String newPath) {
    if (fileSystem.typeSync(newPath, followLinks: false) ==
        MPFileSystemEntityType.notFound) {
      return false;
    }

    if (newPath.toLowerCase() != oldPath.toLowerCase()) {
      return true;
    }

    return fileSystem
        .listDirectorySync(p.dirname(newPath), followLinks: false)
        .any(
          (MPFileSystemEntry entry) =>
              p.basename(entry.path) == p.basename(newPath),
        );
  }

  Set<String> dependenciesOf(String canonicalPath) =>
      Set<String>.of(_fileDependencies[canonicalPath] ?? const <String>{});

  Set<String> dependentsOf(String canonicalPath) =>
      Set<String>.of(_reverseDependencies[canonicalPath] ?? const <String>{});

  bool isFileDirty(String canonicalPath) =>
      dirtyFilePaths.contains(canonicalPath);

  /// The text of [canonicalPath] as last loaded from or saved to disk, or
  /// null when it has none, as a file not saved yet.
  String? savedContentOf(String canonicalPath) => _savedContent[canonicalPath];

  // ---------------------------------------------------------------------------
  // Result application
  // ---------------------------------------------------------------------------

  /// Applies a normal open / successful explicit disk reload: fresh tree,
  /// diagnostics, caches populated from the load's authoritative content
  /// snapshots (no post-parse disk reread), and all revision state reset to
  /// `0`.
  void _applyFreshLoadResult(THProjectLoadResult result) {
    projectRootNode = result.rootNode;
    _searchFolders = result.searchFolders;
    _namesWithDirectory = result.namesWithDirectory;
    _fileDependencies
      ..clear()
      ..addAll(result.fileDependencies);
    _reverseDependencies
      ..clear()
      ..addAll(result.reverseDependencies);

    _stationIndex = null;
    rebuildProjectIndexes(
      root: result.rootNode,
      nodesByCanonicalPath: _nodesByCanonicalPath,
      nodesById: _nodesById,
    );
    _notifyProjectFilesChanged();
    mpLocator.thProjectTreeUIController.ensureDefaultExpansionForProject(
      result.rootNode,
    );

    for (final String tab in mpLocator.mpGeneralController.allOpenFiles) {
      if (!isTH2Tab(tab)) {
        continue;
      }
      final THProjectFileNode? node = nodeByCanonicalPath(tab);
      if (node is! TH2FileNode) {
        continue;
      }
      final String standaloneId = 'standalone:$tab';
      final THProjectTreeUIController treeUI =
          mpLocator.thProjectTreeUIController;
      if (treeUI.isExpanded(standaloneId)) {
        treeUI.collapse(standaloneId);
        treeUI.expand(node.id);
      }
      if (activeSelectedNodeId == standaloneId) {
        selectNode(node.id);
      }
    }

    final List<THProjectParseError> treeErrors = collectTreeErrors(
      result.rootNode,
    );

    _looseProjectErrors
      ..clear()
      ..addAll(
        looseProjectErrors(
          resultProjectErrors: result.projectErrors,
          treeErrors: treeErrors,
        ),
      );

    projectErrors = ObservableList<THProjectParseError>.of(
      <THProjectParseError>[...treeErrors, ..._looseProjectErrors],
    );

    fileContentsCache = ObservableMap<String, String>();
    dirtyFilePaths = ObservableSet<String>();
    _allocationCounter.clear();
    _currentRevision.clear();
    _parsedRevision.clear();
    _pendingContent.clear();
    _savedContent.clear();
    _textUndoHistories.clear();
    _undoGroups.clear();
    _referencesSearch = null;
    THParsedTextCache.clear();

    for (final MapEntry<String, THProjectParsedContentSnapshot> entry
        in result.contentSnapshotsByCanonicalPath.entries) {
      fileContentsCache[entry.key] = entry.value.content;
      _savedContent[entry.key] = entry.value.content;
      _allocationCounter[entry.key] = 0;
      _currentRevision[entry.key] = 0;
      _parsedRevision[entry.key] = 0;
    }

    _fillMissingWritableCacheEntriesFromDisk();
  }

  /// Applies a dirty-preserving in-memory full-project re-parse: rebuilds
  /// tree/indexes/diagnostics without resetting dirty state, populates newly
  /// discovered clean cache entries from the load's content snapshots, then
  /// lets the latest pending contents/revisions win.
  void _applyDirtyPreservingReparseResult(
    THProjectLoadResult result, {
    Map<String, THProjectContentOverride> overridesUsed =
        const <String, THProjectContentOverride>{},
  }) {
    projectRootNode = result.rootNode;
    _searchFolders = result.searchFolders;
    _namesWithDirectory = result.namesWithDirectory;
    _fileDependencies
      ..clear()
      ..addAll(result.fileDependencies);
    _reverseDependencies
      ..clear()
      ..addAll(result.reverseDependencies);

    _stationIndex = null;
    rebuildProjectIndexes(
      root: result.rootNode,
      nodesByCanonicalPath: _nodesByCanonicalPath,
      nodesById: _nodesById,
    );
    _notifyProjectFilesChanged();

    final List<THProjectParseError> treeErrors = collectTreeErrors(
      result.rootNode,
    );

    _looseProjectErrors
      ..clear()
      ..addAll(
        looseProjectErrors(
          resultProjectErrors: result.projectErrors,
          treeErrors: treeErrors,
        ),
      );

    projectErrors = ObservableList<THProjectParseError>.of(
      <THProjectParseError>[...treeErrors, ..._looseProjectErrors],
    );

    for (final MapEntry<String, THProjectParsedContentSnapshot> entry
        in result.contentSnapshotsByCanonicalPath.entries) {
      final String path = entry.key;
      final THProjectParsedContentSnapshot snapshot = entry.value;

      _allocationCounter.putIfAbsent(path, () => 0);

      if (snapshot.provenance == THProjectContentProvenance.override) {
        final int overrideRevision = snapshot.overrideRevision ?? 0;

        assert(
          !overridesUsed.containsKey(path) ||
              overridesUsed[path]!.content == snapshot.content,
          'override-backed node content diverged from the immutable override',
        );

        _parsedRevision[path] = overrideRevision;
        _currentRevision[path] =
            (_currentRevision[path] ?? overrideRevision) < overrideRevision
            ? overrideRevision
            : (_currentRevision[path] ?? overrideRevision);
      } else {
        _parsedRevision[path] = _parsedRevision[path] ?? 0;
        _currentRevision.putIfAbsent(path, () => 0);

        if (!_pendingContent.containsKey(path)) {
          fileContentsCache[path] = snapshot.content;
          _savedContent[path] = snapshot.content;
        }
      }
    }

    // Latest pending contents always win; paths that left the rebuilt tree
    // stay explicitly dirty until saved or reverted.
    for (final MapEntry<String, String> entry in _pendingContent.entries) {
      fileContentsCache[entry.key] = entry.value;
      _markDirtyIfChanged(entry.key, entry.value);
    }
  }

  void _fillMissingWritableCacheEntriesFromDisk() {
    for (final MapEntry<String, THProjectFileNode> entry
        in _nodesByCanonicalPath.entries) {
      final THProjectFileNode node = entry.value;

      if ((node is! THConfigFileNode) && (node is! THDataFileNode)) {
        continue;
      }
      if (fileContentsCache.containsKey(entry.key)) {
        continue;
      }

      try {
        final String diskContent = _operations
            .readFileContent(entry.key)
            .content;

        fileContentsCache[entry.key] = diskContent;
        _savedContent[entry.key] = diskContent;
        _allocationCounter[entry.key] = 0;
        _currentRevision[entry.key] = 0;
        _parsedRevision[entry.key] = 0;
      } catch (error, stackTrace) {
        mpLocator.mpLog.e(
          '[THProjectController] failed to read ${entry.key} into cache',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  void _reindexAfterTreeChange(
    List<THProjectParseError> newSpliceProjectErrors,
  ) {
    final THProjectFileNode root = projectRootNode!;

    _stationIndex = null;
    rebuildProjectIndexes(
      root: root,
      nodesByCanonicalPath: _nodesByCanonicalPath,
      nodesById: _nodesById,
    );
    _notifyProjectFilesChanged();
    rebuildDependencyMaps(
      root: root,
      fileDependencies: _fileDependencies,
      reverseDependencies: _reverseDependencies,
    );

    // A splice can bring in files the project didn't read before, such as
    // one a new `input` line includes: their text comes from disk, or their
    // text tab would open empty.
    _fillMissingWritableCacheEntriesFromDisk();

    final List<THProjectParseError> treeErrors = collectTreeErrors(root);
    final List<THProjectParseError> newLooseErrors = looseProjectErrors(
      resultProjectErrors: newSpliceProjectErrors,
      treeErrors: treeErrors,
    );

    for (final THProjectParseError error in newLooseErrors) {
      if (!_looseProjectErrors.contains(error)) {
        _looseProjectErrors.add(error);
      }
    }

    projectErrors = ObservableList<THProjectParseError>.of(
      <THProjectParseError>[...treeErrors, ..._looseProjectErrors],
    );
  }

  void _cancelAllReparseTimers() {
    for (final Timer timer in _reparseTimers.values) {
      timer.cancel();
    }

    _reparseTimers.clear();
  }
}

/// How [THProjectControllerBase._renameOnDiskAndParse] ended.
class _THFileRenameOutcome {
  final THFileRenameStatus status;

  /// What the system says, for [THFileRenameStatus.notRenamedOnDisk].
  final String? errorMessage;

  /// The project with the new name, for [THFileRenameStatus.renamed].
  final THProjectLoadResult? result;

  /// The texts [result] was parsed with.
  final Map<String, THProjectContentOverride> overrides;

  const _THFileRenameOutcome(
    this.status, {
    this.errorMessage,
    this.result,
    this.overrides = const <String, THProjectContentOverride>{},
  });
}

/// A file written again after a _Save as_: its text, how many of its lines
/// have another path, and its bytes, encoded only when asked for. The count
/// tells whether the file changes, as writing it can also normalize its text.
typedef _THRewrittenFile = ({
  String content,
  int rewrittenCount,
  Uint8List Function() toBytes,
});

/// Staged, unmutated result of [THProjectControllerBase._buildSaveAsRewritePlan]:
/// what to write to the destination, and what content each affected
/// dependent should be rebuilt/registered with.
class _THSaveAsRewritePlan {
  final Uint8List destinationBytes;

  final String destinationContent;

  /// Rewritten content per dependent canonical path; only entries where at
  /// least one directive was actually rewritten.
  final Map<String, String> dependentRewrittenContent;

  const _THSaveAsRewritePlan({
    required this.destinationBytes,
    required this.destinationContent,
    required this.dependentRewrittenContent,
  });
}

class _SaveDescriptor {
  final String canonicalPath;

  final int requestedRevision;

  final bool isTH2;

  const _SaveDescriptor({
    required this.canonicalPath,
    required this.requestedRevision,
    required this.isTH2,
  });
}

/// Narrow view of a registered text-editor controller that the project
/// controller may act on during a generic project save, without importing the
/// controller (avoids a cycle) and without touching a stale/mismatched
/// controller.
abstract class THTextEditorControllerHandle {
  void cancelPendingReparse();

  void applyExternalSaveResult(THTextFileSaveResult result);
}

/// A `.th2` option to rewrite in a rename: the [index]-th word of the
/// option [optionType] of the element [elementMPID] becomes [newWord]. Without
/// an option, the element is a `join` line.

/// The files of the project the references to an object are looked for in.
class _THReferenceFiles {
  final List<THNameReferenceFile> thFiles;

  final List<THNameReferenceFile> configFiles;

  final List<TH2NameReferenceFile> th2Files;

  /// The `.th2` file that couldn't be read.
  final String? failedPath;

  const _THReferenceFiles({
    this.thFiles = const <THNameReferenceFile>[],
    this.configFiles = const <THNameReferenceFile>[],
    this.th2Files = const <TH2NameReferenceFile>[],
    this.failedPath,
  });

  /// The current text of each `.th` and thconfig file, by path.
  Map<String, String> get contents => <String, String>{
    for (final THNameReferenceFile file in <THNameReferenceFile>[
      ...thFiles,
      ...configFiles,
    ])
      file.filePath: file.content,
  };
}

/// What names a station, a survey or a scrap in [files].
class _THFoundReferences {
  final _THReferenceFiles files;

  final THNameReferences references;

  /// The objects of a scrap's namespace in the text files, by ID.
  final Map<String, THObjectWithID> objectsByID;

  const _THFoundReferences({
    required this.files,
    this.references = const THNameReferences(
      th: <THNameReference>[],
      th2: <TH2NameReference>[],
    ),
    this.objectsByID = const <String, THObjectWithID>{},
  });
}
