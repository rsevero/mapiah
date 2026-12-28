// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_data/th_data_element.dart';
import 'package:mapiah/src/elements/th_data/th_survey.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/th2_element_tree_row_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_node_widget.dart';

/// What the keyboard shortcuts of the project commands, and the _Project_ menu
/// of macOS, start from: the row of the project tree with the focus, what is
/// selected in the drawing, or the block around the cursor of the text. See
/// `docs/plans/2026-12-28-project-shortcuts-from-selection.md`.
class MPProjectCommandStart {
  static const String _standaloneIdPrefix = 'standalone:';

  /// The row of the project tree the command starts from.
  final THProjectNode node;

  /// The selected points and lines, or scraps, of [node]'s drawing that a
  /// `join` can connect. Empty when anything else is selected too.
  final List<int> joinMPIDs;

  /// The scrap of [node]'s drawing: the only one selected, or the active one.
  final int? scrapMPID;

  /// The station of the only element selected in the drawing.
  final THStationIndexEntry? station;

  const MPProjectCommandStart({
    required this.node,
    this.joinMPIDs = const <int>[],
    this.scrapMPID,
    this.station,
  });

  /// The survey of [node], or the one around it in its file. Null for a file.
  THSurveyNode? get survey {
    final THProjectNode start = node;
    THProjectNode? current = start;

    while ((current != null) &&
        (current is! THProjectFileNode) &&
        (current.sourceFilePath == start.sourceFilePath)) {
      if (current is THSurveyNode) {
        return current;
      }
      current = current.parent;
    }

    return null;
  }

  /// The row _Rename scrap…_ starts from: a scrap written in a `.th` file, or
  /// the file of any other row, whose scraps come first.
  THProjectNode get scrapNode {
    final THProjectNode start = node;

    return ((start is THScrapNode) || (start is THProjectFileNode))
        ? start
        : (mpLocator.thProjectController.nodeByCanonicalPath(
                start.sourceFilePath,
              ) ??
              start);
  }

  /// The path of [node]'s drawing, or null.
  String? get th2FilePath {
    final THProjectNode start = node;

    return (start is TH2FileNode) ? start.absolutePath : null;
  }

  /// Where a command of [window] starts from now, or null without a project.
  /// The project is first read again with the text just typed, as its rows say
  /// in which line each block starts.
  static Future<MPProjectCommandStart?> find(
    MPWorkspaceWindowController window,
  ) async {
    final THProjectController project = mpLocator.thProjectController;
    final BuildContext? focus = FocusManager.instance.primaryFocus?.context;
    final String? focusedNodeId = _focusedProjectNode(focus)?.id;
    final TH2ElementTreeRowWidget? focusedElement = focus
        ?.findAncestorWidgetOfExactType<TH2ElementTreeRowWidget>();
    final String? activePath = window.activeFilename;
    final THTextEditorController? text = (activePath == null)
        ? null
        : mpLocator.mpGeneralController.getTextEditorControllerIfExists(
            activePath,
          );

    if ((text != null) && text.isDirty && text.matchesCurrentProject()) {
      await text.flushPendingReparse();
    }

    final THProjectNode? root = project.projectRootNode;

    if (root == null) {
      return null;
    }

    if (focusedNodeId != null) {
      final THProjectNode? focusedNode = root
          .withDescendants()
          .where((THProjectNode node) => node.id == focusedNodeId)
          .firstOrNull;

      if (focusedNode != null) {
        return MPProjectCommandStart(node: focusedNode);
      }
    }

    if (focusedElement?.row case final TH2ElementTreeRow row) {
      final MPProjectCommandStart? start = _ofDrawing(
        row.th2FilePath,
        focusedMPID: row.elementMPID,
      );

      if (start != null) {
        return start;
      }
    }

    if (activePath != null) {
      final MPProjectCommandStart? drawing = _ofDrawing(activePath);

      if (drawing != null) {
        return drawing;
      }

      final THProjectFileNode? file = project.nodeByCanonicalPath(
        THProjectPathResolver.canonicalize(activePath),
      );

      if (file != null) {
        return MPProjectCommandStart(
          node: ((file is THDataFileNode) && (text != null))
              ? nodeAtLine(file, text.cursorLine + 1)
              : file,
        );
      }
    }

    return MPProjectCommandStart(node: root);
  }

  /// The file _Rename file…_ renames: the one of the row of the project tree
  /// with the focus, or else the one of the active tab. Null when there is
  /// none, when it isn't part of the project, or while the project is being
  /// read. A project opened from a `.th` file has it too.
  static String? renameableFile(MPWorkspaceWindowController window) {
    final THProjectController project = mpLocator.thProjectController;

    if ((project.projectRootNode == null) || project.isParsing) {
      return null;
    }

    final THProjectNode? focused = _focusedProjectNode(
      FocusManager.instance.primaryFocus?.context,
    );

    if ((focused is THProjectFileNode) &&
        THProjectControllerBase.isRenameableNode(focused)) {
      return focused.absolutePath;
    }

    final String? filename = window.activeFilename;

    if (filename == null) {
      return null;
    }

    final THProjectNode? node = project.nodeByCanonicalPath(
      THProjectPathResolver.canonicalize(filename),
    );

    return THProjectControllerBase.isRenameableNode(node) ? filename : null;
  }

  /// The innermost row of [file] whose block has the line [lineNumber],
  /// counted from 1, or [file] itself.
  static THProjectNode nodeAtLine(THDataFileNode file, int lineNumber) {
    final Map<int, THDataElement> elements = <int, THDataElement>{};

    void addElements(List<THDataElement> added) {
      for (final THDataElement element in added) {
        elements[element.lineNumber] = element;
        if (element is THSurvey) {
          addElements(element.children);
        }
      }
    }

    addElements(file.dataFile.elements);

    THProjectNode innermost = file;

    /// Only a file and a survey have the rows of other blocks.
    while ((innermost is THDataFileNode) || (innermost is THSurveyNode)) {
      final THProjectNode? child = innermost.children
          .where(
            (THProjectNode child) =>
                (child is! THProjectFileNode) &&
                (child.sourceFilePath == file.absolutePath) &&
                _hasLine(elements[child.lineNumber], lineNumber),
          )
          .firstOrNull;

      if (child == null) {
        break;
      }
      innermost = child;
    }

    return innermost;
  }

  /// A block without its closing line goes to the end of the file.
  static bool _hasLine(THDataElement? element, int lineNumber) =>
      (element != null) &&
      (element.lineNumber <= lineNumber) &&
      ((element.endLineNumber == 0) || (lineNumber <= element.endLineNumber));

  /// The row of the project tree with the focus, when it is of the project.
  static THProjectNode? _focusedProjectNode(BuildContext? focus) {
    final THProjectNode? node = focus
        ?.findAncestorWidgetOfExactType<THProjectTreeNodeWidget>()
        ?.node;

    return ((node == null) || node.id.startsWith(_standaloneIdPrefix))
        ? null
        : node;
  }

  /// The start in the drawing at [path]: its selection or, for a row of the
  /// tree, the element [focusedMPID], with the selection when it is in it.
  /// Null when [path] isn't a drawing of the project.
  static MPProjectCommandStart? _ofDrawing(String path, {int? focusedMPID}) {
    final THProjectController project = mpLocator.thProjectController;
    final TH2FileNode? node = project.th2FileNodeAt(path);

    if (node == null) {
      return null;
    }

    final TH2FileEditController? drawing = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(path);

    /// In text mode the drawing doesn't follow the text, so only the file
    /// counts.
    if ((drawing == null) ||
        !drawing.isFileLoaded ||
        drawing.isBroken ||
        (drawing.loadError != null) ||
        (drawing.editMode == TH2EditMode.text)) {
      return MPProjectCommandStart(node: node);
    }

    final List<int> selectedElements = drawing
        .selectionController
        .mpSelectedElementsLogical
        .keys
        .toList();
    final List<int> selected = selectedElements.isEmpty
        ? drawing.selectionController.selectedScrapMPIDsInFileOrder
        : selectedElements;
    final List<THElement> elements =
        ((focusedMPID == null) || selected.contains(focusedMPID)
                ? selected
                : <int>[focusedMPID])
            .map(drawing.th2File.tryElementByMPID)
            .nonNulls
            .toList();
    final THElement? single = (elements.length == 1) ? elements.single : null;
    final bool canJoin =
        elements.every((THElement element) => element is THScrap) ||
        elements.every(
          (THElement element) => (element is THPoint) || (element is THLine),
        );

    return MPProjectCommandStart(
      node: node,
      joinMPIDs: canJoin
          ? elements.map((THElement element) => element.mpID).toList()
          : const <int>[],
      scrapMPID: switch (single) {
        THScrap() => single.mpID,
        null => _activeScrapOf(drawing),
        _ => single.parentMPID,
      },
      station: (single is THPoint)
          ? project.stationOfTH2Point(
              th2Path: path,
              point: single,
              th2File: drawing.th2File,
            )
          : null,
    );
  }

  static int? _activeScrapOf(TH2FileEditController drawing) =>
      (drawing.th2File.tryElementByMPID(drawing.activeScrapID) is THScrap)
      ? drawing.activeScrapID
      : null;
}
