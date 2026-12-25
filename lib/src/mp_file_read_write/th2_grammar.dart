// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th_id_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/mp_file_read_write/grammar_utils.dart';
import 'package:petitparser/petitparser.dart';

/// .th file grammar.
class TH2Grammar extends GrammarDefinition {
  /// Indicates whether the last normalization step altered the original value.
  bool changedValue = false;

  @override
  Parser start() => th2FileStart().star();

  // .th file
  Parser th2FileStart() =>
      th2Structure().skip(before: leadingWhitespace()).end();

  // scrap contents
  Parser scrapStart() =>
      scrapStructure().skip(before: leadingWhitespace()).end();

  // line contents
  Parser lineStart() => lineStructure().skip(before: leadingWhitespace()).end();

  // area contents
  Parser areaStart() => areaStructure().skip(before: leadingWhitespace()).end();

  // multiline commment
  Parser multiLineCommentStart() =>
      endMultiLineComment() | multiLineCommentLine();

  /// TH2 Structure
  Parser th2FileFirstLineStart() =>
      (encoding() | th2Structure()).skip(before: leadingWhitespace()).end();
  Parser th2Structure() =>
      xtherionConfig() | mapiahConfig() | th2Command() | fullLineComment();
  Parser th2Command() => multiLineComment() | scrap() | join();

  /// scrap contents
  Parser scrapStructure() =>
      scrapContent() | fullLineComment() | multiLineComment();
  Parser scrapContent() => point() | line() | area() | join() | endscrap();

  /// line contents
  Parser lineStructure() =>
      lineContent() | fullLineComment() | multiLineComment();
  Parser lineContent() =>
      bezierCurveLineSegment() |
      straightLineSegment() |
      lineSegmentOptions() |
      endline();

  /// area contents
  Parser areaStructure() =>
      areaContent() | fullLineComment() | multiLineComment();
  Parser areaContent() =>
      endarea() | areaCommandLikeOptions() | borderLineReference();

  /// Whitespace
  Parser thWhitespace() => anyOf(mpWhitespaceChars).plus();

  /// The whitespace before a line's first word. As Therion's `thsplit_word`
  /// does, it skips every character up to the space, the control characters
  /// included, which PetitParser's `trim()` doesn't all skip. The lines of a
  /// `comment ... endcomment` block don't go through it: their text is kept
  /// as it is.
  Parser leadingWhitespace() => anyOf(mpWhitespaceChars).star();

  /// Quoted string
  ///
  /// Each pair of double quotes ("") inside it is kept as it is here; the
  /// parser reads it as one double quote, as Therion does, where it takes the
  /// value (see `TH2FileParser._parseTHString()`).
  ///
  /// As in Therion, a quoted string left open runs to the end of the line.
  Parser quotedString() =>
      (char(mpDoubleQuote) &
              (char(mpDoubleQuote).skip(before: char(mpDoubleQuote)) |
                      noneOf(mpDoubleQuote))
                  .star()
                  .flatten() &
              (char(mpDoubleQuote) | endOfInput()))
          .pick(1);

  /// Unquoted string
  ///
  /// As in Therion, only a double quote at the start of a word opens a quoted
  /// string; one inside a word is part of it.
  Parser unquotedString() =>
      (noneOf('$mpWhitespaceChars$mpDoubleQuote') &
              noneOf(mpWhitespaceChars).star())
          .flatten()
          .map((String value) => value.split(''));

  /// [content] in quotes, which must hold nothing else. As in Therion, a
  /// quoted word left open runs to the end of the line, and one that is closed
  /// needs no whitespace after it.
  Parser quotedTemplate(Parser content) =>
      (char(mpDoubleQuote) & content & (char(mpDoubleQuote) | endOfInput()))
          .pick(1);

  /// The word [content], with or without quotes: Therion's `thsplit_args`
  /// gives the same word for `l` and `"l"`.
  Parser quotable(Parser content) => (quotedTemplate(content) | content).trim();

  /// [content] in brackets or in quotes, which Therion's `thsplit_args` reads
  /// alike: `[10 m]` and `"10 m"` are the same argument.
  Parser bracketedOrQuoted(Parser content) =>
      (bracketStringTemplate(content) | quotedTemplate(content)).trim();

  /// The characters of an option's name, as [optionStart] looks for it.
  static final Parser _optionNameChars = pattern('A-Za-z-').plus();

  /// The [prefix] of an option's name, the dash or nothing, with the quote
  /// before it when the whole name is in quotes, as in `"-align" r`.
  /// [optionName] then reads the closing quote.
  Parser optionStart(Parser prefix) =>
      (char(mpDoubleQuote) &
          (prefix & _optionNameChars & char(mpDoubleQuote)).and() &
          prefix) |
      (prefix & (_optionNameChars & char(mpDoubleQuote)).not());

  /// An option of a command, with its dash.
  Parser dashOption(Parser option) =>
      option.skip(before: optionStart(char('-')));

  /// An option on a line of its own, without a dash.
  Parser commandLikeOption(Parser option) =>
      option.skip(before: optionStart(epsilon()));

  /// Alphanumeric chars
  Parser alphanumericChars() => pattern('A-Za-z0-9').plus();

  /// Delegate to the shared case-insensitive matcher in [GrammarUtils].
  Parser stringIgnoreCase(String s) => GrammarUtils.stringIgnoreCase(s);

  /// The option name [name], case-insensitively and as a whole word, as
  /// Therion reads it: whitespace or the end of the input must follow, so
  /// `-identity` is an unknown option, not `-id` followed by `entity`. The
  /// closing quote of a name in quotes ends it too: see [optionStart].
  Parser optionName(String name) => stringIgnoreCase(name)
      .skip(after: char(mpDoubleQuote) | (whitespace() | endOfInput()).and());

  /// Any string
  Parser anyString() =>
      quotedString().trim() |
      bracketStringGeneral().trim() |
      unquotedString().flatten().trim();

  /// Bracket string
  ///
  /// As in Therion, a bracket string left open runs to the end of the line,
  /// and brackets nest.
  Parser bracketStringTemplate(Parser content) =>
      (char('[') & content & (char(']') | endOfInput())).pick(1);
  Parser bracketStringGeneral() =>
      bracketStringTemplate(ref0(bracketContent).flatten());
  Parser bracketContent() =>
      (noneOf('[]') |
              (char('[') & ref0(bracketContent) & (char(']') | endOfInput())))
          .star();

  /// Number, in the forms Therion's strtod reads: see [GrammarUtils.number].
  Parser number() => GrammarUtils.number();
  Parser plusNumber() => GrammarUtils.plusNumber();
  Parser minusNumber() => GrammarUtils.minusNumber();

  /// NaN
  Parser nan() => (pattern('-.') | stringIgnoreCase('NaN'));

  /// NaN as a whole word, as Therion's thparse_length reads it: `-explored -`
  /// is NaN, while `-explored -text` isn't.
  Parser wordNan() =>
      nan().flatten().skip(after: (whitespace() | endOfInput()).and());

  /// point data
  ///
  /// Each number may be in quotes. One without them needs whitespace after it.
  Parser pointData() =>
      ((quotedTemplate(number()).skip(after: thWhitespace().optional()) |
                  number().skip(after: thWhitespace())) &
              (quotedTemplate(number()) | number()))
          .trim();

  /// comment
  Parser commentTemplate(String commentType) =>
      ((char(mpCommentChar) & any().star()).flatten().trim().map(
        (value) => [commentType, value.trim()],
      ));
  Parser fullLineComment() =>
      commentTemplate('fulllinecomment').map((value) => [value]);
  Parser endLineComment() => commentTemplate('samelinecomment');

  /// keyword
  Parser keywordStartChar() => pattern('A-Za-z0-9_/');
  Parser keywordNonStartChar() => (keywordStartChar() | char('-'));
  Parser keyword() =>
      (keywordStartChar() & keywordNonStartChar().star()).flatten().trim();

  /// extkeyword
  Parser extKeywordStartChar() => pattern('A-Za-z0-9_/-');
  Parser extKeywordNonStartChar() => (extKeywordStartChar() | pattern("+*.,'"));
  Parser extKeyword() =>
      (extKeywordStartChar() & extKeywordNonStartChar().star())
          .flatten()
          .trim();

  /// reference
  Parser referenceNonStartChar() => (extKeywordNonStartChar() | char('@'));
  Parser reference() =>
      quotedReference() |
      referenceFreeString() |
      (keywordStartChar() & referenceNonStartChar().star()).flatten().trim();

  /// date
  Parser year() => digit().repeat(4, 4);
  Parser twoDigits() => digit().repeat(2, 2);
  Parser dotTwoDigits() => char('.') & twoDigits();
  Parser atTwoDigits() => char('@') & twoDigits();
  Parser colonTwoDigits() => char(':') & twoDigits();
  Parser noDateTime() => char('-').trim();
  Parser singleDateTime() => singleDateTimeBase().flatten().trim();
  Parser singleDateTimeBase() =>
      /// Year
      (year() &
      /// Month: optional
      (dotTwoDigits() &
              /// Day: optional
              (dotTwoDigits() &
                      /// Hour: optional
                      (atTwoDigits() &
                              /// Minutes: optional
                              (colonTwoDigits() &
                                      /// Seconds: optional
                                      (colonTwoDigits() &
                                              /// Fractional seconds: optional
                                              (dotTwoDigits().optional())
                                                  .optional())
                                          .optional())
                                  .optional())
                          .optional())
                  .optional())
          .optional());
  Parser looseDateLikeToken() => pattern('0-9.:@').plus();
  Parser dateTimeRange() =>
      (singleDateTimeBase() &
      char('-').trim() &
      (singleDateTimeBase() | looseDateLikeToken()));
  Parser dateTimeAllVariations() =>
      dateTimeRange().flatten().trim() | singleDateTime() | noDateTime();
  Parser dateTimeNoNoDateTime() =>
      dateTimeRange().flatten().trim() | singleDateTime();

  /// person
  Parser person() =>
      quotedString().trim() |
      bracketStringGeneral().trim() |
      unquotedString()
          .timesSeparated(anyOf('$mpWhitespaceChars$mpDoubleQuote').plus(), 2)
          .flatten()
          .trim();

  /// length unit
  Parser lengthUnit() => lengthUnitWord().trim();

  /// length unit, without the whitespace around it
  Parser lengthUnitWord() =>
      (
          /// centimeters and meters
          (stringIgnoreCase('centi').optional() &
                  stringIgnoreCase('met') &
                  (stringIgnoreCase('er') | stringIgnoreCase('re')) &
                  stringIgnoreCase('s').optional()) |
              stringIgnoreCase('m') |
              stringIgnoreCase('cm') |
              /// inches
              (stringIgnoreCase('inch') & stringIgnoreCase('es').optional()) |
              stringIgnoreCase('in') |
              /// feet
              (stringIgnoreCase('feet') & stringIgnoreCase('s').optional()) |
              stringIgnoreCase('ft') |
              /// yard
              (stringIgnoreCase('yard') & stringIgnoreCase('s').optional()) |
              stringIgnoreCase('yd'))
          .flatten();

  /// A length with its unit attached to the number, as Therion's
  /// thparse_length reads it: `10m`, `2450cm`. The unit must end the word, so
  /// `10metros` doesn't match as `10m` followed by `etros`.
  Parser numberWithAttachedLengthUnit() =>
      (number() & lengthUnitWord() & (whitespace() | endOfInput()).and()).map(
        (values) => [values[0], values[1]],
      );

  /// angle units
  Parser angleUnit() =>
      (
          /// Degrees
          (stringIgnoreCase('degree') & stringIgnoreCase('s').optional()) |
              stringIgnoreCase('deg') |
              /// Minutes
              (stringIgnoreCase('minute') & stringIgnoreCase('s').optional()) |
              stringIgnoreCase('min') |
              /// Grads
              (stringIgnoreCase('grad') & stringIgnoreCase('s').optional()) |
              /// Mils
              (stringIgnoreCase('mil') & stringIgnoreCase('s').optional()))
          .flatten()
          .trim();

  /// clino units
  Parser clinoUnit() =>
      angleUnit() |
      (stringIgnoreCase('percent') & stringIgnoreCase('age').optional())
          .flatten()
          .trim();

  /// comma separated list of keywords
  Parser csvKeyword() =>
      (keyword() & (char(',') & keyword()).star()).flatten().trim();

  /// on/off options;
  Parser onOffOptions() =>
      quotable(stringIgnoreCase('on') | stringIgnoreCase('off'))
          .map((value) => [value]);

  /// on/off/auto options;
  Parser onOffAutoOptions() => quotable(
    stringIgnoreCase('on') | stringIgnoreCase('off') | stringIgnoreCase('auto'),
  ).map((value) => [value]);

  /// begin/end/both/none options;
  Parser beginEndBothNoneOptions() =>
      stringIgnoreCase('begin') |
      stringIgnoreCase('end') |
      stringIgnoreCase('both') |
      stringIgnoreCase('none');

  /// Command template
  Parser commandTemplate(Parser Function() command) =>
      ref0(command).trim() & endLineComment().optional();

  /// multiline comment
  Parser multiLineComment() => ref1(commandTemplate, multiLineCommentCommand);
  Parser multiLineCommentCommand() =>
      stringIgnoreCase('comment').map((value) => ['multilinecomment']);
  Parser multiLineCommentLine() => any().star().flatten().map(
    (value) => [
      ['multilinecommentline', value],
    ],
  );
  Parser endMultiLineComment() =>
      ref1(commandTemplate, endMultiLineCommentCommand);
  Parser endMultiLineCommentCommand() =>
      stringIgnoreCase('endcomment').map((value) => ['endmultilinecomment']);

  final Parser endWithTrailingSpaces = (whitespace().star() & endOfInput())
      .and();

  final Parser optionMarkerLookahead =
      (whitespace().plus() &
              char(mpDoubleQuote).optional() &
              char('-') &
              pattern('A-Za-z').repeat(2))
          .and();

  /// As in Therion, a `#` at the start of a word starts a comment.
  final Parser commentLookahead = (whitespace().plus() & char(mpCommentChar))
      .and();

  /// ID value that may contain spaces until the next option marker (" -XX"),
  /// comment or end-of-line. Characters a Therion ext_keyword does not accept
  /// (spaces included) are replaced by `_`.
  Parser idFreeString() => _idFreeStringTemplate().map((value) => value);

  Parser _idFreeStringTemplate() {
    return any()
        .starLazy(
          optionMarkerLookahead | commentLookahead | endWithTrailingSpaces,
        )
        .flatten()
        .trim()
        .where(
          (value) =>
              value.isNotEmpty &&
              !value.startsWith('-') &&
              !value.startsWith('"'),
          message: 'Value cannot be empty or start with - or "',
        )
        .map((value) {
          final String normalized = THIDAux.toExtKeyword(value);
          final bool wasChanged = normalized != value;

          if (wasChanged) {
            changedValue = true;
          }

          return wasChanged ? [normalized, wasChanged] : [normalized];
        });
  }

  /// Reference value that may contain spaces until the next option marker
  /// (" -XX"), comment or end-of-line. Characters invalid in a Therion
  /// `name@survey` reference (spaces included) are replaced by `_`.
  Parser referenceFreeString() {
    return any()
        .starLazy(
          optionMarkerLookahead | commentLookahead | endWithTrailingSpaces,
        )
        .flatten()
        .trim()
        .where(
          (value) =>
              value.isNotEmpty &&
              !value.startsWith('-') &&
              !value.startsWith('"'),
          message: 'Value cannot be empty or start with - or "',
        )
        .map((value) {
          final String normalized = _toReference(value);
          final bool wasChanged = normalized != value;

          if (wasChanged) {
            changedValue = true;
          }

          return wasChanged ? [normalized, wasChanged] : normalized;
        });
  }

  /// [value] with the characters invalid in a Therion `name@survey` reference
  /// replaced by `_`.
  static String _toReference(String value) =>
      value.replaceAll(RegExp(r"[^A-Za-z0-9_./@'*+,-]"), '_');

  /// A quoted string that isn't empty.
  Parser nonEmptyQuotedString() => quotedString().trim().where(
    (dynamic value) => (value as String).trim().isNotEmpty,
    message: 'Value cannot be empty',
  );

  /// An ID in quotes. Unlike [idFreeString], it isn't normalized: one with
  /// characters Therion doesn't accept is refused.
  Parser quotedID() => nonEmptyQuotedString()
      .where(
        (dynamic value) => THIDAux.toExtKeyword(value as String) == value,
        message: 'Invalid ID in quotes',
      )
      .map((dynamic value) => [value]);

  /// A reference in quotes. As [quotedID], it isn't normalized.
  Parser quotedReference() => nonEmptyQuotedString().where(
    (dynamic value) => _toReference(value as String) == value,
    message: 'Invalid reference in quotes',
  );

  /// The spec of an option whose value is a [reference], which is already a
  /// list when it had to be normalized.
  List<dynamic> _referenceSpec(dynamic value) =>
      (value is List) ? value : [value];

  /// encoding
  Parser encodingStartChar() => pattern('A-Za-z');
  Parser encodingNonStartChar() => (keywordStartChar() | pattern('0-9-'));
  Parser encodingName() => (encodingStartChar() & encodingNonStartChar().star())
      .flatten()
      .trim()
      .map((value) => value.toUpperCase());
  Parser encodingCommand() =>
      stringIgnoreCase('encoding') & quotable(encodingName());
  Parser encoding() => ref1(commandTemplate, encodingCommand);

  /// TODO: input
  /// TODO: survey
  /// TODO: centreline

  /// scrap
  Parser scrap() => ref1(commandTemplate, scrapCommand);
  Parser scrapCommand() => scrapRequired() & scrapOptions();
  Parser scrapRequired() =>
      stringIgnoreCase('scrap') &
      (reference() | extKeyword().map((value) => [value, false]));
  Parser scrapOptions() => dashOption(
    attrOption() |
        authorOption() |
        copyrightOption() |
        csOption() |
        flipOption() |
        projectionOption() |
        scrapScaleOption() |
        sketchOption() |
        stationNamesOption() |
        stationsOption() |
        titleOption() |
        wallsOption(),
  ).star();

  /// scrap -author
  Parser authorOption() => optionName('author') & authorOptions();
  Parser authorOptions() => quotable(dateTimeAllVariations()) & person();

  /// scrap -copyright
  Parser copyrightOption() => optionName('copyright') & copyrightOptions();
  Parser copyrightOptions() => quotable(dateTimeAllVariations()) & anyString();

  /// scrap -cs
  Parser csOption() => optionName('cs') & csSpec();
  Parser csSpec() => quotable(csSpecs()).map((value) => [value]);

  Parser csSpecs() =>
      (csUtm() | csStrings() | csJtsk() | csEpsgEsri() | csEtrs() | csOsgb())
          .trim();
  Parser csUtm() =>
      (string('UTM') &
              ((pattern('1-6') & digit()) | digit()) &
              pattern('NS').optional())
          .flatten();
  Parser csStrings() =>
      (string('lat-long') | string('long-lat') | string('S-MERC'));
  Parser csJtsk() =>
      (char('i').optional() & string('JTSK') & string('03').optional())
          .flatten();
  Parser csEpsgEsri() =>
      ((string('EPSG') | string('ESRI')) & char(':') & digit().plus())
          .flatten();
  Parser csEtrs() =>
      (string('ETRS') &
              ((char('2') & pattern('89')) | (char('3') & pattern('0-7')))
                  .optional())
          .flatten();
  Parser csOsgb() =>
      (string('OSGB:') & pattern('HNOST') & pattern('A-HJ-Z')).flatten();

  /// scrap -flip
  Parser flipOption() =>
      optionName('flip') & flipOptions().map((value) => [value]);
  Parser flipOptions() => quotable(
    stringIgnoreCase('none') |
        stringIgnoreCase('horizontal') |
        stringIgnoreCase('vertical'),
  );

  /// scrap -projection
  Parser projectionSimpleSpec() =>
      // type: none
      (stringIgnoreCase('none') &
          ((char(':') & keyword()).pick(1))
              .optional()
              .map((value) => value == null ? {} : {'index': value})) |
      // type: plan with optional index
      (stringIgnoreCase('plan') &
          ((char(':') & keyword()).pick(1))
              .optional()
              .map((value) => value == null ? {} : {'index': value})) |
      // type: elevation with optional index without view direction
      (stringIgnoreCase('elevation') &
          ((char(':') & keyword()).pick(1))
              .optional()
              .map((value) => value == null ? {} : {'index': value})) |
      // type: extended with optional index
      (stringIgnoreCase('extended') &
          ((char(':') & keyword()).pick(1))
              .optional()
              .map((value) => value == null ? {} : {'index': value}));

  Parser projectionElevationWithDirectionSpec() =>
      (stringIgnoreCase('elevation') &
              ((char(':') & keyword()).pick(1)).optional() & // index (optional)
              number().trim() & // angle
              angleUnit()
                  .optional() // angle unit (optional)
                  )
          .map((list) {
            // list structure BEFORE this map:
            // ['elevation', indexOrNull, angle, angleUnitOrNull]
            final Map<String, dynamic> map = <String, dynamic>{
              'index': list[1],
              'angle': list[2],
              'angle_unit': list[3],
            }..removeWhere((k, v) => v == null);

            return ['elevation', map];
          });

  Parser projectionSpec() =>
      (projectionSimpleSpec() |
              bracketedOrQuoted(
                (projectionElevationWithDirectionSpec() |
                        projectionSimpleSpec())
                    .trim(),
              ))
          .trim();
  Parser projectionOption() => optionName('projection') & projectionSpec();

  /// scrap -scale
  Parser scrapScaleOption() => optionName('scale') & scrapScaleSpec();
  Parser scrapScaleSpec() =>
      quotable(number()).map((value) => [value]) |
      bracketedOrQuoted(scrapScaleNumber());
  Parser scrapScaleNumber() =>
      (number().trim() &
          number().trim() &
          number().trim() &
          number().trim() &
          number().trim() &
          number().trim() &
          number().trim() &
          number().trim() &
          lengthUnit().optional()) |
      (number().trim() & number().trim() & lengthUnit()) |
      (number().trim() & lengthUnit().optional());

  /// scrap -sketch
  Parser sketchOption() => optionName('sketch') & sketchSpec();
  Parser sketchSpec() => (anyString() & pointData()).trim();

  /// scrap -station-names
  Parser stationNamesOption() =>
      optionName('station-names') & stationNamesSpec();

  /// The prefix and suffix are kept as written, with their quotes: who uses
  /// them reads their values with [GrammarUtils.argumentValue].
  Parser stationNamesSpec() =>
      ((string('[]') | pattern('^[] \t').plus()).flatten().trim()).repeat(2, 2);

  /// scrap -stations
  Parser stationsOption() =>
      optionName('stations') & anyString().map((value) => [value]);

  /// scrap -title
  Parser titleOption() => optionName('title') & titleOptions();
  Parser titleOptions() => anyString().map((value) => [value]);

  /// scrap -walls
  Parser wallsOption() => optionName('walls') & onOffAutoOptions();

  /// endscrap [id]
  Parser endscrap() => ref1(commandTemplate, endscrapCommand);
  Parser endscrapCommand() =>
      (stringIgnoreCase('endscrap') &
              (thWhitespace() & (quotedString() | extKeyword()))
                  .pick(1)
                  .optional())
          .map((value) => [value[0], value[1]]);

  /// join
  ///
  /// Its arguments are kept as written. As Therion stops at a `join` without
  /// two items, it isn't read as one.
  Parser join() => ref1(commandTemplate, joinCommand);
  Parser joinCommand() =>
      (stringIgnoreCase('join') &
              thWhitespace() &
              GrammarUtils.rawArguments().where(
                (String arguments) =>
                    THJoin.splitWords(GrammarUtils.splitArguments(arguments))
                        .items
                        .length >=
                    THJoin.minItems,
              ))
          .map((value) => ['join', value[2]]);

  /// point
  Parser point() => ref1(commandTemplate, pointCommand);
  Parser pointCommand() => pointRequired() & pointOptions();
  Parser pointRequired() => stringIgnoreCase('point') & pointData() & plaType();
  Parser plaType() =>
      quotable(keyword() & (char(':') & keyword()).pick(1).optional());
  Parser pointOptions() => dashOption(
    alignOption() |
        attrOption() |
        clipOption() |
        contextOption() |
        distOption() |
        idOption() |
        exploredOption() |
        fromOption() |
        orientationOption() |
        placeOption() |
        plScaleOption() |
        scrapOption() |
        stationNameOption() |
        subtypeOption() |
        textOption() |
        valueOption() |
        visibilityOption(),
  ).star();

  /// point -align
  Parser alignOption() => optionName('align') & alignOptions();
  Parser alignOptions() => quotable(
    stringIgnoreCase('bottom-left') |
        stringIgnoreCase('bottom-right') |
        stringIgnoreCase('bottom') |
        stringIgnoreCase('bl') |
        stringIgnoreCase('br') |
        stringIgnoreCase('b') |
        stringIgnoreCase('center') |
        stringIgnoreCase('c') |
        stringIgnoreCase('left') |
        stringIgnoreCase('l') |
        stringIgnoreCase('right') |
        stringIgnoreCase('r') |
        stringIgnoreCase('top-left') |
        stringIgnoreCase('top-right') |
        stringIgnoreCase('top') |
        stringIgnoreCase('tl') |
        stringIgnoreCase('tr') |
        stringIgnoreCase('t'),
  ).map((value) => [value]);

  /// point, line, area, scrap -attr
  Parser attrOption() => optionName('attr') & attrOptions();
  Parser attrOptions() =>
      quotable(alphanumericChars().flatten()) & anyString().trim();

  /// point -clip
  Parser clipOption() => optionName('clip') & onOffOptions();
  Parser clipCommandLikeOption() => clipOption();

  /// point -context
  Parser contextOption() => optionName('context') & contextOptions();
  Parser contextCommandLikeOption() => contextOption();
  Parser contextOptions() => quotable(keyword()) & quotable(keyword());

  /// point -dist
  Parser distOption() => optionName('dist') & distOptions();
  Parser distOptions() =>
      (quotable(number()).map((value) => [value]) |
              bracketedOrQuoted(number() & lengthUnit()))
          .trim();

  /// point -explored
  Parser exploredOption() => optionName('explored') & exploredOptions();
  Parser exploredOptions() =>
      (numberWithAttachedLengthUnit().trim() |
              quotable(number()).map((value) => [value]) |
              bracketedOrQuoted(number() & lengthUnit()) |
              (quotedTemplate(nan().flatten()) | wordNan()).trim().map(
                (value) => [value],
              ))
          .trim();

  /// point/line -id
  Parser idOption() => optionName('id') & idOptions();
  Parser idCommandLikeOption() => idOption();
  Parser idOptions() =>
      quotedID() |
      idFreeString() |
      extKeyword().trim().map((value) => [value, false]);

  /// point -from
  Parser fromOption() => optionName('from') & fromOptions();

  /// A station, which may be of another survey (`1@side`), as Therion reads
  /// it with `thparse_objectname`.
  Parser fromOptions() =>
      quotedString().trim().map((value) => [value]) |
      reference().trim().map(_referenceSpec);

  /// point -name|-station
  Parser stationNameOption() =>
      (optionName('name') | optionName('station')) & stationNameOptions();
  Parser stationNameOptions() =>
      quotedString().trim().map((value) => [value]) |
      reference().trim().map(_referenceSpec);

  /// point -orientation
  Parser orientationOption() =>
      (optionName('orientation') | optionName('orient')).map(
        (value) => 'orientation',
      ) &
      orientationOptions();
  Parser orientationCommandLikeOption() => orientationOption();
  Parser orientationOptions() => quotable(number()).map((value) => [value]);

  /// point/line/area -place
  Parser placeOption() => optionName('place') & placeOptions();
  Parser placeCommandLikeOption() => placeOption();
  Parser placeOptions() => quotable(
    stringIgnoreCase('bottom') |
        stringIgnoreCase('default') |
        stringIgnoreCase('top'),
  ).map((value) => [value]);

  /// point/line -scale
  Parser plScaleOption() => optionName('scale') & plScaleOptions();
  Parser lineScaleCommandLikeOption() => plScaleOption();
  Parser plScaleOptions() =>
      quotable(
        stringIgnoreCase('tiny') |
            stringIgnoreCase('xs') |
            stringIgnoreCase('small') |
            stringIgnoreCase('s') |
            stringIgnoreCase('normal') |
            stringIgnoreCase('m') |
            stringIgnoreCase('large') |
            stringIgnoreCase('l') |
            stringIgnoreCase('huge') |
            stringIgnoreCase('xl'),
      ).map((value) => ['multiplechoice', value]) |
      quotable(number()).map((value) => ['numeric', value]);

  /// point -scrap
  Parser scrapOption() => optionName('scrap') & scrapOptionOptions();
  Parser scrapOptionOptions() =>
      (quotedString().trim() | unquotedString().flatten().trim()).map(
        (value) => [value],
      );

  /// point/line -subtype
  Parser subtypeOption() => optionName('subtype') & subtypeOptions();
  Parser subtypeCommandLikeOption() => subtypeOption();
  Parser subtypeOptions() =>
      (nonEmptyQuotedString() | unquotedString().flatten().trim()).map(
        (value) => [value],
      );

  /// point/line -text
  Parser textOption() => optionName('text') & textOptions();
  Parser textCommandLikeOption() => textOption();
  Parser textOptions() => anyString().map((value) => [value]);

  /// point -value
  Parser valueOption() => optionName('value') & valueOptions();
  Parser valueOptions() =>
      (quotedString().trim() |
              bracketStringGeneral().trim() |
              unquotedString().flatten().trim())
          .map((value) => [value]);

  /// point -visibility
  Parser visibilityOption() => optionName('visibility') & onOffOptions();
  Parser visibilityCommandLikeOption() => visibilityOption();

  /// line
  Parser line() => ref1(commandTemplate, lineCommand);
  Parser lineCommand() => lineRequired() & lineOptions();
  Parser lineRequired() => stringIgnoreCase('line') & plaType();
  Parser lineOptions() => dashOption(
    anchorsOption() |
        attrOption() |
        borderOption() |
        clipOption() |
        closeOption() |
        contextOption() |
        directionOption() |
        gradientOption() |
        headOption() |
        heightOption() |
        idOption() |
        outlineOption() |
        placeOption() |
        rebelaysOption() |
        reverseOption() |
        plScaleOption() |
        subtypeOption() |
        textOption() |
        visibilityOption(),
  ).star();

  /// endline
  Parser endline() => ref1(commandTemplate, endlineCommand);
  Parser endlineCommand() =>
      stringIgnoreCase('endline').map((value) => [value]);

  /// line segment options
  Parser lineSegmentOptions() =>
      (commandLikeOption(
        adjustCommandLikeOption() |
            altitudeCommandLikeOption() |
            anchorsCommandLikeOption() |
            borderCommandLikeOption() |
            clipCommandLikeOption() |
            closeCommandLikeOption() |
            contextCommandLikeOption() |
            directionCommandLikeOption() |
            gradientCommandLikeOption() |
            headCommandLikeOption() |
            heightCommandLikeOption() |
            idCommandLikeOption() |
            lineScaleCommandLikeOption() |
            lsizeCommandLikeOption() |
            markCommandLikeOption() |
            orientationCommandLikeOption() |
            outlineCommandLikeOption() |
            placeCommandLikeOption() |
            rebelaysCommandLikeOption() |
            reverseCommandLikeOption() |
            smoothCommandLikeOption() |
            subtypeCommandLikeOption() |
            textCommandLikeOption() |
            visibilityCommandLikeOption(),
      ).trim()).map(
        (value) => [
          'linecommandlikeoption',
          [value],
        ],
      ) &
      endLineComment().optional();

  /// straightLineSegment
  Parser straightLineSegment() =>
      ref1(commandTemplate, straightLineSegmentCommand);
  Parser straightLineSegmentCommand() => pointData()
      .trim()
      .map((value) => ['endpoint', value])
      .map((value) => ['straightlinesegment', value]);

  /// bezierCurve
  Parser bezierCurveLineSegment() =>
      ref1(commandTemplate, bezierCurveLineSegmentCommand);
  Parser bezierCurveLineSegmentCommand() =>
      (pointData().trim().map((value) => ['controlpoint1', value]) &
              pointData().trim().map((value) => ['controlpoint2', value]) &
              pointData().trim().map((value) => ['endpoint', value]))
          .map((value) => ['beziercurvelinesegment', value]);

  /// line -adjust
  Parser adjustCommandLikeOption() => optionName('adjust') & adjustOptions();
  Parser adjustOptions() =>
      quotable(stringIgnoreCase('horizontal') | stringIgnoreCase('vertical'))
          .map((value) => [value]);

  /// line -altitude
  Parser altitudeCommandLikeOption() => optionName('altitude') & valueOptions();
  Parser altitudeOptions() =>
      (quotedString().trim() |
              bracketStringGeneral().trim() |
              unquotedString().flatten().trim())
          .map((value) => [value]);

  /// line -anchors
  Parser anchorsOption() => optionName('anchors') & onOffOptions();
  Parser anchorsCommandLikeOption() => anchorsOption();

  /// line -border
  Parser borderOption() => optionName('border') & onOffOptions();
  Parser borderCommandLikeOption() => borderOption();

  /// line -close
  Parser closeOption() => optionName('close') & onOffAutoOptions();
  Parser closeCommandLikeOption() => closeOption();

  /// line -direction
  Parser directionOption() => optionName('direction') & directionOptions();
  Parser directionOptions() =>
      quotable(beginEndBothNoneOptions()).map((value) => [value]);
  Parser directionCommandLikeOption() =>
      optionName('direction') & directionLineSegmentOptions();
  Parser directionLineSegmentOptions() =>
      quotable(beginEndBothNoneOptions() | stringIgnoreCase('point'))
          .map((value) => [value]);

  /// line -gradient
  Parser gradientOption() => optionName('gradient') & gradientOptions();
  Parser gradientGeneralOptions() =>
      stringIgnoreCase('none') | stringIgnoreCase('center');
  Parser gradientOptions() =>
      quotable(gradientGeneralOptions()).map((value) => [value]);
  Parser gradientCommandLikeOption() =>
      optionName('gradient') & gradientLineSegmentOptions();

  /// As Therion's `thline::parse_gradient`, which reads the line and the
  /// line point forms alike.
  Parser gradientLineSegmentOptions() =>
      quotable(gradientGeneralOptions() | stringIgnoreCase('point'))
          .map((value) => [value]);

  /// line -head
  Parser headOption() => optionName('head') & headOptions();
  Parser headCommandLikeOption() => headOption();
  Parser headOptions() =>
      quotable(beginEndBothNoneOptions()).map((value) => [value]);

  /// line -height
  Parser heightOption() => optionName('height') & heightOptions();
  Parser heightCommandLikeOption() => heightOption();
  Parser heightOptions() => quotable(number()).map((value) => [value]);

  /// linepoint l-size/size
  Parser lsizeCommandLikeOption() =>
      (optionName('l-size') | optionName('size')).map((value) => 'l-size') &
      lsizeOptions();
  Parser lsizeOptions() => quotable(number()).map((value) => [value]);

  /// linepoint -mark
  Parser markCommandLikeOption() => optionName('mark') & markOptions();
  Parser markOptions() => quotable(keyword()).map((value) => [value]);

  /// line -outline
  Parser outlineOption() => optionName('outline') & outlineOptions();
  Parser outlineCommandLikeOption() => outlineOption();
  Parser outlineOptions() => quotable(
    stringIgnoreCase('in') | stringIgnoreCase('out') | stringIgnoreCase('none'),
  ).map((value) => [value]);

  /// line -rebelays
  Parser rebelaysOption() => optionName('rebelays') & onOffOptions();
  Parser rebelaysCommandLikeOption() => rebelaysOption();

  /// line -reverse
  Parser reverseOption() => optionName('reverse') & onOffOptions();
  Parser reverseCommandLikeOption() => reverseOption();

  /// line -smooth
  Parser smoothCommandLikeOption() => optionName('smooth') & onOffAutoOptions();

  /// area
  Parser area() => ref1(commandTemplate, areaCommand);
  Parser areaCommand() => areaRequired() & areaOptions();
  Parser areaRequired() => stringIgnoreCase('area') & plaType();
  Parser areaOptions() => dashOption(
    attrOption() |
        clipOption() |
        contextOption() |
        idOption() |
        placeOption() |
        visibilityOption(),
  ).star();
  Parser areaCommandLikeOptions() =>
      (commandLikeOption(
        clipCommandLikeOption() |
            contextCommandLikeOption() |
            idCommandLikeOption() |
            placeCommandLikeOption() |
            visibilityCommandLikeOption(),
      ).trim()).map(
        (value) => [
          'areaCommandLikeOption',
          [value],
        ],
      ) &
      endLineComment().optional();

  /// area border reference
  Parser borderLineReference() =>
      ref1(commandTemplate, borderLineReferenceCommand);
  Parser borderLineReferenceCommand() =>
      reference().map((value) => ['areaborderthid', value]);

  /// endarea
  Parser endarea() => ref1(commandTemplate, endareaCommand);
  Parser endareaCommand() =>
      stringIgnoreCase('endarea').map((value) => [value]);

  /// xtherion config
  Parser xtherionConfig() =>
      (stringIgnoreCase(mpXTherionConfigID).trim() &
              (keyword() & any().plus().flatten().trim()))
          .map((value) => [value]);

  /// mapiah config
  Parser mapiahConfig() =>
      (stringIgnoreCase(mpMapiahConfigID).trim() &
              (keyword() & any().plus().flatten().trim()))
          .map((value) => [value]);
}
