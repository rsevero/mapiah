// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_workspace_window_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPWorkspaceWindowController on MPWorkspaceWindowControllerBase, Store {
  Computed<String?>? _$activeFilenameComputed;

  @override
  String? get activeFilename => (_$activeFilenameComputed ??= Computed<String?>(
    () => super.activeFilename,
    name: 'MPWorkspaceWindowControllerBase.activeFilename',
  )).value;

  late final _$_openFileOrderAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._openFileOrder',
    context: context,
  );

  ObservableList<String> get openFileOrder {
    _$_openFileOrderAtom.reportRead();
    return super._openFileOrder;
  }

  @override
  ObservableList<String> get _openFileOrder => openFileOrder;

  @override
  set _openFileOrder(ObservableList<String> value) {
    _$_openFileOrderAtom.reportWrite(value, super._openFileOrder, () {
      super._openFileOrder = value;
    });
  }

  late final _$_activeTabIndexAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._activeTabIndex',
    context: context,
  );

  int get activeTabIndex {
    _$_activeTabIndexAtom.reportRead();
    return super._activeTabIndex;
  }

  @override
  int get _activeTabIndex => activeTabIndex;

  @override
  set _activeTabIndex(int value) {
    _$_activeTabIndexAtom.reportWrite(value, super._activeTabIndex, () {
      super._activeTabIndex = value;
    });
  }

  late final _$_focusRequestAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._focusRequest',
    context: context,
  );

  int get focusRequest {
    _$_focusRequestAtom.reportRead();
    return super._focusRequest;
  }

  @override
  int get _focusRequest => focusRequest;

  @override
  set _focusRequest(int value) {
    _$_focusRequestAtom.reportWrite(value, super._focusRequest, () {
      super._focusRequest = value;
    });
  }

  late final _$_isSidebarCollapsedAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._isSidebarCollapsed',
    context: context,
  );

  bool get isSidebarCollapsed {
    _$_isSidebarCollapsedAtom.reportRead();
    return super._isSidebarCollapsed;
  }

  @override
  bool get _isSidebarCollapsed => isSidebarCollapsed;

  @override
  set _isSidebarCollapsed(bool value) {
    _$_isSidebarCollapsedAtom.reportWrite(value, super._isSidebarCollapsed, () {
      super._isSidebarCollapsed = value;
    });
  }

  late final _$_sidebarModeAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._sidebarMode',
    context: context,
  );

  THProjectSidebarMode get sidebarMode {
    _$_sidebarModeAtom.reportRead();
    return super._sidebarMode;
  }

  @override
  THProjectSidebarMode get _sidebarMode => sidebarMode;

  @override
  set _sidebarMode(THProjectSidebarMode value) {
    _$_sidebarModeAtom.reportWrite(value, super._sidebarMode, () {
      super._sidebarMode = value;
    });
  }

  late final _$_projectSearchFocusRequestGenerationAtom = Atom(
    name:
        'MPWorkspaceWindowControllerBase._projectSearchFocusRequestGeneration',
    context: context,
  );

  int get projectSearchFocusRequestGeneration {
    _$_projectSearchFocusRequestGenerationAtom.reportRead();
    return super._projectSearchFocusRequestGeneration;
  }

  @override
  int get _projectSearchFocusRequestGeneration =>
      projectSearchFocusRequestGeneration;

  @override
  set _projectSearchFocusRequestGeneration(int value) {
    _$_projectSearchFocusRequestGenerationAtom.reportWrite(
      value,
      super._projectSearchFocusRequestGeneration,
      () {
        super._projectSearchFocusRequestGeneration = value;
      },
    );
  }

  late final _$_sidebarWidthAtom = Atom(
    name: 'MPWorkspaceWindowControllerBase._sidebarWidth',
    context: context,
  );

  double get sidebarWidth {
    _$_sidebarWidthAtom.reportRead();
    return super._sidebarWidth;
  }

  @override
  double get _sidebarWidth => sidebarWidth;

  bool __sidebarWidthIsInitialized = false;

  @override
  set _sidebarWidth(double value) {
    _$_sidebarWidthAtom.reportWrite(
      value,
      __sidebarWidthIsInitialized ? super._sidebarWidth : null,
      () {
        super._sidebarWidth = value;
        __sidebarWidthIsInitialized = true;
      },
      equals: __sidebarWidthIsInitialized ? null : observableAlwaysNotEqual,
    );
  }

  late final _$MPWorkspaceWindowControllerBaseActionController =
      ActionController(
        name: 'MPWorkspaceWindowControllerBase',
        context: context,
      );

  @override
  void insertTab(String filename, {int? index}) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.insertTab');
    try {
      return super.insertTab(filename, index: index);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  bool removeTab(String filename) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.removeTab');
    try {
      return super.removeTab(filename);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setActiveTabIndex(int index) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.setActiveTabIndex');
    try {
      return super.setActiveTabIndex(index);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setActiveFilename(String filename) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.setActiveFilename');
    try {
      return super.setActiveFilename(filename);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reorderTabs(List<String> newOrder) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.reorderTabs');
    try {
      return super.reorderTabs(newOrder);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  bool renameTab(String oldFilename, String newFilename) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.renameTab');
    try {
      return super.renameTab(oldFilename, newFilename);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void requestTabFocus() {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.requestTabFocus');
    try {
      return super.requestTabFocus();
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearTabs() {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.clearTabs');
    try {
      return super.clearTabs();
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showProjectSearch() {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.showProjectSearch');
    try {
      return super.showProjectSearch();
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showTree() {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.showTree');
    try {
      return super.showTree();
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleProjectTreeView() {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(
          name: 'MPWorkspaceWindowControllerBase.toggleProjectTreeView',
        );
    try {
      return super.toggleProjectTreeView();
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSidebarCollapsed(bool collapsed) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(
          name: 'MPWorkspaceWindowControllerBase.setSidebarCollapsed',
        );
    try {
      return super.setSidebarCollapsed(collapsed);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSidebarWidth(double width) {
    final _$actionInfo = _$MPWorkspaceWindowControllerBaseActionController
        .startAction(name: 'MPWorkspaceWindowControllerBase.setSidebarWidth');
    try {
      return super.setSidebarWidth(width);
    } finally {
      _$MPWorkspaceWindowControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
activeFilename: ${activeFilename}
    ''';
  }
}
