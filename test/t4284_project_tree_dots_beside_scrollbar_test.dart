// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

/// The dots of the project tree's file rows stay clear of the scrollbar, and
/// each says what it means (issue #93).
void main() {
  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    mpLocator.thProjectTreeUIController.setFilterText('');
    mpLocator.thProjectTreeUIController.expandedNodeIds.clear();
    mpLocator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
  });

  /// Shows the project in a window too low for all its rows, so the tree has
  /// a scrollbar.
  Future<THProjectFileNode> pumpScrollingTree(
    WidgetTester tester, {
    bool isDirty = false,
    bool hasError = false,
  }) async {
    final THProjectFileNode root = THProjectParser.loadProject(
      p.join(
        Directory.current.path,
        'test',
        'auxiliary',
        'th_project',
        'mixed-logical',
        'cave.th',
      ),
    ).rootNode;

    mpLocator.thProjectController.projectRootNode = root;

    if (isDirty) {
      mpLocator.thProjectController.dirtyFilePaths.add(root.absolutePath);
      addTearDown(
        () => mpLocator.thProjectController.dirtyFilePaths.remove(
          root.absolutePath,
        ),
      );
    }

    if (hasError) {
      mpLocator.thProjectController.applyTherionRunDiagnostics(
        <THProjectParseError>[
          THProjectParseError(
            message: 'compiler error',
            severity: THProjectParseErrorSeverity.error,
            filePath: root.absolutePath,
            lineNumber: 1,
          ),
        ],
      );
    }

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(280, 260);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: THProjectTreeWidget()),
      ),
    );
    await tester.pumpAndSettle();

    return root;
  }

  /// Rests the mouse on [dot] and expects the scrollbar not to take it.
  Future<void> expectClearOfScrollbar(WidgetTester tester, Finder dot) async {
    final ScrollableState scrollable = tester.state<ScrollableState>(
      find.ancestor(of: dot, matching: find.byType(Scrollable)).first,
    );

    expect(scrollable.position.maxScrollExtent, greaterThan(0));

    final TestGesture mouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );

    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(dot));
    await tester.pumpAndSettle();

    final Finder scrollbar = find
        .ancestor(of: dot, matching: find.byType(Scrollbar))
        .first;
    final ScrollbarPainter painter = tester
        .widgetList<CustomPaint>(
          find.descendant(of: scrollbar, matching: find.byType(CustomPaint)),
        )
        .map((CustomPaint paint) => paint.foregroundPainter)
        .whereType<ScrollbarPainter>()
        .first;
    final Rect dotRect = tester
        .getRect(dot)
        .shift(-tester.getTopLeft(scrollbar));

    for (final Offset point in <Offset>[
      dotRect.center,
      dotRect.centerRight - const Offset(0.5, 0),
    ]) {
      expect(
        painter.hitTestInteractive(point, PointerDeviceKind.mouse),
        isFalse,
        reason: 'the scrollbar takes the pointer at $point of the dot',
      );
    }
  }

  testWidgets(
    'the unsaved changes dot is clear of the scrollbar and has a tooltip',
    (WidgetTester tester) async {
      final THProjectFileNode root = await pumpScrollingTree(
        tester,
        isDirty: true,
      );
      final Finder dot = find.byKey(
        ValueKey('THProjectTreeNodeDirtyDot|${root.id}'),
      );

      expect(find.text('Unsaved changes'), findsNothing);

      await expectClearOfScrollbar(tester, dot);

      expect(find.text('Unsaved changes'), findsOneWidget);
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets(
    'the error dot is clear of the scrollbar and shows its problems',
    (WidgetTester tester) async {
      final THProjectFileNode root = await pumpScrollingTree(
        tester,
        hasError: true,
      );
      final Finder dot = find.byKey(
        ValueKey('THProjectTreeNodeErrorDot|${root.id}'),
      );

      await expectClearOfScrollbar(tester, dot);

      expect(find.textContaining('1 problem'), findsOneWidget);
    },
    variant: TargetPlatformVariant.desktop(),
  );
}
