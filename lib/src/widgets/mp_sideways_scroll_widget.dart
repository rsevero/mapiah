// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls [child] sideways only where it can't get as narrow as the room it
/// has: it first fills this room, with its texts on more lines. A bar, which
/// always shows, is in the bottom [padding].
///
/// A [LayoutBuilder] would know this room too, but a window that fits its
/// content asks for the width of the content, which a [LayoutBuilder] can't
/// tell.
class MPSidewaysScrollWidget extends StatefulWidget {
  final ScrollController controller;
  final EdgeInsets padding;
  final Color barColor;
  final Widget child;

  const MPSidewaysScrollWidget({
    super.key,
    required this.controller,
    required this.padding,
    required this.barColor,
    required this.child,
  });

  @override
  State<MPSidewaysScrollWidget> createState() => _MPSidewaysScrollWidgetState();
}

class _MPSidewaysScrollWidgetState extends State<MPSidewaysScrollWidget> {
  final _MPRoom _room = _MPRoom();

  @override
  Widget build(BuildContext context) {
    return ScrollbarTheme(
      data: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(widget.barColor),
      ),
      child: Scrollbar(
        controller: widget.controller,
        thumbVisibility: true,
        child: _MPRoomMeasurer(
          room: _room,
          child: SingleChildScrollView(
            controller: widget.controller,
            scrollDirection: Axis.horizontal,
            child: _MPRoomFiller(
              room: _room,
              child: Padding(padding: widget.padding, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The width in view, from [_MPRoomMeasurer], around the scroll view, to
/// [_MPRoomFiller], inside of it, where the width has no limit.
class _MPRoom {
  double width = 0;
}

class _MPRoomMeasurer extends SingleChildRenderObjectWidget {
  final _MPRoom room;

  const _MPRoomMeasurer({required this.room, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MPRoomMeasurerRenderBox(room);
}

class _MPRoomMeasurerRenderBox extends RenderProxyBox {
  final _MPRoom room;

  _MPRoomMeasurerRenderBox(this.room);

  @override
  void performLayout() {
    room.width = constraints.maxWidth;
    super.performLayout();
  }
}

class _MPRoomFiller extends SingleChildRenderObjectWidget {
  final _MPRoom room;

  const _MPRoomFiller({required this.room, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _MPRoomFillerRenderBox(room);
}

/// As wide as the room, or as the narrowest its child can be if it is wider.
class _MPRoomFillerRenderBox extends RenderProxyBox {
  final _MPRoom room;

  _MPRoomFillerRenderBox(this.room);

  double _widthIn(double width) {
    final double narrowest = getMinIntrinsicWidth(double.infinity);

    return width.isFinite
        ? math.max(width, narrowest)
        : getMaxIntrinsicWidth(double.infinity);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(_widthIn(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(_widthIn(width));

  BoxConstraints _inRoom(BoxConstraints constraints) =>
      constraints.tighten(width: _widthIn(room.width));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      super.computeDryLayout(_inRoom(constraints));

  /// The scroll view, right above this one, gives it the same constraints
  /// whatever the room, which would skip the layout. [markNeedsLayout] would
  /// not, but it would also clear the width that the ancestors know of this
  /// one: they would then miss its later changes.
  @override
  void layout(Constraints constraints, {bool parentUsesSize = false}) {
    super.layout(
      _inRoom(constraints as BoxConstraints),
      parentUsesSize: parentUsesSize,
    );
  }
}
