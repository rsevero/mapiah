// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'th2_text_apply_test_aux.dart';
import 'th2_text_line_map_test_aux.dart';
import 'th_test_aux.dart';

/// A short line and an area without a border, both with an ID, and a line
/// without one.
const String _contents =
    'encoding utf-8\n'
    'scrap s1\n'
    '  line border -id line1\n'
    '    5 5\n'
    '  endline\n'
    '  line border -close on\n'
    '    0 0\n'
    '    20 0\n'
    '    20 20\n'
    '  endline\n'
    '  area water -id area1\n'
    '    line1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2\n'
    'endscrap\n';

/// The IDs in the texts a file keeps without an element stay taken, so no
/// other element gets them: Mapiah can't read a file with repeated IDs.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_KeepJunkLines,
      true,
    );
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(MPSettingID.TH2Edit_KeepJunkLines);
    mpLocator.mpGeneralController.reset();
  });

  Future<void> expectReadable(TH2File file) async {
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      TH2TextLineMapTestAux.asSaved(file),
    );

    expect(parsed.isSuccessful, isTrue, reason: parsed.errors.join('\n'));
  }

  test('they are taken, but belong to no element', () async {
    final TH2File file = (await TH2TextApplyTestAux.load(_contents)).th2File;

    for (final (String thID, THElementType type) in <(String, THElementType)>[
      ('line1', THElementType.line),
      ('area1', THElementType.area),
    ]) {
      expect(file.isTHIDTaken(thID), isTrue);
      expect(file.hasElementByTHID(thID), isFalse);
      expect(file.keptTextByTHID(thID)!.keptElementType, type);
    }

    expect(file.isTHIDTaken('line2'), isFalse);
    expect(file.getNewTHID(prefix: 'line'), 'line2');
    expect(file.getNewTHID(prefix: 'area'), 'area2');
    expect(TH2File.fromMap(file.toMap()).isTHIDTaken('line1'), isTrue);
  });

  test('a file with a generated ID can be read again', () async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );
    final TH2File file = controller.th2File;
    final THLine line = file.getLines().single;

    controller.execute(
      MPCommandFactory.addTHIDToElement(
        element: line,
        th2File: file,
        newTHID: file.getNewTHID(element: line),
      ),
    );
    await expectReadable(file);
  });

  test('they follow the removal of their scrap and its undo', () async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );
    final TH2File file = controller.th2File;

    controller.elementEditController.removeScrap(file.scrapMPIDs.first);
    expect(file.isTHIDTaken('line1'), isFalse);

    controller.undo();
    expect(file.isTHIDTaken('line1'), isTrue);

    controller.redo();
    expect(file.isTHIDTaken('line1'), isFalse);
  });

  test('a cut scrap pasted twice keeps them only once', () async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );
    final TH2File file = controller.th2File;

    controller.copyPasteController.cutScrap(file.scrapMPIDs.first);
    controller.copyPasteController.pasteElements();
    expect(file.isTHIDTaken('line1'), isTrue);

    controller.copyPasteController.pasteElements();
    expect(file.scrapMPIDs, hasLength(3));
    expect(
      '-id line1\n'.allMatches(TH2TextLineMapTestAux.asSaved(file)),
      hasLength(1),
    );
    await expectReadable(file);
  });
}
