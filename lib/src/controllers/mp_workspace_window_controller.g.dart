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
  String toString() {
    return '''
activeFilename: ${activeFilename}
    ''';
  }
}
