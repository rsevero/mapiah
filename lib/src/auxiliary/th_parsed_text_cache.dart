// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/mp_file_read_write/th_file_parser.dart';

/// The last `.th` texts parsed for the dialogs that write a line in a file,
/// such as _Equate stations…_ and _Join…_. They work out the line again at
/// each letter typed, while the file stays the same and parsing a big one
/// takes long.
class THParsedTextCache {
  const THParsedTextCache._();

  /// The elements of each text, the last one used last.
  static final Map<String, List<THDataElement>> _elementsByContent =
      <String, List<THDataElement>>{};

  /// How many texts were parsed.
  @visibleForTesting
  static int parseCount = 0;

  /// The elements of the `.th` text [content], only to be read: they are
  /// shared by every caller.
  static List<THDataElement> elementsOf(String content) {
    List<THDataElement>? elements = _elementsByContent.remove(content);

    if (elements == null) {
      parseCount++;
      elements = THFileParser().parseString(content).elements;
    }

    _elementsByContent[content] = elements;

    if (_elementsByContent.length > mpParsedTextCacheSize) {
      _elementsByContent.remove(_elementsByContent.keys.first);
    }

    return elements;
  }

  /// Frees the texts, as when the project closes.
  static void clear() => _elementsByContent.clear();
}
