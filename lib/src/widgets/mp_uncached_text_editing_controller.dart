// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mapiah/src/constants/mp_constants.dart';

/// The controller of a field for a long text, such as a whole file, that keeps
/// Flutter's engine from storing the layout of each version of the text.
///
/// The engine (the `ParagraphCache` of Skia) stores the last layouts, about 90
/// bytes for each character, up to a number of texts whatever their size. It
/// leaves out a text being typed, which it knows by comparing it only with the
/// last text it stored: they start, or end, with the same 40 bytes. In a field
/// alone, this works. When other texts are laid out between two keys, such as
/// line numbers, it stored the whole file again at each key: a browser ran out
/// of memory after about 25 keys in a file of 20,000 lines, and Mapiah took
/// more than 6 GB on Linux after 60 keys in such a file.
///
/// See [MPUncachedTextSpan], which puts this comparison right.
class MPUncachedTextEditingController extends TextEditingController {
  MPUncachedTextEditingController.fromValue(super.value) : super.fromValue();

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final TextSpan span = super.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );

    return MPUncachedTextSpan(
      text: span.text,
      style: span.style,
      children: span.children,
    );
  }
}

/// A text whose layout the engine doesn't store. Just before it, a short text
/// with the same start is laid out. The engine stores that one, then takes this
/// one for the same text being typed.
class MPUncachedTextSpan extends TextSpan {
  /// The first half of a character made of two UTF-16 code units.
  static const int _surrogateMask = 0xFC00;
  static const int _highSurrogate = 0xD800;

  /// Makes each short text a new one: the engine only compares with a text it
  /// stored, and it doesn't store again one it knows.
  static int _leadCount = 0;

  /// The last short text, so tests can check it.
  @visibleForTesting
  static String lastLead = '';

  const MPUncachedTextSpan({super.text, super.style, super.children});

  @override
  void build(
    ui.ParagraphBuilder builder, {
    TextScaler textScaler = TextScaler.noScaling,
    List<PlaceholderDimensions>? dimensions,
  }) {
    _layOutLead();
    super.build(builder, textScaler: textScaler, dimensions: dimensions);
  }

  void _layOutLead() {
    final String wholeText = toPlainText(includeSemanticsLabels: false);

    /// The engine never takes a shorter text for one being typed, and storing
    /// it costs nothing.
    if (wholeText.length <= mpParagraphCacheComparedLength) {
      return;
    }

    /// One code unit more than needed, left out when it is the first half of a
    /// character: the engine refuses half a character.
    final bool isCutInCharacter =
        (wholeText.codeUnitAt(mpParagraphCacheComparedLength) &
            _surrogateMask) ==
        _highSurrogate;
    final String start = wholeText.substring(
      0,
      isCutInCharacter
          ? mpParagraphCacheComparedLength
          : (mpParagraphCacheComparedLength + 1),
    );

    lastLead = '$start ${_leadCount++}';

    final ui.ParagraphBuilder builder = ui.ParagraphBuilder(
      ui.ParagraphStyle(),
    );

    /// A [TextSpan] also replaces a text that the engine refuses.
    TextSpan(text: lastLead).build(builder);
    builder.build()
      ..layout(const ui.ParagraphConstraints(width: double.infinity))
      ..dispose();
  }
}
