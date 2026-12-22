// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mp_settings_controller.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$MPSettingsController on MPSettingsControllerBase, Store {
  late final _$_isTherionAvailableAtom = Atom(
    name: 'MPSettingsControllerBase._isTherionAvailable',
    context: context,
  );

  bool get isTherionAvailable {
    _$_isTherionAvailableAtom.reportRead();
    return super._isTherionAvailable;
  }

  @override
  bool get _isTherionAvailable => isTherionAvailable;

  @override
  set _isTherionAvailable(bool value) {
    _$_isTherionAvailableAtom.reportWrite(value, super._isTherionAvailable, () {
      super._isTherionAvailable = value;
    });
  }

  late final _$_therionRunFailureAtom = Atom(
    name: 'MPSettingsControllerBase._therionRunFailure',
    context: context,
  );

  MPTherionRunFailure? get therionRunFailure {
    _$_therionRunFailureAtom.reportRead();
    return super._therionRunFailure;
  }

  @override
  MPTherionRunFailure? get _therionRunFailure => therionRunFailure;

  @override
  set _therionRunFailure(MPTherionRunFailure? value) {
    _$_therionRunFailureAtom.reportWrite(value, super._therionRunFailure, () {
      super._therionRunFailure = value;
    });
  }

  late final _$MPSettingsControllerBaseActionController = ActionController(
    name: 'MPSettingsControllerBase',
    context: context,
  );

  @override
  void trigger(MPSettingID id) {
    final _$actionInfo = _$MPSettingsControllerBaseActionController.startAction(
      name: 'MPSettingsControllerBase.trigger',
    );
    try {
      return super.trigger(id);
    } finally {
      _$MPSettingsControllerBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
