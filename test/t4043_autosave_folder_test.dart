// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// Auto save plan (§3 decision 3, §5.1, §6): each platform's folder for the
/// backups, chosen by a pure function so every platform is tested anywhere.
void main() {
  group('Linux', () {
    test('uses XDG_STATE_HOME when it is set', () {
      expect(
        MPDirectoryAux.autosaveBaseFor(
          platform: 'linux',
          environment: <String, String>{'XDG_STATE_HOME': '/xdg/state'},
          applicationSupportPath: '/home/u/.local/share/$mpApplicationID',
          home: '/home/u',
        ),
        '/xdg/state/$mpApplicationID',
      );
    });

    test('falls back to ~/.local/state without XDG_STATE_HOME', () {
      expect(
        MPDirectoryAux.autosaveBaseFor(
          platform: 'linux',
          environment: <String, String>{},
          applicationSupportPath: '/home/u/.local/share/$mpApplicationID',
          home: '/home/u',
        ),
        '/home/u/.local/state/$mpApplicationID',
      );
    });

    test('ignores an empty or relative XDG_STATE_HOME, as the spec says', () {
      for (final String value in <String>['', 'relative/state']) {
        expect(
          MPDirectoryAux.autosaveBaseFor(
            platform: 'linux',
            environment: <String, String>{'XDG_STATE_HOME': value},
            applicationSupportPath: '/home/u/.local/share/$mpApplicationID',
            home: '/home/u',
          ),
          '/home/u/.local/state/$mpApplicationID',
          reason: value,
        );
      }
    });
  });

  test('macOS uses the application support folder as given', () {
    const String support =
        '/Users/u/Library/Containers/$mpApplicationID/Data/Library/'
        'Application Support/$mpApplicationID';

    expect(
      MPDirectoryAux.autosaveBaseFor(
        platform: 'macos',
        environment: <String, String>{},
        applicationSupportPath: support,
        home: '/Users/u',
      ),
      support,
    );
  });

  group('Windows', () {
    const String appData = r'C:\Users\u\AppData\Roaming';
    const String localAppData = r'C:\Users\u\AppData\Local';
    const String support = '$appData\\Mapiah developers\\Mapiah';

    test('moves the application support folder to Local AppData', () {
      expect(
        MPDirectoryAux.autosaveBaseFor(
          platform: 'windows',
          environment: <String, String>{
            'APPDATA': appData,
            'LOCALAPPDATA': localAppData,
          },
          applicationSupportPath: support,
          home: r'C:\Users\u',
        ),
        '$localAppData\\Mapiah developers\\Mapiah',
      );
    });

    test('falls back to the application support folder', () {
      final Map<String, Map<String, String>> cases =
          <String, Map<String, String>>{
            'no LOCALAPPDATA': <String, String>{'APPDATA': appData},
            'no APPDATA': <String, String>{'LOCALAPPDATA': localAppData},
            'not under APPDATA': <String, String>{
              'APPDATA': r'D:\Elsewhere',
              'LOCALAPPDATA': localAppData,
            },
          };

      for (final MapEntry<String, Map<String, String>> entry in cases.entries) {
        expect(
          MPDirectoryAux.autosaveBaseFor(
            platform: 'windows',
            environment: entry.value,
            applicationSupportPath: support,
            home: r'C:\Users\u',
          ),
          support,
          reason: entry.key,
        );
      }
    });
  });

  test('the folder name is Autosave', () {
    expect(mpAutosaveDirectory, 'Autosave');
  });
}
