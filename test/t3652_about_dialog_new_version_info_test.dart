// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_version_check_aux.dart';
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
  const String releaseUrl =
      'https://github.com/rsevero/mapiah/releases/tag/v9.9.9';

  setUp(() async {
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

  final Future<bool> Function({
    required String tagName,
    required String version,
  })
  originalPackageReleaseAvailableCheck =
      MPDialogAux.isPackageReleaseAvailableCheck;

  tearDown(() {
    MPDialogAux.isPackageReleaseAvailableCheck =
        originalPackageReleaseAvailableCheck;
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

  testWidgets('About dialog shows the newer version information', (
    WidgetTester tester,
  ) async {
    MPDialogAux.setNewVersionInfoForTesting(
      newVersionInfo: const MPNewVersionInfo(
        currentVersion: '1.0.0',
        latestVersion: '9.9.9',
        tagName: 'v9.9.9',
        releaseUrl: releaseUrl,
        newerVersionCount: 3,
        commitsBehind: 42,
        daysOld: 7,
      ),
      isKnown: true,
    );

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>('TH2FileTabsPageAboutDialogNewVersionInfo'),
      ),
      findsOneWidget,
    );
    expect(find.text('3 newer Mapiah versions available'), findsOneWidget);
    expect(find.textContaining('Latest: 9.9.9 (v9.9.9)'), findsOneWidget);
    expect(find.textContaining(releaseUrl), findsOneWidget);
    expect(
      find.textContaining('42 commits and 7 days behind the latest release'),
      findsOneWidget,
    );
  });

  testWidgets('About dialog omits it when there is no newer version', (
    WidgetTester tester,
  ) async {
    MPDialogAux.setNewVersionInfoForTesting(
      newVersionInfo: null,
      isKnown: true,
    );

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>('TH2FileTabsPageAboutDialogNewVersionInfo'),
      ),
      findsNothing,
    );
  });

  group('a check replaces the newer version information', () {
    const MPNewVersionInfo oldInfo = MPNewVersionInfo(
      currentVersion: '1.0.0',
      latestVersion: '1.1.0',
      tagName: 'v1.1.0',
      releaseUrl: 'https://github.com/rsevero/mapiah/releases/tag/v1.1.0',
      newerVersionCount: 1,
    );

    setUp(() {
      MPDialogAux.setNewVersionInfoForTesting(
        newVersionInfo: oldInfo,
        isKnown: true,
      );
    });

    test('it is cleared when there is no newer version', () async {
      final MPNewVersionInfo? result =
          await MPDialogAux.updateNewVersionInfoFromSummary(<dynamic>[
            <String, Object>{'name': 'v1.0.0'},
            <String, Object>{'name': 'v0.9.0'},
          ]);

      expect(result, isNull);
      expect(MPDialogAux.knownNewVersionInfo, isNull);
      expect(await MPDialogAux.getNewVersionInfo(), isNull);
    });

    test('it is cleared when there is no stable version', () async {
      final MPNewVersionInfo? result =
          await MPDialogAux.updateNewVersionInfoFromSummary(<dynamic>[
            <String, Object>{'name': 'v2.0.0-rc1'},
          ]);

      expect(result, isNull);
      expect(MPDialogAux.knownNewVersionInfo, isNull);
    });

    test('it is replaced when there is a newer version', () async {
      final MPNewVersionInfo? result =
          await MPDialogAux.updateNewVersionInfoFromSummary(<dynamic>[
            <String, Object>{'name': 'v1.2.0'},
            <String, Object>{'name': 'v1.1.0'},
            <String, Object>{'name': 'v1.0.0'},
          ]);

      expect(result, isNotNull);
      expect(result!.latestVersion, '1.2.0');
      expect(result.newerVersionCount, 2);
      expect(MPDialogAux.knownNewVersionInfo, same(result));
    });
  });

  group('the package of the newer version', () {
    const List<dynamic> summary = <dynamic>[
      <String, Object>{'name': 'v1.2.0'},
      <String, Object>{'name': 'v1.0.0'},
    ];

    test('is checked only when there is a newer version', () async {
      int checkCount = 0;

      MPDialogAux.isPackageReleaseAvailableCheck =
          ({required String tagName, required String version}) async {
            checkCount += 1;

            return true;
          };

      await MPDialogAux.updateNewVersionInfoFromSummary(<dynamic>[
        <String, Object>{'name': 'v1.0.0'},
      ]);

      expect(checkCount, 0);

      await MPDialogAux.updateNewVersionInfoFromSummary(summary);

      expect(checkCount, 1);
    });

    test('is checked for the latest release', () async {
      String? checkedTagName;
      String? checkedVersion;

      MPDialogAux.isPackageReleaseAvailableCheck =
          ({required String tagName, required String version}) async {
            checkedTagName = tagName;
            checkedVersion = version;

            return true;
          };

      final MPNewVersionInfo? result =
          await MPDialogAux.updateNewVersionInfoFromSummary(summary);

      expect(result, isNotNull);
      expect(checkedTagName, 'v1.2.0');
      expect(checkedVersion, '1.2.0');
    });

    test('not available yet hides the newer version for now', () async {
      MPDialogAux.isPackageReleaseAvailableCheck = ({
        required String tagName,
        required String version,
      }) async => false;

      final MPNewVersionInfo? result =
          await MPDialogAux.updateNewVersionInfoFromSummary(summary);

      expect(result, isNull);
      expect(MPDialogAux.knownNewVersionInfo, isNull);

      // A later check, once the package is uploaded, reports it.
      MPDialogAux.isPackageReleaseAvailableCheck = ({
        required String tagName,
        required String version,
      }) async => true;

      final MPNewVersionInfo? laterResult =
          await MPDialogAux.updateNewVersionInfoFromSummary(summary);

      expect(laterResult, isNotNull);
      expect(laterResult!.latestVersion, '1.2.0');
    });
  });
}
