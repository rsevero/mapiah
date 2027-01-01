// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures how long the program works for each character typed in the middle
/// of a large `.th` file, in three generated files that tell the size of the
/// text and its wrapped lines apart. For each file, it writes the work of:
///
/// - the text editor, for a whole key: the change, the build, the layout and
///   the paint, without the time of the thread that draws and without waiting
///   for the screen;
/// - Flutter's text field alone, with the same text, style and width: the
///   least a key can take while the editor uses this field;
/// - coloring the whole text once;
/// - measuring the lines of the overview ruler and of the line numbers once,
///   all of them.
///
/// The last two are what a key took when it colored and measured everything.
/// It reads no file and no setting. Read _Timing Tests_ in `AGENTS.md` before
/// running it:
///
/// `flutter build linux --release -t benchmark/text_editor_typing_benchmark.dart`
/// `build/linux/x64/release/bundle/mapiah`
///
/// `--dart-define=line_count=<lines>` makes the files smaller than 20,000
/// lines. A browser needs it: the graphics engine runs out of memory there
/// while typing in the larger ones.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show RenderEditable;
import 'package:flutter/services.dart';
import 'package:mapiah/main.dart' show mpLocator;
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/auxiliary/th_text_editor_syntax_highlighter.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_window.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const int _lineCount = int.fromEnvironment('line_count', defaultValue: 20000);
const int _shortLineLength = 40;
const int _longLineLength = 200;

/// The width leaves 97 characters in a row of the editor's text.
const Size _editorSize = Size(860, 640);

const int _warmUpKeys = 2;
const int _measuredKeys = 9;
const int _partRepetitions = 5;

/// Longer than the pause after which the editor compares the text with the
/// saved one, so that work isn't in the next key.
const Duration _pause = Duration(milliseconds: 500);
const Duration _settleTime = Duration(seconds: 2);
const int _maxFramesPerKey = 10;

/// A `.th` text of [lineCount] lines of [lineLength] characters.
String _text({required int lineCount, required int lineLength}) {
  final StringBuffer buffer = StringBuffer();

  for (int line = 0; line < lineCount; line++) {
    final String shot =
        '    $line ${line + 1} ${(line % 97) / 10} ${line % 360} -12.5 # ';

    buffer.write(shot);

    for (int length = shot.length; length < lineLength; length++) {
      buffer.write(((length % 7) == 0) ? ' ' : 'a');
    }
    if (line < (lineCount - 1)) {
      buffer.write('\n');
    }
  }

  return buffer.toString();
}

/// Times the work of each frame, without the wait between frames.
class _TimingBinding extends WidgetsFlutterBinding {
  final Stopwatch work = Stopwatch();

  @override
  void handleBeginFrame(Duration? rawTimeStamp) {
    work.start();
    super.handleBeginFrame(rawTimeStamp);
    work.stop();
  }

  @override
  void handleDrawFrame() {
    work.start();
    super.handleDrawFrame();
    work.stop();
  }
}

late final _TimingBinding _binding;

/// The median of [times], in milliseconds, and their range.
String _summary(List<double> times) {
  final List<double> sorted = times.toList()..sort();

  return '${sorted[sorted.length ~/ 2].toStringAsFixed(1)} ms '
      '(${sorted.first.toStringAsFixed(1)} to '
      '${sorted.last.toStringAsFixed(1)})';
}

List<double> _timesOf(VoidCallback action) => <double>[
  for (int i = 0; i < _partRepetitions; i++)
    () {
      final Stopwatch stopwatch = Stopwatch()..start();

      action();

      return stopwatch.elapsedMicroseconds / 1000;
    }(),
];

Future<void> _finishFrames() async {
  for (
    int frame = 0;
    (frame < _maxFramesPerKey) && _binding.hasScheduledFrame;
    frame++
  ) {
    await _binding.endOfFrame;
  }
}

EditableTextState _field() {
  EditableTextState? field;

  void visit(Element element) {
    if ((element is StatefulElement) && (element.state is EditableTextState)) {
      field = element.state as EditableTextState;
    } else {
      element.visitChildren(visit);
    }
  }

  _binding.rootElement!.visitChildren(visit);

  return field!;
}

/// Types [letter] at the end of the line in the middle of the text, as the text
/// input of the system does, and returns the work of each key in milliseconds.
/// Each call on the same text needs another letter: Flutter's engine keeps the
/// last texts it laid out, and a text it knows takes a fifth of the time.
Future<List<double>> _typingTimes(String letter) async {
  final EditableTextState field = _field();
  final List<double> times = <double>[];

  field.widget.focusNode.requestFocus();
  await Future<void>.delayed(_pause);

  final String text = field.textEditingValue.text;
  int offset = text.indexOf('\n', text.length ~/ 2);

  field.userUpdateTextEditingValue(
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    ),
    SelectionChangedCause.keyboard,
  );
  field.bringIntoView(TextPosition(offset: offset));
  await Future<void>.delayed(_pause);

  for (int key = 0; key < (_warmUpKeys + _measuredKeys); key++) {
    final TextEditingValue next = TextEditingValue(
      text: field.textEditingValue.text.replaceRange(offset, offset, letter),
      selection: TextSelection.collapsed(offset: offset + 1),
    );

    offset++;
    _binding.work
      ..reset()
      ..start();
    field.updateEditingValue(next);
    _binding.work.stop();
    await _finishFrames();

    if (key >= _warmUpKeys) {
      times.add(_binding.work.elapsedMicroseconds / 1000);
    }
    await Future<void>.delayed(_pause);
  }

  return times;
}

Future<void> _show(Widget child) async {
  runApp(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: _editorSize.width,
          maxWidth: _editorSize.width,
          minHeight: _editorSize.height,
          maxHeight: _editorSize.height,
          child: child,
        ),
      ),
    ),
  );
  await Future<void>.delayed(_settleTime);
}

/// The times to measure every line that a key used to measure.
List<double> _lineMeasureTimes() {
  final RenderEditable field = _field().renderEditable;
  final String text = field.plainText;
  final List<int> lineStarts = <int>[0];

  for (int index = 0; index < text.length; index++) {
    if (text.codeUnitAt(index) == 0x0A) {
      lineStarts.add(index + 1);
    }
  }

  final double rowHeight = field.preferredLineHeight;
  final THTextEditorFieldLineGeometry geometry = THTextEditorFieldLineGeometry(
    renderEditable: field,
    lineStarts: lineStarts,
    lineHeight: rowHeight,
    textLength: text.length,
  );
  final int rowsInView = (_editorSize.height / rowHeight).ceil();
  final int firstLine = (lineStarts.length ~/ 2) - rowsInView;
  final int margin = math.max(
    rowsInView,
    mpTextEditorOverlayWindowMinMarginLines,
  );

  return _timesOf(() {
    THTextEditorSampledLineGeometry.measure(
      geometry,
      lineCount: lineStarts.length,
    );
    THTextEditorLineWindow.measure(
      geometry,
      firstLine: firstLine - margin,
      endLine: firstLine + rowsInView + margin,
      rowHeight: rowHeight,
    );
  });
}

/// Flutter's text field alone, as the editor lays it out.
Future<List<double>> _fieldTimes(String text, double width) async {
  final TextStyle style = TextStyle(
    fontFamily: mpMonospaceFontFamily,
    fontFamilyFallback: MPFontAux.fallbackFor(mpMonospaceFontFamily),
    fontSize: mpTextEditorFontSize,
    height: mpTextEditorLineHeight,
    letterSpacing: 0,
    wordSpacing: 0,
    color: Colors.transparent,
  );

  await _show(
    Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: TextField(
          controller: TextEditingController(text: text),
          maxLines: null,
          expands: true,
          decoration: const InputDecoration.collapsed(hintText: ''),
          style: style,
          strutStyle: StrutStyle(
            fontFamily: mpMonospaceFontFamily,
            fontFamilyFallback: MPFontAux.fallbackFor(mpMonospaceFontFamily),
            fontSize: mpTextEditorFontSize,
            height: mpTextEditorLineHeight,
            forceStrutHeight: true,
          ),
        ),
      ),
    ),
  );

  return _typingTimes('f');
}

Future<void> _measure(String name, String text) async {
  final String path = '/$name.th';

  await mpLocator.mpFileSystem.writeAsBytes(
    path,
    Uint8List.fromList(text.codeUnits),
  );

  final THTextEditorController controller = THTextEditorController(
    projectController: mpLocator.thProjectController,
  );

  await controller.loadFile(path);
  await _show(THTextEditorWidget(controller: controller));

  final List<double> editorTimes = await _typingTimes('e');
  final double width = _field().renderEditable.size.width;
  final List<double> lineTimes = _lineMeasureTimes();
  final List<double> colorTimes = _timesOf(() => tokenizeTherionText(text));
  final List<double> fieldTimes = await _fieldTimes(text, width);

  debugPrint(
    '$name: ${text.length} characters, '
    '${width.toStringAsFixed(0)} pixels wide\n'
    '  editor, whole key:   ${_summary(editorTimes)}\n'
    '  text field alone:    ${_summary(fieldTimes)}\n'
    '  coloring everything: ${_summary(colorTimes)}\n'
    '  measuring all lines: ${_summary(lineTimes)}',
  );
}

Future<void> main() async {
  _binding = _TimingBinding();

  /// The settings the user has saved are neither read nor changed.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  mpLocator.appLocalizations = AppLocalizationsEn();
  mpLocator.mpFileSystem = MPMemoryFileSystem();
  await mpLocator.mpSettingsController.initialized;

  debugPrint(
    'mode: ${kReleaseMode
        ? 'release'
        : kProfileMode
        ? 'profile'
        : 'debug'}',
  );
  await _measure(
    'wrapped lines',
    _text(lineCount: _lineCount, lineLength: _longLineLength),
  );
  await _measure(
    'as many lines, not wrapped',
    _text(lineCount: _lineCount, lineLength: _shortLineLength),
  );

  /// As many characters as the wrapped lines, with their line endings.
  await _measure(
    'as many characters, not wrapped',
    _text(
      lineCount: (_lineCount * (_longLineLength + 1)) ~/ (_shortLineLength + 1),
      lineLength: _shortLineLength,
    ),
  );
  debugPrint('done');
  await SystemNavigator.pop();
}
