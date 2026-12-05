#!/usr/bin/env dart

// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:io';

import 'generate_therion_sbe_point_symbols.dart'
    show
        SbePathCommand,
        SbeShape,
        formatNumber,
        metaPostPrologue,
        parseMetaPostSvg,
        renderShape,
        sbePathFromArgs;

/// Generates `lib/src/painters/therion_sbe/mp_therion_sbe_area_shapes.dart`,
/// the fixed shapes of Therion's SBE areas, from Therion's own `uSBE.mp`:
///
/// - `pattern_mudcrack_SBE`'s picture, `SBE_a_mudcrack_raw`, and its tile
///   size, which Therion's `beginpattern` takes from the picture's bounding
///   box;
/// - `a_pillarwithcurtains_SBE`'s curtain, `SBE_Curtain`, a Hobby curve
///   Flutter has no equivalent for.
///
/// MetaPost (`mpost`) draws each one, writes it as SVG, and this script
/// converts it to Dart data. Both keep MetaPost's Y-up coordinates: Mapiah's
/// canvas is Y-up too, so the mudcrack tile shows the right way up.
///
/// Run it from the repository root, whenever `uSBE.mp` changes:
///
/// ```sh
/// dart --packages=scripts/no_packages.json \
///   scripts/generate_therion_sbe_area_shapes.dart [--sbe <uSBE.mp>]
/// ```
///
/// `--sbe` defaults to `~/devel/therion-rsevero/src/therion-mpost/uSBE.mp`.
/// `mpost` must be in `PATH`.

const String outputPath =
    'lib/src/painters/therion_sbe/mp_therion_sbe_area_shapes.dart';

/// The `u` of [metaPostPrologue], which the SVG coordinates are divided by.
const double metaPostU = 1000;

Future<int> main(List<String> args) async {
  try {
    final String sbePath = File(sbePathFromArgs(args)).absolute.path;
    final String sbeSource = await File(sbePath).readAsString();
    final Directory workDir = await Directory.systemTemp.createTemp(
      'mapiah_sbe_areas_',
    );

    try {
      await File('${workDir.path}/sbe.mp').writeAsString(
        buildAreaMetaPostSource(
          sbePath: sbePath,
          curtainLines: extractCurtainLines(sbeSource),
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

      final String mudcrackSvg = await File('${workDir.path}/sbe-1.svg')
          .readAsString();
      final List<SbeShape> curtain = parseMetaPostSvg(
        await File('${workDir.path}/sbe-2.svg').readAsString(),
      );

      if (curtain.length != 1) {
        throw StateError(
          'SBE_Curtain drew ${curtain.length} shapes, expected 1.',
        );
      }

      await File(outputPath).writeAsString(
        renderAreaShapesFile(
          mudcrack: parseMetaPostSvg(mudcrackSvg),
          mudcrackBox: parseBoundingBox(mudcrackSvg),
          curtain: curtain.single,
        ),
      );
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

/// The two `SBE_Curtain := ...;` assignments of `a_pillarwithcurtains_SBE`,
/// copied from [sbeSource] so the curtain always follows `uSBE.mp`.
List<String> extractCurtainLines(String sbeSource) {
  final List<String> lines = RegExp(
    r'^\s*(SBE_Curtain := .*;)\s*$',
    multiLine: true,
  ).allMatches(sbeSource).map((RegExpMatch match) => match.group(1)!).toList();

  if (lines.length != 2) {
    throw StateError(
      'Expected 2 SBE_Curtain assignments in uSBE.mp, found ${lines.length}.',
    );
  }

  return lines;
}

/// Figure 1 draws the mudcrack picture; figure 2, the curtain with a
/// zero-width pen, since only its geometry is wanted.
String buildAreaMetaPostSource({
  required String sbePath,
  required List<String> curtainLines,
}) {
  return (StringBuffer(metaPostPrologue)
        ..writeln('input $sbePath;')
        ..writeln('beginfig(1); draw SBE_a_mudcrack_raw; endfig;')
        ..writeln(
          'beginfig(2); path SBE_Curtain; ${curtainLines.join(' ')} '
          'pickup pencircle scaled 0; draw SBE_Curtain; endfig;',
        )
        ..writeln('end.'))
      .toString();
}

/// The picture's bounding box, `llx lly urx ury`, in units of `u`.
List<double> parseBoundingBox(String svg) {
  final RegExpMatch? match = RegExp(
    r'Original BoundingBox: (\S+) (\S+) (\S+) (\S+)',
  ).firstMatch(svg);

  if (match == null) {
    throw const FormatException('SVG without an Original BoundingBox.');
  }

  return <double>[
    for (int group = 1; group <= 4; group++)
      double.parse(match.group(group)!) / metaPostU,
  ];
}

/// [shape] with its Y coordinates negated: from Flutter's Y-down, which
/// [parseMetaPostSvg] gives, back to MetaPost's Y-up.
SbeShape toYUp(SbeShape shape) {
  return SbeShape(
    kind: shape.kind,
    color: shape.color,
    width: shape.width,
    cap: shape.cap,
    join: shape.join,
    miterLimit: shape.miterLimit,
    commands: <SbePathCommand>[
      for (final SbePathCommand command in shape.commands)
        SbePathCommand(command.command, <double>[
          for (int index = 0; index < command.coordinates.length; index++)
            index.isOdd
                ? -command.coordinates[index]
                : command.coordinates[index],
        ]),
    ],
  );
}

String renderAreaShapesFile({
  required List<SbeShape> mudcrack,
  required List<double> mudcrackBox,
  required SbeShape curtain,
}) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('// SPDX-License-Identifier: GPL-3.0-or-later')
    ..writeln('// Copyright (C) 2023- Mapiah Ltda')
    ..writeln()
    ..writeln(
      '// GENERATED by scripts/generate_therion_sbe_area_shapes.dart from',
    )
    ..writeln("// Therion's uSBE.mp. Don't edit by hand: run the script again.")
    ..writeln()
    ..writeln("import 'dart:ui';")
    ..writeln()
    ..writeln(
      "import 'package:mapiah/src/painters/therion_sbe/mp_sbe_picture.dart';",
    )
    ..writeln()
    ..writeln(
      "/// The fixed shapes of Therion's SBE areas, in units of `u` with Y",
    )
    ..writeln(
      "/// pointing up, as MetaPost draws them and like Mapiah's canvas.",
    )
    ..writeln('abstract final class MPTherionSBEAreaShapes {')
    ..writeln(
      '  /// `pattern_mudcrack_SBE`\'s picture, `SBE_a_mudcrack_raw`, centered at',
    )
    ..writeln('  /// the origin.')
    ..writeln(
      '  static final MPSBEPicture mudcrack = MPSBEPicture(<MPSBEShape>[',
    );

  for (final SbeShape shape in mudcrack) {
    buffer.write(renderShape(toYUp(shape)));
  }

  buffer
    ..writeln('  ]);')
    ..writeln()
    ..writeln(
      "  /// The mudcrack pattern's tile: the picture's bounding box, as",
    )
    ..writeln("  /// Therion's `beginpattern` takes it.")
    ..writeln(
      '  static const Rect mudcrackTile = Rect.fromLTRB('
      '${mudcrackBox.map(formatNumber).join(', ')});',
    )
    ..writeln()
    ..writeln(
      "  /// `a_pillarwithcurtains_SBE`'s `SBE_Curtain`: a wavy hanging curtain",
    )
    ..writeln('  /// from `(0, -0.2)` up to the origin.')
    ..writeln('  static final Path curtain = Path()');

  for (final SbePathCommand command in toYUp(curtain).commands) {
    final String coordinates = command.coordinates.map(formatNumber).join(', ');

    buffer.writeln(switch (command.command) {
      'M' => '    ..moveTo($coordinates)',
      'L' => '    ..lineTo($coordinates)',
      'C' => '    ..cubicTo($coordinates)',
      _ => '    ..close()',
    });
  }

  buffer
    ..writeln('    ;')
    ..writeln('}');

  return buffer.toString();
}
