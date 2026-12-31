// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';

/// A `.th2` file whose reading throws an unexpected exception, as opposed to a
/// broken file, whose errors the parser reports.
class TH2UnreadableFileTestAux {
  static const String _scrapID = 'unreadable';

  static const String contents =
      'encoding utf-8\n'
      'scrap $_scrapID\n'
      'endscrap\n';

  /// Makes reading [contents] throw until the current test ends. Call it in a
  /// test or in `setUp`.
  static void install() {
    TH2FileParser.beforeCleanUpForTesting = (TH2File file) {
      if (file.hasElementByTHID(_scrapID)) {
        throw StateError('forced read failure');
      }
    };
    addTearDown(() => TH2FileParser.beforeCleanUpForTesting = null);
  }
}
