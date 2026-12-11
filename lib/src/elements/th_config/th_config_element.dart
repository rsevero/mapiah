// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Base class for all elements in a Therion configuration (thconfig) file.
abstract class THConfigElement {
  int lineNumber;

  /// The element's last line: the last physical line of a directive
  /// continued with a trailing backslash, or the closing line of a block
  /// (`endsurvey`, `endcentreline`, …). 0 when unknown, as for a block
  /// without its closing line.
  int endLineNumber = 0;

  String originalLine;

  bool isModified;

  THConfigElement({
    this.lineNumber = 0,
    this.originalLine = '',
    this.isModified = false,
  });
}
