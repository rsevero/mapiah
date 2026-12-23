// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/elements/xvi/xvi_shot.dart';
import 'package:mapiah/src/mp_file_read_write/xvi_file_parser.dart';

void main() {
  (XVIFile?, bool, List<String>) parse(String shots) => XVIFileParser().parse(
    'outlined.xvi',
    fileBytes: Uint8List.fromList(
      utf8.encode(
        'set XVIgrids {1.0 m}\n'
        'set XVIstations {\n  {0.00 0.00 1}\n}\n'
        'set XVIshots {\n$shots}\n'
        'set XVIsketchlines {\n}\n'
        'set XVIgrid {0.0 0.0 10.0 0.0 0.0 10.0 2 2}\n',
      ),
    ),
  );

  const String plainShot = '  {  0.00  0.00  10.00  5.00}\n';
  const String outlinedShot =
      '  { 10.00  5.00  20.00  5.50  9.0 6.0  21.0 6.5  21.0 4.5  9.0 4.0}\n';

  test('reads the line and the outline of the shots', () {
    final (XVIFile? file, bool isSuccessful, List<String> errors) = parse(
      '$plainShot$outlinedShot$plainShot',
    );

    expect(errors, isEmpty);
    expect(isSuccessful, isTrue);
    expect(file!.shots, hasLength(3));
    expect(file.shots[1].start.coordinates, const Offset(10, 5));
    expect(file.shots[1].end.coordinates, const Offset(20, 5.5));
    expect(file.shots[0].outline, isEmpty);
    expect(
      file.shots[1].outline.map((corner) => corner.coordinates),
      const <Offset>[
        Offset(9, 6),
        Offset(21, 6.5),
        Offset(21, 4.5),
        Offset(9, 4),
      ],
    );
    expect(file.stations, hasLength(1));
  });

  test('keeps the outline in the map of a shot and compares it', () {
    final (XVIFile? file, _, _) = parse(outlinedShot);
    final XVIShot shot = file!.shots.single;

    expect(XVIShot.fromJson(shot.toJson()), shot);
    expect(shot.copyWith(outline: const []) == shot, isFalse);
  });

  test('refuses a shot with another number of values', () {
    for (final String shot in <String>['{0 0 1}\n', '{0 0 1 1 2 2}\n']) {
      final (_, bool isSuccessful, List<String> errors) = parse(shot);

      expect(isSuccessful, isFalse);
      expect(errors, hasLength(1));
    }
  });
}
