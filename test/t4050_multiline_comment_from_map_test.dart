// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

import 'th_test_aux.dart';

/// A `comment` … `endcomment` block survives a map round trip:
/// `THElement.fromMap` rebuilt the block as its content element, which has
/// no `content` in the block's map, so leaving text mode crashed for any
/// `.th2` file with a comment block.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  for (final String fixture in <String>[
    'th_file_parser-00110-comment_block.th2',
    'th_file_parser-00111-comment_block_complex.th2',
  ]) {
    test('$fixture survives toMap and fromMap', () async {
      locator.mpGeneralController.reset();

      final (TH2File file, bool isSuccessful, _) = await TH2FileParser().parse(
        THTestAux.testPath(fixture),
      );

      expect(isSuccessful, isTrue);

      final THMultiLineComment block = file.elements.values
          .whereType<THMultiLineComment>()
          .first;
      final THElement rebuilt = THElement.fromMap(block.toMap());

      expect(rebuilt, isA<THMultiLineComment>());
      expect(rebuilt, block);

      final TH2File copy = TH2File.fromMap(file.toMap());

      expect(TH2FileWriter().serialize(copy), TH2FileWriter().serialize(file));
    });
  }
}
