// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../th_command_option.dart';

enum THCommandOptionType implements Comparable<THCommandOptionType> {
  adjust,
  align,
  altitude,
  altitudeValue,
  anchors,
  attr,
  author,
  border,
  clip,
  close,
  context,
  copyright,
  cs,
  dateValue,
  dimensionsValue,
  dist,
  explored,
  flip,
  from,
  head,
  id,
  lineDirection,
  lineGradient,
  lineHeight,
  linePointDirection,
  linePointGradient,
  lSize,
  mark,
  orientation,
  outline,
  passageHeightValue,
  place,
  plScale,
  pointHeightValue,
  projection,
  rebelays,
  reverse,
  scrap,
  scrapScale,
  sketch,
  smooth,
  station,
  stationNames,
  stations,
  subtype,
  text,
  title,
  unrecognizedCommandOption,
  visibility,
  walls;

  @override
  int compareTo(THCommandOptionType other) => index.compareTo(other.index);

  /// The option's name in a `.th2` file, without its `-`: the one place for
  /// option spellings. Empty for [unrecognizedCommandOption], which has none.
  String get thName {
    switch (this) {
      case THCommandOptionType.altitudeValue:
      case THCommandOptionType.dateValue:
      case THCommandOptionType.dimensionsValue:
      case THCommandOptionType.passageHeightValue:
      case THCommandOptionType.pointHeightValue:
        return 'value';
      case THCommandOptionType.lineDirection:
      case THCommandOptionType.linePointDirection:
        return 'direction';
      case THCommandOptionType.lineGradient:
      case THCommandOptionType.linePointGradient:
        return 'gradient';
      case THCommandOptionType.lineHeight:
        return 'height';
      case THCommandOptionType.lSize:
        return 'l-size';
      case THCommandOptionType.plScale:
      case THCommandOptionType.scrapScale:
        return 'scale';
      case THCommandOptionType.station:
        return 'name';
      case THCommandOptionType.stationNames:
        return 'station-names';
      case THCommandOptionType.unrecognizedCommandOption:
        return '';
      case THCommandOptionType.adjust:
      case THCommandOptionType.align:
      case THCommandOptionType.altitude:
      case THCommandOptionType.anchors:
      case THCommandOptionType.attr:
      case THCommandOptionType.author:
      case THCommandOptionType.border:
      case THCommandOptionType.clip:
      case THCommandOptionType.close:
      case THCommandOptionType.context:
      case THCommandOptionType.copyright:
      case THCommandOptionType.cs:
      case THCommandOptionType.dist:
      case THCommandOptionType.explored:
      case THCommandOptionType.flip:
      case THCommandOptionType.from:
      case THCommandOptionType.head:
      case THCommandOptionType.id:
      case THCommandOptionType.mark:
      case THCommandOptionType.orientation:
      case THCommandOptionType.outline:
      case THCommandOptionType.place:
      case THCommandOptionType.projection:
      case THCommandOptionType.rebelays:
      case THCommandOptionType.reverse:
      case THCommandOptionType.scrap:
      case THCommandOptionType.sketch:
      case THCommandOptionType.smooth:
      case THCommandOptionType.stations:
      case THCommandOptionType.subtype:
      case THCommandOptionType.text:
      case THCommandOptionType.title:
      case THCommandOptionType.visibility:
      case THCommandOptionType.walls:
        return name;
    }
  }
}
