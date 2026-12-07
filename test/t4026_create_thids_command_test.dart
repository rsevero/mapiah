// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _contents =
    'encoding UTF-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -name 1\n'
    '  line wall -id s1-line1\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    '  line wall\n'
    '    50 60\n'
    '    70 80\n'
    '  endline\n'
    '  area water\n'
    '    s1-line1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -name 2\n'
    'endscrap\n';

const String _expectedAfterAll =
    'encoding UTF-8\n'
    'scrap s1 -projection plan\n'
    '  point 1 1 station -id s1-point1 -name 1\n'
    '  line wall -id s1-line1\n'
    '    10 20\n'
    '    30 40\n'
    '  endline\n'
    '  line wall -id s1-line2\n'
    '    50 60\n'
    '    70 80\n'
    '  endline\n'
    '  area water -id s1-area1\n'
    '    s1-line1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  point 5 5 station -id s2-point1 -name 2\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late String path;
  late TH2FileEditController controller;
  late List<String> messages;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
    locator.mpGeneralController.reset();
    messages = <String>[];
    TH2FileEditControllerBase.onUserMessageForTesting = messages.add;
    addTearDown(() => TH2FileEditControllerBase.onUserMessageForTesting = null);

    final Directory directory = Directory.systemTemp.createTempSync(
      'mapiah_t4026_',
    );

    addTearDown(() => directory.deleteSync(recursive: true));
    path = p.join(directory.path, 'cave.th2');
    File(path).writeAsStringSync(_contents);
    controller = locator.mpGeneralController.getTH2FileEditController(
      filename: path,
    );
    await controller.load();
  });

  String written() => TH2FileWriter().serialize(controller.th2File);

  group('create IDs command', () {
    test('whole file: adds the ids, one undo step, undo and redo', () {
      expect(controller.elementEditController.canCreateTHIDs(), isTrue);

      controller.elementEditController.prepareCreateTHIDs();

      for (final String thID in <String>[
        's1-point1',
        's1-line1',
        's1-line2',
        's1-area1',
        's2-point1',
      ]) {
        expect(controller.th2File.hasElementByTHID(thID), isTrue, reason: thID);
      }
      expect(written(), _expectedAfterAll);
      expect(controller.undoDescription, contains('Create IDs'));
      expect(controller.elementEditController.canCreateTHIDs(), isFalse);

      controller.undo();

      expect(written(), _contents);
      expect(controller.th2File.hasElementByTHID('s1-line1'), isTrue);
      expect(controller.th2File.hasElementByTHID('s1-point1'), isFalse);
      expect(controller.th2File.hasElementByTHID('s2-point1'), isFalse);
      expect(controller.hasUndo, isFalse);

      controller.redo();

      expect(written(), _expectedAfterAll);
    });

    test('shows how many ids were created', () {
      controller.elementEditController.prepareCreateTHIDs();

      expect(messages, <String>['Created 4 IDs.']);
    });

    test('a single id is one undo step too, described as Create IDs', () {
      final int scrap2 = controller.th2File.mpIDByTHID('s2')!;

      controller.elementEditController.prepareCreateTHIDs(mpIDs: <int>[scrap2]);

      expect(controller.th2File.hasElementByTHID('s2-point1'), isTrue);
      expect(controller.th2File.hasElementByTHID('s1-point1'), isFalse);
      expect(controller.undoDescription, contains('Create IDs'));
      expect(messages, <String>['Created 1 ID.']);

      controller.undo();

      expect(written(), _contents);
    });

    test('nothing to do: not available and no undo step', () {
      controller.elementEditController.prepareCreateTHIDs();
      final int scrap2 = controller.th2File.mpIDByTHID('s2')!;

      messages.clear();

      expect(
        controller.elementEditController.canCreateTHIDs(mpIDs: <int>[scrap2]),
        isFalse,
      );

      controller.undo();
      expect(controller.hasUndo, isFalse);

      final int line1 = controller.th2File.mpIDByTHID('s1-line1')!;

      expect(
        controller.elementEditController.canCreateTHIDs(mpIDs: <int>[line1]),
        isFalse,
      );
      controller.elementEditController.prepareCreateTHIDs(mpIDs: <int>[line1]);
      expect(controller.hasUndo, isFalse);
      expect(messages, isEmpty);
    });

    test('not available in text mode', () async {
      locator.mpGeneralController.addFileTab(path);
      await controller.enterTextMode();
      expect(controller.editMode, TH2EditMode.text);

      expect(controller.elementEditController.canCreateTHIDs(), isFalse);
    });
  });
}
