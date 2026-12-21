// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/parts/th_part.dart';
import 'package:mapiah/src/exceptions/th_convert_from_string_exception.dart';

class THDoublePart extends THPart {
  late final double _value;
  late final int _decimalPositions;

  /// Enable double part hash debug output when true.
  static bool enableDoublePartHashDebug = false;

  THDoublePart({required double value, int? decimalPositions})
    : _value = value {
    this.decimalPositions =
        decimalPositions ?? MPNumericAux.getMinimumNumberOfDecimals(value);
  }

  THDoublePart.fromString({required String valueString}) {
    fromString(valueString);
  }

  @override
  THPartType get type => THPartType.double;

  @override
  Map<String, dynamic> toMap() {
    return {
      'partType': type.name,
      'value': _value,
      'decimalPositions': _decimalPositions,
    };
  }

  factory THDoublePart.fromMap(Map<String, dynamic> map) {
    return THDoublePart(
      value: map['value'],
      decimalPositions: map['decimalPositions'],
    );
  }

  factory THDoublePart.fromJson(String jsonString) {
    return THDoublePart.fromMap(jsonDecode(jsonString));
  }

  @override
  THDoublePart copyWith({double? value, int? decimalPositions}) {
    return THDoublePart(
      value: value ?? _value,
      decimalPositions: decimalPositions ?? _decimalPositions,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is THDoublePart &&
        other._value == _value &&
        other._decimalPositions == _decimalPositions;
  }

  @override
  int get hashCode {
    final int h = Object.hash(_value, _decimalPositions);

    if (kDebugMode && THDoublePart.enableDoublePartHashDebug) {
      debugPrint('[DOUBLE PART HASH] hash=$h details=${debugHashString()}');
    }

    return h;
  }

  /// Return a map of the fields used to compute `hashCode` so tests and
  /// debugging helpers can inspect and compare them.
  Map<String, dynamic> debugHashDetails() {
    return {
      'type': type.name,
      'value': _value,
      'decimalPositions': _decimalPositions,
    };
  }

  /// Human-friendly debug string describing the hash inputs.
  String debugHashString() =>
      debugHashDetails().entries.map((e) => '${e.key}=${e.value}').join(', ');

  set decimalPositions(int decimalPositions) {
    if (decimalPositions < 0) {
      decimalPositions = 0;
    } else if (decimalPositions > mpMaxDecimalPositions) {
      decimalPositions = mpMaxDecimalPositions;
    }

    _decimalPositions = decimalPositions;
  }

  double get value {
    return _value;
  }

  int get decimalPositions {
    return _decimalPositions;
  }

  void fromString(String valueString) {
    valueString = valueString.trim();

    final double? doubleValue = double.tryParse(valueString);

    if (doubleValue == null) {
      throw THConvertFromStringException('THDoublePart', valueString);
    }
    _value = doubleValue;
    decimalPositions = _decimalPositionsOf(valueString);
  }

  static final RegExp _numberPartsRegExp = RegExp(
    r'^[+-]?\d*(?:\.(\d*))?(?:[eE]([+-]?\d+))?$',
  );

  /// The decimal positions [valueString] needs written without an exponent:
  /// its digits after the decimal separator, less its exponent, as `1.5e-2`
  /// is `0.015`. The setter of [decimalPositions] keeps it in range.
  static int _decimalPositionsOf(String valueString) {
    final RegExpMatch? match = _numberPartsRegExp.firstMatch(valueString);

    if (match == null) {
      return 0;
    }

    final int fractionDigits = match.group(1)?.length ?? 0;
    final int exponent = int.parse(match.group(2) ?? '0');

    return fractionDigits - exponent;
  }

  void fromValue(double value, int decimalPositions) {
    _value = value;
    _decimalPositions = decimalPositions;
  }

  @override
  String toString() {
    return MPNumericAux.doubleToString(_value, _decimalPositions);
  }
}
