// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:mapiah/src/constants/mp_constants.dart';

/// A `TH2File.toMap()` map, whole or an end of a `TH2FileContentsPatch`,
/// compressed: as a map, it takes many times the memory.
class TH2PackedContents {
  static const String _elementsKey = 'elementByMPID';

  static final Codec<Object?, List<int>> _codec = json
      .fuse(utf8)
      .fuse(GZipCodec(level: mpUndoHistoryCompressionLevel));

  final List<int> _compressed;

  /// The keys of JSON maps are strings, so the elements are written as a
  /// list: each one has its MPID.
  TH2PackedContents(Map<String, dynamic> contents)
    : _compressed = _codec.encode(<String, dynamic>{
        ...contents,
        _elementsKey: (contents[_elementsKey] as Map<dynamic, dynamic>).values
            .toList(),
      });

  /// A new map each time.
  Map<String, dynamic> unpack() {
    final Map<String, dynamic> contents =
        _codec.decode(_compressed)! as Map<String, dynamic>;

    return contents
      ..[_elementsKey] = <int, dynamic>{
        for (final dynamic element in contents[_elementsKey] as List<dynamic>)
          (element as Map<String, dynamic>)['mpID'] as int: element,
      };
  }
}
