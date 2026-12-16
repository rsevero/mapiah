// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// When the text editors' autocomplete list opens.
enum MPTextEditorAutocomplete {
  /// While typing, and with Ctrl+Space.
  automatic,

  /// Only with Ctrl+Space.
  manual,

  /// Never.
  off,
}
