// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'flutter_test_config.dart';

/// The tests run as a platform Mapiah supports, not as Android, Flutter's
/// default: see `test/flutter_test_config.dart`.
void main() {
  test('a test runs as the default platform', () {
    expect(
      mpTestDefaultPlatform,
      mpTestPlatformNamed(Platform.environment[mpTestPlatformVariable]),
    );
    expect(defaultTargetPlatform, mpTestDefaultPlatform);
  });

  test('the default platform is Linux unless another one is asked for', () {
    expect(mpTestPlatformNamed(null), TargetPlatform.linux);
    expect(mpTestPlatformNamed(''), TargetPlatform.linux);
    expect(mpTestPlatformNamed('linux'), TargetPlatform.linux);
    expect(mpTestPlatformNamed('macos'), TargetPlatform.macOS);
    expect(mpTestPlatformNamed('windows'), TargetPlatform.windows);
    expect(() => mpTestPlatformNamed('android'), throwsArgumentError);
  });

  for (final String time in <String>['first', 'second']) {
    testWidgets('a widget test runs as the default platform, $time time', (
      WidgetTester tester,
    ) async {
      late ThemeData theme;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              theme = Theme.of(context);

              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(defaultTargetPlatform, mpTestDefaultPlatform);
      expect(theme.platform, mpTestDefaultPlatform);
      expect(theme.visualDensity, VisualDensity.compact);
    });
  }

  final Set<TargetPlatform> chosenPlatforms = <TargetPlatform>{};

  testWidgets('a test can choose its platforms', (WidgetTester tester) async {
    chosenPlatforms.add(defaultTargetPlatform);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the default platform is back after them', (
    WidgetTester tester,
  ) async {
    expect(chosenPlatforms, TargetPlatformVariant.desktop().values);
    expect(defaultTargetPlatform, mpTestDefaultPlatform);
  });
}
