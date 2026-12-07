// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show FontLoader;
import 'package:mapiah/src/constants/mp_constants.dart';

/// The family name a test gives to Roboto, a proportional font.
const String mpTestProportionalFontFamily = 'MapiahTestProportional';

/// The family name a test gives to a second copy of the bundled
/// monospaced font, so it can be chosen like an installed font.
const String mpTestMonospaceFontFamily = 'MapiahTestMono';

/// Fonts for tests: the widget tests draw every family they don't know with
/// the square-glyph test font, so a font a test measures must be loaded.
class MPTestFontAux {
  static Future<void> loadBundledMonospaceFont() async {
    await _load(mpMonospaceFontFamily, <String>[
      'assets/fonts/NotoSansMono-Regular.ttf',
      'assets/fonts/NotoSansMono-Bold.ttf',
    ]);
  }

  /// Loads the bundled monospaced font again as
  /// [mpTestMonospaceFontFamily].
  static Future<void> loadTestMonospaceFont() async {
    await _load(mpTestMonospaceFontFamily, <String>[
      'assets/fonts/NotoSansMono-Regular.ttf',
    ]);
  }

  /// The Roboto file Flutter's SDK keeps for its own tests, or null when
  /// it can't be found.
  static String? robotoPath() {
    final String? flutterRoot = Platform.environment['FLUTTER_ROOT'];

    if (flutterRoot == null) {
      return null;
    }

    final String path =
        '$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf';

    return File(path).existsSync() ? path : null;
  }

  /// Loads Roboto as [mpTestProportionalFontFamily]; false when the SDK's
  /// copy can't be found.
  static Future<bool> loadTestProportionalFont() async {
    final String? path = robotoPath();

    if (path == null) {
      return false;
    }

    await _load(mpTestProportionalFontFamily, <String>[path]);

    return true;
  }

  static Future<void> _load(String family, List<String> files) async {
    final FontLoader loader = FontLoader(family);

    for (final String file in files) {
      final Uint8List bytes = File(file).readAsBytesSync();

      loader.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }
}
