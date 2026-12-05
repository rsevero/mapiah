#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:io';

import 'generate_therion_sbe_point_symbols.dart'
    show
        SbePathCommand,
        SbeShape,
        SbeShapeKind,
        formatNumber,
        metaPostPrologue,
        parseMetaPostSvg,
        sbePathFromArgs;

/// Generates `lib/src/painters/therion_sbe/mp_therion_sbe_line_curves.dart`,
/// the fixed curves of Therion's SBE rimstone lines, from Therion's own
/// `uSBE.mp`.
///
/// `l_rimstonedam_SBE` and `l_rimstonepool_SBE` repeat one wave along the
/// line. MetaPost builds it with Hobby curves through points with fixed
/// directions, which Flutter has no equivalent for, and its shape doesn't
/// depend on the line. So this script has MetaPost (`mpost`) call each macro
/// on a straight line exactly one element long, centered at the origin and
/// pointing along +x, writes the result as SVG, and converts it to Dart
/// `Path` data. The decorators then only rotate and move it to each
/// element's middle.
///
/// Run it from the repository root, whenever `uSBE.mp` changes:
///
/// ```sh
/// dart --packages=scripts/no_packages.json \
///   scripts/generate_therion_sbe_line_curves.dart [--sbe <uSBE.mp>]
/// ```
///
/// `--sbe` defaults to `~/devel/therion-rsevero/src/therion-mpost/uSBE.mp`.
/// `mpost` must be in `PATH`.

const String outputPath =
    'lib/src/painters/therion_sbe/mp_therion_sbe_line_curves.dart';

/// The line macros' own needs on top of [metaPostPrologue]: path drawing and
/// filling, a zero-width pen (only the geometry is wanted), `thdir`, an
/// `adjust_step` that keeps the whole line as one element, and `p`, which
/// `therion.mp` declares as a path.
const String lineMetaPostPrologue = '''
def thdraw expr p =
  if picture p: addto currentpicture also (p transformed T)
  else: addto currentpicture doublepath (p transformed T) withpen currentpen
  fi
enddef;
def thfill expr p = addto currentpicture contour (p transformed T) enddef;
pen PenA, PenB, PenC, PenD;
PenA := PenB := PenC := PenD := pencircle scaled 0;
vardef thdir(expr p, t) = direction t of p enddef;
vardef adjust_step(expr len, s) = len enddef;
path p;
''';

/// SBE line macro → the curve names its figure provides, in the figure's
/// drawing order.
const Map<String, List<String>> sbeLineCurves = <String, List<String>>{
  'rimstonedam': <String>['rimstoneDam'],
  'rimstonepool': <String>['rimstonePoolFill', 'rimstonePoolWave'],
};

/// The element length of each macro in [sbeLineCurves], in units of `u`:
/// `adjust_step`'s second argument.
const Map<String, double> sbeLineElementUnits = <String, double>{
  'rimstonedam': 0.9,
  'rimstonepool': 0.9,
};

Future<int> main(List<String> args) async {
  try {
    final String sbePath = File(sbePathFromArgs(args)).absolute.path;
    final List<String> macros = sbeLineCurves.keys.toList();
    final Directory workDir = await Directory.systemTemp.createTemp(
      'mapiah_sbe_lines_',
    );

    try {
      await File('${workDir.path}/sbe.mp')
          .writeAsString(buildLineMetaPostSource(sbePath: sbePath));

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

      final Map<String, SbeShape> curves = <String, SbeShape>{};

      for (int index = 0; index < macros.length; index++) {
        final List<String> names = sbeLineCurves[macros[index]]!;
        final List<SbeShape> shapes = parseMetaPostSvg(
          await File('${workDir.path}/sbe-${index + 1}.svg').readAsString(),
        );

        if (shapes.length != names.length) {
          throw StateError(
            'l_${macros[index]}_SBE drew ${shapes.length} shapes, '
            'expected ${names.length}.',
          );
        }

        for (int shape = 0; shape < names.length; shape++) {
          curves[names[shape]] = shapes[shape];
        }
      }

      await File(outputPath).writeAsString(renderLineCurvesFile(curves));
    } finally {
      await workDir.delete(recursive: true);
    }

    stdout.writeln('Wrote $outputPath.');

    return 0;
  } catch (e) {
    stderr.writeln('Error: $e');

    return 1;
  }
}

/// One MetaPost figure per macro in [sbeLineCurves], numbered from 1: the
/// macro drawn on a straight line one element long, centered at the origin.
String buildLineMetaPostSource({required String sbePath}) {
  final StringBuffer buffer = StringBuffer(metaPostPrologue)
    ..write(lineMetaPostPrologue)
    ..writeln('input $sbePath;');
  int figure = 1;

  for (final String macro in sbeLineCurves.keys) {
    final double half = sbeLineElementUnits[macro]! / 2;

    buffer.writeln(
      'beginfig($figure); '
      'l_${macro}_SBE((-${half}u, 0) -- (${half}u, 0)); endfig;',
    );
    figure++;
  }

  buffer.writeln('end.');

  return buffer.toString();
}

/// The Dart file with every curve in [curves], in MetaPost's own
/// coordinates: units of `u`, Y pointing up, like Mapiah's line paths.
String renderLineCurvesFile(Map<String, SbeShape> curves) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('// SPDX-License-Identifier: GPL-3.0-or-later')
    ..writeln('// Copyright (C) 2023- Mapiah Ltda')
    ..writeln()
    ..writeln(
      '// GENERATED by scripts/generate_therion_sbe_line_curves.dart from',
    )
    ..writeln("// Therion's uSBE.mp. Don't edit by hand: run the script again.")
    ..writeln()
    ..writeln("import 'dart:ui';")
    ..writeln()
    ..writeln(
      "/// The fixed curves of Therion's SBE rimstone lines: one element each, as",
    )
    ..writeln(
      '/// MetaPost draws it on a straight line along +x centered at the origin,',
    )
    ..writeln(
      "/// in units of `u` with Y pointing up, like Mapiah's line paths.",
    )
    ..writeln('abstract final class MPTherionSBELineCurves {');

  for (final MapEntry<String, SbeShape> entry in curves.entries) {
    final SbeShape shape = entry.value;
    final String kind = (shape.kind == SbeShapeKind.fill) ? 'fill' : 'stroke';

    buffer
      ..writeln()
      ..writeln('  /// The $kind of one element.')
      ..writeln('  static final Path ${entry.key} = Path()');

    for (final SbePathCommand command in shape.commands) {
      final List<String> coordinates = <String>[];

      for (int index = 0; index < command.coordinates.length; index += 2) {
        coordinates
          ..add(formatNumber(command.coordinates[index]))
          // parseMetaPostSvg gives Flutter's Y-down; lines use MetaPost's
          // Y-up.
          ..add(formatNumber(-command.coordinates[index + 1]));
      }

      final String arguments = coordinates.join(', ');

      buffer.writeln(switch (command.command) {
        'M' => '    ..moveTo($arguments)',
        'L' => '    ..lineTo($arguments)',
        'C' => '    ..cubicTo($arguments)',
        _ => '    ..close()',
      });
    }

    buffer.writeln('    ;');
  }

  buffer.writeln('}');

  return buffer.toString();
}
