// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

class THProjectParseErrorTextAux {
  const THProjectParseErrorTextAux._();

  /// The text of [error] in the language of [appLocalizations]. An error of
  /// no kind, as one Therion reported, is given as it is.
  static String userMessage(
    THProjectParseError error,
    AppLocalizations appLocalizations,
  ) {
    final THProjectParseErrorKind? kind = error.kind;

    return (kind == null)
        ? error.message
        : text(kind, error.arguments, appLocalizations);
  }

  /// The text of an error of [kind] with [arguments], as
  /// [THProjectParseError.arguments] describes them, in the language of
  /// [appLocalizations].
  static String text(
    THProjectParseErrorKind kind,
    List<String> arguments,
    AppLocalizations appLocalizations,
  ) {
    String argument(int index) =>
        (index < arguments.length) ? arguments[index] : '';

    return switch (kind) {
      THProjectParseErrorKind.commandCase =>
        appLocalizations.thProjectParseCommandCase(argument(0), argument(1)),
      THProjectParseErrorKind.cycleDetected =>
        appLocalizations.thProjectParseCycleDetected(argument(0)),
      THProjectParseErrorKind.extraArguments =>
        appLocalizations.thProjectParseExtraArguments(
          argument(0),
          argument(1),
        ),
      THProjectParseErrorKind.fileNotFound =>
        appLocalizations.thProjectParseFileNotFound(argument(0)),
      THProjectParseErrorKind.importFileNotFound =>
        appLocalizations.thProjectParseImportFileNotFound(argument(0)),
      THProjectParseErrorKind.invalidEncoding =>
        appLocalizations.thProjectParseInvalidEncoding(argument(0)),
      THProjectParseErrorKind.missingArguments =>
        appLocalizations.thProjectParseMissingArguments(
          argument(0),
          argument(1),
        ),
      THProjectParseErrorKind.pathEndsInNonAscii =>
        appLocalizations.thProjectParsePathEndsInNonAscii(argument(0)),
      THProjectParseErrorKind.syntaxError =>
        appLocalizations.thProjectParseSyntaxError(argument(0), argument(1)),
      THProjectParseErrorKind.wrongArgumentCount =>
        appLocalizations.thProjectParseWrongArgumentCount(argument(0)),
    };
  }
}
