// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/th2_text_element_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';

/// What a reveal selects on the canvas, in one scrap.
class MPIDEBridgeRevealPlan {
  /// The scrap made active.
  final int scrapMPID;

  /// The points, lines and areas to select, in that scrap. Empty when the
  /// lines only name the scrap itself.
  final List<int> elementMPIDs;

  /// The only location found, when there was just one: applied as text
  /// mode's cursor is, so a line point line selects the line point.
  final TH2TextLocation? singleLocation;

  const MPIDEBridgeRevealPlan({
    required this.scrapMPID,
    required this.elementMPIDs,
    required this.singleLocation,
  });
}

/// Relates the 1-based, inclusive line ranges of the IDE bridge to the
/// elements of a `.th2` file, through the map of the file's text on disk.
/// Reads the model and changes nothing. See
/// `docs/plans/2026-12-10-ide-bridge.md`.
class MPIDEBridgeLineAux {
  /// The canvas targets of the lines [firstLine] to [lastLine] (1-based,
  /// inclusive), each once, in line order. Lines whose owner is no longer in
  /// [th2File], such as an element removed since the file was last loaded or
  /// saved, are skipped, as are lines outside the map.
  static List<TH2TextLocation> locateLines({
    required int firstLine,
    required int lastLine,
    required TH2TextLineMap lineMap,
    required TH2File th2File,
  }) {
    final List<TH2TextLocation> locations = <TH2TextLocation>[];
    final Set<TH2TextLocation> seen = <TH2TextLocation>{};
    final int first = (firstLine < 1) ? 0 : firstLine - 1;
    final int requestedLast = lastLine - 1;
    final int boundedLast = first + mpIDEBridgeMaxLinesPerRange - 1;
    final int mapLast = lineMap.lineCount - 1;
    final int last = _min3(requestedLast, boundedLast, mapLast);

    for (int line = first; line <= last; line++) {
      final int? owner = lineMap.ownerOfLine(line);

      if ((owner == null) ||
          ((owner != th2File.mpID) && !th2File.hasElementByMPID(owner))) {
        continue;
      }

      final TH2TextLocation location = TH2TextElementLocator.locate(
        line: line,
        lineMap: lineMap,
        th2File: th2File,
      );

      if ((location is TH2TextLocationFileLevel) || !seen.add(location)) {
        continue;
      }

      locations.add(location);
    }

    return locations;
  }

  /// The point, line or area [location] names, or `null` for a scrap or a
  /// file level line. A line point names its line.
  static int? drawableMPIDOf(TH2TextLocation location) {
    return switch (location) {
      TH2TextLocationSelectElement(:final int mpID) => mpID,
      TH2TextLocationSelectLinePoint(:final int lineMPID) => lineMPID,
      TH2TextLocationActivateScrap() => null,
      TH2TextLocationFileLevel() => null,
    };
  }

  /// The scrap [location] belongs to, or `null` for a file level line.
  static int? scrapMPIDOf(TH2TextLocation location) {
    return switch (location) {
      TH2TextLocationSelectElement(:final int scrapMPID) => scrapMPID,
      TH2TextLocationSelectLinePoint(:final int scrapMPID) => scrapMPID,
      TH2TextLocationActivateScrap(:final int scrapMPID) => scrapMPID,
      TH2TextLocationFileLevel() => null,
    };
  }

  /// What revealing [locations] selects: the scrap of the first one, and
  /// the points, lines and areas among them in that scrap, since only the
  /// active scrap's elements can be selected. `null` when there is nothing
  /// to reveal.
  static MPIDEBridgeRevealPlan? planReveal(List<TH2TextLocation> locations) {
    if (locations.isEmpty) {
      return null;
    }

    final int? scrapMPID = scrapMPIDOf(locations.first);

    if (scrapMPID == null) {
      return null;
    }

    final List<int> elementMPIDs = <int>[];

    for (final TH2TextLocation location in locations) {
      final int? mpID = drawableMPIDOf(location);

      if ((mpID == null) ||
          (scrapMPIDOf(location) != scrapMPID) ||
          elementMPIDs.contains(mpID)) {
        continue;
      }

      elementMPIDs.add(mpID);
    }

    return MPIDEBridgeRevealPlan(
      scrapMPID: scrapMPID,
      elementMPIDs: elementMPIDs,
      singleLocation: (locations.length == 1) ? locations.first : null,
    );
  }

  /// The `Element` of the protocol for [element]: its kind, type, Therion
  /// `-id`, station `-name`, scrap id and its lines on disk. Keys without a
  /// value are left out, so an element added since the last load or save
  /// has no `firstLine`/`lastLine`.
  static Map<String, Object?> describeElement({
    required THElement element,
    required TH2File th2File,
    required TH2TextLineMap? lineMap,
  }) {
    final Map<String, Object?> description = <String, Object?>{
      'kind': _kindOf(element),
    };
    final String? type = _typeOf(element);
    final String? id = _idOf(element);
    final String? name = _stationNameOf(element);
    final String? scrap = _scrapIDOf(element, th2File);
    final (int, int)? range = lineMap?.rangeOf(element.mpID);

    if (type != null) {
      description['type'] = type;
    }
    if (id != null) {
      description['id'] = id;
    }
    if (name != null) {
      description['name'] = name;
    }
    if (scrap != null) {
      description['scrap'] = scrap;
    }
    if (range != null) {
      description['firstLine'] = range.$1 + 1;
      description['lastLine'] = range.$2 + 1;
    }

    return description;
  }

  static String _kindOf(THElement element) {
    return switch (element) {
      THPoint() => 'point',
      THLine() => 'line',
      THArea() => 'area',
      THScrap() => 'scrap',
      _ => 'other',
    };
  }

  static String? _typeOf(THElement element) {
    return switch (element) {
      THPoint() => element.plaType,
      THLine() => element.plaType,
      THArea() => element.plaType,
      _ => null,
    };
  }

  static String? _idOf(THElement element) {
    if (element is THScrap) {
      return element.thID.isEmpty ? null : element.thID;
    }

    if (element is! THHasOptionsMixin) {
      return null;
    }

    final THCommandOption? option = element.getOption(THCommandOptionType.id);

    return (option is THIDCommandOption) ? option.thID : null;
  }

  static String? _stationNameOf(THElement element) {
    if (element is! THPoint) {
      return null;
    }

    final THCommandOption? option = element.getOption(
      THCommandOptionType.station,
    );

    return (option is THStationNameCommandOption) ? option.name : null;
  }

  /// The id of the scrap [element] is in, or `null` outside any scrap.
  static String? _scrapIDOf(THElement element, TH2File th2File) {
    int mpID = element.parentMPID;

    for (int depth = 0; depth <= mpMaxParseNestingDepth; depth++) {
      if (mpID == th2File.mpID) {
        return null;
      }

      final THElement? parent = th2File.tryElementByMPID(mpID);

      if (parent == null) {
        return null;
      }

      if (parent is THScrap) {
        return parent.thID.isEmpty ? null : parent.thID;
      }

      mpID = parent.parentMPID;
    }

    return null;
  }

  static int _min3(int a, int b, int c) {
    final int ab = (a < b) ? a : b;

    return (ab < c) ? ab : c;
  }
}
