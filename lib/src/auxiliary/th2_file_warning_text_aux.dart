// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th2_file_warning_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';

class TH2FileWarningTextAux {
  const TH2FileWarningTextAux._();

  /// The localized text of a warning of [kind] on a `.th2` line.
  static String userMessage(
    TH2FileWarningKind kind,
    AppLocalizations appLocalizations,
  ) {
    return switch (kind) {
      TH2FileWarningKind.commentStart =>
        appLocalizations.th2FileWarningCommentStart,
      TH2FileWarningKind.endscrapID =>
        appLocalizations.th2FileWarningEndscrapID,
      TH2FileWarningKind.nameCase => appLocalizations.th2FileWarningNameCase,
      TH2FileWarningKind.nonAsciiSpace =>
        appLocalizations.th2FileWarningNonAsciiSpace,
      TH2FileWarningKind.valueCase => appLocalizations.th2FileWarningValueCase,
      TH2FileWarningKind.quoteInName =>
        appLocalizations.th2FileWarningQuoteInName,
    };
  }
}
