// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_linux_settings_store.dart';
import 'package:mapiah/src/auxiliary/mp_settings_migration_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences_platform_interface/types.dart';

/// The settings of Linux in the folders of the XDG specification, and their
/// move from the file of the older versions (Linux guidelines, decision 4).
void main() {
  const SharedPreferencesOptions options = SharedPreferencesOptions();
  const GetPreferencesParameters everything = GetPreferencesParameters(
    filter: PreferencesFilters(),
  );
  const Map<String, Object> oldSettings = <String, Object>{
    'Main_LocaleID': 'pt',
    'TH2Edit_LineThickness': 2.0,
    'TH2Edit_ShowLoupe': true,
    'Internal_DefaultPointOptions': <String>['station'],
    'Internal_RecentProjects': <String>['/caves/a.thconfig'],
    'Internal_LastUpdateCheckMS': 1234567890123,
    'Internal_LastNewVersionCheckMS': 5,
  };

  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('mapiah_t4220_'));
  tearDown(() => root.deleteSync(recursive: true));

  String folder(String name) => p.join(root.path, name);

  File settingsFile() => File(
    p.join(
      folder('config'),
      mpApplicationID,
      MPSettingsMigrationAux.settingsFileName,
    ),
  );
  File stateFile() => File(
    p.join(
      folder('state'),
      mpApplicationID,
      MPSettingsMigrationAux.stateFileName,
    ),
  );
  File oldFile([String applicationID = mpApplicationID]) => File(
    p.join(
      folder('data'),
      applicationID,
      MPSettingsMigrationAux.oldSettingsFileName,
    ),
  );

  void write(File file, Object content) => file
    ..createSync(recursive: true)
    ..writeAsStringSync((content is String) ? content : json.encode(content));

  Map<String, dynamic> read(File file) =>
      json.decode(file.readAsStringSync()) as Map<String, dynamic>;

  MPLinuxSettingsStore open() => MPSettingsMigrationAux.openLinuxSettings(
    configHome: folder('config'),
    stateHome: folder('state'),
    dataHome: folder('data'),
  );

  Future<Map<String, Object>> valuesOf(MPLinuxSettingsStore store) =>
      store.getPreferences(everything, options);

  test('every setting goes to one of the two files', () {
    final Set<String> stateKeys = MPSettingID.values
        .map((MPSettingID id) => id.name)
        .where(MPLinuxSettingsStore.isStateKey)
        .toSet();

    expect(stateKeys, <String>{
      'Internal_LastNewVersionReportMS',
      'Internal_LastSingleWindowDialogMS',
      'Internal_LastUpdateCheckMS',
      'Internal_LastUpdateCheckFailureReportMS',
      'Internal_LoupePosition',
      'Internal_ProjectTreeViews',
      'Internal_RecentProjects',
      'Internal_TelemetryCurrentDate',
      'Internal_TelemetryCurrentDayTH2Files',
      'Internal_TelemetryCurrentDayTH2OpenCount',
      'Internal_TelemetryCurrentDayTH2TimeSecs',
      'Internal_TelemetryCurrentDayTHConfigFiles',
      'Internal_TelemetryCurrentDayTherionRunCount',
      'Internal_TelemetryCurrentDayTherionTimeSecs',
      'Internal_TelemetryPendingRecords',
      'Internal_WindowPlacement',
    });
  });

  test('a new user gets no file until a setting changes', () async {
    final MPLinuxSettingsStore store = open();

    expect(await valuesOf(store), isEmpty);
    expect(root.listSync(), isEmpty);

    await store.setString('Main_LocaleID', 'pt', options);
    expect(read(settingsFile()), <String, Object>{'Main_LocaleID': 'pt'});
    expect(stateFile().existsSync(), isFalse);
  });

  for (final String applicationID in <String>[
    mpApplicationID,
    mpLegacyApplicationID,
  ]) {
    test(
      'the settings of $applicationID move, and the old file stays',
      () async {
        write(oldFile(applicationID), oldSettings);

        expect(await valuesOf(open()), oldSettings);
        expect(read(settingsFile()).keys, <String>[
          'Main_LocaleID',
          'TH2Edit_LineThickness',
          'TH2Edit_ShowLoupe',
          'Internal_DefaultPointOptions',
        ]);
        expect(read(stateFile()).keys, <String>[
          'Internal_RecentProjects',
          'Internal_LastUpdateCheckMS',
          'Internal_LastNewVersionCheckMS',
        ]);
        expect(read(oldFile(applicationID)), oldSettings);

        /// Read back from the new files, with the same types.
        final MPLinuxSettingsStore again = open();

        expect(await valuesOf(again), oldSettings);
        expect(await again.getDouble('TH2Edit_LineThickness', options), 2.0);
        expect(
          await again.getStringList('Internal_RecentProjects', options),
          <String>['/caves/a.thconfig'],
        );
      },
    );
  }

  test('the settings of the last versions win over those of 1.3', () async {
    write(oldFile(), <String, Object>{'Main_LocaleID': 'fr'});
    write(oldFile(mpLegacyApplicationID), oldSettings);

    expect(await valuesOf(open()), <String, Object>{'Main_LocaleID': 'fr'});
  });

  test('only the missing file is made from the old settings', () async {
    write(oldFile(), oldSettings);
    write(settingsFile(), <String, Object>{'Main_LocaleID': 'en'});

    final Map<String, Object> values = await valuesOf(open());

    expect(values['Main_LocaleID'], 'en');
    expect(values.containsKey('TH2Edit_ShowLoupe'), isFalse);
    expect(values['Internal_LastUpdateCheckMS'], 1234567890123);
    expect(stateFile().existsSync(), isTrue);
  });

  test('a copy that fails still uses the old settings, and the next start '
      'tries again', () async {
    write(oldFile(), oldSettings);

    /// A file where the folder should be makes the write fail everywhere.
    final File blocker = File(folder('config'))..writeAsStringSync('x');

    expect(await valuesOf(open()), oldSettings);
    expect(settingsFile().existsSync(), isFalse);

    blocker.deleteSync();
    expect(await valuesOf(open()), oldSettings);
    expect(read(settingsFile())['Main_LocaleID'], 'pt');
  });

  test('an old file that is not JSON gives the default settings', () async {
    write(oldFile(), '{"Main_LocaleID":');

    expect(await valuesOf(open()), isEmpty);
    expect(settingsFile().existsSync(), isFalse);
    expect(stateFile().existsSync(), isFalse);
    expect(oldFile().existsSync(), isTrue);
  });

  test('a new file that is not JSON is set aside', () async {
    write(oldFile(), oldSettings);
    write(settingsFile(), 'broken');

    expect(await valuesOf(open()), oldSettings);
    expect(
      File('${settingsFile().path}${MPSettingsMigrationAux.brokenFileSuffix}')
          .readAsStringSync(),
      'broken',
    );
    expect(read(settingsFile())['Main_LocaleID'], 'pt');
  });

  test('changes are written, without a temporary file left', () async {
    final MPLinuxSettingsStore store = open();

    await store.setDouble('TH2Edit_LineThickness', 3, options);
    await store.setStringList('Internal_RecentProjects', <String>[
      'a',
    ], options);
    await store.setInt('TH2Edit_AreaPatternOpacityPercent', 40, options);
    await store.setBool('TH2Edit_ShowLoupe', false, options);
    expect(await valuesOf(open()), await valuesOf(store));
    expect(await open().getDouble('TH2Edit_LineThickness', options), 3.0);

    await store.clear(
      const ClearPreferencesParameters(
        filter: PreferencesFilters(
          allowList: <String>{'TH2Edit_ShowLoupe', 'Internal_RecentProjects'},
        ),
      ),
      options,
    );
    expect((await valuesOf(open())).keys, <String>[
      'TH2Edit_LineThickness',
      'TH2Edit_AreaPatternOpacityPercent',
    ]);
    expect(settingsFile().parent.listSync(), hasLength(1));
    expect(stateFile().parent.listSync(), hasLength(1));
  });

  test('an unchanged value writes nothing', () async {
    write(settingsFile(), '{"Main_LocaleID":"pt"}');
    write(stateFile(), '{"Internal_RecentProjects":["a"]}');

    final MPLinuxSettingsStore store = open();

    await store.setString('Main_LocaleID', 'pt', options);
    await store.setStringList('Internal_RecentProjects', <String>[
      'a',
    ], options);
    expect(settingsFile().readAsStringSync(), '{"Main_LocaleID":"pt"}');
    expect(stateFile().readAsStringSync(), '{"Internal_RecentProjects":["a"]}');
  });

  test('a write that fails keeps the value for the session', () async {
    final MPLinuxSettingsStore store = open();

    File(folder('config')).writeAsStringSync('x');
    await store.setString('Main_LocaleID', 'pt', options);
    expect(await store.getString('Main_LocaleID', options), 'pt');
  });

  test('XDG_CONFIG_HOME is used only when it is an absolute path', () {
    String configHome(Map<String, String> environment) =>
        MPDirectoryAux.xdgConfigHome(environment, home: '/home/u');

    expect(
      configHome(<String, String>{'XDG_CONFIG_HOME': '/xdg/config'}),
      '/xdg/config',
    );
    for (final Map<String, String> environment in <Map<String, String>>[
      <String, String>{},
      <String, String>{'XDG_CONFIG_HOME': ''},
      <String, String>{'XDG_CONFIG_HOME': 'relative'},
    ]) {
      expect(configHome(environment), '/home/u/.config');
    }
  });
}
