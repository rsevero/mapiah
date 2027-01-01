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

  late final _$expandedNodeIdsByFolderAtom = Atom(
    name: 'THProjectTreeUIControllerBase.expandedNodeIdsByFolder',
    context: context,
  );

  @override
  ObservableSet<String> get expandedNodeIdsByFolder {
    _$expandedNodeIdsByFolderAtom.reportRead();
    return super.expandedNodeIdsByFolder;
  }

  @override
  set expandedNodeIdsByFolder(ObservableSet<String> value) {
    _$expandedNodeIdsByFolderAtom.reportWrite(
      value,
      super.expandedNodeIdsByFolder,
      () {
        super.expandedNodeIdsByFolder = value;
      },
    );
  }

  late final _$collapsedFolderIdsAtom = Atom(
    name: 'THProjectTreeUIControllerBase.collapsedFolderIds',
    context: context,
  );

  @override
  ObservableSet<String> get collapsedFolderIds {
    _$collapsedFolderIdsAtom.reportRead();
    return super.collapsedFolderIds;
  }

  @override
  set collapsedFolderIds(ObservableSet<String> value) {
    _$collapsedFolderIdsAtom.reportWrite(value, super.collapsedFolderIds, () {
      super.collapsedFolderIds = value;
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
  void _revealSelectedRow() {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase._revealSelectedRow');
    try {
      return super._revealSelectedRow();
    } finally {
      _$THProjectTreeUIControllerBaseActionController.endAction(_$actionInfo);
    }
  }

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
  void revealRows(List<String> rowIds) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.revealRows');
    try {
      return super.revealRows(rowIds);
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
  void _toggleTH2ScrapsExpanded({
    required TH2FileEditController controller,
    required List<int> scrapMPIDs,
  }) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(
          name: 'THProjectTreeUIControllerBase._toggleTH2ScrapsExpanded',
        );
    try {
      return super._toggleTH2ScrapsExpanded(
        controller: controller,
        scrapMPIDs: scrapMPIDs,
      );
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
  void moveFileRows(String oldPath, String newPath) {
    final _$actionInfo = _$THProjectTreeUIControllerBaseActionController
        .startAction(name: 'THProjectTreeUIControllerBase.moveFileRows');
    try {
      return super.moveFileRows(oldPath, newPath);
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
expandedNodeIdsByFolder: ${expandedNodeIdsByFolder},
collapsedFolderIds: ${collapsedFolderIds},
expandedStandaloneTH2FileIds: ${expandedStandaloneTH2FileIds},
expandedTH2ScrapIds: ${expandedTH2ScrapIds},
filterText: ${filterText},
missingFileNotice: ${missingFileNotice},
treeRevealRequest: ${treeRevealRequest}
    ''';
  }
}
