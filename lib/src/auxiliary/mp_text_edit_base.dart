// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:mapiah/src/constants/mp_constants.dart';

/// The whole text of a drawing at one end of a text edit, compressed. The
/// small steps of the edit give the one of the other end.
class MPTextEditBase {
  static final GZipCodec _codec = GZipCodec(
    level: mpUndoHistoryCompressionLevel,
  );

  /// The state of the drawing it is the text of.
  final int state;

  final List<int> _compressed;

  MPTextEditBase({required this.state, required String text})
    : _compressed = _codec.encode(utf8.encode(text));

  String get text => utf8.decode(_codec.decode(_compressed));
}
