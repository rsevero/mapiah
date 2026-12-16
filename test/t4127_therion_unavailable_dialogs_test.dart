// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_therion_fails_to_run_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  test('the leading title of a help page is removed', () {
    expect(
      mpRemoveLeadingHelpTitle('# No Therion found\n\nFirst.\n\n## Sub\n'),
      'First.\n\n## Sub',
    );
    expect(mpRemoveLeadingHelpTitle('First.\n\n# Later'), 'First.\n\n# Later');
  });

  group('Therion availability check', () {
    late Directory tempDirectory;

    setUpAll(() async {
      await mpLocator.mpSettingsController.initialized;
    });

    setUp(() {
      tempDirectory = Directory.systemTemp.createTempSync('mapiah_t4127_');
      MPTherionRunner.clearSearchedTherionExecutablePathCache();
    });

    tearDown(() {
      mpLocator.mpSettingsController.resetString(
        MPSettingID.Therion_ExecutablePath,
      );
      MPTherionRunner.clearSearchedTherionExecutablePathCache();
      tempDirectory.deleteSync(recursive: true);
    });

    test(
      'a configured Therion that stops with an error fails to run',
      () async {
        final File file = File(p.join(tempDirectory.path, 'broken_therion'))
          ..writeAsStringSync(
            '#!/bin/sh\n'
            'echo "therion: error while loading shared libraries: '
            'libfmt.so.11" >&2\n'
            'exit 127\n',
          );

        Process.runSync('chmod', <String>['+x', file.path]);
        mpLocator.mpSettingsController.setString(
          MPSettingID.Therion_ExecutablePath,
          file.path,
        );

        final MPTherionAvailability availability =
            await MPTherionRunner.checkTherionAvailability();

        if (availability.isAvailable) {
          // A working Therion on PATH is found by the automatic probe.
          return;
        }

        expect(availability.failure, isNotNull);
        expect(availability.failure!.executable, file.path);
        expect(availability.failure!.exitCode, 127);
        expect(
          availability.failure!.output,
          'therion: error while loading shared libraries: libfmt.so.11',
        );
      },
      skip: Platform.isWindows ? 'Uses shell scripts as executables' : false,
    );

    test(
      'asking to run Therion checks it again after it was fixed',
      () async {
        final File file = File(p.join(tempDirectory.path, 'fixed_therion'))
          ..writeAsStringSync('#!/bin/sh\nexit 0\n');

        Process.runSync('chmod', <String>['+x', file.path]);

        // Set first: a change of the path starts a check of its own.
        mpLocator.mpSettingsController.setString(
          MPSettingID.Therion_ExecutablePath,
          file.path,
        );

        // What the last check said: Therion failed to run, before it was
        // fixed.
        mpLocator.mpSettingsController.setTherionAvailableForTesting(
          false,
          failure: MPTherionRunFailure(
            executable: file.path,
            exitCode: 127,
            output: 'broken',
          ),
        );
        mpLocator.mpSettingsController
            .clearTherionAvailabilityOverrideForTesting();
        MPTherionRunner.clearSearchedTherionExecutablePathCache();

        expect(await MPDialogAux.isTherionAvailableRechecked(), isTrue);
        expect(mpLocator.mpSettingsController.isTherionAvailable, isTrue);
        expect(mpLocator.mpSettingsController.therionRunFailure, isNull);
      },
      skip: Platform.isWindows ? 'Uses shell scripts as executables' : false,
    );

    test('a configured Therion that does not exist is not a failure', () async {
      final String missingPath = p.join(tempDirectory.path, 'no_therion');

      mpLocator.mpSettingsController.setString(
        MPSettingID.Therion_ExecutablePath,
        missingPath,
      );

      final MPTherionAvailability availability =
          await MPTherionRunner.checkTherionAvailability();

      // The automatic probe may still find a Therion on PATH, working or not,
      // but the missing configured one is never the failure.
      expect(availability.failure?.executable, isNot(missingPath));
    });
  });

  group('Therion unavailable dialogs', () {
    setUp(() async {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      await mpLocator.mpSettingsController.initialized;
      mpLocator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
    });

    tearDown(() {
      mpLocator.mpSettingsController.setTherionAvailableForTesting(true);
    });

    testWidgets('a Therion that fails to run shows its own message', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      const MPTherionRunFailure failure = MPTherionRunFailure(
        executable: '/usr/local/bin/therion',
        exitCode: 127,
        output: 'therion: error while loading shared libraries: libfmt.so.11',
      );

      mpLocator.mpSettingsController.setTherionAvailableForTesting(
        false,
        failure: failure,
      );

      await tester.pumpWidget(const MapiahApp());
      await tester.pumpAndSettle();

      MPDialogAux.showTherionUnavailableDialog(
        tester.element(find.byType(TH2FileTabsPage)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MPTherionFailsToRunDialogWidget), findsOneWidget);
      expect(find.byType(MPHelpDialogWidget), findsNothing);
      expect(
        find.text(mpLocator.appLocalizations.mpTherionFailsToRun),
        findsOneWidget,
      );
      expect(
        find.text(
          mpLocator.appLocalizations.mpTherionFailsToRunMessage(
            failure.executable,
            failure.exitCode,
          ),
        ),
        findsOneWidget,
      );
      expect(find.text(failure.output), findsOneWidget);
      expect(
        tester.getSize(find.byType(MPTherionFailsToRunDialogWidget)).height,
        lessThan(1000),
      );

      await tester.tap(find.text(mpLocator.appLocalizations.buttonClose));
      await tester.pumpAndSettle();

      expect(find.byType(MPTherionFailsToRunDialogWidget), findsNothing);
    });

    testWidgets('the Therion not found dialog fits its short text', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      mpLocator.mpSettingsController.setTherionAvailableForTesting(false);

      await tester.pumpWidget(const MapiahApp());
      await tester.pumpAndSettle();

      MPDialogAux.showTherionUnavailableDialog(
        tester.element(find.byType(TH2FileTabsPage)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MPTherionFailsToRunDialogWidget), findsNothing);

      expect(find.byType(MPHelpDialogWidget), findsOneWidget);
      expect(tester.takeException(), isNull);

      // The title shows once: the page's own heading is left out.
      expect(find.text('No Therion found'), findsOneWidget);
      expect(
        find.textContaining('Therion download page', findRichText: true),
        findsOneWidget,
      );

      final double dialogHeight = tester
          .getSize(find.byType(MPHelpDialogWidget))
          .height;

      expect(dialogHeight, lessThan(1000));

      await tester.tap(find.text(mpLocator.appLocalizations.buttonClose));
      await tester.pumpAndSettle();

      expect(find.byType(MPHelpDialogWidget), findsNothing);
    });
  });
}
