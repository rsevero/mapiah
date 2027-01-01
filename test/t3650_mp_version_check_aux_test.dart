// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_build_description.dart';
import 'package:mapiah/src/auxiliary/mp_version_check_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('countNewerVersions', () {
    test('counts only newer stable tags', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.42'},
        <String, dynamic>{'name': 'v0.2.41'},
        <String, dynamic>{'name': 'v0.2.40-rc11'},
        <String, dynamic>{'name': 'v0.2.40'},
        <String, dynamic>{'name': 'v0.2.39'},
      ];

      final int newerVersionCount = countNewerVersions(
        tags: tags,
        currentVersion: '0.2.40',
      );

      expect(newerVersionCount, 2);
    });

    test('returns zero when current version is not stable', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.41'},
      ];

      final int newerVersionCount = countNewerVersions(
        tags: tags,
        currentVersion: '0.2.40-rc11',
      );

      expect(newerVersionCount, 0);
    });
  });

  group('summarizeNewerVersions', () {
    test('tracks the latest stable tag and ignores invalid tags', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.41'},
        <String, dynamic>{'name': 'v0.2.43-rc1'},
        <String, dynamic>{'name': 'v0.2.42'},
        <String, dynamic>{'name': 'invalid'},
      ];

      final MPVersionCheckResult? versionCheckResult = summarizeNewerVersions(
        tags: tags,
        currentVersion: '0.2.40',
      );

      expect(versionCheckResult, isNotNull);
      expect(versionCheckResult!.latestStableTagName, 'v0.2.42');
      expect(versionCheckResult.latestStableVersion, '0.2.42');
      expect(versionCheckResult.newerVersionCount, 2);
    });
  });

  group('releaseAssetNameForPackage', () {
    String? assetName(
      MPBuildPackage package, {
      bool isMultiWindow = false,
      bool isArm64 = false,
    }) => releaseAssetNameForPackage(
      package: package,
      tagName: 'v1.7.0',
      version: '1.7.0',
      isMultiWindow: isMultiWindow,
      isArm64: isArm64,
    );

    test('matches the names the release workflows upload', () {
      expect(
        assetName(MPBuildPackage.appImage),
        'Mapiah-1.7.0-linux-x86_64.AppImage',
      );
      expect(assetName(MPBuildPackage.deb), 'Mapiah-1.7.0-linux-amd64.deb');
      expect(assetName(MPBuildPackage.rpm), 'Mapiah-1.7.0-linux-x86_64.rpm');
      expect(
        assetName(MPBuildPackage.tarball),
        'Mapiah-1.7.0-linux-x86_64.tar.xz',
      );
      expect(
        assetName(MPBuildPackage.macOSDmg),
        'Mapiah-v1.7.0-macOS-universal.dmg',
      );
      expect(
        assetName(MPBuildPackage.windowsInstaller),
        'Mapiah-v1.7.0-windows-x64.exe',
      );
    });

    test('matches the names of the Multiwindow build', () {
      expect(
        assetName(MPBuildPackage.appImage, isMultiWindow: true),
        'Mapiah-multiwindow-1.7.0-linux-x86_64.AppImage',
      );
      expect(
        assetName(MPBuildPackage.macOSDmg, isMultiWindow: true),
        'Mapiah-multiwindow-v1.7.0-macOS-universal.dmg',
      );
      expect(
        assetName(MPBuildPackage.windowsInstaller, isMultiWindow: true),
        'Mapiah-multiwindow-v1.7.0-windows-x64.exe',
      );
      expect(
        assetName(MPBuildPackage.tarball, isMultiWindow: true),
        'Mapiah-multiwindow-1.7.0-linux-x86_64.tar.xz',
      );
    });

    test('matches the names of the files for ARM', () {
      expect(
        assetName(MPBuildPackage.deb, isArm64: true),
        'Mapiah-1.7.0-linux-arm64.deb',
      );
      expect(
        assetName(MPBuildPackage.rpm, isArm64: true),
        'Mapiah-1.7.0-linux-aarch64.rpm',
      );
      expect(
        assetName(MPBuildPackage.tarball, isArm64: true),
        'Mapiah-1.7.0-linux-aarch64.tar.xz',
      );

      /// Not that of Intel and AMD, which doesn't run there.
      expect(
        assetName(MPBuildPackage.appImage, isArm64: true),
        'Mapiah-1.7.0-linux-aarch64.AppImage',
      );

      expect(
        assetName(MPBuildPackage.windowsInstaller, isArm64: true),
        'Mapiah-v1.7.0-windows-arm64.exe',
      );
      expect(
        assetName(
          MPBuildPackage.windowsInstaller,
          isMultiWindow: true,
          isArm64: true,
        ),
        'Mapiah-multiwindow-v1.7.0-windows-arm64.exe',
      );

      /// One file for both architectures.
      expect(
        assetName(MPBuildPackage.macOSDmg, isArm64: true),
        assetName(MPBuildPackage.macOSDmg),
      );
    });

    test('is null for the Flatpak and the AUR package, not on the release '
        'page', () {
      expect(assetName(MPBuildPackage.flatpak), isNull);
      expect(assetName(MPBuildPackage.aur), isNull);
    });
  });

  test('the Windows installers have the names Mapiah looks for', () {
    final String script = File('packaging/windows/mapiah.iss')
        .readAsStringSync();

    expect(
      script,
      contains(
        'OutputBaseFilename={#OutputPrefix}-v{#AppVersion}-windows-{#Arch}',
      ),
    );

    for (final String suffix in <String>[
      mpMapiahReleaseAssetWindowsInstallerSuffix,
      mpMapiahReleaseAssetWindowsInstallerArm64Suffix,
    ]) {
      final String arch = suffix
          .replaceFirst('-windows-', '')
          .replaceFirst('.exe', '');

      expect(script, contains('#define Arch "$arch"'));
    }
  });

  /// t4180 checks their names, on Linux, by running the script.
  test('the deb, the rpm and the tar.xz have the package file Mapiah '
      'looks for', () {
    final String script = File('packaging/linux/native/build_packages.sh')
        .readAsStringSync();

    for (final String marker in <String>[
      mpLinuxPackageMarkerDeb,
      mpLinuxPackageMarkerRpm,
      mpLinuxPackageMarkerTarball,
    ]) {
      expect(script, contains("printf '$marker\\n' > bundle/data/package"));
    }
  });

  test('the AUR packages have the names, the package file and the debs Mapiah '
      'looks for', () {
    final String recipe = File('packaging/linux/aur/PKGBUILD.in')
        .readAsStringSync();
    final String script = File('packaging/linux/aur/make_aur_package.sh')
        .readAsStringSync();

    expect(recipe, contains('pkgname=@NAME@-bin\n'));

    for (final (bool isMultiWindow, String filePrefix) in <(bool, String)>[
      (false, mpMapiahReleaseAssetPrefix),
      (
        true,
        '$mpMapiahReleaseAssetPrefix$mpMapiahReleaseAssetMultiWindowInfix',
      ),
    ]) {
      final String name = aurPackageName(isMultiWindow: isMultiWindow);

      expect(script, contains('NAME=${name.replaceFirst('-bin', '')}\n'));
      expect(script, contains('FILE_PREFIX=$filePrefix\n'));
    }

    expect(
      recipe,
      contains(
        "printf '$mpLinuxPackageMarkerAur\\n' > "
        '"\$pkgdir/usr/lib/@NAME@/data/package"',
      ),
    );
    expect(
      recipe,
      contains(
        '/v\$pkgver/@FILE_PREFIX@\$pkgver'
        '$mpMapiahReleaseAssetDebSuffix"',
      ),
    );
  });

  group('newVersionPageURL', () {
    String pageURL(MPBuildPackage? package, {bool isMultiWindow = false}) =>
        newVersionPageURL(
          package: package,
          tagName: 'v2.0.1',
          isMultiWindow: isMultiWindow,
        );

    test('is the AUR page of its own package for the AUR packages', () {
      expect(
        pageURL(MPBuildPackage.aur),
        'https://aur.archlinux.org/packages/mapiah-bin',
      );
      expect(
        pageURL(MPBuildPackage.aur, isMultiWindow: true),
        'https://aur.archlinux.org/packages/mapiah-multiwindow-bin',
      );
    });

    test('is the GitHub release page for any other build', () {
      for (final MPBuildPackage? package in <MPBuildPackage?>[
        null,
        ...MPBuildPackage.values,
      ]) {
        if (package == MPBuildPackage.aur) {
          continue;
        }

        expect(
          pageURL(package),
          'https://github.com/rsevero/mapiah/releases/tag/v2.0.1',
          reason: '$package',
        );
      }
    });
  });

  group('isAurPackageUpToDate', () {
    bool isUpToDate(
      List<Map<String, Object>> packages, {
      int statusCode = 200,
      String packageName = mpMapiahAurPackageName,
    }) => isAurPackageUpToDate(
      packageName: packageName,
      statusCode: statusCode,
      body: jsonEncode(<String, Object>{'results': packages}),
      version: '1.8.0',
    );

    Map<String, Object> package(String version, {String? name}) =>
        <String, Object>{
          'Name': name ?? mpMapiahAurPackageName,
          'Version': version,
        };

    test('is true when the AUR has the version or a later one', () {
      expect(isUpToDate(<Map<String, Object>>[package('1.8.0-1')]), isTrue);
      expect(isUpToDate(<Map<String, Object>>[package('1.8.0-3')]), isTrue);
      expect(isUpToDate(<Map<String, Object>>[package('1.10.0-1')]), isTrue);
    });

    test('each app looks for its own package', () {
      final List<Map<String, Object>> packages = <Map<String, Object>>[
        package('1.8.0-1'),
        package('1.7.0-1', name: mpMapiahMultiWindowAurPackageName),
      ];

      expect(isUpToDate(packages), isTrue);
      expect(
        isUpToDate(packages, packageName: mpMapiahMultiWindowAurPackageName),
        isFalse,
      );
    });

    test('is false when the AUR still has an earlier version', () {
      expect(isUpToDate(<Map<String, Object>>[package('1.7.9-2')]), isFalse);
    });

    test('is false when the answer has no version of the package', () {
      expect(isUpToDate(<Map<String, Object>>[]), isFalse);
      expect(
        isUpToDate(<Map<String, Object>>[package('1.8.0-1', name: 'mapiah')]),
        isFalse,
      );
      expect(isUpToDate(<Map<String, Object>>[package('')]), isFalse);
      expect(
        isUpToDate(<Map<String, Object>>[package('1.8.0-1')], statusCode: 503),
        isFalse,
      );
      expect(
        isAurPackageUpToDate(
          packageName: mpMapiahAurPackageName,
          statusCode: 200,
          body: '[]',
          version: '1.8.0',
        ),
        isFalse,
      );
    });
  });

  test('each app and architecture has its own version file in the Flatpak '
      'repository', () {
    final String workflow = File('.github/workflows/linux.yml')
        .readAsStringSync();

    for (final (bool isMultiWindow, bool isArm64, String name)
        in <(bool, bool, String)>[
          (false, false, 'mapiah_version.json'),
          (false, true, 'mapiah_version_aarch64.json'),
          (true, false, 'mapiah_multiwindow_version.json'),
          (true, true, 'mapiah_multiwindow_version_aarch64.json'),
        ]) {
      expect(
        flatpakVersionMarkerURL(isMultiWindow: isMultiWindow, isArm64: isArm64),
        'https://flatpak.mapiah.org/$name',
      );
      expect(workflow, contains('write_version_marker $name\n'));
    }
  });

  /// Without it, a build doesn't know which file to wait for, and tells about
  /// a new version before it can be downloaded.
  test('every release build is told which package it is', () {
    for (final (String path, String build, String define)
        in <(String, String, String)>[
          ('.github/workflows/linux.yml', 'linux', 'isAppImage'),
          ('.github/workflows/windows.yml', 'windows', 'isWindowsInstaller'),
          ('.github/workflows/macos.yml', 'macos', 'isMacOSDmg'),
          ('codemagic.yaml', 'macos', 'isMacOSDmg'),
        ]) {
      final String workflow = File(path).readAsStringSync();

      for (final String flavor in <String>['', ' --flavor multiwindow']) {
        expect(
          workflow,
          contains(
            'flutter build $build --release$flavor --dart-define=$define=true',
          ),
          reason: path,
        );
      }
    }
  });

  /// On Windows, the Multiwindow build deletes the regular one.
  test('the Windows installer is made before the Multiwindow build', () {
    final String workflow = File('.github/workflows/windows.yml')
        .readAsStringSync();
    final int installer = workflow.indexOf(
      '- name: Create Inno Setup installer\n',
    );

    expect(installer, isNonNegative);
    expect(
      workflow.indexOf('flutter build windows --release --flavor multiwindow'),
      greaterThan(installer),
    );
  });

  group('isReleaseAssetAvailable', () {
    const String assetName = 'Mapiah-v1.7.0-windows-x64.exe';

    String releaseBody(List<Map<String, Object>> assets) {
      return jsonEncode(<String, Object>{
        'tag_name': 'v1.7.0',
        'assets': assets,
      });
    }

    bool isAvailable({required int statusCode, required String body}) {
      return isReleaseAssetAvailable(
        statusCode: statusCode,
        body: body,
        assetName: assetName,
      );
    }

    test('is true when the asset is uploaded', () {
      expect(
        isAvailable(
          statusCode: 200,
          body: releaseBody(<Map<String, Object>>[
            <String, Object>{
              'name': 'Mapiah-1.7.0-linux-x86_64.AppImage',
              'state': 'uploaded',
            },
            <String, Object>{'name': assetName, 'state': 'uploaded'},
          ]),
        ),
        isTrue,
      );
    });

    test('is false when only other packages are uploaded', () {
      expect(
        isAvailable(
          statusCode: 200,
          body: releaseBody(<Map<String, Object>>[
            <String, Object>{
              'name': 'Mapiah-1.7.0-linux-x86_64.AppImage',
              'state': 'uploaded',
            },
          ]),
        ),
        isFalse,
      );
    });

    test('is false while the asset is still being uploaded', () {
      expect(
        isAvailable(
          statusCode: 200,
          body: releaseBody(<Map<String, Object>>[
            <String, Object>{'name': assetName, 'state': 'starter'},
          ]),
        ),
        isFalse,
      );
    });

    test('is false when the release does not exist yet', () {
      expect(
        isAvailable(statusCode: 404, body: '{"message": "Not Found"}'),
        isFalse,
      );
    });

    test('is false when the answer cannot be understood', () {
      expect(
        isAvailable(statusCode: 403, body: '{"message": "rate limit"}'),
        isFalse,
      );
      expect(isAvailable(statusCode: 200, body: 'not json'), isFalse);
      expect(isAvailable(statusCode: 200, body: '[]'), isFalse);
      expect(isAvailable(statusCode: 200, body: '{}'), isFalse);
    });
  });

  group('isReleaseAvailableForWeb', () {
    final DateTime now = DateTime.utc(2026, 12, 20, 12);

    bool isAvailable({required int statusCode, required String body}) {
      return isReleaseAvailableForWeb(
        statusCode: statusCode,
        body: body,
        now: now,
      );
    }

    String releaseBody(Object? publishedAt) {
      return jsonEncode(<String, Object?>{
        'tag_name': 'v1.7.0',
        'published_at': publishedAt,
        'assets': <Object>[],
      });
    }

    test('is true when published at least 1 hour ago', () {
      expect(
        isAvailable(statusCode: 200, body: releaseBody('2026-12-20T11:00:00Z')),
        isTrue,
      );
      expect(
        isAvailable(statusCode: 200, body: releaseBody('2026-12-19T08:00:00Z')),
        isTrue,
      );
    });

    test('is false when published less than 1 hour ago', () {
      expect(
        isAvailable(statusCode: 200, body: releaseBody('2026-12-20T11:00:01Z')),
        isFalse,
      );
    });

    test('is false when not published or not found', () {
      expect(isAvailable(statusCode: 200, body: releaseBody(null)), isFalse);
      expect(
        isAvailable(statusCode: 404, body: '{"message": "Not Found"}'),
        isFalse,
      );
    });

    test('is false when the answer cannot be understood', () {
      expect(
        isAvailable(statusCode: 403, body: '{"message": "rate limit"}'),
        isFalse,
      );
      expect(isAvailable(statusCode: 200, body: 'not json'), isFalse);
      expect(isAvailable(statusCode: 200, body: releaseBody('soon')), isFalse);
    });
  });

  group('isFlatpakRepositoryUpToDate', () {
    bool isUpToDate({required int statusCode, required String body}) {
      return isFlatpakRepositoryUpToDate(
        statusCode: statusCode,
        body: body,
        version: '1.7.0',
      );
    }

    String markerBody(String version) {
      return jsonEncode(<String, String>{
        'tag': 'v$version',
        'version': version,
      });
    }

    test('is true when the repository serves the version or a later one', () {
      expect(isUpToDate(statusCode: 200, body: markerBody('1.7.0')), isTrue);
      expect(isUpToDate(statusCode: 200, body: markerBody('1.7.1')), isTrue);
    });

    test('is false when the repository serves an earlier version', () {
      expect(isUpToDate(statusCode: 200, body: markerBody('1.6.0')), isFalse);
    });

    test('is false when there is no marker', () {
      expect(isUpToDate(statusCode: 404, body: 'Not Found'), isFalse);
    });

    test('is false when the answer cannot be understood', () {
      expect(isUpToDate(statusCode: 500, body: ''), isFalse);
      expect(isUpToDate(statusCode: 200, body: 'not json'), isFalse);
      expect(isUpToDate(statusCode: 200, body: '{}'), isFalse);
    });
  });

  group('claimUpdateCheck', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstCheck = DateTime.utc(2026, 12, 5, 10);

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{MPSettingID.Internal_LastUpdateCheckMS.name},
        ),
      );
    });

    Future<bool> claim(DateTime now, {bool ignorePause = false}) {
      return claimUpdateCheck(prefs: prefs, now: now, ignorePause: ignorePause);
    }

    test('checks for new versions at most once every hour', () async {
      final bool first = await claim(firstCheck);
      final bool aMinuteLater = await claim(
        firstCheck.add(const Duration(minutes: 1)),
      );
      final bool almostAnHourLater = await claim(
        firstCheck.add(const Duration(minutes: 59, seconds: 59)),
      );
      final bool anHourLater = await claim(
        firstCheck.add(const Duration(hours: 1)),
      );

      expect(first, isTrue);
      expect(aMinuteLater, isFalse);
      expect(almostAnHourLater, isFalse);
      expect(anHourLater, isTrue);
    });

    test('ignoring the pause always checks', () async {
      await claim(firstCheck);

      final bool again = await claim(
        firstCheck.add(const Duration(minutes: 1)),
        ignorePause: true,
      );

      expect(again, isTrue);
    });
  });

  group('claimNewVersionReport', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstReport = DateTime.utc(2026, 12, 5, 10);
    final DateTime oneHourLater = firstReport.add(const Duration(hours: 1));

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{MPSettingID.Internal_LastNewVersionReportMS.name},
        ),
      );
    });

    Future<bool> claim(
      DateTime now, {
      int newerVersionCount = 1,
      bool ignorePause = false,
    }) {
      return claimNewVersionReport(
        prefs: prefs,
        now: now,
        newerVersionCount: newerVersionCount,
        ignorePause: ignorePause,
      );
    }

    test('reports a new version at most once every 24 hours', () async {
      final bool first = await claim(firstReport);
      final bool hourLater = await claim(oneHourLater);
      final bool almostADayLater = await claim(
        firstReport.add(const Duration(hours: 23, minutes: 59)),
      );
      final bool aDayLater = await claim(
        firstReport.add(const Duration(hours: 24)),
      );

      expect(first, isTrue);
      expect(hourLater, isFalse);
      expect(almostADayLater, isFalse);
      expect(aDayLater, isTrue);
    });

    test('three newer versions still respect the pause', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, newerVersionCount: 3), isFalse);
    });

    test('more than three newer versions are reported every time', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, newerVersionCount: 4), isTrue);
    });

    test('ignoring the pause always reports', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, ignorePause: true), isTrue);
    });
  });

  group('claimUpdateCheckFailureReport', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstFailure = DateTime.utc(2026, 12, 5, 10);

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{
            MPSettingID.Internal_LastUpdateCheckFailureReportMS.name,
          },
        ),
      );
    });

    Future<bool> claim(DateTime now, {bool ignorePause = false}) {
      return claimUpdateCheckFailureReport(
        prefs: prefs,
        now: now,
        ignorePause: ignorePause,
      );
    }

    test('reports a failure at most once every 24 hours', () async {
      final bool first = await claim(firstFailure);
      final bool oneHourLater = await claim(
        firstFailure.add(const Duration(hours: 1)),
      );
      final bool almostADayLater = await claim(
        firstFailure.add(const Duration(hours: 23, minutes: 59)),
      );
      final bool aDayLater = await claim(
        firstFailure.add(const Duration(hours: 24)),
      );

      expect(first, isTrue);
      expect(oneHourLater, isFalse);
      expect(almostADayLater, isFalse);
      expect(aDayLater, isTrue);
    });

    test('ignoring the pause always reports', () async {
      await claim(firstFailure);

      final bool again = await claim(
        firstFailure.add(const Duration(hours: 1)),
        ignorePause: true,
      );

      expect(again, isTrue);
    });
  });
}
