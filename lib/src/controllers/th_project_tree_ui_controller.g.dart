// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'th_project_tree_ui_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$THProjectTreeUIController on THProjectTreeUIControllerBase, Store {
  late final _$expandedNodeIdsAtom = Atom(
    name: 'THProjectTreeUIControllerBase.expandedNodeIds',
    context: context,
  );

  @override
  ObservableSet<String> get expandedNodeIds {
    _$expandedNodeIdsAtom.reportRead();
    return super.expandedNodeIds;
  }

  @override
  set expandedNodeIds(ObservableSet<String> value) {
    _$expandedNodeIdsAtom.reportWrite(value, super.expandedNodeIds, () {
      super.expandedNodeIds = value;
    });
  }

  late final _$expandedStandaloneTH2FileIdsAtom = Atom(
    name: 'THProjectTreeUIControllerBase.expandedStandaloneTH2FileIds',
    context: context,
  );

  @override
  ObservableSet<String> get expandedStandaloneTH2FileIds {
    _$expandedStandaloneTH2FileIdsAtom.reportRead();
    return super.expandedStandaloneTH2FileIds;
  }

  @override
  set expandedStandaloneTH2FileIds(ObservableSet<String> value) {
    _$expandedStandaloneTH2FileIdsAtom.reportWrite(
      value,
      super.expandedStandaloneTH2FileIds,
      () {
        super.expandedStandaloneTH2FileIds = value;
      },
    );
  }

  late final _$expandedTH2ScrapIdsAtom = Atom(
    name: 'THProjectTreeUIControllerBase.expandedTH2ScrapIds',
    context: context,
  );

  @override
  ObservableSet<String> get expandedTH2ScrapIds {
    _$expandedTH2ScrapIdsAtom.reportRead();
    return super.expandedTH2ScrapIds;
  }

  @override
  set expandedTH2ScrapIds(ObservableSet<String> value) {
    _$expandedTH2ScrapIdsAtom.reportWrite(value, super.expandedTH2ScrapIds, () {
      super.expandedTH2ScrapIds = value;
    });
  }

  late final _$filterTextAtom = Atom(
    name: 'THProjectTreeUIControllerBase.filterText',
    context: context,
  );

  @override
  String get filterText {
    _$filterTextAtom.reportRead();
    return super.filterText;
  }

  @override
  set filterText(String value) {
    _$filterTextAtom.reportWrite(value, super.filterText, () {
      super.filterText = value;
    });
  }

  late final _$isSidebarCollapsedAtom = Atom(
    name: 'THProjectTreeUIControllerBase.isSidebarCollapsed',
    context: context,
  );

  @override
  bool get isSidebarCollapsed {
    _$isSidebarCollapsedAtom.reportRead();
    return super.isSidebarCollapsed;
  }

  @override
  set isSidebarCollapsed(bool value) {
    _$isSidebarCollapsedAtom.reportWrite(value, super.isSidebarCollapsed, () {
      super.isSidebarCollapsed = value;
    });
  }

  late final _$sidebarModeAtom = Atom(
    name: 'THProjectTreeUIControllerBase.sidebarMode',
    context: context,
  );

  @override
  THProjectSidebarMode get sidebarMode {
    _$sidebarModeAtom.reportRead();
    return super.sidebarMode;
  }

  @override
  set sidebarMode(THProjectSidebarMode value) {
    _$sidebarModeAtom.reportWrite(value, super.sidebarMode, () {
      super.sidebarMode = value;
    });
  }

  late final _$projectSearchFocusRequestGenerationAtom = Atom(
    name: 'THProjectTreeUIControllerBase.projectSearchFocusRequestGeneration',
    context: context,
  );

  @override
  int get projectSearchFocusRequestGeneration {
    _$projectSearchFocusRequestGenerationAtom.reportRead();
    return super.projectSearchFocusRequestGeneration;
  }

  @override
  set projectSearchFocusRequestGeneration(int value) {
    _$projectSearchFocusRequestGenerationAtom.reportWrite(
      value,
      super.projectSearchFocusRequestGeneration,
      () {
        super.projectSearchFocusRequestGeneration = value;
      },
    );
  }

  late final _$sidebarWidthAtom = Atom(
    name: 'THProjectTreeUIControllerBase.sidebarWidth',
    context: context,
  );

  @override
  double get sidebarWidth {
    _$sidebarWidthAtom.reportRead();
    return super.sidebarWidth;
  }

  @override
  set sidebarWidth(double value) {
    _$sidebarWidthAtom.reportWrite(value, super.sidebarWidth, () {
      super.sidebarWidth = value;
    });
  }

  late final _$missingFileNoticeAtom = Atom(
    name: 'THProjectTreeUIControllerBase.missingFileNotice',
    context: context,
  );

  @override
  THMissingFileNode? get missingFileNotice {
    _$missingFileNoticeAtom.reportRead();
    return super.missingFileNotice;
  }

  @override
  set missingFileNotice(THMissingFileNode? value) {
    _$missingFileNoticeAtom.reportWrite(value, super.missingFileNotice, () {
      super.missingFileNotice = value;
    });
  }

  late final _$treeRevealRequestAtom = Atom(
    name: 'THProjectTreeUIControllerBase.treeRevealRequest',
    context: context,
  );

  @override
  THProjectTreeRevealRequest? get treeRevealRequest {
    _$treeRevealRequestAtom.reportRead();
    return super.treeRevealRequest;
  }

  @override
  set treeRevealRequest(THProjectTreeRevealRequest? value) {
    _$treeRevealRequestAtom.reportWrite(value, super.treeRevealRequest, () {
      super.treeRevealRequest = value;
    });
  }

  late final _$THProjectTreeUIControllerBaseActionController = ActionController(
    name: 'THProjectTreeUIControllerBase',
    context: context,
  );

  @override
  void revealTH2Selection(String th2FilePath) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.revealTH2Selection');
    try {
      return super.revealTH2Selection(th2FilePath);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showMissingFileNotice(THMissingFileNode node) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase.showMissingFileNotice',
        );
    try {
      return super.showMissingFileNotice(node);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void dismissMissingFileNotice() {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase.dismissMissingFileNotice',
        );
    try {
      return super.dismissMissingFileNotice();
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleExpanded(String nodeId) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.toggleExpanded');
    try {
      return super.toggleExpanded(nodeId);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void expand(String nodeId) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.expand');
    try {
      return super.expand(nodeId);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void collapse(String nodeId) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.collapse');
    try {
      return super.collapse(nodeId);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void toggleTH2ScrapCollapsed(String scrapRowId) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase.toggleTH2ScrapCollapsed',
        );
    try {
      return super.toggleTH2ScrapCollapsed(scrapRowId);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void expandAncestorsOf(THProjectNode node) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.expandAncestorsOf');
    try {
      return super.expandAncestorsOf(node);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFilterText(String text) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.setFilterText');
    try {
      return super.setFilterText(text);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showProjectSearch() {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.showProjectSearch');
    try {
      return super.showProjectSearch();
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showTree() {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.showTree');
    try {
      return super.showTree();
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSidebarCollapsed(bool collapsed) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.setSidebarCollapsed');
    try {
      return super.setSidebarCollapsed(collapsed);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setSidebarWidth(double width) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.setSidebarWidth');
    try {
      return super.setSidebarWidth(width);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeStandaloneFile(String tabKey) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase.removeStandaloneFile',
        );
    try {
      return super.removeStandaloneFile(tabKey);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removeExpandedScrapsForFile(String tabKey) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase.removeExpandedScrapsForFile',
        );
    try {
      return super.removeExpandedScrapsForFile(tabKey);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void renameFileRows(
    String oldKey,
    String newKey,
    String? oldProjectId,
    String? newProjectId,
  ) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.renameFileRows');
    try {
      return super.renameFileRows(oldKey, newKey, oldProjectId, newProjectId);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _handleProjectRootChanged(THProjectFileNode? root) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase._handleProjectRootChanged',
        );
    try {
      return super._handleProjectRootChanged(root);
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
expandedNodeIds: ${expandedNodeIds},
expandedStandaloneTH2FileIds: ${expandedStandaloneTH2FileIds},
expandedTH2ScrapIds: ${expandedTH2ScrapIds},
filterText: ${filterText},
isSidebarCollapsed: ${isSidebarCollapsed},
sidebarMode: ${sidebarMode},
projectSearchFocusRequestGeneration: ${projectSearchFocusRequestGeneration},
sidebarWidth: ${sidebarWidth},
missingFileNotice: ${missingFileNotice},
treeRevealRequest: ${treeRevealRequest}
    ''';
  }
}
