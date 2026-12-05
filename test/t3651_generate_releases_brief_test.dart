// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:flutter_test/flutter_test.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_releases_brief.dart';

void main() {
  List<Release> releasesNewestFirst(int count) {
    final DateTime newest = DateTime.utc(2026, 12, 5);

    return List<Release>.generate(
      count,
      (int index) => Release(
        name: 'v1.0.${count - index}',
        date: newest.subtract(Duration(days: index)),
        sha: 'sha$index',
        commits: index + 1,
      ),
    );
  }

  group('keepLatestReleases', () {
    test('keeps only the 50 newest releases', () {
      final List<Release> releases = releasesNewestFirst(60);

      final List<Release> kept = keepLatestReleases(releases);

      expect(kept.length, 50);
      expect(kept.first.name, 'v1.0.60');
      expect(kept.last.name, 'v1.0.11');
      expect(kept.last.commits, 50);
    });

    test('keeps every release when there are 50 or fewer', () {
      final List<Release> releases = releasesNewestFirst(50);

      final List<Release> kept = keepLatestReleases(releases);

      expect(kept.length, 50);
      expect(kept.last.name, 'v1.0.1');
    });
  });
}
