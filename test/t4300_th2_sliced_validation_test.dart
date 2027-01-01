// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_sliced_work.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// A valid drawing, longer than the texts validated at once. It starts with
/// blank lines, and has a duplicate line point, which Mapiah removes.
String _longDrawing({String end = 'endscrap\n'}) {
  final StringBuffer buffer = StringBuffer(
    '\n\nencoding utf-8\n\nscrap s1\n'
    '  line wall\n    1 1\n    2 2\n    2 2\n    3 3\n  endline\n',
  );

  for (int line = 0; line < 400; line++) {
    buffer.write('  line wall -id w$line\n');
    for (int point = 0; point < 10; point++) {
      buffer.write('    $point.5 -$line\n');
    }
    buffer.write('  endline\n\n');
  }
  buffer.write(end);

  return buffer.toString();
}

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  final List<TH2FileEditController> scratches = <TH2FileEditController>[];

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
    MPSlicedWork.pauseCount = 0;
    scratches.clear();
    TH2TextValidator.onScratchControllerCreatedForTesting = scratches.add;
  });

  tearDown(() {
    TH2TextValidator.onScratchControllerCreatedForTesting = null;
    TH2TextValidator.afterParseForTesting = null;
    mpLocator.mpGeneralController.reset();
  });

  Future<TH2TextValidationResult?> inSlices(
    TH2TextValidationCache cache,
    String content, {
    required int th2FileMPID,
    bool Function()? isWanted,
  }) => cache.validateInSlices(
    content,
    filename: 'fake.th2',
    th2FileMPID: th2FileMPID,
    lineEnding: '\n',
    isWanted: isWanted ?? () => true,
  );

  Future<TH2TextValidationResult> atOnce(
    TH2TextValidationCache cache,
    String content, {
    required int th2FileMPID,
  }) => cache.validate(
    content,
    filename: 'fake.th2',
    th2FileMPID: th2FileMPID,
    lineEnding: '\n',
  );

  for (final (String name, String end) in <(String, String)>[
    ('a valid text', 'endscrap\n'),
    ('a text with an error', ''),
  ]) {
    test('$name gets the same result in slices as at once', () async {
      final String content = _longDrawing(end: end);
      final int th2FileMPID = TH2File().mpID;
      final TH2TextValidationResult expected = await atOnce(
        TH2TextValidationCache(),
        content,
        th2FileMPID: th2FileMPID,
      );

      expect(content.length, greaterThan(mpTH2TextSlicedValidationMinLength));
      expect(MPSlicedWork.pauseCount, 0);

      final TH2TextValidationCache cache = TH2TextValidationCache();
      final TH2TextValidationResult result = (await inSlices(
        cache,
        content,
        th2FileMPID: th2FileMPID,
      ))!;

      expect(MPSlicedWork.pauseCount, greaterThan(0));
      expect(result.isValid, end.isNotEmpty);
      expect(result.isValid, expected.isValid);
      expect(
        result.diagnostics.map((TH2TextDiagnostic d) => d.toString()),
        expected.diagnostics.map((TH2TextDiagnostic d) => d.toString()),
      );
      expect(result.diagnostics, isNotEmpty);
      if (result.isValid) {
        expect(result.normalizedText, expected.normalizedText);
      }
      expect(cache.finishedResultFor(content), same(result));
    });
  }

  test('other events run between the slices', () async {
    int events = 0;
    bool isDone = false;
    final Future<void> others = Future.doWhile(() async {
      await Future<void>.delayed(Duration.zero);
      events++;

      return !isDone;
    });

    await inSlices(
      TH2TextValidationCache(),
      _longDrawing(),
      th2FileMPID: TH2File().mpID,
    );
    isDone = true;
    await others;
    expect(events, greaterThan(1));
  });

  test('it stops at the first pause once it is not wanted', () async {
    final TH2TextValidationCache cache = TH2TextValidationCache();
    final String content = _longDrawing();
    bool isParsed = false;

    TH2TextValidator.afterParseForTesting = () => isParsed = true;

    expect(
      await inSlices(
        cache,
        content,
        th2FileMPID: TH2File().mpID,
        isWanted: () => false,
      ),
      isNull,
    );
    expect(MPSlicedWork.pauseCount, 1);
    expect(isParsed, isFalse);
    expect(cache.finishedResultFor(content), isNull);
  });

  test('a validation at once replaces the one in slices', () async {
    final TH2TextValidationCache cache = TH2TextValidationCache();
    final String content = _longDrawing();
    final int th2FileMPID = TH2File().mpID;
    final Future<TH2TextValidationResult?> sliced = inSlices(
      cache,
      content,
      th2FileMPID: th2FileMPID,
    );
    final TH2TextValidationResult result = await atOnce(
      cache,
      content,
      th2FileMPID: th2FileMPID,
    );

    expect(result.isValid, isTrue);
    expect(await sliced, isNull);
    expect(cache.finishedResultFor(content), same(result));
  });

  test('typing stops the idle validation, and the last text gets its '
      'diagnostics', () async {
    final TH2TextEditController controller = th2TextEditControllerWithSession(
      TH2TextEditFakeOwner(th2FileMPID: TH2File().mpID),
      _longDrawing(),
    );
    const Duration idle = Duration(
      milliseconds: mpTH2TextValidationIdleMilliseconds,
    );

    controller.setContent(_longDrawing(end: ''));
    while (MPSlicedWork.pauseCount == 0) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }

    /// Typed between two slices.
    controller.setContent(_longDrawing(end: 'endscrap\n# typed\n'));

    final int pauseCount = MPSlicedWork.pauseCount;

    await Future<void>.delayed(idle ~/ 2);
    expect(MPSlicedWork.pauseCount, pauseCount);
    expect(controller.diagnostics, isEmpty);

    while (controller.diagnostics.isEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }

    expect(scratches, hasLength(2));
    expect(
      controller.validationCache.finishedResultFor(controller.content)!.isValid,
      isTrue,
    );
    controller.dispose();
  });
}
