// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';

/// Open loose files plan (decision 1, §5): what a picked file is, by its
/// extension.
void main() {
  group('MPOpenFileAux.kindOf', () {
    final Map<String, MPOpenFileKind> cases = <String, MPOpenFileKind>{
      '/cave/plan.th2': MPOpenFileKind.th2,
      '/cave/PLAN.TH2': MPOpenFileKind.th2,
      '/cave/plan.Th2': MPOpenFileKind.th2,
      '/cave/cave.th': MPOpenFileKind.data,
      '/cave/CAVE.TH': MPOpenFileKind.data,
      '/cave/cave.Th': MPOpenFileKind.data,
      '/cave/cave.thconfig': MPOpenFileKind.config,
      '/cave/thconfig': MPOpenFileKind.config,
      '/cave/config.txt': MPOpenFileKind.config,
      '/cave/cave.th.bak': MPOpenFileKind.config,
      '/cave.th/thconfig': MPOpenFileKind.config,
      r'C:\cave\plan.th2': MPOpenFileKind.th2,
    };

    for (final MapEntry<String, MPOpenFileKind> entry in cases.entries) {
      test('${entry.key} is ${entry.value.name}', () {
        expect(MPOpenFileAux.kindOf(entry.key), entry.value);
      });
    }
  });

  group('MPOpenFileAux.shapeFor', () {
    test('config and data projects get their shapes; .th2 none', () {
      expect(
        MPOpenFileAux.shapeFor(MPOpenFileKind.config),
        THProjectShape.config,
      );
      expect(MPOpenFileAux.shapeFor(MPOpenFileKind.data), THProjectShape.data);
      expect(MPOpenFileAux.shapeFor(MPOpenFileKind.th2), isNull);
    });

    test('shapeForPath combines kindOf and shapeFor', () {
      expect(MPOpenFileAux.shapeForPath('/a/thconfig'), THProjectShape.config);
      expect(MPOpenFileAux.shapeForPath('/a/cave.th'), THProjectShape.data);
      expect(MPOpenFileAux.shapeForPath('/a/plan.th2'), isNull);
    });
  });
}
