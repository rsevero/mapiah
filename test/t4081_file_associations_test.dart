// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_system_open_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

/// File associations plan (`docs/plans/2026-12-13-file-associations.md`),
/// phase 1: the packaging files of the 3 platforms declare `.th`, `.th2`
/// and `.thconfig`, startup takes several files, and macOS hands files over
/// a method channel.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const List<String> extensions = <String>['th', 'th2', 'thconfig'];
  const List<String> mimeTypes = <String>[
    'text/x-therion-th',
    'text/x-therion-th2',
    'text/x-therion-thconfig',
  ];

  group('Linux', () {
    test('the MIME file defines the 3 types by their globs', () {
      final String mime = File(
        p.join('packaging', 'linux', '$mpApplicationID.mime.xml'),
      ).readAsStringSync();

      for (int i = 0; i < extensions.length; i++) {
        final RegExpMatch? type = RegExp(
          '<mime-type type="${mimeTypes[i]}">(.*?)</mime-type>',
          dotAll: true,
        ).firstMatch(mime);

        expect(type, isNotNull, reason: mimeTypes[i]);
        expect(
          type!.group(1),
          contains('<glob pattern="*.${extensions[i]}"/>'),
          reason: mimeTypes[i],
        );
        expect(
          type.group(1),
          contains('<sub-class-of type="text/plain"/>'),
          reason: mimeTypes[i],
        );
      }

      expect(mime, contains('<glob pattern="thconfig"/>'));
    });

    test('both desktop entries open the 3 types, several files at once', () {
      for (final String folder in <String>['flatpak', 'appimage']) {
        final List<String> lines = File(
          p.join('packaging', 'linux', folder, '$mpApplicationID.desktop'),
        ).readAsLinesSync();
        final String mimeLine = lines.firstWhere(
          (String line) => line.startsWith('MimeType='),
          orElse: () => '',
        );
        final String execLine = lines.firstWhere(
          (String line) => line.startsWith('Exec='),
        );

        expect(
          mimeLine.substring('MimeType='.length).split(';')
            ..removeWhere((String type) => type.isEmpty),
          unorderedEquals(mimeTypes),
          reason: folder,
        );
        expect(execLine, endsWith(' %F'), reason: folder);
      }
    });

    test('the metainfo provides the 3 types', () {
      final String metainfo = File(
        p.join('packaging', 'linux', '$mpApplicationID.metainfo.xml'),
      ).readAsStringSync();

      for (final String type in mimeTypes) {
        expect(metainfo, contains('<mediatype>$type</mediatype>'));
      }
    });

    test('the Flatpak and the AppImage install the MIME file', () {
      final String flatpak = File(
        p.join(
          'packaging',
          'linux',
          'flatpak',
          'built-locally',
          '$mpApplicationID.yml',
        ),
      ).readAsStringSync();
      final String appImage = File('AppImageBuilder.yml').readAsStringSync();

      expect(
        flatpak,
        contains(
          'install -Dm644 packaging/linux/$mpApplicationID.mime.xml '
          '/app/share/mime/packages/$mpApplicationID.xml',
        ),
      );
      expect(
        appImage,
        contains(
          'cp packaging/linux/$mpApplicationID.mime.xml '
          'AppDir/usr/share/mime/packages/$mpApplicationID.xml',
        ),
      );
    });
  });

  test('the Windows installer registers the 3 extensions', () {
    final String iss = File(p.join('packaging', 'windows', 'mapiah.iss'))
        .readAsStringSync();

    expect(iss, contains('ChangesAssociations=yes'));

    for (final String extension in extensions) {
      final String progID = 'Mapiah.$extension';

      expect(
        iss,
        contains(
          'Subkey: "Software\\Classes\\.$extension"; ValueType: string; '
          'ValueName: ""; ValueData: "$progID"',
        ),
        reason: extension,
      );
      expect(
        iss,
        contains(
          'Subkey: "Software\\Classes\\.$extension\\OpenWithProgids"; '
          'ValueType: string; ValueName: "$progID"',
        ),
        reason: extension,
      );
      expect(
        iss,
        contains(
          'Subkey: "Software\\Classes\\$progID\\shell\\open\\command"; '
          'ValueType: string; ValueName: ""; '
          'ValueData: """{app}\\mapiah.exe"" ""%1"""',
        ),
        reason: extension,
      );
      expect(
        iss,
        contains(
          'Subkey: "Software\\Classes\\Applications\\mapiah.exe\\SupportedTypes"; '
          'ValueType: string; ValueName: ".$extension"',
        ),
        reason: extension,
      );
    }
  });

  test('macOS declares the 3 extensions as documents Mapiah opens', () {
    final String plist = File(p.join('macos', 'Runner', 'Info.plist'))
        .readAsStringSync();

    expect(plist, contains('<key>CFBundleDocumentTypes</key>'));
    expect(plist, contains('<key>UTExportedTypeDeclarations</key>'));

    for (final String extension in extensions) {
      final String uti = 'org.mapiah.therion-$extension';

      expect(plist, contains('<string>$uti</string>'), reason: extension);
      expect(plist, contains('<string>$extension</string>'), reason: extension);
    }

    final String appDelegate = File(
      p.join('macos', 'Runner', 'AppDelegate.swift'),
    ).readAsStringSync();

    expect(appDelegate, contains(MPSystemOpenFilesAux.channelName));
    expect(appDelegate, contains(MPSystemOpenFilesAux.takePendingFilesMethod));
    expect(appDelegate, contains(MPSystemOpenFilesAux.openFilesMethod));
  });

  group('MPOpenFileAux.startupFilesFrom', () {
    test('opens every .th2 and only the first project file', () {
      final MPStartupFiles files = MPOpenFileAux.startupFilesFrom(<String>[
        '/a/one.th2',
        '/a/cave.thconfig',
        '/a/two.TH2',
        '/a/data.th',
        '/a/thconfig',
      ]);

      expect(files.th2Paths, <String>['/a/one.th2', '/a/two.TH2']);
      expect(files.projectPath, '/a/cave.thconfig');
      expect(files.skippedProjectPaths, <String>['/a/data.th', '/a/thconfig']);
    });

    test('no paths: nothing to open', () {
      final MPStartupFiles files = MPOpenFileAux.startupFilesFrom(<String>[]);

      expect(files.th2Paths, isEmpty);
      expect(files.projectPath, isNull);
      expect(files.skippedProjectPaths, isEmpty);
    });
  });

  group('MPSystemOpenFilesAux', () {
    const MethodChannel channel = MPSystemOpenFilesAux.channel;
    final bool Function() originalIsSupported =
        MPSystemOpenFilesAux.isSupported;

    tearDown(() {
      MPSystemOpenFilesAux.isSupported = originalIsSupported;
      MPSystemOpenFilesAux.stopListening();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('takes the files macOS sent before Dart asked', () async {
      MPSystemOpenFilesAux.isSupported = () => true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            expect(call.method, MPSystemOpenFilesAux.takePendingFilesMethod);

            return <String>['/a/one.th2', '/a/cave.thconfig'];
          });

      expect(await MPSystemOpenFilesAux.takePendingFiles(), <String>[
        '/a/one.th2',
        '/a/cave.thconfig',
      ]);
    });

    test('asks nothing where the platform sends no files', () async {
      bool asked = false;

      MPSystemOpenFilesAux.isSupported = () => false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            asked = true;

            return <String>['/a/one.th2'];
          });

      expect(await MPSystemOpenFilesAux.takePendingFiles(), isEmpty);
      expect(asked, isFalse);
    });

    test('no native side: no files', () async {
      MPSystemOpenFilesAux.isSupported = () => true;

      expect(await MPSystemOpenFilesAux.takePendingFiles(), isEmpty);
    });

    test('opens the files macOS sends while Mapiah runs', () async {
      final List<String> opened = <String>[];

      MPSystemOpenFilesAux.isSupported = () => true;
      MPSystemOpenFilesAux.listen((List<String> paths) async {
        opened.addAll(paths);
      });

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            MPSystemOpenFilesAux.channelName,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall(MPSystemOpenFilesAux.openFilesMethod, <String>[
                '/a/one.th2',
                '/a/data.th',
              ]),
            ),
            (ByteData? _) {},
          );

      expect(opened, <String>['/a/one.th2', '/a/data.th']);
    });
  });
}
