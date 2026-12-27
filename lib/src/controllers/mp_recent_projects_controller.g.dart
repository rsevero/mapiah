// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_recent_projects_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPRecentProjectsController on MPRecentProjectsControllerBase, Store {
  late final _$_pathsAtom = Atom(
    name: 'MPRecentProjectsControllerBase._paths',
    context: context,
  );

  ObservableList<String> get paths {
    _$_pathsAtom.reportRead();
    return super._paths;
  }

  @override
  ObservableList<String> get _paths => paths;

  @override
  set _paths(ObservableList<String> value) {
    _$_pathsAtom.reportWrite(value, super._paths, () {
      super._paths = value;
    });
  }

  late final _$MPRecentProjectsControllerBaseActionController =
      ActionController(
        name: 'MPRecentProjectsControllerBase',
        context: context,
      );

  @override
  void recordOpened(String canonicalPath) {
    final _$actionInfo = _$MPRecentProjectsControllerBaseActionController
        .startAction(name: 'MPRecentProjectsControllerBase.recordOpened');
    try {
      return super.recordOpened(canonicalPath);
    } finally {
      _$MPRecentProjectsControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void moveFile(String oldPath, String newPath) {
    final _$actionInfo = _$MPRecentProjectsControllerBaseActionController
        .startAction(name: 'MPRecentProjectsControllerBase.moveFile');
    try {
      return super.moveFile(oldPath, newPath);
    } finally {
      _$MPRecentProjectsControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void trimToCount() {
    final _$actionInfo = _$MPRecentProjectsControllerBaseActionController
        .startAction(name: 'MPRecentProjectsControllerBase.trimToCount');
    try {
      return super.trimToCount();
    } finally {
      _$MPRecentProjectsControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clear() {
    final _$actionInfo = _$MPRecentProjectsControllerBaseActionController
        .startAction(name: 'MPRecentProjectsControllerBase.clear');
    try {
      return super.clear();
    } finally {
      _$MPRecentProjectsControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
