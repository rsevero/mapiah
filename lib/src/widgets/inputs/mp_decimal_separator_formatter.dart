// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';

/// Lets a field for a number with decimals accept a comma or a point as the
/// decimal separator: a comma typed or pasted becomes a point.
///
/// The field's text always has a point, which `double.tryParse` reads and
/// Therion needs in its files, also where the text is written as typed. Put
/// it before any other formatter of the field.
class MPDecimalSeparatorFormatter extends TextInputFormatter {
  static const String _comma = ',';
  static const String _point = '.';

  const MPDecimalSeparatorFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    /// The length doesn't change, so the selection stays valid.
    return newValue.text.contains(_comma)
        ? newValue.copyWith(text: newValue.text.replaceAll(_comma, _point))
        : newValue;
  }
}
