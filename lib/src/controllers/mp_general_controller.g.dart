// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_general_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPGeneralController on MPGeneralControllerBase, Store {
  Computed<List<String>>? _$allOpenFilesComputed;

  @override
  List<String> get allOpenFiles =>
      (_$allOpenFilesComputed ??= Computed<List<String>>(
        () => super.allOpenFiles,
        name: 'MPGeneralControllerBase.allOpenFiles',
      )).value;
  Computed<bool>? _$hasClipboardContentComputed;

  @override
  bool get hasClipboardContent =>
      (_$hasClipboardContentComputed ??= Computed<bool>(
        () => super.hasClipboardContent,
        name: 'MPGeneralControllerBase.hasClipboardContent',
      )).value;

  late final _$_windowsAtom = Atom(
    name: 'MPGeneralControllerBase._windows',
    context: context,
  );

  ObservableList<MPWorkspaceWindowController> get windows {
    _$_windowsAtom.reportRead();
    return super._windows;
  }

  @override
  ObservableList<MPWorkspaceWindowController> get _windows => windows;

  bool __windowsIsInitialized = false;

  @override
  set _windows(ObservableList<MPWorkspaceWindowController> value) {
    _$_windowsAtom.reportWrite(
      value,
      __windowsIsInitialized ? super._windows : null,
      () {
        super._windows = value;
        __windowsIsInitialized = true;
      },
      equals: __windowsIsInitialized ? null : observableAlwaysNotEqual,
    );
  }

  late final _$_activeWindowAtom = Atom(
    name: 'MPGeneralControllerBase._activeWindow',
    context: context,
  );

  MPWorkspaceWindowController get activeWindow {
    _$_activeWindowAtom.reportRead();
    return super._activeWindow;
  }

  @override
  MPWorkspaceWindowController get _activeWindow => activeWindow;

  bool __activeWindowIsInitialized = false;

  @override
  set _activeWindow(MPWorkspaceWindowController value) {
    _$_activeWindowAtom.reportWrite(
      value,
      __activeWindowIsInitialized ? super._activeWindow : null,
      () {
        super._activeWindow = value;
        __activeWindowIsInitialized = true;
      },
      equals: __activeWindowIsInitialized ? null : observableAlwaysNotEqual,
    );
  }

  late final _$_th2ControllersRevisionAtom = Atom(
    name: 'MPGeneralControllerBase._th2ControllersRevision',
    context: context,
  );

  int get th2ControllersRevision {
    _$_th2ControllersRevisionAtom.reportRead();
    return super._th2ControllersRevision;
  }

  @override
  int get _th2ControllersRevision => th2ControllersRevision;

  @override
  set _th2ControllersRevision(int value) {
    _$_th2ControllersRevisionAtom.reportWrite(
      value,
      super._th2ControllersRevision,
      () {
        super._th2ControllersRevision = value;
      },
    );
  }

  late final _$_textEditorControllersRevisionAtom = Atom(
    name: 'MPGeneralControllerBase._textEditorControllersRevision',
    context: context,
  );

  int get textEditorControllersRevision {
    _$_textEditorControllersRevisionAtom.reportRead();
    return super._textEditorControllersRevision;
  }

  @override
  int get _textEditorControllersRevision => textEditorControllersRevision;

  @override
  set _textEditorControllersRevision(int value) {
    _$_textEditorControllersRevisionAtom.reportWrite(
      value,
      super._textEditorControllersRevision,
      () {
        super._textEditorControllersRevision = value;
      },
    );
  }

  late final _$_clipboardAtom = Atom(
    name: 'MPGeneralControllerBase._clipboard',
    context: context,
  );

  List<MPCopyElementWithChildren>? get clipboard {
    _$_clipboardAtom.reportRead();
    return super._clipboard;
  }

  @override
  List<MPCopyElementWithChildren>? get _clipboard => clipboard;

  @override
  set _clipboard(List<MPCopyElementWithChildren>? value) {
    _$_clipboardAtom.reportWrite(value, super._clipboard, () {
      super._clipboard = value;
    });
  }

  late final _$MPGeneralControllerBaseActionController = ActionController(
    name: 'MPGeneralControllerBase',
    context: context,
  );

  @override
  MPWorkspaceWindowController addWorkspaceWindow({
    MPWorkspaceWindowController? sourceWindow,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.addWorkspaceWindow',
    );
    try {
      return super.addWorkspaceWindow(sourceWindow: sourceWindow);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _removeWorkspaceWindow(MPWorkspaceWindowController window) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase._removeWorkspaceWindow',
    );
    try {
      return super._removeWorkspaceWindow(window);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setActiveWindow(MPWorkspaceWindowController window) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.setActiveWindow',
    );
    try {
      return super.setActiveWindow(window);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _bumpTH2ControllersRevision() {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase._bumpTH2ControllersRevision',
    );
    try {
      return super._bumpTH2ControllersRevision();
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _bumpTextEditorControllersRevision() {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase._bumpTextEditorControllersRevision',
    );
    try {
      return super._bumpTextEditorControllersRevision();
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void addFileTab(String filename, {MPWorkspaceWindowController? window}) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.addFileTab',
    );
    try {
      return super.addFileTab(filename, window: window);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeFileTab({required String filename}) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.removeFileTab',
    );
    try {
      return super.removeFileTab(filename: filename);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setActiveTab(int index, {MPWorkspaceWindowController? window}) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.setActiveTab',
    );
    try {
      return super.setActiveTab(index, window: window);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void moveFileTab({
    required String filename,
    required MPWorkspaceWindowController targetWindow,
    int? targetIndex,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.moveFileTab',
    );
    try {
      return super.moveFileTab(
        filename: filename,
        targetWindow: targetWindow,
        targetIndex: targetIndex,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reorderFileTabs(
    List<String> newOrder, {
    MPWorkspaceWindowController? window,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.reorderFileTabs',
    );
    try {
      return super.reorderFileTabs(newOrder, window: window);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setClipboard(List<MPCopyElementWithChildren>? copyResult) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.setClipboard',
    );
    try {
      return super.setClipboard(copyResult);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.reset',
    );
    try {
      return super.reset();
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void closeProjectFileTabs(Iterable<String> canonicalPaths) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.closeProjectFileTabs',
    );
    try {
      return super.closeProjectFileTabs(canonicalPaths);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  TH2FileEditController getTH2FileEditController({
    required String filename,
    Uint8List? fileBytes,
    bool forceNewController = false,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.getTH2FileEditController',
    );
    try {
      return super.getTH2FileEditController(
        filename: filename,
        fileBytes: fileBytes,
        forceNewController: forceNewController,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  TH2FileEditController _replaceTH2ControllerForReload(
    String normalizedFilename,
  ) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase._replaceTH2ControllerForReload',
    );
    try {
      return super._replaceTH2ControllerForReload(normalizedFilename);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  TH2FileEditController getTH2FileEditControllerForNewFile({
    required String scrapTHID,
    required List<THCommandOption> scrapOptions,
    required String encoding,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.getTH2FileEditControllerForNewFile',
    );
    try {
      return super.getTH2FileEditControllerForNewFile(
        scrapTHID: scrapTHID,
        scrapOptions: scrapOptions,
        encoding: encoding,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void moveFileInControllers({
    required String oldPath,
    required String newPath,
    required String oldRootPath,
    required String newRootPath,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.moveFileInControllers',
    );
    try {
      return super.moveFileInControllers(
        oldPath: oldPath,
        newPath: newPath,
        oldRootPath: oldRootPath,
        newRootPath: newRootPath,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void moveProjectRootInControllers({
    required String oldRootPath,
    required String newRootPath,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.moveProjectRootInControllers',
    );
    try {
      return super.moveProjectRootInControllers(
        oldRootPath: oldRootPath,
        newRootPath: newRootPath,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void renameFileController({
    required String oldFilename,
    required String newFilename,
  }) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.renameFileController',
    );
    try {
      return super.renameFileController(
        oldFilename: oldFilename,
        newFilename: newFilename,
      );
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeFileController({required String filename}) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.removeFileController',
    );
    try {
      return super.removeFileController(filename: filename);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void disposeTablessTH2Controllers(Iterable<String> canonicalPaths) {
    final _$actionInfo = _$MPGeneralControllerBaseActionController.startAction(
      name: 'MPGeneralControllerBase.disposeTablessTH2Controllers',
    );
    try {
      return super.disposeTablessTH2Controllers(canonicalPaths);
    } finally {
      _$MPGeneralControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
allOpenFiles: ${allOpenFiles},
hasClipboardContent: ${hasClipboardContent}
    ''';
  }
}
