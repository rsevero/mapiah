// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:mapiah/src/auxiliary/mp_ide_bridge_overlay.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:material_ui/material_ui.dart';

/// One element's halos: where to draw them and in which styles.
class MPIDEBridgeHalo {
  /// The element's point position, for a point.
  final Offset? point;

  /// The element's lines, for a line or an area.
  final List<Path> paths;

  /// Where a `removed` marker goes: the point, or the first line point.
  final Offset? anchor;

  final List<MPIDEBridgeOverlayStyle> styles;

  const MPIDEBridgeHalo({
    required this.point,
    required this.paths,
    required this.anchor,
    required this.styles,
  });
}

/// Draws the IDE's overlay layers of one file as coloured halos around the
/// elements that own their lines, under the elements and the selection
/// highlight. Never changes the elements.
class MPIDEBridgeOverlayWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;
  final MPIDEBridgeController bridgeController;

  const MPIDEBridgeOverlayWidget({
    super.key,
    required this.th2FileEditController,
    required this.bridgeController,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        /// A pan only repaints the halos, through the painter's `repaint`:
        /// their shapes, in canvas coordinates, stay the same.
        th2FileEditController.redrawTriggerAllElementsExceptPan;
        th2FileEditController.redrawTriggerNonSelectedElements;
        th2FileEditController.redrawTriggerSelectedElements;

        final Map<int, MPIDEBridgeElementOverlay> overlays = bridgeController
            .elementOverlaysOf(th2FileEditController);

        if (overlays.isEmpty) {
          return const SizedBox.shrink();
        }

        return RepaintBoundary(
          child: CustomPaint(
            painter: MPIDEBridgeOverlayPainter(
              halos: _halosOf(overlays),
              th2FileEditController: th2FileEditController,
            ),
            size: th2FileEditController.screenSize,
          ),
        );
      },
    );
  }

  List<MPIDEBridgeHalo> _halosOf(Map<int, MPIDEBridgeElementOverlay> overlays) {
    final TH2File th2File = th2FileEditController.th2File;
    final List<MPIDEBridgeHalo> halos = <MPIDEBridgeHalo>[];

    for (final MapEntry<int, MPIDEBridgeElementOverlay> entry
        in overlays.entries) {
      final THElement? element = th2File.tryElementByMPID(entry.key);
      final List<MPIDEBridgeOverlayStyle> styles = entry.value.styles;

      switch (element) {
        case THPoint():
          final Offset position = element.position.coordinates;

          halos.add(
            MPIDEBridgeHalo(
              point: position,
              paths: const <Path>[],
              anchor: position,
              styles: styles,
            ),
          );
        case THLine():
          final (Path path, Offset? start) = _linePath(element, th2File);

          halos.add(
            MPIDEBridgeHalo(
              point: null,
              paths: <Path>[path],
              anchor: start,
              styles: styles,
            ),
          );
        case THArea():
          halos.add(_areaHalo(area: element, th2File: th2File, styles: styles));
        default:
          continue;
      }
    }

    return halos;
  }

  MPIDEBridgeHalo _areaHalo({
    required THArea area,
    required TH2File th2File,
    required List<MPIDEBridgeOverlayStyle> styles,
  }) {
    final List<Path> paths = <Path>[];
    Offset? anchor;

    for (final int lineMPID in area.getLineMPIDs(th2File)) {
      final THElement? line = th2File.tryElementByMPID(lineMPID);

      if (line is! THLine) {
        continue;
      }

      final (Path path, Offset? start) = _linePath(line, th2File);

      paths.add(path);
      anchor ??= start;
    }

    return MPIDEBridgeHalo(
      point: null,
      paths: paths,
      anchor: anchor,
      styles: styles,
    );
  }

  /// The path of [line] through its line points, in canvas coordinates, and
  /// its first point.
  static (Path, Offset?) _linePath(THLine line, TH2File th2File) {
    final Path path = Path();
    Offset? start;

    for (final int childMPID in line.childrenMPIDs) {
      final THElement? child = th2File.tryElementByMPID(childMPID);

      if (child is! THLineSegment) {
        continue;
      }

      if (start == null) {
        start = Offset(child.x, child.y);
        path.moveTo(child.x, child.y);

        continue;
      }

      if (child is THBezierCurveLineSegment) {
        path.cubicTo(
          child.controlPoint1X,
          child.controlPoint1Y,
          child.controlPoint2X,
          child.controlPoint2Y,
          child.x,
          child.y,
        );
      } else {
        path.lineTo(child.x, child.y);
      }
    }

    return (path, start);
  }
}

/// Paints the halos with the canvas transform of each frame: it repaints on
/// every canvas move or zoom, through
/// [TH2FileEditController.canvasTransformNotifier], without being rebuilt.
class MPIDEBridgeOverlayPainter extends CustomPainter {
  final List<MPIDEBridgeHalo> halos;
  final TH2FileEditController th2FileEditController;

  MPIDEBridgeOverlayPainter({
    required this.halos,
    required this.th2FileEditController,
  }) : super(repaint: th2FileEditController.canvasTransformNotifier);

  @override
  void paint(Canvas canvas, Size size) {
    th2FileEditController.transformCanvas(canvas);

    for (final MPIDEBridgeHalo halo in halos) {
      _paintHalo(canvas, halo);
    }
  }

  /// Draws one halo per style, the first one widest, so that every style
  /// shows as a ring around the next.
  void _paintHalo(Canvas canvas, MPIDEBridgeHalo halo) {
    final int styleCount = halo.styles.length;

    for (int index = 0; index < styleCount; index++) {
      final MPIDEBridgeOverlayStyle style = halo.styles[index];
      final double screenWidth =
          mpIDEBridgeOverlayHaloWidth -
          (index * mpIDEBridgeOverlayHaloWidthStep);
      final double width = th2FileEditController.scaleScreenToCanvas(
        (screenWidth < mpIDEBridgeOverlayHaloMinimumWidth)
            ? mpIDEBridgeOverlayHaloMinimumWidth
            : screenWidth,
      );
      final Color color = style.color.withValues(
        alpha: mpIDEBridgeOverlayHaloOpacity,
      );

      if (style == MPIDEBridgeOverlayStyle.removed) {
        _paintRemovedMarker(canvas, halo.anchor, style.color);

        continue;
      }

      _paintHaloShape(canvas: canvas, halo: halo, width: width, color: color);
    }
  }

  void _paintHaloShape({
    required Canvas canvas,
    required MPIDEBridgeHalo halo,
    required double width,
    required Color color,
  }) {
    final Offset? point = halo.point;

    if (point != null) {
      final double radius =
          th2FileEditController.scaleScreenToCanvas(
            mpIDEBridgeOverlayPointHaloRadius,
          ) +
          (width / 2.0);

      canvas.drawCircle(point, radius, Paint()..color = color);

      return;
    }

    final Paint paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final Path path in halo.paths) {
      canvas.drawPath(path, paint);
    }
  }

  void _paintRemovedMarker(Canvas canvas, Offset? anchor, Color color) {
    if (anchor == null) {
      return;
    }

    canvas.drawCircle(
      anchor,
      th2FileEditController.scaleScreenToCanvas(
        mpIDEBridgeOverlayRemovedMarkerRadius,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant MPIDEBridgeOverlayPainter oldDelegate) {
    return !identical(halos, oldDelegate.halos);
  }
}

/// Shows the tooltips of the IDE's overlay items on the elements under the
/// mouse, one line each, as the station name tooltip does. Only elements of
/// the active scrap answer, as only they can be hovered and clicked.
class MPIDEBridgeOverlayTooltipWidget extends StatelessWidget {
  final TH2FileEditController th2FileEditController;
  final MPIDEBridgeController bridgeController;

  const MPIDEBridgeOverlayTooltipWidget({
    super.key,
    required this.th2FileEditController,
    required this.bridgeController,
  });

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (_) {
        final Offset screenPosition = th2FileEditController.mousePosition;

        th2FileEditController.redrawTriggerAllElements;

        final Map<int, MPIDEBridgeElementOverlay> overlays = bridgeController
            .elementOverlaysOf(th2FileEditController);

        if (overlays.isEmpty ||
            !th2FileEditController.screenBoundingBox.contains(screenPosition)) {
          return const SizedBox.shrink();
        }

        final List<String> tooltips = tooltipsAt(
          controller: th2FileEditController,
          screenPosition: screenPosition,
          overlays: overlays,
        );

        if (tooltips.isEmpty) {
          return const SizedBox.shrink();
        }

        return _buildTooltip(
          context: context,
          screenPosition: screenPosition,
          tooltips: tooltips,
        );
      },
    );
  }

  /// The tooltips of the [overlays] of the elements under [screenPosition].
  static List<String> tooltipsAt({
    required TH2FileEditController controller,
    required Offset screenPosition,
    required Map<int, MPIDEBridgeElementOverlay> overlays,
  }) {
    final Offset canvasPosition = controller.offsetScreenToCanvas(
      screenPosition,
    );
    final Map<int, MPSelectable> selectables = controller.selectionController
        .getMPSelectableElements();
    final TH2File th2File = controller.th2File;
    final List<String> tooltips = <String>[];

    for (final MapEntry<int, MPIDEBridgeElementOverlay> entry
        in overlays.entries) {
      if (entry.value.tooltips.isEmpty) {
        continue;
      }

      final THElement? element = th2File.tryElementByMPID(entry.key);
      final List<int> hitMPIDs = (element is THArea)
          ? element.getLineMPIDs(th2File)
          : <int>[entry.key];
      final bool isHovered = hitMPIDs.any(
        (int mpID) => selectables[mpID]?.contains(canvasPosition) ?? false,
      );

      if (isHovered) {
        tooltips.addAll(entry.value.tooltips);
      }
    }

    return tooltips;
  }

  Widget _buildTooltip({
    required BuildContext context,
    required Offset screenPosition,
    required List<String> tooltips,
  }) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextStyle textStyle = TextStyle(
      color: colorScheme.onInverseSurface,
      fontSize: mpStationHoverTooltipFontSize,
      height: mpStationHoverTooltipTextHeight,
    );
    final Size screenSize = th2FileEditController.screenSize;

    /// Left of the cursor, as the station name tooltip goes to its right,
    /// unless there is no room there.
    final bool isLeftOfCursor =
        screenPosition.dx >
        (mpStationHoverTooltipMaxWidth +
            mpStationHoverTooltipCursorDistance +
            mpStationHoverTooltipScreenMargin);

    /// Below the cursor in the top half of the canvas, above it in the
    /// bottom half, so that the canvas' bottom edge does not cut it off.
    final bool isBelowCursor = screenPosition.dy < (screenSize.height / 2);

    return Positioned(
      left: isLeftOfCursor
          ? null
          : (screenPosition.dx + mpStationHoverTooltipCursorDistance),
      right: isLeftOfCursor
          ? (screenSize.width -
                screenPosition.dx +
                mpStationHoverTooltipCursorDistance)
          : null,
      top: isBelowCursor
          ? (screenPosition.dy + mpStationHoverTooltipCursorDistance)
          : null,
      bottom: isBelowCursor
          ? null
          : (screenSize.height -
                screenPosition.dy +
                mpStationHoverTooltipCursorDistance),
      child: IgnorePointer(
        child: ConstrainedBox(
          key: const ValueKey<String>('MPIDEBridgeOverlayTooltip'),
          constraints: const BoxConstraints(
            maxWidth: mpStationHoverTooltipMaxWidth,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.inverseSurface.withValues(
                alpha: mpStationHoverTooltipOpacity,
              ),
              borderRadius: BorderRadius.circular(
                mpStationHoverTooltipBorderRadius,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(mpStationHoverTooltipPadding),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final String tooltip in tooltips)
                    Text(tooltip, style: textStyle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
