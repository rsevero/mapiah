// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
// ignore_for_file: constant_identifier_names
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_new_line_creation_method.dart';
import 'package:mapiah/src/controllers/types/mp_pan_mouse_button.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/mp_setting_enum_definition.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';

enum MPSettingID {
  Internal_DefaultAreaOptions,
  Internal_DefaultLineOptions,
  Internal_DefaultPointOptions,
  Internal_LastNewVersionReportMS,
  Internal_LastSingleWindowDialogMS,
  Internal_LastUpdateCheckMS,
  Internal_LastUpdateCheckFailureReportMS,
  Internal_LoupePosition,
  Internal_ProjectTreeViews,
  Internal_RecentProjects,
  Internal_TelemetryCurrentDate,
  Internal_TelemetryCurrentDayTH2Files,
  Internal_TelemetryCurrentDayTH2OpenCount,
  Internal_TelemetryCurrentDayTH2TimeSecs,
  Internal_TelemetryCurrentDayTHConfigFiles,
  Internal_TelemetryCurrentDayTherionRunCount,
  Internal_TelemetryCurrentDayTherionTimeSecs,
  Internal_TelemetryPendingRecords,
  Internal_WindowPlacement,
  Main_AutoSaveIntervalMinutes,
  Main_LocaleID,
  Main_RecentProjectsCount,
  Main_TelemetryConsent,
  ProjectTree_DefaultView,
  ProjectTree_SidebarWidth,
  TH2Edit_AreaPatternOpacityPercent,
  TH2Edit_AreaSymbolUnit,
  TH2Edit_EnableElementTransforms,
  TH2Edit_EnableSnap,
  TH2Edit_EnableSpecialBorderForIDSet,
  TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize,
  TH2Edit_EnableSpecialBorderForVisibilityOff,
  TH2Edit_ExpandScrapsOfSelectedElements,
  TH2Edit_KeepJunkLines,
  TH2Edit_LineSymbolUnit,
  TH2Edit_LineThickness,
  TH2Edit_LoupeMagnification,
  TH2Edit_NewLineCreationMethod,
  TH2Edit_NudgeFactor,
  TH2Edit_OpenFilesWithWarningsInTextMode,
  TH2Edit_PanMouseButton,
  TH2Edit_PointRadius,
  TH2Edit_PointSymbolUnit,
  TH2Edit_SelectionTolerance,
  TH2Edit_ShowDirectionTicksOnNonSelectedLines,
  TH2Edit_ShowLastUsedPLATypeButtons,
  TH2Edit_ShowLinePoints,
  TH2Edit_ShowLoupe,
  TH2Edit_SnapAngle,
  TH2Edit_TwoFingerDragSpeed,
  TH2Edit_VisualizationMethod,
  TH2Edit_WriteScrapIDOnEndscrap,
  TextEditor_Autocomplete,
  TextEditor_AutocompleteBlockEnds,
  TextEditor_FontFamily,
  TextEditor_FontSize,
  Therion_DebugLog1,
  Therion_ExecutablePath,
  Therion_RunParameters;

  static const Map<MPSettingID, MPSettingType>
  types = <MPSettingID, MPSettingType>{
    MPSettingID.Internal_DefaultAreaOptions: MPSettingType.stringList,
    MPSettingID.Internal_DefaultLineOptions: MPSettingType.stringList,
    MPSettingID.Internal_DefaultPointOptions: MPSettingType.stringList,
    MPSettingID.Internal_LastNewVersionReportMS: MPSettingType.int,
    MPSettingID.Internal_LastSingleWindowDialogMS: MPSettingType.int,
    MPSettingID.Internal_LastUpdateCheckMS: MPSettingType.int,
    MPSettingID.Internal_LastUpdateCheckFailureReportMS: MPSettingType.int,
    MPSettingID.Internal_LoupePosition: MPSettingType.string,
    MPSettingID.Internal_ProjectTreeViews: MPSettingType.stringList,
    MPSettingID.Internal_RecentProjects: MPSettingType.stringList,
    MPSettingID.Internal_TelemetryCurrentDate: MPSettingType.string,
    MPSettingID.Internal_TelemetryCurrentDayTH2Files: MPSettingType.stringList,
    MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount: MPSettingType.int,
    MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs: MPSettingType.int,
    MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles:
        MPSettingType.stringList,
    MPSettingID.Internal_TelemetryCurrentDayTherionRunCount: MPSettingType.int,
    MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs: MPSettingType.int,
    MPSettingID.Internal_TelemetryPendingRecords: MPSettingType.stringList,
    MPSettingID.Internal_WindowPlacement: MPSettingType.string,
    MPSettingID.Main_AutoSaveIntervalMinutes: MPSettingType.int,
    MPSettingID.Main_LocaleID: MPSettingType.string,
    MPSettingID.Main_RecentProjectsCount: MPSettingType.int,
    MPSettingID.Main_TelemetryConsent: MPSettingType.bool,
    MPSettingID.ProjectTree_DefaultView: MPSettingType.enumeration,
    MPSettingID.ProjectTree_SidebarWidth: MPSettingType.double,
    MPSettingID.TH2Edit_AreaPatternOpacityPercent: MPSettingType.int,
    MPSettingID.TH2Edit_AreaSymbolUnit: MPSettingType.double,
    MPSettingID.TH2Edit_EnableElementTransforms: MPSettingType.bool,
    MPSettingID.TH2Edit_EnableSnap: MPSettingType.bool,
    MPSettingID.TH2Edit_EnableSpecialBorderForIDSet: MPSettingType.bool,
    MPSettingID.TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize:
        MPSettingType.bool,
    MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff: MPSettingType.bool,
    MPSettingID.TH2Edit_ExpandScrapsOfSelectedElements: MPSettingType.bool,
    MPSettingID.TH2Edit_KeepJunkLines: MPSettingType.bool,
    MPSettingID.TH2Edit_LineSymbolUnit: MPSettingType.double,
    MPSettingID.TH2Edit_LineThickness: MPSettingType.double,
    MPSettingID.TH2Edit_LoupeMagnification: MPSettingType.double,
    MPSettingID.TH2Edit_NewLineCreationMethod: MPSettingType.enumeration,
    MPSettingID.TH2Edit_NudgeFactor: MPSettingType.double,
    MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode: MPSettingType.bool,
    MPSettingID.TH2Edit_PanMouseButton: MPSettingType.enumeration,
    MPSettingID.TH2Edit_PointRadius: MPSettingType.double,
    MPSettingID.TH2Edit_PointSymbolUnit: MPSettingType.double,
    MPSettingID.TH2Edit_SelectionTolerance: MPSettingType.double,
    MPSettingID.TH2Edit_ShowDirectionTicksOnNonSelectedLines:
        MPSettingType.bool,
    MPSettingID.TH2Edit_ShowLastUsedPLATypeButtons: MPSettingType.bool,
    MPSettingID.TH2Edit_ShowLinePoints: MPSettingType.bool,
    MPSettingID.TH2Edit_ShowLoupe: MPSettingType.bool,
    MPSettingID.TH2Edit_SnapAngle: MPSettingType.double,
    MPSettingID.TH2Edit_TwoFingerDragSpeed: MPSettingType.double,
    MPSettingID.TH2Edit_VisualizationMethod: MPSettingType.enumeration,
    MPSettingID.TH2Edit_WriteScrapIDOnEndscrap: MPSettingType.bool,
    MPSettingID.TextEditor_Autocomplete: MPSettingType.enumeration,
    MPSettingID.TextEditor_AutocompleteBlockEnds: MPSettingType.bool,
    MPSettingID.TextEditor_FontFamily: MPSettingType.string,
    MPSettingID.TextEditor_FontSize: MPSettingType.double,
    MPSettingID.Therion_DebugLog1: MPSettingType.bool,
    MPSettingID.Therion_ExecutablePath: MPSettingType.filePickerExec,
    MPSettingID.Therion_RunParameters: MPSettingType.string,
  };

  static const Map<MPSettingID, String> filePickerExecNames =
      <MPSettingID, String>{
        MPSettingID.Therion_ExecutablePath: mpTherionExecutableName,
      };

  /// The allowed range of int settings that have one: the settings page
  /// rejects a value outside it.
  static const Map<MPSettingID, ({int min, int max})> intRanges =
      <MPSettingID, ({int min, int max})>{
        MPSettingID.Main_AutoSaveIntervalMinutes: (
          min: mpAutosaveMinIntervalMinutes,
          max: mpAutosaveMaxIntervalMinutes,
        ),
        MPSettingID.Main_RecentProjectsCount: (
          min: mpRecentProjectsMinCount,
          max: mpRecentProjectsMaxCount,
        ),
        MPSettingID.TH2Edit_AreaPatternOpacityPercent: (
          min: mpAreaPatternOpacityMinPercent,
          max: mpAreaPatternOpacityMaxPercent,
        ),
      };

  static final Map<MPSettingID, MPSettingEnumDefinition>
  enumDefinitions = <MPSettingID, MPSettingEnumDefinition>{
    MPSettingID.TH2Edit_NewLineCreationMethod:
        MPSettingEnumDefinitionImpl<MPNewLineCreationMethod>(
          enumValues: MPNewLineCreationMethod.values,
          parser: (String storedValue) {
            try {
              return MPNewLineCreationMethod.values.byName(storedValue);
            } on ArgumentError {
              return null;
            }
          },
          localizedLabelBuilder:
              (appLocalizations, MPNewLineCreationMethod value) {
                switch (value) {
                  case MPNewLineCreationMethod.mapiahQuadratic:
                    return appLocalizations
                        .mpSettingsEnumNewLineCreationMethodMapiahQuadratic;
                  case MPNewLineCreationMethod.xTherionCubicSmooth:
                    return appLocalizations
                        .mpSettingsEnumNewLineCreationMethodXTherionCubicSmooth;
                }
              },
        ),
    MPSettingID.ProjectTree_DefaultView:
        MPSettingEnumDefinitionImpl<MPProjectTreeView>(
          enumValues: MPProjectTreeView.values,
          explicitDefaultValue: MPProjectTreeView.projectStructure,
          parser: (String storedValue) =>
              MPProjectTreeView.values.asNameMap()[storedValue],
          localizedLabelBuilder: (appLocalizations, MPProjectTreeView value) {
            switch (value) {
              case MPProjectTreeView.projectStructure:
                return appLocalizations
                    .mpSettingsEnumProjectTreeViewProjectStructure;
              case MPProjectTreeView.folder:
                return appLocalizations.mpSettingsEnumProjectTreeViewFolder;
            }
          },
        ),
    MPSettingID.TextEditor_Autocomplete:
        MPSettingEnumDefinitionImpl<MPTextEditorAutocomplete>(
          enumValues: MPTextEditorAutocomplete.values,
          explicitDefaultValue: MPTextEditorAutocomplete.automatic,
          parser: (String storedValue) {
            try {
              return MPTextEditorAutocomplete.values.byName(storedValue);
            } on ArgumentError {
              return null;
            }
          },
          localizedLabelBuilder:
              (appLocalizations, MPTextEditorAutocomplete value) {
                switch (value) {
                  case MPTextEditorAutocomplete.automatic:
                    return appLocalizations
                        .mpSettingsEnumTextEditorAutocompleteAutomatic;
                  case MPTextEditorAutocomplete.manual:
                    return appLocalizations
                        .mpSettingsEnumTextEditorAutocompleteManual(
                          MPShortcut.autocomplete.label,
                        );
                  case MPTextEditorAutocomplete.off:
                    return appLocalizations
                        .mpSettingsEnumTextEditorAutocompleteOff;
                }
              },
        ),
    MPSettingID.TH2Edit_PanMouseButton:
        MPSettingEnumDefinitionImpl<MPPanMouseButton>(
          enumValues: MPPanMouseButton.values,
          explicitDefaultValue: MPPanMouseButton.right,
          parser: (String storedValue) {
            try {
              return MPPanMouseButton.values.byName(storedValue);
            } on ArgumentError {
              return null;
            }
          },
          localizedLabelBuilder: (appLocalizations, MPPanMouseButton value) {
            switch (value) {
              case MPPanMouseButton.right:
                return appLocalizations.mpSettingsEnumPanMouseButtonRight;
              case MPPanMouseButton.middle:
                return appLocalizations.mpSettingsEnumPanMouseButtonMiddle;
            }
          },
        ),
    MPSettingID.TH2Edit_VisualizationMethod:
        MPSettingEnumDefinitionImpl<MPTH2EditVisualizationMethod>(
          enumValues: MPTH2EditVisualizationMethod.values,
          explicitDefaultValue: MPTH2EditVisualizationMethod.therionDefault,
          // AUT/SBE/BCRA/NSS/NZSS/ASF have their enum values and dispatch
          // plumbing in place (Phase 4A), but no set-specific symbol
          // rendering implemented yet, so under the thTrans.mp-default
          // dispatch (Phase 5a) they currently render exactly the same as
          // `therionDefault` — every symbol falls straight through to
          // thTrans.mp's own default set — hidden from the settings
          // dropdown until each set gets its own rendering, rather than
          // offering an option that looks identical to another one today;
          // enable them here one by one as they're actually implemented.
          enabledPredicate: (MPTH2EditVisualizationMethod value) =>
              switch (value) {
                MPTH2EditVisualizationMethod.mapiahPlaceholder ||
                MPTH2EditVisualizationMethod.therionDefault ||
                MPTH2EditVisualizationMethod.therionUIS ||
                MPTH2EditVisualizationMethod.therionSKBB ||
                MPTH2EditVisualizationMethod.therionAUT ||
                MPTH2EditVisualizationMethod.therionBCRA ||
                MPTH2EditVisualizationMethod.therionNSS ||
                MPTH2EditVisualizationMethod.therionNZSS => true,
                MPTH2EditVisualizationMethod.therionSBE ||
                MPTH2EditVisualizationMethod.therionASF => false,
              },
          parser: (String storedValue) {
            try {
              return MPTH2EditVisualizationMethod.values.byName(storedValue);
            } on ArgumentError {
              return null;
            }
          },
          localizedLabelBuilder:
              (appLocalizations, MPTH2EditVisualizationMethod value) {
                switch (value) {
                  case MPTH2EditVisualizationMethod.mapiahPlaceholder:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodMapiahPlaceholder;
                  case MPTH2EditVisualizationMethod.therionDefault:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionDefault;
                  case MPTH2EditVisualizationMethod.therionUIS:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionUIS;
                  case MPTH2EditVisualizationMethod.therionAUT:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionAUT;
                  case MPTH2EditVisualizationMethod.therionSBE:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionSBE;
                  case MPTH2EditVisualizationMethod.therionSKBB:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionSKBB;
                  case MPTH2EditVisualizationMethod.therionBCRA:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionBCRA;
                  case MPTH2EditVisualizationMethod.therionNSS:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionNSS;
                  case MPTH2EditVisualizationMethod.therionNZSS:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionNZSS;
                  case MPTH2EditVisualizationMethod.therionASF:
                    return appLocalizations
                        .mpSettingsEnumVisualizationMethodTherionASF;
                }
              },
        ),
  };

  String section() {
    final int underscoreIndex = name.indexOf('_');

    if (underscoreIndex <= 0) {
      throw StateError('MPSettingID value has no section: $name');
    }

    return name.substring(0, underscoreIndex);
  }

  String id() {
    final int underscoreIndex = name.indexOf('_');

    if (underscoreIndex <= 0 || underscoreIndex == name.length - 1) {
      throw StateError('MPSettingID value has no id: $name');
    }

    return name.substring(underscoreIndex + 1);
  }

  /// Whether the settings page shows it. `ProjectTree_DefaultView` has no
  /// effect until step 5 of
  /// `docs/plans/2027-01-01-project-file-locations.md`, which shows it.
  bool get isInSettingsPage =>
      (section() != mpSettingsInternalSection) &&
      (this != MPSettingID.ProjectTree_DefaultView);

  MPSettingType type() {
    final MPSettingType? value = types[this];

    if (value == null) {
      throw StateError('MPSettingID has no type mapping: $name');
    }

    return value;
  }

  String filePickerExecName() {
    if (type() != MPSettingType.filePickerExec) {
      throw ArgumentError(
        'MPSettingID $this is not of type filePickerExec at filePickerExecName',
      );
    }

    final String? value = filePickerExecNames[this];

    if (value == null) {
      throw StateError('MPSettingID has no filePickerExec mapping: $name');
    }

    return value;
  }

  MPSettingEnumDefinition enumDefinition() {
    if (type() != MPSettingType.enumeration) {
      throw ArgumentError(
        'MPSettingID $this is not of type enumeration at enumDefinition',
      );
    }

    final MPSettingEnumDefinition? value = enumDefinitions[this];

    if (value == null) {
      throw StateError('MPSettingID has no enum mapping: $name');
    }

    return value;
  }

  @override
  String toString() => name;
}

enum MPSettingType {
  bool,
  double,
  enumeration,
  filePickerExec,
  int,
  string,
  stringList,
}
