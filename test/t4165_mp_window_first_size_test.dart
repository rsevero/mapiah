// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/multi_window/mp_window_first_size_widget.dart';
import 'package:material_ui/material_ui.dart';

/// An app whose bars don't fit in a new Linux window's first, single pixel.
class _AppWithBars extends StatefulWidget {
  const _AppWithBars();

  @override
  State<_AppWithBars> createState() => _AppWithBarsState();
}

class _AppWithBarsState extends State<_AppWithBars> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Mapiah'),
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(48),
            child: SizedBox(height: 48),
          ),
        ),
      ),
    );
  }
}

void main() {
  void setWindowSize(WidgetTester tester, Size physicalSize) {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = physicalSize;
    addTearDown(tester.view.reset);
  }

  testWidgets('without it, the first frame of a Linux window overflows', (
    WidgetTester tester,
  ) async {
    setWindowSize(tester, const Size(1, 1));
    await tester.pumpWidget(const _AppWithBars());

    expect(tester.takeException().toString(), contains('overflowed'));
  });

  testWidgets('a window waits for its real size to show its content, and '
      'then keeps it at any size', (WidgetTester tester) async {
    setWindowSize(tester, const Size(1, 1));
    await tester.pumpWidget(
      const MPWindowFirstSizeWidget(child: _AppWithBars()),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(_AppWithBars), findsNothing);

    tester.view.physicalSize = const Size(2308, 2482);
    await tester.pumpAndSettle();

    expect(find.byType(_AppWithBars), findsOneWidget);

    final State<StatefulWidget> state = tester.state(find.byType(_AppWithBars));

    tester.view.physicalSize = const Size(800, 600);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(tester.state(find.byType(_AppWithBars)), same(state));
  });
}
