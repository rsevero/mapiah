// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/widgets/th_missing_file_view_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

void main() {
  final MPLocator mpLocator = MPLocator();
  final AppLocalizationsEn l10n = AppLocalizationsEn();
  const Key viewKey = ValueKey('THMissingFileView');

  String fixturePath(String relativePath) {
    return p.join(
      Directory.current.path,
      'test',
      'auxiliary',
      'th_project',
      relativePath,
    );
  }

  THProjectFileNode loadFixture(String relativePath) {
    return THProjectParser.loadProject(fixturePath(relativePath)).rootNode;
  }

  T firstWhere<T extends THProjectNode>(THProjectNode root) {
    final List<THProjectNode> nodes = <THProjectNode>[];

    void visit(THProjectNode node) {
      nodes.add(node);

      for (final THProjectNode child in node.children) {
        visit(child);
      }
    }

    visit(root);

    return nodes.firstWhere((THProjectNode node) => node is T) as T;
  }

  Widget buildTestApp() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: const Scaffold(
        body: Stack(children: <Widget>[THMissingFileViewWidget()]),
      ),
    );
  }

  /// Selects [node] and shows it, as a click on its tree row does.
  void clickMissingFile(THMissingFileNode node) {
    mpLocator.thProjectController.selectNode(node.id);
    mpLocator.thProjectTreeUIController.showMissingFileNotice(node);
  }

  setUp(() {
    mpLocator.appLocalizations = l10n;
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    mpLocator.thProjectTreeUIController.dismissMissingFileNotice();
  });

  tearDown(() {
    mpLocator.thProjectTreeUIController.dismissMissingFileNotice();
    mpLocator.thProjectController.closeProject();
  });

  testWidgets('shows nothing when no missing file was clicked', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.byKey(viewKey), findsNothing);
  });

  testWidgets('tells the missing file and the line of the file naming it', (
    WidgetTester tester,
  ) async {
    final String thconfigPath = fixturePath('missing-file/thconfig');
    final THProjectFileNode root = loadFixture('missing-file/thconfig');

    mpLocator.thProjectController.projectRootNode = root;

    final THMissingFileNode missingNode = firstWhere<THMissingFileNode>(root);

    await tester.pumpWidget(buildTestApp());
    clickMissingFile(missingNode);
    await tester.pump();

    expect(find.byKey(viewKey), findsOneWidget);
    expect(
      find.text(
        l10n.thProjectTreeMissingFileMessage(
          missingNode.absolutePath,
          p.basename(thconfigPath),
          2,
        ),
      ),
      findsOneWidget,
    );
    expect(find.byType(ButtonStyleButton), findsNothing);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('a missing project root is only told missing', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('missing-file/no-such.thconfig');

    expect(root, isA<THMissingFileNode>());

    mpLocator.thProjectController.projectRootNode = root;

    await tester.pumpWidget(buildTestApp());
    clickMissingFile(root as THMissingFileNode);
    await tester.pump();

    expect(
      find.text(l10n.thProjectTreeMissingRootMessage(root.absolutePath)),
      findsOneWidget,
    );
  });

  testWidgets('selecting another tree row hides it', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('missing-file/thconfig');

    mpLocator.thProjectController.projectRootNode = root;

    final THMissingFileNode missingNode = firstWhere<THMissingFileNode>(root);
    final THDataFileNode dataNode = firstWhere<THDataFileNode>(root);

    await tester.pumpWidget(buildTestApp());
    clickMissingFile(missingNode);
    await tester.pump();

    expect(find.byKey(viewKey), findsOneWidget);

    mpLocator.thProjectController.selectNode(dataNode.id);
    await tester.pump();

    expect(find.byKey(viewKey), findsNothing);
  });

  testWidgets('clicking a file tab hides it', (WidgetTester tester) async {
    // The project isn't indexed here, so the tab's file isn't found in it,
    // as with a file opened outside the project: the selection doesn't move.
    final THProjectFileNode root = loadFixture('missing-file/thconfig');

    mpLocator.thProjectController.projectRootNode = root;

    final THMissingFileNode missingNode = firstWhere<THMissingFileNode>(root);
    final THDataFileNode dataNode = firstWhere<THDataFileNode>(root);

    mpLocator.mpGeneralController.getTextEditorController(
      dataNode.absolutePath,
    );
    mpLocator.mpGeneralController.addFileTab(dataNode.absolutePath);

    await tester.pumpWidget(buildTestApp());
    clickMissingFile(missingNode);
    await tester.pump();

    expect(find.byKey(viewKey), findsOneWidget);

    mpLocator.mpGeneralController.setActiveTab(0);
    await tester.pump();

    expect(find.byKey(viewKey), findsNothing);
  });

  testWidgets('opening a file tab hides it', (WidgetTester tester) async {
    final THProjectFileNode root = loadFixture('missing-file/thconfig');

    mpLocator.thProjectController.projectRootNode = root;

    final THMissingFileNode missingNode = firstWhere<THMissingFileNode>(root);
    final THDataFileNode dataNode = firstWhere<THDataFileNode>(root);

    await tester.pumpWidget(buildTestApp());
    clickMissingFile(missingNode);
    await tester.pump();

    expect(find.byKey(viewKey), findsOneWidget);

    mpLocator.mpGeneralController.getTextEditorController(
      dataNode.absolutePath,
    );
    mpLocator.mpGeneralController.addFileTab(dataNode.absolutePath);
    await tester.pump();

    expect(find.byKey(viewKey), findsNothing);
  });

  test('closing the project forgets the clicked missing file', () {
    final THProjectFileNode root = loadFixture('missing-file/thconfig');

    mpLocator.thProjectController.projectRootNode = root;

    final THMissingFileNode missingNode = firstWhere<THMissingFileNode>(root);

    clickMissingFile(missingNode);
    mpLocator.thProjectController.closeProject();

    expect(mpLocator.thProjectTreeUIController.missingFileNotice, isNull);
  });
}
