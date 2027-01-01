// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:mapiah/src/auxiliary/mp_locator.dart';

/// Therion object id rules (thbook, "keyword" and "ext keyword"; Therion's
/// `th_is_extkeyword` and `thparse_objectname`).
class THIDAux {
  static const String _endscrapCommand = 'endscrap';

  static final RegExp _keywordRegExp = RegExp(
    r'^[A-Za-z0-9_/][A-Za-z0-9_/\-]*$',
  );

  /// Characters an ext_keyword accepts at any position.
  static final RegExp _anyPositionCharacter = RegExp(r'[A-Za-z0-9_/-]');

  /// Characters an ext_keyword accepts after its first character.
  static final RegExp _laterPositionCharacter = RegExp(r"[A-Za-z0-9_/\-'*+,.]");

  /// Whether [value] is a Therion keyword, as its `th_is_keyword` checks a
  /// survey's id and the id of an `endscrap`: ASCII letters, digits, `_` and
  /// `/`, and `-` after the first character.
  static bool isKeyword(String value) => _keywordRegExp.hasMatch(value);

  /// Whether [value] is a Therion ext_keyword, as its `th_is_extkeyword`
  /// checks the ID of a scrap, map, point, line or area.
  static bool isExtKeyword(String value) =>
      value.isNotEmpty && (toExtKeyword(value) == value);

  /// The ID the `endscrap` of the scrap [scrapID] can have: the same one, or
  /// none when Therion wouldn't accept it there, as `x.s`. It is informative
  /// only.
  static String endscrapID(String scrapID) => isKeyword(scrapID) ? scrapID : '';

  /// The ID Mapiah writes on the `endscrap` of the scrap [scrapID] when it
  /// creates the scrap: [endscrapID], or none when the user turned it off in
  /// the settings.
  static String newEndscrapID(String scrapID) =>
      MPLocator().mpSettingsController.writeScrapIDOnEndscrap
      ? endscrapID(scrapID)
      : '';

  /// The `endscrap` line of a new scrap [scrapID], as [newEndscrapID] says.
  static String newEndscrapLine(String scrapID) {
    final String id = newEndscrapID(scrapID);

    return id.isEmpty ? _endscrapCommand : '$_endscrapCommand $id';
  }

  /// Rewrites [value] into a valid Therion ext_keyword, replacing every
  /// character it does not accept at its position with `_`. A valid id is
  /// returned unchanged.
  static String toExtKeyword(String value) {
    final StringBuffer buffer = StringBuffer();

    for (int index = 0; index < value.length; index++) {
      final String character = value[index];
      final RegExp accepted = (index == 0)
          ? _anyPositionCharacter
          : _laterPositionCharacter;

      buffer.write(accepted.hasMatch(character) ? character : '_');
    }

    return buffer.toString();
  }

  /// The object-name part of a Therion reference `name@survey`, or the whole
  /// [reference] when it has no survey part.
  static String objectNamePart(String reference) {
    final int surveySeparatorIndex = reference.indexOf('@');

    return (surveySeparatorIndex < 0)
        ? reference
        : reference.substring(0, surveySeparatorIndex);
  }
}
