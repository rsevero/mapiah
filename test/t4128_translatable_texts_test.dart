// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Files whose matching texts are not shown to users, each with the reason.
const Map<String, String> _exemptFiles = <String, String>{
  'lib/src/auxiliary/mp_ide_bridge_connection.dart':
      'JSON-RPC error messages sent to the IDE, part of the protocol.',
  'lib/src/controllers/mp_ide_bridge_controller.dart':
      'JSON-RPC error messages sent to the IDE, part of the protocol.',
  'lib/src/mp_file_read_write/th2_grammar.dart':
      'Parser failure messages, internal to the parser.',
};

/// Texts not shown to users, by file: the start of each text, with the
/// reason.
const Map<String, Map<String, String>> _exemptTexts =
    <String, Map<String, String>>{
      'lib/src/widgets/th2_file_widget.dart': <String, String>{
        'Mouse Screen Position':
            'Developer overlay, only built with mpDebugMousePosition.',
        'Mouse Canvas Position':
            'Developer overlay, only built with mpDebugMousePosition.',
      },
    };

/// A call or named argument that shows its text to users, followed by a
/// string literal: `Text('…')`, `tooltip: '…'`, `label: const Text('…')`…
final RegExp _userTextRegExp = RegExp(
  r'''(?:\b(?:Text|Tooltip|SnackBar)\(\s*|\b(?:title|tooltip|label|labelText|hintText|helperText|semanticsLabel|semanticLabel|errorText|message|content|counterText|prefixText|suffixText):\s*(?:const\s+)?(?:Text\(\s*)?)(?:'((?:[^'\\\n]|\\.)*)'|"((?:[^"\\\n]|\\.)*)")''',
);

final RegExp _interpolationRegExp = RegExp(r'\$\{[^}]*\}|\$[A-Za-z_]\w*');

/// Words people read: a capitalized word, or two words in a row. Lowercase
/// single words are left out, since they are mostly Therion keywords, such as
/// the autocomplete labels.
final RegExp _naturalLanguageRegExp = RegExp(
  r'\b[A-Z][a-z]+\b|\b[A-Za-z]{2,} [A-Za-z]{2,}\b',
);

void main() {
  group('translatable texts', () {
    test('no user text is written directly in the code', () {
      final List<String> problems = <String>[];
      final Iterable<File> files = Directory('lib/src')
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) => file.path.endsWith('.dart'));

      for (final File file in files) {
        final String path = file.path.replaceAll('\\', '/');

        if (path.endsWith('.g.dart') ||
            path.contains('lib/src/generated/') ||
            _exemptFiles.containsKey(path)) {
          continue;
        }

        final String source = file.readAsStringSync();

        for (final RegExpMatch match in _userTextRegExp.allMatches(source)) {
          final String literal = match.group(1) ?? match.group(2) ?? '';
          final String withoutInterpolations = literal.replaceAll(
            _interpolationRegExp,
            '',
          );

          if (!_naturalLanguageRegExp.hasMatch(withoutInterpolations) ||
              (_exemptTexts[path]?.keys.any(literal.startsWith) ?? false)) {
            continue;
          }

          final int line =
              '\n'.allMatches(source.substring(0, match.start)).length + 1;

          problems.add('$path:$line: $literal');
        }
      }

      expect(
        problems,
        isEmpty,
        reason:
            'These texts are shown to users but are not translatable: move '
            'them to lib/l10n/intl_en.arb and intl_pt.arb and use '
            'AppLocalizations.\n${problems.join('\n')}',
      );
    });
  });
}
