// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/elements/th_element.dart';

/// The two ends of a change of a drawing's contents. Each is a
/// `TH2File.toMap()` map whose `elementByMPID` only has the elements that
/// aren't the same at both ends, and the images.
typedef TH2FileContentsPatch = ({
  Map<String, dynamic> before,
  Map<String, dynamic> after,
});

/// Makes and applies the patches that undo the text edits of a drawing,
/// from and to whole `TH2File.toMap()` maps, which are never changed. See
/// `docs/plans/2026-12-26-drawing-undo-history.md`.
class TH2FileContentsPatchAux {
  static const String _elementsKey = 'elementByMPID';

  static final Set<String> _imageElementTypes = <String>{
    THElementType.mapiahImageInsertConfig.name,
    THElementType.xTherionImageInsertConfig.name,
  };

  /// [contents] with the element maps of [reference] for the elements that
  /// are equal in both, so that they are found equal at once from then on.
  static Map<String, dynamic> sharingEqualElements(
    Map<String, dynamic> contents, {
    required Map<String, dynamic> reference,
  }) {
    final Map<dynamic, dynamic> referenceElements = _elementsOf(reference);

    return Map<String, dynamic>.of(contents)
      ..[_elementsKey] = <int, dynamic>{
        for (final MapEntry<dynamic, dynamic> entry in _elementsOf(
          contents,
        ).entries)
          entry.key as int: _areEqual(entry.value, referenceElements[entry.key])
              ? referenceElements[entry.key]
              : entry.value,
      };
  }

  static TH2FileContentsPatch between(
    Map<String, dynamic> before,
    Map<String, dynamic> after,
  ) => (before: _partOf(before, after), after: _partOf(after, before));

  /// [contents], which is at the [from] end of a patch, taken to its [to]
  /// end.
  static Map<String, dynamic> apply(
    Map<String, dynamic> contents, {
    required Map<String, dynamic> from,
    required Map<String, dynamic> to,
  }) {
    final Map<int, dynamic> elements = Map<int, dynamic>.of(
      _elementsOf(contents).cast<int, dynamic>(),
    );

    _elementsOf(from).keys.forEach(elements.remove);
    elements.addAll(_elementsOf(to).cast<int, dynamic>());

    return Map<String, dynamic>.of(to)..[_elementsKey] = elements;
  }

  /// The images are kept even when they are the same at both ends: a _Save
  /// as_ to another folder needs the lines all of them are written as.
  static Map<String, dynamic> _partOf(
    Map<String, dynamic> contents,
    Map<String, dynamic> other,
  ) {
    final Map<dynamic, dynamic> otherElements = _elementsOf(other);

    return Map<String, dynamic>.of(contents)
      ..[_elementsKey] = <int, dynamic>{
        for (final MapEntry<dynamic, dynamic> entry in _elementsOf(
          contents,
        ).entries)
          if (_isImage(entry.value) ||
              !_areEqual(entry.value, otherElements[entry.key]))
            entry.key as int: entry.value,
      };
  }

  static bool _isImage(Object? element) =>
      _imageElementTypes.contains((element! as Map)['elementType']);

  static Map<dynamic, dynamic> _elementsOf(Map<String, dynamic> contents) =>
      contents[_elementsKey] as Map<dynamic, dynamic>;

  /// `DeepCollectionEquality` for what an element's map holds: maps, lists
  /// and plain values. It is several times faster, as the keys of the maps
  /// are plain values.
  static bool _areEqual(Object? a, Object? b) {
    if (identical(a, b)) {
      return true;
    }

    if (a is Map) {
      if ((b is! Map) || (a.length != b.length)) {
        return false;
      }

      for (final MapEntry<dynamic, dynamic> entry in a.entries) {
        final Object? other = b[entry.key];

        if (((other == null) && !b.containsKey(entry.key)) ||
            !_areEqual(entry.value, other)) {
          return false;
        }
      }

      return true;
    }

    if (a is List) {
      if ((b is! List) || (a.length != b.length)) {
        return false;
      }

      for (int i = 0; i < a.length; i++) {
        if (!_areEqual(a[i], b[i])) {
          return false;
        }
      }

      return true;
    }

    return a == b;
  }
}
