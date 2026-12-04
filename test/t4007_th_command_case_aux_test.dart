// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_command_case_aux.dart';

void main() {
  List<String> findingsOf(String content) => THCommandCaseAux.find(content)
      .map(
        (THCommandCaseFinding finding) =>
            '${finding.lineNumber}:${finding.command}',
      )
      .toList();

  group('THCommandCaseAux.find', () {
    test('finds command words not in lowercase', () {
      expect(
        findingsOf('INPUT a.th\ninput b.th\n  Survey s\nendsurvey\n'),
        <String>['1:INPUT', '3:Survey'],
      );
    });

    test('ignores unknown words, comments and empty lines', () {
      expect(
        findingsOf('Unknown x\n# INPUT x\n\n  \nsurvey s # INPUT\n'),
        <String>[],
      );
    });

    test('checks only the closing line of map, scrap and layout blocks', () {
      expect(
        findingsOf(
          'map m\n  Survey\nENDMAP\n'
          'scrap s\n  Input x\nendscrap\n'
          'layout l\n  Maps on\nEndLayout\n',
        ),
        <String>['3:ENDMAP', '9:EndLayout'],
      );
    });

    test('a map or scrap without an id opens no block', () {
      expect(findingsOf('map\nINPUT x\n'), <String>['2:INPUT']);
    });

    test('skips the lines of comment blocks', () {
      expect(findingsOf('comment\n  INPUT x\nendcomment\nINPUT y\n'), <String>[
        '4:INPUT',
      ]);
    });

    test('joins continued lines and reports the first one', () {
      expect(findingsOf('x\nIN\\\nPUT a.th\n'), <String>['2:INPUT']);
    });
  });
}
