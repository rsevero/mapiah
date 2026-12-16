// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_ide_bridge_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPIDEBridgeController on MPIDEBridgeControllerBase, Store {
  late final _$_isEnabledAtom = Atom(
    name: 'MPIDEBridgeControllerBase._isEnabled',
    context: context,
  );

  bool get isEnabled {
    _$_isEnabledAtom.reportRead();
    return super._isEnabled;
  }

  @override
  bool get _isEnabled => isEnabled;

  @override
  set _isEnabled(bool value) {
    _$_isEnabledAtom.reportWrite(value, super._isEnabled, () {
      super._isEnabled = value;
    });
  }

  late final _$_isConnectedAtom = Atom(
    name: 'MPIDEBridgeControllerBase._isConnected',
    context: context,
  );

  bool get isConnected {
    _$_isConnectedAtom.reportRead();
    return super._isConnected;
  }

  @override
  bool get _isConnected => isConnected;

  @override
  set _isConnected(bool value) {
    _$_isConnectedAtom.reportWrite(value, super._isConnected, () {
      super._isConnected = value;
    });
  }

  late final _$_peerNameAtom = Atom(
    name: 'MPIDEBridgeControllerBase._peerName',
    context: context,
  );

  String? get peerName {
    _$_peerNameAtom.reportRead();
    return super._peerName;
  }

  @override
  String? get _peerName => peerName;

  @override
  set _peerName(String? value) {
    _$_peerNameAtom.reportWrite(value, super._peerName, () {
      super._peerName = value;
    });
  }

  late final _$_overlaysRevisionAtom = Atom(
    name: 'MPIDEBridgeControllerBase._overlaysRevision',
    context: context,
  );

  int get overlaysRevision {
    _$_overlaysRevisionAtom.reportRead();
    return super._overlaysRevision;
  }

  @override
  int get _overlaysRevision => overlaysRevision;

  @override
  set _overlaysRevision(int value) {
    _$_overlaysRevisionAtom.reportWrite(value, super._overlaysRevision, () {
      super._overlaysRevision = value;
    });
  }

  late final _$MPIDEBridgeControllerBaseActionController = ActionController(
    name: 'MPIDEBridgeControllerBase',
    context: context,
  );

  @override
  void _setEnabled() {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase._setEnabled');
    try {
      return super._setEnabled();
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _setConnected(String peerName) {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase._setConnected');
    try {
      return super._setConnected(peerName);
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _setDisconnected() {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase._setDisconnected');
    try {
      return super._setDisconnected();
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setOverlay(Map<String, Object?> params) {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase.setOverlay');
    try {
      return super.setOverlay(params);
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearOverlay(Map<String, Object?> params) {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase.clearOverlay');
    try {
      return super.clearOverlay(params);
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _dropOverlaysOf(String filename) {
    final _$actionInfo = _$MPIDEBridgeControllerBaseActionController
        .startAction(name: 'MPIDEBridgeControllerBase._dropOverlaysOf');
    try {
      return super._dropOverlaysOf(filename);
    } finally {
      _$MPIDEBridgeControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
