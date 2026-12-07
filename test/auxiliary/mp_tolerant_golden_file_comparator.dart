// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The largest difference, in any RGBA channel (0–255), between a pixel and
/// the golden's that still counts as the same pixel. The goldens are made on
/// Linux; on macOS the anti-aliasing of strokes, curves and image-shader
/// patterns differs along their edges: in the Codemagic run that failed,
/// 1.3% of the pixels of a UIS area pattern golden differed, by at most 3,
/// and the largest difference in any golden was 58, in 14 pixels of the AUT
/// line golden. 32 is far below what can be seen.
const int mpTolerantGoldenMaxChannelDifference = 32;

/// The largest share of pixels that may differ by more than
/// [mpTolerantGoldenMaxChannelDifference]: 0.005%, 5 pixels per 100 000.
/// Covers the few anti-aliased pixels that differ more (14 of 409 600,
/// 0.0034%, in the AUT line golden on macOS).
const double mpTolerantGoldenMaxDifferentPixelsRatio = 0.00005;

/// Whether the PNG [imageBytes] matches the golden PNG [goldenBytes]: same
/// size, and at most [maxDifferentPixelsRatio] of the pixels differ from
/// the golden's by more than [maxChannelDifference] in any channel.
Future<bool> mpGoldenImagesMatch(
  Uint8List imageBytes,
  Uint8List goldenBytes, {
  double maxDifferentPixelsRatio = mpTolerantGoldenMaxDifferentPixelsRatio,
  int maxChannelDifference = mpTolerantGoldenMaxChannelDifference,
}) async {
  final ui.Image image = await _decode(imageBytes);
  final ui.Image golden = await _decode(goldenBytes);

  try {
    if ((image.width != golden.width) || (image.height != golden.height)) {
      return false;
    }

    final ByteData imagePixels = (await image.toByteData())!;
    final ByteData goldenPixels = (await golden.toByteData())!;
    final int pixelCount = image.width * image.height;
    int differentPixels = 0;

    for (int i = 0; i < imagePixels.lengthInBytes; i += 4) {
      for (int channel = 0; channel < 4; channel++) {
        final int difference =
            (imagePixels.getUint8(i + channel) -
                    goldenPixels.getUint8(i + channel))
                .abs();

        if (difference > maxChannelDifference) {
          differentPixels++;
          break;
        }
      }
    }

    return differentPixels <= (pixelCount * maxDifferentPixelsRatio);
  } finally {
    image.dispose();
    golden.dispose();
  }
}

Future<ui.Image> _decode(Uint8List bytes) async {
  final ui.Codec codec = await ui.instantiateImageCodec(bytes);
  final ui.FrameInfo frame = await codec.getNextFrame();

  codec.dispose();

  return frame.image;
}

/// A golden comparator that accepts the platform anti-aliasing differences
/// [mpGoldenImagesMatch] allows instead of requiring an exact match, so the
/// goldens pass on every platform, not only on Linux, where they are made.
class MPTolerantGoldenFileComparator extends LocalFileComparator {
  final double maxDifferentPixelsRatio;

  MPTolerantGoldenFileComparator(
    super.testFile, {
    this.maxDifferentPixelsRatio = mpTolerantGoldenMaxDifferentPixelsRatio,
  });

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final Uint8List goldenBytes = Uint8List.fromList(
      await getGoldenBytes(golden),
    );

    if (await mpGoldenImagesMatch(
      imageBytes,
      goldenBytes,
      maxDifferentPixelsRatio: maxDifferentPixelsRatio,
    )) {
      return true;
    }

    final ComparisonResult result = await GoldenFileComparator.compareLists(
      imageBytes,
      goldenBytes,
    );
    final String error = await generateFailureOutput(result, golden, basedir);

    result.dispose();

    throw FlutterError(error);
  }
}

/// Uses an [MPTolerantGoldenFileComparator] for the goldens of the enclosing
/// group, or of the whole file when called in `main`. [testFileName] is the
/// test file's name, as the default comparator resolves golden paths from
/// it.
void useMPTolerantGoldenFileComparator(
  String testFileName, {
  double maxDifferentPixelsRatio = mpTolerantGoldenMaxDifferentPixelsRatio,
}) {
  late GoldenFileComparator previousComparator;

  setUpAll(() {
    previousComparator = goldenFileComparator;
    goldenFileComparator = MPTolerantGoldenFileComparator(
      (previousComparator as LocalFileComparator).basedir.resolve(testFileName),
      maxDifferentPixelsRatio: maxDifferentPixelsRatio,
    );
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });
}
