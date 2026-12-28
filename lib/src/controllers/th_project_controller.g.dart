// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'th_project_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$THProjectController on THProjectControllerBase, Store {
  Computed<List<THProjectParseError>>? _$allDiagnosticsComputed;

  @override
  List<THProjectParseError> get allDiagnostics =>
      (_$allDiagnosticsComputed ??= Computed<List<THProjectParseError>>(
        () => super.allDiagnostics,
        name: 'THProjectControllerBase.allDiagnostics',
      )).value;
  Computed<bool>? _$hasUnsavedChangesComputed;

  @override
  bool get hasUnsavedChanges => (_$hasUnsavedChangesComputed ??= Computed<bool>(
    () => super.hasUnsavedChanges,
    name: 'THProjectControllerBase.hasUnsavedChanges',
  )).value;

  late final _$rootConfigPathAtom = Atom(
    name: 'THProjectControllerBase.rootConfigPath',
    context: context,
  );

  @override
  String get rootConfigPath {
    _$rootConfigPathAtom.reportRead();
    return super.rootConfigPath;
  }

  @override
  set rootConfigPath(String value) {
    _$rootConfigPathAtom.reportWrite(value, super.rootConfigPath, () {
      super.rootConfigPath = value;
    });
  }

  late final _$projectRootNodeAtom = Atom(
    name: 'THProjectControllerBase.projectRootNode',
    context: context,
  );

  @override
  THProjectFileNode? get projectRootNode {
    _$projectRootNodeAtom.reportRead();
    return super.projectRootNode;
  }

  @override
  set projectRootNode(THProjectFileNode? value) {
    _$projectRootNodeAtom.reportWrite(value, super.projectRootNode, () {
      super.projectRootNode = value;
    });
  }

  late final _$isParsingAtom = Atom(
    name: 'THProjectControllerBase.isParsing',
    context: context,
  );

  @override
  bool get isParsing {
    _$isParsingAtom.reportRead();
    return super.isParsing;
  }

  @override
  set isParsing(bool value) {
    _$isParsingAtom.reportWrite(value, super.isParsing, () {
      super.isParsing = value;
    });
  }

  late final _$projectErrorsAtom = Atom(
    name: 'THProjectControllerBase.projectErrors',
    context: context,
  );

  @override
  ObservableList<THProjectParseError> get projectErrors {
    _$projectErrorsAtom.reportRead();
    return super.projectErrors;
  }

  @override
  set projectErrors(ObservableList<THProjectParseError> value) {
    _$projectErrorsAtom.reportWrite(value, super.projectErrors, () {
      super.projectErrors = value;
    });
  }

  late final _$activeSelectedNodeIdAtom = Atom(
    name: 'THProjectControllerBase.activeSelectedNodeId',
    context: context,
  );

  @override
  String? get activeSelectedNodeId {
    _$activeSelectedNodeIdAtom.reportRead();
    return super.activeSelectedNodeId;
  }

  @override
  set activeSelectedNodeId(String? value) {
    _$activeSelectedNodeIdAtom.reportWrite(
      value,
      super.activeSelectedNodeId,
      () {
        super.activeSelectedNodeId = value;
      },
    );
  }

  late final _$fileContentsCacheAtom = Atom(
    name: 'THProjectControllerBase.fileContentsCache',
    context: context,
  );

  @override
  ObservableMap<String, String> get fileContentsCache {
    _$fileContentsCacheAtom.reportRead();
    return super.fileContentsCache;
  }

  @override
  set fileContentsCache(ObservableMap<String, String> value) {
    _$fileContentsCacheAtom.reportWrite(value, super.fileContentsCache, () {
      super.fileContentsCache = value;
    });
  }

  late final _$dirtyFilePathsAtom = Atom(
    name: 'THProjectControllerBase.dirtyFilePaths',
    context: context,
  );

  @override
  ObservableSet<String> get dirtyFilePaths {
    _$dirtyFilePathsAtom.reportRead();
    return super.dirtyFilePaths;
  }

  @override
  set dirtyFilePaths(ObservableSet<String> value) {
    _$dirtyFilePathsAtom.reportWrite(value, super.dirtyFilePaths, () {
      super.dirtyFilePaths = value;
    });
  }

  late final _$_projectEpochAtom = Atom(
    name: 'THProjectControllerBase._projectEpoch',
    context: context,
  );

  int get projectEpoch {
    _$_projectEpochAtom.reportRead();
    return super._projectEpoch;
  }

  @override
  int get _projectEpoch => projectEpoch;

  @override
  set _projectEpoch(int value) {
    _$_projectEpochAtom.reportWrite(value, super._projectEpoch, () {
      super._projectEpoch = value;
    });
  }

  late final _$compilerErrorsAtom = Atom(
    name: 'THProjectControllerBase.compilerErrors',
    context: context,
  );

  @override
  ObservableList<THProjectParseError> get compilerErrors {
    _$compilerErrorsAtom.reportRead();
    return super.compilerErrors;
  }

  @override
  set compilerErrors(ObservableList<THProjectParseError> value) {
    _$compilerErrorsAtom.reportWrite(value, super.compilerErrors, () {
      super.compilerErrors = value;
    });
  }

  late final _$_renamePositionsRevisionAtom = Atom(
    name: 'THProjectControllerBase._renamePositionsRevision',
    context: context,
  );

  @override
  int get _renamePositionsRevision {
    _$_renamePositionsRevisionAtom.reportRead();
    return super._renamePositionsRevision;
  }

  @override
  set _renamePositionsRevision(int value) {
    _$_renamePositionsRevisionAtom.reportWrite(
      value,
      super._renamePositionsRevision,
      () {
        super._renamePositionsRevision = value;
      },
    );
  }

  late final _$_fileMoveCountAtom = Atom(
    name: 'THProjectControllerBase._fileMoveCount',
    context: context,
  );

  int get fileMoveCount {
    _$_fileMoveCountAtom.reportRead();
    return super._fileMoveCount;
  }

  @override
  int get _fileMoveCount => fileMoveCount;

  @override
  set _fileMoveCount(int value) {
    _$_fileMoveCountAtom.reportWrite(value, super._fileMoveCount, () {
      super._fileMoveCount = value;
    });
  }

  late final _$openProjectAsyncAction = AsyncAction(
    'THProjectControllerBase.openProject',
    context: context,
  );

  @override
  Future<void> openProject(String configFilePath, {THProjectShape? rootShape}) {
    return _$openProjectAsyncAction.run(
      () => super.openProject(configFilePath, rootShape: rootShape),
    );
  }

  late final _$reloadProjectAsyncAction = AsyncAction(
    'THProjectControllerBase.reloadProject',
    context: context,
  );

  @override
  Future<void> reloadProject() {
    return _$reloadProjectAsyncAction.run(() => super.reloadProject());
  }

  late final _$reparseFileAsyncAction = AsyncAction(
    'THProjectControllerBase.reparseFile',
    context: context,
  );

  @override
  Future<void> reparseFile({
    required String filePath,
    required String updatedContent,
    required int revision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) {
    return _$reparseFileAsyncAction.run(
      () => super.reparseFile(
        filePath: filePath,
        updatedContent: updatedContent,
        revision: revision,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
      ),
    );
  }

  late final _$flushPendingReparseAsyncAction = AsyncAction(
    'THProjectControllerBase.flushPendingReparse',
    context: context,
  );

  @override
  Future<THProjectReparseFlushResult> flushPendingReparse({
    required String canonicalPath,
    required int expectedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) {
    return _$flushPendingReparseAsyncAction.run(
      () => super.flushPendingReparse(
        canonicalPath: canonicalPath,
        expectedRevision: expectedRevision,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
      ),
    );
  }

  late final _$_revertTextProjectFileAsyncAction = AsyncAction(
    'THProjectControllerBase._revertTextProjectFile',
    context: context,
  );

  @override
  Future<THTextFileRevertResult> _revertTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) {
    return _$_revertTextProjectFileAsyncAction.run(
      () => super._revertTextProjectFile(
        canonicalPath: canonicalPath,
        requestedRevision: requestedRevision,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
      ),
    );
  }

  late final _$_saveTextProjectFileAsyncAction = AsyncAction(
    'THProjectControllerBase._saveTextProjectFile',
    context: context,
  );

  @override
  Future<THTextFileSaveResult> _saveTextProjectFile({
    required String canonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) {
    return _$_saveTextProjectFileAsyncAction.run(
      () => super._saveTextProjectFile(
        canonicalPath: canonicalPath,
        requestedRevision: requestedRevision,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
      ),
    );
  }

  late final _$_saveTextProjectFileAsAsyncAction = AsyncAction(
    'THProjectControllerBase._saveTextProjectFileAs',
    context: context,
  );

  @override
  Future<THTextFileSaveAsResult> _saveTextProjectFileAs({
    required String oldCanonicalPath,
    required String newCanonicalPath,
    required int requestedRevision,
    required int expectedProjectEpoch,
    required String expectedRootPath,
  }) {
    return _$_saveTextProjectFileAsAsyncAction.run(
      () => super._saveTextProjectFileAs(
        oldCanonicalPath: oldCanonicalPath,
        newCanonicalPath: newCanonicalPath,
        requestedRevision: requestedRevision,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
      ),
    );
  }

  late final _$saveProjectFileAsyncAction = AsyncAction(
    'THProjectControllerBase.saveProjectFile',
    context: context,
  );

  @override
  Future<THProjectFileSaveResult> saveProjectFile(String filePath) {
    return _$saveProjectFileAsyncAction.run(
      () => super.saveProjectFile(filePath),
    );
  }

  late final _$saveAllModifiedFilesAsyncAction = AsyncAction(
    'THProjectControllerBase.saveAllModifiedFiles',
    context: context,
  );

  @override
  Future<THSaveAllModifiedFilesResult> saveAllModifiedFiles() {
    return _$saveAllModifiedFilesAsyncAction.run(
      () => super.saveAllModifiedFiles(),
    );
  }

  late final _$THProjectControllerBaseActionController = ActionController(
    name: 'THProjectControllerBase',
    context: context,
  );

  @override
  void applyTherionRunDiagnostics(List<THProjectParseError> diagnostics) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.applyTherionRunDiagnostics',
    );
    try {
      return super.applyTherionRunDiagnostics(diagnostics);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void closeProject() {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.closeProject',
    );
    try {
      return super.closeProject();
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  int registerTextContentChange({
    required String canonicalPath,
    required String content,
    required int expectedProjectEpoch,
    required String expectedRootPath,
    MPTextUndoMode undoMode = MPTextUndoMode.typing,
    int? undoGroupID,
    ({int end, int start})? selectionBefore,
    ({int end, int start})? selectionAfter,
  }) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.registerTextContentChange',
    );
    try {
      return super.registerTextContentChange(
        canonicalPath: canonicalPath,
        content: content,
        expectedProjectEpoch: expectedProjectEpoch,
        expectedRootPath: expectedRootPath,
        undoMode: undoMode,
        undoGroupID: undoGroupID,
        selectionBefore: selectionBefore,
        selectionAfter: selectionAfter,
      );
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _keepRenamePosition(MPProjectUndoGroup group, String path) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase._keepRenamePosition',
    );
    try {
      return super._keepRenamePosition(group, path);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void passOverFileRenames(String filePath) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.passOverFileRenames',
    );
    try {
      return super.passOverFileRenames(filePath);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  Map<String, MPTextUndoResult> _applyFileRenameUndo(
    MPProjectUndoGroup group, {
    required ({String newPath, String oldPath}) rename,
    required _THFileRenameOutcome outcome,
    required bool redo,
  }) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase._applyFileRenameUndo',
    );
    try {
      return super._applyFileRenameUndo(
        group,
        rename: rename,
        outcome: outcome,
        redo: redo,
      );
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void splitUndoGroup(MPProjectUndoGroup group) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.splitUndoGroup',
    );
    try {
      return super.splitUndoGroup(group);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _applyFileRename({
    required String path,
    required THFileRenamePlan plan,
    required _THFileRenameOutcome outcome,
  }) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase._applyFileRename',
    );
    try {
      return super._applyFileRename(path: path, plan: plan, outcome: outcome);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void applyFileMove({
    required String oldPath,
    required String newPath,
    required THProjectLoadResult result,
    required Map<String, THProjectContentOverride> overrides,
  }) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.applyFileMove',
    );
    try {
      return super.applyFileMove(
        oldPath: oldPath,
        newPath: newPath,
        result: result,
        overrides: overrides,
      );
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void selectNode(String nodeId) {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.selectNode',
    );
    try {
      return super.selectNode(nodeId);
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearSelection() {
    final _$actionInfo = _$THProjectControllerBaseActionController.startAction(
      name: 'THProjectControllerBase.clearSelection',
    );
    try {
      return super.clearSelection();
    } finally {
      _$THProjectControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
rootConfigPath: ${rootConfigPath},
projectRootNode: ${projectRootNode},
isParsing: ${isParsing},
projectErrors: ${projectErrors},
activeSelectedNodeId: ${activeSelectedNodeId},
fileContentsCache: ${fileContentsCache},
dirtyFilePaths: ${dirtyFilePaths},
compilerErrors: ${compilerErrors},
allDiagnostics: ${allDiagnostics},
hasUnsavedChanges: ${hasUnsavedChanges}
    ''';
  }
}
