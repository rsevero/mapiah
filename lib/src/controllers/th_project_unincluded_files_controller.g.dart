// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'th_project_unincluded_files_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$THProjectUnincludedFilesController
    on THProjectUnincludedFilesControllerBase, Store {
  late final _$pathsAtom = Atom(
    name: 'THProjectUnincludedFilesControllerBase.paths',
    context: context,
  );

  @override
  ObservableList<String> get paths {
    _$pathsAtom.reportRead();
    return super.paths;
  }

  @override
  set paths(ObservableList<String> value) {
    _$pathsAtom.reportWrite(value, super.paths, () {
      super.paths = value;
    });
  }

  late final _$truncatedAtom = Atom(
    name: 'THProjectUnincludedFilesControllerBase.truncated',
    context: context,
  );

  @override
  bool get truncated {
    _$truncatedAtom.reportRead();
    return super.truncated;
  }

  @override
  set truncated(bool value) {
    _$truncatedAtom.reportWrite(value, super.truncated, () {
      super.truncated = value;
    });
  }

  late final _$isSectionCollapsedAtom = Atom(
    name: 'THProjectUnincludedFilesControllerBase.isSectionCollapsed',
    context: context,
  );

  @override
  bool get isSectionCollapsed {
    _$isSectionCollapsedAtom.reportRead();
    return super.isSectionCollapsed;
  }

  @override
  set isSectionCollapsed(bool value) {
    _$isSectionCollapsedAtom.reportWrite(value, super.isSectionCollapsed, () {
      super.isSectionCollapsed = value;
    });
  }

  late final _$selectedPathsAtom = Atom(
    name: 'THProjectUnincludedFilesControllerBase.selectedPaths',
    context: context,
  );

  @override
  ObservableSet<String> get selectedPaths {
    _$selectedPathsAtom.reportRead();
    return super.selectedPaths;
  }

  @override
  set selectedPaths(ObservableSet<String> value) {
    _$selectedPathsAtom.reportWrite(value, super.selectedPaths, () {
      super.selectedPaths = value;
    });
  }

  late final _$THProjectUnincludedFilesControllerBaseActionController =
      ActionController(
        name: 'THProjectUnincludedFilesControllerBase',
        context: context,
      );

  @override
  void selectOnly(String path) {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase.selectOnly',
        );
    try {
      return super.selectOnly(path);
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void toggleSelected(String path) {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase.toggleSelected',
        );
    try {
      return super.toggleSelected(path);
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void selectRange(String path, List<String> shownPaths) {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase.selectRange',
        );
    try {
      return super.selectRange(path, shownPaths);
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void toggleSectionCollapsed() {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase.toggleSectionCollapsed',
        );
    try {
      return super.toggleSectionCollapsed();
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void forget(String path) {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase.forget',
        );
    try {
      return super.forget(path);
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void _setResult(List<String> newPaths, {required bool truncated}) {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase._setResult',
        );
    try {
      return super._setResult(newPaths, truncated: truncated);
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  void _clear() {
    final _$actionInfo =
        _$THProjectUnincludedFilesControllerBaseActionController.startAction(
          name: 'THProjectUnincludedFilesControllerBase._clear',
        );
    try {
      return super._clear();
    } finally {
      _$THProjectUnincludedFilesControllerBaseActionController.endAction(
        _$actionInfo,
      );
    }
  }

  @override
  String toString() {
    return '''
paths: ${paths},
truncated: ${truncated},
isSectionCollapsed: ${isSectionCollapsed},
selectedPaths: ${selectedPaths}
    ''';
  }
}
