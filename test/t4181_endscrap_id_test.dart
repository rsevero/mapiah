// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_text_aux.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// `endscrap <id>`, which Therion accepts. See
/// `docs/plans/2026-12-25-rename-scrap.md`, steps 2 and 3.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    locator.mpGeneralController.reset();
  });

  String contentOf(String scrapID, String endscrap) =>
      'encoding utf-8\n'
      'scrap $scrapID\n'
      '  point 1 2 station\n'
      '$endscrap\n';

  Future<TH2File> parse(String content) async {
    final TH2FileParser parser = TH2FileParser();
    final (TH2File file, bool isSuccessful, List<String> errors) = await parser
        .parse('/tmp/t4181.th2', contents: content);

    expect(isSuccessful, isTrue, reason: errors.join('\n'));
    expect(parser.problems, isEmpty);

    return file;
  }

  THEndscrap endscrapOf(TH2File file) =>
      file.elements.values.whereType<THEndscrap>().single;

  test('the ID is read, with or without quotes and comment', () async {
    const Map<String, String> ids = <String, String>{
      'endscrap': '',
      'endscrap xs': 'xs',
      'endscrap "xs"': 'xs',
      '  ENDSCRAP   xs   # the end': 'xs',
      'endscrap # xs': '',
    };

    for (final MapEntry<String, String> id in ids.entries) {
      locator.mpGeneralController.reset();

      final TH2File file = await parse(contentOf('xs', id.key));

      expect(endscrapOf(file).scrapTHID, id.value, reason: id.key);
      expect(file.getScraps().single.thID, 'xs');
    }
  });

  test('the line is written back as it was, and anew with its ID', () async {
    final String content = contentOf('xs', 'endscrap   "xs"  # the end');
    final TH2File file = await parse(content);

    expect(
      TH2FileWriter().serialize(file, useOriginalRepresentation: true),
      content,
    );
    expect(
      TH2FileWriter().serialize(file),
      contains('\nendscrap xs # the end'),
    );
  });

  test('toMap and fromMap keep the ID', () async {
    final THEndscrap endscrap = endscrapOf(
      await parse(contentOf('xs', 'endscrap xs')),
    );

    expect(THElement.fromMap(endscrap.toMap()), endscrap);
    expect(endscrap.copyWith(scrapTHID: 'other'), isNot(endscrap));
  });

  test('an ID Therion stops at gets a warning', () async {
    const List<(String, String, bool)> cases = <(String, String, bool)>[
      ('xs', 'endscrap', false),
      ('xs', 'endscrap xs', false),
      ('xs', 'endscrap other', true),
      ('x.s', 'endscrap', false),
      ('x.s', 'endscrap x.s', true),
    ];

    for (final (String scrapID, String endscrap, bool warns) in cases) {
      locator.mpGeneralController.reset();

      final TH2File file = await parse(contentOf(scrapID, endscrap));
      final List<TH2FileWarning> warnings = TH2FileWarningAux.warningsOf(file);

      if (!warns) {
        expect(warnings, isEmpty, reason: '$scrapID, $endscrap');

        continue;
      }

      expect(warnings.single.kind, TH2FileWarningKind.endscrapID);
      expect(warnings.single.mpID, endscrapOf(file).mpID);
      expect(warnings.single.sourceLine, endscrap);
      expect(
        TH2FileWarningTextAux.userMessage(
          warnings.single.kind,
          locator.appLocalizations,
        ),
        AppLocalizationsEn().th2FileWarningEndscrapID,
      );
    }
  });

  group('scraps Mapiah creates', () {
    const Map<String, String> endscraps = <String, String>{
      'xs': 'endscrap xs\n',
      // Therion doesn't accept this ID on `endscrap`.
      'x.s': 'endscrap\n',
    };

    TH2FileEditController newDrawing(String scrapTHID) =>
        locator.mpGeneralController.getTH2FileEditControllerForNewFile(
          scrapTHID: scrapTHID,
          scrapOptions: <THCommandOption>[],
          encoding: 'UTF-8',
        );

    String textOf(TH2FileEditController controller) =>
        TH2FileWriter().serialize(controller.th2File);

    for (final MapEntry<String, String> scrap in endscraps.entries) {
      final String expected = 'scrap ${scrap.key}\n${scrap.value}';
      // A new drawing is written with the line ending of the platform.
      final String expectedInDrawing = expected.replaceAll(
        '\n',
        MPDirectoryAux.getDefaultLineEnding(),
      );

      test('in a new drawing: ${scrap.key}', () {
        expect(textOf(newDrawing(scrap.key)), contains(expectedInDrawing));
      });

      test('in an open drawing, with undo: ${scrap.key}', () {
        final TH2FileEditController controller = newDrawing('s1');
        final String before = textOf(controller);

        controller.execute(
          MPCommandFactory.addScrap(
            thID: scrap.key,
            th2File: controller.th2File,
          ),
        );
        expect(textOf(controller), contains(expectedInDrawing));

        controller.undo();
        expect(textOf(controller), before);

        controller.redo();
        expect(textOf(controller), contains(expectedInDrawing));
      });

      test('in a new file of a project: ${scrap.key}', () {
        expect(
          MPNewProjectFileAux.starterContent(
            MPNewProjectFileType.th2,
            'north',
            scrapID: scrap.key,
          ),
          endsWith(expected),
        );
      });
    }
  });

  test('saving leaves an endscrap without an ID as it is', () async {
    final String content = contentOf('xs', 'endscrap');

    expect(
      TH2FileWriter().serialize(
        await parse(content),
        useOriginalRepresentation: true,
      ),
      content,
    );
  });

  testWidgets('the copy of a scrap has its own ID on its endscrap', (
    WidgetTester tester,
  ) async {
    final Directory dir = Directory.systemTemp.createTempSync('t4181_');

    addTearDown(() => dir.deleteSync(recursive: true));

    final String path = p.join(dir.path, 'a.th2');

    File(path).writeAsStringSync(contentOf('xs', 'endscrap'));

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(filename: path);

    await tester.runAsync(() async => controller.load());
    locator.mpGeneralController.addFileTab(path);

    final TH2File file = controller.th2File;

    controller.copyPasteController.duplicateScrap(file.getScraps().single.mpID);

    expect(file.getScraps(), hasLength(2));

    for (final THEndscrap endscrap
        in file.elements.values.whereType<THEndscrap>()) {
      final THScrap scrap = file.scrapByMPID(endscrap.parentMPID);

      expect(endscrap.scrapTHID, (scrap.thID == 'xs') ? '' : scrap.thID);
    }

    expect(TH2FileWarningAux.warningsOf(file), isEmpty);
  });
}
