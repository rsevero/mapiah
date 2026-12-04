// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/th_project_parse_error_text_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_diagnostic.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

void main() {
  final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
  final AppLocalizations pt = lookupAppLocalizations(const Locale('pt'));

  THProjectParseError errorOf(
    THProjectParseErrorKind kind,
    List<String> arguments,
  ) {
    return THProjectParseError.ofKind(
      kind: kind,
      arguments: arguments,
      severity: THProjectParseErrorSeverity.error,
      filePath: '/project/thconfig',
      lineNumber: 3,
    );
  }

  group('THProjectParseErrorTextAux.userMessage', () {
    final Map<THProjectParseError, String>
    portuguese = <THProjectParseError, String>{
      errorOf(THProjectParseErrorKind.commandCase, <String>[
        'INPUT',
        'input',
      ]): 'O Therion só conhece os comandos em minúsculas, então não '
          'conhece "INPUT" e para com um erro nesta linha. O Mapiah o lê '
          'como "input".',
      errorOf(THProjectParseErrorKind.cycleDetected, <String>['cave.th']):
          'Ciclo detectado: "cave.th" já está carregado.',
      errorOf(THProjectParseErrorKind.extraArguments, <String>[
        'survey',
        'extra',
      ]): '"extra" é um argumento a mais para "survey", então o Therion '
          'para com um erro nesta linha, lendo-o como uma opção '
          'desconhecida.',
      errorOf(THProjectParseErrorKind.fileNotFound, <String>['cave.th']):
          'Arquivo não encontrado: cave.th',
      errorOf(THProjectParseErrorKind.importFileNotFound, <String>['plan.th2']):
          'Arquivo de importação não encontrado: plan.th2',
      errorOf(THProjectParseErrorKind.invalidEncoding, <String>['UTF-8']):
          'O arquivo não é um texto UTF-8 válido. Seus bytes inválidos '
          'aparecem como caracteres substitutos e são salvos sem '
          'alteração. Adicione uma linha "encoding" com a codificação '
          'real do arquivo.',
      errorOf(THProjectParseErrorKind.missingArguments, <String>[
        'equate',
        '2',
      ]): '"equate" não tem os argumentos que o Therion exige (pelo menos '
          '2), então o Therion para com um erro nesta linha.',
      errorOf(THProjectParseErrorKind.pathEndsInNonAscii, <String>['caverná']):
          'O caminho "caverná" termina a linha com um caractere não '
          'ASCII. O Therion o descarta no Linux x86-64, no Windows e no '
          'macOS, mas o mantém no Linux ARM, então o caminho indica um '
          'arquivo diferente conforme onde o Therion roda. Coloque o '
          'caminho entre aspas, ou um comentário depois dele.',
      errorOf(THProjectParseErrorKind.syntaxError, <String>[
        '4',
        '"]" expected',
      ]): 'Erro de sintaxe na linha 4: "]" expected',
      errorOf(THProjectParseErrorKind.wrongArgumentCount, <String>['input']):
          '"input" não é seguido do único nome de arquivo que o Therion '
          'espera, então o Therion para com um erro nesta linha.',
    };

    test('gives each kind of message in Portuguese', () {
      for (final MapEntry<THProjectParseError, String> entry
          in portuguese.entries) {
        expect(
          THProjectParseErrorTextAux.userMessage(entry.key, pt),
          entry.value,
        );
      }
    });

    test('keeps the English message as the error message', () {
      for (final THProjectParseError error in portuguese.keys) {
        expect(
          THProjectParseErrorTextAux.userMessage(error, en),
          error.message,
        );
      }

      expect(
        errorOf(THProjectParseErrorKind.fileNotFound, <String>[
          'cave.th',
        ]).message,
        'File not found: cave.th',
      );
    });

    test('gives a message of no kind, as from Therion, as it is', () {
      const THProjectParseError error = THProjectParseError(
        message: 'syntax error',
        severity: THProjectParseErrorSeverity.error,
        filePath: '/project/cave.th',
        lineNumber: 2,
      );

      expect(THProjectParseErrorTextAux.userMessage(error, pt), 'syntax error');
    });
  });

  test('gives a text editor diagnostic of a project error in Portuguese', () {
    final THTextEditorDiagnostic diagnostic =
        THTextEditorDiagnostic.fromProjectParseError(
          errorOf(THProjectParseErrorKind.fileNotFound, <String>['cave.th']),
        );

    expect(diagnostic.userMessage(() => pt), 'Arquivo não encontrado: cave.th');
    expect(diagnostic.userMessage(() => en), 'File not found: cave.th');
  });
}
