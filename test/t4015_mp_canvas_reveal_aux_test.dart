// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_canvas_reveal_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:material_ui/material_ui.dart';

/// A 100 x 100 screen at scale 1, showing canvas x 0..100 and y 0..100. Its
/// inner area, without the margin, is 5..95 on both axes.
const Size _screen = Size(100, 100);
const Rect _visible = Rect.fromLTRB(0, 0, 100, 100);

MPCanvasRevealResult? _reveal(Rect target, {double scale = 1}) =>
    MPCanvasRevealAux.reveal(
      visible: _visible,
      target: target,
      scale: scale,
      screenSize: _screen,
    );

void main() {
  test('a fully visible target needs no change', () {
    expect(_reveal(const Rect.fromLTRB(1, 1, 99, 99)), isNull);
    expect(_reveal(const Rect.fromLTRB(0, 0, 100, 100)), isNull);
  });

  test('a target sticking out on the right pans left just enough', () {
    final MPCanvasRevealResult result = _reveal(
      const Rect.fromLTRB(90, 40, 110, 60),
    )!;

    expect(result.scale, 1);
    expect(result.center.dx, closeTo(65, 1e-9));
    expect(result.center.dy, closeTo(50, 1e-9));
  });

  test('a target sticking out on the left pans just enough', () {
    final MPCanvasRevealResult result = _reveal(
      const Rect.fromLTRB(-30, 40, -10, 60),
    )!;

    expect(result.scale, 1);
    expect(result.center.dx, closeTo(15, 1e-9));
    expect(result.center.dy, closeTo(50, 1e-9));
  });

  test('targets above and below the view pan on the Y axis only', () {
    final MPCanvasRevealResult above = _reveal(
      const Rect.fromLTRB(40, 150, 60, 170),
    )!;
    final MPCanvasRevealResult below = _reveal(
      const Rect.fromLTRB(40, -70, 60, -50),
    )!;

    expect(above.center.dx, closeTo(50, 1e-9));
    expect(above.center.dy, closeTo(125, 1e-9));
    expect(below.center.dx, closeTo(50, 1e-9));
    expect(below.center.dy, closeTo(-25, 1e-9));
  });

  test('a target outside on both axes pans on both', () {
    final MPCanvasRevealResult result = _reveal(
      const Rect.fromLTRB(200, 300, 210, 310),
    )!;

    expect(result.scale, 1);
    expect(result.center.dx, closeTo(165, 1e-9));
    expect(result.center.dy, closeTo(265, 1e-9));
  });

  test('a target larger than the inner area zooms out, centered', () {
    final Rect target = const Rect.fromLTRB(0, 0, 400, 50);
    final MPCanvasRevealResult result = _reveal(target)!;

    expect(result.scale, lessThan(1));
    expect(result.center, target.center);
    expect(
      target.width * result.scale,
      lessThanOrEqualTo(_screen.width * (1 - mpCanvasVisibleMargin)),
    );
  });

  test('a target taller than the inner area zooms out too', () {
    final MPCanvasRevealResult result = _reveal(
      const Rect.fromLTRB(10, 50, 20, 145),
    )!;

    expect(result.scale, lessThan(1));
  });

  test('a tiny target outside the view never zooms in', () {
    final MPCanvasRevealResult result = _reveal(
      const Rect.fromLTRB(500, 500, 500.001, 500.001),
      scale: 0.5,
    )!;

    expect(result.scale, 0.5);
  });

  test('a zero-size target only pans', () {
    final MPCanvasRevealResult result = _reveal(
      Rect.fromCenter(center: const Offset(300, 50), width: 0, height: 0),
    )!;

    expect(result.scale, 1);
    expect(result.center.dx, closeTo(255, 1e-9));
    expect(result.center.dy, closeTo(50, 1e-9));
  });

  test('a zoomed view uses the canvas size of the visible rect', () {
    // Scale 2: the 100 px screen shows 50 canvas units.
    final MPCanvasRevealResult result = MPCanvasRevealAux.reveal(
      visible: const Rect.fromLTRB(0, 0, 50, 50),
      target: const Rect.fromLTRB(60, 20, 70, 30),
      scale: 2,
      screenSize: _screen,
    )!;

    expect(result.scale, 2);
    expect(result.center.dx, closeTo(47.5, 1e-9));
    expect(result.center.dy, closeTo(25, 1e-9));
  });
}
