// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../th_element.dart';

mixin THHasOptionsMixin on THElement, MPTH2FileReferenceMixin {
  final LinkedHashMap<THCommandOptionType, THCommandOption> _optionsMap =
      LinkedHashMap<THCommandOptionType, THCommandOption>();
  final LinkedHashMap<String, THAttrCommandOption> _attrOptionsMap =
      LinkedHashMap<String, THAttrCommandOption>();

  /// The return value is true if:
  /// 1. the were no option with the same name and it was added; or
  /// 2. there was an option with the same name but with a different value.
  bool addUpdateOption(THCommandOption option) {
    if (th2File != null) {
      option.setTH2File(th2File!);
    }

    bool changedValue = false;

    if (option is THAttrCommandOption) {
      final String attrName = option.name.content;

      if (!_attrOptionsMap.containsKey(attrName) ||
          (_attrOptionsMap[attrName] != option)) {
        changedValue = true;
        _attrOptionsMap[attrName] = option;
      }
    } else {
      if (!_optionsMap.containsKey(option.type) ||
          (_optionsMap[option.type] != option)) {
        changedValue = true;
        _optionsMap[option.type] = option;
      }
    }

    return changedValue;
  }

  void setTH2FileToOptions(TH2File th2File) {
    for (final THCommandOption option in _optionsMap.values) {
      option.setTH2File(th2File);
    }

    for (final THAttrCommandOption attrOption in _attrOptionsMap.values) {
      attrOption.setTH2File(th2File);
    }
  }

  bool hasOption(THCommandOptionType type) {
    return (type == THCommandOptionType.attr)
        ? _attrOptionsMap.isNotEmpty
        : _optionsMap.containsKey(type);
  }

  THCommandOption? getOption(THCommandOptionType type) {
    return (type == THCommandOptionType.attr) ? null : _optionsMap[type];
  }

  THAttrCommandOption? attrOptionByName(String name) {
    return (_attrOptionsMap.containsKey(name)) ? _attrOptionsMap[name] : null;
  }

  bool removeOption(THCommandOptionType type) {
    if (!hasOption(type) || (type == THCommandOptionType.attr)) {
      return false;
    }

    return (_optionsMap.remove(type) != null);
  }

  /// The place of the [type] option among the ones that aren't `-attr`, or
  /// `null` when it isn't set. It is the order of the options of a line point
  /// in the file.
  int? optionPosition(THCommandOptionType type) {
    final int position = _optionsMap.keys.toList().indexOf(type);

    return (position < 0) ? null : position;
  }

  /// Moves the [type] option to [position], or to the end when there are fewer
  /// options. Does nothing when it isn't set.
  void moveOption(THCommandOptionType type, int position) {
    final THCommandOption? option = _optionsMap.remove(type);

    if (option == null) {
      return;
    }

    final List<THCommandOption> options = _optionsMap.values.toList();

    options.insert(position.clamp(0, options.length), option);
    _optionsMap
      ..clear()
      ..addEntries(
        options.map((THCommandOption option) => MapEntry(option.type, option)),
      );
  }

  bool removeAttrOption(String name) {
    if (!hasAttrOption(name)) {
      return false;
    }

    return (_attrOptionsMap.remove(name) != null);
  }

  bool hasAttrOption(String name) {
    return _attrOptionsMap.containsKey(name);
  }

  String? getAttrOptionValue(String name) {
    return _attrOptionsMap[name]?.value.content;
  }

  THAttrCommandOption? getAttrOption(String name) {
    return _attrOptionsMap[name];
  }

  Iterable<String> getSetAttrOptionNames() {
    return _attrOptionsMap.keys;
  }

  String optionsAsString() {
    final Iterable<THCommandOptionType> optionTypeList = _optionsMap.keys;
    final List<String> optionsList = [];
    final THCommandOption? idOption = hasOption(THCommandOptionType.id)
        ? getOption(THCommandOptionType.id)
        : null;

    for (THCommandOptionType type in optionTypeList) {
      /// subtype option is serialized in the ':subtype' format, not in the
      /// -subtype <subtype> format.
      if ((type == THCommandOptionType.subtype) ||
          (type == THCommandOptionType.id)) {
        continue;
      }

      final THCommandOption option = getOption(type)!;
      final String typeToFile = option.typeToFile();
      final String spec = option.specToFile();

      optionsList.add("-$typeToFile $spec");
    }

    for (THAttrCommandOption attrOption in _attrOptionsMap.values) {
      final String name = attrOption.name.content;
      final String value = attrOption.value.content.replaceAll(
        mpDoubleQuote,
        mpDoubleQuotePair,
      );

      optionsList.add("-attr $name \"$value\"");
    }

    optionsList.sort();

    if (idOption != null) {
      final String idTypeToFile = idOption.typeToFile();
      final String idSpec = idOption.specToFile();

      optionsList.insert(0, "-$idTypeToFile $idSpec");
    }

    final String asString = optionsList.join(' ').trim();

    return asString;
  }

  static Map<String, dynamic> optionsMapToMap(
    LinkedHashMap<THCommandOptionType, THCommandOption> optionsMap,
  ) => optionsMap.map((key, value) => MapEntry(key.name, value.toMap()));

  static LinkedHashMap<THCommandOptionType, THCommandOption> optionsMapFromMap(
    Map<String, dynamic> map,
  ) => LinkedHashMap<THCommandOptionType, THCommandOption>.from(
    map.map(
      (key, value) => MapEntry(
        THCommandOptionType.values.byName(key),
        THCommandOption.fromMap(value),
      ),
    ),
  );

  LinkedHashMap<THCommandOptionType, THCommandOption> get optionsMap =>
      _optionsMap;

  void addOptionsMap(Map<THCommandOptionType, THCommandOption> optionsMap) {
    for (final THCommandOption option in optionsMap.values) {
      addUpdateOption(option);
    }
  }

  static Map<String, dynamic> attrOptionsMapToMap(
    LinkedHashMap<String, THAttrCommandOption> attrOptionsMap,
  ) => attrOptionsMap.map((key, value) => MapEntry(key, value.toMap()));

  static LinkedHashMap<String, THAttrCommandOption> attrOptionsMapFromMap(
    Map<String, dynamic> map,
  ) => LinkedHashMap<String, THAttrCommandOption>.from(
    map.map((key, value) => MapEntry(key, THAttrCommandOption.fromMap(value))),
  );

  LinkedHashMap<String, THAttrCommandOption> get attrOptionsMap =>
      _attrOptionsMap;

  void addUpdateAttrOptionsMap(
    Map<String, THAttrCommandOption> attrOptionsMap,
  ) {
    for (final THAttrCommandOption option in attrOptionsMap.values) {
      addUpdateOption(option);
    }
  }
}
