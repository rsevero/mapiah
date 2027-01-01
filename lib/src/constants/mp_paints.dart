// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// The app's paints, shared by every open file, whose zoom levels differ.
/// Never change one, not even its stroke width: change a copy, made with
/// [Paint.from].
class THPaint {
  static final thColors = [
    Color(0xffe6194B), // 0
    Color(0xff3cb44b), // 1
    Color(0xffffe119), // 2
    Color(0xff4363d8), // 3
    Color(0xfff58231), // 4
    Color(0xff42d4f4), // 5
    Color(0xfff032e6), // 6
    Color(0xfffabed4), // 7
    Color(0xff469990), // 8
    Color(0xffdcbeff), // 9
    Color(0xff9A6324), // 10
    Color.fromARGB(255, 212, 164, 18), // 11
    Color(0xff800000), // 12
    Color(0xffaaffc3), // 13
    Color(0xff000075), // 14
    Color(0xffa9a9a9), // 15
    /// The following colors might be problematic for the most common kind of
    /// color blindness.
    Color(0xff911eb4), // 16
    Color(0xffbfef45), // 17
    Color(0xff808000), // 18
    Color(0xffffd8b1), // 19
  ];
  static final thPaint0 = Paint()
    ..color = thColors[0]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint1 = Paint()
    ..color = thColors[1]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint2 = Paint()
    ..color = thColors[2]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint3 = Paint()
    ..color = thColors[3]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint4 = Paint()
    ..color = thColors[4]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint5 = Paint()
    ..color = thColors[5]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint6 = Paint()
    ..color = thColors[6]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint7 = Paint()
    ..color = thColors[7]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint8 = Paint()
    ..color = thColors[8]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint9 = Paint()
    ..color = thColors[9]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint10 = Paint()
    ..color = thColors[10]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint11 = Paint()
    ..color = thColors[11]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint12 = Paint()
    ..color = thColors[12]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint13 = Paint()
    ..color = thColors[13]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint14 = Paint()
    ..color = thColors[14]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint15 = Paint()
    ..color = thColors[15]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint16 = Paint()
    ..color = thColors[16]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint17 = Paint()
    ..color = thColors[17]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint18 = Paint()
    ..color = thColors[18]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint19 = Paint()
    ..color = thColors[19]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaint20 = Paint()
    ..color = thColors[20]
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final thPaint1000 = Paint.from(thPaint0)..style = PaintingStyle.fill;
  static final thPaint1001 = Paint.from(thPaint1)..style = PaintingStyle.fill;
  static final thPaint1002 = Paint.from(thPaint2)..style = PaintingStyle.fill;
  static final thPaint1003 = Paint.from(thPaint3)..style = PaintingStyle.fill;
  static final thPaint1004 = Paint.from(thPaint4)..style = PaintingStyle.fill;
  static final thPaint1005 = Paint.from(thPaint5)..style = PaintingStyle.fill;
  static final thPaint1006 = Paint.from(thPaint6)..style = PaintingStyle.fill;
  static final thPaint1007 = Paint.from(thPaint7)..style = PaintingStyle.fill;
  static final thPaint1008 = Paint.from(thPaint8)..style = PaintingStyle.fill;
  static final thPaint1009 = Paint.from(thPaint9)..style = PaintingStyle.fill;
  static final thPaint1010 = Paint.from(thPaint10)..style = PaintingStyle.fill;
  static final thPaint1011 = Paint.from(thPaint11)..style = PaintingStyle.fill;
  static final thPaint1012 = Paint.from(thPaint12)..style = PaintingStyle.fill;
  static final thPaint1013 = Paint.from(thPaint13)..style = PaintingStyle.fill;
  static final thPaint1014 = Paint.from(thPaint14)..style = PaintingStyle.fill;
  static final thPaint1015 = Paint.from(thPaint15)..style = PaintingStyle.fill;
  static final thPaint1016 = Paint.from(thPaint16)..style = PaintingStyle.fill;
  static final thPaint1017 = Paint.from(thPaint17)..style = PaintingStyle.fill;
  static final thPaint1018 = Paint.from(thPaint18)..style = PaintingStyle.fill;
  static final thPaint1019 = Paint.from(thPaint19)..style = PaintingStyle.fill;
  static final thPaint1020 = Paint.from(thPaint20)..style = PaintingStyle.fill;

  static final thPaint3000 = Paint.from(thPaint1000)
    ..color = thPaint1000.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3001 = Paint.from(thPaint1001)
    ..color = thPaint1001.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3002 = Paint.from(thPaint1002)
    ..color = thPaint1002.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3003 = Paint.from(thPaint1003)
    ..color = thPaint1003.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3004 = Paint.from(thPaint1004)
    ..color = thPaint1004.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3005 = Paint.from(thPaint1005)
    ..color = thPaint1005.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3006 = Paint.from(thPaint1006)
    ..color = thPaint1006.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3007 = Paint.from(thPaint1007)
    ..color = thPaint1007.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3008 = Paint.from(thPaint1008)
    ..color = thPaint1008.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3009 = Paint.from(thPaint1009)
    ..color = thPaint1009.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3010 = Paint.from(thPaint1010)
    ..color = thPaint1010.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3011 = Paint.from(thPaint1011)
    ..color = thPaint1011.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3012 = Paint.from(thPaint1012)
    ..color = thPaint1012.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3013 = Paint.from(thPaint1013)
    ..color = thPaint1013.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3014 = Paint.from(thPaint1014)
    ..color = thPaint1014.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3015 = Paint.from(thPaint1015)
    ..color = thPaint1015.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3016 = Paint.from(thPaint1016)
    ..color = thPaint1016.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3017 = Paint.from(thPaint1017)
    ..color = thPaint1017.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3018 = Paint.from(thPaint1018)
    ..color = thPaint1018.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3019 = Paint.from(thPaint1019)
    ..color = thPaint1019.color.withAlpha(mpAreaFillTransparency);
  static final thPaint3020 = Paint.from(thPaint1020)
    ..color = thPaint1020.color.withAlpha(mpAreaFillTransparency);

  static final thPaintWhiteBackground = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;
  static final thPaintBlackBackground = Paint()
    ..color = Colors.black
    ..style = PaintingStyle.fill;
  static final thPaintBlackBorder = Paint()
    ..color = Colors.black
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  /// The special borders drawn around elements to call attention to them.
  /// They have colors of their own, out of the numbered palette, that stand
  /// out from the black of Therion's symbols, the white background and the
  /// placeholders' colors. Those of `visibility off` and of an ID go around
  /// any element; that of a missing `l-size`, only around slope lines.
  static const Color thColorSpecialBorderVisibilityOff = Color(0xFFFF73AB);
  static const Color thColorSpecialBorderIDSet = Color(0xFF409FFF);
  static const Color thColorSpecialBorderSlopeWithoutLSize = Color(0xFFFFB300);

  /// The arrow with the `l-size` and `orientation` of a slope line point, and
  /// the one under the pointer or being dragged, with xTherion's colors.
  static final Paint thPaintLSizeOrientationArrow = Paint()
    ..color = const Color(0xFFFF0000)
    ..style = PaintingStyle.fill;
  static final Paint thPaintLSizeOrientationArrowHighlighted = Paint()
    ..color = const Color(0xFFFFDA00)
    ..style = PaintingStyle.fill;
  static final thPaintSpecialBorderVisibilityOff = Paint()
    ..color = thColorSpecialBorderVisibilityOff
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaintSpecialBorderIDSet = Paint()
    ..color = thColorSpecialBorderIDSet
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaintSpecialBorderSlopeWithoutLSize = Paint()
    ..color = thColorSpecialBorderSlopeWithoutLSize
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  /// Therion's own default color for every symbol: its macros `thdraw` and
  /// `thfill` in black unless they name another color (only a user's
  /// layout `symbol-color` commands change it). The Therion visualization
  /// methods draw with this, never with the numbered `thPaintN` palette,
  /// which is for Mapiah's placeholders only.
  /// Therion strokes point symbols with `pencircle` pens, which MetaPost
  /// draws with round caps and joins.
  static final thPaintTherionBorder = Paint()
    ..color = Colors.black
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;
  static final thPaintTherionFill = Paint.from(thPaintTherionBorder)
    ..style = PaintingStyle.fill;

  /// `uAUT.mp`'s `col_water_bg`, `(226/255, 244/255, 253/255)`: the light
  /// blue under the AUT water and sump hatching.
  static const Color thColorTherionAUTWaterBackground = Color.fromARGB(
    255,
    226,
    244,
    253,
  );

  /// `uSBE.mp`'s orange, `(1, 0.6, 0)`: stalagmites, pillars, curtains and
  /// the outline of every SBE speleothem area.
  static const Color thColorTherionSBEOrange = Color.fromARGB(255, 255, 153, 0);

  /// `uSBE.mp`'s light orange, `(1, 0.9, 0.67)`: the stalactite fill.
  static const Color thColorTherionSBELightOrange = Color.fromARGB(
    255,
    255,
    230,
    171,
  );

  /// MetaPost's literal `red` (`(1,0,0)`), used by Therion itself as an
  /// "unimplemented"/error indicator in a handful of macros (e.g. `l_u`,
  /// `l_ropeladder_SKBB`, `l_viaferrata_SKBB`) — distinct from every
  /// numbered `thPaintN`, none of which is pure red.
  static final thPaintSelectedAreaFill = Paint.from(thPaint1001)
    ..color = thPaint1001.color.withAlpha(mpSelectedAreaFillTransparency);

  static final thPaintMetaPostRed = Paint()
    ..color = Color(0xFFFF0000)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final thPaintXVIGridLine = Paint()
    ..color = Color(0xff00d0d0)
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  /// The passage outlines of XVI shots have xtherion's colors: gray80 for the
  /// fill and gray60 for the border. xtherion paints only 1 of each 8 pixels
  /// of the fill, which is almost invisible on white, so Mapiah's is stronger:
  /// half opaque.
  static final thPaintXVIOutlineFill = Paint()
    ..color = Color(0x80cccccc)
    ..style = PaintingStyle.fill;
  static final thPaintXVIOutlineLine = Paint()
    ..color = Color(0xff999999)
    ..strokeWidth = 1
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
  static final thPaintXVIShotLine = Paint()
    ..color = Colors.grey
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;
}
