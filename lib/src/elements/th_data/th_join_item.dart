// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// An object a `join` line names: a scrap, a point or a line, and for a line
/// optionally one of its points, as in `l1@side.main:end`.
class THJoinItem {
  static const String _markSeparator = ':';

  static const String _surveySeparator = '@';

  /// The item as written, without quotes.
  final String text;

  /// The object's id.
  final String name;

  /// The survey path after the `@`, nearest first (`side.main`), or null.
  final String? survey;

  /// The line point after the `:`: a mark, `end` or a point's index from 0;
  /// null when Therion chooses it.
  final String? mark;

  const THJoinItem._({
    required this.text,
    required this.name,
    required this.survey,
    required this.mark,
  });

  /// Reads [text] as Therion's `thdb2dji::parse_item` does: split at `:`,
  /// empty parts dropped, with a mark only when there are exactly two parts;
  /// then the first part split at its first `@`.
  factory THJoinItem.parse(String text) {
    final List<String> parts = text
        .split(_markSeparator)
        .where((String part) => part.isNotEmpty)
        .toList();
    final String object = parts.isEmpty ? '' : parts.first;
    final int separator = object.indexOf(_surveySeparator);
    final bool hasSurvey = (separator >= 0);

    return THJoinItem._(
      text: text,
      name: hasSurvey ? object.substring(0, separator) : object,
      survey: hasSurvey
          ? object.substring(separator + _surveySeparator.length)
          : null,
      mark: (parts.length == 2) ? parts.last : null,
    );
  }

  /// The object as written, without the line point: `l1@side.main`.
  String get object =>
      (survey == null) ? name : '$name$_surveySeparator$survey';

  /// Whether [text] has a line point, even one not typed yet, as in `l1:`.
  static bool hasMarkSeparator(String text) => text.contains(_markSeparator);

  /// The item naming [object] at its line point [mark], if any.
  static String textOf(String object, String? mark) =>
      (mark == null) ? object : '$object$_markSeparator$mark';

  @override
  String toString() => text;
}
