// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_development_build_info.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

  setUp(() async {
    MPDialogAux.setNewVersionInfoForTesting(
      newVersionInfo: null,
      isKnown: true,
    );
    PackageInfo.setMockInitialValues(
      appName: 'Mapiah',
      packageName: 'mapiah',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      true,
    );
  });

  tearDown(() {
    MPDevelopmentBuildInfo.setForTesting(info: null, isKnown: false);
    MPDialogAux.setNewVersionInfoForTesting(
      newVersionInfo: null,
      isKnown: false,
    );
    mpLocator.thProjectController.closeProject();
  });

  Future<void> openAboutDialog(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const TH2FileTabsPage(),
      ),
    );
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey<String>('TH2FileTabsPageAboutButton')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('TH2FileTabsPageAboutDialog')),
      findsOneWidget,
    );
  }

  group('the development build information is read from git', () {
    test('with a release, a commit and uncommitted changes', () {
      final MPDevelopmentBuildInfo? info =
          MPDevelopmentBuildInfo.fromGitOutputs(
            logOutput: 'f6277e7e\n2026-12-18T14:05:09-03:00\n',
            describeOutput: 'v1.5.0\n',
            statusOutput: ' M lib/main.dart\n',
          );

      expect(info, isNotNull);
      expect(info!.latestRelease, 'v1.5.0');
      expect(info.commitId, 'f6277e7e');
      expect(
        info.commitDateTime.toUtc(),
        DateTime.utc(2026, 12, 18, 17, 5, 9),
      );
      expect(info.hasUncommittedChanges, isTrue);
    });

    test('without a release tag nor changes', () {
      final MPDevelopmentBuildInfo? info =
          MPDevelopmentBuildInfo.fromGitOutputs(
            logOutput: 'abc1234\n2026-01-02T03:04:05Z',
            describeOutput: '',
            statusOutput: '',
          );

      expect(info, isNotNull);
      expect(info!.latestRelease, isNull);
      expect(info.hasUncommittedChanges, isFalse);
    });

    test('nothing when the log output is not understood', () {
      expect(
        MPDevelopmentBuildInfo.fromGitOutputs(
          logOutput: 'fatal: not a git repository',
          describeOutput: '',
          statusOutput: '',
        ),
        isNull,
      );
    });
  });

  testWidgets('About dialog shows the development build information', (
    WidgetTester tester,
  ) async {
    final MPDevelopmentBuildInfo info = MPDevelopmentBuildInfo(
      latestRelease: 'v1.5.0',
      commitId: 'f6277e7e',
      commitDateTime: DateTime(2026, 12, 18, 14, 5),
      hasUncommittedChanges: true,
    );

    MPDevelopmentBuildInfo.setForTesting(info: info, isKnown: true);

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>('TH2FileTabsPageAboutDialogDevelopmentBuildInfo'),
      ),
      findsOneWidget,
    );
    expect(find.text('Development build'), findsOneWidget);
    expect(find.text('Based on release v1.5.0'), findsOneWidget);
    expect(find.text('Commit f6277e7e of 2026-12-18 14:05'), findsOneWidget);
    expect(find.text('With uncommitted changes'), findsOneWidget);
  });

  testWidgets('About dialog omits it outside development builds', (
    WidgetTester tester,
  ) async {
    MPDevelopmentBuildInfo.setForTesting(info: null, isKnown: true);

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>('TH2FileTabsPageAboutDialogDevelopmentBuildInfo'),
      ),
      findsNothing,
    );
  });
}
