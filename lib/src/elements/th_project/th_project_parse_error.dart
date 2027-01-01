// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show Locale;

import 'package:mapiah/src/auxiliary/th_project_parse_error_text_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

/// Severity level for a [THProjectParseError].
enum THProjectParseErrorSeverity { warning, error }

/// What a [THProjectParseError] found by Mapiah's parser is about, so its
/// text can be shown in the app's language. Its [THProjectParseError.arguments]:
///
/// - [commandCase]: the command word, as written, and in lowercase.
/// - [cycleDetected]: the file's name.
/// - [extraArguments]: the command, as written, and its first extra
///   argument, as written.
/// - [fileNotFound]: the path as written.
/// - [importFileNotFound]: the path as written.
/// - [invalidEncoding]: the file's encoding.
/// - [missingArguments]: the command, as written, and the least number of
///   arguments Therion requires.
/// - [pathEndsInNonAscii]: the path as written.
/// - [syntaxError]: the line number and the parser's own description, in
///   English.
/// - [wrongArgumentCount]: the command, as written.
enum THProjectParseErrorKind {
  commandCase,
  cycleDetected,
  extraArguments,
  fileNotFound,
  importFileNotFound,
  invalidEncoding,
  missingArguments,
  pathEndsInNonAscii,
  syntaxError,
  wrongArgumentCount,
}

/// Diagnostic produced while assembling a Therion project tree.
class THProjectParseError {
  /// The text of the diagnostic: in English for one of a [kind], whose text
  /// in the app's language [THProjectParseErrorTextAux.userMessage] gives.
  final String message;

  final THProjectParseErrorSeverity severity;

  final String filePath;

  final int lineNumber;

  /// What the diagnostic is about, or null for one with only a [message],
  /// as those Therion reports.
  final THProjectParseErrorKind? kind;

  /// The values the text of a [kind] holds; see [THProjectParseErrorKind].
  final List<String> arguments;

  const THProjectParseError({
    required this.message,
    required this.severity,
    required this.filePath,
    required this.lineNumber,
    this.kind,
    this.arguments = const <String>[],
  });

  /// This diagnostic, for the file [filePath].
  THProjectParseError withFilePath(String filePath) => THProjectParseError(
    message: message,
    severity: severity,
    filePath: filePath,
    lineNumber: lineNumber,
    kind: kind,
    arguments: arguments,
  );

  /// A diagnostic of [kind] with [arguments], its [message] in English.
  factory THProjectParseError.ofKind({
    required THProjectParseErrorKind kind,
    required List<String> arguments,
    required THProjectParseErrorSeverity severity,
    required String filePath,
    required int lineNumber,
  }) {
    return THProjectParseError(
      message: THProjectParseErrorTextAux.text(
        kind,
        arguments,
        lookupAppLocalizations(const Locale('en')),
      ),
      severity: severity,
      filePath: filePath,
      lineNumber: lineNumber,
      kind: kind,
      arguments: List<String>.unmodifiable(arguments),
    );
  }
}
