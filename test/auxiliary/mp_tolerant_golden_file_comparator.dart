// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// The largest share of differing pixels a golden may have: 0.005%, 5 pixels
/// per 100 000. The goldens are made on Linux; on macOS the anti-aliasing of
/// curves and image-shader patterns differs in a few scattered pixels (6 of
/// 179 200 in the SBE area golden, 0.0033%; 3 of 77 760 allowed in the
/// element type icon grids).
const double mpTolerantGoldenMaxDifferentPixelsRatio = 0.00005;

/// A golden comparator that accepts up to [maxDifferentPixelsRatio] of
/// differing pixels instead of requiring an exact match, so platform
/// anti-aliasing differences don't fail the test on every platform but the
/// one the goldens were made on.
class MPTolerantGoldenFileComparator extends LocalFileComparator {
  final double maxDifferentPixelsRatio;

  MPTolerantGoldenFileComparator(
    super.testFile, {
    this.maxDifferentPixelsRatio = mpTolerantGoldenMaxDifferentPixelsRatio,
  });

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final ComparisonResult result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );

    if (result.passed || (result.diffPercent <= maxDifferentPixelsRatio)) {
      result.dispose();

      return true;
    }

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
