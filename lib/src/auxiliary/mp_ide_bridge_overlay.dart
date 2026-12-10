// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_ide_bridge_line_aux.dart';
import 'package:mapiah/src/auxiliary/th2_text_element_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:material_ui/material_ui.dart';

/// How an IDE overlay item is drawn, in drawing order priority: when one
/// element has several, the first ones are drawn outermost.
enum MPIDEBridgeOverlayStyle {
  error,
  warning,
  removed,
  modified,
  added,
  equated,
  info;

  /// The style named [name] in a message, or `null` for an unknown one.
  static MPIDEBridgeOverlayStyle? tryParse(Object? name) {
    for (final MPIDEBridgeOverlayStyle style in values) {
      if (style.name == name) {
        return style;
      }
    }

    return null;
  }

  Color get color {
    return switch (this) {
      MPIDEBridgeOverlayStyle.added => mpIDEBridgeOverlayAddedColor,
      MPIDEBridgeOverlayStyle.modified => mpIDEBridgeOverlayModifiedColor,
      MPIDEBridgeOverlayStyle.removed => mpIDEBridgeOverlayRemovedColor,
      MPIDEBridgeOverlayStyle.error => mpIDEBridgeOverlayErrorColor,
      MPIDEBridgeOverlayStyle.warning => mpIDEBridgeOverlayWarningColor,
      MPIDEBridgeOverlayStyle.info => mpIDEBridgeOverlayInfoColor,
      MPIDEBridgeOverlayStyle.equated => mpIDEBridgeOverlayEquatedColor,
    };
  }
}

/// One item of an IDE overlay layer: lines of the file on disk (1-based,
/// inclusive), how to draw the elements that own them and an optional
/// tooltip.
@immutable
class MPIDEBridgeOverlayItem {
  final int firstLine;
  final int lastLine;
  final MPIDEBridgeOverlayStyle style;
  final String? tooltip;

  const MPIDEBridgeOverlayItem({
    required this.firstLine,
    required this.lastLine,
    required this.style,
    this.tooltip,
  });

  /// The item [json] describes, or `null` when it lacks valid lines or a
  /// known style. `lastLine` defaults to `firstLine`.
  static MPIDEBridgeOverlayItem? tryParse(Object? json) {
    if (json is! Map<String, Object?>) {
      return null;
    }

    final Object? firstLine = json['firstLine'];
    final Object? rawLastLine = json['lastLine'] ?? firstLine;
    final MPIDEBridgeOverlayStyle? style = MPIDEBridgeOverlayStyle.tryParse(
      json['style'],
    );
    final Object? tooltip = json['tooltip'];

    if ((firstLine is! int) ||
        (rawLastLine is! int) ||
        (firstLine < 1) ||
        (rawLastLine < firstLine) ||
        (style == null)) {
      return null;
    }

    return MPIDEBridgeOverlayItem(
      firstLine: firstLine,
      lastLine: rawLastLine,
      style: style,
      tooltip: ((tooltip is String) && tooltip.isNotEmpty) ? tooltip : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      (other is MPIDEBridgeOverlayItem) &&
      (other.firstLine == firstLine) &&
      (other.lastLine == lastLine) &&
      (other.style == style) &&
      (other.tooltip == tooltip);

  @override
  int get hashCode => Object.hash(firstLine, lastLine, style, tooltip);
}

/// What the overlays of one file show on one element.
class MPIDEBridgeElementOverlay {
  /// The distinct styles, in [MPIDEBridgeOverlayStyle] order.
  final List<MPIDEBridgeOverlayStyle> styles;

  /// The tooltips, one per item that has one, in layer order.
  final List<String> tooltips;

  const MPIDEBridgeElementOverlay({
    required this.styles,
    required this.tooltips,
  });
}

/// Maps the overlay layers of one file to the elements that own their lines.
class MPIDEBridgeOverlayAux {
  /// The overlay of each point, line and area that owns a line of an item
  /// of [layers], by MPID. An item none of whose lines has an owner still in
  /// [th2File] is dropped. Layers are read in key order.
  static Map<int, MPIDEBridgeElementOverlay> elementOverlays({
    required Map<String, List<MPIDEBridgeOverlayItem>> layers,
    required TH2TextLineMap lineMap,
    required TH2File th2File,
  }) {
    final Map<int, Set<MPIDEBridgeOverlayStyle>> stylesByMPID =
        <int, Set<MPIDEBridgeOverlayStyle>>{};
    final Map<int, List<String>> tooltipsByMPID = <int, List<String>>{};
    final List<String> layerNames = layers.keys.toList()..sort();

    for (final String layerName in layerNames) {
      for (final MPIDEBridgeOverlayItem item in layers[layerName]!) {
        final List<TH2TextLocation> locations = MPIDEBridgeLineAux.locateLines(
          firstLine: item.firstLine,
          lastLine: item.lastLine,
          lineMap: lineMap,
          th2File: th2File,
        );

        /// The lines of a line's points all lead to the line: one tooltip
        /// per item and element.
        final Set<int> mpIDs = <int>{
          for (final TH2TextLocation location in locations)
            ?MPIDEBridgeLineAux.drawableMPIDOf(location),
        };

        for (final int mpID in mpIDs) {
          stylesByMPID
              .putIfAbsent(mpID, () => <MPIDEBridgeOverlayStyle>{})
              .add(item.style);

          final String? tooltip = item.tooltip;

          if (tooltip != null) {
            tooltipsByMPID.putIfAbsent(mpID, () => <String>[]).add(tooltip);
          }
        }
      }
    }

    return <int, MPIDEBridgeElementOverlay>{
      for (final MapEntry<int, Set<MPIDEBridgeOverlayStyle>> entry
          in stylesByMPID.entries)
        entry.key: MPIDEBridgeElementOverlay(
          styles: entry.value.toList()
            ..sort(
              (MPIDEBridgeOverlayStyle a, MPIDEBridgeOverlayStyle b) =>
                  a.index.compareTo(b.index),
            ),
          tooltips: tooltipsByMPID[entry.key] ?? const <String>[],
        ),
    };
  }
}
