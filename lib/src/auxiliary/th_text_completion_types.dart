// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' show TextRange;

/// The kind of Therion file a text editor completes words for.
/// `THTextEditorLanguage` doesn't tell `.th` from `thconfig` files, since
/// its tokenizer and folding don't need to.
enum THTextCompletionDialect { th2, thData, thConfig }

/// What a suggested word is, shown next to it.
enum THTextCompletionKind {
  keyword,
  option,
  value,
  pointType,
  lineType,
  areaType,
}

/// One suggested word.
class THTextCompletionItem {
  /// The word as the list shows it.
  final String label;

  /// The text inserted for it.
  final String insertText;

  final THTextCompletionKind kind;

  /// Whether inserting it also adds a space after it, since something
  /// follows it.
  final bool addsSpace;

  /// Whether the word after it has suggestions too, so the list can open
  /// again at once.
  final bool reopensCompletion;

  const THTextCompletionItem({
    required this.label,
    required this.kind,
    String? insertText,
    this.addsSpace = false,
    this.reopensCompletion = false,
  }) : insertText = insertText ?? label;

  @override
  String toString() => 'THTextCompletionItem($label, $kind)';
}

/// The suggestions at a caret: the word they replace and the suggested
/// words, the most likely first.
class THTextCompletionResult {
  /// From the start of the word to the caret.
  final TextRange replaceRange;

  final List<THTextCompletionItem> items;

  const THTextCompletionResult({
    required this.replaceRange,
    required this.items,
  });
}

/// The names of the file and of the project that can be suggested, such as
/// IDs, stations and surveys. Empty until phase 4 of the autocomplete plan.
class THTextCompletionNames {
  const THTextCompletionNames();

  static const THTextCompletionNames empty = THTextCompletionNames();
}
