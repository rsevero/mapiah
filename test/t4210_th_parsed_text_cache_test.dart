// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_parsed_text_cache.dart';
import 'package:mapiah/src/auxiliary/th_written_join_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _cave =
    'survey cave\n'
    '  centreline\n'
    '    data normal from to length compass clino\n'
    '    1 2 10 0 0\n'
    '    3 4 10 0 0\n'
    '  endcentreline\n'
    '  scrap s1\n'
    '  endscrap\n'
    '  scrap s2\n'
    '  endscrap\n'
    '  join s1 s2\n'
    'endsurvey\n';

/// The dialogs that write a line work it out at each letter typed, but parse
/// its file only once while it doesn't change.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  setUp(() {
    THParsedTextCache.clear();
    THParsedTextCache.parseCount = 0;
  });

  test('keeps the last texts used', () {
    final List<String> texts = <String>[
      for (int index = 0; index <= mpParsedTextCacheSize; index++)
        'survey s$index\nendsurvey\n',
    ];

    texts.take(mpParsedTextCacheSize).forEach(THParsedTextCache.elementsOf);
    THParsedTextCache.elementsOf(texts.first);
    expect(THParsedTextCache.parseCount, mpParsedTextCacheSize);

    /// The new text takes the place of the second one, used longest ago.
    THParsedTextCache.elementsOf(texts.last);
    THParsedTextCache.elementsOf(texts.first);
    expect(THParsedTextCache.parseCount, mpParsedTextCacheSize + 1);
    THParsedTextCache.elementsOf(texts[1]);
    expect(THParsedTextCache.parseCount, mpParsedTextCacheSize + 2);
  });

  group('the file is parsed once', () {
    final MPLocator locator = MPLocator();
    final THProjectController project = locator.thProjectController;
    late Directory dir;

    setUp(() async {
      locator.appLocalizations = AppLocalizationsEn();
      await locator.mpSettingsController.initialized;
      project.closeProject();
      locator.mpGeneralController.reset();
      dir = Directory.systemTemp.createTempSync('mapiah_parsed_text_cache_');
      File(p.join(dir.path, 'thconfig'))
          .writeAsStringSync('encoding UTF-8\nsource cave.th\n');
      File(p.join(dir.path, 'cave.th')).writeAsStringSync(_cave);
      await project.openProject(p.join(dir.path, 'thconfig'));
      THParsedTextCache.parseCount = 0;
    });

    tearDown(() {
      project.closeProject();
      locator.mpGeneralController.reset();
      THTestAux.deleteTempDirectory(dir);
    });

    test('for equate, and again when it changes', () {
      final List<THStationIndexEntry> stations = project.stationIndex.stations;

      String? lineWith(THStationIndexEntry second) {
        final List<THStationIndexEntry> pair = <THStationIndexEntry>[
          stations.first,
          second,
        ];

        return project
            .planEquate(
              stations: pair.map(THEquateStation.known).toList(),
              place: THEquateAux.candidatePlaces(
                stations: pair,
                root: project.projectRootNode,
              ).first,
            )
            ?.line
            .trim();
      }

      expect(lineWith(stations[1]), 'equate 1 2');
      expect(lineWith(stations[2]), 'equate 1 3');
      expect(THParsedTextCache.parseCount, 1);

      project.registerTextContentChange(
        canonicalPath: THProjectPathResolver.canonicalize(
          p.absolute(p.join(dir.path, 'cave.th')),
        ),
        content: '$_cave# note\n',
        expectedProjectEpoch: project.projectEpoch,
        expectedRootPath: project.rootConfigPath,
      );

      expect(lineWith(stations[2]), 'equate 1 3');
      expect(THParsedTextCache.parseCount, 2);
    });

    test('for join and for editing one', () async {
      final THJoinIndex index = (await project.joinIndex())!;
      final THWrittenJoin written = project.writtenJoins().single;
      final List<THJoinEntry> entries = THWrittenJoinAux.entriesOf(
        written,
        index,
      );

      THParsedTextCache.parseCount = 0;

      for (final int count in <int>[2, 3]) {
        expect(
          project.planJoin(
            entries: entries,
            place: THJoinAux.candidatePlaces(
              entries: entries,
              root: project.projectRootNode,
            ).first,
            count: count,
          ),
          isNotNull,
        );
        expect(
          project.planJoinEdit(
            written: written,
            entries: entries,
            isSmooth: true,
            count: count,
          ),
          isNotNull,
        );
      }

      expect(THParsedTextCache.parseCount, 1);
    });
  });
}
