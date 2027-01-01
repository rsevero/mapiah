// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart' show FlutterVersion;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_build_description.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_telemetry_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_url_text_widget.dart';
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

  group('the platform line', () {
    final AppLocalizations en = AppLocalizationsEn();

    test('names the platform, the package and the window mode', () {
      expect(
        MPBuildDescription.platformDescription(
          appLocalizations: en,
          isWeb: false,
          isWasm: false,
          targetPlatform: TargetPlatform.linux,
          package: MPBuildPackage.appImage,
          supportsMultipleWindows: false,
        ),
        'Platform: Linux, AppImage, single window',
      );
      expect(
        MPBuildDescription.platformDescription(
          appLocalizations: en,
          isWeb: false,
          isWasm: false,
          targetPlatform: TargetPlatform.windows,
          package: MPBuildPackage.windowsInstaller,
          supportsMultipleWindows: true,
        ),
        'Platform: Windows, installer, multiple windows',
      );
      expect(
        MPBuildDescription.platformDescription(
          appLocalizations: en,
          isWeb: false,
          isWasm: false,
          targetPlatform: TargetPlatform.macOS,
          package: MPBuildPackage.macOSDmg,
          supportsMultipleWindows: false,
        ),
        'Platform: macOS, DMG, single window',
      );
    });

    test(
      'names the deb, the rpm and the tar.xz by the file in the package',
      () {
        String describe(String marker) =>
            MPBuildDescription.platformDescription(
              appLocalizations: en,
              isWeb: false,
              isWasm: false,
              targetPlatform: TargetPlatform.linux,
              package: MPBuildDescription.packageFromLinuxMarker(marker),
              supportsMultipleWindows: false,
            );

        expect(describe('aur'), 'Platform: Linux, AUR, single window');
        expect(describe('deb'), 'Platform: Linux, deb, single window');
        expect(describe('rpm'), 'Platform: Linux, rpm, single window');
        expect(describe('tarball'), 'Platform: Linux, tar.xz, single window');
        expect(describe(''), 'Platform: Linux, single window');
        expect(describe('other'), 'Platform: Linux, single window');
      },
    );

    test('telemetry has a build type for each Linux package', () {
      expect(
        MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.appImage),
        'AppImage',
      );
      expect(MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.aur), 'aur');
      expect(MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.deb), 'deb');
      expect(
        MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.flatpak),
        'Flatpak',
      );
      expect(MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.rpm), 'rpm');
      expect(
        MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.tarball),
        'tar.xz',
      );
      expect(
        MPTelemetryControllerBase.buildTypeOf(MPBuildPackage.windowsInstaller),
        'Other',
      );
      expect(MPTelemetryControllerBase.buildTypeOf(null), 'Other');
    });

    test('leaves the package out when there is none', () {
      expect(
        MPBuildDescription.platformDescription(
          appLocalizations: en,
          isWeb: false,
          isWasm: false,
          targetPlatform: TargetPlatform.linux,
          package: null,
          supportsMultipleWindows: false,
        ),
        'Platform: Linux, single window',
      );
    });

    test('tells JavaScript and WebAssembly web builds apart', () {
      expect(
        MPBuildDescription.platformName(
          isWeb: true,
          isWasm: false,
          targetPlatform: TargetPlatform.linux,
        ),
        'Web (JavaScript)',
      );
      expect(
        MPBuildDescription.platformName(
          isWeb: true,
          isWasm: true,
          targetPlatform: TargetPlatform.windows,
        ),
        'Web (WebAssembly)',
      );
    });
  });

  testWidgets('About dialog shows the platform and the build mode', (
    WidgetTester tester,
  ) async {
    await openAboutDialog(tester);

    expect(
      find.byKey(const ValueKey<String>('TH2FileTabsPageAboutDialogPlatform')),
      findsOneWidget,
    );
    expect(
      find.text(
        MPBuildDescription.currentPlatformDescription(
          appLocalizations: AppLocalizationsEn(),
          supportsMultipleWindows: false,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Build mode: debug'), findsOneWidget);
  });

  testWidgets('About dialog shows the Flutter and Dart versions that compiled '
      'it, which the flutter tool sets by itself', (WidgetTester tester) async {
    await openAboutDialog(tester);

    expect(FlutterVersion.version, isNotNull);
    expect(FlutterVersion.dartVersion, isNotNull);
    expect(
      find.text(
        'Compiled with Flutter ${FlutterVersion.version} and Dart '
        '${FlutterVersion.dartVersion}',
      ),
      findsOneWidget,
    );
  });

  // The name and the URL of a release are optional, and this test runs when
  // each release is built, so it follows the ones of the current release.
  testWidgets('About dialog shows the release name as the link to its URL', (
    WidgetTester tester,
  ) async {
    await openAboutDialog(tester);

    final Finder nameLink = find.widgetWithText(MPURLTextWidget, mpReleaseName);

    if (mpReleaseName.isEmpty) {
      expect(find.text('The '), findsNothing);
      expect(find.text(' release'), findsNothing);
    } else if (mpReleaseURL.isEmpty) {
      expect(nameLink, findsNothing);
      expect(find.text('The $mpReleaseName release'), findsOneWidget);
    } else {
      expect(tester.widget<MPURLTextWidget>(nameLink).url, mpReleaseURL);
      expect(find.text('The '), findsOneWidget);
      expect(find.text(' release'), findsOneWidget);
      expect(find.textContaining(mpReleaseURL), findsNothing);
    }
  });

  test('without both versions there is no line for them', () {
    String? describe(String? flutterVersion, String? dartVersion) =>
        MPBuildDescription.compilerDescription(
          appLocalizations: AppLocalizationsEn(),
          flutterVersion: flutterVersion,
          dartVersion: dartVersion,
        );

    expect(
      describe('3.50.4', '3.14.4'),
      'Compiled with Flutter 3.50.4 and Dart 3.14.4',
    );
    expect(describe(null, '3.14.4'), isNull);
    expect(describe('3.50.4', null), isNull);
  });
}
