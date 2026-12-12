// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

import 'mp_test_font_aux.dart';
import 'th_test_aux.dart';

void main() {
  THTestAux.ensureTestEnvironment();

  // Decided before the tests are declared: `skip` is read then.
  final Object noRoboto = (MPTestFontAux.robotoPath() == null)
      ? 'Roboto not found in the Flutter SDK'
      : false;

  setUpAll(() async {
    await MPTestFontAux.loadBundledMonospaceFont();
    await MPTestFontAux.loadTestMonospaceFont();
    await MPTestFontAux.loadTestProportionalFont();
  });

  setUp(() {
    MPFontAux.clearCaches();
    // The real wait, to check fonts one per turn of the event loop.
    MPFontAux.waitBeforeEachCheck = MPFontAux.nextEventLoopTurn;
  });

  tearDown(() => MPFontAux.waitBeforeEachCheck = () async {});

  group('MPFontAux.isFontFamilyAvailable', () {
    test('the bundled family is always available', () {
      expect(MPFontAux.isFontFamilyAvailable(mpMonospaceFontFamily), isTrue);
    });

    test('a family that isn\'t installed is not available', () {
      expect(
        MPFontAux.isFontFamilyAvailable('Mapiah No Such Font 12345'),
        isFalse,
      );
    });

    test('a loaded family other than the bundled one is available', () {
      expect(
        MPFontAux.isFontFamilyAvailable(mpTestProportionalFontFamily),
        isTrue,
      );
    }, skip: noRoboto);
  });

  group('MPFontAux.isMonospaced', () {
    test('the bundled family is monospaced', () {
      expect(MPFontAux.isMonospaced(mpMonospaceFontFamily), isTrue);
      expect(MPFontAux.isMonospaced(mpTestMonospaceFontFamily), isTrue);
    });

    test('a proportional family is not monospaced', () {
      expect(MPFontAux.isMonospaced(mpTestProportionalFontFamily), isFalse);
    }, skip: noRoboto);
  });

  group('MPFontAux.parseFontconfigFamilies', () {
    test('an empty output gives no families', () {
      expect(MPFontAux.parseFontconfigFamilies(''), isEmpty);
      expect(MPFontAux.parseFontconfigFamilies('\n  \n'), isEmpty);
    });

    test('splits names, trims, removes duplicates and sorts', () {
      const String output =
          'Liberation Mono\n'
          'DejaVu Sans Mono,DejaVu Sans Mono Book\n'
          '  hack  \n'
          'Liberation Mono\n';

      expect(MPFontAux.parseFontconfigFamilies(output), <String>[
        'DejaVu Sans Mono',
        'DejaVu Sans Mono Book',
        'hack',
        'Liberation Mono',
      ]);
    });

    test('keeps escaped commas and hyphens in a name', () {
      const String output =
          r'Odd\, Font\-Mono,Other'
          '\n';

      expect(MPFontAux.parseFontconfigFamilies(output), <String>[
        'Odd, Font-Mono',
        'Other',
      ]);
    });
  });

  group('MPFontAux.availableMonospacedFamilies', () {
    test('lists the bundled family first, once', () async {
      final List<String> families =
          await MPFontAux.availableMonospacedFamilies();

      expect(families.first, mpMonospaceFontFamily);
      expect(
        families.where((String family) => family == mpMonospaceFontFamily),
        hasLength(1),
      );
    });
  });

  group('MPFontAux.monospacedFamilies', () {
    tearDown(
      () => MPFontAux.platformMonospacedFamiliesLoader = () async =>
          const <String>[],
    );

    test('starts with the bundled family alone, before any check', () {
      expect(MPFontAux.monospacedFamilies.value, <String>[
        mpMonospaceFontFamily,
      ]);
      expect(MPFontAux.probeLayoutCount, 0);
    });

    test('adds the platform families as soon as they arrive', () async {
      final Completer<List<String>> platformFamilies =
          Completer<List<String>>();
      final List<List<String>> notified = <List<String>>[];
      void listener() => notified.add(MPFontAux.monospacedFamilies.value);

      MPFontAux.platformMonospacedFamiliesLoader = () =>
          platformFamilies.future;
      MPFontAux.monospacedFamilies.addListener(listener);
      addTearDown(() => MPFontAux.monospacedFamilies.removeListener(listener));

      final Future<void> search = MPFontAux.findMonospacedFamilies();

      platformFamilies.complete(const <String>['Zeta Mono', 'Alpha Mono']);
      await search;

      expect(notified, isNotEmpty);
      expect(MPFontAux.monospacedFamilies.value, <String>[
        mpMonospaceFontFamily,
        'Alpha Mono',
        'Zeta Mono',
      ]);
      expect(await MPFontAux.availableMonospacedFamilies(), <String>[
        mpMonospaceFontFamily,
        'Alpha Mono',
        'Zeta Mono',
      ]);
    });

    test('a search started before clearCaches adds nothing after it', () async {
      final Completer<List<String>> platformFamilies =
          Completer<List<String>>();

      MPFontAux.platformMonospacedFamiliesLoader = () =>
          platformFamilies.future;

      final Future<void> search = MPFontAux.findMonospacedFamilies();

      MPFontAux.clearCaches();
      platformFamilies.complete(const <String>['Stale Mono']);
      await search;

      expect(MPFontAux.monospacedFamilies.value, <String>[
        mpMonospaceFontFamily,
      ]);
    });
  });

  group('MPFontAux.fallbackFor', () {
    test('the bundled family falls back to the generic monospace', () {
      expect(
        MPFontAux.fallbackFor(mpMonospaceFontFamily),
        mpMonospaceFontFamilyFallback,
      );
    });

    test('another family falls back to the bundled one first', () {
      expect(MPFontAux.fallbackFor('Hack'), <String>[
        mpMonospaceFontFamily,
        ...mpMonospaceFontFamilyFallback,
      ]);
    });
  });
}
