// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String aboutMapiahDialogBuildMode(Object buildMode) {
    return 'Build mode: $buildMode';
  }

  @override
  String get aboutMapiahDialogChangelog => 'Changelog';

  @override
  String aboutMapiahDialogCompiledWith(
    Object flutterVersion,
    Object dartVersion,
  ) {
    return 'Compiled with Flutter $flutterVersion and Dart $dartVersion';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuild => 'Development build';

  @override
  String aboutMapiahDialogDevelopmentBuildBranch(Object branch) {
    return 'Branch $branch';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildCommit(
    Object commitId,
    Object commitDateTime,
  ) {
    return 'Commit $commitId of $commitDateTime';
  }

  @override
  String aboutMapiahDialogDevelopmentBuildLatestRelease(Object release) {
    return 'Based on release $release';
  }

  @override
  String get aboutMapiahDialogDevelopmentBuildUncommittedChanges =>
      'With uncommitted changes';

  @override
  String get aboutMapiahDialogLicense => 'License';

  @override
  String aboutMapiahDialogMapiahVersion(Object version) {
    return 'Version $version';
  }

  @override
  String get aboutMapiahDialogMultipleWindows => 'multiple windows';

  @override
  String get aboutMapiahDialogPackageWindowsInstaller => 'installer';

  @override
  String aboutMapiahDialogPlatform(Object platform) {
    return 'Platform: $platform';
  }

  @override
  String aboutMapiahDialogRelease(Object releaseName, Object releaseUrl) {
    return 'The $releaseName release ($releaseUrl)';
  }

  @override
  String aboutMapiahDialogReleaseNoUrl(Object releaseName) {
    return 'The $releaseName release';
  }

  @override
  String get aboutMapiahDialogReleaseUrlLabel => 'Release page';

  @override
  String get aboutMapiahDialogSingleWindow => 'single window';

  @override
  String get aboutMapiahDialogWindowTitle => 'About Mapiah';

  @override
  String get appTitle => 'Mapiah';

  @override
  String get appTitleMultiWindow => 'Mapiah Multiwindow (experimental)';

  @override
  String get appTitleMultiWindowMain =>
      'Main window — Mapiah Multiwindow (experimental)';

  @override
  String appTitleMultiWindowMainWithFile(String fileName) {
    return '$fileName — Main window — Mapiah Multiwindow (experimental)';
  }

  @override
  String appTitleMultiWindowWithFile(String fileName) {
    return '$fileName — Mapiah Multiwindow (experimental)';
  }

  @override
  String appTitleWithFile(String fileName) {
    return '$fileName - Mapiah';
  }

  @override
  String autosaveRecoveryBackupTime(Object time) {
    return 'Backup from $time';
  }

  @override
  String autosaveRecoveryCommandLineProjectSkipped(Object path) {
    return 'The project given on the command line wasn\'t opened, so that the recovered work isn\'t lost: $path';
  }

  @override
  String autosaveRecoveryCopiesWritten(Object files) {
    return 'These files couldn\'t be reopened in their project, so they were saved as recovered copies:\n$files';
  }

  @override
  String get autosaveRecoveryDialogMessage =>
      'Mapiah didn\'t close normally. These files had unsaved changes. Recover brings them all back with their changes unsaved, .th2 files in text mode, so you can check them before saving.';

  @override
  String get autosaveRecoveryDialogTitle => 'Recover unsaved work';

  @override
  String get autosaveRecoveryDiscard => 'Discard';

  @override
  String get autosaveRecoveryDiscardConfirmMessage =>
      'The backups of these files will be deleted. This can\'t be undone.';

  @override
  String get autosaveRecoveryDiscardConfirmTitle => 'Discard the unsaved work?';

  @override
  String autosaveRecoveryFailed(Object files) {
    return 'These files couldn\'t be recovered. Their backups are kept, to be offered again the next time Mapiah starts:\n$files';
  }

  @override
  String get autosaveRecoveryNewFile => 'New file';

  @override
  String get autosaveRecoveryOriginalChanged =>
      'The file changed on disk after this backup';

  @override
  String get autosaveRecoveryOriginalMissing => 'The file no longer exists';

  @override
  String get autosaveRecoveryOtherProjects =>
      'Backups of other projects are kept, and offered the next time Mapiah starts.';

  @override
  String get autosaveRecoveryOutsideProject => 'Files outside a project';

  @override
  String autosaveRecoveryProject(Object name) {
    return 'Project $name';
  }

  @override
  String get autosaveRecoveryProjectMissing =>
      'The project\'s main file no longer exists. Its text files will be saved next to their originals, with a .recovered name.';

  @override
  String get autosaveRecoveryRecover => 'Recover';

  @override
  String get buttonClose => 'Close';

  @override
  String get cannotSplitAreaBorderLine =>
      'Cannot split a border line of an area';

  @override
  String get commandLineHelp =>
      'Usage: mapiah [options] [files]\n\nFiles: drawings (.th2) and projects (configuration files) to open.\n\nOptions:\n  --th2 <file>                       Open a drawing. Repeat it for more.\n  --thconfig <file>                  Open a project and run Therion on it.\n  --therion_run_parameters <options> Set the extra options for Therion.\n  --new_instance                     Start another Mapiah.\n  --ide_bridge <host:port>           Link with an IDE, which adds it itself.\n  -h, --help                         Show this help.\n  --version                          Show the version of Mapiah.';

  @override
  String commandLineUnknownOption(String option) {
    return 'Mapiah: unknown option ignored: $option. See mapiah --help.';
  }

  @override
  String get coordinateSystemsDialogTitle => 'Coordinate systems';

  @override
  String get coordinateSystemsFailed =>
      'A file no longer has the lines shown here. Close the dialog and open it again.';

  @override
  String get coordinateSystemsInputTitle => 'Fixed stations';

  @override
  String get coordinateSystemsLocalHint => 'Local (none)';

  @override
  String get coordinateSystemsNoFixedStations =>
      'No centreline of the project has fix lines.';

  @override
  String get coordinateSystemsNotForOutput =>
      'Therion can\'t write its output in this coordinate system.';

  @override
  String coordinateSystemsOther(
    String block,
    String system,
    String file,
    int line,
  ) {
    return '$block: $system ($file, line $line)';
  }

  @override
  String get coordinateSystemsOtherTitle => 'Other location data';

  @override
  String get coordinateSystemsOutputHelper =>
      'Empty: Therion uses the first input coordinate system it finds.';

  @override
  String get coordinateSystemsOutputLabel => 'Output coordinate system';

  @override
  String coordinateSystemsRowPlace(String file, int line) {
    return '$file, line $line';
  }

  @override
  String get coordinateSystemsSetAllButton => 'Set all';

  @override
  String get coordinateSystemsSetAllLabel => 'Set all to';

  @override
  String get coordinateSystemsUnknown =>
      'Not a coordinate system Therion knows.';

  @override
  String get coordinateSystemsUnsaved =>
      'Changed files must then be saved for Therion to read the changes.';

  @override
  String get coordinateSystemsWarningInputOnly =>
      'Location data have a coordinate system, but there is no output one: Therion uses the first input one it finds.';

  @override
  String get coordinateSystemsWarningMixed =>
      'Some location data have a coordinate system and others don\'t: once any has one, Therion requires one for all.';

  @override
  String get coordinateSystemsWarningOutputOnly =>
      'An output coordinate system is set, but no location data has one.';

  @override
  String coordinateSystemsWarningSeveralOutput(int count) {
    return 'The configuration file has $count top-level cs lines: Therion uses only the last one, the one edited here.';
  }

  @override
  String get equateStationsAddStation => 'Add station';

  @override
  String get equateStationsDialogTitle => 'Equate stations';

  @override
  String get equateStationsDuplicate => 'The same station is named twice.';

  @override
  String get equateStationsEquateButton => 'Equate';

  @override
  String get equateStationsNoPlace =>
      'No place in the project can hold this equate.';

  @override
  String equateStationsPlaceInsideSurvey(Object survey, Object file) {
    return 'Inside survey $survey ($file)';
  }

  @override
  String get equateStationsPlaceLabel => 'Place';

  @override
  String equateStationsPlaceTopLevel(Object file) {
    return 'Top level of $file, outside any survey';
  }

  @override
  String get equateStationsRemoveStation => 'Remove station';

  @override
  String equateStationsStationLabel(int number) {
    return 'Station $number';
  }

  @override
  String get equateStationsTooFew => 'Fill in at least two stations.';

  @override
  String get equateStationsUnknownStation =>
      'Not found in the project\'s centrelines: written as typed.';

  @override
  String equateStationsUnsaved(Object file) {
    return '$file must then be saved for Therion to read the equate.';
  }

  @override
  String get fileEditWindowWindowTitle => 'File edit';

  @override
  String filePickerErrorBody(Object error) {
    return 'The file dialog could not be opened.\n\n$error';
  }

  @override
  String get filePickerErrorTitle => 'File dialog error';

  @override
  String fixStationAlreadyFixed(Object station, Object file, int line) {
    return '$station is already fixed on line $line of $file. Update edits that line.';
  }

  @override
  String get fixStationCoordinatesHelper =>
      'In the centreline\'s length units: meters unless its units command says otherwise.';

  @override
  String get fixStationDialogTitle => 'Fix station';

  @override
  String get fixStationFailed =>
      'The station\'s file no longer has the lines read from it. Close the dialog and open it again.';

  @override
  String get fixStationFixButton => 'Fix';

  @override
  String fixStationFixedMoreTimes(int count) {
    return 'It has $count fix lines: the first one is edited.';
  }

  @override
  String get fixStationNotANumber => 'Not a number.';

  @override
  String fixStationPreview(Object file, int line) {
    return 'Writes these lines in $file, from line $line:';
  }

  @override
  String get fixStationStationLabel => 'Station';

  @override
  String get fixStationSystemEmpty => 'Choose a coordinate system.';

  @override
  String get fixStationSystemLabel => 'Coordinate system';

  @override
  String get fixStationUnknownStation =>
      'No station of the project has this name: a fix goes in the centreline of a known station.';

  @override
  String fixStationUnsaved(Object file) {
    return '$file must then be saved for Therion to read the fix.';
  }

  @override
  String get fixStationUpdateButton => 'Update';

  @override
  String get fixStationWarningMixed =>
      'Other fix lines of the project use a local system and this one a geographic one, or the reverse: Therion can\'t place them together.';

  @override
  String get fixStationWarningNoCs =>
      'Other fix lines of the project have no cs line: when one has, Therion needs one for all of them.';

  @override
  String get fixStationXLabel => 'X (easting)';

  @override
  String get fixStationYLabel => 'Y (northing)';

  @override
  String get fixStationZLabel => 'Z (altitude)';

  @override
  String get helpDialogFailureToLoad => 'Failed to load help content';

  @override
  String get helpDialogTooltip => 'Help';

  @override
  String get ideBridgeReloadDialogKeepMine => 'Keep my changes';

  @override
  String get ideBridgeReloadDialogLoadFromDisk => 'Load from disk';

  @override
  String ideBridgeReloadDialogMessage(Object peerName) {
    return '$peerName changed this file on disk, and it has unsaved changes here. Loading it from disk drops your changes.';
  }

  @override
  String ideBridgeReloadDialogTitle(Object fileName) {
    return '\"$fileName\" changed on disk';
  }

  @override
  String ideBridgeStatusLinked(Object peerName) {
    return 'Linked to $peerName';
  }

  @override
  String get ideBridgeStatusOff => 'IDE link: off';

  @override
  String get initialPagePresentation =>
      'Mapiah: a user-friendly graphical interface for cave mapping with Therion.';

  @override
  String get joinAddItem => 'Add item';

  @override
  String get joinAutomatic =>
      'Therion already joins these lines by itself where their ends coincide.';

  @override
  String get joinButton => 'Join';

  @override
  String get joinCountHelper =>
      'In how many places the two scraps connect. Empty means one.';

  @override
  String get joinCountLabel => 'Number of connections';

  @override
  String get joinDialogTitle => 'Join';

  @override
  String get joinEditDialogTitle => 'Edit join';

  @override
  String get joinEditFailed =>
      'The line can\'t be changed: no place in the project can hold it, or its file changed.';

  @override
  String joinEditPreview(int line, String file, String text) {
    return 'Changes line $line of $file to \"$text\".';
  }

  @override
  String get joinInvalidCount =>
      'The number of connections must be 2 or more, or empty.';

  @override
  String joinItemLabel(int number) {
    return 'Item $number';
  }

  @override
  String get joinLinePointFirst => 'First point';

  @override
  String get joinLinePointLabel => 'Line point';

  @override
  String get joinLinePointLast => 'Last point';

  @override
  String get joinLinePointNearest => 'Nearest end';

  @override
  String get joinMarkWithoutLine =>
      'Only lines have line points: remove the \":\" and what follows it.';

  @override
  String get joinMisreadPoint =>
      'Therion 6.3.4 and earlier versions use another point here, because the line is reversed or its scrap is flipped. Check the result, or use the nearest end.';

  @override
  String get joinMixedProjections =>
      'The items are in scraps of different projections.';

  @override
  String joinMovePreview(String text, int line, String file, String place) {
    return 'An item is outside the survey the line is in, so the line moves to line $line of $file, as \"$text\". New place: $place.';
  }

  @override
  String get joinNewID => 'It has no ID yet: it gets this one when you join.';

  @override
  String get joinNoPlace => 'No place in the project can hold this join.';

  @override
  String get joinRemoveItem => 'Remove item';

  @override
  String get joinRepeatedItems => 'The same item is named twice.';

  @override
  String get joinScrapsWithOtherObjects =>
      'A scrap can only be joined to another scrap.';

  @override
  String get joinSmooth => 'Join the lines smoothly';

  @override
  String get joinTooFewItems => 'Fill in at least two items.';

  @override
  String get joinTooManyScraps =>
      'Only two scraps can be joined at a time. Where more meet, join their lines instead.';

  @override
  String get joinUnknownItem =>
      'Not found in the project\'s drawings: written as typed.';

  @override
  String get joinUnknownMark =>
      'A line doesn\'t have the line point chosen for it.';

  @override
  String joinUnreadableFiles(String files) {
    return 'These files couldn\'t be read, so their scraps, points and lines aren\'t suggested: $files';
  }

  @override
  String joinUnsaved(String file) {
    return '$file must then be saved for Therion to read the join.';
  }

  @override
  String get joinsDialogTitle => 'Joins of the project';

  @override
  String joinsDialogTitleSurvey(String survey) {
    return 'Joins of survey $survey';
  }

  @override
  String get joinsEdit => 'Edit';

  @override
  String get joinsNone => 'There are no join lines here.';

  @override
  String get joinsReadOnly =>
      'It is in a .th2 file: click the line to change it in the file\'s text.';

  @override
  String get joinsRemove => 'Remove';

  @override
  String get joinsRemoveFailed => 'The line wasn\'t removed: its file changed.';

  @override
  String joinsRemoved(String file) {
    return 'The line was removed. $file must then be saved for Therion to read the change.';
  }

  @override
  String joinsUnreadableFiles(String files) {
    return 'These files couldn\'t be read, so their join lines aren\'t listed: $files';
  }

  @override
  String languageName(String language) {
    String _temp0 = intl.Intl.selectLogic(language, {
      'sys': 'System',
      'en': 'English',
      'fr': 'Français',
      'pt': 'Português',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get mapiahCloseProjectButtonTooltip => 'Close project';

  @override
  String get mapiahHomeAboutMapiahDialog => 'About Mapiah';

  @override
  String get mapiahHomeHelpDialogTitle => 'Main page help';

  @override
  String get mapiahKeyboardShortcutsTitle => 'Keyboard shortcuts';

  @override
  String get mapiahKeyboardShortcutsTooltip => 'Keyboard shortcuts';

  @override
  String get mapiahRunTherionButtonLabel => 'Rerun Therion';

  @override
  String get mapiahRunTherionButtonTooltip => 'Run Therion';

  @override
  String get mapiahRunTherionHelpDialogTitle => 'Run Therion dialog';

  @override
  String get mapiahRunTherionLooseFileTooltip =>
      'Therion needs a configuration file: the active file isn\'t part of a project with one';

  @override
  String get mapiahStationHoverTooltipTitle => 'Station point name(s)';

  @override
  String mapiahTherionRunBrokenFileUnsavedFix(String path) {
    return '$path (fix not saved)';
  }

  @override
  String mapiahTherionRunBrokenFilesWarning(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'These $count loaded files of the project are broken on disk. Therion may fail:',
      one: 'This loaded file of the project is broken on disk. Therion may fail:',
    );
    return '$_temp0';
  }

  @override
  String get mapiahTherionRunCloseButtonTooltip => 'Close';

  @override
  String get mapiahTherionRunDialogTitle => 'Run Therion';

  @override
  String mapiahTherionRunElapsedLabel(Object elapsed) {
    return 'Elapsed time: $elapsed s';
  }

  @override
  String mapiahTherionRunEndTime(Object time) {
    return 'End: $time';
  }

  @override
  String get mapiahTherionRunNoGeneratedFilesTooltip =>
      'Therion generated no files in this run';

  @override
  String get mapiahTherionRunNoTherionOutputFound => 'No Therion output found';

  @override
  String get mapiahTherionRunOpenGeneratedFilesButtonLabel =>
      'Open generated files';

  @override
  String mapiahTherionRunOpenGeneratedFilesButtonTooltip(String files) {
    return 'Open $files with their default applications';
  }

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmButton => 'Open';

  @override
  String get mapiahTherionRunOpenGeneratedFilesConfirmMessage =>
      'These files will open with their default applications:';

  @override
  String mapiahTherionRunOpenGeneratedFilesConfirmTitle(int count) {
    return 'Open $count generated files?';
  }

  @override
  String mapiahTherionRunOpenGeneratedFilesFailed(String files) {
    return 'Couldn\'t open $files.';
  }

  @override
  String get mapiahTherionRunOutputLabel => 'Output:';

  @override
  String get mapiahTherionRunParametersLabel => 'Run parameters:';

  @override
  String mapiahTherionRunStartTime(Object time) {
    return 'Start: $time';
  }

  @override
  String get mapiahTherionRunStatusError => 'error';

  @override
  String get mapiahTherionRunStatusLabel => 'Status:';

  @override
  String get mapiahTherionRunStatusOk => 'ok';

  @override
  String get mapiahTherionRunStatusRunning => 'running';

  @override
  String get mapiahTherionRunStatusWarning => 'warning';

  @override
  String mapiahTherionRunTHConfigFileLabel(Object fileName) {
    return 'Configuration file: $fileName';
  }

  @override
  String get mapiahTherionRunTherionLogBegin => 'Begin therion.log';

  @override
  String get mapiahTherionRunTherionLogEnd => 'End therion.log';

  @override
  String get mapiahTherionRunTherionOutputBegin => 'Begin Therion output';

  @override
  String get mapiahTherionRunTherionOutputEnd => 'End Therion output';

  @override
  String get menuBarBringAllToFront => 'Bring all to front';

  @override
  String get menuBarCloseTab => 'Close tab';

  @override
  String get menuBarConvert => 'Convert';

  @override
  String get menuBarDraw => 'Draw';

  @override
  String get menuBarEdit => 'Edit';

  @override
  String get menuBarElement => 'Element';

  @override
  String get menuBarFile => 'File';

  @override
  String get menuBarFindNext => 'Find next';

  @override
  String get menuBarFindPrevious => 'Find previous';

  @override
  String get menuBarFullScreen => 'Full screen';

  @override
  String get menuBarHide => 'Hide Mapiah';

  @override
  String get menuBarHideOthers => 'Hide others';

  @override
  String get menuBarMapiahHelp => 'Mapiah help';

  @override
  String get menuBarMinimize => 'Minimize';

  @override
  String get menuBarMirror => 'Mirror';

  @override
  String get menuBarNewProject => 'New project…';

  @override
  String get menuBarNextScrap => 'Next scrap';

  @override
  String get menuBarNextTab => 'Next tab';

  @override
  String get menuBarOpen => 'Open project/file…';

  @override
  String get menuBarOpenAndRunTherion => 'Open project and run Therion…';

  @override
  String get menuBarOpenRecent => 'Open recent';

  @override
  String get menuBarOrder => 'Order';

  @override
  String get menuBarPaste => 'Paste';

  @override
  String get menuBarPreviousTab => 'Previous tab';

  @override
  String get menuBarProject => 'Project';

  @override
  String get menuBarQuit => 'Quit Mapiah';

  @override
  String get menuBarSaveAs => 'Save as…';

  @override
  String get menuBarSelectAll => 'Select all';

  @override
  String get menuBarSettings => 'Settings…';

  @override
  String get menuBarShowAll => 'Show all';

  @override
  String get menuBarShowOrHide => 'Show or hide';

  @override
  String get menuBarView => 'View';

  @override
  String get menuBarWindow => 'Window';

  @override
  String get menuBarZoom => 'Zoom';

  @override
  String get menuBarZoomTo => 'Zoom to';

  @override
  String get mergeAreasLineSegmentsOutsideBoundary =>
      'Merge areas: line segments outside the outer boundary were found — merge aborted';

  @override
  String get mergeAreasNoSelectedAreas => 'No areas selected for merging';

  @override
  String get mpAltitudeInvalidValueErrorMessage => 'Invalid altitude';

  @override
  String get mpAngleUnitDegree => 'degree';

  @override
  String get mpAngleUnitGrad => 'grad';

  @override
  String get mpAngleUnitMil => 'mil';

  @override
  String get mpAngleUnitMinute => 'minute';

  @override
  String get mpAreaBordersAddButton => 'Add area border';

  @override
  String get mpAreaBordersPanelTitle => 'Area borders';

  @override
  String get mpAttrAddButton => 'Add attribute';

  @override
  String get mpAttrDeleteTooltip => 'Delete attribute';

  @override
  String get mpAttrNameEmpty => 'Empty attribute name';

  @override
  String get mpAttrNameInvalid => 'Invalid chars in attribute name';

  @override
  String get mpAttrNameLabel => 'Name';

  @override
  String get mpAttrValueEmpty => 'Empty attribute value';

  @override
  String get mpAttrValueLabel => 'Value';

  @override
  String get mpAuthorInvalidValueErrorMessage =>
      'Invalid date/interval and person name';

  @override
  String get mpAzimuthAzimuthLabel => 'Azimuth';

  @override
  String get mpAzimuthEast => 'East';

  @override
  String get mpAzimuthEastAbbreviation => 'E';

  @override
  String get mpAzimuthInvalidErrorMessage => 'Invalid azimuth';

  @override
  String get mpAzimuthNorth => 'North';

  @override
  String get mpAzimuthNorthAbbreviation => 'N';

  @override
  String get mpAzimuthSouth => 'South';

  @override
  String get mpAzimuthSouthAbbreviation => 'S';

  @override
  String get mpAzimuthWest => 'West';

  @override
  String get mpAzimuthWestAbbreviation => 'W';

  @override
  String get mpButtonApply => 'Apply';

  @override
  String get mpButtonCancel => 'Cancel';

  @override
  String get mpButtonCreate => 'Create';

  @override
  String get mpButtonOK => 'OK';

  @override
  String get mpButtonReset => 'Reset';

  @override
  String get mpButtonResetAllSettings => 'Reset all settings';

  @override
  String get mpButtonSave => 'Save';

  @override
  String get mpButtonSaveAndClose => 'Save & close';

  @override
  String mpCSEPSGESRILabel(Object csOption) {
    return '$csOption identifier (1-99999)';
  }

  @override
  String get mpCSETRSLabel => 'Optional ETRS identifier (28-37)';

  @override
  String get mpCSForOutputLabel => 'For output';

  @override
  String get mpCSInvalidValueErrorMessage => 'Invalid value';

  @override
  String get mpCSOSGBMajorLabel => 'OSGB major';

  @override
  String get mpCSOSGBMinorLabel => 'OSGB minor';

  @override
  String get mpCSUTMZoneNumberLabel => 'Zone number (1-60)';

  @override
  String get mpChoiceMultipleValues => 'multiple values';

  @override
  String get mpChoiceSet => 'Set';

  @override
  String get mpChoiceUnset => 'Unset';

  @override
  String get mpCommandDescriptionAddArea => 'Add area';

  @override
  String get mpCommandDescriptionAddAreaBorderTHID => 'Add area border line';

  @override
  String get mpCommandDescriptionAddElement => 'Add element';

  @override
  String get mpCommandDescriptionAddElements => 'Add elements';

  @override
  String get mpCommandDescriptionAddEmptyLine => 'Add empty line';

  @override
  String get mpCommandDescriptionAddLine => 'Add line';

  @override
  String get mpCommandDescriptionAddLineSegment => 'Add line segment';

  @override
  String get mpCommandDescriptionAddLines => 'Add lines';

  @override
  String get mpCommandDescriptionAddPoint => 'Add point';

  @override
  String get mpCommandDescriptionAddScrap => 'Add scrap';

  @override
  String get mpCommandDescriptionAddXTherionImageInsertConfig => 'Add image';

  @override
  String get mpCommandDescriptionCreateTHIDs => 'Create IDs';

  @override
  String get mpCommandDescriptionCutElements => 'Cut elements';

  @override
  String get mpCommandDescriptionDuplicateElements => 'Duplicate elements';

  @override
  String get mpCommandDescriptionEditAreaType => 'Edit area type';

  @override
  String get mpCommandDescriptionEditAreasType => 'Edit multiple areas type';

  @override
  String get mpCommandDescriptionEditBezierCurve => 'Edit Bézier curve';

  @override
  String get mpCommandDescriptionEditLine => 'Edit line';

  @override
  String get mpCommandDescriptionEditLineSegment => 'Edit line segment';

  @override
  String get mpCommandDescriptionEditLineSegmentType =>
      'Edit line segment type';

  @override
  String get mpCommandDescriptionEditLineSegmentsType =>
      'Edit multiple line segments type';

  @override
  String get mpCommandDescriptionEditLineType => 'Edit line type';

  @override
  String get mpCommandDescriptionEditLinesType => 'Edit multiple lines type';

  @override
  String get mpCommandDescriptionEditPointType => 'Edit point type';

  @override
  String get mpCommandDescriptionEditPointsType => 'Edit multiple points type';

  @override
  String get mpCommandDescriptionMoveArea => 'Move area';

  @override
  String get mpCommandDescriptionMoveBezierLineSegment =>
      'Move Bézier line segment';

  @override
  String get mpCommandDescriptionMoveElements => 'Move elements';

  @override
  String get mpCommandDescriptionMoveLine => 'Move line';

  @override
  String get mpCommandDescriptionMoveLineSegments => 'Move line segments';

  @override
  String get mpCommandDescriptionMoveLines => 'Move lines';

  @override
  String get mpCommandDescriptionMovePoint => 'Move point';

  @override
  String get mpCommandDescriptionMoveStraightLineSegment =>
      'Move straight line segment';

  @override
  String get mpCommandDescriptionMultipleElements => 'Multiple elements edit';

  @override
  String get mpCommandDescriptionRemoveArea => 'Remove area';

  @override
  String get mpCommandDescriptionRemoveAreaBorderTHID =>
      'Remove area border line';

  @override
  String get mpCommandDescriptionRemoveElement => 'Remove element';

  @override
  String get mpCommandDescriptionRemoveElements => 'Remove elements';

  @override
  String get mpCommandDescriptionRemoveEmptyLine => 'Remove empty line';

  @override
  String get mpCommandDescriptionRemoveLine => 'Remove line';

  @override
  String get mpCommandDescriptionRemoveLineSegment => 'Remove line segment';

  @override
  String get mpCommandDescriptionRemoveLineSegments => 'Remove line segments';

  @override
  String get mpCommandDescriptionRemoveLines => 'Remove lines';

  @override
  String get mpCommandDescriptionRemoveOptionFromElement => 'Remove option';

  @override
  String get mpCommandDescriptionRemoveOptionFromElements =>
      'Remove option from multiple elements';

  @override
  String get mpCommandDescriptionRemovePoint => 'Remove point';

  @override
  String get mpCommandDescriptionRemoveScrap => 'Remove scrap';

  @override
  String get mpCommandDescriptionRemoveXTherionImageInsertConfig =>
      'Remove image';

  @override
  String get mpCommandDescriptionRenameFile => 'Rename file';

  @override
  String get mpCommandDescriptionRenameScrap => 'Rename scrap';

  @override
  String get mpCommandDescriptionRenameStation => 'Rename station';

  @override
  String get mpCommandDescriptionRenameSurvey => 'Rename survey';

  @override
  String get mpCommandDescriptionReorderImages => 'Reorder images';

  @override
  String get mpCommandDescriptionReorderScraps => 'Reorder scraps';

  @override
  String get mpCommandDescriptionReplaceTH2FileContents => 'Text edit';

  @override
  String get mpCommandDescriptionSetFileEncoding => 'Set file encoding';

  @override
  String get mpCommandDescriptionSetOptionToElement => 'Set option';

  @override
  String get mpCommandDescriptionSetOptionToElements =>
      'Set option to multiple elements';

  @override
  String get mpCommandDescriptionSimplifyBezier => 'Simplify Bézier curve';

  @override
  String get mpCommandDescriptionSimplifyLine => 'Simplify line';

  @override
  String get mpCommandDescriptionSimplifyLines => 'Simplify lines';

  @override
  String get mpCommandDescriptionSimplifyStraight => 'Simplify straight line';

  @override
  String get mpCommandDescriptionSimplifyToBezier =>
      'Simplify into Bézier curve';

  @override
  String get mpCommandDescriptionSimplifyToStraight =>
      'Simplify into straight line';

  @override
  String get mpCommandDescriptionSubstituteLineSegments =>
      'Substitute line segments';

  @override
  String get mpCommandDescriptionToggleBorderOption => 'Toggle border option';

  @override
  String get mpCommandDescriptionToggleCloseOption => 'Toggle close option';

  @override
  String get mpCommandDescriptionToggleReverseOption => 'Toggle reverse option';

  @override
  String get mpCommandDescriptionToggleSmoothOption => 'Toggle smooth option';

  @override
  String get mpCommandDescriptionToggleVisibilityOption =>
      'Toggle visibility option';

  @override
  String get mpContextInvalidValueErrorMessage => 'Both fields are mandatory';

  @override
  String get mpCopyrightInvalidMessageErrorMessage =>
      'Invalid copyright message';

  @override
  String get mpCopyrightMessageLabel => 'Copyright';

  @override
  String get mpDateIntervalEndDateHint => 'YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]]';

  @override
  String get mpDateIntervalEndDateLabel => 'End date';

  @override
  String get mpDateIntervalIntervalLabel => 'Interval';

  @override
  String get mpDateIntervalInvalidEndDateFormatErrorMessage =>
      'Invalid end date';

  @override
  String get mpDateIntervalInvalidStartDateFormatErrorMessage =>
      'Invalid start date';

  @override
  String get mpDateIntervalSingleDateLabel => 'Date';

  @override
  String get mpDateIntervalStartDateHint =>
      'YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]] or \'-\'';

  @override
  String get mpDateIntervalStartDateLabel => 'Start date';

  @override
  String get mpDateValueInvalidValueErrorMessage => 'Invalid date/interval';

  @override
  String get mpDefaultOptionsAreasTab => 'Areas';

  @override
  String get mpDefaultOptionsLinesTab => 'Lines';

  @override
  String get mpDefaultOptionsPointsTab => 'Points';

  @override
  String get mpDefaultOptionsReset => 'Reset';

  @override
  String get mpDefaultOptionsTitle => 'Default options';

  @override
  String get mpDefaultOptionsToolbarTooltip => 'Default options';

  @override
  String get mpDimensionsAboveLabel => 'Above';

  @override
  String get mpDimensionsBelowLabel => 'Below';

  @override
  String get mpDimensionsInvalidValueErrorMessage => 'Invalid dimension value';

  @override
  String get mpDistDistanceLabel => 'Distance';

  @override
  String get mpDistInvalidValueErrorMessage => 'Invalid numeric distance value';

  @override
  String get mpDoubleValueInvalidValueErrorMessage => 'Invalid numeric value';

  @override
  String get mpEditSingleLineStateStatusBarMessage => 'Editing line';

  @override
  String get mpEncodingLabel => 'Encoding';

  @override
  String get mpErrorDialogFilenameLabel => 'File';

  @override
  String get mpErrorDialogFullPathLabel => 'Full path';

  @override
  String get mpErrorReadingXVIFile => 'Error reading XVI file';

  @override
  String get mpExploredLengthLabel => 'Length';

  @override
  String get mpExtendStationLabel => 'Station';

  @override
  String get mpIDIDLabel => 'ID';

  @override
  String get mpIDInvalidValueErrorMessage =>
      'Invalid ID: must be a sequence of characters A-Z, a-z, 0-9 and _-/ (not starting with ‘-’).';

  @override
  String get mpIDMissingErrorMessage => 'ID is required';

  @override
  String get mpIDNonUniqueValueErrorMessage => 'ID must be unique';

  @override
  String get mpIntSpinBoxDecrease => 'Decrease';

  @override
  String get mpIntSpinBoxIncrease => 'Increase';

  @override
  String get mpKeyAlt => 'Alt';

  @override
  String get mpKeyCtrl => 'Ctrl';

  @override
  String get mpKeyDelete => 'Del';

  @override
  String get mpKeyEscape => 'Esc';

  @override
  String get mpKeyShift => 'Shift';

  @override
  String get mpKeySpace => 'Space';

  @override
  String get mpLSizeLabel => 'Size';

  @override
  String get mpLengthUnitCentimeter => 'centimeter';

  @override
  String get mpLengthUnitCentimeterAbbreviation => 'cm';

  @override
  String get mpLengthUnitFoot => 'feet';

  @override
  String get mpLengthUnitFootAbbreviation => 'ft';

  @override
  String get mpLengthUnitInch => 'inch';

  @override
  String get mpLengthUnitInchAbbreviation => 'in';

  @override
  String get mpLengthUnitMeter => 'meter';

  @override
  String get mpLengthUnitMeterAbbreviation => 'm';

  @override
  String get mpLengthUnitYard => 'yard';

  @override
  String get mpLengthUnitYardAbbreviation => 'yd';

  @override
  String get mpLineHeightHeightLabel => 'Height';

  @override
  String get mpLineHeightInvalidValueErrorMessage => 'Invalid line height';

  @override
  String get mpLineSegmentTypeTypesTitle => 'Line segment type';

  @override
  String get mpMainWindow => 'Main window';

  @override
  String get mpMarkTextLabel => 'Mark';

  @override
  String get mpModalBarrierSemanticsLabel => 'Modal barrier';

  @override
  String get mpMoreActionsTooltip => 'More actions';

  @override
  String get mpMoveToMainWindow => 'Move to main window';

  @override
  String get mpMoveToNewWindow => 'Move to new window';

  @override
  String get mpMoveToWindow => 'Move to window';

  @override
  String get mpMovingBezierCurveStateBarMessage => 'Moving Bézier curve';

  @override
  String mpMovingElementsStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return 'Moving $pointsAmount point(s), $linesAmount line(s), and $areaAmount area(s)';
  }

  @override
  String mpMovingEndControlPointsStateBarMessage(Object endPointsAmount) {
    return 'Moving $endPointsAmount end control points';
  }

  @override
  String get mpMovingSingleControlPointStateBarMessage =>
      'Moving control point';

  @override
  String get mpMultipleElementsClickedAllChoice => 'All';

  @override
  String get mpMultipleElementsClickedTitle => 'Multiple elements clicked';

  @override
  String get mpMultipleEndControlPointsClickedTitle =>
      'Multiple points clicked';

  @override
  String get mpMultipleEndControlPointsControlPoint1 => 'Control point 1';

  @override
  String get mpMultipleEndControlPointsControlPoint2 => 'Control point 2';

  @override
  String get mpMultipleEndControlPointsEndPoint => 'End point';

  @override
  String get mpNameStationLabel => 'Station';

  @override
  String get mpNamedScaleHuge => 'Huge';

  @override
  String get mpNamedScaleLarge => 'Large';

  @override
  String get mpNamedScaleNormal => 'Normal';

  @override
  String get mpNamedScaleSmall => 'Small';

  @override
  String get mpNamedScaleTiny => 'Tiny';

  @override
  String get mpNewScrapDialogCreateNewScrap => 'Create new scrap';

  @override
  String get mpNewScrapDialogCreateScrapIDHint => 'Enter the scrap ID';

  @override
  String get mpNewScrapDialogCreateScrapIDLabel => 'Scrap ID';

  @override
  String get mpNoTherionFound => 'No Therion found';

  @override
  String mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  ) {
    return '$pointsAmount point(s), $linesAmount line(s), and $areaAmount area(s) selected';
  }

  @override
  String get mpOptionsEditLineSegmentTypes => 'Line segments types';

  @override
  String get mpOptionsEditRenameStation => 'Rename station…';

  @override
  String get mpOptionsEditTitle => 'Options';

  @override
  String get mpPLATypeAll => 'All';

  @override
  String get mpPLATypeAreaTitle => 'Area types';

  @override
  String get mpPLATypeCurrent => 'Current';

  @override
  String get mpPLATypeDropdownSelectATypeLabel => 'Select a type';

  @override
  String get mpPLATypeLastUsed => 'Last used';

  @override
  String get mpPLATypeLineTitle => 'Line types';

  @override
  String get mpPLATypeMostUsed => 'Most used';

  @override
  String get mpPLATypeNone => 'None';

  @override
  String get mpPLATypePointTitle => 'Point types';

  @override
  String get mpPLATypeUnknownInvalid => 'Invalid type';

  @override
  String get mpPLATypeUnknownLabel => 'Type';

  @override
  String get mpPLScaleCommandOptionNamed => 'Named';

  @override
  String get mpPLScaleCommandOptionNumeric => 'Numeric';

  @override
  String get mpPLScaleNumericLabel => 'Size';

  @override
  String get mpPassageHeightCeiling => 'Ceiling';

  @override
  String get mpPassageHeightCeilingLabel => 'Ceiling';

  @override
  String get mpPassageHeightDepth => 'Depth';

  @override
  String get mpPassageHeightDepthLabel => 'Depth';

  @override
  String get mpPassageHeightDepthWarning => 'Invalid depth';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeiling =>
      'Distance floor ceiling';

  @override
  String get mpPassageHeightDistanceBetweenFloorAndCeilingLabel =>
      'Floor to ceiling';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloor =>
      'Distance to ceiling and to floor';

  @override
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloorLabel =>
      'To ceiling/to floor';

  @override
  String get mpPassageHeightFloor => 'Floor';

  @override
  String get mpPassageHeightFloorLabel => 'Floor';

  @override
  String get mpPassageHeightHeight => 'Height';

  @override
  String get mpPassageHeightHeightLabel => 'Height';

  @override
  String get mpPassageHeightHeightWarning => 'Invalid height';

  @override
  String get mpPersonNameHint =>
      '\'FirstName Surname\' or \'FirstNames/Surnames\'';

  @override
  String get mpPersonNameInvalidFormatErrorMessage => 'Invalid person name';

  @override
  String get mpPersonNameLabel => 'Name';

  @override
  String get mpPointHeightChimney => 'Chimney';

  @override
  String get mpPointHeightLengthWarning => 'Invalid length';

  @override
  String get mpPointHeightPit => 'Pit';

  @override
  String get mpPointHeightPresumedMinus => 'Minus presumed (-?)';

  @override
  String get mpPointHeightPresumedPlus => 'Plus presumed (+?)';

  @override
  String get mpPointHeightStep => 'Step';

  @override
  String get mpPointHeightValueChimneyLabel => 'Height';

  @override
  String get mpPointHeightValueChimneyObservation =>
      'Chimney height (treated as positive)';

  @override
  String get mpPointHeightValuePitLabel => 'Depth';

  @override
  String get mpPointHeightValuePitObservation =>
      'Pit depth (treated as negative)';

  @override
  String get mpPointHeightValueStepLabel => 'Height';

  @override
  String get mpPointHeightValueStepObservation =>
      'Step height (treated as positive)';

  @override
  String get mpProjectionAngleWarning => 'Invalid angle (0 <= angle < 360)';

  @override
  String get mpProjectionElevationAzimuthLabel => 'Azimuth';

  @override
  String get mpProjectionIndexLabel => 'Index (optional)';

  @override
  String get mpProjectionModeElevation => 'Elevation';

  @override
  String get mpProjectionModeExtended => 'Extended';

  @override
  String get mpProjectionModeNone => 'None';

  @override
  String get mpProjectionModePlan => 'Plan';

  @override
  String get mpSaveAllTooltip => 'Save all';

  @override
  String get mpScrapFreeText => 'Free text';

  @override
  String get mpScrapFromFile => 'From file';

  @override
  String get mpScrapLabel => 'Scrap ID';

  @override
  String get mpScrapScale11Label => 'Real';

  @override
  String get mpScrapScale1ValueLabel => 'Real to 1 point';

  @override
  String get mpScrapScale1ValueObservation => 'Real units per drawing point';

  @override
  String get mpScrapScale21Label => 'Drawing';

  @override
  String get mpScrapScale22Label => 'Real';

  @override
  String get mpScrapScale2ValueObservation => 'real units per drawing points';

  @override
  String get mpScrapScale2ValuesLabel => 'Real to points';

  @override
  String get mpScrapScale81Label => 'Draw X1';

  @override
  String get mpScrapScale82Label => 'Draw Y1';

  @override
  String get mpScrapScale83Label => 'Draw X2';

  @override
  String get mpScrapScale84Label => 'Draw Y2';

  @override
  String get mpScrapScale85Label => 'Real X1';

  @override
  String get mpScrapScale86Label => 'Real Y1';

  @override
  String get mpScrapScale87Label => 'Real X2';

  @override
  String get mpScrapScale88Label => 'Real Y2';

  @override
  String get mpScrapScale8ValueObservation =>
      'Real coordinates per drawing coordinates';

  @override
  String get mpScrapScale8ValuesLabel => 'Real to drawing coordinates';

  @override
  String get mpScrapScaleInvalidValueError => 'Invalid scale ref';

  @override
  String get mpScrapWarning => 'Scrap not set';

  @override
  String get mpSeconds => 's';

  @override
  String get mpSettingsEnumNewLineCreationMethodMapiahQuadratic =>
      'Mapiah quadratic';

  @override
  String get mpSettingsEnumNewLineCreationMethodXTherionCubicSmooth =>
      'xTherion cubic smooth';

  @override
  String get mpSettingsEnumPanMouseButtonMiddle => 'Middle button';

  @override
  String get mpSettingsEnumPanMouseButtonRight => 'Right button';

  @override
  String get mpSettingsEnumProjectTreeViewFolder => 'By folder';

  @override
  String get mpSettingsEnumProjectTreeViewProjectStructure =>
      'By project structure';

  @override
  String get mpSettingsEnumTextEditorAutocompleteAutomatic => 'Automatic';

  @override
  String mpSettingsEnumTextEditorAutocompleteManual(String shortcut) {
    return 'Only with $shortcut';
  }

  @override
  String get mpSettingsEnumTextEditorAutocompleteOff => 'Off';

  @override
  String get mpSettingsEnumVisualizationMethodMapiahPlaceholder =>
      'Mapiah placeholder';

  @override
  String get mpSettingsEnumVisualizationMethodTherionASF => 'Therion ASF';

  @override
  String get mpSettingsEnumVisualizationMethodTherionAUT => 'Therion AUT';

  @override
  String get mpSettingsEnumVisualizationMethodTherionBCRA => 'Therion BCRA';

  @override
  String get mpSettingsEnumVisualizationMethodTherionDefault =>
      'Therion (default)';

  @override
  String get mpSettingsEnumVisualizationMethodTherionNSS => 'Therion NSS';

  @override
  String get mpSettingsEnumVisualizationMethodTherionNZSS => 'Therion NZSS';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSBE => 'Therion SBE';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSKBB => 'Therion SKBB';

  @override
  String get mpSettingsEnumVisualizationMethodTherionSM => 'Therion SM';

  @override
  String get mpSettingsEnumVisualizationMethodTherionUIS => 'Therion UIS';

  @override
  String mpSettingsIntegerOutOfRange(int min, int max) {
    return 'Enter a whole number from $min to $max';
  }

  @override
  String get mpSettingsInvalidInteger => 'Invalid integer';

  @override
  String get mpSettingsInvalidNumber => 'Invalid number';

  @override
  String get mpSettingsPageHelpDialogTitle => 'Settings help';

  @override
  String get mpSettingsPageTitle => 'Settings';

  @override
  String get mpSettingsSectionMain => 'Main';

  @override
  String get mpSettingsSectionProjectTree => 'Project tree';

  @override
  String get mpSettingsSectionTH2Edit => 'TH2 edit';

  @override
  String get mpSettingsSectionTextEditor => 'Text editor';

  @override
  String get mpSettingsSectionTherion => 'Therion';

  @override
  String get mpSettingsSettingMainAutoSaveIntervalMinutes =>
      'Auto save backup interval (minutes)';

  @override
  String get mpSettingsSettingMainLocaleID => 'Language';

  @override
  String get mpSettingsSettingMainRecentProjectsCount =>
      'Recent projects/files';

  @override
  String get mpSettingsSettingMainTherionExecutablePath =>
      'Therion executable path';

  @override
  String get mpSettingsSettingMainTherionRunParameters =>
      'Therion run parameters';

  @override
  String get mpSettingsSettingProjectTreeDefaultView => 'Show project tree';

  @override
  String get mpSettingsSettingProjectTreeSidebarWidth => 'Project tree width';

  @override
  String get mpSettingsSettingTH2EditAreaPatternOpacityPercent =>
      'Area pattern opacity (%)';

  @override
  String get mpSettingsSettingTH2EditAreaSymbolUnit => 'Area symbol unit';

  @override
  String get mpSettingsSettingTH2EditEnableElementTransforms =>
      'Enable element transforms';

  @override
  String get mpSettingsSettingTH2EditEnableSnap => 'Enable snap';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForIDSet =>
      'Enable special border for ID set';

  @override
  String
  get mpSettingsSettingTH2EditEnableSpecialBorderForSlopeLineWithoutLSize =>
      'Enable special border for slope line without l-size';

  @override
  String get mpSettingsSettingTH2EditEnableSpecialBorderForVisibilityOff =>
      'Enable special border for visibility off';

  @override
  String get mpSettingsSettingTH2EditExpandScrapsOfSelectedElements =>
      'Expand scraps of selected elements in the project tree';

  @override
  String get mpSettingsSettingTH2EditKeepJunkLines => 'Keep junk lines';

  @override
  String get mpSettingsSettingTH2EditLineSymbolUnit => 'Line symbol unit';

  @override
  String get mpSettingsSettingTH2EditLineThickness => 'Line thickness';

  @override
  String get mpSettingsSettingTH2EditLoupeMagnification =>
      'Loupe magnification';

  @override
  String get mpSettingsSettingTH2EditNewLineCreationMethod =>
      'New line creation method';

  @override
  String get mpSettingsSettingTH2EditNudgeFactor => 'Nudge factor';

  @override
  String get mpSettingsSettingTH2EditOpenFilesWithWarningsInTextMode =>
      'Open files with warnings in text mode';

  @override
  String get mpSettingsSettingTH2EditPanMouseButton =>
      'Mouse button that pans the drawing';

  @override
  String get mpSettingsSettingTH2EditPointRadius => 'Point radius';

  @override
  String get mpSettingsSettingTH2EditPointSymbolUnit => 'Point symbol unit';

  @override
  String get mpSettingsSettingTH2EditSelectionTolerance =>
      'Selection tolerance';

  @override
  String get mpSettingsSettingTH2EditShowDirectionTicksOnNonSelectedLines =>
      'Show direction ticks on non-selected lines';

  @override
  String get mpSettingsSettingTH2EditShowLastUsedPLATypeButtons =>
      'Show last used PLA type buttons';

  @override
  String get mpSettingsSettingTH2EditShowLinePoints => 'Show line points';

  @override
  String get mpSettingsSettingTH2EditShowLoupe => 'Show loupe';

  @override
  String get mpSettingsSettingTH2EditSnapAngle => 'Snap angle';

  @override
  String get mpSettingsSettingTH2EditTwoFingerDragSpeed =>
      'Two-finger drag speed';

  @override
  String get mpSettingsSettingTH2EditVisualizationMethod =>
      'Visualization method';

  @override
  String get mpSettingsSettingTH2EditWriteScrapIDOnEndscrap =>
      'Write the scrap ID on endscrap';

  @override
  String get mpSettingsSettingTextEditorAutocomplete => 'Autocomplete';

  @override
  String get mpSettingsSettingTextEditorAutocompleteBlockEnds =>
      'Autocomplete adds block ends';

  @override
  String get mpSettingsSettingTextEditorFontFamily => 'Font';

  @override
  String get mpSettingsSettingTextEditorFontSize => 'Font size';

  @override
  String get mpSettingsSettingTherionDebugLog1 => 'Debug log 1';

  @override
  String get mpSettingsTextEditorFontBuiltIn => 'Noto Sans Mono (built in)';

  @override
  String get mpSettingsTextEditorFontNotFound =>
      'This font wasn\'t found; Noto Sans Mono is used instead.';

  @override
  String get mpSettingsTextEditorFontNotMonospaced =>
      'This font isn\'t monospaced; columns and indentation won\'t line up.';

  @override
  String get mpSketchAddFromFileButtonLabel => 'Add from file…';

  @override
  String get mpSketchAddLoadedImageButtonLabel => 'Add loaded image';

  @override
  String get mpSketchCoordinateInvalid => 'Invalid coordinate';

  @override
  String get mpSketchFilenameLabel => 'File name';

  @override
  String get mpSketchRemoveButtonLabel => 'Remove sketch';

  @override
  String get mpSketchTransformedImageWarning =>
      'This image is scaled or rotated in Mapiah. The scale and rotation aren\'t saved with the sketch, so Therion will use the image at its original size, from its current lower left corner.';

  @override
  String get mpSketchXLabel => 'X';

  @override
  String get mpSketchYLabel => 'Y';

  @override
  String get mpSnapLinePointTargetsLabel => 'Line point snap';

  @override
  String get mpSnapPointTargetsLabel => 'Point snap';

  @override
  String get mpSnapTargetLinePoint => 'Line points';

  @override
  String get mpSnapTargetLinePointByType => 'Line points by line type';

  @override
  String get mpSnapTargetNone => 'None';

  @override
  String get mpSnapTargetPoint => 'Points';

  @override
  String get mpSnapTargetPointByType => 'Points by type';

  @override
  String get mpSnapTargetXVIFileGridLine => 'Grid lines';

  @override
  String get mpSnapTargetXVIFileGridLineIntersection =>
      'Grid line intersections';

  @override
  String get mpSnapTargetXVIFileShot => 'Shots';

  @override
  String get mpSnapTargetXVIFileSketchLine => 'Sketch lines';

  @override
  String get mpSnapTargetXVIFileStation => 'Stations';

  @override
  String get mpSnapTargetsWindowTitle => 'Snap targets';

  @override
  String get mpSnapToInactiveScraps => 'Snap to inactive scraps';

  @override
  String get mpSnapXVIFileTargetsLabel => 'XVI file snap';

  @override
  String get mpStationNamesPrefixLabel => 'Prefix';

  @override
  String get mpStationNamesPrefixMessageEmpty => 'Prefix empty';

  @override
  String get mpStationNamesSuffixLabel => 'Suffix';

  @override
  String get mpStationNamesSuffixMessageEmpty => 'Suffix empty';

  @override
  String get mpStationTypeOptionWarning => 'Station not set';

  @override
  String get mpStationTypeSurveyInvalidWarning => 'Invalid survey';

  @override
  String get mpStationTypeSurveyLabel => 'Survey';

  @override
  String get mpStationTypeUniqueEmptyWarning => 'Station name not set';

  @override
  String get mpStationTypeUniqueInvalidWarning => 'Invalid station name';

  @override
  String get mpStationTypeUniqueLabel => 'Station name';

  @override
  String get mpStationsAddField => 'Add field';

  @override
  String get mpStationsNameEmpty => 'Station name empty';

  @override
  String get mpStationsNameLabel => 'Station';

  @override
  String mpStatusBarMessageEditLinePointOrientationLSize(
    Object orientation,
    Object forcedOrientation,
    Object lsize,
    Object forcedLSize,
  ) {
    return 'Orientation $orientation°$forcedOrientation, LSize $lsize$forcedLSize';
  }

  @override
  String get mpStatusBarMessageEditLinePointOrientationLSizeForced =>
      ' (forced)';

  @override
  String mpStatusBarMessageSingleSelectedAreaAreaBordersList(
    Object areaBordersCount,
    Object areaBordersList,
  ) {
    return ' - $areaBordersCount area border(s): $areaBordersList';
  }

  @override
  String get mpStatusBarMessageSingleSelectedAreaNoAreaBorders =>
      ' - no area borders';

  @override
  String mpStatusBarMessageSingleSelectedAreaType(Object areaType) {
    return 'Area $areaType';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementID(Object elementID) {
    return ', ID: $elementID';
  }

  @override
  String get mpStatusBarMessageSingleSelectedElementSelectedControlPoint =>
      ' - selected: control point';

  @override
  String mpStatusBarMessageSingleSelectedElementSelectedEndPoints(
    Object count,
  ) {
    return ' - selected: $count end point(s)';
  }

  @override
  String mpStatusBarMessageSingleSelectedElementSubtype(Object subtype) {
    return ', subtype $subtype';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineLineSegmentsCount(
    Object lineSegmentsCount,
    Object straightLineSegmentsCount,
    Object bezierLineSegmentsCount,
  ) {
    return ' - $lineSegmentsCount line segments ($straightLineSegmentsCount straight, $bezierLineSegmentsCount Bézier)';
  }

  @override
  String get mpStatusBarMessageSingleSelectedLineNoLineSegments =>
      ' - no line segments';

  @override
  String mpStatusBarMessageSingleSelectedLineParentArea(Object parentArea) {
    return ' - border of $parentArea';
  }

  @override
  String mpStatusBarMessageSingleSelectedLineType(Object lineType) {
    return 'Line $lineType';
  }

  @override
  String mpStatusBarMessageSingleSelectedPointType(Object pointType) {
    return 'Point $pointType';
  }

  @override
  String mpTH2FileEditPageMousePosition(Object x, Object y) {
    return 'x: $x, y: $y';
  }

  @override
  String get mpTabControllerNotFound => 'Controller not found';

  @override
  String get mpTextTextLabel => 'Text';

  @override
  String get mpTextTypeOptionWarning => 'Text not set';

  @override
  String mpTherionCannotExecuteCommand(Object commandLine) {
    return 'Error executing command: $commandLine';
  }

  @override
  String get mpTherionFailsToRun => 'Therion fails to run';

  @override
  String get mpTherionFailsToRunAdvice =>
      'Mapiah can use Therion once it runs in a terminal. A message about a missing shared library (.so or .dll) usually means Therion was built for older versions of your system\'s libraries: reinstall it, or rebuild it if you built it yourself. To use another Therion executable, set its path in Mapiah settings.';

  @override
  String mpTherionFailsToRunMessage(String executable, int exitCode) {
    return 'Mapiah found Therion at $executable, but it stops with error code $exitCode when started. Therion\'s message:';
  }

  @override
  String get mpTherionFailsToRunNoOutput => 'Therion gave no message.';

  @override
  String mpTherionRunNeedsConfigFile(Object fileName) {
    return 'Therion needs a configuration file to run. $fileName was opened without running Therion.';
  }

  @override
  String get mpTitleTextLabel => 'Title';

  @override
  String mpURLCannotOpen(String url) {
    return 'Cannot open URL: $url';
  }

  @override
  String mpURLInvalid(String url) {
    return 'Invalid URL: $url';
  }

  @override
  String mpURLOpenFailed(String url) {
    return 'Failed to open URL: $url';
  }

  @override
  String get mpUnhandledErrorException => 'Unhandled exception:';

  @override
  String get mpUnhandledErrorStackTrace => 'Stack trace:';

  @override
  String get mpUnhandledErrorTitle => 'Unhandled error';

  @override
  String get mpUnrecognizedCommandOptionTextLabel => 'Unrecognized option';

  @override
  String get mpZoomPercentageTooltip => 'Click to type a zoom percentage';

  @override
  String get multiWindowSingleWindowDialogTitle =>
      'Multiple windows not available';

  @override
  String get multiWindowSingleWindowNotice =>
      'Mapiah Multiwindow runs as a single window here: multiple windows need a Wayland session.';

  @override
  String get noCoincidingLineExtremitiesFound =>
      'No coinciding ends found between selected lines';

  @override
  String get noLinesAtCrossingsFound =>
      'No crossings found between selected lines';

  @override
  String openAnotherProjectDialogMessage(
    Object openProject,
    Object newProject,
  ) {
    return 'Mapiah has the project $openProject open. What do you want to do with $newProject?';
  }

  @override
  String get openAnotherProjectDialogNewWindow => 'Open in a new Mapiah window';

  @override
  String get openAnotherProjectDialogReplace => 'Replace the open project';

  @override
  String get openAnotherProjectDialogTitle => 'Open another project?';

  @override
  String openFilesNotFound(Object files) {
    return 'Files not found: $files';
  }

  @override
  String openNewMapiahWindowFailed(Object file) {
    return 'Couldn\'t start a new Mapiah window for $file.';
  }

  @override
  String get parsingErrors => 'Parsing errors';

  @override
  String get parsingWarnings => 'Parsing warnings';

  @override
  String projectFileLeftRenamedMessage(String oldName, String newName) {
    return '$oldName is now $newName on disk, but the project still reads the old name. Rename the file back outside Mapiah.';
  }

  @override
  String projectRedoDialogAll(int count) {
    return 'Redo in all $count files';
  }

  @override
  String get projectRedoDialogNextChange => 'Redo the next change';

  @override
  String projectRedoDialogTitle(String command) {
    return 'Redo \"$command\" in all its files?';
  }

  @override
  String projectRedoKeepsFileNameMessage(String fileName) {
    return 'Only the text of this file was redone: $fileName keeps its name on disk.';
  }

  @override
  String projectRedoOnlyHereMessage(String command, String files) {
    return '\"$command\" was redone only in this file. These files changed since, or lost their undo history: $files.';
  }

  @override
  String get projectRedoRenameFileDialogButton => 'Redo the rename';

  @override
  String projectRedoRenameFileDialogTitle(String command) {
    return 'Redo \"$command\"?';
  }

  @override
  String get projectSearchBackToTreeTooltip => 'Back to project tree';

  @override
  String get projectSearchCaseSensitiveTooltip => 'Match case';

  @override
  String get projectSearchEmptyQuery => 'Enter text to search across files.';

  @override
  String projectSearchFileMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String projectSearchMatchLocation(int line, int column) {
    return 'Line $line, column $column';
  }

  @override
  String get projectSearchNoMatches => 'No matches found.';

  @override
  String get projectSearchNoOpenTabs => 'No open text tabs to search.';

  @override
  String get projectSearchNoProject => 'Open a project to search its files.';

  @override
  String get projectSearchOpenTooltip => 'Search in files';

  @override
  String get projectSearchQueryHint => 'Search';

  @override
  String projectSearchReadFailures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be read',
      one: '1 file could not be read',
    );
    return '$_temp0.';
  }

  @override
  String get projectSearchRefreshTooltip => 'Refresh search';

  @override
  String get projectSearchReplaceAborted =>
      'Replace all was cancelled because the search results or project changed. Nothing was modified.';

  @override
  String get projectSearchReplaceAllButton => 'Replace all';

  @override
  String get projectSearchReplaceCancelButton => 'Cancel';

  @override
  String get projectSearchReplaceCompleteCloseButton => 'Close';

  @override
  String projectSearchReplaceCompleteFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files could not be saved',
      one: '1 file could not be saved',
    );
    return '$_temp0.';
  }

  @override
  String projectSearchReplaceCompleteIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were not fully saved',
      one: '1 file was not fully saved',
    );
    return '$_temp0 because newer edits or a project change intervened.';
  }

  @override
  String projectSearchReplaceCompleteMaterialized(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files with unsaved replacements were left open in editor tabs',
      one: '1 file with unsaved replacements was left open in an editor tab',
    );
    return '$_temp0 for recovery.';
  }

  @override
  String projectSearchReplaceCompleteSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files were skipped',
      one: '1 file was skipped',
    );
    return '$_temp0 because its content or project membership changed.';
  }

  @override
  String projectSearchReplaceCompleteSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount matches',
      one: '1 match',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount files',
      one: '1 file',
    );
    return 'Saved $_temp0 in $_temp1.';
  }

  @override
  String get projectSearchReplaceCompleteTitle => 'Replace all complete';

  @override
  String projectSearchReplaceConfirmBody(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount matches',
      one: '1 match',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount files',
      one: '1 file',
    );
    return 'Replace $_temp0 in $_temp1? The affected project files will be saved. To undo it, use Undo in any of these files.';
  }

  @override
  String get projectSearchReplaceConfirmButton => 'Replace all';

  @override
  String projectSearchReplaceConfirmExcluded(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount search-only matches',
      one: '1 search-only match',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount files',
      one: '1 file',
    );
    return '$_temp0 in $_temp1 will not be changed.';
  }

  @override
  String get projectSearchReplaceConfirmTitle => 'Replace all';

  @override
  String get projectSearchReplaceOnlyStandalone =>
      'All matches are in search-only files, so Replace all is unavailable.';

  @override
  String get projectSearchReplacePreflightFailed =>
      'Replace all could not start because one or more files failed pre-checks. Nothing was modified.';

  @override
  String get projectSearchReplacementHint => 'Replace';

  @override
  String get projectSearchReplacing => 'Replacing…';

  @override
  String get projectSearchScopeLabel => 'Scope';

  @override
  String get projectSearchScopeOpenTabs => 'Open text tabs';

  @override
  String get projectSearchScopeProjectFiles => 'Project files';

  @override
  String get projectSearchSearching => 'Searching…';

  @override
  String get projectSearchStandaloneIndicator => 'Search only';

  @override
  String get projectSearchStandaloneTooltip =>
      'This file is not part of the loaded project. You can open it and navigate to matches, but Replace all will not modify or save it.';

  @override
  String projectSearchSummary(int matchCount, int fileCount) {
    String _temp0 = intl.Intl.pluralLogic(
      matchCount,
      locale: localeName,
      other: '$matchCount matches',
      one: '1 match',
    );
    String _temp1 = intl.Intl.pluralLogic(
      fileCount,
      locale: localeName,
      other: '$fileCount files',
      one: '1 file',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get projectSearchTitle => 'Search in files';

  @override
  String get projectSearchToggleReplaceTooltip => 'Toggle replace';

  @override
  String get projectTreeCloseProjectTooltip => 'Close project';

  @override
  String get projectTreeCollapseSidebarTooltip => 'Collapse project tree';

  @override
  String get projectTreeCoordinateSystems => 'Coordinate systems…';

  @override
  String projectTreeCopyPaths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copy $count paths',
      one: 'Copy path',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeCreateMissingFile => 'Create file';

  @override
  String projectTreeCreateMissingFileFailed(Object path, Object error) {
    return 'Couldn\'t create $path: $error';
  }

  @override
  String get projectTreeEmptyState => 'No project open';

  @override
  String get projectTreeEquateStations => 'Equate stations…';

  @override
  String projectTreeErrorSummary(int count) {
    return 'Project errors: $count';
  }

  @override
  String projectTreeErrorSummaryLine(String file, String message) {
    return '$file: $message';
  }

  @override
  String get projectTreeExpandSidebarTooltip => 'Expand project tree';

  @override
  String get projectTreeFixStation => 'Fix station…';

  @override
  String projectTreeIncludeAlreadyIncluded(Object file) {
    return '$file is already included there.';
  }

  @override
  String get projectTreeIncludeAnyway => 'Include anyway';

  @override
  String get projectTreeIncludeExistingChooseSeveral => 'Choose several…';

  @override
  String get projectTreeIncludeExistingFileAfter =>
      'Include existing file after';

  @override
  String get projectTreeIncludeExistingFileBefore =>
      'Include existing file before';

  @override
  String get projectTreeIncludeExistingFileInside =>
      'Include existing file inside';

  @override
  String get projectTreeIncludeExistingMore => 'More…';

  @override
  String get projectTreeIncludeExistingPickerFilterHint => 'Filter';

  @override
  String projectTreeIncludeExistingPickerInclude(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Include $count files',
      one: 'Include 1 file',
      zero: 'Include',
    );
    return '$_temp0';
  }

  @override
  String get projectTreeIncludeExistingPickerSelectAll => 'Select all shown';

  @override
  String get projectTreeIncludeExistingPickerTitle => 'Include existing file';

  @override
  String projectTreeIncludeFileMissing(Object file) {
    return '$file no longer exists.';
  }

  @override
  String projectTreeIncludeIn(Object file) {
    return 'Include in $file';
  }

  @override
  String get projectTreeIncludeInMenu => 'Include in…';

  @override
  String get projectTreeIncludeNewFileAfter => 'Include new file after';

  @override
  String get projectTreeIncludeNewFileBefore => 'Include new file before';

  @override
  String get projectTreeIncludeNewFileInside => 'Include new file inside';

  @override
  String projectTreeIncludeNoDefaultPlace(Object file) {
    return '$file has no default place in the project: use Include in….';
  }

  @override
  String projectTreeIncludeScrapClashMessage(Object file, Object ids) {
    return '$file has scraps whose IDs are already used where it would be included: $ids. Therion will report an error until they are renamed. Include it anyway?';
  }

  @override
  String get projectTreeIncludeScrapClashTitle => 'Scrap IDs already used';

  @override
  String projectTreeIncludeSeveralAtDefaultPlaces(int count) {
    return 'Include $count files, each at its default place';
  }

  @override
  String projectTreeIncludeSeveralIn(int count, Object file) {
    return 'Include $count files in $file';
  }

  @override
  String projectTreeIncludeTargetSurvey(Object survey, Object file) {
    return 'survey $survey ($file)';
  }

  @override
  String get projectTreeJoin => 'Join…';

  @override
  String get projectTreeJoins => 'Joins…';

  @override
  String get projectTreeNewFileAlreadyIncluded =>
      'This file is already included here.';

  @override
  String get projectTreeNewFileChooseFolderDialogTitle =>
      'Choose where to create the file';

  @override
  String projectTreeNewFileCreateFailed(Object error) {
    return 'Couldn\'t create the file: $error';
  }

  @override
  String projectTreeNewFileDialogTitle(Object extension) {
    return 'New $extension file';
  }

  @override
  String get projectTreeNewFileExists =>
      'A file or folder with this name already exists here.';

  @override
  String get projectTreeNewFileFolderLabel => 'Folder';

  @override
  String projectTreeNewFileIncludeLine(
    Object line,
    Object file,
    int lineNumber,
  ) {
    return 'Adds \"$line\" to $file, on line $lineNumber.';
  }

  @override
  String projectTreeNewFileIncludeLineUnsaved(Object file) {
    return '$file must then be saved for Therion to read the new file.';
  }

  @override
  String get projectTreeNewFileNameLabel => 'File name';

  @override
  String get projectTreeNewFileNoPlace =>
      'There\'s no place for the include line here.';

  @override
  String get projectTreeNewFileProjectChanged =>
      'The project changed meanwhile. Try again.';

  @override
  String projectTreeNewFileScrapID(Object scrapID) {
    return 'Its scrap: $scrapID';
  }

  @override
  String get projectTreeNewFileToBeCreated => 'File to be created:';

  @override
  String get projectTreeNewProjectBrowse => 'Browse…';

  @override
  String get projectTreeNewProjectButton => 'New project';

  @override
  String get projectTreeNewProjectChooseLocationDialogTitle =>
      'Choose the project folder';

  @override
  String projectTreeNewProjectCreateFailed(Object error) {
    return 'Couldn\'t create the project: $error';
  }

  @override
  String get projectTreeNewProjectCreateFolder => 'Create folder';

  @override
  String projectTreeNewProjectCreateFolderFailed(Object error) {
    return 'Couldn\'t create the folder: $error';
  }

  @override
  String projectTreeNewProjectCreateFolderIn(Object folder) {
    return 'Inside $folder';
  }

  @override
  String get projectTreeNewProjectFilesToBeCreated => 'Files to be created:';

  @override
  String projectTreeNewProjectFolderClashes(Object files) {
    return 'The folder already has $files.';
  }

  @override
  String get projectTreeNewProjectFolderLabel => 'Project folder';

  @override
  String get projectTreeNewProjectFolderMissing => 'The folder doesn\'t exist.';

  @override
  String get projectTreeNewProjectFolderNameHelper =>
      'The folder\'s name is also the project\'s name.';

  @override
  String get projectTreeNewProjectFolderNameLabel => 'Folder name';

  @override
  String get projectTreeNewProjectFolderNameTaken =>
      'A file or folder with this name already exists here.';

  @override
  String get projectTreeNewProjectNameEmpty => 'Enter a name.';

  @override
  String get projectTreeNewProjectNameInvalidCharacters =>
      'Use only unaccented letters, digits, \"_\" and \"-\".';

  @override
  String get projectTreeNewProjectNameLabel => 'Project name';

  @override
  String get projectTreeNewProjectNameStartsWithDash =>
      'The name can\'t start with \"-\".';

  @override
  String projectTreeNewProjectNameTooLong(Object max) {
    return 'At most $max characters.';
  }

  @override
  String get projectTreeNewProjectNoFolder =>
      'No folder chosen. Choose one with Browse… or Create folder.';

  @override
  String get projectTreeNewTH2File => '.th2 file…';

  @override
  String get projectTreeNewTHFile => '.th file…';

  @override
  String get projectTreeOpenContainingFolder => 'Open containing folder';

  @override
  String projectTreeOpenContainingFolderFailed(String folder) {
    return 'The folder couldn\'t be opened: $folder';
  }

  @override
  String get projectTreeOpenFolder => 'Open folder';

  @override
  String get projectTreeOpenProjectButton => 'Open project/file';

  @override
  String get projectTreeRecentProjectNotFound => 'Not found';

  @override
  String get projectTreeRecentProjectsCaption => 'Recent projects/files';

  @override
  String get projectTreeRecentProjectsClear => 'Clear list';

  @override
  String get projectTreeRecentProjectsTooltip => 'Open recent project/file';

  @override
  String projectTreeRedoCommand(String command) {
    return 'Redo \'$command\'';
  }

  @override
  String get projectTreeRefreshProjectTooltip => 'Refresh project';

  @override
  String get projectTreeRemoveFromProject => 'Remove from project';

  @override
  String projectTreeRemoveFromProjectMessage(String file) {
    return 'Therion will no longer read $file. The file stays on disk, and its line is commented out.';
  }

  @override
  String projectTreeRemoveFromProjectMessageWithFiles(String file, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'the $count files it reads',
      one: 'the file it reads',
    );
    return 'Therion will no longer read $file, nor $_temp0. The files stay on disk, and the line is commented out.';
  }

  @override
  String get projectTreeRemoveFromProjectNoLine =>
      'This row has no include line to comment out.';

  @override
  String get projectTreeRemoveFromProjectRemove => 'Remove';

  @override
  String get projectTreeRemoveFromProjectSaveAndRemove => 'Save and remove';

  @override
  String projectTreeRemoveFromProjectStillRead(
    String file,
    String includingFile,
    int line,
  ) {
    return '$file is still read by $includingFile, line $line.';
  }

  @override
  String get projectTreeRemoveFromProjectTitle => 'Remove from the project?';

  @override
  String projectTreeRemoveFromProjectUnsaved(String files) {
    return 'Unsaved changes in $files are saved first.';
  }

  @override
  String get projectTreeRenameFile => 'Rename file…';

  @override
  String get projectTreeRenameScrap => 'Rename scrap…';

  @override
  String get projectTreeRenameStation => 'Rename station…';

  @override
  String get projectTreeRenameSurvey => 'Rename survey…';

  @override
  String get projectTreeRunTherionButton => 'Run Therion';

  @override
  String get projectTreeSearchHint => 'Filter tree';

  @override
  String get projectTreeSelectProjectDialogTitle =>
      'Select Therion project or file';

  @override
  String get projectTreeShowByFolder => 'Show project tree by folder';

  @override
  String get projectTreeShowByProjectStructure =>
      'Show project tree by project structure';

  @override
  String get projectTreeTitle => 'Project';

  @override
  String projectTreeUndoCommand(String command) {
    return 'Undo \'$command\'';
  }

  @override
  String projectTreeUnincludedHeader(int count) {
    return 'Not included in the project ($count)';
  }

  @override
  String get projectTreeUnincludedRefresh => 'Refresh';

  @override
  String get projectTreeUnincludedTooltip =>
      'Not included in the project: Therion doesn\'t read this file.';

  @override
  String get projectTreeUnincludedTruncated => 'Not every folder was searched';

  @override
  String projectUndoBlockedMessage(String files) {
    return 'No file was changed. These files changed since, or lost their undo history: $files.';
  }

  @override
  String projectUndoDialogAll(int count) {
    return 'Undo in all $count files';
  }

  @override
  String projectUndoDialogFileRename(String oldName, String newName) {
    return '$oldName is renamed to $newName on disk at once.';
  }

  @override
  String projectUndoDialogFiles(int count) {
    return 'It changed $count files:';
  }

  @override
  String get projectUndoDialogOnlyHere => 'Only in this file';

  @override
  String get projectUndoDialogPreviousChange => 'Undo the previous change';

  @override
  String projectUndoDialogTitle(String command) {
    return 'Undo \"$command\" in all its files?';
  }

  @override
  String get projectUndoDialogUnsavedFiles =>
      'These files also change, without being saved:';

  @override
  String projectUndoFileKeepsNameMessage(String fileName) {
    return '$fileName keeps its name: a file that reads it changed since, or its other name is taken.';
  }

  @override
  String projectUndoFileNotRenamedMessage(String fileName) {
    return 'Nothing was changed, because $fileName couldn\'t be renamed on disk.';
  }

  @override
  String projectUndoKeepsFileNameMessage(String fileName) {
    return 'Only the text of this file was undone: $fileName keeps its name on disk.';
  }

  @override
  String get projectUndoNotNowMessage =>
      'No file was changed, because a file was busy. Try again.';

  @override
  String projectUndoOnlyHereMessage(String command, String files) {
    return '\"$command\" was undone only in this file. These files changed since, or lost their undo history: $files.';
  }

  @override
  String get projectUndoRenameFileDialogButton => 'Undo the rename';

  @override
  String projectUndoRenameFileDialogTitle(String command) {
    return 'Undo \"$command\"?';
  }

  @override
  String get renameFileBusy =>
      'The file wasn\'t renamed, because Therion is running or a file is being read or saved. Try again afterwards.';

  @override
  String renameFileDialogTitle(String fileName) {
    return 'Rename $fileName';
  }

  @override
  String get renameFileEmptyName => 'Type a name.';

  @override
  String get renameFileInvalidName => 'A file can\'t have this name.';

  @override
  String renameFileLineNotUnderstood(String place) {
    return 'Mapiah can\'t change the line that reads the file: $place.';
  }

  @override
  String get renameFileNameTaken =>
      'This folder, or the project, already has a file or folder with this name.';

  @override
  String get renameFileNewNameLabel => 'New name';

  @override
  String renameFileNotInEncoding(String place) {
    return 'The encoding of the file that reads it can\'t write this name: $place.';
  }

  @override
  String get renameFileNotParsed =>
      'The file wasn\'t renamed, because the project couldn\'t be read with the new name.';

  @override
  String get renameFileNotRenameable =>
      'This file is no longer part of the project.';

  @override
  String renameFileNotRenamedOnDisk(String error) {
    return 'The file couldn\'t be renamed on disk: $error';
  }

  @override
  String get renameFileOtherKind =>
      'The name of a configuration file can\'t end in .th or .th2: Mapiah would take it for another kind of file.';

  @override
  String renameFileReadsAnotherFile(String place) {
    return 'With this name, Therion would read the wrong file in $place, because of the folders it searches.';
  }

  @override
  String get renameFileSameName => 'This is already the file\'s name.';

  @override
  String get renameFileUnsaved =>
      'The changed files stay unsaved. Save them: until then, the project on disk still reads the old name, and Therion won\'t find the file.';

  @override
  String get renameLookingForChanges => 'Looking for the changes…';

  @override
  String get renameScrapDialogTitle => 'Rename scrap';

  @override
  String get renameScrapEndscrapWarning =>
      'Therion doesn\'t accept this ID on endscrap, so it will be removed from there. Nothing else depends on it.';

  @override
  String get renameScrapFailed => 'The scrap couldn\'t be renamed.';

  @override
  String renameScrapIDTaken(String kind, String place) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'area': 'An area',
      'centreline': 'A centreline',
      'line': 'A line',
      'map': 'A map',
      'point': 'A point',
      'scrap': 'A scrap',
      'station': 'A station',
      'survey': 'A survey',
      'other': 'Another object',
    });
    return '$_temp0 of the same survey already has this ID: $place.';
  }

  @override
  String get renameScrapInvalidID =>
      'Therion doesn\'t accept this ID: use letters without accents, digits, _, - and /, and, after the first character, also \', *, +, comma and period.';

  @override
  String get renameScrapNewIDHelper =>
      'Only the scrap\'s own ID: it stays where it is.';

  @override
  String get renameScrapNewIDLabel => 'New ID';

  @override
  String get renameScrapNoReferences =>
      'The project\'s files don\'t have this scrap.';

  @override
  String get renameScrapSameID => 'This is already the scrap\'s ID.';

  @override
  String get renameScrapScrapLabel => 'Scrap';

  @override
  String get renameScrapUnknownScrap => 'No scrap of the project has this ID.';

  @override
  String get renameStationConfirmMerge => 'Rename anyway';

  @override
  String get renameStationDialogTitle => 'Rename station';

  @override
  String get renameStationFailed => 'The station couldn\'t be renamed.';

  @override
  String get renameStationInvalidName =>
      'Therion doesn\'t accept this name: use letters, digits, _, - and /, and, after the first character, also \', *, +, comma and period.';

  @override
  String renameStationMerges(Object station) {
    return '$station already exists: renaming makes the two one station.';
  }

  @override
  String get renameStationNewNameHelper =>
      'Without the survey: the station stays in its survey.';

  @override
  String get renameStationNewNameLabel => 'New name';

  @override
  String get renameStationNoReferences =>
      'No file of the project names this station.';

  @override
  String renameStationPrefixMismatch(Object file) {
    return '$file adds a station-names prefix or suffix this name doesn\'t have.';
  }

  @override
  String renameStationPreview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes:',
      one: '1 change:',
    );
    return '$_temp0';
  }

  @override
  String get renameStationRenameButton => 'Rename';

  @override
  String get renameStationSameName => 'This is already the station\'s name.';

  @override
  String get renameStationStationLabel => 'Station';

  @override
  String renameStationTH2NotLoaded(Object file) {
    return '$file couldn\'t be read.';
  }

  @override
  String renameStationTH2TextHasProblems(Object file) {
    return '$file is in text mode, with problems: fix them, then rename again.';
  }

  @override
  String get renameStationUnknownStation =>
      'No station of the project has this name.';

  @override
  String get renameStationUnsaved => 'The changed files stay unsaved.';

  @override
  String get renameSurveyDialogTitle => 'Rename survey';

  @override
  String get renameSurveyFailed => 'The survey couldn\'t be renamed.';

  @override
  String get renameSurveyInvalidName =>
      'Therion doesn\'t accept this name: use letters without accents, digits, _ and /, and, after the first character, also -.';

  @override
  String get renameSurveyNewNameHelper =>
      'Only the survey\'s own name: it stays where it is.';

  @override
  String get renameSurveyNoReferences =>
      'The project\'s files don\'t have this survey.';

  @override
  String get renameSurveySameName => 'This is already the survey\'s name.';

  @override
  String get renameSurveySiblingExists =>
      'Another survey in the same place already has this name.';

  @override
  String get renameSurveySurveyLabel => 'Survey';

  @override
  String get renameSurveyUnknownSurvey =>
      'No survey of the project has this name.';

  @override
  String get telemetryConsentDialogAccept => 'Yes, participate';

  @override
  String get telemetryConsentDialogBody =>
      'Mapiah can collect anonymous, aggregated usage data to help improve the app. No personal information, file contents or identifying data is ever collected or transmitted. You can change this setting at any time in Settings.';

  @override
  String get telemetryConsentDialogDecline => 'No thanks';

  @override
  String get telemetryConsentDialogLearnMore =>
      'Learn more about what is collected';

  @override
  String get telemetryConsentDialogTitle => 'Help improve Mapiah';

  @override
  String get telemetrySettingsReviewLink =>
      'Review telemetry details and consent';

  @override
  String get telemetrySettingsSectionTitle => 'Telemetry';

  @override
  String get telemetrySettingsToggleLabel => 'Share anonymous usage data';

  @override
  String get textEditorCompletionKindAreaType => 'area type';

  @override
  String get textEditorCompletionKindFile => 'file';

  @override
  String get textEditorCompletionKindFirstLinePoint => 'first point';

  @override
  String get textEditorCompletionKindFolder => 'folder';

  @override
  String get textEditorCompletionKindKeyword => 'keyword';

  @override
  String get textEditorCompletionKindLastLinePoint => 'last point';

  @override
  String get textEditorCompletionKindLayout => 'layout';

  @override
  String get textEditorCompletionKindLineId => 'line ID';

  @override
  String get textEditorCompletionKindLineMark => 'mark';

  @override
  String get textEditorCompletionKindLineType => 'line type';

  @override
  String get textEditorCompletionKindMap => 'map';

  @override
  String get textEditorCompletionKindOption => 'option';

  @override
  String get textEditorCompletionKindPointId => 'point ID';

  @override
  String get textEditorCompletionKindPointType => 'point type';

  @override
  String get textEditorCompletionKindScrap => 'scrap';

  @override
  String get textEditorCompletionKindStation => 'station';

  @override
  String get textEditorCompletionKindSurvey => 'survey';

  @override
  String get textEditorCompletionKindValue => 'value';

  @override
  String get textEditorEmptyHint => 'Empty file';

  @override
  String get textEditorFindCaseSensitiveTooltip => 'Match case';

  @override
  String get textEditorFindCloseTooltip => 'Close find bar';

  @override
  String get textEditorFindHint => 'Find';

  @override
  String textEditorFindMatchCount(int current, int total) {
    return '$current/$total';
  }

  @override
  String get textEditorFindNextTooltip => 'Next match';

  @override
  String get textEditorFindPreviousTooltip => 'Previous match';

  @override
  String get textEditorFindToggleReplaceTooltip => 'Toggle replace';

  @override
  String get textEditorFindTooltip => 'Find';

  @override
  String get textEditorRedoTooltip => 'Redo';

  @override
  String get textEditorReplaceAllButton => 'Replace all';

  @override
  String get textEditorReplaceButton => 'Replace';

  @override
  String get textEditorReplaceHint => 'Replace';

  @override
  String get textEditorRevertTooltip => 'Revert unsaved changes';

  @override
  String get textEditorSaveTooltip => 'Save file';

  @override
  String get textEditorTabLoadFailedMessage => 'Failed to load file';

  @override
  String get textEditorTabSaveAs => 'Save as';

  @override
  String get textEditorTabSaveAsDestinationCollision =>
      'This path is already open or already part of the project.';

  @override
  String get textEditorTabSaveAsDialogTitle => 'Save file as';

  @override
  String get textEditorToggleComment => 'Toggle comment';

  @override
  String get textEditorUndoTooltip => 'Undo';

  @override
  String get th2ActiveScrapCantBeHiddenTooltip =>
      'The active scrap can\'t be hidden';

  @override
  String get th2BrokenFileCopyPath => 'Copy path';

  @override
  String get th2BrokenFileDetails => 'Details';

  @override
  String get th2BrokenFileEditAsText => 'Edit as text';

  @override
  String get th2BrokenFileEditAsTextTooltip => 'Edit as text';

  @override
  String get th2BrokenFileExplanation =>
      'This file has structural or parsing errors, so Mapiah can\'t show it on the canvas. Fix it with Edit as text, or in another text editor and reload.';

  @override
  String th2BrokenFileTextInvalidEncodingMessage(
    String filename,
    String encoding,
  ) {
    return '$filename isn\'t valid $encoding text, so it can\'t be edited here. Convert it to $encoding, or add or fix its encoding line so it names the encoding the file uses, in another editor, then reload.';
  }

  @override
  String th2BrokenFileTextUnknownEncodingMessage(
    String filename,
    String encoding,
  ) {
    return 'Mapiah doesn\'t know the encoding $encoding of $filename, and the file isn\'t valid UTF-8 text, so it can\'t be edited here. Set its encoding line to the encoding it uses, in another editor, then reload.';
  }

  @override
  String th2BrokenFileTextUnreadableMessage(String filename) {
    return 'Mapiah can\'t read $filename as text.';
  }

  @override
  String th2CreateTHIDsDoneMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Created $count IDs.',
      one: 'Created 1 ID.',
    );
    return '$_temp0';
  }

  @override
  String get th2EditModeCanvasTooltip => 'Canvas';

  @override
  String get th2EditModeTextTooltip => 'Text';

  @override
  String get th2ElementTreeAddScrap => 'Add scrap';

  @override
  String get th2ElementTreeBringForward => 'Bring forward';

  @override
  String get th2ElementTreeBringToFront => 'Bring to front';

  @override
  String th2ElementTreeBrokenBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems',
      one: '1 problem',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeBrokenFile =>
      'Broken file: fix it with Edit as text, or outside Mapiah and reload';

  @override
  String get th2ElementTreeCopy => 'Copy';

  @override
  String get th2ElementTreeCreateAllTHIDs => 'Create IDs for all elements';

  @override
  String get th2ElementTreeCreateScrapTHIDs => 'Create IDs for elements';

  @override
  String get th2ElementTreeCreateTHIDs => 'Create IDs';

  @override
  String get th2ElementTreeCut => 'Cut';

  @override
  String get th2ElementTreeDelete => 'Delete';

  @override
  String th2ElementTreeDragCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elements',
      one: '1 element',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeDrawingOrderTooltip =>
      'Rows are in file order: as in Therion, the top row is drawn last (on top) and the last row is drawn first (bottom of the stack).';

  @override
  String get th2ElementTreeDuplicate => 'Duplicate';

  @override
  String get th2ElementTreeHide => 'Hide';

  @override
  String get th2ElementTreeLoadError => 'Could not load this file';

  @override
  String get th2ElementTreeLoading => 'Loading…';

  @override
  String th2ElementTreeMoreProblems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…and $count more',
      one: '…and 1 more',
    );
    return '$_temp0';
  }

  @override
  String get th2ElementTreeMoveToScrap => 'Move to scrap';

  @override
  String get th2ElementTreeOutsideProjectHeader =>
      'Open files outside the project';

  @override
  String th2ElementTreeProblemLine(int lineNumber, String detail) {
    return 'Line $lineNumber: $detail';
  }

  @override
  String get th2ElementTreeReload => 'Reload';

  @override
  String get th2ElementTreeRenameStation => 'Rename station…';

  @override
  String get th2ElementTreeScrapContainsSelection =>
      'Contains selected elements';

  @override
  String get th2ElementTreeScrapOptions => 'Options…';

  @override
  String get th2ElementTreeSendBackward => 'Send backward';

  @override
  String get th2ElementTreeSendToBack => 'Send to back';

  @override
  String get th2ElementTreeShow => 'Show';

  @override
  String th2ElementTreeWarningBadgeTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines Therion reads differently',
      one: '1 line Therion reads differently',
    );
    return '$_temp0';
  }

  @override
  String th2ElementTreeWarningLine(String sourceLine, String detail) {
    return '$sourceLine: $detail';
  }

  @override
  String get th2FileEditLoupeGripTooltip =>
      'Drag to move the loupe. Double-click to put it back in the corner.';

  @override
  String get th2FileEditPageAddArea => 'Add area';

  @override
  String th2FileEditPageAddAreaStatusBarMessage(Object type) {
    return 'Select a line to be included as border of a new $type area';
  }

  @override
  String get th2FileEditPageAddElementOptions => 'Add element';

  @override
  String get th2FileEditPageAddFreehandLine => 'Add freehand line';

  @override
  String th2FileEditPageAddFreehandLineStatusBarMessage(Object type) {
    return 'Draw a freehand $type line as a series of straight segments';
  }

  @override
  String get th2FileEditPageAddImageButton => 'Add image';

  @override
  String get th2FileEditPageAddLine => 'Add line';

  @override
  String get th2FileEditPageAddLineSegments =>
      'Add line segments between selected line segments';

  @override
  String th2FileEditPageAddLineStatusBarMessage(Object type) {
    return 'Click to add a $type line';
  }

  @override
  String th2FileEditPageAddLineToAreaStatusBarMessage(Object type) {
    return 'Select a line to be included as border of the selected $type area';
  }

  @override
  String get th2FileEditPageAddPoint => 'Add point';

  @override
  String th2FileEditPageAddPointStatusBarMessage(Object type) {
    return 'Click to add a $type point';
  }

  @override
  String get th2FileEditPageAddScrapButton => 'Add scrap';

  @override
  String get th2FileEditPageChangeImageTitle => 'Change images';

  @override
  String get th2FileEditPageChangeImageTool => 'Change image';

  @override
  String get th2FileEditPageConvertLineSegmentsToBezier =>
      'Convert line segments to Bézier';

  @override
  String get th2FileEditPageConvertLineSegmentsToStraight =>
      'Convert line segments to straight';

  @override
  String get th2FileEditPageCopyElements => 'Copy elements';

  @override
  String get th2FileEditPageCopyScrapButton => 'Copy scrap';

  @override
  String get th2FileEditPageCreateMapConnectionLines =>
      'Create map connection lines';

  @override
  String get th2FileEditPageCutElements => 'Cut elements';

  @override
  String get th2FileEditPageCutScrapButton => 'Cut scrap';

  @override
  String get th2FileEditPageDeselectAllElements => 'Deselect all elements';

  @override
  String get th2FileEditPageDeselectAllEndPoints => 'Deselect all line points';

  @override
  String get th2FileEditPageDisableImageEditModeButton => 'Stop editing image';

  @override
  String get th2FileEditPageDuplicateElements => 'Duplicate elements';

  @override
  String get th2FileEditPageDuplicateScrapButton => 'Duplicate scrap';

  @override
  String get th2FileEditPageElementRotateStatusBarMessage =>
      'Element rotate mode';

  @override
  String get th2FileEditPageEmptySelectionStatusBarMessage => 'Empty selection';

  @override
  String get th2FileEditPageEnableImageEditModeButton => 'Edit image';

  @override
  String get th2FileEditPageHelpDialogTitle => 'Drawing editor help';

  @override
  String get th2FileEditPageHideSelectedElements => 'Hide selected elements';

  @override
  String get th2FileEditPageImageGridVisibilityTooltip =>
      'Toggle grid visibility';

  @override
  String get th2FileEditPageImageMoveOverlayLabel => 'Move';

  @override
  String get th2FileEditPageImageMoveStatusBarMessage => 'Image transform mode';

  @override
  String get th2FileEditPageImageRotateOverlayLabel => 'Rotate';

  @override
  String get th2FileEditPageImageRotateStatusBarMessage => 'Image rotate mode';

  @override
  String get th2FileEditPageImageScaleOverlayLabel => 'Scale';

  @override
  String get th2FileEditPageImageScaleStatusBarMessage => 'Image scale mode';

  @override
  String get th2FileEditPageImageVisibilityTooltip => 'Toggle image visibility';

  @override
  String get th2FileEditPageInteractiveSimplifyLines =>
      'Interactive simplify lines';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesCanvasToleranceLabel =>
      'Canvas tolerance';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesDescription =>
      'Preview the selected lines while adjusting the simplification method and intensity.';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceBezier =>
      'Force Bézier curves';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesForceStraight =>
      'Force straight segments';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesIntensityLabel =>
      'Intensity';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesKeepOriginal =>
      'Keep original segment types';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesMethodLabel => 'Method';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesScreenToleranceLabel =>
      'Screen tolerance equivalent';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusAfterLabel => 'After';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBeforeLabel =>
      'Before';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusBezierLabel =>
      'Bézier';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusLabel =>
      'Segment counts';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusStraightLabel =>
      'Straight';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesStatusTotalLabel => 'Total';

  @override
  String get th2FileEditPageInteractiveSimplifyLinesTitle =>
      'Interactive simplify lines';

  @override
  String get th2FileEditPageJoinLinesAtCoincidingExtremities =>
      'Join lines at coinciding ends';

  @override
  String get th2FileEditPageLoadImageButton => 'Load image';

  @override
  String th2FileEditPageLoadingFile(Object filename) {
    return 'Loading file $filename…';
  }

  @override
  String get th2FileEditPageMergeAreas => 'Merge areas';

  @override
  String get th2FileEditPageMirrorElementsHorizontally =>
      'Mirror elements horizontally';

  @override
  String get th2FileEditPageMirrorElementsVertically =>
      'Mirror elements vertically';

  @override
  String get th2FileEditPageMirrorImageHorizontally =>
      'Mirror image horizontally';

  @override
  String get th2FileEditPageMirrorImageVertically => 'Mirror image vertically';

  @override
  String get th2FileEditPageNoRedoAvailable => 'No redo available';

  @override
  String get th2FileEditPageNoUndoAvailable => 'No undo available';

  @override
  String get th2FileEditPageNodeEditTool => 'Edit line';

  @override
  String get th2FileEditPageOpenOptionWindow => 'Open options window';

  @override
  String get th2FileEditPageOptionTool => 'Option edit';

  @override
  String get th2FileEditPagePanToOtherLineEnd => 'Pan to other end of line';

  @override
  String get th2FileEditPagePanTool => 'Pan';

  @override
  String get th2FileEditPagePasteElements => 'Paste elements';

  @override
  String th2FileEditPageRedo(Object redoDescription) {
    return 'Redo \'$redoDescription\'';
  }

  @override
  String get th2FileEditPageRemoveButton => 'Remove';

  @override
  String get th2FileEditPageRemoveImageButton => 'Remove image';

  @override
  String get th2FileEditPageRemoveScrapButton => 'Remove scrap';

  @override
  String get th2FileEditPageResetImageButton => 'Reset image transform';

  @override
  String get th2FileEditPageReverseLine => 'Reverse line';

  @override
  String get th2FileEditPageSave => 'Save';

  @override
  String get th2FileEditPageSaveAs => 'Save as';

  @override
  String get th2FileEditPageSaveAsDialogTitle => 'Save .th2 file as';

  @override
  String get th2FileEditPageSearchSelectAddToSelection => 'Add to selection';

  @override
  String get th2FileEditPageSearchSelectAll => 'All';

  @override
  String get th2FileEditPageSearchSelectAreas => 'Areas';

  @override
  String get th2FileEditPageSearchSelectButton => 'Search and select';

  @override
  String get th2FileEditPageSearchSelectByID => 'By ID';

  @override
  String get th2FileEditPageSearchSelectByLineSegmentOption =>
      'By line segment option';

  @override
  String get th2FileEditPageSearchSelectByOption => 'By option';

  @override
  String get th2FileEditPageSearchSelectBySubtype => 'By subtype';

  @override
  String get th2FileEditPageSearchSelectByType => 'By type';

  @override
  String get th2FileEditPageSearchSelectCancel => 'Cancel';

  @override
  String get th2FileEditPageSearchSelectLines => 'Lines';

  @override
  String th2FileEditPageSearchSelectMatchCount(Object count) {
    return '$count elements match';
  }

  @override
  String get th2FileEditPageSearchSelectOptionSet => 'Set';

  @override
  String get th2FileEditPageSearchSelectOptionUndefined => 'Undefined';

  @override
  String get th2FileEditPageSearchSelectOptionUnset => 'Unset';

  @override
  String get th2FileEditPageSearchSelectPoints => 'Points';

  @override
  String get th2FileEditPageSearchSelectRemoveFromSelection =>
      'Remove from selection';

  @override
  String get th2FileEditPageSearchSelectReset => 'Reset';

  @override
  String get th2FileEditPageSearchSelectSetSelection => 'Set selection';

  @override
  String get th2FileEditPageSearchSelectTitle => 'Search and select';

  @override
  String get th2FileEditPageSelectAllElements => 'Select all elements';

  @override
  String get th2FileEditPageSelectAllEndPoints => 'Select all line points';

  @override
  String get th2FileEditPageSelectTool => 'Select';

  @override
  String get th2FileEditPageSelectionWindowZoomStatusBarMessage =>
      'Drag to draw the zoom rectangle';

  @override
  String get th2FileEditPageShowAllHiddenElements => 'Show all hidden elements';

  @override
  String get th2FileEditPageSimplifyLines => 'Simplify lines';

  @override
  String get th2FileEditPageSimplifyLinesForcingBezier =>
      'Simplify lines forcing Bézier';

  @override
  String get th2FileEditPageSimplifyLinesForcingStraight =>
      'Simplify lines forcing straight';

  @override
  String get th2FileEditPageSmoothLineSegments =>
      'Toggle smooth option on line segments';

  @override
  String get th2FileEditPageSnapButton => 'Snap';

  @override
  String get th2FileEditPageSplitLineAtSelectedEndPoints =>
      'Split at selected line points';

  @override
  String get th2FileEditPageSplitLinesAtCrossings =>
      'Split selected lines at crossings';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityHideAllTooltip =>
      'Hide all grids';

  @override
  String get th2FileEditPageToggleAllGridsVisibilityShowAllTooltip =>
      'Show all grids';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityHideAllTooltip =>
      'Hide all images';

  @override
  String get th2FileEditPageToggleAllImagesVisibilityShowAllTooltip =>
      'Show all images';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityHideOthersTooltip =>
      'Hide all but active';

  @override
  String get th2FileEditPageToggleAllScrapsVisibilityShowAllTooltip =>
      'Show all scraps';

  @override
  String get th2FileEditPageToggleCloseOption =>
      'Toggle close option on selected lines';

  @override
  String get th2FileEditPageToggleDirectionTicks =>
      'Toggle direction ticks on non-selected lines';

  @override
  String get th2FileEditPageToggleLoupe => 'Toggle loupe';

  @override
  String get th2FileEditPageToggleScrapVisibilityTooltip =>
      'Toggle scrap visibility';

  @override
  String get th2FileEditPageToggleSlopeBorderOption =>
      'Toggle border option on selected slope lines';

  @override
  String get th2FileEditPageToggleSnap => 'Toggle snap';

  @override
  String get th2FileEditPageToggleVisibilityOption =>
      'Toggle visibility option on selected elements';

  @override
  String th2FileEditPageUndo(Object undoDescription) {
    return 'Undo \'$undoDescription\'';
  }

  @override
  String get th2FileEditPageZoomIn => 'Zoom in';

  @override
  String get th2FileEditPageZoomOneToOne => 'Zoom 1:1';

  @override
  String get th2FileEditPageZoomOptions => 'Zoom options';

  @override
  String get th2FileEditPageZoomOut => 'Zoom out';

  @override
  String get th2FileEditPageZoomOutFile => 'Show file';

  @override
  String get th2FileEditPageZoomOutScrap => 'Show scrap';

  @override
  String get th2FileEditPageZoomToSelection => 'Zoom to selection';

  @override
  String get th2FileEditPageZoomToSelectionWindow => 'Draw zoom rectangle';

  @override
  String get th2FilePickSVGHeightLabel => 'Height';

  @override
  String get th2FilePickSVGImportErrorTitle => 'Unable to import SVG image';

  @override
  String get th2FilePickSVGInvalidDimensionError =>
      'Enter a value greater than zero';

  @override
  String get th2FilePickSVGMissingMetadataBody =>
      'This SVG file has neither a viewBox nor width/height metadata. Enter the image width and height to continue importing it.';

  @override
  String get th2FilePickSVGMissingMetadataLabel => 'Missing metadata';

  @override
  String get th2FilePickSVGViewBoxLabel => 'viewBox';

  @override
  String get th2FilePickSVGWidthHeightLabel => 'width/height';

  @override
  String get th2FilePickSVGWidthLabel => 'Width';

  @override
  String get th2FilePickSelectImageFile => 'Select an image file';

  @override
  String get th2FileProblemInvalidBorderReference =>
      'Area border does not refer to a valid line';

  @override
  String get th2FileProblemMissingEndarea => 'Area missing endarea';

  @override
  String get th2FileProblemMissingEndline => 'Line missing endline';

  @override
  String get th2FileProblemMissingEndscrap => 'Scrap missing endscrap';

  @override
  String get th2FileProblemParseError => 'Unrecognized or invalid TH2 content';

  @override
  String get th2FileProblemPlaOutsideScrap =>
      'Point, line or area outside a scrap';

  @override
  String get th2FileProblemRepeatedID => 'This ID is already used in the file';

  @override
  String get th2FileProblemScrapInsideScrap => 'Scrap inside another scrap';

  @override
  String get th2FileProblemStrayEndscrap => 'endscrap without an open scrap';

  @override
  String get th2FilePropertiesPageClose => 'Close';

  @override
  String get th2FilePropertiesPageEncodingDescription =>
      'The character encoding used when saving the file. Changing this does not re-encode existing content; it only affects how the file is written.';

  @override
  String get th2FilePropertiesPageEncodingLabel => 'Encoding';

  @override
  String get th2FilePropertiesPageTitle => 'File properties';

  @override
  String get th2FileTabsPageCloseTabTooltip => 'Close file';

  @override
  String get th2FileTabsPagePropertiesTabTooltip => 'File properties';

  @override
  String get th2FileWarningCommentStart =>
      'Therion reads this line\'s comment differently: it starts a comment only at a # that begins a word, outside quotes and brackets.';

  @override
  String get th2FileWarningEndscrapID =>
      'Therion doesn\'t accept the ID on this endscrap: it must be the ID of its scrap, with only letters without accents, digits, _, / and -. You can also leave it out.';

  @override
  String get th2FileWarningNameCase =>
      'Therion knows commands and option names only in lowercase, so it doesn\'t know one on this line, which Mapiah reads in any case.';

  @override
  String get th2FileWarningNonAsciiSpace =>
      'Therion doesn\'t count a non-breaking space, or another non-ASCII space, as whitespace: it reads it as part of a word, so it reads this line\'s words differently.';

  @override
  String get th2FileWarningQuoteInName =>
      'Therion doesn\'t accept a double quote in a station name or scrap reference.';

  @override
  String get th2FileWarningValueCase =>
      'Therion knows the values of options like -align, -clip or smooth only in lowercase, so it rejects one on this line, which Mapiah reads in any case.';

  @override
  String th2MoveRejectedAreaBorderNotLine(String area) {
    return '$area has a border reference that is not a line';
  }

  @override
  String th2MoveRejectedAreaBorderShared(String line, String area) {
    return 'Border $line also borders $area; move every area using this border together';
  }

  @override
  String th2MoveRejectedAreaBorderWrongScrap(String line) {
    return 'Border $line is in another scrap';
  }

  @override
  String get th2MoveRejectedCrossFile =>
      'Elements can only be moved within their own file';

  @override
  String get th2MoveRejectedDrawablePlacement =>
      'Points, lines and areas must be inside a scrap';

  @override
  String get th2MoveRejectedGeneric => 'Cannot be placed here';

  @override
  String th2MoveRejectedLineBorderShared(String line, String area) {
    return '$line borders $area; move every area using this border together';
  }

  @override
  String get th2MoveRejectedMixedScrapsAndDrawables =>
      'Scraps cannot be moved together with points, lines or areas';

  @override
  String get th2MoveRejectedScrapPlacement =>
      'Scraps can only be placed among scraps';

  @override
  String th2SaveAsTargetOpenEmptiedMessage(String filename) {
    return '$filename is open in another tab, so it wasn\'t overwritten, but the file dialog emptied it and Mapiah couldn\'t restore it.';
  }

  @override
  String th2SaveAsTargetOpenMessage(String filename) {
    return '$filename is open in another tab, so it wasn\'t overwritten.';
  }

  @override
  String get th2TextCantApplyBanner =>
      'The text has problems and can\'t be applied. Fix the marked lines, or discard the text changes.';

  @override
  String get th2TextDiagnosticAddedEnding =>
      'A line break will be added at the end of this line';

  @override
  String th2TextDiagnosticAddedLine(String text) {
    return 'Text will be added near this line:\n$text';
  }

  @override
  String get th2TextDiagnosticGenericRewrite =>
      'This text will be written differently';

  @override
  String th2TextDiagnosticMovedSetting(int line) {
    return 'This setting will be moved to line $line';
  }

  @override
  String get th2TextDiagnosticRemovedBorderOfShortLine =>
      'This area border refers to a removed line and will be removed';

  @override
  String get th2TextDiagnosticRemovedDuplicateLinePoint =>
      'This duplicate line point will be removed';

  @override
  String get th2TextDiagnosticRemovedEmptyArea =>
      'This area has no border and will be removed';

  @override
  String get th2TextDiagnosticRemovedShortLine =>
      'This line has fewer than two points and will be removed';

  @override
  String get th2TextDiagnosticRewrittenLine => 'This line will be rewritten';

  @override
  String th2TextDiagnosticUnencodableCharacter(String encoding) {
    return 'Character not representable in the $encoding encoding';
  }

  @override
  String get th2TextDiagnosticUnreadableText => 'The text could not be read';

  @override
  String get th2TextDiagnosticUnsupportedLineEnding =>
      'Unsupported line ending: a carriage return without a line feed';

  @override
  String get th2TextDiagnosticValidationFailed =>
      'The text could not be checked';

  @override
  String get th2TextDiscardChangesButton => 'Discard text changes';

  @override
  String get th2TextEditorDiscardTooltip => 'Discard text changes';

  @override
  String get th2TextEditorReopenFailedMessage =>
      'The text editor couldn\'t be reopened, so Mapiah returned to the canvas. Nothing was lost; press F2 to edit the text again.';

  @override
  String get th2TextKeepEditingButton => 'Keep editing';

  @override
  String get th2TextLeaveBrokenFileTooltip => 'Leave text mode';

  @override
  String get th2TextShownByHistoryMessage =>
      'This step of the text has errors, so Mapiah shows the text instead of the drawing. Keep undoing or redoing: the drawing comes back as soon as the text has no errors.';

  @override
  String get th2TextUnsupportedLineEndingMessage =>
      'This file contains a carriage return without a line feed, which the text editor doesn\'t support.';

  @override
  String get thAreaBedrock => 'Bedrock';

  @override
  String get thAreaBlocks => 'Blocks';

  @override
  String get thAreaClay => 'Clay';

  @override
  String get thAreaDebris => 'Debris';

  @override
  String get thAreaFlowstone => 'Flowstone';

  @override
  String get thAreaIce => 'Ice';

  @override
  String get thAreaMoonmilk => 'Moonmilk';

  @override
  String get thAreaMudcrack => 'Mudcrack';

  @override
  String get thAreaPebbles => 'Pebbles';

  @override
  String get thAreaPillar => 'Pillar';

  @override
  String get thAreaPillarWithCurtains => 'Pillar with curtains';

  @override
  String get thAreaPillars => 'Pillars';

  @override
  String get thAreaPillarsWithCurtains => 'Pillars with curtains';

  @override
  String get thAreaSand => 'Sand';

  @override
  String get thAreaSnow => 'Snow';

  @override
  String get thAreaStalactite => 'Stalactite';

  @override
  String get thAreaStalactiteStalagmite => 'Stalactite-stalagmite';

  @override
  String get thAreaStalagmite => 'Stalagmite';

  @override
  String get thAreaSump => 'Sump';

  @override
  String get thAreaU => 'User';

  @override
  String get thAreaUnknown => 'Unknown';

  @override
  String get thAreaWater => 'Water';

  @override
  String get thCommandOptionAdjust => 'Adjust';

  @override
  String get thCommandOptionAlign => 'Align';

  @override
  String get thCommandOptionAltitude => 'Altitude';

  @override
  String get thCommandOptionAltitudeFix => 'Fix';

  @override
  String get thCommandOptionAltitudeValue => 'Altitude';

  @override
  String get thCommandOptionAnchors => 'Anchors';

  @override
  String get thCommandOptionAttr => 'Attribute (custom)';

  @override
  String get thCommandOptionAuthor => 'Author';

  @override
  String get thCommandOptionBorder => 'Border';

  @override
  String get thCommandOptionCS => 'Coordinate system';

  @override
  String get thCommandOptionClip => 'Clip';

  @override
  String get thCommandOptionClose => 'Close';

  @override
  String get thCommandOptionContext => 'Context';

  @override
  String get thCommandOptionCopyright => 'Copyright';

  @override
  String get thCommandOptionDateValue => 'Date';

  @override
  String get thCommandOptionDimensionsValue => 'Dimensions';

  @override
  String get thCommandOptionDist => 'Distance';

  @override
  String get thCommandOptionExplored => 'Explored';

  @override
  String get thCommandOptionExtend => 'Extend';

  @override
  String get thCommandOptionFlip => 'Flip';

  @override
  String get thCommandOptionFrom => 'From';

  @override
  String get thCommandOptionHead => 'Head';

  @override
  String get thCommandOptionId => 'ID';

  @override
  String get thCommandOptionLSize => 'L-size';

  @override
  String get thCommandOptionLengthUnit => 'Unit';

  @override
  String get thCommandOptionLineDirection => 'Direction';

  @override
  String get thCommandOptionLineGradient => 'Gradient';

  @override
  String get thCommandOptionLineHeight => 'Height';

  @override
  String get thCommandOptionLinePointDirection => 'Direction';

  @override
  String get thCommandOptionLinePointGradient => 'Gradient';

  @override
  String get thCommandOptionMark => 'Mark';

  @override
  String get thCommandOptionName => 'Station';

  @override
  String get thCommandOptionOrientation => 'Orientation';

  @override
  String get thCommandOptionOutline => 'Outline';

  @override
  String get thCommandOptionPLScale => 'Scale';

  @override
  String get thCommandOptionPassageHeightValue => 'Passage height';

  @override
  String get thCommandOptionPlace => 'Place';

  @override
  String get thCommandOptionPointHeightValue => 'Height';

  @override
  String get thCommandOptionProjection => 'Projection';

  @override
  String get thCommandOptionRebelays => 'Rebelays';

  @override
  String get thCommandOptionReverse => 'Reverse';

  @override
  String get thCommandOptionScrap => 'Scrap';

  @override
  String get thCommandOptionScrapScale => 'Scale';

  @override
  String get thCommandOptionSketch => 'Sketch';

  @override
  String get thCommandOptionSmooth => 'Smooth';

  @override
  String get thCommandOptionStationNames => 'Station names';

  @override
  String get thCommandOptionStations => 'Stations';

  @override
  String get thCommandOptionSubtype => 'Subtype';

  @override
  String get thCommandOptionText => 'Text';

  @override
  String get thCommandOptionTitle => 'Title';

  @override
  String get thCommandOptionUnrecognized => 'Unrecognized command option';

  @override
  String get thCommandOptionVisibility => 'Visibility';

  @override
  String get thCommandOptionWalls => 'Walls';

  @override
  String get thElementArea => 'Area';

  @override
  String get thElementAreaBorderTHID => 'Area border ID';

  @override
  String get thElementBezierCurveLineSegment => 'Bézier curve line segment';

  @override
  String get thElementComment => 'Comment';

  @override
  String get thElementEmptyLine => 'Empty line';

  @override
  String get thElementEncoding => 'Encoding';

  @override
  String get thElementEndArea => 'End area';

  @override
  String get thElementEndComment => 'End comment';

  @override
  String get thElementEndLine => 'End line';

  @override
  String get thElementEndScrap => 'End scrap';

  @override
  String get thElementJoin => 'Join';

  @override
  String get thElementLine => 'Line';

  @override
  String get thElementLineSegment => 'Line segment';

  @override
  String get thElementMultilineComment => 'Multiline comment';

  @override
  String get thElementMultilineCommentContent => 'Multiline comment content';

  @override
  String get thElementPoint => 'Point';

  @override
  String get thElementScrap => 'Scrap';

  @override
  String get thElementStraightLineSegment => 'Straight line segment';

  @override
  String get thElementUnrecognized => 'Unrecognized ';

  @override
  String get thElementXTherionConfig => 'XTherion config';

  @override
  String get thLineAbyssEntrance => 'Abyss entrance';

  @override
  String get thLineArrow => 'Arrow';

  @override
  String get thLineBorder => 'Border';

  @override
  String get thLineCeilingMeander => 'Ceiling meander';

  @override
  String get thLineCeilingStep => 'Ceiling step';

  @override
  String get thLineChimney => 'Chimney';

  @override
  String get thLineContour => 'Contour';

  @override
  String get thLineDripline => 'Dripline';

  @override
  String get thLineFault => 'Fault';

  @override
  String get thLineFixedLadder => 'Fixed ladder';

  @override
  String get thLineFloorMeander => 'Floor meander';

  @override
  String get thLineFloorStep => 'Floor step';

  @override
  String get thLineFlowstone => 'Flowstone';

  @override
  String get thLineGradient => 'Gradient';

  @override
  String get thLineHandrail => 'Handrail';

  @override
  String get thLineJoint => 'Joint';

  @override
  String get thLineLabel => 'Label';

  @override
  String get thLineLowCeiling => 'Low ceiling';

  @override
  String get thLineMapConnection => 'Map connection';

  @override
  String get thLineMoonmilk => 'Moonmilk';

  @override
  String get thLineOverhang => 'Overhang';

  @override
  String get thLinePit => 'Pit';

  @override
  String get thLinePitChimney => 'Pit chimney';

  @override
  String get thLinePitch => 'Pitch';

  @override
  String get thLineRimstoneDam => 'Rimstone dam';

  @override
  String get thLineRimstonePool => 'Rimstone pool';

  @override
  String get thLineRockBorder => 'Rock border';

  @override
  String get thLineRockEdge => 'Rock edge';

  @override
  String get thLineRope => 'Rope';

  @override
  String get thLineRopeLadder => 'Rope ladder';

  @override
  String get thLineSection => 'Section';

  @override
  String get thLineSlope => 'Slope';

  @override
  String get thLineSteps => 'Steps';

  @override
  String get thLineSurvey => 'Survey';

  @override
  String get thLineU => 'User';

  @override
  String get thLineUnknown => 'Unknown';

  @override
  String get thLineViaFerrata => 'Via ferrata';

  @override
  String get thLineWalkWay => 'Walkway';

  @override
  String get thLineWall => 'Wall';

  @override
  String get thLineWaterFlow => 'Water flow';

  @override
  String get thMultipleChoiceAdjustHorizontal => 'Horizontal';

  @override
  String get thMultipleChoiceAdjustVertical => 'Vertical';

  @override
  String get thMultipleChoiceAlignBottom => 'Bottom';

  @override
  String get thMultipleChoiceAlignBottomLeft => 'Bottom left';

  @override
  String get thMultipleChoiceAlignBottomRight => 'Bottom right';

  @override
  String get thMultipleChoiceAlignCenter => 'Center';

  @override
  String get thMultipleChoiceAlignLeft => 'Left';

  @override
  String get thMultipleChoiceAlignRight => 'Right';

  @override
  String get thMultipleChoiceAlignTop => 'Top';

  @override
  String get thMultipleChoiceAlignTopLeft => 'Top left';

  @override
  String get thMultipleChoiceAlignTopRight => 'Top right';

  @override
  String get thMultipleChoiceArrowPositionBegin => 'Begin';

  @override
  String get thMultipleChoiceArrowPositionBoth => 'Both';

  @override
  String get thMultipleChoiceArrowPositionEnd => 'End';

  @override
  String get thMultipleChoiceFlipNone => 'None';

  @override
  String get thMultipleChoiceLinePointGradientPoint => 'Point';

  @override
  String get thMultipleChoiceOnOffAutoAuto => 'Auto';

  @override
  String get thMultipleChoiceOnOffOff => 'Off';

  @override
  String get thMultipleChoiceOnOffOn => 'On';

  @override
  String get thMultipleChoiceOutlineIn => 'In';

  @override
  String get thMultipleChoiceOutlineOut => 'Out';

  @override
  String get thMultipleChoicePlaceDefault => 'Default';

  @override
  String get thPointAirDraught => 'Air draught';

  @override
  String get thPointAltar => 'Altar';

  @override
  String get thPointAltitude => 'Altitude';

  @override
  String get thPointAnastomosis => 'Anastomosis';

  @override
  String get thPointAnchor => 'Anchor';

  @override
  String get thPointAragonite => 'Aragonite';

  @override
  String get thPointArcheoExcavation => 'Archeo excavation';

  @override
  String get thPointArcheoMaterial => 'Archeo material';

  @override
  String get thPointAudio => 'Audio';

  @override
  String get thPointBat => 'Bat';

  @override
  String get thPointBedrock => 'Bedrock';

  @override
  String get thPointBlocks => 'Blocks';

  @override
  String get thPointBones => 'Bones';

  @override
  String get thPointBorehole => 'Borehole';

  @override
  String get thPointBreakdownChoke => 'Breakdown choke';

  @override
  String get thPointBridge => 'Bridge';

  @override
  String get thPointCamp => 'Camp';

  @override
  String get thPointCavePearl => 'Cave pearl';

  @override
  String get thPointClay => 'Clay';

  @override
  String get thPointClayChoke => 'Clay choke';

  @override
  String get thPointClayTree => 'Clay tree';

  @override
  String get thPointContinuation => 'Continuation';

  @override
  String get thPointCrystal => 'Crystal';

  @override
  String get thPointCurtain => 'Curtain';

  @override
  String get thPointCurtains => 'Curtains';

  @override
  String get thPointDanger => 'Danger';

  @override
  String get thPointDate => 'Date';

  @override
  String get thPointDebris => 'Debris';

  @override
  String get thPointDig => 'Dig';

  @override
  String get thPointDimensions => 'Dimensions';

  @override
  String get thPointDiscPillar => 'Disc pillar';

  @override
  String get thPointDiscPillars => 'Disc pillars';

  @override
  String get thPointDiscStalactite => 'Disc stalactite';

  @override
  String get thPointDiscStalactites => 'Disc stalactites';

  @override
  String get thPointDiscStalagmite => 'Disc stalagmite';

  @override
  String get thPointDiscStalagmites => 'Disc stalagmites';

  @override
  String get thPointDisk => 'Disk';

  @override
  String get thPointElectricLight => 'Electric light';

  @override
  String get thPointEntrance => 'Entrance';

  @override
  String get thPointExVoto => 'Ex voto';

  @override
  String get thPointExtra => 'Extra';

  @override
  String get thPointFixedLadder => 'Fixed ladder';

  @override
  String get thPointFlowstone => 'Flowstone';

  @override
  String get thPointFlowstoneChoke => 'Flowstone choke';

  @override
  String get thPointFlute => 'Flute';

  @override
  String get thPointGate => 'Gate';

  @override
  String get thPointGradient => 'Gradient';

  @override
  String get thPointGuano => 'Guano';

  @override
  String get thPointGypsum => 'Gypsum';

  @override
  String get thPointGypsumFlower => 'Gypsum flower';

  @override
  String get thPointHandrail => 'Handrail';

  @override
  String get thPointHeight => 'Height';

  @override
  String get thPointHelictite => 'Helictite';

  @override
  String get thPointHelictites => 'Helictites';

  @override
  String get thPointHumanBones => 'Human bones';

  @override
  String get thPointIce => 'Ice';

  @override
  String get thPointIcePillar => 'Ice pillar';

  @override
  String get thPointIceStalactite => 'Ice stalactite';

  @override
  String get thPointIceStalagmite => 'Ice stalagmite';

  @override
  String get thPointKarren => 'Karren';

  @override
  String get thPointLabel => 'Label';

  @override
  String get thPointLowEnd => 'Low end';

  @override
  String get thPointMapConnection => 'Map connection';

  @override
  String get thPointMasonry => 'Masonry';

  @override
  String get thPointMoonmilk => 'Moonmilk';

  @override
  String get thPointMud => 'Mud';

  @override
  String get thPointMudcrack => 'Mudcrack';

  @override
  String get thPointNameplate => 'Name plate';

  @override
  String get thPointNarrowEnd => 'Narrow end';

  @override
  String get thPointNoEquipment => 'No equipment';

  @override
  String get thPointNoWheelchair => 'No wheelchair';

  @override
  String get thPointPaleoMaterial => 'Paleo material';

  @override
  String get thPointPassageHeight => 'Passage height';

  @override
  String get thPointPebbles => 'Pebbles';

  @override
  String get thPointPendant => 'Pendant';

  @override
  String get thPointPhoto => 'Photo';

  @override
  String get thPointPillar => 'Pillar';

  @override
  String get thPointPillarWithCurtains => 'Pillar with curtains';

  @override
  String get thPointPillars => 'Pillars';

  @override
  String get thPointPillarsWithCurtains => 'Pillars with curtains';

  @override
  String get thPointPopcorn => 'Popcorn';

  @override
  String get thPointRaft => 'Raft';

  @override
  String get thPointRaftCone => 'Raft cone';

  @override
  String get thPointRemark => 'Remark';

  @override
  String get thPointRimstoneDam => 'Rimstone dam';

  @override
  String get thPointRimstonePool => 'Rimstone pool';

  @override
  String get thPointRoot => 'Root';

  @override
  String get thPointRope => 'Rope';

  @override
  String get thPointRopeLadder => 'Rope ladder';

  @override
  String get thPointSand => 'Sand';

  @override
  String get thPointScallop => 'Scallop';

  @override
  String get thPointSection => 'Section';

  @override
  String get thPointSeedGermination => 'Seed germination';

  @override
  String get thPointSink => 'Sink';

  @override
  String get thPointSnow => 'Snow';

  @override
  String get thPointSodaStraw => 'Soda straw';

  @override
  String get thPointSpring => 'Spring';

  @override
  String get thPointStalactite => 'Stalactite';

  @override
  String get thPointStalactiteStalagmite => 'Stalactite stalagmite';

  @override
  String get thPointStalactites => 'Stalactites';

  @override
  String get thPointStalactitesStalagmites => 'Stalactites stalagmites';

  @override
  String get thPointStalagmite => 'Stalagmite';

  @override
  String get thPointStalagmites => 'Stalagmites';

  @override
  String get thPointStation => 'Station';

  @override
  String get thPointStationName => 'Station name';

  @override
  String get thPointSteps => 'Steps';

  @override
  String get thPointTraverse => 'Traverse';

  @override
  String get thPointTreeTrunk => 'Tree trunk';

  @override
  String get thPointU => 'User';

  @override
  String get thPointUnknown => 'Unknown';

  @override
  String get thPointVegetableDebris => 'Vegetable debris';

  @override
  String get thPointViaFerrata => 'Via ferrata';

  @override
  String get thPointVolcano => 'Volcano';

  @override
  String get thPointWalkway => 'Walkway';

  @override
  String get thPointWallCalcite => 'Wall calcite';

  @override
  String get thPointWater => 'Water';

  @override
  String get thPointWaterDrip => 'Water drip';

  @override
  String get thPointWaterFlow => 'Water flow';

  @override
  String get thPointWheelchair => 'Wheelchair';

  @override
  String thProjectOpenFailed(Object error) {
    return 'Failed to open project: $error';
  }

  @override
  String thProjectParseCommandCase(String command, String lowercase) {
    return 'Therion knows commands only in lowercase, so it doesn\'t know \"$command\" and stops with an error on this line. Mapiah reads it as \"$lowercase\".';
  }

  @override
  String thProjectParseCycleDetected(String fileName) {
    return 'Cycle detected: \"$fileName\" is already loaded.';
  }

  @override
  String thProjectParseExtraArguments(String command, String argument) {
    return '\"$argument\" is one argument too many for \"$command\", so Therion stops with an error on this line, reading it as an unknown option.';
  }

  @override
  String thProjectParseFileNotFound(String path) {
    return 'File not found: $path';
  }

  @override
  String thProjectParseImportFileNotFound(String path) {
    return 'Import file not found: $path';
  }

  @override
  String thProjectParseInvalidEncoding(String encoding) {
    return 'File is not valid $encoding text. Its invalid bytes are shown as placeholder characters and saved unchanged. Add an \"encoding\" line declaring its actual encoding.';
  }

  @override
  String thProjectParseMissingArguments(String command, String count) {
    return '\"$command\" doesn\'t have the arguments Therion requires (at least $count), so Therion stops with an error on this line.';
  }

  @override
  String thProjectParsePathEndsInNonAscii(String path) {
    return 'Path \"$path\" ends its line in a non-ASCII character. Therion drops it on x86-64 Linux, Windows and macOS but keeps it on ARM Linux, so the path names a different file depending on where Therion runs. Put the path in quotes, or a comment after it.';
  }

  @override
  String thProjectParseSyntaxError(String line, String detail) {
    return 'Syntax error at line $line: $detail';
  }

  @override
  String thProjectParseWrongArgumentCount(String command) {
    return '\"$command\" isn\'t followed by the one file name Therion expects, so Therion stops with an error on this line.';
  }

  @override
  String thProjectReloadFailed(Object error) {
    return 'Failed to reload project: $error';
  }

  @override
  String thProjectSaveAsFailed(Object path, Object destination, Object error) {
    return 'Failed to save $path as $destination: $error';
  }

  @override
  String thProjectSaveFailed(Object path, Object error) {
    return 'Failed to save $path: $error';
  }

  @override
  String get thProjectTreeDirtyDotTooltip => 'Unsaved changes';

  @override
  String thProjectTreeErrorDotLine(int lineNumber, String detail) {
    return 'Line $lineNumber: $detail';
  }

  @override
  String thProjectTreeErrorDotMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '…and $count more',
      one: '…and 1 more',
    );
    return '$_temp0';
  }

  @override
  String thProjectTreeErrorDotTooltip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems',
      one: '1 problem',
    );
    return '$_temp0';
  }

  @override
  String get thProjectTreeMissingFileCreateHint =>
      'To create it, right-click its row in the project tree and choose \"Create file\".';

  @override
  String thProjectTreeMissingFileMessage(
    String path,
    String includingFile,
    int line,
  ) {
    return '$path doesn\'t exist. $includingFile names it on line $line.';
  }

  @override
  String thProjectTreeMissingRootMessage(String path) {
    return '$path doesn\'t exist.';
  }

  @override
  String get thProjection => 'Projection';

  @override
  String get thSubtypeEmpty => 'Subtype empty';

  @override
  String get thSubtypeLabel => 'Subtype';

  @override
  String get thSubtypeLineBorderInvisible => 'Invisible';

  @override
  String get thSubtypeLineBorderPresumed => 'Presumed';

  @override
  String get thSubtypeLineBorderTemporary => 'Temporary';

  @override
  String get thSubtypeLineBorderVisible => 'Visible';

  @override
  String get thSubtypeLineSurveyCave => 'Cave';

  @override
  String get thSubtypeLineSurveySurface => 'Surface';

  @override
  String get thSubtypeLineWallBedrock => 'Bedrock';

  @override
  String get thSubtypeLineWallBlocks => 'Blocks';

  @override
  String get thSubtypeLineWallClay => 'Clay';

  @override
  String get thSubtypeLineWallDebris => 'Debris';

  @override
  String get thSubtypeLineWallFlowstone => 'Flowstone';

  @override
  String get thSubtypeLineWallIce => 'Ice';

  @override
  String get thSubtypeLineWallInvisible => 'Invisible';

  @override
  String get thSubtypeLineWallMoonmilk => 'Moonmilk';

  @override
  String get thSubtypeLineWallOverlying => 'Overlying';

  @override
  String get thSubtypeLineWallPebbles => 'Pebbles';

  @override
  String get thSubtypeLineWallPit => 'Pit';

  @override
  String get thSubtypeLineWallPresumed => 'Presumed';

  @override
  String get thSubtypeLineWallSand => 'Sand';

  @override
  String get thSubtypeLineWallUnderlying => 'Underlying';

  @override
  String get thSubtypeLineWallUnsurveyed => 'Unsurveyed';

  @override
  String get thSubtypeLineWaterFlowConjectural => 'Conjectural';

  @override
  String get thSubtypeLineWaterFlowIntermittent => 'Intermittent';

  @override
  String get thSubtypeLineWaterFlowPermanent => 'Permanent';

  @override
  String get thSubtypePointAirDraughtSummer => 'Summer';

  @override
  String get thSubtypePointAirDraughtUndefined => 'Undefined';

  @override
  String get thSubtypePointAirDraughtWinter => 'Winter';

  @override
  String get thSubtypePointStationFixed => 'Fixed';

  @override
  String get thSubtypePointStationNatural => 'Natural';

  @override
  String get thSubtypePointStationPainted => 'Painted';

  @override
  String get thSubtypePointStationTemporary => 'Temporary';

  @override
  String get thSubtypePointWaterFlowIntermittent => 'Intermittent';

  @override
  String get thSubtypePointWaterFlowPaleo => 'Paleo';

  @override
  String get thSubtypePointWaterFlowPermanent => 'Permanent';

  @override
  String get unsavedChangesDialogDontSave => 'Don\'t save';

  @override
  String get unsavedChangesDialogMessage =>
      'Your changes will be lost if you don\'t save them.';

  @override
  String get unsavedChangesDialogSaveAll => 'Save all';

  @override
  String unsavedChangesDialogTitle(Object fileName) {
    return 'Save changes to \"$fileName\"?';
  }

  @override
  String unsavedChangesSaveFailedMessage(Object fileName) {
    return 'Couldn\'t save \"$fileName\". Its changes are kept, and nothing was closed or reloaded.';
  }

  @override
  String updateAvailableBody(
    Object currentVersion,
    Object latestVersion,
    Object tagName,
    Object releaseUrl,
  ) {
    return 'A newer version is available.\n\nCurrent: $currentVersion\nLatest: $latestVersion ($tagName)\n\nDownload: $releaseUrl';
  }

  @override
  String updateAvailableInstalledVersionAge(int commitCount, int dayCount) {
    String _temp0 = intl.Intl.pluralLogic(
      commitCount,
      locale: localeName,
      other: '$commitCount commits',
      one: '1 commit',
    );
    String _temp1 = intl.Intl.pluralLogic(
      dayCount,
      locale: localeName,
      other: '$dayCount days',
      one: '1 day',
    );
    return 'Installed version is $_temp0 and $_temp1 behind the latest release.';
  }

  @override
  String get updateAvailableTitle => 'Update available';

  @override
  String updateAvailableTitleWithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count newer Mapiah versions available',
      one: '1 newer Mapiah version available',
    );
    return '$_temp0';
  }

  @override
  String updateCheckFailedHttpStatusBody(Object statusCode) {
    return 'Update server returned HTTP $statusCode.';
  }

  @override
  String get updateCheckFailedNoAnswerBody =>
      'Unable to check for updates because the server did not respond. Do you have an internet connection?';

  @override
  String get updateCheckFailedParsingBody =>
      'Unable to read the latest version from the update server.';

  @override
  String updateCheckFailedParsingWithTagBody(Object tagName) {
    return 'Unable to parse the latest version tag: $tagName';
  }

  @override
  String get updateCheckFailedTitle => 'Update check failed';
}
