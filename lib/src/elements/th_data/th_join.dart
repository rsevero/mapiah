// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_join_item.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';

/// Represents a `join` directive in a .th file: two scraps, or two or more
/// points and lines, joined together.
class THJoin extends THDataElement {
  /// The options Therion accepts in a `join` line, with how many values each
  /// takes: its own (`thjoin.h`) and those of every data object
  /// (`thdataobject.h`).
  static const Map<String, int> _optionValueCounts = <String, int>{
    '-attr': 2,
    '-author': 2,
    '-copyright': 2,
    '-count': 1,
    '-cs': 1,
    '-id': 1,
    '-smooth': 1,
    '-station-names': 2,
    '-title': 1,
  };

  final List<THJoinItem> items = <THJoinItem>[];

  /// The options and their values, each word as written.
  final List<String> rawOptions = <String>[];

  /// The whitespace and comment after the command's arguments, as written,
  /// such as `  # east walls`, or empty. Kept so a line written anew from
  /// the element's fields keeps it.
  final String trailingComment;

  /// The whitespace before the command, as written, or null to let the
  /// writer indent a line it writes anew.
  final String? indentation;

  THJoin({
    required List<THJoinItem> items,
    List<String>? rawOptions,
    this.trailingComment = '',
    this.indentation,
    super.lineNumber,
    super.originalLine,
    super.isModified,
  }) {
    this.items.addAll(items);
    if (rawOptions != null) {
      this.rawOptions.addAll(rawOptions);
    }
  }

  /// The items and options in [words], the line's words after `join`, as
  /// written. As in Therion's `thdatareader`, items may also come after
  /// options, and a word that is none of the known options is an item.
  static ({List<THJoinItem> items, List<String> rawOptions}) splitWords(
    List<String> words,
  ) {
    final List<THJoinItem> items = <THJoinItem>[];
    final List<String> rawOptions = <String>[];
    int remainingValues = 0;

    for (final String word in words) {
      if (remainingValues > 0) {
        rawOptions.add(word);
        remainingValues--;

        continue;
      }

      final int? valueCount = _optionValueCounts[word];

      if (valueCount == null) {
        items.add(THJoinItem.parse(GrammarUtils.argumentValue(word)));
      } else {
        rawOptions.add(word);
        remainingValues = valueCount;
      }
    }

    return (items: items, rawOptions: rawOptions);
  }
}
