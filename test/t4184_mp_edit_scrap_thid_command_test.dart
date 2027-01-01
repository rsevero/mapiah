// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// _Rename scrap…_, step 6 (`docs/plans/2026-12-25-rename-scrap.md`): the
/// undoable command that changes a scrap's ID.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
    locator.mpGeneralController.reset();
  });

  /// The spacing is unusual, so a line written anew is told from a kept one.
  String contentOf(String endscrap) =>
      'encoding UTF-8\n'
      'scrap   xs -projection   plan # start\n'
      '  point 1 2 station -name 1\n'
      '$endscrap\n'
      'scrap xt\n'
      'endscrap\n';

  Future<TH2FileEditController> load(String content) async {
    final Directory dir = Directory.systemTemp.createTempSync('t4184_');

    addTearDown(() => dir.deleteSync(recursive: true));

    final String path = p.join(dir.path, 'a.th2');

    File(path).writeAsStringSync(content);

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(filename: path);

    await controller.load();

    return controller;
  }

  String textOf(TH2FileEditController controller) => TH2FileWriter().serialize(
    controller.th2File,
    useOriginalRepresentation: true,
  );

  THScrap scrapOf(TH2FileEditController controller) =>
      controller.th2File.getScraps().first;

  Future<void> check({
    required String endscrap,
    required String newTHID,
    required String? newEndscrapTHID,
    required String expectedEndscrap,
  }) async {
    final String content = contentOf(endscrap);
    final TH2FileEditController controller = await load(content);
    final TH2File original = TH2File.fromMap(controller.th2File.toMap());

    expect(textOf(controller), content);

    controller.execute(
      MPEditScrapTHIDCommand(
        scrapMPID: scrapOf(controller).mpID,
        newTHID: newTHID,
        newEndscrapTHID: newEndscrapTHID,
      ),
    );

    final String changed = textOf(controller);

    expect(
      changed,
      stringContainsInOrder(<String>[
        'scrap $newTHID -projection plan # start\n',
        '  point 1 2 station -name 1\n',
        '$expectedEndscrap\n',
        'scrap xt\nendscrap\n',
      ]),
    );
    expect(controller.th2File.hasElementByTHID('xs'), isFalse);
    expect(
      controller.th2File.elementByTHID(newTHID).mpID,
      scrapOf(controller).mpID,
    );

    controller.undo();
    expect(textOf(controller), content);
    expect(controller.th2File == original, isTrue);
    expect(controller.th2File.hasElementByTHID(newTHID), isFalse);

    controller.redo();
    expect(textOf(controller), changed);
  }

  test('endscrap gets the new ID, and undo restores both lines', () async {
    await check(
      endscrap: 'endscrap   xs # end',
      newTHID: 'new',
      newEndscrapTHID: 'new',
      expectedEndscrap: 'endscrap new # end',
    );
  });

  test('endscrap without an ID gets it', () async {
    await check(
      endscrap: 'endscrap',
      newTHID: 'new',
      newEndscrapTHID: 'new',
      expectedEndscrap: 'endscrap new',
    );
  });

  test('endscrap loses its ID, and undo puts it back', () async {
    await check(
      endscrap: 'endscrap xs',
      newTHID: 'x.s',
      newEndscrapTHID: '',
      expectedEndscrap: 'endscrap',
    );
  });

  test('endscrap is left as it is', () async {
    await check(
      endscrap: 'endscrap   other',
      newTHID: 'new',
      newEndscrapTHID: null,
      expectedEndscrap: 'endscrap   other',
    );
  });

  test('the tree and the name of the active scrap follow the ID', () async {
    final TH2FileEditController controller = await load(contentOf('endscrap'));

    controller.setActiveScrap(scrapOf(controller).mpID);
    expect(controller.currentScrapName, 'xs');

    final int revision = controller.structureRevision;

    controller.execute(
      MPEditScrapTHIDCommand(
        scrapMPID: scrapOf(controller).mpID,
        newTHID: 'new',
        newEndscrapTHID: 'new',
      ),
    );
    expect(controller.currentScrapName, 'new');
    expect(controller.structureRevision, greaterThan(revision));

    controller.undo();
    expect(controller.currentScrapName, 'xs');
  });

  test('its map, copy and description', () {
    final MPEditScrapTHIDCommand command = MPEditScrapTHIDCommand(
      scrapMPID: 7,
      newTHID: 'new',
      newEndscrapTHID: null,
    );

    expect(MPCommand.fromMap(command.toMap()), command);
    expect(command.copyWith(), command);
    expect(command.copyWith(newEndscrapTHID: 'new'), isNot(command));
    expect(
      MPTextToUser.getCommandDescription(command.descriptionType),
      'Rename scrap',
    );
  });
}
