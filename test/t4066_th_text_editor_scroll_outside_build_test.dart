// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// Scrolling the text editor sends scroll notifications up the tree. An
/// AppBar in an ancestor Scaffold listens to them and calls setState, which
/// throws if the scroll happens while the editor is building. Pending
/// navigation must therefore scroll outside the build.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  THTextEditorController? activeController;

  final String longContent = List<String>.generate(
    400,
    (int index) => 'line $index',
  ).join('\n');

  THTextEditorController buildController() {
    final THTextEditorController controller = THTextEditorController(
      projectController: THProjectController(),
    );

    activeController = controller;
    controller.setContent(longContent);

    return controller;
  }

  Widget buildTestApp(THTextEditorController controller) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        appBar: AppBar(title: const Text('Mapiah')),
        body: THTextEditorWidget(controller: controller),
      ),
    );
  }

  Scrollable findTextScrollable(WidgetTester tester) =>
      tester.widget<Scrollable>(
        find
            .descendant(
              of: find.byKey(const ValueKey('THTextEditorWidget|TextField')),
              matching: find.byType(Scrollable),
            )
            .first,
      );

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
  });

  tearDown(() {
    activeController?.dispose();
    activeController = null;
  });

  group('THTextEditorWidget scrolls outside the build', () {
    testWidgets('pending scroll to line under a Scaffold with an AppBar', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildController();

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pumpAndSettle();

      controller.scrollToLine(300);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(findTextScrollable(tester).controller!.offset, greaterThan(0));
      expect(controller.pendingScrollToLine, isNull);
    });

    testWidgets('pending selection under a Scaffold with an AppBar', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildController();

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pumpAndSettle();

      final int start = longContent.indexOf('line 300');

      controller.revealRange(TextRange(start: start, end: start + 8));
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(findTextScrollable(tester).controller!.offset, greaterThan(0));
      expect(controller.pendingSelectionRange, isNull);
    });

    testWidgets('active find match under a Scaffold with an AppBar', (
      WidgetTester tester,
    ) async {
      final THTextEditorController controller = buildController();

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pumpAndSettle();

      controller.find.openFindBar();
      controller.find.setFindQuery('line 300');
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(findTextScrollable(tester).controller!.offset, greaterThan(0));
    });
  });
}
