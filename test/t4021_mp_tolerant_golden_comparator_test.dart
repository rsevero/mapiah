// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'auxiliary/mp_tolerant_golden_file_comparator.dart';
import 'th_test_aux.dart';

/// Goldens that failed on macOS (Codemagic) only through anti-aliasing,
/// with the image macOS drew for each, kept in
/// `test/auxiliary/golden_platform_samples/macos/`.
const List<String> _macOSSamples = <String>[
  'therion_uis_all_area_patterns',
  'therion_uis_area_pattern_tiles',
  'therion_skbb_phase4b_area_patterns',
  'therion_aut_phase4c_line_symbols',
];

/// A PNG of [width] x [height] pixels, white except where [pixel] says
/// otherwise.
Future<Uint8List> _png({
  required int width,
  required int height,
  int Function(int x, int y)? pixel,
}) async {
  final Uint8List rgba = Uint8List(width * height * 4);

  for (int y = 0; y < height; y++) {
    for (int x = 0; x < width; x++) {
      final int i = ((y * width) + x) * 4;
      final int value = (pixel == null) ? 255 : pixel(x, y);

      rgba[i] = value;
      rgba[i + 1] = value;
      rgba[i + 2] = value;
      rgba[i + 3] = 255;
    }
  }

  final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(
    rgba,
  );
  final ui.ImageDescriptor descriptor = ui.ImageDescriptor.raw(
    buffer,
    width: width,
    height: height,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final ui.Codec codec = await descriptor.instantiateCodec();
  final ui.FrameInfo frame = await codec.getNextFrame();
  final ByteData png = (await frame.image.toByteData(
    format: ui.ImageByteFormat.png,
  ))!;

  frame.image.dispose();
  codec.dispose();
  descriptor.dispose();
  buffer.dispose();

  return png.buffer.asUint8List();
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  group('macOS anti-aliasing', () {
    for (final String name in _macOSSamples) {
      test('$name matches its golden', () async {
        final Uint8List golden = File('test/goldens/$name.png')
            .readAsBytesSync();
        final Uint8List macOS = File(
          'test/auxiliary/golden_platform_samples/macos/$name.png',
        ).readAsBytesSync();

        expect(await mpGoldenImagesMatch(macOS, golden), isTrue);
      });
    }
  });

  test('small differences in every pixel match', () async {
    final Uint8List golden = await _png(width: 100, height: 100);
    final Uint8List image = await _png(
      width: 100,
      height: 100,
      pixel: (int x, int y) => 255 - mpTolerantGoldenMaxChannelDifference,
    );

    expect(await mpGoldenImagesMatch(image, golden), isTrue);
  });

  test('a clear difference beyond the pixel budget does not match', () async {
    final Uint8List golden = await _png(width: 100, height: 100);
    // 1 pixel in 10 000 is above the 0.005% budget.
    final Uint8List image = await _png(
      width: 100,
      height: 100,
      pixel: (int x, int y) => ((x == 50) && (y == 50)) ? 0 : 255,
    );

    expect(await mpGoldenImagesMatch(image, golden), isFalse);
  });

  test('a difference just above the channel tolerance counts', () async {
    final Uint8List golden = await _png(width: 100, height: 100);
    final Uint8List image = await _png(
      width: 100,
      height: 100,
      pixel: (int x, int y) =>
          (x < 10) ? 255 - mpTolerantGoldenMaxChannelDifference - 1 : 255,
    );

    expect(await mpGoldenImagesMatch(image, golden), isFalse);
  });

  test('images of different sizes do not match', () async {
    final Uint8List golden = await _png(width: 100, height: 100);
    final Uint8List image = await _png(width: 100, height: 99);

    expect(await mpGoldenImagesMatch(image, golden), isFalse);
  });
}
