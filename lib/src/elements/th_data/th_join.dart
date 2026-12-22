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

  /// Therion needs at least two items.
  static const int minItems = 2;

  static const String _smoothOption = '-smooth';

  static const String _countOption = '-count';

  static const String _off = 'off';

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

  /// Whether the lines are joined smoothly, Therion's default.
  bool get isSmooth => (_valueOf(_smoothOption)?.toLowerCase() != _off);

  /// The value of `-count` as written, or null.
  String? get rawCount => _valueOf(_countOption);

  /// The value of the last [option], the one Therion keeps, or null.
  String? _valueOf(String option) {
    String? value;

    for (final List<String> words in _splitOptions()) {
      if ((words.first == option) && (words.length > 1)) {
        value = words[1];
      }
    }

    return value;
  }

  /// The options, each with its values.
  List<List<String>> _splitOptions() {
    final List<List<String>> options = <List<String>>[];
    int index = 0;

    while (index < rawOptions.length) {
      final int end = index + 1 + (_optionValueCounts[rawOptions[index]] ?? 0);
      final int last = (end > rawOptions.length) ? rawOptions.length : end;

      options.add(rawOptions.sublist(index, last));
      index = last;
    }

    return options;
  }

  /// The words of the options with [isSmooth] and [count] (none when null)
  /// in place of its own: an option that already says so stays as written,
  /// as do the options other than these two.
  List<String> optionsWith({required bool isSmooth, required int? count}) {
    final bool keepsSmooth = (isSmooth == this.isSmooth);
    final String? currentCount = rawCount;
    final bool keepsCount = (count == null)
        ? (currentCount == null)
        : (int.tryParse(currentCount ?? '') == count);

    return <String>[
      for (final List<String> words in _splitOptions())
        if (((words.first != _smoothOption) || keepsSmooth) &&
            ((words.first != _countOption) || keepsCount))
          ...words,
      if (!keepsSmooth && !isSmooth) ...<String>[_smoothOption, _off],
      if (!keepsCount && (count != null)) ...<String>[
        _countOption,
        count.toString(),
      ],
    ];
  }

  /// The items and options in [words], the line's words after `join`, as
  /// written. As in Therion's `thdatareader`, items may also come after
  /// options, and a word that is none of the known options is an item.
  static ({List<THJoinItem> items, List<String> rawOptions}) splitWords(
    List<String> words,
  ) {
    final Set<int> itemIndexes = itemIndexesOf(words).toSet();

    return (
      items: <THJoinItem>[
        for (final int index in itemIndexes)
          THJoinItem.parse(GrammarUtils.argumentValue(words[index])),
      ],
      rawOptions: <String>[
        for (int index = 0; index < words.length; index++)
          if (!itemIndexes.contains(index)) words[index],
      ],
    );
  }

  /// Which of [words], the line's words after `join`, are items.
  static List<int> itemIndexesOf(List<String> words) {
    final List<int> indexes = <int>[];
    int remainingValues = 0;

    for (int index = 0; index < words.length; index++) {
      if (remainingValues > 0) {
        remainingValues--;

        continue;
      }

      final int? valueCount = _optionValueCounts[words[index]];

      if (valueCount == null) {
        indexes.add(index);
      } else {
        remainingValues = valueCount;
      }
    }

    return indexes;
  }
}
