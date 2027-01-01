// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_find_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPFindController on MPFindControllerBase, Store {
  Computed<List<TextRange>>? _$findMatchesComputed;

  @override
  List<TextRange> get findMatches =>
      (_$findMatchesComputed ??= Computed<List<TextRange>>(
        () => super.findMatches,
        name: 'MPFindControllerBase.findMatches',
      )).value;

  late final _$findQueryAtom = Atom(
    name: 'MPFindControllerBase.findQuery',
    context: context,
  );

  @override
  String get findQuery {
    _$findQueryAtom.reportRead();
    return super.findQuery;
  }

  @override
  set findQuery(String value) {
    _$findQueryAtom.reportWrite(value, super.findQuery, () {
      super.findQuery = value;
    });
  }

  late final _$findCaseSensitiveAtom = Atom(
    name: 'MPFindControllerBase.findCaseSensitive',
    context: context,
  );

  @override
  bool get findCaseSensitive {
    _$findCaseSensitiveAtom.reportRead();
    return super.findCaseSensitive;
  }

  @override
  set findCaseSensitive(bool value) {
    _$findCaseSensitiveAtom.reportWrite(value, super.findCaseSensitive, () {
      super.findCaseSensitive = value;
    });
  }

  late final _$isFindBarVisibleAtom = Atom(
    name: 'MPFindControllerBase.isFindBarVisible',
    context: context,
  );

  @override
  bool get isFindBarVisible {
    _$isFindBarVisibleAtom.reportRead();
    return super.isFindBarVisible;
  }

  @override
  set isFindBarVisible(bool value) {
    _$isFindBarVisibleAtom.reportWrite(value, super.isFindBarVisible, () {
      super.isFindBarVisible = value;
    });
  }

  late final _$activeMatchIndexAtom = Atom(
    name: 'MPFindControllerBase.activeMatchIndex',
    context: context,
  );

  @override
  int? get activeMatchIndex {
    _$activeMatchIndexAtom.reportRead();
    return super.activeMatchIndex;
  }

  @override
  set activeMatchIndex(int? value) {
    _$activeMatchIndexAtom.reportWrite(value, super.activeMatchIndex, () {
      super.activeMatchIndex = value;
    });
  }

  late final _$findQueryRevisionAtom = Atom(
    name: 'MPFindControllerBase.findQueryRevision',
    context: context,
  );

  @override
  int get findQueryRevision {
    _$findQueryRevisionAtom.reportRead();
    return super.findQueryRevision;
  }

  @override
  set findQueryRevision(int value) {
    _$findQueryRevisionAtom.reportWrite(value, super.findQueryRevision, () {
      super.findQueryRevision = value;
    });
  }

  late final _$MPFindControllerBaseActionController = ActionController(
    name: 'MPFindControllerBase',
    context: context,
  );

  @override
  void openFindBar() {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.openFindBar',
    );
    try {
      return super.openFindBar();
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void closeFindBar() {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.closeFindBar',
    );
    try {
      return super.closeFindBar();
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFindQuery(String query) {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.setFindQuery',
    );
    try {
      return super.setFindQuery(query);
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setFindCaseSensitive(bool value) {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.setFindCaseSensitive',
    );
    try {
      return super.setFindCaseSensitive(value);
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void findNext() {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.findNext',
    );
    try {
      return super.findNext();
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void findPrevious() {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.findPrevious',
    );
    try {
      return super.findPrevious();
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clampActiveMatchIndex() {
    final _$actionInfo = _$MPFindControllerBaseActionController.startAction(
      name: 'MPFindControllerBase.clampActiveMatchIndex',
    );
    try {
      return super.clampActiveMatchIndex();
    } finally {
      _$MPFindControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
findQuery: ${findQuery},
findCaseSensitive: ${findCaseSensitive},
isFindBarVisible: ${isFindBarVisible},
activeMatchIndex: ${activeMatchIndex},
findQueryRevision: ${findQueryRevision},
findMatches: ${findMatches}
    ''';
  }
}
