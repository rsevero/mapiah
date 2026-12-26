// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_unsaved_changes_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _valid =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// Unsaved-changes guard plan, phase 2 (§4.4): closing a tab and reloading a
/// `.th2` file ask first.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    locator.mpUnsavedChangesGuard.prompt = null;
  });

  tearDown(() {
    locator.mpUnsavedChangesGuard.prompt = null;
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  void addPoint(TH2FileEditController controller) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller.setActiveScrap(scrapMPID);
    controller.execute(
      MPAddPointCommand(
        newPoint: THPoint.pointTypeFromString(
          parentMPID: scrapMPID,
          pointTypeString: 'station',
          position: THPositionPart(coordinates: const Offset(5, 5)),
        ),
        posCommand: null,
      ),
    );
  }

  group('closing a tab through the dialog', () {
    Future<void> pumpPage(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      /// The real dialog, shown over the page. Not through the window's
      /// navigator key: with it, the page's startup version check shows its
      /// failure dialog on top, since tests have no network.
      locator.mpUnsavedChangesGuard.prompt =
          (MPUnsavedFile file, {required bool offerSaveAll}) =>
              MPUnsavedChangesDialog.show(
                tester.element(find.byType(TH2FileTabsPage)),
                file,
                offerSaveAll: offerSaveAll,
              );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const TH2FileTabsPage(),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<TH2FileEditController> openDirty(WidgetTester tester) async {
      final TH2FileEditController controller = (await tester.runAsync(
        () => TH2TextModeTestAux.open(_valid, name: 'cave.th2'),
      ))!;

      addPoint(controller);

      return controller;
    }

    Future<void> tapClose(WidgetTester tester) async {
      await tester.tap(find.byTooltip(RegExp('^Close file')));
      await tester.pumpAndSettle();
    }

    Future<void> answer(WidgetTester tester, String name) async {
      await tester.tap(
        find.byKey(ValueKey<String>('MPUnsavedChangesDialog$name')),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a clean tab closes without asking', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = (await tester.runAsync(
        () => TH2TextModeTestAux.open(_valid, name: 'cave.th2'),
      ))!;

      await pumpPage(tester);
      await tapClose(tester);

      expect(find.byType(MPUnsavedChangesDialog), findsNothing);
      expect(
        locator.mpGeneralController.mainWindow.openFileOrder,
        isNot(contains(controller.th2File.filename)),
      );
    });

    testWidgets('a dirty tab asks, and Cancel keeps it open and dirty', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openDirty(tester);

      await pumpPage(tester);
      await tapClose(tester);

      expect(find.byType(MPUnsavedChangesDialog), findsOneWidget);
      expect(find.text('Save changes to "cave"?'), findsOneWidget);
      expect(find.text('Save all'), findsNothing);

      await answer(tester, 'Cancel');

      expect(find.byType(MPUnsavedChangesDialog), findsNothing);
      expect(
        locator.mpGeneralController.mainWindow.openFileOrder,
        contains(controller.th2File.filename),
      );
      expect(controller.hasUnsavedChanges, isTrue);
    });

    testWidgets("Don't save closes the tab and drops the changes", (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openDirty(tester);
      final String filename = controller.th2File.filename;

      await pumpPage(tester);
      await tapClose(tester);
      await answer(tester, 'DontSave');

      expect(locator.mpGeneralController.mainWindow.openFileOrder, isEmpty);
      expect(
        locator.mpGeneralController.getTH2FileEditControllerIfExists(filename),
        isNull,
      );
      expect(File(filename).readAsStringSync(), _valid);
    });

    testWidgets('Save writes the file, then closes the tab', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openDirty(tester);
      final String filename = controller.th2File.filename;

      await pumpPage(tester);
      await tapClose(tester);
      await answer(tester, 'Save');

      expect(locator.mpGeneralController.mainWindow.openFileOrder, isEmpty);
      expect(File(filename).readAsStringSync(), isNot(_valid));
      expect(
        RegExp('point ').allMatches(File(filename).readAsStringSync()).length,
        2,
      );
    });
  });

  group('the guard methods', () {
    late Queue<MPUnsavedChangesDecision> answers;
    late List<String> asked;
    late MPUnsavedChangesGuard guard;

    setUp(() {
      answers = Queue<MPUnsavedChangesDecision>();
      asked = <String>[];
      guard = MPUnsavedChangesGuard(
        prompt: (MPUnsavedFile file, {required bool offerSaveAll}) async {
          asked.add(file.filename);

          return answers.removeFirst();
        },
        waitForFrame: () async {},
        showMessage: (_) {},
      );
    });

    test('closing a new file with Save saves it as and closes it', () async {
      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();
      final Directory directory = TH2TextModeTestAux.tempDirectory();
      final String target = p.join(directory.path, 'fresh.th2');
      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 'fresh',
            scrapOptions: const <THCommandOption>[],
            encoding: mpDefaultEncoding,
          );

      locator.mpGeneralController.addFileTab(controller.th2File.filename);
      addPoint(controller);
      picker.result = Uri.file(target);
      answers.add(MPUnsavedChangesDecision.save);

      expect(await guard.closeFileTab(controller.th2File.filename), isTrue);

      expect(asked, hasLength(1));
      expect(File(target).existsSync(), isTrue);
      expect(locator.mpGeneralController.mainWindow.openFileOrder, isEmpty);
    });

    test('closing a new file whose Save As is cancelled keeps it', () async {
      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();
      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 'fresh',
            scrapOptions: const <THCommandOption>[],
            encoding: mpDefaultEncoding,
          );
      final String filename = controller.th2File.filename;

      locator.mpGeneralController.addFileTab(filename);
      addPoint(controller);
      picker.result = null;
      answers.add(MPUnsavedChangesDecision.save);

      expect(await guard.closeFileTab(filename), isFalse);

      expect(locator.mpGeneralController.mainWindow.openFileOrder, <String>[
        filename,
      ]);
      expect(controller.hasUnsavedChanges, isTrue);
    });

    test('closing a clean tab asks nothing', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );

      expect(await guard.closeFileTab(controller.th2File.filename), isTrue);

      expect(asked, isEmpty);
      expect(locator.mpGeneralController.mainWindow.openFileOrder, isEmpty);
    });

    test('Reload of a clean file reloads without asking', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );

      final TH2FileEditController? reloaded = await guard.reloadTH2File(
        controller.th2File.filename,
      );

      expect(asked, isEmpty);
      expect(reloaded, isNotNull);
      expect(identical(reloaded, controller), isFalse);
    });

    test('Reload of a dirty file asks, and Cancel keeps the edits', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );
      final String filename = controller.th2File.filename;

      addPoint(controller);
      answers.add(MPUnsavedChangesDecision.cancel);

      expect(await guard.reloadTH2File(filename), isNull);

      expect(asked, hasLength(1));
      expect(
        identical(
          locator.mpGeneralController.getTH2FileEditControllerIfExists(
            filename,
          ),
          controller,
        ),
        isTrue,
      );
      expect(controller.hasUnsavedChanges, isTrue);
    });

    test("Reload with Don't save brings back the file on disk", () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );
      final String filename = controller.th2File.filename;

      addPoint(controller);
      answers.add(MPUnsavedChangesDecision.discard);

      final TH2FileEditController? reloaded = await guard.reloadTH2File(
        filename,
      );

      expect(reloaded, isNotNull);
      expect(identical(reloaded, controller), isFalse);
      expect(reloaded!.hasUnsavedChanges, isFalse);
      expect(File(filename).readAsStringSync(), _valid);
    });

    test('Reload with Save saves, then reloads', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );
      final String filename = controller.th2File.filename;

      addPoint(controller);
      answers.add(MPUnsavedChangesDecision.save);

      final TH2FileEditController? reloaded = await guard.reloadTH2File(
        filename,
      );

      expect(reloaded, isNotNull);
      expect(reloaded!.hasUnsavedChanges, isFalse);
      expect(
        RegExp('point ').allMatches(File(filename).readAsStringSync()).length,
        2,
      );
    });
  });
}
