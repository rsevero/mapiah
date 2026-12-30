// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'th_text_editor_find_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$THTextEditorFindController on THTextEditorFindControllerBase, Store {
  late final _$replaceQueryAtom = Atom(
    name: 'THTextEditorFindControllerBase.replaceQuery',
    context: context,
  );

  @override
  String get replaceQuery {
    _$replaceQueryAtom.reportRead();
    return super.replaceQuery;
  }

  @override
  set replaceQuery(String value) {
    _$replaceQueryAtom.reportWrite(value, super.replaceQuery, () {
      super.replaceQuery = value;
    });
  }

  late final _$THTextEditorFindControllerBaseActionController =
      ActionController(
        name: 'THTextEditorFindControllerBase',
        context: context,
      );

  @override
  void closeFindBar() {
    final _$actionInfo = _$THTextEditorFindControllerBaseActionController
        .startAction(name: 'THTextEditorFindControllerBase.closeFindBar');
    try {
      return super.closeFindBar();
    } finally {
      _$THTextEditorFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setReplaceQuery(String query) {
    final _$actionInfo = _$THTextEditorFindControllerBaseActionController
        .startAction(name: 'THTextEditorFindControllerBase.setReplaceQuery');
    try {
      return super.setReplaceQuery(query);
    } finally {
      _$THTextEditorFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void replaceActiveMatch() {
    final _$actionInfo = _$THTextEditorFindControllerBaseActionController
        .startAction(name: 'THTextEditorFindControllerBase.replaceActiveMatch');
    try {
      return super.replaceActiveMatch();
    } finally {
      _$THTextEditorFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void replaceAllMatches() {
    final _$actionInfo = _$THTextEditorFindControllerBaseActionController
        .startAction(name: 'THTextEditorFindControllerBase.replaceAllMatches');
    try {
      return super.replaceAllMatches();
    } finally {
      _$THTextEditorFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void reset() {
    final _$actionInfo = _$THTextEditorFindControllerBaseActionController
        .startAction(name: 'THTextEditorFindControllerBase.reset');
    try {
      return super.reset();
    } finally {
      _$THTextEditorFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
replaceQuery: ${replaceQuery}
    ''';
  }
}
