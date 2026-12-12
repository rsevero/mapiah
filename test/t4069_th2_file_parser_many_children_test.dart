// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';

import 'th_test_aux.dart';

/// A scrap with [pointCount] points followed by a line with [linePointCount]
/// line points, so both the scrap and the line have many children.
String _manyChildrenFixture({
  required int pointCount,
  required int linePointCount,
}) {
  final StringBuffer buffer = StringBuffer()
    ..write('encoding utf-8\n')
    ..write('scrap s1\n');

  for (int i = 0; i < pointCount; i++) {
    buffer.write('  point $i ${i * 2} station -name p$i\n');
  }

  buffer.write('  line wall -id w1\n');

  for (int i = 0; i < linePointCount; i++) {
    buffer.write('    $i ${i * 3}\n');
  }

  buffer
    ..write('  endline\n')
    ..write('endscrap\n');

  return buffer.toString();
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  test('a scrap and a line with many children keep their children in file '
      'order and round-trip unchanged', () async {
    const int pointCount = 3000;
    const int linePointCount = 3000;
    final String contents = _manyChildrenFixture(
      pointCount: pointCount,
      linePointCount: linePointCount,
    );
    final TH2FileParser parser = TH2FileParser();
    final (
      TH2File th2File,
      bool isSuccessful,
      List<String> errors,
    ) = await parser.parse(
      '/tmp/mapiah-t4069.th2',
      fileBytes: Uint8List.fromList(utf8.encode(contents)),
    );

    expect(isSuccessful, isTrue, reason: errors.join('\n'));

    final THScrap scrap = th2File.getScraps().single;
    final List<THElement> scrapChildren = scrap.childrenMPIDs
        .map(th2File.elementByMPID)
        .toList();
    final List<THPoint> points = scrapChildren.whereType<THPoint>().toList();

    expect(points, hasLength(pointCount));
    for (int i = 0; i < pointCount; i++) {
      expect(points[i].position.coordinates.dx, i.toDouble());
    }
    expect(scrapChildren.last, isA<THEndscrap>());
    expect(scrap.childrenMPIDs.toSet(), hasLength(scrap.childrenMPIDs.length));

    final THLine line = scrapChildren.whereType<THLine>().single;
    final List<THLineSegment> segments = line.getLineSegments(th2File);

    expect(segments, hasLength(linePointCount));
    for (int i = 0; i < linePointCount; i++) {
      expect(segments[i].endPoint.coordinates.dy, (i * 3).toDouble());
    }
    expect(th2File.elementByMPID(line.childrenMPIDs.last), isA<THEndline>());

    for (final THElement child in scrapChildren) {
      expect(child.parentMPID, scrap.mpID);
    }

    final TH2FileWriter writer = TH2FileWriter();

    expect(
      writer.serialize(
        th2File,
        includeEmptyLines: true,
        useOriginalRepresentation: true,
        lineEnding: mpUnixLineBreak,
      ),
      contents,
    );
  });
}
