// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

import 'th2_text_apply_test_aux.dart';
import 'th_test_aux.dart';

const String _keptText =
    '  line wall -id  w9   # kept "as is"\n'
    '\n'
    '  endline\n';

const String _contents =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 2 2 station\n'
    'endscrap\n';

/// The source text a [THUnrecognizedCommand] keeps: it is always written back
/// as it was.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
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

  THUnrecognizedCommand keptIn(int parentMPID) => THUnrecognizedCommand(
    parentMPID: parentMPID,
    value: <dynamic>['line'],
    originalLineInTH2File: _keptText,
  );

  /// Loads [_contents] and puts a kept text before the point of scrap `s1`.
  Future<TH2FileEditController> load() async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );
    final THScrap scrap = controller.th2File.getScraps().first;

    controller.elementEditController.executeAddElement(
      newElement: keptIn(scrap.mpID),
      parent: scrap,
      childPositionInParent: 0,
    );

    return controller;
  }

  String written(TH2File file, {bool isOriginal = true}) =>
      TH2FileWriter().serialize(
        file,
        includeEmptyLines: true,
        useOriginalRepresentation: isOriginal,
        lineEnding: '\n',
      );

  int keptCount(TH2File file) => _keptText.allMatches(written(file)).length;

  test('survives a trip through JSON', () {
    final THUnrecognizedCommand kept = keptIn(1);
    final THUnrecognizedCommand copy = THUnrecognizedCommand.fromJson(
      jsonEncode(kept.toMap()),
    );

    expect(copy, kept);
    expect(copy.hashCode, kept.hashCode);
    expect(copy.copyWith(value: <dynamic>['area']), isNot(kept));
  });

  test('is written back also without the original representation', () async {
    final TH2FileEditController controller = await load();

    expect(written(controller.th2File), contains('scrap s1\n$_keptText'));
    expect(
      written(controller.th2File, isOriginal: false),
      contains('scrap s1\n$_keptText'),
    );
  });

  test('gives no warning', () {
    final THUnrecognizedCommand kept = keptIn(1)
        .copyWith(originalLineInTH2File: '  LINE wall\n  ENDLINE\n');

    expect(TH2FileWarningAux.warningsOfElement(kept), isEmpty);
  });

  test('a duplicated or copied scrap leaves it out', () async {
    final TH2FileEditController controller = await load();
    final int scrapMPID = controller.th2File.scrapMPIDs.first;

    controller.copyPasteController.duplicateScrap(scrapMPID);
    expect(controller.th2File.scrapMPIDs, hasLength(3));
    expect(keptCount(controller.th2File), 1);

    controller.copyPasteController.copyScrap(scrapMPID);
    controller.copyPasteController.pasteElements();
    expect(controller.th2File.scrapMPIDs, hasLength(4));
    expect(keptCount(controller.th2File), 1);
  });

  test('a cut and pasted scrap keeps it', () async {
    final TH2FileEditController controller = await load();

    controller.copyPasteController.cutScrap(
      controller.th2File.scrapMPIDs.first,
    );
    expect(keptCount(controller.th2File), 0);

    controller.copyPasteController.pasteElements();
    expect(controller.th2File.scrapMPIDs, hasLength(2));
    expect(
      written(controller.th2File),
      contains('$_keptText  point 1 1 station\n'),
    );
  });

  test('undoing the removal of its scrap restores it', () async {
    final TH2FileEditController controller = await load();
    final String before = written(controller.th2File);

    controller.elementEditController.removeScrap(
      controller.th2File.scrapMPIDs.first,
    );
    expect(keptCount(controller.th2File), 0);

    controller.undo();
    expect(written(controller.th2File), before);

    controller.redo();
    expect(keptCount(controller.th2File), 0);
  });
}
