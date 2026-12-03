// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// What went wrong in a [THFileParseError].
enum THFileParseErrorKind { fileNotFound, syntaxError }

/// A problem found while parsing a `.th` or configuration file.
class THFileParseError {
  final THFileParseErrorKind kind;

  /// The 1-based line of the problem, or 0 when it has none.
  final int lineNumber;

  /// The path not found, or the parser's own description of the syntax
  /// error, in English.
  final String detail;

  const THFileParseError({
    required this.kind,
    required this.lineNumber,
    required this.detail,
  });

  @override
  String toString() => switch (kind) {
    THFileParseErrorKind.fileNotFound => 'File not found: $detail',
    THFileParseErrorKind.syntaxError =>
      'Syntax error at line $lineNumber: $detail',
  };
}
