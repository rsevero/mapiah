// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart';
import 'package:path/path.dart' as p;

void main() {
  final MPLocator mpLocator = MPLocator();

  String fixturePath(String relativePath) {
    return p.join(
      Directory.current.path,
      'test',
      'auxiliary',
      'th_project',
      relativePath,
    );
  }

  THProjectLoadResult loadFixture(String relativePath) {
    return THProjectParser.loadProject(fixturePath(relativePath));
  }

  Widget buildTestApp({Locale locale = const Locale('en')}) {
    return MaterialApp(
      localizationsDelegates: <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: const Scaffold(body: THProjectTreeWidget()),
    );
  }

  THProjectNode firstWhere<T extends THProjectNode>(THProjectNode root) {
    final List<THProjectNode> nodes = <THProjectNode>[];

    void visit(THProjectNode node) {
      nodes.add(node);

      for (final THProjectNode child in node.children) {
        visit(child);
      }
    }

    visit(root);

    return nodes.firstWhere((THProjectNode node) => node is T);
  }

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();

    final THProjectTreeUIController uiController =
        mpLocator.thProjectTreeUIController;

    uiController.setFilterText('');
    uiController.expandedNodeIds.clear();
    MPLocator().mpGeneralController.mainWindow.setSidebarCollapsed(false);
  });

  testWidgets(
    'shows the empty state and Open Project button without a project',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(
        find.byKey(const ValueKey('THProjectTreeOpenProjectButton')),
        findsOneWidget,
      );
      expect(find.text('No project open'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('hides the filter field when the tree has nothing to filter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    expect(
      find.byKey(const ValueKey('THProjectTreeSearchField')),
      findsNothing,
    );
  });

  testWidgets(
    'shows the filter field for open th2 files outside a project, even when '
    'the filter matches nothing',
    (WidgetTester tester) async {
      mpLocator.mpGeneralController.addFileTab(
        p.join(Directory.systemTemp.path, 'mapiah_outside_project.th2'),
      );
      mpLocator.thProjectTreeUIController.setFilterText('no-row-matches-this');

      await tester.pumpWidget(buildTestApp());

      final Finder field = find.byKey(
        const ValueKey('THProjectTreeSearchField'),
      );

      expect(field, findsOneWidget);
      expect(
        tester.widget<TextField>(field).decoration!.hintText,
        'Filter tree',
      );
    },
  );

  testWidgets('renders a fixture tree and supports expand/collapse/selection', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;

    final THSurveyNode surveyNode =
        firstWhere<THSurveyNode>(root) as THSurveyNode;
    final THProjectNode surveyChild = surveyNode.children.first;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyNode.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyChild.id}')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeChevron|${surveyNode.id}')),
    );
    await tester.pump();

    expect(
      mpLocator.thProjectTreeUIController.isExpanded(surveyNode.id),
      isFalse,
    );
    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyChild.id}')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeChevron|${surveyNode.id}')),
    );
    await tester.pump();

    expect(
      mpLocator.thProjectTreeUIController.isExpanded(surveyNode.id),
      isTrue,
    );
    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyChild.id}')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyNode.id}')),
    );
    await tester.pump();

    expect(mpLocator.thProjectController.activeSelectedNodeId, surveyNode.id);
  });

  testWidgets('tapping a th2 node opens a canvas tab', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;

    final TH2FileNode th2Node = firstWhere<TH2FileNode>(root) as TH2FileNode;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(
      mpLocator.mpGeneralController.mainWindow.openFileOrder,
      isNot(contains(th2Node.absolutePath)),
    );

    await tester.tap(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${th2Node.id}')),
    );
    await tester.pump();

    expect(
      mpLocator.mpGeneralController.mainWindow.openFileOrder,
      contains(th2Node.absolutePath),
    );
    expect(
      mpLocator.mpGeneralController.mainWindow.activeTabIndex,
      mpLocator.mpGeneralController.mainWindow.openFileOrder.indexOf(
        th2Node.absolutePath,
      ),
    );
  });

  testWidgets('a th2 file row always has an expansion chevron', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;

    final TH2FileNode th2Node = firstWhere<TH2FileNode>(root) as TH2FileNode;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(th2Node.children, isEmpty);
    expect(
      find.byKey(ValueKey('THProjectTreeNodeChevron|${th2Node.id}')),
      findsOneWidget,
    );
    expect(mpLocator.thProjectTreeUIController.isExpanded(th2Node.id), isFalse);
  });

  testWidgets('renders dirty and error status dots', (
    WidgetTester tester,
  ) async {
    final THDataFileNode root =
        loadFixture('mixed-logical/cave.th').rootNode as THDataFileNode;

    mpLocator.thProjectController.projectRootNode = root;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(
      find.byKey(ValueKey('THProjectTreeNodeDirtyDot|${root.id}')),
      findsNothing,
    );

    mpLocator.thProjectController.dirtyFilePaths.add(root.absolutePath);
    await tester.pump();

    expect(
      find.byKey(ValueKey('THProjectTreeNodeDirtyDot|${root.id}')),
      findsOneWidget,
    );

    mpLocator.thProjectController.dirtyFilePaths.remove(root.absolutePath);
    await tester.pump();

    expect(
      find.byKey(ValueKey('THProjectTreeNodeDirtyDot|${root.id}')),
      findsNothing,
    );
  });

  testWidgets('shows project errors in the app language', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;
    mpLocator.thProjectController.projectErrors =
        ObservableList<THProjectParseError>.of(<THProjectParseError>[
          THProjectParseError.ofKind(
            kind: THProjectParseErrorKind.fileNotFound,
            arguments: <String>['missing.th'],
            severity: THProjectParseErrorSeverity.error,
            filePath: root.absolutePath,
            lineNumber: 1,
          ),
        ]);

    await tester.pumpWidget(buildTestApp(locale: const Locale('pt')));
    await tester.pump();
    await tester.tap(find.text('Erros do projeto: 1'));
    await tester.pump();

    expect(
      find.text('${root.absolutePath}: Arquivo não encontrado: missing.th'),
      findsOneWidget,
    );
    expect(find.text('File not found: missing.th'), findsNothing);
  });

  testWidgets('search narrows the tree and auto-expands ancestor chains', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;

    final THSurveyNode surveyNode =
        firstWhere<THSurveyNode>(root) as THSurveyNode;
    final THScrapNode scrapNode = firstWhere<THScrapNode>(root) as THScrapNode;
    final THCentrelineNode centrelineNode =
        firstWhere<THCentrelineNode>(root) as THCentrelineNode;

    await tester.pumpWidget(buildTestApp());

    await tester.enterText(
      find.byKey(const ValueKey('THProjectTreeSearchField')),
      scrapNode.label,
    );
    await tester.pump(const Duration(milliseconds: mpTypingPauseMilliseconds));
    await tester.pump();

    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${scrapNode.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${surveyNode.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('THProjectTreeNodeWidget|${centrelineNode.id}')),
      findsNothing,
    );
  });

  testWidgets('shows the loading strip while parsing', (
    WidgetTester tester,
  ) async {
    final THProjectFileNode root = loadFixture('mixed-logical/cave.th')
        .rootNode;

    mpLocator.thProjectController.projectRootNode = root;
    mpLocator.thProjectController.isParsing = true;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();

    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    mpLocator.thProjectController.isParsing = false;
  });
}
