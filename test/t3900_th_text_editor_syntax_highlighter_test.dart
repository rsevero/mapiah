// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:material_ui/material_ui.dart' show TextRange;

void main() {
  String textAt(String source, THTextEditorToken token) =>
      source.substring(token.start, token.end);

  List<THTextEditorToken> tokensOfType(
    String source,
    THTextEditorTokenType type,
  ) {
    return tokenizeTherionText(source)
        .where((THTextEditorToken token) => token.type == type)
        .toList();
  }

  group('tokenizeTherionText', () {
    test('classifies a full-line comment', () {
      const String source = '# a comment';
      final List<THTextEditorToken> comments = tokensOfType(
        source,
        THTextEditorTokenType.comment,
      );

      expect(comments, hasLength(1));
      expect(textAt(source, comments.single), source);
    });

    test('classifies single- and double-quoted strings', () {
      const String source = "cs 'UTM 33N' \"another string\"";
      final List<THTextEditorToken> strings = tokensOfType(
        source,
        THTextEditorTokenType.string,
      );

      expect(strings, hasLength(2));
      expect(textAt(source, strings[0]), "'UTM 33N'");
      expect(textAt(source, strings[1]), '"another string"');
    });

    test('classifies integers, decimals, and exponents as numbers', () {
      const String source = '10 -3.14 6.02e23';
      final List<THTextEditorToken> numbers = tokensOfType(
        source,
        THTextEditorTokenType.number,
      );

      expect(numbers, hasLength(3));
      expect(textAt(source, numbers[0]), '10');
      expect(textAt(source, numbers[1]), '-3.14');
      expect(textAt(source, numbers[2]), '6.02e23');
    });

    test('classifies every number form Therion reads', () {
      const String source = '.5 5. +2 -.25 1e3 1.5E-2 +3.e+1';
      final List<THTextEditorToken> numbers = tokensOfType(
        source,
        THTextEditorTokenType.number,
      );

      expect(numbers.map((THTextEditorToken t) => textAt(source, t)), <String>[
        '.5',
        '5.',
        '+2',
        '-.25',
        '1e3',
        '1.5E-2',
        '+3.e+1',
      ]);
    });

    test('classifies numbers inside brackets and before comments', () {
      const String source = '-length [10 .5] 3.#note';
      final List<THTextEditorToken> numbers = tokensOfType(
        source,
        THTextEditorTokenType.number,
      );

      expect(numbers.map((THTextEditorToken t) => textAt(source, t)), <String>[
        '10',
        '.5',
        '3.',
      ]);
    });

    test('does not colour pieces of words as numbers', () {
      const String source = '-date 2024.01.02 a.5 x-1 5m 1.2.3 1..2';
      final List<THTextEditorToken> numbers = tokensOfType(
        source,
        THTextEditorTokenType.number,
      );

      expect(numbers, isEmpty);
    });

    test('reads a word that is not a number as one plain token', () {
      const String source = '2024.01.02';
      final List<THTextEditorToken> tokens = tokenizeTherionText(source);

      expect(tokens, hasLength(1));
      expect(tokens.single.type, THTextEditorTokenType.plain);
      expect(textAt(source, tokens.single), source);
    });

    test('keeps station@survey references whole', () {
      const String source = 'equate 1.5@cave .5@cave 2024.01@a.b';
      final List<THTextEditorToken> stationReferences = tokensOfType(
        source,
        THTextEditorTokenType.stationReference,
      );

      expect(
        stationReferences.map((THTextEditorToken t) => textAt(source, t)),
        <String>['1.5@cave', '.5@cave', '2024.01@a.b'],
      );
      expect(tokensOfType(source, THTextEditorTokenType.number), isEmpty);
    });

    test('classifies station@survey references', () {
      const String source = 'equate station1@cave.passage station2@cave';
      final List<THTextEditorToken> stationReferences = tokensOfType(
        source,
        THTextEditorTokenType.stationReference,
      );

      expect(stationReferences, hasLength(2));
      expect(textAt(source, stationReferences[0]), 'station1@cave.passage');
      expect(textAt(source, stationReferences[1]), 'station2@cave');
    });

    test('classifies known block/end keywords case-insensitively', () {
      const String source = 'Survey one\nendsurvey';
      final List<THTextEditorToken> keywords = tokensOfType(
        source,
        THTextEditorTokenType.keyword,
      );

      expect(keywords, hasLength(2));
      expect(textAt(source, keywords[0]), 'Survey');
      expect(textAt(source, keywords[1]), 'endsurvey');
    });

    test('classifies -option tokens', () {
      const String source = 'scrap s1 -projection plan';
      final List<THTextEditorToken> options = tokensOfType(
        source,
        THTextEditorTokenType.option,
      );

      expect(options, hasLength(1));
      expect(textAt(source, options.single), '-projection');
    });

    test('classifies other identifiers as plain text', () {
      const String source = 'somethingUnknown';
      final List<THTextEditorToken> plain = tokensOfType(
        source,
        THTextEditorTokenType.plain,
      );

      expect(plain, hasLength(1));
      expect(textAt(source, plain.single), source);
    });

    test('a malformed line still receives lexical coloring', () {
      const String source = 'survey ((unbalanced';
      final List<THTextEditorToken> tokens = tokenizeTherionText(source);

      expect(tokens.first.type, THTextEditorTokenType.keyword);
      expect(
        tokens.any(
          (THTextEditorToken token) =>
              token.type == THTextEditorTokenType.punctuation,
        ),
        isTrue,
      );
    });

    test('handles multi-line input with correct absolute offsets', () {
      const String source = 'survey one\n  -title "Cave One"\nendsurvey';
      final List<THTextEditorToken> tokens = tokenizeTherionText(source);
      final THTextEditorToken lastToken = tokens.last;

      expect(textAt(source, lastToken), 'endsurvey');
      expect(lastToken.start, source.lastIndexOf('endsurvey'));
    });

    test('an empty string tokenizes to no tokens', () {
      expect(tokenizeTherionText(''), isEmpty);
    });

    test('a character of two UTF-16 code units is never split', () {
      for (final String source in <String>[
        '😀',
        'survey 😀 x',
        'survey 😀😀',
        'a😀b',
        '-😀',
        '12😀 3',
        '[😀]',
        '"😀" # 😀',
      ]) {
        for (final THTextEditorLanguage language
            in THTextEditorLanguage.values) {
          final Set<int> characterStarts = <int>{source.length};
          int offset = 0;

          for (final int rune in source.runes) {
            characterStarts.add(offset);
            offset += String.fromCharCode(rune).length;
          }

          for (final THTextEditorToken token in tokenizeTherionText(
            source,
            language: language,
          )) {
            expect(
              characterStarts,
              containsAll(<int>[token.start, token.end]),
              reason: '$language $source',
            );
          }
        }
      }

      expect(
        tokenizeTherionText('😀 x').first,
        const THTextEditorToken(
          start: 0,
          end: 2,
          type: THTextEditorTokenType.plain,
        ),
      );
    });

    test('a range gives the tokens the whole text has in its lines', () {
      const String source =
          'encoding utf-8\r\n'
          'survey one -title "Cave: one" # a comment\r\n'
          '\n'
          'comment\n'
          '  survey 12 "never closed\n'
          'endcomment\n'
          '  data normal from to \\\n'
          '    tape 12.5 -3 2024.01.02 a@b.c [1 2]\n'
          "  'open quote\n"
          'endsurvey # end\n';
      final List<THTextEditorToken> allTokens = tokenizeTherionText(source);
      final List<int> boundaries = <int>[
        0,
        for (int offset = 0; offset < source.length; offset++)
          if (source[offset] == '\n') offset + 1,
      ];

      expect(boundaries.last, source.length);

      for (final int start in boundaries) {
        for (final int end in boundaries) {
          if (start > end) {
            continue;
          }

          expect(
            tokenizeTherionText(source, start: start, end: end),
            allTokens.where(
              (THTextEditorToken token) =>
                  (token.start >= start) && (token.end <= end),
            ),
            reason: '$start to $end',
          );
        }
      }

      /// To the end of a text whose last line has no line ending.
      const String unterminated = 'survey one\ninput "a.th"';

      expect(
        tokenizeTherionText(unterminated, start: 11),
        tokenizeTherionText(unterminated)
            .where((THTextEditorToken token) => token.start >= 11),
      );
    });
  });

  group('thTextEditorOverlayWindow', () {
    THTextEditorToken token(int start, int end) => THTextEditorToken(
      start: start,
      end: end,
      type: THTextEditorTokenType.keyword,
    );

    test('keeps what overlaps the window, shifted and cut to it', () {
      final (
        List<THTextEditorToken> tokens,
        List<TextRange> matches,
        int? activeMatchIndex,
      ) = thTextEditorOverlayWindow(
        startOffset: 10,
        endOffset: 20,
        tokens: <THTextEditorToken>[
          token(0, 5),
          token(8, 12),
          token(14, 16),
          token(18, 25),
          token(30, 32),
        ],
        findMatches: const <TextRange>[
          TextRange(start: 2, end: 4),
          TextRange(start: 9, end: 11),
          TextRange(start: 15, end: 17),
          TextRange(start: 22, end: 24),
        ],
        activeMatchIndex: 2,
      );

      expect(tokens, <THTextEditorToken>[
        token(0, 2),
        token(4, 6),
        token(8, 10),
      ]);
      expect(matches, const <TextRange>[
        TextRange(start: 0, end: 1),
        TextRange(start: 5, end: 7),
      ]);
      expect(activeMatchIndex, 1);
    });

    test('an active match outside the window is none', () {
      final (
        _,
        List<TextRange> matches,
        int? activeMatchIndex,
      ) = thTextEditorOverlayWindow(
        startOffset: 10,
        endOffset: 20,
        tokens: const <THTextEditorToken>[],
        findMatches: const <TextRange>[
          TextRange(start: 12, end: 13),
          TextRange(start: 22, end: 24),
        ],
        activeMatchIndex: 1,
      );

      expect(matches, const <TextRange>[TextRange(start: 2, end: 3)]);
      expect(activeMatchIndex, isNull);
    });

    test('the whole text is a window too', () {
      final List<THTextEditorToken> all = <THTextEditorToken>[
        token(0, 3),
        token(5, 9),
      ];
      final (List<THTextEditorToken> tokens, _, _) = thTextEditorOverlayWindow(
        startOffset: 0,
        endOffset: 9,
        tokens: all,
        findMatches: const <TextRange>[],
        activeMatchIndex: null,
      );

      expect(tokens, all);
    });
  });
}
