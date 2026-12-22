// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_type_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_completion_vocabulary.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';

/// The words of a `.th2` file, for [THTextCompletionAux].
///
/// Unlike the `.th` and `thconfig` vocabulary, it has no word lists of its
/// own: the element types come from [THPointType], [THLineType] and
/// [THAreaType], the options each element takes from [MPCommandOptionAux],
/// their spellings from [THCommandOptionType.thName] and their values from
/// the option choice enums, so it follows the parser.
abstract final class TH2TextCompletionVocabulary {
  /// The blocks each block can open, by the block it is in (`''` for the
  /// top level).
  static const Map<String, Set<String>> nestedBlocks = <String, Set<String>>{
    '': <String>{'scrap'},
    'scrap': <String>{'line', 'area'},
  };

  /// The options that may appear more than once on a line.
  static const Set<THCommandOptionType> repeatableOptions =
      <THCommandOptionType>{
        THCommandOptionType.attr,
        THCommandOptionType.sketch,
      };

  /// The named sizes of a point's or a line's `-scale`.
  static const List<String> _plScaleValues = <String>[
    'tiny',
    'small',
    'normal',
    'large',
    'huge',
    'xs',
    's',
    'm',
    'l',
    'xl',
  ];

  /// The options [MPCommandOptionAux] gives an element that Therion doesn't
  /// read on its command line, by element kind. An area's subtype is
  /// written as `u:subtype`, and a wall's `altitude` goes on a line point:
  /// Therion's `thline::parse_altitude` needs one.
  static const Map<String, Set<THCommandOptionType>> _unwrittenOptions =
      <String, Set<THCommandOptionType>>{
        _areaKind: <THCommandOptionType>{THCommandOptionType.subtype},
        _lineKind: <THCommandOptionType>{THCommandOptionType.altitude},
      };

  static const String _pointKind = 'point';
  static const String _lineKind = 'line';
  static const String _areaKind = 'area';
  static const String _scrapKind = 'scrap';

  /// The first words of a line in [context] (`''`, `scrap`, `line` or
  /// `area`), without the `end…` of the block. In a `line` block, the line
  /// point options of [lineType]. [allowsEncoding]: no command came before.
  static List<THTextCompletionItem> firstWords({
    required String context,
    required String lineType,
    required bool allowsEncoding,
  }) {
    switch (context) {
      case '':
        return <THTextCompletionItem>[
          if (allowsEncoding)
            const THTextCompletionItem(
              label: 'encoding',
              kind: THTextCompletionKind.keyword,
              addsSpace: true,
              reopensCompletion: true,
            ),
          const THTextCompletionItem(
            label: 'scrap',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
          ),
          const THTextCompletionItem(
            label: 'join',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
            reopensCompletion: true,
          ),
        ];
      case 'scrap':
        return const <THTextCompletionItem>[
          /// The coordinates come next, which have no suggestions.
          THTextCompletionItem(
            label: 'point',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
          ),
          THTextCompletionItem(
            label: 'line',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
            reopensCompletion: true,
          ),
          THTextCompletionItem(
            label: 'area',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
            reopensCompletion: true,
          ),
          THTextCompletionItem(
            label: 'join',
            kind: THTextCompletionKind.keyword,
            addsSpace: true,
            reopensCompletion: true,
          ),
        ];
      case 'line':
        final String typeName = _typeName(_lineKind, lineType);

        return <THTextCompletionItem>[
          for (final THCommandOptionType type
              in MPCommandOptionAux.getSupportedOptionsForLineSegment(
                THLineType.fromString(lineType),
              ))
            THTextCompletionItem(
              label: type.thName,
              kind: THTextCompletionKind.option,
              addsSpace: true,
              reopensCompletion: _values(
                type,
                kind: _lineKind,
                typeName: typeName,
              ).isNotEmpty,
            ),
        ];
    }

    /// In an `area` block, the IDs of the lines come in phase 4.
    return const <THTextCompletionItem>[];
  }

  /// What may follow [words] on a line in [context]: an element's type,
  /// its options when [isOption], or an option's values. [lowerWord] is the
  /// word being typed, in lowercase; [lineType] is the type of the line
  /// whose block the caret is in.
  /// The options whose values are names of the project, which
  /// `THTextCompletionNameRules` suggests.
  static const Set<THCommandOptionType> _nameOptions = <THCommandOptionType>{
    THCommandOptionType.station,
    THCommandOptionType.from,
    THCommandOptionType.scrap,
  };

  static List<THTextCompletionItem> following({
    required String context,
    required String lineType,
    required List<String> words,
    required String lowerWord,
    required bool isOption,
  }) {
    final String command = words.first.toLowerCase();

    if (context == 'line') {
      /// A line point option, as the first word, takes one value.
      if (isOption || (words.length != 1)) {
        return const <THTextCompletionItem>[];
      }

      final THCommandOptionType? type = _optionNamed(
        MPCommandOptionAux.getSupportedOptionsForLineSegment(
          THLineType.fromString(lineType),
        ),
        command,
      );

      return (type == null)
          ? const <THTextCompletionItem>[]
          : _valueItems(type, kind: _lineKind, typeWord: lineType);
    }

    if ((context == '') && (command == 'encoding')) {
      return ((words.length == 1) && !isOption)
          ? <THTextCompletionItem>[
              for (final String encoding
                  in THTextCompletionVocabulary.encodings)
                THTextCompletionItem(
                  label: encoding,
                  kind: THTextCompletionKind.value,
                ),
            ]
          : const <THTextCompletionItem>[];
    }

    final String kind;

    /// The index of the word after which the options start: the type, or
    /// the scrap's ID.
    final int typeIndex;

    switch ((context, command)) {
      case ('', _scrapKind):
        kind = _scrapKind;
        typeIndex = 1;
      case ('scrap', _pointKind):
        kind = _pointKind;
        typeIndex = 3;
      case ('scrap', _lineKind):
        kind = _lineKind;
        typeIndex = 1;
      case ('scrap', _areaKind):
        kind = _areaKind;
        typeIndex = 1;
      default:
        return const <THTextCompletionItem>[];
    }

    if (words.length < typeIndex) {
      /// A point's coordinates.
      return const <THTextCompletionItem>[];
    }

    if (words.length == typeIndex) {
      return ((kind == _scrapKind) || isOption)
          ? const <THTextCompletionItem>[]
          : _typeItems(kind, lowerWord);
    }

    final String typeWord = (kind == _scrapKind) ? '' : words[typeIndex];
    final Set<THCommandOptionType> unwritten =
        _unwrittenOptions[kind] ?? const <THCommandOptionType>{};
    final List<THCommandOptionType> options = <THCommandOptionType>[
      for (final THCommandOptionType type in _optionsOf(kind, typeWord))
        if (!unwritten.contains(type)) type,
    ];

    if (isOption) {
      final Set<String> present = <String>{
        for (final String word in words)
          if (THTextCompletionAux.isOptionWord(word))
            word.substring(1).toLowerCase(),
      };

      return <THTextCompletionItem>[
        for (final THCommandOptionType type in options)
          if (!present.contains(type.thName) ||
              repeatableOptions.contains(type))
            THTextCompletionItem(
              label: '-${type.thName}',
              kind: THTextCompletionKind.option,
              addsSpace: true,
              reopensCompletion:
                  _nameOptions.contains(type) ||
                  _values(
                    type,
                    kind: kind,
                    typeName: _typeName(kind, typeWord),
                  ).isNotEmpty,
            ),
      ];
    }

    final String previous = words.last.toLowerCase();

    if (!THTextCompletionAux.isOptionWord(previous)) {
      return const <THTextCompletionItem>[];
    }

    final THCommandOptionType? type = _optionNamed(
      options,
      previous.substring(1),
    );

    return (type == null)
        ? const <THTextCompletionItem>[]
        : _valueItems(type, kind: kind, typeWord: typeWord);
  }

  static THCommandOptionType? _optionNamed(
    List<THCommandOptionType> options,
    String name,
  ) {
    for (final THCommandOptionType type in options) {
      if (type.thName == name) {
        return type;
      }
    }

    return null;
  }

  /// The options an element of [kind] and type [typeWord] takes.
  static List<THCommandOptionType> _optionsOf(String kind, String typeWord) {
    final String lowerType = typeWord.toLowerCase();

    switch (kind) {
      case _pointKind:
        return MPCommandOptionAux.getSupportedOptionsForPointType(
          THPointType.fromString(lowerType),
        );
      case _lineKind:
        return MPCommandOptionAux.getSupportedOptionsForLineType(
          THLineType.fromString(lowerType),
        );
      case _areaKind:
        return MPCommandOptionAux.getSupportedOptionsForArea(
          THAreaType.fromString(lowerType),
        );
    }

    return MPCommandOptionAux.getSupportedOptionsForScrap();
  }

  /// The file spelling of [typeWord] (`water-flow`, without a `:subtype`),
  /// or `''` for a type Mapiah doesn't know.
  static String _typeName(String kind, String typeWord) {
    final String lowerType = typeWord.toLowerCase();

    switch (kind) {
      case _pointKind:
        final THPointType type = THPointType.fromString(lowerType);

        return (type == THPointType.unknown) ? '' : type.toFileString();
      case _lineKind:
        final THLineType type = THLineType.fromString(lowerType);

        return (type == THLineType.unknown) ? '' : type.toFileString();
      case _areaKind:
        final THAreaType type = THAreaType.fromString(lowerType);

        return (type == THAreaType.unknown) ? '' : type.toFileString();
    }

    return '';
  }

  /// The types of [kind]; after `type:`, that type's subtypes, as
  /// `type:subtype`.
  static List<THTextCompletionItem> _typeItems(String kind, String lowerWord) {
    final THTextCompletionKind itemKind;
    final List<String> names;

    switch (kind) {
      case _pointKind:
        itemKind = THTextCompletionKind.pointType;
        names = <String>[
          for (final THPointType type in THPointType.values)
            if (type != THPointType.unknown) type.toFileString(),
        ];
      case _lineKind:
        itemKind = THTextCompletionKind.lineType;
        names = <String>[
          for (final THLineType type in THLineType.values)
            if (type != THLineType.unknown) type.toFileString(),
        ];
      default:
        itemKind = THTextCompletionKind.areaType;
        names = <String>[
          for (final THAreaType type in THAreaType.values)
            if (type != THAreaType.unknown) type.toFileString(),
        ];
    }

    final int separator = lowerWord.indexOf(':');

    if (separator == -1) {
      return <THTextCompletionItem>[
        for (final String name in names)
          THTextCompletionItem(label: name, kind: itemKind),
      ];
    }

    final String typeName = _typeName(kind, lowerWord.substring(0, separator));

    return <THTextCompletionItem>[
      for (final String subtype in _subtypes(kind, typeName))
        THTextCompletionItem(label: '$typeName:$subtype', kind: itemKind),
    ];
  }

  static Iterable<String> _subtypes(String kind, String typeName) {
    final Object? subtypes =
        MPCommandOptionAux.supportedSubtypes[kind]?[typeName]?['subtypes'];

    return (subtypes is Set<String>) ? subtypes : const <String>[];
  }

  static List<THTextCompletionItem> _valueItems(
    THCommandOptionType type, {
    required String kind,
    required String typeWord,
  }) {
    return <THTextCompletionItem>[
      for (final String value in _values(
        type,
        kind: kind,
        typeName: _typeName(kind, typeWord),
      ))
        THTextCompletionItem(label: value, kind: THTextCompletionKind.value),
    ];
  }

  /// The values [type] takes on an element of [kind] and type [typeName],
  /// when it takes a fixed set of them.
  static List<String> _values(
    THCommandOptionType type, {
    required String kind,
    required String typeName,
  }) {
    final List<Enum> choices;

    switch (type) {
      case THCommandOptionType.adjust:
        choices = THOptionChoicesAdjustType.values;
      case THCommandOptionType.align:
        choices = THOptionChoicesAlignType.values;
      case THCommandOptionType.anchors:
      case THCommandOptionType.border:
      case THCommandOptionType.clip:
      case THCommandOptionType.rebelays:
      case THCommandOptionType.reverse:
      case THCommandOptionType.visibility:
        choices = THOptionChoicesOnOffType.values;
      case THCommandOptionType.close:
      case THCommandOptionType.smooth:
      case THCommandOptionType.walls:
        choices = THOptionChoicesOnOffAutoType.values;
      case THCommandOptionType.flip:
        choices = THOptionChoicesFlipType.values;
      case THCommandOptionType.head:
      case THCommandOptionType.lineDirection:
        choices = THOptionChoicesArrowPositionType.values;
      case THCommandOptionType.linePointDirection:
        choices = THOptionChoicesLinePointDirectionType.values;
      case THCommandOptionType.lineGradient:
        choices = THOptionChoicesLineGradientType.values;
      case THCommandOptionType.linePointGradient:
        choices = THOptionChoicesLinePointGradientType.values;
      case THCommandOptionType.outline:
        choices = THOptionChoicesOutlineType.values;
      case THCommandOptionType.place:
        choices = THOptionChoicesPlaceType.values;
      case THCommandOptionType.projection:
        choices = THProjectionModeType.values;
      case THCommandOptionType.plScale:
        return _plScaleValues;
      case THCommandOptionType.subtype:
        return _subtypes(kind, typeName).toList();
      default:
        return const <String>[];
    }

    return <String>[for (final Enum choice in choices) _choiceName(choice)];
  }

  /// [choice] as files write it: `bottom-left`, `in`, `default`.
  static String _choiceName(Enum choice) {
    switch (choice.name) {
      case 'inChoice':
        return 'in';
      case 'defaultChoice':
        return 'default';
    }

    return MPTypeAux.convertCamelCaseToHyphenated(choice.name);
  }
}
