// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_label_text_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_flatten_aux.dart';
import 'package:mapiah/src/auxiliary/th2_hierarchy_aux.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/controllers/auxiliary/mp_label_data.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';

final class TH2ElementTreeDragPayload {
  final String th2FilePath;
  final TH2FileEditController controller;
  final List<int> elementMPIDs;
  final bool isScrap;
  const TH2ElementTreeDragPayload({
    required this.th2FilePath,
    required this.controller,
    required this.elementMPIDs,
    required this.isScrap,
  });
}

final class TH2ElementTreeDropRequest {
  final int parentMPID;
  final int? beforeSiblingMPID;
  const TH2ElementTreeDropRequest({
    required this.parentMPID,
    this.beforeSiblingMPID,
  });
}

/// Labels of one controller's rows, valid for one structure revision and one
/// locale.
class _TH2ElementTreeLabelCache {
  final int structureRevision;
  final String localeName;
  final Map<int, TH2ElementTreeLabel> labelsByMPID =
      <int, TH2ElementTreeLabel>{};

  _TH2ElementTreeLabelCache({
    required this.structureRevision,
    required this.localeName,
  });
}

/// Builds the sidebar rows and labels of a `.th2` file from its controller.
///
/// Only scraps (file children), their points, lines and areas, and the `join`
/// lines of both become rows, in exact `childrenMPIDs` order. Every other
/// child stays hidden.
class TH2ElementTreeAux {
  static TH2ElementTreeDropRequest? dropRequest({
    required TH2ElementTreeDragPayload payload,
    required int? targetMPID,
    required bool upper,
  }) {
    final TH2File file = payload.controller.th2File;
    final Set<int> moving = payload.elementMPIDs.toSet();
    if (targetMPID != null && moving.contains(targetMPID)) return null;
    final THElement? target = targetMPID == null
        ? null
        : file.tryElementByMPID(targetMPID);
    if (targetMPID != null && target == null) return null;
    int? firstMovableAfter(List<int> children, int start) {
      for (int i = start; i < children.length; i++) {
        final int id = children[i];
        if (!moving.contains(id) && isMovable(file.elementByMPID(id))) {
          return id;
        }
      }
      return null;
    }

    if (target == null) {
      return TH2ElementTreeDropRequest(
        parentMPID: file.mpID,
        beforeSiblingMPID: upper
            ? firstMovableAfter(file.childrenMPIDs, 0)
            : null,
      );
    }
    if (target is THScrap && !payload.isScrap) {
      final int? first = firstMovableAfter(target.childrenMPIDs, 0);
      final int end = target.childrenMPIDs.firstWhere(
        (int id) =>
            file.elementByMPID(id).elementType == THElementType.endscrap,
      );
      return TH2ElementTreeDropRequest(
        parentMPID: target.mpID,
        beforeSiblingMPID: upper ? first ?? end : end,
      );
    }
    final int parentID = target is THScrap ? file.mpID : target.parentMPID;
    final List<int> siblings = target is THScrap
        ? file.childrenMPIDs
        : file.scrapByMPID(parentID).childrenMPIDs;
    final int? next = firstMovableAfter(
      siblings,
      siblings.indexOf(target.mpID) + 1,
    );
    final int? end = target is THScrap
        ? null
        : siblings.firstWhere(
            (int id) =>
                file.elementByMPID(id).elementType == THElementType.endscrap,
          );
    return TH2ElementTreeDropRequest(
      parentMPID: parentID,
      beforeSiblingMPID: upper ? target.mpID : next ?? end,
    );
  }

  static bool isMovable(THElement element) =>
      TH2HierarchyAux.isMovable(element);

  static String moveRejectionMessage(
    MPHierarchyMoveCheck check,
    TH2File th2File,
    AppLocalizations appLocalizations,
  ) {
    final String line = check.lineMPID == null
        ? ''
        : buildLabel(th2File.elementByMPID(check.lineMPID!)).plainText;
    final String area = check.areaMPID == null
        ? ''
        : buildLabel(th2File.elementByMPID(check.areaMPID!)).plainText;
    return switch (check.rejection) {
      MPHierarchyMoveRejection.crossFile =>
        appLocalizations.th2MoveRejectedCrossFile,
      MPHierarchyMoveRejection.scrapParentMustBeFile =>
        appLocalizations.th2MoveRejectedScrapPlacement,
      MPHierarchyMoveRejection.drawableParentMustBeScrap =>
        appLocalizations.th2MoveRejectedDrawablePlacement,
      MPHierarchyMoveRejection.mixedScrapsAndDrawables =>
        appLocalizations.th2MoveRejectedMixedScrapsAndDrawables,
      MPHierarchyMoveRejection.lineBorderShared =>
        appLocalizations.th2MoveRejectedLineBorderShared(line, area),
      MPHierarchyMoveRejection.areaBorderShared =>
        appLocalizations.th2MoveRejectedAreaBorderShared(line, area),
      MPHierarchyMoveRejection.areaBorderWrongScrap =>
        appLocalizations.th2MoveRejectedAreaBorderWrongScrap(line),
      MPHierarchyMoveRejection.areaBorderNotLine =>
        appLocalizations.th2MoveRejectedAreaBorderNotLine(area),
      _ => appLocalizations.th2MoveRejectedGeneric,
    };
  }

  static final Expando<_TH2ElementTreeLabelCache> _labelCaches =
      Expando<_TH2ElementTreeLabelCache>('TH2ElementTreeLabelCache');

  /// How many times a label cache was (re)built. Test-only instrumentation.
  @visibleForTesting
  static int debugLabelCacheBuildCount = 0;

  /// How many times [rowsForFile] ran. Test-only instrumentation.
  @visibleForTesting
  static int debugRowsForFileCallCount = 0;

  /// Returns the rows below the file row of [th2FilePath] and whether any of
  /// its scraps or elements matched the active filter.
  ///
  /// [controller] is the file's registered controller, if any. [fileDepth]
  /// is the depth of the file row. [onNeedsLoad] receives the path when the
  /// file needs a tree load; it is never called while [filterActive].
  static TH2ElementRowsResult rowsForFile({
    required String th2FilePath,
    required TH2FileEditController? controller,
    required int fileDepth,
    required bool filterActive,
    required bool Function(String label) matchesFilterText,
    required bool Function(String scrapRowId) isScrapCollapsed,
    void Function(String th2FilePath)? onNeedsLoad,
  }) {
    debugRowsForFileCallCount++;

    final TH2FileStatusTreeRowKind? statusKind = _statusKindFor(controller);

    if (statusKind != null) {
      final bool needsLoad =
          (statusKind == TH2FileStatusTreeRowKind.loading) &&
          _needsLoad(controller);

      if (needsLoad && !filterActive) {
        onNeedsLoad?.call(th2FilePath);
      }

      if (filterActive) {
        return (rows: const <THProjectTreeVisibleRow>[], hasMatch: false);
      }

      return (
        rows: <THProjectTreeVisibleRow>[
          TH2FileStatusTreeRow(
            th2FilePath: th2FilePath,
            kind: statusKind,
            depth: fileDepth + 1,
          ),
        ],
        hasMatch: false,
      );
    }

    return _elementRows(
      th2FilePath: th2FilePath,
      controller: controller!,
      fileDepth: fileDepth,
      filterActive: filterActive,
      matchesFilterText: matchesFilterText,
      isScrapCollapsed: isScrapCollapsed,
    );
  }

  /// The status row a file shows instead of element rows, or `null` when
  /// it is loaded and valid. Reads the observable load state so observers
  /// rebuild on every transition.
  static TH2FileStatusTreeRowKind? _statusKindFor(
    TH2FileEditController? controller,
  ) {
    if (controller == null) {
      return TH2FileStatusTreeRowKind.loading;
    }

    final bool isFileLoaded = controller.isFileLoaded;
    final bool isLoading = controller.isLoading;
    final Object? loadError = controller.loadError;
    final bool isBroken = controller.isBroken;

    controller.structureRevision;

    if (loadError != null) {
      return TH2FileStatusTreeRowKind.loadError;
    }

    if (isLoading || !isFileLoaded) {
      return TH2FileStatusTreeRowKind.loading;
    }

    if (isBroken) {
      return TH2FileStatusTreeRowKind.broken;
    }

    return null;
  }

  /// Whether a tree load must be requested: no controller, or one that is
  /// neither loaded nor loading and never failed.
  static bool _needsLoad(TH2FileEditController? controller) {
    if (controller == null) {
      return true;
    }

    return !controller.isFileLoaded &&
        !controller.isLoading &&
        (controller.loadError == null);
  }

  /// The scrap and point/line/area rows of a loaded valid file.
  static TH2ElementRowsResult _elementRows({
    required String th2FilePath,
    required TH2FileEditController controller,
    required int fileDepth,
    required bool filterActive,
    required bool Function(String label) matchesFilterText,
    required bool Function(String scrapRowId) isScrapCollapsed,
  }) {
    final TH2File th2File = controller.th2File;
    final List<THProjectTreeVisibleRow> rows = <THProjectTreeVisibleRow>[];
    bool hasMatch = false;

    for (final int scrapMPID in th2File.childrenMPIDs) {
      final THElement scrap = th2File.elementByMPID(scrapMPID);

      if (scrap is TH2Join) {
        final TH2JoinTreeRow joinRow = _joinRow(
          join: scrap,
          th2FilePath: th2FilePath,
          controller: controller,
          depth: fileDepth + 1,
        );

        if (!filterActive) {
          rows.add(joinRow);
        } else if (matchesFilterText(joinRow.label.plainText)) {
          rows.add(joinRow);
          hasMatch = true;
        }

        continue;
      }

      if (scrap is! THScrap) {
        continue;
      }

      final List<THProjectTreeVisibleRow> childRows = _childRowsOf(
        scrap: scrap,
        th2FilePath: th2FilePath,
        controller: controller,
        depth: fileDepth + 2,
      );
      final TH2ElementTreeLabel scrapLabel = labelFor(
        controller: controller,
        element: scrap,
      );
      final String scrapRowId = th2ElementTreeRowId(
        th2FilePath: th2FilePath,
        elementMPID: scrapMPID,
      );
      final bool isCollapsed = isScrapCollapsed(scrapRowId);

      if (!filterActive) {
        rows.add(
          _scrapRow(
            scrap: scrap,
            th2FilePath: th2FilePath,
            depth: fileDepth + 1,
            isExpanded: !isCollapsed,
            label: scrapLabel,
          ),
        );

        if (!isCollapsed) {
          rows.addAll(childRows);
        }

        continue;
      }

      final List<THProjectTreeVisibleRow> matchingChildRows = childRows
          .where(
            (THProjectTreeVisibleRow row) => switch (row) {
              TH2ElementTreeRow(:final TH2ElementTreeLabel label) ||
              TH2JoinTreeRow(
                :final TH2ElementTreeLabel label,
              ) => matchesFilterText(label.plainText),
              _ => false,
            },
          )
          .toList();
      final bool scrapMatches = matchesFilterText(scrapLabel.plainText);

      if (!scrapMatches && matchingChildRows.isEmpty) {
        continue;
      }

      hasMatch = true;
      rows.add(
        _scrapRow(
          scrap: scrap,
          th2FilePath: th2FilePath,
          depth: fileDepth + 1,
          isExpanded: matchingChildRows.isNotEmpty || !isCollapsed,
          label: scrapLabel,
        ),
      );
      rows.addAll(matchingChildRows);
    }

    return (rows: rows, hasMatch: hasMatch);
  }

  static TH2ElementTreeRow _scrapRow({
    required THScrap scrap,
    required String th2FilePath,
    required int depth,
    required bool isExpanded,
    required TH2ElementTreeLabel label,
  }) {
    return TH2ElementTreeRow(
      th2FilePath: th2FilePath,
      elementMPID: scrap.mpID,
      elementType: THElementType.scrap,
      depth: depth,
      isExpandable: true,
      isExpanded: isExpanded,
      label: label,
    );
  }

  static TH2JoinTreeRow _joinRow({
    required TH2Join join,
    required String th2FilePath,
    required TH2FileEditController controller,
    required int depth,
  }) => TH2JoinTreeRow(
    th2FilePath: th2FilePath,
    elementMPID: join.mpID,
    depth: depth,
    label: labelFor(controller: controller, element: join),
  );

  /// The point, line, area and `join` rows of [scrap], in its children order.
  static List<THProjectTreeVisibleRow> _childRowsOf({
    required THScrap scrap,
    required String th2FilePath,
    required TH2FileEditController controller,
    required int depth,
  }) {
    final TH2File th2File = controller.th2File;
    final List<THProjectTreeVisibleRow> rows = <THProjectTreeVisibleRow>[];

    for (final int childMPID in scrap.childrenMPIDs) {
      final THElement child = th2File.elementByMPID(childMPID);

      if (child is TH2Join) {
        rows.add(
          _joinRow(
            join: child,
            th2FilePath: th2FilePath,
            controller: controller,
            depth: depth,
          ),
        );

        continue;
      }

      if ((child is! THPoint) && (child is! THLine) && (child is! THArea)) {
        continue;
      }

      rows.add(
        TH2ElementTreeRow(
          th2FilePath: th2FilePath,
          elementMPID: childMPID,
          elementType: child.elementType,
          depth: depth,
          isExpandable: false,
          isExpanded: false,
          label: labelFor(controller: controller, element: child),
        ),
      );
    }

    return rows;
  }

  /// The label of [element], cached per controller, structure revision and
  /// locale.
  static TH2ElementTreeLabel labelFor({
    required TH2FileEditController controller,
    required THElement element,
  }) {
    final _TH2ElementTreeLabelCache cache = _labelCacheFor(controller);

    return cache.labelsByMPID.putIfAbsent(
      element.mpID,
      () => buildLabel(element),
    );
  }

  static _TH2ElementTreeLabelCache _labelCacheFor(
    TH2FileEditController controller,
  ) {
    final int structureRevision = controller.structureRevision;
    final String localeName = mpLocator.appLocalizations.localeName;
    final _TH2ElementTreeLabelCache? existing = _labelCaches[controller];

    if ((existing != null) &&
        (existing.structureRevision == structureRevision) &&
        (existing.localeName == localeName)) {
      return existing;
    }

    debugLabelCacheBuildCount++;

    final _TH2ElementTreeLabelCache rebuilt = _TH2ElementTreeLabelCache(
      structureRevision: structureRevision,
      localeName: localeName,
    );

    _labelCaches[controller] = rebuilt;

    return rebuilt;
  }

  /// Builds the label of [element] without reading or changing anything but
  /// the element itself. Never generates an id.
  static TH2ElementTreeLabel buildLabel(THElement element) {
    final String kind = MPTextToUser.getElementType(element.elementType);

    switch (element) {
      case THScrap scrap:
        return TH2ElementTreeLabel(primaryText: kind, thID: scrap.thID);
      case THPoint point:
        final ({String? detail, String? tooltipText}) pointDetail =
            _pointDetail(point);

        return TH2ElementTreeLabel(
          primaryText: _joinNonEmpty(
            kind,
            MPTextToUser.getPointTypeSubtypeFromPoint(point),
          ),
          detail: pointDetail.detail,
          thID: MPCommandOptionAux.getID(point),
          tooltipText: pointDetail.tooltipText,
        );
      case THLine line:
        return TH2ElementTreeLabel(
          primaryText: _joinNonEmpty(
            kind,
            MPTextToUser.getLineTypeSubtypeFromLine(line),
          ),
          thID: MPCommandOptionAux.getID(line),
        );
      case THArea area:
        return TH2ElementTreeLabel(
          primaryText: _joinNonEmpty(
            kind,
            MPTextToUser.getAreaTypeSubtypeFromArea(area),
          ),
          thID: MPCommandOptionAux.getID(area),
        );
      case TH2Join join:
        return TH2ElementTreeLabel(primaryText: kind, thID: join.arguments);
      default:
        return TH2ElementTreeLabel(primaryText: kind);
    }
  }

  /// The detail of a station, label or remark point: the station's `-name`,
  /// or the `-text` lines joined with spaces. Multi-line texts also get a
  /// tooltip with one line per `<br>` part. Other points get neither.
  static ({String? detail, String? tooltipText}) _pointDetail(THPoint point) {
    switch (point.pointType) {
      case THPointType.station:
        if (!point.hasOption(THCommandOptionType.station)) {
          break;
        }

        final String name = (point.getOption(
          THCommandOptionType.station,
        ) as THStationNameCommandOption).name.trim();

        return (detail: name.isEmpty ? null : name, tooltipText: null);
      case THPointType.label:
      case THPointType.remark:
        final MPLabelData? labelData = MPLabelTextAux.resolve(point);

        if (labelData == null) {
          break;
        }

        final List<String> lines = labelData.lines
            .where((String line) => line.isNotEmpty)
            .toList();

        if (lines.isEmpty) {
          break;
        }

        return (
          detail: lines.join(' '),
          tooltipText: (lines.length > 1) ? lines.join('\n') : null,
        );
      default:
        break;
    }

    return (detail: null, tooltipText: null);
  }

  /// Joins [first] and [second] with a space, leaving empty parts out.
  static String _joinNonEmpty(String first, String second) {
    return <String>[
      first,
      second,
    ].where((String part) => part.isNotEmpty).join(' ');
  }
}
