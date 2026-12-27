// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_station_index/th_renameable_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_rename_name_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const int _shotCount = 5000;

/// Every shot leaves from the station 1, in a file big enough to be searched
/// in another isolate.
final String _bigTH = <String>[
  'survey cave',
  'centreline',
  'data normal from to length compass clino',
  for (int index = 2; index < _shotCount + 2; index++) '1 $index 3 10 0',
  'endcentreline',
  'scrap s1',
  'point 0 0 station -name 1 -id taken',
  'endscrap',
  'endsurvey',
  '',
].join('\n');

/// The search for what a rename changes: once for each station, not for
/// each letter of the new name, with a moving bar while it runs.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
  });

  group('in a big project', () {
    late Directory dir;

    THStationIndexEntry station(String fullName) =>
        project.stationIndex.stationByFullName(fullName)!;

    setUp(() async {
      project.closeProject();
      locator.mpGeneralController.reset();
      dir = Directory.systemTemp.createTempSync('mapiah_references_search_');
      File(
        p.join(dir.path, 'thconfig'),
      ).writeAsStringSync('encoding UTF-8\nsource cave.th\nselect s1@cave\n');
      File(p.join(dir.path, 'cave.th')).writeAsStringSync(_bigTH);
      await project.openProject(p.join(dir.path, 'thconfig'));
    });

    tearDown(() {
      project.closeProject();
      locator.mpGeneralController.reset();
      THTestAux.deleteTempDirectory(dir);
    });

    test('finds stations, surveys and scraps', () async {
      expect(_bigTH.length, greaterThan(mpBackgroundReferencesSearchMinLength));
      expect(
        (await project.planStationRename(
          station: station('1@cave'),
          newName: 'a',
        )).textEdits,
        hasLength(_shotCount + 1),
      );
      expect(
        (await project.planSurveyRename(
          surveyFullPath: <String>['cave'],
          newName: 'b',
        )).textEdits,
        hasLength(2),
      );
      expect(
        (await project.planScrapRename(
          scrapID: 's1',
          surveyPath: <String>['cave'],
          newID: 'c',
        )).textEdits,
        hasLength(3),
      );
      expect(
        (await project.planScrapRename(
          scrapID: 's1',
          surveyPath: <String>['cave'],
          newID: 'taken',
        )).canRename,
        isFalse,
      );
    });

    test('searches once for all the names typed, and again when a file '
        'changes', () async {
      Future<THStationRenamePlan> plan(String newName) => project
          .planStationRename(station: station('1@cave'), newName: newName);

      /// Typed while the first search still runs.
      final List<THStationRenamePlan> plans = await Future.wait(
        <Future<THStationRenamePlan>>[plan('a'), plan('ab')],
      );
      final THStationRenamePlan later = await plan('abc');

      for (final THStationRenamePlan other in <THStationRenamePlan>[
        plans.last,
        later,
      ]) {
        expect(
          other.textEdits.first.reference,
          same(plans.first.textEdits.first.reference),
        );
      }
      expect(later.textEdits.first.newLine, 'abc 2 3 10 0');

      project.registerTextContentChange(
        canonicalPath: THProjectPathResolver.canonicalize(
          p.absolute(p.join(dir.path, 'cave.th')),
        ),
        content: _bigTH.replaceFirst('1 2 3 10 0\n', ''),
        expectedProjectEpoch: project.projectEpoch,
        expectedRootPath: project.rootConfigPath,
      );

      expect((await plan('abc')).textEdits, hasLength(_shotCount));
    });
  });

  group('the dialog', () {
    const _FakeEntry first = _FakeEntry('1@cave');
    const _FakeEntry second = _FakeEntry('2@cave');
    late List<(String, String, Completer<MPNameRenamePreview>)> plans;

    const MPNameRenamePreview preview = MPNameRenamePreview(
      textEdits: [],
      th2Edits: [],
      canRename: true,
    );

    Future<void> show(WidgetTester tester, {_FakeEntry? initial}) async {
      plans = <(String, String, Completer<MPNameRenamePreview>)>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MPRenameNameDialogWidget<_FakeEntry>(
              resolveEntry: (String text) => <_FakeEntry>[
                first,
                second,
              ].where((e) => e.fullName == text).firstOrNull,
              suggestionsFor: (_) => const <_FakeEntry>[],
              initialEntry: initial,
              keyPrefix: 'Test',
              entryKey: 'Entry',
              texts: (
                title: '',
                entryLabel: '',
                unknownEntry: '',
                newNameLabel: '',
                newNameHelper: '',
                failed: 'Failed',
              ),
              planFor: (_FakeEntry entry, String name) {
                final Completer<MPNameRenamePreview> completer =
                    Completer<MPNameRenamePreview>();

                plans.add((entry.fullName, name, completer));

                return completer.future;
              },
              apply: (_, _) => throw UnimplementedError(),
            ),
          ),
        ),
      );
    }

    final Finder planning = find.byKey(const ValueKey<String>('TestPlanning'));
    final Finder bar = find.byType(LinearProgressIndicator);

    Future<void> type(WidgetTester tester, String key, String text) =>
        tester.enterText(find.byKey(ValueKey<String>('Test$key')), text);

    testWidgets('shows a moving bar until the latest search ends', (
      WidgetTester tester,
    ) async {
      await show(tester, initial: first);

      /// Starts before a name is typed.
      expect(plans.single.$1, '1@cave');
      expect(plans.single.$2, '');
      expect(planning, findsOneWidget);
      expect(bar, findsOneWidget);

      await type(tester, 'NewName', 'a');
      plans.first.$3.complete(preview);
      await tester.pump();

      expect(plans.last.$2, 'a');
      expect(planning, findsOneWidget);

      plans.last.$3.complete(preview);
      await tester.pumpAndSettle();

      expect(planning, findsNothing);
      expect(bar, findsNothing);
    });

    testWidgets('doesn\'t search again when the name field gets the focus', (
      WidgetTester tester,
    ) async {
      await show(tester, initial: first);
      await tester.tap(find.byKey(const ValueKey<String>('TestEntry')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey<String>('TestNewName')));
      await tester.pump();

      expect(plans, hasLength(1));
    });

    testWidgets('looks for a typed station after a pause', (
      WidgetTester tester,
    ) async {
      await show(tester);
      expect(plans, isEmpty);

      await type(tester, 'Entry', '1@cave');
      await type(tester, 'Entry', '2@cave');
      await tester.pump();
      expect(plans, isEmpty);

      await tester.pump(
        const Duration(milliseconds: mpTypingPauseMilliseconds),
      );
      await tester.pump();
      expect(plans.single.$1, '2@cave');
      expect(planning, findsOneWidget);
    });

    testWidgets('stops the bar and says so when the search fails', (
      WidgetTester tester,
    ) async {
      await show(tester, initial: first);
      plans.single.$3.completeError(StateError('search'));
      await tester.pumpAndSettle();

      expect(find.text('Failed'), findsOneWidget);
      expect(planning, findsNothing);
    });
  });
}

class _FakeEntry implements THRenameableEntry {
  @override
  final String fullName;

  const _FakeEntry(this.fullName);

  @override
  String get id => fullName;

  @override
  String get filePath => 'cave.th';

  @override
  int get lineNumber => 1;
}
