// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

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
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/write_build_info.dart';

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

  group('scripts/write_build_info.dart reads git', () {
    test('a commit after a release, with uncommitted changes', () {
      final Map<String, Object?>? info = buildInfoFromGitOutputs(
        logOutput: 'f6277e7e\n2026-12-18T14:05:09-03:00\n',
        describeOutput: 'v1.5.0\n',
        pointsAtOutput: '',
        statusOutput: ' M lib/main.dart\n',
        branchOutput: 'feat_about_dialog_branch\n',
      );

      expect(info, <String, Object?>{
        'commit': 'f6277e7e',
        'branch': 'feat_about_dialog_branch',
        'commitDateTime': '2026-12-18T14:05:09-03:00',
        'latestRelease': 'v1.5.0',
        'exactReleaseTag': null,
        'uncommittedChanges': true,
      });
    });

    test('a commit exactly on a release tag', () {
      final Map<String, Object?>? info = buildInfoFromGitOutputs(
        logOutput: 'abc1234\n2026-01-02T03:04:05Z',
        describeOutput: 'v1.5.0\n',
        pointsAtOutput: 'v1.5.0-rc1\nv1.5.0\n',
        statusOutput: '',
      );

      expect(info!['exactReleaseTag'], 'v1.5.0');
      expect(info['uncommittedChanges'], isFalse);
    });

    test('the build copies the file the CI wrote before it', () {
      // A release built by Codemagic from the v1.6.0 tag showed "With
      // uncommitted changes": the build's own run of the script saw the
      // changes the workflow's earlier steps made. CI now runs the script
      // first, on the clean checkout, and the build copies its file.
      final Directory temp = Directory.systemTemp.createTempSync(
        'mapiah_t3653_',
      );
      addTearDown(() => temp.deleteSync(recursive: true));

      final String preWrittenPath = p.join(temp.path, 'build_info.json');
      final String outputPath = p.join(
        temp.path,
        'Mapiah.app',
        'Contents',
        'Resources',
        'build_info.json',
      );
      const String preWritten = '{"commit": "99f6c4fe"}\n';

      File(preWrittenPath).writeAsStringSync(preWritten);

      expect(
        preWrittenBuildInfo(
          outputPath: outputPath,
          environment: <String, String>{
            'MAPIAH_BUILD_INFO_FILE': preWrittenPath,
          },
        ),
        preWritten,
      );

      // Not set: a local build asks git.
      expect(
        preWrittenBuildInfo(
          outputPath: outputPath,
          environment: <String, String>{},
        ),
        isNull,
      );

      // The workflow's own first run writes the file the variable names.
      expect(
        preWrittenBuildInfo(
          outputPath: preWrittenPath,
          environment: <String, String>{
            'MAPIAH_BUILD_INFO_FILE': preWrittenPath,
          },
        ),
        isNull,
      );

      // A missing file: ask git instead.
      expect(
        preWrittenBuildInfo(
          outputPath: outputPath,
          environment: <String, String>{
            'MAPIAH_BUILD_INFO_FILE': p.join(temp.path, 'missing.json'),
          },
        ),
        isNull,
      );
    });

    test('on a detached HEAD, the branch comes from the CI', () {
      expect(
        branchName(
          branchOutput: 'HEAD\n',
          environment: <String, String>{
            'GITHUB_REF_TYPE': 'branch',
            'GITHUB_REF_NAME': 'main',
          },
        ),
        'main',
      );
      expect(
        branchName(
          branchOutput: 'HEAD',
          environment: <String, String>{
            'GITHUB_HEAD_REF': 'fix_46_xtherion_image_format',
            'GITHUB_REF_TYPE': 'branch',
            'GITHUB_REF_NAME': '123/merge',
          },
        ),
        'fix_46_xtherion_image_format',
      );
      expect(
        branchName(
          branchOutput: 'HEAD',
          environment: <String, String>{'CM_BRANCH': 'main'},
        ),
        'main',
      );
    });

    test('no branch on a detached HEAD outside CI or on a tag', () {
      expect(
        branchName(
          branchOutput: 'HEAD',
          environment: <String, String>{
            'GITHUB_REF_TYPE': 'tag',
            'GITHUB_REF_NAME': 'v1.5.0',
          },
        ),
        isNull,
      );
      expect(
        branchName(branchOutput: '', environment: <String, String>{}),
        isNull,
      );
    });

    test('nothing when the log output is not understood', () {
      expect(
        buildInfoFromGitOutputs(
          logOutput: 'fatal: not a git repository',
          describeOutput: '',
          pointsAtOutput: '',
          statusOutput: '',
        ),
        isNull,
      );
    });
  });

  group('build_info.json is read by the About dialog', () {
    test('a commit after a release, with uncommitted changes', () {
      final MPDevelopmentBuildInfo? info = MPDevelopmentBuildInfo.fromJson(
        <String, Object?>{
          'commit': 'f6277e7e',
          'branch': 'main',
          'commitDateTime': '2026-12-18T14:05:09-03:00',
          'latestRelease': 'v1.5.0',
          'exactReleaseTag': null,
          'uncommittedChanges': true,
        },
      );

      expect(info, isNotNull);
      expect(info!.latestRelease, 'v1.5.0');
      expect(info.commitId, 'f6277e7e');
      expect(info.branch, 'main');
      expect(info.commitDateTime.toUtc(), DateTime.utc(2026, 12, 18, 17, 5, 9));
      expect(info.hasUncommittedChanges, isTrue);
    });

    test('nothing for a build exactly on a release tag', () {
      expect(
        MPDevelopmentBuildInfo.fromJson(<String, Object?>{
          'commit': 'abc1234',
          'commitDateTime': '2026-01-02T03:04:05Z',
          'latestRelease': 'v1.5.0',
          'exactReleaseTag': 'v1.5.0',
          'uncommittedChanges': false,
        }),
        isNull,
      );
    });

    test('a release tag with uncommitted changes is still shown', () {
      final MPDevelopmentBuildInfo? info = MPDevelopmentBuildInfo.fromJson(
        <String, Object?>{
          'commit': 'abc1234',
          'commitDateTime': '2026-01-02T03:04:05Z',
          'latestRelease': 'v1.5.0',
          'exactReleaseTag': 'v1.5.0',
          'uncommittedChanges': true,
        },
      );

      expect(info, isNotNull);
      expect(info!.hasUncommittedChanges, isTrue);
    });

    test('nothing when the file is empty or not understood', () {
      expect(MPDevelopmentBuildInfo.fromJson(<String, Object?>{}), isNull);
      expect(MPDevelopmentBuildInfo.fromJson(<Object?>[]), isNull);
      expect(
        MPDevelopmentBuildInfo.fromJson(<String, Object?>{
          'commit': 'abc1234',
          'commitDateTime': 'yesterday',
        }),
        isNull,
      );
    });

    test('the file is next to the executable', () {
      expect(
        MPDevelopmentBuildInfo.buildInfoFilePath(
          executablePath: p.join('bundle', 'mapiah'),
          operatingSystem: 'linux',
        ),
        p.join('bundle', 'data', 'build_info.json'),
      );
      expect(
        MPDevelopmentBuildInfo.buildInfoFilePath(
          executablePath: p.join('Mapiah.app', 'Contents', 'MacOS', 'Mapiah'),
          operatingSystem: 'macos',
        ),
        p.join('Mapiah.app', 'Contents', 'Resources', 'build_info.json'),
      );
    });
  });

  testWidgets('About dialog shows the development build information', (
    WidgetTester tester,
  ) async {
    final MPDevelopmentBuildInfo info = MPDevelopmentBuildInfo(
      latestRelease: 'v1.5.0',
      commitId: 'f6277e7e',
      branch: 'feat_about_dialog_branch',
      commitDateTime: DateTime(2026, 12, 18, 14, 5),
      hasUncommittedChanges: true,
    );

    MPDevelopmentBuildInfo.setForTesting(info: info, isKnown: true);

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>(
          'TH2FileTabsPageAboutDialogDevelopmentBuildInfo',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('Development build'), findsOneWidget);
    expect(find.text('Based on release v1.5.0'), findsOneWidget);
    expect(find.text('Commit f6277e7e of 2026-12-18 14:05'), findsOneWidget);
    expect(find.text('Branch feat_about_dialog_branch'), findsOneWidget);
    expect(find.text('With uncommitted changes'), findsOneWidget);
  });

  testWidgets('About dialog omits it for a build exactly on a release', (
    WidgetTester tester,
  ) async {
    MPDevelopmentBuildInfo.setForTesting(info: null, isKnown: true);

    await openAboutDialog(tester);

    expect(
      find.byKey(
        const ValueKey<String>(
          'TH2FileTabsPageAboutDialogDevelopmentBuildInfo',
        ),
      ),
      findsNothing,
    );
  });
}
