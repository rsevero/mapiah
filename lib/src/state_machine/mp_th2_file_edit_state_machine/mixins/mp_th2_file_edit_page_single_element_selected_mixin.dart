// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
part of '../mp_th2_file_edit_state.dart';

mixin MPTH2FileEditPageSingleElementSelectedMixin on MPTH2FileEditState {
  String _getSingleLineEditStatusBarMessage() {
    final MPSelectedEndControlPointPointType endControlPointType =
        selectionController.getCurrentSelectedEndControlPointPointType();
    final int selectedEndControlPointsCount =
        selectionController.selectedEndControlPoints.length;

    String statusBarMessage = _getStatusBarMessageForSingleSelectedElement();

    switch (endControlPointType) {
      case MPSelectedEndControlPointPointType.controlPoint:
        statusBarMessage += mpLocator
            .appLocalizations
            .mpStatusBarMessageSingleSelectedElementSelectedControlPoint;
      case MPSelectedEndControlPointPointType.endPoint:
        statusBarMessage += mpLocator.appLocalizations
            .mpStatusBarMessageSingleSelectedElementSelectedEndPoints(
              selectedEndControlPointsCount,
            );
      default:
    }

    return statusBarMessage;
  }

  String _getStatusBarMessageForSingleSelectedElement() {
    final THElement element = getSingleSelectedElement();

    switch (element) {
      case THPoint _:
        return getStatusBarMessageForSingleSelectedPoint(element);
      case THLine _:
        return getStatusBarMessageForSingleSelectedLine(element);
      case THArea _:
        return getStatusBarMessageForSingleSelectedArea(element);
      default:
        return 'Unsupported element type at MPTH2FileEditPageSingleElementSelectedMixin.getStatusBarMessageForSingleSelectedElement().';
    }
  }

  String getStatusBarMessageForSingleSelectedPoint(THPoint point) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    String pointType = appLocalizations
        .mpStatusBarMessageSingleSelectedPointType(
          MPTextToUser.getPointTypeSubtypeFromTypeSubtype(
            pointType: point.pointType.name,
            pointSubtype: MPCommandOptionAux.getSubtype(point),
          ),
        );

    if (point.pointType == THPointType.unknown) {
      pointType += ' (${point.unknownPLAType})';
    }

    String message = pointType;

    message += getStatusBarMessageElementOptions(point);

    return message;
  }

  String getStatusBarMessageForSingleSelectedLine(THLine line) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    String lineType = appLocalizations.mpStatusBarMessageSingleSelectedLineType(
      MPTextToUser.getLineTypeSubtypeFromTypeSubtype(
        lineType: line.lineType.name,
        lineSubtype: MPCommandOptionAux.getSubtype(line),
      ),
    );

    if (line.lineType == THLineType.unknown) {
      lineType += ' (${line.unknownPLAType})';
    }

    String message = lineType;

    final int? parentAreaMPID = th2File.getAreaMPIDByLineMPID(line.mpID);

    if (parentAreaMPID != null) {
      final THArea parentArea = th2File.elementByMPID(parentAreaMPID) as THArea;
      final String areaType = mpLocator.appLocalizations
          .mpStatusBarMessageSingleSelectedAreaType(
            MPTextToUser.getAreaTypeSubtypeFromTypeSubtype(
              areaType: parentArea.areaType.name,
              areaSubtype: MPCommandOptionAux.getSubtype(parentArea),
            ),
          );

      message += appLocalizations
          .mpStatusBarMessageSingleSelectedLineParentArea(areaType);

      if (parentArea.hasOption(THCommandOptionType.id)) {
        message += appLocalizations.mpStatusBarMessageSingleSelectedElementID(
          (parentArea.getOption(THCommandOptionType.id)! as THIDCommandOption)
              .thID,
        );
      }
    }

    /// Skiping the first as it's not actually a line segment, it's just the
    /// starting point of the line.
    final Iterable<THLineSegment> lineSegments = line
        .getLineSegments(th2File)
        .skip(1);

    if (lineSegments.isEmpty) {
      message +=
          appLocalizations.mpStatusBarMessageSingleSelectedLineNoLineSegments;
    } else {
      int straightLineSegmentsCount = 0;
      int bezierLineSegmentsCount = 0;

      for (final THLineSegment lineSegment in lineSegments) {
        switch (lineSegment.elementType) {
          case THElementType.straightLineSegment:
            straightLineSegmentsCount++;
          case THElementType.bezierCurveLineSegment:
            bezierLineSegmentsCount++;
          default:
        }
      }

      message += appLocalizations
          .mpStatusBarMessageSingleSelectedLineLineSegmentsCount(
            lineSegments.length,
            straightLineSegmentsCount,
            bezierLineSegmentsCount,
          );
    }

    message += getStatusBarMessageElementOptions(line);

    return message;
  }

  String getStatusBarMessageForSingleSelectedArea(THArea area) {
    /// Example output:
    /// Area type TYPE [no subtype|subtype SUBTYPE] - XX lines: line THIDs list - [no options|options: OPTION1=VALUE1, OPTION2=VALUE2, ...]
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    String areaType = appLocalizations.mpStatusBarMessageSingleSelectedAreaType(
      MPTextToUser.getAreaTypeSubtypeFromTypeSubtype(
        areaType: area.areaType.name,
        areaSubtype: MPCommandOptionAux.getSubtype(area),
      ),
    );

    if (area.areaType == THAreaType.unknown) {
      areaType += ' (${area.unknownPLAType})';
    }

    String message = areaType;

    final List<THAreaBorderTHID> areaBorders = area.getAreaBorderTHIDs(th2File);

    if (areaBorders.isEmpty) {
      message +=
          appLocalizations.mpStatusBarMessageSingleSelectedAreaNoAreaBorders;
    } else {
      String lineTHIDsList = '';

      for (final THAreaBorderTHID areaBorder in areaBorders) {
        lineTHIDsList += ', ';
        lineTHIDsList += areaBorder.thID;
      }

      if (lineTHIDsList.isNotEmpty) {
        lineTHIDsList = lineTHIDsList.substring(2);
      }

      message += appLocalizations
          .mpStatusBarMessageSingleSelectedAreaAreaBordersList(
            areaBorders.length,
            lineTHIDsList,
          );
    }

    message += getStatusBarMessageElementOptions(area);

    return message;
  }

  String getOptionToUser(THCommandOption option) {
    final String typeToUser = MPTextToUser.getCommandOptionType(option.type);
    final String spec = option.specToFile();

    return "$typeToUser: $spec";
  }

  String getStatusBarMessageElementOptions(THHasOptionsMixin element) {
    final LinkedHashMap<THCommandOptionType, THCommandOption> elementOptions =
        element.optionsMap;
    final List<THCommandOption> optionsToInclude = <THCommandOption>[];
    final List<String> optionsStringsPre = <String>[];
    final List<String> optionsStringsSorted = <String>[];
    final bool hasTHID = element.hasOption(THCommandOptionType.id);

    if (hasTHID) {
      optionsStringsPre.add(
        getOptionToUser(element.getOption(THCommandOptionType.id)!),
      );
    }

    for (final THCommandOptionType optionType in elementOptions.keys) {
      if ((optionType != THCommandOptionType.id) &&
          (optionType != THCommandOptionType.subtype)) {
        optionsToInclude.add(elementOptions[optionType]!);
      }
    }

    optionsToInclude.addAll(element.attrOptionsMap.values);

    if (optionsToInclude.isNotEmpty) {
      for (final THCommandOption option in optionsToInclude) {
        final String optionToUser = getOptionToUser(option);

        optionsStringsSorted.add(optionToUser);
      }

      optionsStringsSorted.sort();
    }

    final List<String> allOptionsStrings = [
      ...optionsStringsPre,
      ...optionsStringsSorted,
    ];
    final String message = allOptionsStrings.isEmpty
        ? ''
        : " - ${allOptionsStrings.join(mpToUserOptionsSeparator)}";

    return message;
  }

  String getStatusBarMainMessage({
    required String elementType,
    required THHasOptionsMixin element,
  }) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    String message = elementType;

    if (element.hasOption(THCommandOptionType.id)) {
      message += appLocalizations.mpStatusBarMessageSingleSelectedElementID(
        (element.getOption(THCommandOptionType.id)! as THIDCommandOption).thID,
      );
    }

    return message;
  }

  THElement getSingleSelectedElement() {
    final Iterable<MPSelectedElement> selectedElements =
        selectionController.mpSelectedElementsLogical.values;

    if (selectedElements.length != 1) {
      throw StateError(
        'Expected exactly one selected element at MPTH2FileEditPageSingleElementSelectedMixin.getSingleSelectedElement(), but found ${selectedElements.length}.',
      );
    }

    final THElement selectedElement = th2File.elementByMPID(
      selectedElements.first.mpID,
    );

    return selectedElement;
  }
}
