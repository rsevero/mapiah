#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:io';

/// Generates `lib/src/painters/therion_sbe/mp_therion_point_symbols_sbe.dart`,
/// Mapiah's drawings of Therion's SBE point symbols, from Therion's own
/// `uSBE.mp`.
///
/// Every SBE point symbol is a fixed MetaPost picture: fills and strokes with
/// fixed pens, centered and scaled so that its larger side is `u`. Instead of
/// porting those pictures by hand, this script has MetaPost itself (`mpost`)
/// call each `p_*_SBE` macro, writes each result as SVG, and converts the SVG
/// paths to Dart `Path` data. MetaPost does all the geometry: the centering,
/// the scaling and the bounding box, pen width included.
///
/// Run it from the repository root, whenever `uSBE.mp` changes:
///
/// ```sh
/// dart --packages=scripts/no_packages.json \
///   scripts/generate_therion_sbe_point_symbols.dart [--sbe <uSBE.mp>]
/// ```
///
/// `--sbe` defaults to `~/devel/therion-rsevero/src/therion-mpost/uSBE.mp`.
/// `mpost` must be in `PATH`.

const String outputPath =
    'lib/src/painters/therion_sbe/mp_therion_point_symbols_sbe.dart';

/// MetaPost's `u` while generating. Coordinates are divided by it, so a
/// large value only keeps more precision.
const double generationU = 1000;

/// Decimal places kept for coordinates and widths, in units of `u`.
const int fractionDigits = 5;

/// `p_<macro>_SBE` macro name → `MPTherionPointSymbol` name stem, for every
/// SBE point macro in `uSBE.mp`.
const Map<String, String> sbePointMacros = <String, String>{
  'altar': 'altar',
  'archeoexcavation': 'archeoExcavation',
  'audio': 'audio',
  'bat': 'bat',
  'bones': 'bones',
  'danger': 'danger',
  'electriclight': 'electricLight',
  'exvoto': 'exVoto',
  'gate': 'gate',
  'humanbones': 'humanBones',
  'masonry': 'masonry',
  'mud': 'mud',
  'mudcrack': 'mudcrack',
  'nameplate': 'nameplate',
  'nowheelchair': 'noWheelchair',
  'pendant': 'pendant',
  'photo': 'photo',
  'seedgermination': 'seedGermination',
  'treetrunk': 'treeTrunk',
  'volcano': 'volcano',
  'walkway': 'walkway',
  'waterdrip': 'waterDrip',
  'wheelchair': 'wheelchair',
};

/// The Therion macros the SBE point pictures use, reduced to what they do
/// for one point drawn at the origin, unrotated and unscaled. Loading
/// `uSBE.mp` also runs its area pattern definition, so `beginpattern` is
/// defined to discard it.
const String metaPostPrologue = '''
outputformat := "svg";
outputtemplate := "%j-%c.svg";
prologues := 3;
u := 1000;
transform T;
pair U;
U := (1, 1);
primarydef p aligned al = p shifted (xpart al * xpart U, ypart al * ypart U) enddef;
def thdraw expr p = addto currentpicture also (p transformed T) enddef;
def beginpattern(suffix s) = begingroup save currentpicture; picture currentpicture; currentpicture := nullpicture; enddef;
def endpattern = endgroup; enddef;
''';

enum SbeShapeKind { fill, stroke }

/// One fill or stroke of a symbol picture, in units of `u`, with Y pointing
/// down as in Flutter.
class SbeShape {
  final SbeShapeKind kind;

  /// `0xAARRGGBB`, or null for black, which Mapiah draws in the symbol's own
  /// color.
  final int? color;
  final double width;
  final String cap;
  final String join;
  final double miterLimit;
  final List<SbePathCommand> commands;

  const SbeShape({
    required this.kind,
    required this.color,
    required this.width,
    required this.cap,
    required this.join,
    required this.miterLimit,
    required this.commands,
  });
}

class SbePathCommand {
  /// `M`, `L`, `C` or `Z`.
  final String command;
  final List<double> coordinates;

  const SbePathCommand(this.command, this.coordinates);
}

Future<int> main(List<String> args) async {
  try {
    final String sbePath = sbePathFromArgs(args);
    final String sbeSource = await File(sbePath).readAsString();

    checkMacros(sbeSource);

    final List<String> stems = sbePointMacros.values.toList()..sort();
    final Map<String, String> macroByStem = <String, String>{
      for (final MapEntry<String, String> entry in sbePointMacros.entries)
        entry.value: entry.key,
    };
    final Directory workDir = await Directory.systemTemp.createTemp(
      'mapiah_sbe_',
    );

    try {
      final File mpFile = File('${workDir.path}/sbe.mp');

      await mpFile.writeAsString(
        buildMetaPostSource(
          sbePath: File(sbePath).absolute.path,
          macros: <String>[for (final String stem in stems) macroByStem[stem]!],
        ),
      );

      final ProcessResult result = await Process.run('mpost', <String>[
        '-interaction=nonstopmode',
        '-halt-on-error',
        'sbe.mp',
      ], workingDirectory: workDir.path);
      final String log = await File('${workDir.path}/sbe.log').readAsString();

      if ((result.exitCode != 0) || log.contains('\n! ')) {
        stderr.writeln(log);
        throw StateError('mpost failed with exit code ${result.exitCode}.');
      }

      final Map<String, List<SbeShape>> shapesByStem =
          <String, List<SbeShape>>{};

      for (int index = 0; index < stems.length; index++) {
        final String svg = await File('${workDir.path}/sbe-${index + 1}.svg')
            .readAsString();

        shapesByStem[stems[index]] = parseMetaPostSvg(svg);
      }

      await File(outputPath).writeAsString(
        renderDartFile(shapesByStem: shapesByStem, macroByStem: macroByStem),
      );
    } finally {
      await workDir.delete(recursive: true);
    }

    stdout.writeln('Wrote $outputPath (${stems.length} symbols).');

    return 0;
  } catch (e) {
    stderr.writeln('Error: $e');

    return 1;
  }
}

/// The `uSBE.mp` path: `--sbe <path>` in [args], or Therion's source in
/// `~/devel/therion-rsevero` by default.
String sbePathFromArgs(List<String> args) {
  final int index = args.indexOf('--sbe');

  if (index >= 0) {
    if (index + 1 >= args.length) {
      throw ArgumentError('--sbe needs a path.');
    }

    return args[index + 1];
  }

  final String home = Platform.environment['HOME'] ?? '';

  return '$home/devel/therion-rsevero/src/therion-mpost/uSBE.mp';
}

/// Throws when `uSBE.mp`'s point macros differ from [sbePointMacros], so a
/// new or renamed SBE point symbol isn't silently left out.
void checkMacros(String sbeSource) {
  final Set<String> found = RegExp(
    r'^def p_([a-z]+)_SBE\b',
    multiLine: true,
  ).allMatches(sbeSource).map((RegExpMatch match) => match.group(1)!).toSet();
  final Set<String> known = sbePointMacros.keys.toSet();

  if (found.length != known.length || !found.containsAll(known)) {
    throw StateError(
      'uSBE.mp point macros differ from sbePointMacros: '
      'missing ${known.difference(found)}, new ${found.difference(known)}.',
    );
  }
}

/// One MetaPost figure per macro, numbered in [macros] order from 1.
String buildMetaPostSource({
  required String sbePath,
  required List<String> macros,
}) {
  final StringBuffer buffer = StringBuffer(metaPostPrologue)
    ..writeln('input $sbePath;');

  for (int index = 0; index < macros.length; index++) {
    buffer.writeln(
      'beginfig(${index + 1}); '
      'p_${macros[index]}_SBE(origin, 0, 1, (0, 0)); endfig;',
    );
  }

  buffer.writeln('end.');

  return buffer.toString();
}

/// Converts one MetaPost SVG figure to shapes in units of `u`, with Y
/// pointing down. MetaPost writes the figure's bounding box in a comment;
/// the SVG coordinates are measured from its upper left corner.
List<SbeShape> parseMetaPostSvg(String svg) {
  final RegExpMatch? boxMatch = RegExp(
    r'Original BoundingBox: (\S+) (\S+) (\S+) (\S+)',
  ).firstMatch(svg);

  if (boxMatch == null) {
    throw const FormatException('SVG without an Original BoundingBox.');
  }

  final double llx = double.parse(boxMatch.group(1)!);
  final double ury = double.parse(boxMatch.group(4)!);
  final List<SbeShape> shapes = <SbeShape>[];

  for (final RegExpMatch match in RegExp(
    r'<path d="([^"]*)" style="([^"]*)"',
  ).allMatches(svg)) {
    final Map<String, String> style = _parseStyle(match.group(2)!);
    final bool isStroke = (style['stroke'] ?? 'none') != 'none';
    final String colorText = isStroke ? style['stroke']! : style['fill']!;

    shapes.add(
      SbeShape(
        kind: isStroke ? SbeShapeKind.stroke : SbeShapeKind.fill,
        color: _parseColor(colorText),
        width: isStroke
            ? double.parse(style['stroke-width']!) / generationU
            : 0,
        cap: style['stroke-linecap'] ?? 'butt',
        join: style['stroke-linejoin'] ?? 'miter',
        miterLimit: double.parse(style['stroke-miterlimit'] ?? '10'),
        commands: _parsePathData(match.group(1)!, llx: llx, ury: ury),
      ),
    );
  }

  if (shapes.isEmpty) {
    throw const FormatException('SVG without paths.');
  }

  return shapes;
}

Map<String, String> _parseStyle(String style) {
  final Map<String, String> result = <String, String>{};

  for (final String declaration in style.split(';')) {
    final int colon = declaration.indexOf(':');

    if (colon < 0) {
      continue;
    }

    result[declaration.substring(0, colon).trim()] = declaration
        .substring(colon + 1)
        .trim();
  }

  return result;
}

/// `rgb(r%,g%,b%)` → `0xAARRGGBB`, or null for black.
int? _parseColor(String text) {
  final RegExpMatch? match = RegExp(r'rgb\(([\d.]+)%,([\d.]+)%,([\d.]+)%\)')
      .firstMatch(text);

  if (match == null) {
    throw FormatException('Unknown SVG color: $text');
  }

  final List<int> channels = <int>[
    for (int group = 1; group <= 3; group++)
      (double.parse(match.group(group)!) * 255 / 100).round(),
  ];

  if (channels.every((int channel) => channel == 0)) {
    return null;
  }

  return 0xFF000000 | (channels[0] << 16) | (channels[1] << 8) | channels[2];
}

List<SbePathCommand> _parsePathData(
  String data, {
  required double llx,
  required double ury,
}) {
  final List<String> tokens = RegExp(r'[MLCZ]|-?[\d.]+(?:e-?\d+)?')
      .allMatches(data)
      .map((RegExpMatch match) => match.group(0)!)
      .toList();
  final List<SbePathCommand> commands = <SbePathCommand>[];
  int index = 0;

  while (index < tokens.length) {
    final String command = tokens[index++];
    final int pointCount = switch (command) {
      'M' || 'L' => 1,
      'C' => 3,
      'Z' => 0,
      _ => throw FormatException('Unexpected SVG path token: $command'),
    };
    final List<double> coordinates = <double>[];

    for (int point = 0; point < pointCount; point++) {
      final double svgX = double.parse(tokens[index++]);
      final double svgY = double.parse(tokens[index++]);

      // SVG Y grows downwards from the box's top, ury: MetaPost's y is
      // ury - svgY, and Flutter's Y-down is its negation.
      coordinates
        ..add((svgX + llx) / generationU)
        ..add((svgY - ury) / generationU);
    }

    commands.add(SbePathCommand(command, coordinates));
  }

  return commands;
}

String renderDartFile({
  required Map<String, List<SbeShape>> shapesByStem,
  required Map<String, String> macroByStem,
}) {
  final List<String> stems = shapesByStem.keys.toList()..sort();
  final StringBuffer buffer = StringBuffer()
    ..writeln('// SPDX-License-Identifier: GPL-3.0-or-later')
    ..writeln('// Copyright (C) 2023- Mapiah Ltda')
    ..writeln()
    ..writeln(
      '// GENERATED by scripts/generate_therion_sbe_point_symbols.dart from',
    )
    ..writeln("// Therion's uSBE.mp. Don't edit by hand: run the script again.")
    ..writeln()
    ..writeln("import 'dart:ui';")
    ..writeln()
    ..writeln(
      "import 'package:mapiah/src/painters/therion_sbe/mp_sbe_picture.dart';",
    )
    ..writeln(
      "import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';",
    )
    ..writeln(
      "import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';",
    )
    ..writeln()
    ..writeln(
      "/// Therion's `p_*_SBE` point symbols (Phase 4D), as MetaPost draws",
    )
    ..writeln(
      '/// them: unit space, Y pointing down, black parts in the symbol color.',
    )
    ..writeln('abstract final class MPTherionPointSymbolsSBE {')
    ..writeln('  static const Map<')
    ..writeln('    MPTherionPointSymbol,')
    ..writeln('    void Function(Canvas, Offset, double, MPTherionSymbolPaint)')
    ..writeln('  >')
    ..writeln('  drawMethods = {');

  for (final String stem in stems) {
    buffer.writeln(
      '    MPTherionPointSymbol.${stem}SBE: _draw${_capitalize(stem)}SBE,',
    );
  }

  buffer.writeln('  };');

  for (final String stem in stems) {
    final String name = _capitalize(stem);

    buffer
      ..writeln()
      ..writeln('  /// `p_${macroByStem[stem]}_SBE`.')
      ..writeln('  static void _draw${name}SBE(')
      ..writeln('    Canvas canvas,')
      ..writeln('    Offset position,')
      ..writeln('    double u,')
      ..writeln('    MPTherionSymbolPaint paint,')
      ..writeln('  ) => _${stem}SBE.draw(canvas, position, u, paint);')
      ..writeln()
      ..writeln('  static final MPSBEPicture _${stem}SBE = MPSBEPicture(')
      ..writeln('    <MPSBEShape>[');

    for (final SbeShape shape in shapesByStem[stem]!) {
      buffer.write(renderShape(shape));
    }

    buffer
      ..writeln('    ],')
      ..writeln('  );');
  }

  buffer.writeln('}');

  return buffer.toString();
}

/// [shape] as an `MPSBEShape` constructor call, indented for a list of
/// shapes.
String renderShape(SbeShape shape) {
  final StringBuffer buffer = StringBuffer();

  if (shape.kind == SbeShapeKind.fill) {
    buffer.writeln('      MPSBEShape.fill(');
  } else {
    buffer
      ..writeln('      MPSBEShape.stroke(')
      ..writeln('        width: ${formatNumber(shape.width)},');

    if (shape.cap != 'butt') {
      buffer.writeln('        cap: StrokeCap.${shape.cap},');
    }

    if (shape.join != 'miter') {
      buffer.writeln('        join: StrokeJoin.${shape.join},');
    }

    if (shape.miterLimit != 10) {
      buffer.writeln('        miterLimit: ${formatNumber(shape.miterLimit)},');
    }
  }

  if (shape.color != null) {
    buffer.writeln(
      '        color: Color(0x'
      '${shape.color!.toRadixString(16).toUpperCase().padLeft(8, '0')}),',
    );
  }

  buffer.writeln('        path: Path()');

  for (final SbePathCommand command in shape.commands) {
    final String coordinates = command.coordinates.map(formatNumber).join(', ');

    buffer.writeln(switch (command.command) {
      'M' => '          ..moveTo($coordinates)',
      'L' => '          ..lineTo($coordinates)',
      'C' => '          ..cubicTo($coordinates)',
      _ => '          ..close()',
    });
  }

  buffer
    ..writeln('          ,')
    ..writeln('      ),');

  return buffer.toString();
}

/// [value] with [fractionDigits] decimal places, without trailing zeros.
String formatNumber(double value) {
  String text = value.toStringAsFixed(fractionDigits);

  if (text.contains('.')) {
    text = text
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '.0');
  }

  return (text == '-0.0') ? '0.0' : text;
}

String _capitalize(String text) => text[0].toUpperCase() + text.substring(1);
