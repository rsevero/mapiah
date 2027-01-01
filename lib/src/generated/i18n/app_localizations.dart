import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'i18n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('pt'),
  ];

  /// The Flutter build mode in the About dialog: debug, profile or release, Flutter's own names, not translated. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Build mode: {buildMode}'**
  String aboutMapiahDialogBuildMode(Object buildMode);

  /// The label for the changelog section in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Changelog'**
  String get aboutMapiahDialogChangelog;

  /// The versions of Flutter and Dart that compiled this build, in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Compiled with Flutter {flutterVersion} and Dart {dartVersion}'**
  String aboutMapiahDialogCompiledWith(
    Object flutterVersion,
    Object dartVersion,
  );

  /// Heading of the development build information in the About dialog of builds that aren't exactly a release: any build mode, from a commit without a release tag or with uncommitted changes. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Development build'**
  String get aboutMapiahDialogDevelopmentBuild;

  /// The git branch a build that isn't exactly a release was made from, in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Branch {branch}'**
  String aboutMapiahDialogDevelopmentBuildBranch(Object branch);

  /// The git commit a development build was made from, and its date and time, in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Commit {commitId} of {commitDateTime}'**
  String aboutMapiahDialogDevelopmentBuildCommit(
    Object commitId,
    Object commitDateTime,
  );

  /// The latest release a development build is based on, such as v1.5.0, in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Based on release {release}'**
  String aboutMapiahDialogDevelopmentBuildLatestRelease(Object release);

  /// Shown in the About dialog of a development build made from a checkout with uncommitted changes. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'With uncommitted changes'**
  String get aboutMapiahDialogDevelopmentBuildUncommittedChanges;

  /// The label for the license section in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get aboutMapiahDialogLicense;

  /// The version of Mapiah for the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutMapiahDialogMapiahVersion(Object version);

  /// Part of the platform line of the About dialog, after the platform and package names: Mapiah can show more than one window. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'multiple windows'**
  String get aboutMapiahDialogMultipleWindows;

  /// Part of the platform line of the About dialog, after Windows: this build came with Mapiah's Windows installer. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'installer'**
  String get aboutMapiahDialogPackageWindowsInstaller;

  /// The platform line of the About dialog: the platform, such as Linux or Web (WebAssembly), the package, such as AppImage, and the window mode, separated by commas. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Platform: {platform}'**
  String aboutMapiahDialogPlatform(Object platform);

  /// The release name and URL to show in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'The {releaseName} release ({releaseUrl})'**
  String aboutMapiahDialogRelease(Object releaseName, Object releaseUrl);

  /// Release name without URL for the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'The {releaseName} release'**
  String aboutMapiahDialogReleaseNoUrl(Object releaseName);

  /// Label for the release URL link in the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Release page'**
  String get aboutMapiahDialogReleaseUrlLabel;

  /// Part of the platform line of the About dialog, after the platform and package names: Mapiah shows a single window. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'single window'**
  String get aboutMapiahDialogSingleWindow;

  /// The title for the About dialog. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'About Mapiah'**
  String get aboutMapiahDialogWindowTitle;

  /// The title of the application, and of its window with no file tab active. Used on: MapiahApp.build, MPWindowTitleAux.titleFor
  ///
  /// In en, this message translates to:
  /// **'Mapiah'**
  String get appTitle;

  /// The title of a secondary window of the experimental Mapiah Multiwindow build with no file tab active. Used on: MPWindowTitleAux.multiWindowTitleFor
  ///
  /// In en, this message translates to:
  /// **'Mapiah Multiwindow (experimental)'**
  String get appTitleMultiWindow;

  /// The title of the main window of the experimental Mapiah Multiwindow build with no file tab active. Its first words are the same as in mpMainWindow. Used on: MPWindowTitleAux.multiWindowTitleFor
  ///
  /// In en, this message translates to:
  /// **'Main window — Mapiah Multiwindow (experimental)'**
  String get appTitleMultiWindowMain;

  /// The title of the main window of the experimental Mapiah Multiwindow build with a file tab active: the active file's name, that it is the main window, then the build's name. Used on: MPWindowTitleAux.multiWindowTitleFor
  ///
  /// In en, this message translates to:
  /// **'{fileName} — Main window — Mapiah Multiwindow (experimental)'**
  String appTitleMultiWindowMainWithFile(String fileName);

  /// The title of a secondary window of the experimental Mapiah Multiwindow build with a file tab active: the active file's name, then the build's name. Used on: MPWindowTitleAux.multiWindowTitleFor
  ///
  /// In en, this message translates to:
  /// **'{fileName} — Mapiah Multiwindow (experimental)'**
  String appTitleMultiWindowWithFile(String fileName);

  /// The title of the window with a file tab active, on Linux and Windows: the active file's name, then the application's. Used on: MPWindowTitleAux.titleFor
  ///
  /// In en, this message translates to:
  /// **'{fileName} - Mapiah'**
  String appTitleWithFile(String fileName);

  /// When a file's backup was taken, in the recovery dialog. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Backup from {time}'**
  String autosaveRecoveryBackupTime(Object time);

  /// Message after recovery when the command line named another project. Used on: lib/src/pages/th2_file_tabs_page.dart
  ///
  /// In en, this message translates to:
  /// **'The project given on the command line wasn\'t opened, so that the recovered work isn\'t lost: {path}'**
  String autosaveRecoveryCommandLineProjectSkipped(Object path);

  /// Message after recovery listing the recovered copies written next to the originals, one path per line. Used on: lib/src/auxiliary/mp_autosave_recovery_aux.dart
  ///
  /// In en, this message translates to:
  /// **'These files couldn\'t be reopened in their project, so they were saved as recovered copies:\n{files}'**
  String autosaveRecoveryCopiesWritten(Object files);

  /// Explanation at the top of the recovery dialog. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Mapiah didn\'t close normally. These files had unsaved changes. Recover brings them all back with their changes unsaved, .th2 files in text mode, so you can check them before saving.'**
  String get autosaveRecoveryDialogMessage;

  /// Title of the recovery dialog shown at startup after a crash. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Recover unsaved work'**
  String get autosaveRecoveryDialogTitle;

  /// Button of the recovery dialog that deletes the listed backups, after a confirmation. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get autosaveRecoveryDiscard;

  /// Message of the confirmation before discarding the listed backups. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'The backups of these files will be deleted. This can\'t be undone.'**
  String get autosaveRecoveryDiscardConfirmMessage;

  /// Title of the confirmation before discarding the listed backups. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Discard the unsaved work?'**
  String get autosaveRecoveryDiscardConfirmTitle;

  /// Message after recovery listing the files that couldn't be recovered, one per line. Used on: lib/src/auxiliary/mp_autosave_recovery_aux.dart
  ///
  /// In en, this message translates to:
  /// **'These files couldn\'t be recovered. Their backups are kept, to be offered again the next time Mapiah starts:\n{files}'**
  String autosaveRecoveryFailed(Object files);

  /// Shown instead of a folder for a backed-up file that was never saved. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'New file'**
  String get autosaveRecoveryNewFile;

  /// Warning on a backed-up file whose file on disk changed after the backup. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'The file changed on disk after this backup'**
  String get autosaveRecoveryOriginalChanged;

  /// Warning on a backed-up file whose file on disk is gone. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'The file no longer exists'**
  String get autosaveRecoveryOriginalMissing;

  /// Note in the recovery dialog when crashed sessions of other projects also have backups. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Backups of other projects are kept, and offered the next time Mapiah starts.'**
  String get autosaveRecoveryOtherProjects;

  /// Heading of the recovery dialog's group of files that belong to no project. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Files outside a project'**
  String get autosaveRecoveryOutsideProject;

  /// Heading of a project's group in the recovery dialog, with the project's main file. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Project {name}'**
  String autosaveRecoveryProject(Object name);

  /// Warning in the recovery dialog when the project's main file is gone. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'The project\'s main file no longer exists. Its text files will be saved next to their originals, with a .recovered name.'**
  String get autosaveRecoveryProjectMissing;

  /// Button of the recovery dialog that brings back all the listed files' unsaved work. Used on: lib/src/widgets/mp_autosave_recovery_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Recover'**
  String get autosaveRecoveryRecover;

  /// The label for the close button. Used on: MPErrorDialog.build, MPHelpDialogWidget.build, _MPRunTherionDialogWidgetState.build, _MPSnapTargetsWidgetState.build, TH2FileTabsPage, lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get buttonClose;

  /// Error message shown when the user tries to split a line that belongs to an area border. Used on: lib/src/controllers/th2_file_edit_split_merge_controller.dart
  ///
  /// In en, this message translates to:
  /// **'Cannot split a border line of an area'**
  String get cannotSplitAreaBorderLine;

  /// Written in the terminal by mapiah --help. The options stay as they are; the descriptions are in one column
  ///
  /// In en, this message translates to:
  /// **'Usage: mapiah [options] [files]\n\nFiles: drawings (.th2) and projects (configuration files) to open.\n\nOptions:\n  --th2 <file>                       Open a drawing. Repeat it for more.\n  --thconfig <file>                  Open a project and run Therion on it.\n  --therion_run_parameters <options> Set the extra options for Therion.\n  --new_instance                     Start another Mapiah.\n  --ide_bridge <host:port>           Link with an IDE, which adds it itself.\n  -h, --help                         Show this help.\n  --version                          Show the version of Mapiah.'**
  String get commandLineHelp;

  /// Written in the terminal when Mapiah is started with an option it doesn't know
  ///
  /// In en, this message translates to:
  /// **'Mapiah: unknown option ignored: {option}. See mapiah --help.'**
  String commandLineUnknownOption(String option);

  /// Title of the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'Coordinate systems'**
  String get coordinateSystemsDialogTitle;

  /// Error when the cs edits can't be applied.
  ///
  /// In en, this message translates to:
  /// **'A file no longer has the lines shown here. Close the dialog and open it again.'**
  String get coordinateSystemsFailed;

  /// Heading of the list of centrelines with fix lines.
  ///
  /// In en, this message translates to:
  /// **'Fixed stations'**
  String get coordinateSystemsInputTitle;

  /// Hint of an empty input cs field.
  ///
  /// In en, this message translates to:
  /// **'Local (none)'**
  String get coordinateSystemsLocalHint;

  /// Shown when there are no fixed stations.
  ///
  /// In en, this message translates to:
  /// **'No centreline of the project has fix lines.'**
  String get coordinateSystemsNoFixedStations;

  /// Error under the output cs field.
  ///
  /// In en, this message translates to:
  /// **'Therion can\'t write its output in this coordinate system.'**
  String get coordinateSystemsNotForOutput;

  /// A read-only cs of a layout, surface or import block; block is the Therion keyword.
  ///
  /// In en, this message translates to:
  /// **'{block}: {system} ({file}, line {line})'**
  String coordinateSystemsOther(
    String block,
    String system,
    String file,
    int line,
  );

  /// Heading of the read-only list of other cs lines.
  ///
  /// In en, this message translates to:
  /// **'Other location data'**
  String get coordinateSystemsOtherTitle;

  /// Helper under the output cs field.
  ///
  /// In en, this message translates to:
  /// **'Empty: Therion uses the first input coordinate system it finds.'**
  String get coordinateSystemsOutputHelper;

  /// Field for the configuration file's top-level cs.
  ///
  /// In en, this message translates to:
  /// **'Output coordinate system'**
  String get coordinateSystemsOutputLabel;

  /// Where a group of fixed stations is.
  ///
  /// In en, this message translates to:
  /// **'{file}, line {line}'**
  String coordinateSystemsRowPlace(String file, int line);

  /// Button that copies the Set all to field to every row.
  ///
  /// In en, this message translates to:
  /// **'Set all'**
  String get coordinateSystemsSetAllButton;

  /// Field that fills every fixed station row.
  ///
  /// In en, this message translates to:
  /// **'Set all to'**
  String get coordinateSystemsSetAllLabel;

  /// Error under a cs field.
  ///
  /// In en, this message translates to:
  /// **'Not a coordinate system Therion knows.'**
  String get coordinateSystemsUnknown;

  /// Note in the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'Changed files must then be saved for Therion to read the changes.'**
  String get coordinateSystemsUnsaved;

  /// Warning in the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'Location data have a coordinate system, but there is no output one: Therion uses the first input one it finds.'**
  String get coordinateSystemsWarningInputOnly;

  /// Warning in the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'Some location data have a coordinate system and others don\'t: once any has one, Therion requires one for all.'**
  String get coordinateSystemsWarningMixed;

  /// Warning in the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'An output coordinate system is set, but no location data has one.'**
  String get coordinateSystemsWarningOutputOnly;

  /// Warning in the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'The configuration file has {count} top-level cs lines: Therion uses only the last one, the one edited here.'**
  String coordinateSystemsWarningSeveralOutput(int count);

  /// Button that adds a station field. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Add station'**
  String get equateStationsAddStation;

  /// Title of the Equate stations dialog. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Equate stations'**
  String get equateStationsDialogTitle;

  /// Why Equate is disabled: two fields name the same station. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The same station is named twice.'**
  String get equateStationsDuplicate;

  /// Button that writes the equate line. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Equate'**
  String get equateStationsEquateButton;

  /// Why Equate is disabled, or failed: no survey or file can hold the line. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No place in the project can hold this equate.'**
  String get equateStationsNoPlace;

  /// Place inside a survey, before its endsurvey line. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Inside survey {survey} ({file})'**
  String equateStationsPlaceInsideSurvey(Object survey, Object file);

  /// Label of the dropdown choosing where the equate line goes. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get equateStationsPlaceLabel;

  /// Place at the end of a file, outside any survey. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Top level of {file}, outside any survey'**
  String equateStationsPlaceTopLevel(Object file);

  /// Tooltip of the button that removes a station field. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Remove station'**
  String get equateStationsRemoveStation;

  /// Label of a station field of the Equate stations dialog. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Station {number}'**
  String equateStationsStationLabel(int number);

  /// Why Equate is disabled: fewer than two stations. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Fill in at least two stations.'**
  String get equateStationsTooFew;

  /// Warning under a station field whose text names no station of the project. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Not found in the project\'s centrelines: written as typed.'**
  String get equateStationsUnknownStation;

  /// Note under the preview of the equate line. Used on: MPEquateStationsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} must then be saved for Therion to read the equate.'**
  String equateStationsUnsaved(Object file);

  /// The title for the file edit window. Used on: _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'File edit'**
  String get fileEditWindowWindowTitle;

  /// Body of the dialog shown when the operating system file dialog fails to open; error is the technical error text. Used on: MPDialogAux.showFilePickerErrorDialog
  ///
  /// In en, this message translates to:
  /// **'The file dialog could not be opened.\n\n{error}'**
  String filePickerErrorBody(Object error);

  /// Title of the dialog shown when the operating system file dialog fails to open. Used on: MPDialogAux.showFilePickerErrorDialog
  ///
  /// In en, this message translates to:
  /// **'File dialog error'**
  String get filePickerErrorTitle;

  /// Notice of the fix station dialog when the station already has a fix line. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{station} is already fixed on line {line} of {file}. Update edits that line.'**
  String fixStationAlreadyFixed(Object station, Object file, int line);

  /// Helper under the coordinate fields of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'In the centreline\'s length units: meters unless its units command says otherwise.'**
  String get fixStationCoordinatesHelper;

  /// Title of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Fix station'**
  String get fixStationDialogTitle;

  /// Error of the fix station dialog when the fix can't be written. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The station\'s file no longer has the lines read from it. Close the dialog and open it again.'**
  String get fixStationFailed;

  /// Button that writes a new fix line. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fixStationFixButton;

  /// Notice of the fix station dialog when the station has several fix lines. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'It has {count} fix lines: the first one is edited.'**
  String fixStationFixedMoreTimes(int count);

  /// Error under a coordinate field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Not a number.'**
  String get fixStationNotANumber;

  /// Preview of the cs and fix lines and where they go. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Writes these lines in {file}, from line {line}:'**
  String fixStationPreview(Object file, int line);

  /// Label of the station field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get fixStationStationLabel;

  /// Error under the coordinate system field of the fix station dialog when it is empty. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Choose a coordinate system.'**
  String get fixStationSystemEmpty;

  /// Label of the coordinate system field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Coordinate system'**
  String get fixStationSystemLabel;

  /// Error under the station field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No station of the project has this name: a fix goes in the centreline of a known station.'**
  String get fixStationUnknownStation;

  /// Note under the preview of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} must then be saved for Therion to read the fix.'**
  String fixStationUnsaved(Object file);

  /// Button that edits an existing fix line. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get fixStationUpdateButton;

  /// Warning of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Other fix lines of the project use a local system and this one a geographic one, or the reverse: Therion can\'t place them together.'**
  String get fixStationWarningMixed;

  /// Warning of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Other fix lines of the project have no cs line: when one has, Therion needs one for all of them.'**
  String get fixStationWarningNoCs;

  /// Label of the X field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'X (easting)'**
  String get fixStationXLabel;

  /// Label of the Y field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Y (northing)'**
  String get fixStationYLabel;

  /// Label of the Z field of the fix station dialog. Used on: MPFixStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Z (altitude)'**
  String get fixStationZLabel;

  /// The message displayed when the help content fails to load. Used on: MPHelpDialogWidget.build
  ///
  /// In en, this message translates to:
  /// **'Failed to load help content'**
  String get helpDialogFailureToLoad;

  /// The tooltip for the help dialog button. Used on: MPHelpButtonWidget.build
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpDialogTooltip;

  /// Button of the question asked when the IDE linked with --ide_bridge changed a file on disk that has unsaved changes in Mapiah: keeps Mapiah's changes and doesn't reload the file. Used on: MPIDEBridgeReloadDialog
  ///
  /// In en, this message translates to:
  /// **'Keep my changes'**
  String get ideBridgeReloadDialogKeepMine;

  /// Button of the question asked when the IDE linked with --ide_bridge changed a file on disk that has unsaved changes in Mapiah: drops Mapiah's changes and loads the file from disk. Used on: MPIDEBridgeReloadDialog
  ///
  /// In en, this message translates to:
  /// **'Load from disk'**
  String get ideBridgeReloadDialogLoadFromDisk;

  /// Explanation under the title of the question asked when the IDE linked with --ide_bridge changed a file on disk that has unsaved changes in Mapiah. peerName is the IDE's name. Used on: MPIDEBridgeReloadDialog
  ///
  /// In en, this message translates to:
  /// **'{peerName} changed this file on disk, and it has unsaved changes here. Loading it from disk drops your changes.'**
  String ideBridgeReloadDialogMessage(Object peerName);

  /// Title of the question asked when the IDE linked with --ide_bridge changed a file on disk that has unsaved changes in Mapiah. Used on: MPIDEBridgeReloadDialog
  ///
  /// In en, this message translates to:
  /// **'\"{fileName}\" changed on disk'**
  String ideBridgeReloadDialogTitle(Object fileName);

  /// Status bar text while Mapiah is linked with the IDE named peerName, which started it with --ide_bridge. Used on: MPIDEBridgeStatusWidget
  ///
  /// In en, this message translates to:
  /// **'Linked to {peerName}'**
  String ideBridgeStatusLinked(Object peerName);

  /// Status bar text when Mapiah was started with --ide_bridge but isn't linked with the IDE: it couldn't connect, or the link closed. Used on: MPIDEBridgeStatusWidget
  ///
  /// In en, this message translates to:
  /// **'IDE link: off'**
  String get ideBridgeStatusOff;

  /// The initial page presentation of the application. Used on: TH2FileTabsPage.build
  ///
  /// In en, this message translates to:
  /// **'Mapiah: a user-friendly graphical interface for cave mapping with Therion.'**
  String get initialPagePresentation;

  /// Button that adds an item field. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get joinAddItem;

  /// Note when two of the lines have an end at the same coordinates, which Therion joins without a join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion already joins these lines by itself where their ends coincide.'**
  String get joinAutomatic;

  /// Button that writes the join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinButton;

  /// Helper text of the field with the -count option, for scraps. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'In how many places the two scraps connect. Empty means one.'**
  String get joinCountHelper;

  /// Label of the field with the -count option, for scraps. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Number of connections'**
  String get joinCountLabel;

  /// Title of the Join dialog. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get joinDialogTitle;

  /// Title of the Join dialog when it edits an existing join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Edit join'**
  String get joinEditDialogTitle;

  /// Why Apply is disabled, or failed, when editing a join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The line can\'t be changed: no place in the project can hold it, or its file changed.'**
  String get joinEditFailed;

  /// Preview of an edited join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Changes line {line} of {file} to \"{text}\".'**
  String joinEditPreview(int line, String file, String text);

  /// Why Join is disabled: Therion refuses this -count. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The number of connections must be 2 or more, or empty.'**
  String get joinInvalidCount;

  /// Label of an item field: a scrap, a point or a line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Item {number}'**
  String joinItemLabel(int number);

  /// The line's first point, written as :0. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'First point'**
  String get joinLinePointFirst;

  /// Label of the dropdown choosing which point of a line is joined. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Line point'**
  String get joinLinePointLabel;

  /// The line's last point, written as :end. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Last point'**
  String get joinLinePointLast;

  /// No line point: Therion takes the line's end nearest to the other items. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Nearest end'**
  String get joinLinePointNearest;

  /// Why Join is disabled: a point or scrap has a line point. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Only lines have line points: remove the \":\" and what follows it.'**
  String get joinMarkWithoutLine;

  /// Warning under an item whose line point older Therion versions misread. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion 6.3.4 and earlier versions use another point here, because the line is reversed or its scrap is flipped. Check the result, or use the nearest end.'**
  String get joinMisreadPoint;

  /// Why Join is disabled. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The items are in scraps of different projections.'**
  String get joinMixedProjections;

  /// Preview of an edited join line that moves to where it can name every item; place is as in the Place dropdown. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'An item is outside the survey the line is in, so the line moves to line {line} of {file}, as \"{text}\". New place: {place}.'**
  String joinMovePreview(String text, int line, String file, String place);

  /// Note under an item of the Join dialog whose point or line has no id. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'It has no ID yet: it gets this one when you join.'**
  String get joinNewID;

  /// Why Join is disabled, or failed: no survey or file can hold the line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No place in the project can hold this join.'**
  String get joinNoPlace;

  /// Tooltip of the button that removes an item field. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get joinRemoveItem;

  /// Why Join is disabled. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The same item is named twice.'**
  String get joinRepeatedItems;

  /// Why Join is disabled: a scrap together with a point or line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'A scrap can only be joined to another scrap.'**
  String get joinScrapsWithOtherObjects;

  /// Checkbox of the -smooth option. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Join the lines smoothly'**
  String get joinSmooth;

  /// Why Join is disabled. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Fill in at least two items.'**
  String get joinTooFewItems;

  /// Why Join is disabled: more than two scraps. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Only two scraps can be joined at a time. Where more meet, join their lines instead.'**
  String get joinTooManyScraps;

  /// Warning under an item field whose text names no scrap, point or line of the project. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Not found in the project\'s drawings: written as typed.'**
  String get joinUnknownItem;

  /// Why Join is disabled. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'A line doesn\'t have the line point chosen for it.'**
  String get joinUnknownMark;

  /// Warning listing the .th2 files that couldn't be read. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'These files couldn\'t be read, so their scraps, points and lines aren\'t suggested: {files}'**
  String joinUnreadableFiles(String files);

  /// Note under the preview of the join line. Used on: MPJoinDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} must then be saved for Therion to read the join.'**
  String joinUnsaved(String file);

  /// Title of the list of the project's join lines. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Joins of the project'**
  String get joinsDialogTitle;

  /// Title of the list of a survey's join lines. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Joins of survey {survey}'**
  String joinsDialogTitleSurvey(String survey);

  /// Tooltip of the button that edits a join line. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get joinsEdit;

  /// Shown instead of an empty list of join lines. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'There are no join lines here.'**
  String get joinsNone;

  /// Tooltip of the mark of a join line of a .th2 file, which the list can't edit or remove. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'It is in a .th2 file: click the line to change it in the file\'s text.'**
  String get joinsReadOnly;

  /// Tooltip of the button that removes a join line. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get joinsRemove;

  /// Shown when a join line couldn't be removed. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The line wasn\'t removed: its file changed.'**
  String get joinsRemoveFailed;

  /// Shown after a join line was removed. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The line was removed. {file} must then be saved for Therion to read the change.'**
  String joinsRemoved(String file);

  /// Warning listing the .th2 files that couldn't be read. Used on: MPJoinsDialogWidget
  ///
  /// In en, this message translates to:
  /// **'These files couldn\'t be read, so their join lines aren\'t listed: {files}'**
  String joinsUnreadableFiles(String files);

  /// The name of the language based on the language code. Translate only 'System' and your language name. Leave the other values as they are. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'{language, select, sys {System} en {English} fr {Français} pt {Português} other {Unknown}}'**
  String languageName(String language);

  /// The label for the overflow-menu entry that closes the currently loaded project. Used on: TH2FileTabsPage, _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Close project'**
  String get mapiahCloseProjectButtonTooltip;

  /// The label for the about Mapiah dialog. Used on: TH2FileTabsPage.build
  ///
  /// In en, this message translates to:
  /// **'About Mapiah'**
  String get mapiahHomeAboutMapiahDialog;

  /// Title of the help dialog when no file is open. Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Main page help'**
  String get mapiahHomeHelpDialogTitle;

  /// The title for the keyboard shortcuts help dialog. Used on: TH2FileTabsPage, _TH2FileEditPageState.build, lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_state_move_canvas_mixin.dart, on._withShortcuts
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get mapiahKeyboardShortcutsTitle;

  /// The tooltip for the keyboard shortcuts help button. Used on: TH2FileTabsPage, _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get mapiahKeyboardShortcutsTooltip;

  /// Label for the Run Therion button. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Rerun Therion'**
  String get mapiahRunTherionButtonLabel;

  /// The tooltip for the Run Therion button. Used on: _MPRunTherionDialogWidgetState.build, TH2FileTabsPage, _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Run Therion'**
  String get mapiahRunTherionButtonTooltip;

  /// Title for the Run Therion help dialog. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Run Therion dialog'**
  String get mapiahRunTherionHelpDialogTitle;

  /// Tooltip of the disabled Run Therion button while the active tab is a .th2 outside the project or a file of a project opened from a .th, which has no configuration file. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Therion needs a configuration file: the active file isn\'t part of a project with one'**
  String get mapiahRunTherionLooseFileTooltip;

  /// Title shown in the canvas hover tooltip listing station point names. Used on: MPStationHoverTooltipWidget.build
  ///
  /// In en, this message translates to:
  /// **'Station point name(s)'**
  String get mapiahStationHoverTooltipTitle;

  /// Entry of the Run Therion dialog's broken files warning for a file whose fix was applied in Mapiah but not saved, so the file on disk is still broken. Used on: MPRunTherionDialogWidget._buildBrokenFilesWarning
  ///
  /// In en, this message translates to:
  /// **'{path} (fix not saved)'**
  String mapiahTherionRunBrokenFileUnsavedFix(String path);

  /// Warning above the output of the Run Therion dialog, followed by the paths of the loaded .th2 files of the project being run that are broken on disk. A listed file may hold a fix applied in Mapiah but not saved. Used on: MPRunTherionDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {This loaded file of the project is broken on disk. Therion may fail:} other {These {count} loaded files of the project are broken on disk. Therion may fail:}}'**
  String mapiahTherionRunBrokenFilesWarning(int count);

  /// Tooltip for the Close button in the Run Therion dialog, indicating the Escape keyboard shortcut. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get mapiahTherionRunCloseButtonTooltip;

  /// Title for the Run Therion dialog. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Run Therion'**
  String get mapiahTherionRunDialogTitle;

  /// Label for Therion run elapsed time. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Elapsed time: {elapsed} s'**
  String mapiahTherionRunElapsedLabel(Object elapsed);

  /// Line that shows the Therion run end time after the therion.log section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'End: {time}'**
  String mapiahTherionRunEndTime(Object time);

  /// Tooltip of the disabled Open generated files button of the Run Therion dialog, when the last run wrote no file to open. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Therion generated no files in this run'**
  String get mapiahTherionRunNoGeneratedFilesTooltip;

  /// Message shown when no acceptable therion.log can be appended. Used on: lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'No Therion output found'**
  String get mapiahTherionRunNoTherionOutputFound;

  /// Label of the button of the Run Therion dialog that opens the files the last run wrote with their default applications. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Open generated files'**
  String get mapiahTherionRunOpenGeneratedFilesButtonLabel;

  /// Tooltip of the Open generated files button of the Run Therion dialog. {files} is the comma-separated list of the file names. O is its keyboard shortcut. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Open {files} with their default applications'**
  String mapiahTherionRunOpenGeneratedFilesButtonTooltip(String files);

  /// Button of the question asked before opening many generated files that opens them all. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get mapiahTherionRunOpenGeneratedFilesConfirmButton;

  /// Text of the question asked before opening many generated files, followed by the list of their paths. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'These files will open with their default applications:'**
  String get mapiahTherionRunOpenGeneratedFilesConfirmMessage;

  /// Title of the question the Run Therion dialog asks before opening more generated files than its limit at once. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Open {count} generated files?'**
  String mapiahTherionRunOpenGeneratedFilesConfirmTitle(int count);

  /// Snack bar shown when some generated files could not be opened with a default application. {files} is the comma-separated list of their names. Used on: _MPRunTherionDialogWidgetState
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open {files}.'**
  String mapiahTherionRunOpenGeneratedFilesFailed(String files);

  /// Label for Therion output area. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Output:'**
  String get mapiahTherionRunOutputLabel;

  /// Label for the run parameters field in the Therion run dialog. Used on: lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Run parameters:'**
  String get mapiahTherionRunParametersLabel;

  /// Line that shows the Therion run start time before the Therion output section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'Start: {time}'**
  String mapiahTherionRunStartTime(Object time);

  /// Status shown when Therion output has errors. Used on: _MPRunTherionDialogWidgetState.build, lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'error'**
  String get mapiahTherionRunStatusError;

  /// Label for Therion run status. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Status:'**
  String get mapiahTherionRunStatusLabel;

  /// Status shown when Therion finishes. Used on: lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'ok'**
  String get mapiahTherionRunStatusOk;

  /// Status while Therion is running. Used on: lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'running'**
  String get mapiahTherionRunStatusRunning;

  /// Status shown when Therion output has warnings. Used on: _MPRunTherionDialogWidgetState.build, lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'warning'**
  String get mapiahTherionRunStatusWarning;

  /// Label showing the THConfig file being processed in the Therion run dialog. Used on: _MPRunTherionDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Configuration file: {fileName}'**
  String mapiahTherionRunTHConfigFileLabel(Object fileName);

  /// Header line marking the beginning of therion.log section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'Begin therion.log'**
  String get mapiahTherionRunTherionLogBegin;

  /// Header line marking the end of therion.log section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'End therion.log'**
  String get mapiahTherionRunTherionLogEnd;

  /// Header line marking the beginning of Therion output section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'Begin Therion output'**
  String get mapiahTherionRunTherionOutputBegin;

  /// Header line marking the end of Therion output section. Used on: _MPRunTherionDialogWidgetState._onTherionRunFinished
  ///
  /// In en, this message translates to:
  /// **'End Therion output'**
  String get mapiahTherionRunTherionOutputEnd;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Bring all to front'**
  String get menuBarBringAllToFront;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Close tab'**
  String get menuBarCloseTab;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get menuBarConvert;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get menuBarDraw;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get menuBarEdit;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Element'**
  String get menuBarElement;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get menuBarFile;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Find next'**
  String get menuBarFindNext;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Find previous'**
  String get menuBarFindPrevious;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get menuBarFullScreen;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Hide Mapiah'**
  String get menuBarHide;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Hide others'**
  String get menuBarHideOthers;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Mapiah help'**
  String get menuBarMapiahHelp;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get menuBarMinimize;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get menuBarMirror;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'New project…'**
  String get menuBarNewProject;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Next scrap'**
  String get menuBarNextScrap;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Next tab'**
  String get menuBarNextTab;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Open project/file…'**
  String get menuBarOpen;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Open project and run Therion…'**
  String get menuBarOpenAndRunTherion;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Open recent'**
  String get menuBarOpenRecent;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get menuBarOrder;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get menuBarPaste;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Previous tab'**
  String get menuBarPreviousTab;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get menuBarProject;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Quit Mapiah'**
  String get menuBarQuit;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Save as…'**
  String get menuBarSaveAs;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get menuBarSelectAll;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Settings…'**
  String get menuBarSettings;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get menuBarShowAll;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Show or hide'**
  String get menuBarShowOrHide;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get menuBarView;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get menuBarWindow;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get menuBarZoom;

  /// In the menu bar of macOS. Used on: MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Zoom to'**
  String get menuBarZoomTo;

  /// Snackbar message shown when merge areas finds segments outside the chosen bounding path. Used on: lib/src/controllers/th2_file_edit_split_merge_controller.dart
  ///
  /// In en, this message translates to:
  /// **'Merge areas: line segments outside the outer boundary were found — merge aborted'**
  String get mergeAreasLineSegmentsOutsideBoundary;

  /// Snackbar message shown when merge areas is triggered but no areas are selected. Used on: lib/src/controllers/th2_file_edit_split_merge_controller.dart
  ///
  /// In en, this message translates to:
  /// **'No areas selected for merging'**
  String get mergeAreasNoSelectedAreas;

  /// The error message for invalid altitude value. Used on: lib/src/widgets/options/mp_altitude_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid altitude'**
  String get mpAltitudeInvalidValueErrorMessage;

  /// The description for the degree angle unit. Used on: MPTextToUser._initializeAngleUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'degree'**
  String get mpAngleUnitDegree;

  /// The description for the grad angle unit. Used on: MPTextToUser._initializeAngleUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'grad'**
  String get mpAngleUnitGrad;

  /// The description for the mil angle unit. Used on: MPTextToUser._initializeAngleUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'mil'**
  String get mpAngleUnitMil;

  /// The description for the minute angle unit. Used on: MPTextToUser._initializeAngleUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'minute'**
  String get mpAngleUnitMinute;

  /// Label for the button to add a new area border THID reference. Used on: lib/src/widgets/mp_options_edit_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Add area border'**
  String get mpAreaBordersAddButton;

  /// Title for the area borders block listing area border THIDs. Used on: lib/src/widgets/mp_options_edit_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Area borders'**
  String get mpAreaBordersPanelTitle;

  /// Button that adds a new row for a custom attribute (name and value) in the attributes window. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Add attribute'**
  String get mpAttrAddButton;

  /// Tooltip of the button that deletes a custom attribute row in the attributes window. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Delete attribute'**
  String get mpAttrDeleteTooltip;

  /// The error message for an empty attribute name. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Empty attribute name'**
  String get mpAttrNameEmpty;

  /// The error message for invalid characters in attribute name. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid chars in attribute name'**
  String get mpAttrNameInvalid;

  /// The label for the attribute name. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get mpAttrNameLabel;

  /// The error message for an empty attribute value. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Empty attribute value'**
  String get mpAttrValueEmpty;

  /// The label for the attribute value. Used on: lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get mpAttrValueLabel;

  /// The error message for invalid author value. Used on: lib/src/widgets/options/mp_author_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid date/interval and person name'**
  String get mpAuthorInvalidValueErrorMessage;

  /// The label for the azimuth type. Used on: lib/src/widgets/options/mp_orientation_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Azimuth'**
  String get mpAzimuthAzimuthLabel;

  /// The label for the east azimuth. Used on: none
  ///
  /// In en, this message translates to:
  /// **'East'**
  String get mpAzimuthEast;

  /// The abbreviation for the east azimuth. Used on: MPCompassPainter.paint
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get mpAzimuthEastAbbreviation;

  /// The error message for invalid azimuth value. Used on: lib/src/widgets/options/mp_orientation_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid azimuth'**
  String get mpAzimuthInvalidErrorMessage;

  /// The label for the north azimuth. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'North'**
  String get mpAzimuthNorth;

  /// The abbreviation for the north azimuth. Used on: MPCompassPainter.paint, lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get mpAzimuthNorthAbbreviation;

  /// The label for the south azimuth. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'South'**
  String get mpAzimuthSouth;

  /// The abbreviation for the south azimuth. Used on: MPCompassPainter.paint, lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get mpAzimuthSouthAbbreviation;

  /// The label for the west azimuth. Used on: none
  ///
  /// In en, this message translates to:
  /// **'West'**
  String get mpAzimuthWest;

  /// The abbreviation for the west azimuth. Used on: MPCompassPainter.paint
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get mpAzimuthWestAbbreviation;

  /// The label for the apply button. Used on: _MPSettingsPageState.build
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get mpButtonApply;

  /// The label for the cancel button. Used on: MPEncodingWidgetState.build, MPProjectionOptionWidgetState.build, MPScrapScaleOptionWidgetState.build, _MPAddFileDialogWidgetState.build, _MPAddScrapDialogWidgetState.build, _MPSettingsPageState.build, lib/src/widgets/options/mp_altitude_option_widget.dart, lib/src/widgets/options/mp_attr_option_widget.dart, lib/src/widgets/options/mp_author_option_widget.dart, lib/src/widgets/options/mp_context_option_widget.dart, lib/src/widgets/options/mp_copyright_option_widget.dart, lib/src/widgets/options/mp_cs_option_widget.dart, lib/src/widgets/options/mp_date_value_option_widget.dart, lib/src/widgets/options/mp_dimensions_option_widget.dart, lib/src/widgets/options/mp_distance_type_option_widget.dart, lib/src/widgets/options/mp_double_value_option_widget.dart, lib/src/widgets/options/mp_id_option_widget.dart, lib/src/widgets/options/mp_orientation_option_widget.dart, lib/src/widgets/options/mp_passage_height_option_widget.dart, lib/src/widgets/options/mp_pl_scale_option_widget.dart, lib/src/widgets/options/mp_point_height_option_widget.dart, lib/src/widgets/options/mp_scrap_option_widget.dart, lib/src/widgets/options/mp_sketch_option_widget.dart, lib/src/widgets/options/mp_station_names_option_widget.dart, lib/src/widgets/options/mp_station_type_option_widget.dart, lib/src/widgets/options/mp_stations_option_widget.dart, lib/src/widgets/options/mp_subtype_option_widget.dart, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mpButtonCancel;

  /// The label for the create button. Used on: _MPAddScrapDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get mpButtonCreate;

  /// The label for the OK button. Used on: MPDialogAux.showNow, MPEncodingWidgetState.build, MPProjectionOptionWidgetState.build, MPScrapScaleOptionWidgetState.build, _MPAddFileDialogWidgetState.build, lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart, lib/src/widgets/options/mp_altitude_option_widget.dart, lib/src/widgets/options/mp_attr_option_widget.dart, lib/src/widgets/options/mp_author_option_widget.dart, lib/src/widgets/options/mp_context_option_widget.dart, lib/src/widgets/options/mp_copyright_option_widget.dart, lib/src/widgets/options/mp_cs_option_widget.dart, lib/src/widgets/options/mp_date_value_option_widget.dart, lib/src/widgets/options/mp_dimensions_option_widget.dart, lib/src/widgets/options/mp_distance_type_option_widget.dart, lib/src/widgets/options/mp_double_value_option_widget.dart, lib/src/widgets/options/mp_id_option_widget.dart, lib/src/widgets/options/mp_orientation_option_widget.dart, lib/src/widgets/options/mp_passage_height_option_widget.dart, lib/src/widgets/options/mp_pl_scale_option_widget.dart, lib/src/widgets/options/mp_point_height_option_widget.dart, lib/src/widgets/options/mp_scrap_option_widget.dart, lib/src/widgets/options/mp_sketch_option_widget.dart, lib/src/widgets/options/mp_station_names_option_widget.dart, lib/src/widgets/options/mp_station_type_option_widget.dart, lib/src/widgets/options/mp_stations_option_widget.dart, lib/src/widgets/options/mp_subtype_option_widget.dart, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get mpButtonOK;

  /// The label for the reset button. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get mpButtonReset;

  /// The label for the reset all settings button. Used on: _MPSettingsPageState.build
  ///
  /// In en, this message translates to:
  /// **'Reset all settings'**
  String get mpButtonResetAllSettings;

  /// The label for the save button. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mpButtonSave;

  /// The label for the save and close button. Used on: _MPSettingsPageState.build
  ///
  /// In en, this message translates to:
  /// **'Save & close'**
  String get mpButtonSaveAndClose;

  /// The label for the CS EPSG SGRI option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'{csOption} identifier (1-99999)'**
  String mpCSEPSGESRILabel(Object csOption);

  /// The label for the CS ETRS option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Optional ETRS identifier (28-37)'**
  String get mpCSETRSLabel;

  /// The label for the CS for output option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'For output'**
  String get mpCSForOutputLabel;

  /// The error message for invalid CS value. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid value'**
  String get mpCSInvalidValueErrorMessage;

  /// The label for the CS OSGB major option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'OSGB major'**
  String get mpCSOSGBMajorLabel;

  /// The label for the CS OSGB minor option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'OSGB minor'**
  String get mpCSOSGBMinorLabel;

  /// The label for the CS UTM zone number option. Used on: lib/src/widgets/options/mp_cs_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Zone number (1-60)'**
  String get mpCSUTMZoneNumberLabel;

  /// The label for the multiple values choice type. Used on: none
  ///
  /// In en, this message translates to:
  /// **'multiple values'**
  String get mpChoiceMultipleValues;

  /// The label for the set choice type. Used on: lib/src/widgets/options/mp_altitude_option_widget.dart, lib/src/widgets/options/mp_author_option_widget.dart, lib/src/widgets/options/mp_context_option_widget.dart, lib/src/widgets/options/mp_copyright_option_widget.dart, lib/src/widgets/options/mp_cs_option_widget.dart, lib/src/widgets/options/mp_date_value_option_widget.dart, lib/src/widgets/options/mp_dimensions_option_widget.dart, lib/src/widgets/options/mp_distance_type_option_widget.dart, lib/src/widgets/options/mp_double_value_option_widget.dart, lib/src/widgets/options/mp_id_option_widget.dart, lib/src/widgets/options/mp_orientation_option_widget.dart, lib/src/widgets/options/mp_sketch_option_widget.dart, lib/src/widgets/options/mp_station_names_option_widget.dart, lib/src/widgets/options/mp_station_type_option_widget.dart, lib/src/widgets/options/mp_stations_option_widget.dart, lib/src/widgets/options/mp_subtype_option_widget.dart, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get mpChoiceSet;

  /// The label for the unset choice type. Used on: MPProjectionOptionWidgetState.build, MPScrapScaleOptionWidgetState.build, lib/src/auxiliary/mp_text_to_user.dart, lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_edit_single_line.dart, lib/src/widgets/options/mp_altitude_option_widget.dart, lib/src/widgets/options/mp_author_option_widget.dart, lib/src/widgets/options/mp_context_option_widget.dart, lib/src/widgets/options/mp_copyright_option_widget.dart, lib/src/widgets/options/mp_cs_option_widget.dart, lib/src/widgets/options/mp_date_value_option_widget.dart, lib/src/widgets/options/mp_dimensions_option_widget.dart, lib/src/widgets/options/mp_distance_type_option_widget.dart, lib/src/widgets/options/mp_double_value_option_widget.dart, lib/src/widgets/options/mp_id_option_widget.dart, lib/src/widgets/options/mp_orientation_option_widget.dart, lib/src/widgets/options/mp_passage_height_option_widget.dart, lib/src/widgets/options/mp_pl_scale_option_widget.dart, lib/src/widgets/options/mp_point_height_option_widget.dart, lib/src/widgets/options/mp_scrap_option_widget.dart, lib/src/widgets/options/mp_sketch_option_widget.dart, lib/src/widgets/options/mp_station_names_option_widget.dart, lib/src/widgets/options/mp_station_type_option_widget.dart, lib/src/widgets/options/mp_stations_option_widget.dart, lib/src/widgets/options/mp_subtype_option_widget.dart, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Unset'**
  String get mpChoiceUnset;

  /// The description for the add area command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add area'**
  String get mpCommandDescriptionAddArea;

  /// The description for the add area border line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add area border line'**
  String get mpCommandDescriptionAddAreaBorderTHID;

  /// The description for the add element command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add element'**
  String get mpCommandDescriptionAddElement;

  /// The description for the add elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add elements'**
  String get mpCommandDescriptionAddElements;

  /// The description for the add empty line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add empty line'**
  String get mpCommandDescriptionAddEmptyLine;

  /// The description for the add line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get mpCommandDescriptionAddLine;

  /// The description for the add line segment command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add line segment'**
  String get mpCommandDescriptionAddLineSegment;

  /// The description for the add lines command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add lines'**
  String get mpCommandDescriptionAddLines;

  /// The description for the add point command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add point'**
  String get mpCommandDescriptionAddPoint;

  /// The description for the add scrap command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add scrap'**
  String get mpCommandDescriptionAddScrap;

  /// The description for the add XTherion image insert config command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get mpCommandDescriptionAddXTherionImageInsertConfig;

  /// The description for the create IDs command, which gives an id to points, lines and areas that have none. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Create IDs'**
  String get mpCommandDescriptionCreateTHIDs;

  /// The description for the cut elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Cut elements'**
  String get mpCommandDescriptionCutElements;

  /// The description for the duplicate elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Duplicate elements'**
  String get mpCommandDescriptionDuplicateElements;

  /// The description for the edit area type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit area type'**
  String get mpCommandDescriptionEditAreaType;

  /// The description for the edit areas type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit multiple areas type'**
  String get mpCommandDescriptionEditAreasType;

  /// The description for the edit Bézier curve command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit Bézier curve'**
  String get mpCommandDescriptionEditBezierCurve;

  /// The description for the edit line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get mpCommandDescriptionEditLine;

  /// The description for the edit line segment command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit line segment'**
  String get mpCommandDescriptionEditLineSegment;

  /// The description for the edit line segment type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit line segment type'**
  String get mpCommandDescriptionEditLineSegmentType;

  /// The description for the edit line segments type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit multiple line segments type'**
  String get mpCommandDescriptionEditLineSegmentsType;

  /// The description for the edit line type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit line type'**
  String get mpCommandDescriptionEditLineType;

  /// The description for the edit lines type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit multiple lines type'**
  String get mpCommandDescriptionEditLinesType;

  /// The description for the edit point type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit point type'**
  String get mpCommandDescriptionEditPointType;

  /// The description for the edit points type command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Edit multiple points type'**
  String get mpCommandDescriptionEditPointsType;

  /// The description for the move area command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move area'**
  String get mpCommandDescriptionMoveArea;

  /// The description for the move Bézier line segment command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move Bézier line segment'**
  String get mpCommandDescriptionMoveBezierLineSegment;

  /// The description for the move elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move elements'**
  String get mpCommandDescriptionMoveElements;

  /// The description for the move line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move line'**
  String get mpCommandDescriptionMoveLine;

  /// The description for the move line segments command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move line segments'**
  String get mpCommandDescriptionMoveLineSegments;

  /// The description for the move lines command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move lines'**
  String get mpCommandDescriptionMoveLines;

  /// The description for the move point command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move point'**
  String get mpCommandDescriptionMovePoint;

  /// The description for the move straight line segment command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Move straight line segment'**
  String get mpCommandDescriptionMoveStraightLineSegment;

  /// The description for the multiple elements edit command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Multiple elements edit'**
  String get mpCommandDescriptionMultipleElements;

  /// The description for the remove area command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove area'**
  String get mpCommandDescriptionRemoveArea;

  /// The description for the remove area border line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString, lib/src/widgets/mp_options_edit_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Remove area border line'**
  String get mpCommandDescriptionRemoveAreaBorderTHID;

  /// The description for the remove element command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove element'**
  String get mpCommandDescriptionRemoveElement;

  /// The description for the remove elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove elements'**
  String get mpCommandDescriptionRemoveElements;

  /// The description for the remove empty line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove empty line'**
  String get mpCommandDescriptionRemoveEmptyLine;

  /// The description for the remove line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove line'**
  String get mpCommandDescriptionRemoveLine;

  /// The description for the remove line segment command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove line segment'**
  String get mpCommandDescriptionRemoveLineSegment;

  /// The description for the remove line segments command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove line segments'**
  String get mpCommandDescriptionRemoveLineSegments;

  /// The description for the remove lines command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove lines'**
  String get mpCommandDescriptionRemoveLines;

  /// The description for the remove option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove option'**
  String get mpCommandDescriptionRemoveOptionFromElement;

  /// The description for the remove option from elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove option from multiple elements'**
  String get mpCommandDescriptionRemoveOptionFromElements;

  /// The description for the remove point command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove point'**
  String get mpCommandDescriptionRemovePoint;

  /// The description for the remove scrap command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove scrap'**
  String get mpCommandDescriptionRemoveScrap;

  /// The description for the remove XTherion image insert config command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get mpCommandDescriptionRemoveXTherionImageInsertConfig;

  /// Name of the command that renames a file of the project, in its undo and redo
  ///
  /// In en, this message translates to:
  /// **'Rename file'**
  String get mpCommandDescriptionRenameFile;

  /// The description for the command that renames a scrap in a .th2 file. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rename scrap'**
  String get mpCommandDescriptionRenameScrap;

  /// The description for the command that renames a station in a .th2 file. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rename station'**
  String get mpCommandDescriptionRenameStation;

  /// The description for the command that renames a survey in a .th2 file. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rename survey'**
  String get mpCommandDescriptionRenameSurvey;

  /// The description for the reorder images command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Reorder images'**
  String get mpCommandDescriptionReorderImages;

  /// The description for the reorder scraps command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Reorder scraps'**
  String get mpCommandDescriptionReorderScraps;

  /// Undo/redo description for applying a TH2 file text edit. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Text edit'**
  String get mpCommandDescriptionReplaceTH2FileContents;

  /// Undo/redo description for changing the file encoding. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Set file encoding'**
  String get mpCommandDescriptionSetFileEncoding;

  /// The description for the set option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Set option'**
  String get mpCommandDescriptionSetOptionToElement;

  /// The description for the set option to elements command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Set option to multiple elements'**
  String get mpCommandDescriptionSetOptionToElements;

  /// The description for the simplify Bézier curve command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify Bézier curve'**
  String get mpCommandDescriptionSimplifyBezier;

  /// The description for the simplify line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify line'**
  String get mpCommandDescriptionSimplifyLine;

  /// The description for the simplify lines command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify lines'**
  String get mpCommandDescriptionSimplifyLines;

  /// The description for the simplify straight line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify straight line'**
  String get mpCommandDescriptionSimplifyStraight;

  /// The description for the simplify Bézier curve line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify into Bézier curve'**
  String get mpCommandDescriptionSimplifyToBezier;

  /// The description for the simplify into straight line command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Simplify into straight line'**
  String get mpCommandDescriptionSimplifyToStraight;

  /// The description for the substitute line segments command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Substitute line segments'**
  String get mpCommandDescriptionSubstituteLineSegments;

  /// The description for the toggle border option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Toggle border option'**
  String get mpCommandDescriptionToggleBorderOption;

  /// The description for the toggle close option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Toggle close option'**
  String get mpCommandDescriptionToggleCloseOption;

  /// The description for the toggle reverse option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Toggle reverse option'**
  String get mpCommandDescriptionToggleReverseOption;

  /// The description for the toggle smooth option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Toggle smooth option'**
  String get mpCommandDescriptionToggleSmoothOption;

  /// The description for the toggle visibility option command. Used on: MPTextToUser._initializeCommandDescriptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Toggle visibility option'**
  String get mpCommandDescriptionToggleVisibilityOption;

  /// The error message for invalid context value. Used on: lib/src/widgets/options/mp_context_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Both fields are mandatory'**
  String get mpContextInvalidValueErrorMessage;

  /// The error message for invalid copyright value. Used on: lib/src/widgets/options/mp_copyright_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid copyright message'**
  String get mpCopyrightInvalidMessageErrorMessage;

  /// The label for the copyright message. Used on: lib/src/widgets/options/mp_copyright_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get mpCopyrightMessageLabel;

  /// The hint for the end date field in the date interval dialog. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]]'**
  String get mpDateIntervalEndDateHint;

  /// The label for the end date type. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'End date'**
  String get mpDateIntervalEndDateLabel;

  /// The label for the interval date type. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Interval'**
  String get mpDateIntervalIntervalLabel;

  /// The error message for invalid end date format. Used on: _MPDateIntervalInputWidgetState.setState
  ///
  /// In en, this message translates to:
  /// **'Invalid end date'**
  String get mpDateIntervalInvalidEndDateFormatErrorMessage;

  /// The error message for invalid start date format. Used on: _MPDateIntervalInputWidgetState.setState
  ///
  /// In en, this message translates to:
  /// **'Invalid start date'**
  String get mpDateIntervalInvalidStartDateFormatErrorMessage;

  /// The label for the single date type. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get mpDateIntervalSingleDateLabel;

  /// The hint for the start date field in the date interval dialog. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]] or \'-\''**
  String get mpDateIntervalStartDateHint;

  /// The label for the start date type. Used on: _MPDateIntervalInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get mpDateIntervalStartDateLabel;

  /// The error message for invalid date value. Used on: lib/src/widgets/options/mp_date_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid date/interval'**
  String get mpDateValueInvalidValueErrorMessage;

  /// Label for the Areas tab in the default options overlay. Used on: MPDefaultOptionsOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get mpDefaultOptionsAreasTab;

  /// Label for the Lines tab in the default options overlay. Used on: MPDefaultOptionsOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get mpDefaultOptionsLinesTab;

  /// Label for the Points tab in the default options overlay. Used on: MPDefaultOptionsOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get mpDefaultOptionsPointsTab;

  /// Label for the Reset button in the default options overlay. Clears all stored defaults for the current element type. Used on: MPDefaultOptionsOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get mpDefaultOptionsReset;

  /// Title for the default options overlay window. Used on: MPDefaultOptionsOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Default options'**
  String get mpDefaultOptionsTitle;

  /// Tooltip for the default options toolbar button. Used on: TH2FileEditBodyWidget
  ///
  /// In en, this message translates to:
  /// **'Default options'**
  String get mpDefaultOptionsToolbarTooltip;

  /// The label for the above dimension type. Used on: lib/src/widgets/options/mp_dimensions_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Above'**
  String get mpDimensionsAboveLabel;

  /// The label for the below dimension type. Used on: lib/src/widgets/options/mp_dimensions_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Below'**
  String get mpDimensionsBelowLabel;

  /// The error message for invalid dimensions value. Used on: lib/src/widgets/options/mp_dimensions_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid dimension value'**
  String get mpDimensionsInvalidValueErrorMessage;

  /// The label for the distance type. Used on: lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get mpDistDistanceLabel;

  /// The error message for invalid distance value. Used on: lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid numeric distance value'**
  String get mpDistInvalidValueErrorMessage;

  /// The error message for invalid double value. Used on: lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid numeric value'**
  String get mpDoubleValueInvalidValueErrorMessage;

  /// The status bar message when editing a line. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Editing line'**
  String get mpEditSingleLineStateStatusBarMessage;

  /// The label for the encoding type. Used on: MPEncodingWidgetState.build, _MPAddFileDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Encoding'**
  String get mpEncodingLabel;

  /// Label shown before the filename (basename) in the parsing error dialog. Used on: MPErrorDialog
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get mpErrorDialogFilenameLabel;

  /// Label shown before the full file path in the parsing error dialog. Used on: MPErrorDialog
  ///
  /// In en, this message translates to:
  /// **'Full path'**
  String get mpErrorDialogFullPathLabel;

  /// The error message displayed when there is an error reading an XVI file. Used on: MPDialogAux.showNow
  ///
  /// In en, this message translates to:
  /// **'Error reading XVI file'**
  String get mpErrorReadingXVIFile;

  /// The label for the explored length type. Used on: lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get mpExploredLengthLabel;

  /// The label for the extend station type. Used on: lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get mpExtendStationLabel;

  /// The label for the ID type. Used on: lib/src/widgets/options/mp_id_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get mpIDIDLabel;

  /// The error message for invalid ID value. Used on: _MPAddScrapDialogWidgetState._computeScrapIDError, lib/src/widgets/options/mp_id_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid ID: must be a sequence of characters A-Z, a-z, 0-9 and _-/ (not starting with ‘-’).'**
  String get mpIDInvalidValueErrorMessage;

  /// The error message for missing ID value. Used on: _MPAddScrapDialogWidgetState._computeScrapIDError
  ///
  /// In en, this message translates to:
  /// **'ID is required'**
  String get mpIDMissingErrorMessage;

  /// The error message for non-unique ID value. Used on: _MPAddScrapDialogWidgetState._computeScrapIDError, lib/src/widgets/options/mp_id_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'ID must be unique'**
  String get mpIDNonUniqueValueErrorMessage;

  /// Tooltip of the button that lowers the value of a number spin box by one. Used on: lib/src/widgets/inputs/mp_int_spin_box_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get mpIntSpinBoxDecrease;

  /// Tooltip of the button that raises the value of a number spin box by one. Used on: lib/src/widgets/inputs/mp_int_spin_box_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get mpIntSpinBoxIncrease;

  /// The Alt key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get mpKeyAlt;

  /// The Ctrl key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get mpKeyCtrl;

  /// The Delete key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Del'**
  String get mpKeyDelete;

  /// The Escape key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get mpKeyEscape;

  /// The Shift key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get mpKeyShift;

  /// The Space key, as keyboards and shortcuts name it. Used on: MPShortcutAux.label
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get mpKeySpace;

  /// The label for the size type. Used on: lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get mpLSizeLabel;

  /// The description for the centimeter length unit. Used on: MPTextToUser._initializeLengthUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'centimeter'**
  String get mpLengthUnitCentimeter;

  /// The abbreviation for the centimeter length unit. Used on: MPTextToUser._initializeLengthUnitTypeAbbreviationAsString
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get mpLengthUnitCentimeterAbbreviation;

  /// The description for the foot length unit. Used on: MPTextToUser._initializeLengthUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'feet'**
  String get mpLengthUnitFoot;

  /// The abbreviation for the foot length unit. Used on: MPTextToUser._initializeLengthUnitTypeAbbreviationAsString
  ///
  /// In en, this message translates to:
  /// **'ft'**
  String get mpLengthUnitFootAbbreviation;

  /// The description for the inch length unit. Used on: MPTextToUser._initializeLengthUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'inch'**
  String get mpLengthUnitInch;

  /// The abbreviation for the inch length unit. Used on: MPTextToUser._initializeLengthUnitTypeAbbreviationAsString
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get mpLengthUnitInchAbbreviation;

  /// The description for the meter length unit. Used on: MPTextToUser._initializeLengthUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'meter'**
  String get mpLengthUnitMeter;

  /// The abbreviation for the meter length unit. Used on: MPTextToUser._initializeLengthUnitTypeAbbreviationAsString
  ///
  /// In en, this message translates to:
  /// **'m'**
  String get mpLengthUnitMeterAbbreviation;

  /// The description for the yard length unit. Used on: MPTextToUser._initializeLengthUnitTypeAsString
  ///
  /// In en, this message translates to:
  /// **'yard'**
  String get mpLengthUnitYard;

  /// The abbreviation for the yard length unit. Used on: MPTextToUser._initializeLengthUnitTypeAbbreviationAsString
  ///
  /// In en, this message translates to:
  /// **'yd'**
  String get mpLengthUnitYardAbbreviation;

  /// The label for the height type. Used on: lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get mpLineHeightHeightLabel;

  /// The error message for invalid line height value. Used on: lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid line height'**
  String get mpLineHeightInvalidValueErrorMessage;

  /// The title for the line segment type. Used on: MPLineSegmentTypeOptionsOverlayWindowWidget.build
  ///
  /// In en, this message translates to:
  /// **'Line segment type'**
  String get mpLineSegmentTypeTypesTitle;

  /// The main window of the Mapiah Multiwindow build, in the list of windows a file tab can move to. Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Main window'**
  String get mpMainWindow;

  /// The label for the mark text type. Used on: lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mpMarkTextLabel;

  /// Screen reader label of the area behind a modal window, which blocks clicks to the rest of the app. Used on: lib/src/widgets/mp_modal_overlay_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Modal barrier'**
  String get mpModalBarrierSemanticsLabel;

  /// Tooltip for collapsed app bar action menus. Used on: TH2FileTabsPage.build
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get mpMoreActionsTooltip;

  /// File tab context menu item, in a secondary window: moves the tab back into the main window. Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Move to main window'**
  String get mpMoveToMainWindow;

  /// File tab context menu item: moves the tab into a new window of its own. Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Move to new window'**
  String get mpMoveToNewWindow;

  /// File tab context menu item, with more than two windows: opens the list of the other windows the tab can move to. Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Move to window'**
  String get mpMoveToWindow;

  /// The label for the moving Bézier curve status bar message, shown while dragging a Bézier curve line segment by a point on the curve. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_moving_bezier_curve.dart
  ///
  /// In en, this message translates to:
  /// **'Moving Bézier curve'**
  String get mpMovingBezierCurveStateBarMessage;

  /// The label for points, lines, and areas moving status bar message. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_moving_elements.dart
  ///
  /// In en, this message translates to:
  /// **'Moving {pointsAmount} point(s), {linesAmount} line(s), and {areaAmount} area(s)'**
  String mpMovingElementsStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  );

  /// The label for the moving end control points status bar message. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_moving_end_control_points.dart
  ///
  /// In en, this message translates to:
  /// **'Moving {endPointsAmount} end control points'**
  String mpMovingEndControlPointsStateBarMessage(Object endPointsAmount);

  /// The label for the moving single control point status bar message. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_moving_single_control_point.dart
  ///
  /// In en, this message translates to:
  /// **'Moving control point'**
  String get mpMovingSingleControlPointStateBarMessage;

  /// The label for the all choice in the multiple elements clicked dialog. Used on: lib/src/widgets/mp_multiple_elements_clicked_widget.dart, lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mpMultipleElementsClickedAllChoice;

  /// The title for the multiple elements clicked dialog. Used on: lib/src/widgets/mp_multiple_elements_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Multiple elements clicked'**
  String get mpMultipleElementsClickedTitle;

  /// The title for the multiple end control points clicked dialog. Used on: lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Multiple points clicked'**
  String get mpMultipleEndControlPointsClickedTitle;

  /// The label for the control point 1 in the multiple end control points dialog. Used on: lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Control point 1'**
  String get mpMultipleEndControlPointsControlPoint1;

  /// The label for the control point 2 in the multiple end control points dialog. Used on: lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Control point 2'**
  String get mpMultipleEndControlPointsControlPoint2;

  /// The label for the end point in the multiple end control points dialog. Used on: lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'End point'**
  String get mpMultipleEndControlPointsEndPoint;

  /// The label for the name station type. Used on: lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get mpNameStationLabel;

  /// The label for the huge named scale. Used on: MPTextToUser._initializeNamedScaleOptionsAsString
  ///
  /// In en, this message translates to:
  /// **'Huge'**
  String get mpNamedScaleHuge;

  /// The label for the large named scale. Used on: MPTextToUser._initializeNamedScaleOptionsAsString
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get mpNamedScaleLarge;

  /// The label for the normal named scale. Used on: MPTextToUser._initializeNamedScaleOptionsAsString
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get mpNamedScaleNormal;

  /// The label for the small named scale. Used on: MPTextToUser._initializeNamedScaleOptionsAsString
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get mpNamedScaleSmall;

  /// The label for the tiny named scale. Used on: MPTextToUser._initializeNamedScaleOptionsAsString
  ///
  /// In en, this message translates to:
  /// **'Tiny'**
  String get mpNamedScaleTiny;

  /// The label for the create new scrap action in the new scrap dialog. Used on: _MPAddFileDialogWidgetState.build, _MPAddScrapDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Create new scrap'**
  String get mpNewScrapDialogCreateNewScrap;

  /// The hint text for the scrap ID input field in the new scrap dialog. Used on: _MPAddScrapDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Enter the scrap ID'**
  String get mpNewScrapDialogCreateScrapIDHint;

  /// The label for the scrap ID input field in the new scrap dialog. Used on: _MPAddScrapDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Scrap ID'**
  String get mpNewScrapDialogCreateScrapIDLabel;

  /// Tooltip shown when no Therion executable is available. Used on: MPDialogAux.pickProjectFileAndRunTherion, MPDialogAux.rerunTherionForOpenProject, TH2FileTabsPage, _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'No Therion found'**
  String get mpNoTherionFound;

  /// The label for points, lines, and areas selected status bar message. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_select_non_empty_selection.dart
  ///
  /// In en, this message translates to:
  /// **'{pointsAmount} point(s), {linesAmount} line(s), and {areaAmount} area(s) selected'**
  String mpNonEmptySelectionStateAreasLinesAndPointsStatusBarMessage(
    Object pointsAmount,
    Object linesAmount,
    Object areaAmount,
  );

  /// The label for the line segment types in the options edit dialog. Used on: MPLineSegmentTypeWidget.build
  ///
  /// In en, this message translates to:
  /// **'Line segments types'**
  String get mpOptionsEditLineSegmentTypes;

  /// Button of the options window of a station point that opens the Rename station dialog. Used on: MPOptionsEditOverlayWindowWidget
  ///
  /// In en, this message translates to:
  /// **'Rename station…'**
  String get mpOptionsEditRenameStation;

  /// The title for the options edit dialog. Used on: _MPScrapOptionsEditWidgetState.build, lib/src/widgets/mp_line_segment_options_edit_overlay_window_widget.dart, lib/src/widgets/mp_options_edit_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get mpOptionsEditTitle;

  /// The label for the all type. Used on: _MPSnapTargetsWidgetState._buildLinePointTargetGroup, _MPSnapTargetsWidgetState._buildPointTargetGroup, lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get mpPLATypeAll;

  /// The title for the area types. Used on: MPPLATypeWidget.build, lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Area types'**
  String get mpPLATypeAreaTitle;

  /// The label for the current type. Used on: lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get mpPLATypeCurrent;

  /// The label for the dropdown select a type. Used on: _MPPLATypeDropdownWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Select a type'**
  String get mpPLATypeDropdownSelectATypeLabel;

  /// The label for the last used type. Used on: lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Last used'**
  String get mpPLATypeLastUsed;

  /// The title for the line types. Used on: MPPLATypeWidget.build, lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Line types'**
  String get mpPLATypeLineTitle;

  /// The label for the most used type. Used on: lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Most used'**
  String get mpPLATypeMostUsed;

  /// The label for the none type. Used on: _MPSnapTargetsWidgetState._buildLinePointTargetGroup, _MPSnapTargetsWidgetState._buildPointTargetGroup
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mpPLATypeNone;

  /// The title for the point types. Used on: MPPLATypeWidget.build, lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Point types'**
  String get mpPLATypePointTitle;

  /// The label for the invalid type. Used on: lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid type'**
  String get mpPLATypeUnknownInvalid;

  /// The label for the unknown type. Used on: lib/src/widgets/mp_pla_type_options_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get mpPLATypeUnknownLabel;

  /// The label for the named scale option. Used on: MPTextToUser._initializePLScaleCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Named'**
  String get mpPLScaleCommandOptionNamed;

  /// The label for the numeric scale option. Used on: MPTextToUser._initializePLScaleCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Numeric'**
  String get mpPLScaleCommandOptionNumeric;

  /// The label for the numeric scale type. Used on: lib/src/widgets/options/mp_pl_scale_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get mpPLScaleNumericLabel;

  /// The label for the ceiling type. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Ceiling'**
  String get mpPassageHeightCeiling;

  /// The label for the ceiling type. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Ceiling'**
  String get mpPassageHeightCeilingLabel;

  /// The label for the depth type. Used on: MPTextToUser._initializePassageHeightModesChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get mpPassageHeightDepth;

  /// The label for the depth type. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get mpPassageHeightDepthLabel;

  /// The warning message for invalid depth. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid depth'**
  String get mpPassageHeightDepthWarning;

  /// The label for the distance between floor and ceiling type. Used on: MPTextToUser._initializePassageHeightModesChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Distance floor ceiling'**
  String get mpPassageHeightDistanceBetweenFloorAndCeiling;

  /// The label for the distance between floor and ceiling type. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Floor to ceiling'**
  String get mpPassageHeightDistanceBetweenFloorAndCeilingLabel;

  /// The label for the distance to ceiling and distance to floor type. Used on: MPTextToUser._initializePassageHeightModesChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Distance to ceiling and to floor'**
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloor;

  /// The label for the distance to ceiling and distance to floor type. Used on: none
  ///
  /// In en, this message translates to:
  /// **'To ceiling/to floor'**
  String get mpPassageHeightDistanceToCeilingAndDistanceToFloorLabel;

  /// The label for the floor type. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get mpPassageHeightFloor;

  /// The label for the floor type. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get mpPassageHeightFloorLabel;

  /// The label for the height type. Used on: MPTextToUser._initializePassageHeightModesChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get mpPassageHeightHeight;

  /// The label for the height type. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get mpPassageHeightHeightLabel;

  /// The warning message for invalid height. Used on: lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid height'**
  String get mpPassageHeightHeightWarning;

  /// The hint for the name field in the person name dialog. Used on: _MPPersonNameInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'\'FirstName Surname\' or \'FirstNames/Surnames\''**
  String get mpPersonNameHint;

  /// The error message for invalid person name format. Used on: _MPPersonNameInputWidgetState.setState
  ///
  /// In en, this message translates to:
  /// **'Invalid person name'**
  String get mpPersonNameInvalidFormatErrorMessage;

  /// The label for the name field in the person name dialog. Used on: _MPPersonNameInputWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get mpPersonNameLabel;

  /// The label for the chimney type. Used on: MPTextToUser._initializePointHeightValueModeAsString
  ///
  /// In en, this message translates to:
  /// **'Chimney'**
  String get mpPointHeightChimney;

  /// The warning message for invalid length. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid length'**
  String get mpPointHeightLengthWarning;

  /// The label for the pit type. Used on: MPTextToUser._initializePointHeightValueModeAsString
  ///
  /// In en, this message translates to:
  /// **'Pit'**
  String get mpPointHeightPit;

  /// The label for the presumed minus type. Used on: MPTextToUser._initializePointHeightValueModeAsString
  ///
  /// In en, this message translates to:
  /// **'Minus presumed (-?)'**
  String get mpPointHeightPresumedMinus;

  /// The label for the presumed plus type. Used on: MPTextToUser._initializePointHeightValueModeAsString
  ///
  /// In en, this message translates to:
  /// **'Plus presumed (+?)'**
  String get mpPointHeightPresumedPlus;

  /// The label for the step type. Used on: MPTextToUser._initializePointHeightValueModeAsString
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get mpPointHeightStep;

  /// The label for the chimney height type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get mpPointHeightValueChimneyLabel;

  /// The label for the height observation type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Chimney height (treated as positive)'**
  String get mpPointHeightValueChimneyObservation;

  /// The label for the pit depth type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Depth'**
  String get mpPointHeightValuePitLabel;

  /// The label for the depth observation type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Pit depth (treated as negative)'**
  String get mpPointHeightValuePitObservation;

  /// The label for the step height type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get mpPointHeightValueStepLabel;

  /// The label for the step observation type. Used on: lib/src/widgets/options/mp_point_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Step height (treated as positive)'**
  String get mpPointHeightValueStepObservation;

  /// The warning message for invalid angle. Used on: MPProjectionOptionWidgetState._updateIsValid
  ///
  /// In en, this message translates to:
  /// **'Invalid angle (0 <= angle < 360)'**
  String get mpProjectionAngleWarning;

  /// The label for the azimuth type. Used on: MPProjectionOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Azimuth'**
  String get mpProjectionElevationAzimuthLabel;

  /// The label for the index type. Used on: MPProjectionOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Index (optional)'**
  String get mpProjectionIndexLabel;

  /// The label for the elevation projection mode. Used on: MPTextToUser._initializeProjectionModeTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get mpProjectionModeElevation;

  /// The label for the extended projection mode. Used on: MPTextToUser._initializeProjectionModeTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Extended'**
  String get mpProjectionModeExtended;

  /// The label for the none projection mode. Used on: MPTextToUser._initializeProjectionModeTypeAsString
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mpProjectionModeNone;

  /// The label for the plan projection mode. Used on: MPTextToUser._initializeProjectionModeTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get mpProjectionModePlan;

  /// Tooltip and menu entry that saves every file with unsaved changes, with or without a tab.
  ///
  /// In en, this message translates to:
  /// **'Save all'**
  String get mpSaveAllTooltip;

  /// The label for the free text scrap type. Used on: lib/src/widgets/options/mp_scrap_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Free text'**
  String get mpScrapFreeText;

  /// The label for the from file scrap type. Used on: lib/src/widgets/options/mp_scrap_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'From file'**
  String get mpScrapFromFile;

  /// The label for the scrap ID type. Used on: lib/src/widgets/options/mp_scrap_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Scrap ID'**
  String get mpScrapLabel;

  /// The label for the real units per drawing point type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real'**
  String get mpScrapScale11Label;

  /// The label for the real to 1 point type. Used on: MPScrapScaleOptionWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Real to 1 point'**
  String get mpScrapScale1ValueLabel;

  /// The label for the real units per drawing point observation type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real units per drawing point'**
  String get mpScrapScale1ValueObservation;

  /// The label for the drawing units per drawing point type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Drawing'**
  String get mpScrapScale21Label;

  /// The label for the real units per drawing point type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real'**
  String get mpScrapScale22Label;

  /// The label for the real units per drawing points observation type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'real units per drawing points'**
  String get mpScrapScale2ValueObservation;

  /// The label for the real to points type. Used on: MPScrapScaleOptionWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Real to points'**
  String get mpScrapScale2ValuesLabel;

  /// The label for the drawing X1 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Draw X1'**
  String get mpScrapScale81Label;

  /// The label for the drawing Y1 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Draw Y1'**
  String get mpScrapScale82Label;

  /// The label for the drawing X2 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Draw X2'**
  String get mpScrapScale83Label;

  /// The label for the drawing Y2 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Draw Y2'**
  String get mpScrapScale84Label;

  /// The label for the real X1 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real X1'**
  String get mpScrapScale85Label;

  /// The label for the real Y1 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real Y1'**
  String get mpScrapScale86Label;

  /// The label for the real X2 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real X2'**
  String get mpScrapScale87Label;

  /// The label for the real Y2 type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real Y2'**
  String get mpScrapScale88Label;

  /// The label for the real coordinates per drawing coordinates observation type. Used on: MPScrapScaleOptionWidgetState._buildFormForOption
  ///
  /// In en, this message translates to:
  /// **'Real coordinates per drawing coordinates'**
  String get mpScrapScale8ValueObservation;

  /// The label for the real to drawing coordinates type. Used on: MPScrapScaleOptionWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Real to drawing coordinates'**
  String get mpScrapScale8ValuesLabel;

  /// The error message for invalid scale reference. Used on: MPScrapScaleOptionWidgetState._updateIsValid
  ///
  /// In en, this message translates to:
  /// **'Invalid scale ref'**
  String get mpScrapScaleInvalidValueError;

  /// The warning message for the scrap option. Used on: lib/src/widgets/options/mp_scrap_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Scrap not set'**
  String get mpScrapWarning;

  /// The abbreviation for seconds unit. Used on: none
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get mpSeconds;

  /// Label for the Mapiah quadratic new line creation method. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Mapiah quadratic'**
  String get mpSettingsEnumNewLineCreationMethodMapiahQuadratic;

  /// Label for the xTherion cubic smooth new line creation method. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'xTherion cubic smooth'**
  String get mpSettingsEnumNewLineCreationMethodXTherionCubicSmooth;

  /// Label for the middle mouse button as the button that pans the TH2 drawing. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Middle button'**
  String get mpSettingsEnumPanMouseButtonMiddle;

  /// Label for the right mouse button as the button that pans the TH2 drawing. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Right button'**
  String get mpSettingsEnumPanMouseButtonRight;

  /// Value of the project tree setting: the files are shown in their folders. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'By folder'**
  String get mpSettingsEnumProjectTreeViewFolder;

  /// Value of the project tree setting: each file is shown under the one that reads it. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'By project structure'**
  String get mpSettingsEnumProjectTreeViewProjectStructure;

  /// Value of the text editor autocomplete setting: the list opens while typing and with Ctrl+Space. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get mpSettingsEnumTextEditorAutocompleteAutomatic;

  /// Value of the text editor autocomplete setting: the list opens only with its shortcut. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Only with {shortcut}'**
  String mpSettingsEnumTextEditorAutocompleteManual(String shortcut);

  /// Value of the text editor autocomplete setting: the list never opens. Used on: enum-backed settings UI
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get mpSettingsEnumTextEditorAutocompleteOff;

  /// No description provided for @mpSettingsEnumVisualizationMethodMapiahPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Mapiah placeholder'**
  String get mpSettingsEnumVisualizationMethodMapiahPlaceholder;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionASF.
  ///
  /// In en, this message translates to:
  /// **'Therion ASF'**
  String get mpSettingsEnumVisualizationMethodTherionASF;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionAUT.
  ///
  /// In en, this message translates to:
  /// **'Therion AUT'**
  String get mpSettingsEnumVisualizationMethodTherionAUT;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionBCRA.
  ///
  /// In en, this message translates to:
  /// **'Therion BCRA'**
  String get mpSettingsEnumVisualizationMethodTherionBCRA;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionDefault.
  ///
  /// In en, this message translates to:
  /// **'Therion (default)'**
  String get mpSettingsEnumVisualizationMethodTherionDefault;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionNSS.
  ///
  /// In en, this message translates to:
  /// **'Therion NSS'**
  String get mpSettingsEnumVisualizationMethodTherionNSS;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionNZSS.
  ///
  /// In en, this message translates to:
  /// **'Therion NZSS'**
  String get mpSettingsEnumVisualizationMethodTherionNZSS;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionSBE.
  ///
  /// In en, this message translates to:
  /// **'Therion SBE'**
  String get mpSettingsEnumVisualizationMethodTherionSBE;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionSKBB.
  ///
  /// In en, this message translates to:
  /// **'Therion SKBB'**
  String get mpSettingsEnumVisualizationMethodTherionSKBB;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionSM.
  ///
  /// In en, this message translates to:
  /// **'Therion SM'**
  String get mpSettingsEnumVisualizationMethodTherionSM;

  /// No description provided for @mpSettingsEnumVisualizationMethodTherionUIS.
  ///
  /// In en, this message translates to:
  /// **'Therion UIS'**
  String get mpSettingsEnumVisualizationMethodTherionUIS;

  /// Validation message for an integer setting outside its allowed range. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from {min} to {max}'**
  String mpSettingsIntegerOutOfRange(int min, int max);

  /// Validation message for invalid integer values in settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid integer'**
  String get mpSettingsInvalidInteger;

  /// Validation message for invalid double values in settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid number'**
  String get mpSettingsInvalidNumber;

  /// The title for the Settings page help dialog. Used on: _MPSettingsPageState.build
  ///
  /// In en, this message translates to:
  /// **'Settings help'**
  String get mpSettingsPageHelpDialogTitle;

  /// The title for the settings page. Used on: _MPSettingsPageState.build, TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get mpSettingsPageTitle;

  /// Section title for main settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get mpSettingsSectionMain;

  /// Section title for the project tree settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Project tree'**
  String get mpSettingsSectionProjectTree;

  /// Section title for TH2 edit settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'TH2 edit'**
  String get mpSettingsSectionTH2Edit;

  /// Section title for text editor settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Text editor'**
  String get mpSettingsSectionTextEditor;

  /// Section title for Therion settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Therion'**
  String get mpSettingsSectionTherion;

  /// Label for the setting of how many minutes pass between auto save backups of files with unsaved changes; 0 turns them off. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Auto save backup interval (minutes)'**
  String get mpSettingsSettingMainAutoSaveIntervalMinutes;

  /// Label for locale setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get mpSettingsSettingMainLocaleID;

  /// Label for the setting of how many projects and files the recent projects/files list keeps. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Recent projects/files'**
  String get mpSettingsSettingMainRecentProjectsCount;

  /// Label for Therion executable path setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Therion executable path'**
  String get mpSettingsSettingMainTherionExecutablePath;

  /// Label for Therion run parameters setting. Used on: lib/src/pages/mp_settings_page.dart, lib/src/widgets/mp_run_therion_dialog_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Therion run parameters'**
  String get mpSettingsSettingMainTherionRunParameters;

  /// Label of the setting for how the project tree is shown by default, by project structure or by folder. Used on: MPSettingsPage._localizedSettingName
  ///
  /// In en, this message translates to:
  /// **'Show project tree'**
  String get mpSettingsSettingProjectTreeDefaultView;

  /// Label for the persisted project tree sidebar width setting. Used on: MPSettingsPage._localizedSettingName
  ///
  /// In en, this message translates to:
  /// **'Project tree width'**
  String get mpSettingsSettingProjectTreeSidebarWidth;

  /// Label for the setting of the opacity, in percent from 0 to 100, of the fill (background, pattern or painted shapes) of areas under the Therion visualization methods. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Area pattern opacity (%)'**
  String get mpSettingsSettingTH2EditAreaPatternOpacityPercent;

  /// Label for the TH2 Therion area symbol unit setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Area symbol unit'**
  String get mpSettingsSettingTH2EditAreaSymbolUnit;

  /// The label for the TH2 edit setting that enables scale, rotate and mirror actions for selected elements. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Enable element transforms'**
  String get mpSettingsSettingTH2EditEnableElementTransforms;

  /// Label for the setting that turns all snapping on or off. Used on: lib/src/pages/mp_settings_page.dart, lib/src/widgets/mp_snap_targets_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Enable snap'**
  String get mpSettingsSettingTH2EditEnableSnap;

  /// Label for enabling the special border used when an element has ID set. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Enable special border for ID set'**
  String get mpSettingsSettingTH2EditEnableSpecialBorderForIDSet;

  /// Label for enabling the special border used on slope lines with no l-size on any line segment. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Enable special border for slope line without l-size'**
  String
  get mpSettingsSettingTH2EditEnableSpecialBorderForSlopeLineWithoutLSize;

  /// Label for enabling the special border used when an element has visibility off. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Enable special border for visibility off'**
  String get mpSettingsSettingTH2EditEnableSpecialBorderForVisibilityOff;

  /// Label for the TH2 edit setting that expands, in the project tree, the scraps of the elements selected on the canvas. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Expand scraps of selected elements in the project tree'**
  String get mpSettingsSettingTH2EditExpandScrapsOfSelectedElements;

  /// Label for the TH2 edit setting that keeps in a .th2 file, instead of deleting them, its lines with fewer than two points, areas without a border and repeated line points. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Keep junk lines'**
  String get mpSettingsSettingTH2EditKeepJunkLines;

  /// Label for the TH2 Therion line symbol unit setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Line symbol unit'**
  String get mpSettingsSettingTH2EditLineSymbolUnit;

  /// Label for TH2 line thickness setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Line thickness'**
  String get mpSettingsSettingTH2EditLineThickness;

  /// Label for the setting with the zoom loupe's magnification, relative to the current zoom. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Loupe magnification'**
  String get mpSettingsSettingTH2EditLoupeMagnification;

  /// Label for the TH2 new line creation method setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'New line creation method'**
  String get mpSettingsSettingTH2EditNewLineCreationMethod;

  /// Label for TH2 edit nudge factor setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Nudge factor'**
  String get mpSettingsSettingTH2EditNudgeFactor;

  /// Label for the TH2 edit setting that opens a .th2 file with warnings in text mode instead of as a drawing. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Open files with warnings in text mode'**
  String get mpSettingsSettingTH2EditOpenFilesWithWarningsInTextMode;

  /// Label for the TH2 edit setting choosing which mouse button pans the drawing when dragged. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Mouse button that pans the drawing'**
  String get mpSettingsSettingTH2EditPanMouseButton;

  /// Label for TH2 point radius setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Point radius'**
  String get mpSettingsSettingTH2EditPointRadius;

  /// Label for the TH2 Therion point symbol unit setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Point symbol unit'**
  String get mpSettingsSettingTH2EditPointSymbolUnit;

  /// Label for TH2 selection tolerance setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Selection tolerance'**
  String get mpSettingsSettingTH2EditSelectionTolerance;

  /// Label for TH2 show direction ticks on non-selected lines setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Show direction ticks on non-selected lines'**
  String get mpSettingsSettingTH2EditShowDirectionTicksOnNonSelectedLines;

  /// Label for TH2 show last used PLA type buttons setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Show last used PLA type buttons'**
  String get mpSettingsSettingTH2EditShowLastUsedPLATypeButtons;

  /// Label for the setting that shows line points on the canvas. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Show line points'**
  String get mpSettingsSettingTH2EditShowLinePoints;

  /// Label for the setting that shows the zoom loupe, a small window over the drawing area with a magnified view centered on the mouse cursor. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Show loupe'**
  String get mpSettingsSettingTH2EditShowLoupe;

  /// Label for TH2 snap angle setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Snap angle'**
  String get mpSettingsSettingTH2EditSnapAngle;

  /// Label for the TH2 edit setting with the multiplier of how far a two-finger trackpad drag moves the drawing. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Two-finger drag speed'**
  String get mpSettingsSettingTH2EditTwoFingerDragSpeed;

  /// Label for the TH2 visualization method setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Visualization method'**
  String get mpSettingsSettingTH2EditVisualizationMethod;

  /// Label for the TH2 edit setting that adds the ID of a scrap to its endscrap line when Mapiah creates or renames the scrap. 'endscrap' is a Therion command and is not translated. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Write the scrap ID on endscrap'**
  String get mpSettingsSettingTH2EditWriteScrapIDOnEndscrap;

  /// Label for the setting that chooses when the text editor autocomplete list opens. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Autocomplete'**
  String get mpSettingsSettingTextEditorAutocomplete;

  /// Label for the setting that makes choosing a block opener, such as survey or scrap, from the text editor autocomplete list also add the block's end line below it. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Autocomplete adds block ends'**
  String get mpSettingsSettingTextEditorAutocompleteBlockEnds;

  /// Label for the setting that chooses the font of the file text in the text editors. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get mpSettingsSettingTextEditorFontFamily;

  /// Label for the text editor font size setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Font size'**
  String get mpSettingsSettingTextEditorFontSize;

  /// Label for the Therion debug log 1 setting. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Debug log 1'**
  String get mpSettingsSettingTherionDebugLog1;

  /// Text editor font setting: the option, and the field's text, for the font that comes with Mapiah. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Noto Sans Mono (built in)'**
  String get mpSettingsTextEditorFontBuiltIn;

  /// Warning under the text editor font setting when the typed font isn't installed. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'This font wasn\'t found; Noto Sans Mono is used instead.'**
  String get mpSettingsTextEditorFontNotFound;

  /// Warning under the text editor font setting when the chosen font's letters have different widths. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'This font isn\'t monospaced; columns and indentation won\'t line up.'**
  String get mpSettingsTextEditorFontNotMonospaced;

  /// Button that adds a background sketch to a scrap from an image file chosen on disk. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Add from file…'**
  String get mpSketchAddFromFileButtonLabel;

  /// Button that opens a menu to add an image already loaded in the file as a background sketch of a scrap. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Add loaded image'**
  String get mpSketchAddLoadedImageButtonLabel;

  /// The error message for invalid coordinate. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid coordinate'**
  String get mpSketchCoordinateInvalid;

  /// The label for the filename type. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get mpSketchFilenameLabel;

  /// Button to remove a background sketch from a scrap. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Remove sketch'**
  String get mpSketchRemoveButtonLabel;

  /// Warning shown when the loaded image picked as a scrap sketch is scaled or rotated. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'This image is scaled or rotated in Mapiah. The scale and rotation aren\'t saved with the sketch, so Therion will use the image at its original size, from its current lower left corner.'**
  String get mpSketchTransformedImageWarning;

  /// The label for the X coordinate type. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'X'**
  String get mpSketchXLabel;

  /// The label for the Y coordinate type. Used on: lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get mpSketchYLabel;

  /// The label for the line point snap. Used on: _MPSnapTargetsWidgetState._buildLinePointTargetGroup
  ///
  /// In en, this message translates to:
  /// **'Line point snap'**
  String get mpSnapLinePointTargetsLabel;

  /// The label for the point snap. Used on: _MPSnapTargetsWidgetState._buildPointTargetGroup
  ///
  /// In en, this message translates to:
  /// **'Point snap'**
  String get mpSnapPointTargetsLabel;

  /// The label for the line point snap target option. Used on: MPTextToUser._initializeSnapLinePointTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Line points'**
  String get mpSnapTargetLinePoint;

  /// The label for the line point by type snap target option. Used on: MPTextToUser._initializeSnapLinePointTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Line points by line type'**
  String get mpSnapTargetLinePointByType;

  /// The label for the none snap target option. Used on: MPTextToUser._initializeSnapLinePointTargetAsString, MPTextToUser._initializeSnapPointTargetAsString
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get mpSnapTargetNone;

  /// The label for the point snap target option. Used on: MPTextToUser._initializeSnapPointTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get mpSnapTargetPoint;

  /// The label for the point by type snap target option. Used on: MPTextToUser._initializeSnapPointTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Points by type'**
  String get mpSnapTargetPointByType;

  /// The label for the grid line snap target option. Used on: MPTextToUser._initializeSnapXVIFileTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Grid lines'**
  String get mpSnapTargetXVIFileGridLine;

  /// The label for the grid line intersection snap target option. Used on: MPTextToUser._initializeSnapXVIFileTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Grid line intersections'**
  String get mpSnapTargetXVIFileGridLineIntersection;

  /// The label for the shot snap target option. Used on: MPTextToUser._initializeSnapXVIFileTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Shots'**
  String get mpSnapTargetXVIFileShot;

  /// The label for the sketch line snap target option. Used on: MPTextToUser._initializeSnapXVIFileTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Sketch lines'**
  String get mpSnapTargetXVIFileSketchLine;

  /// The label for the station snap target option. Used on: MPTextToUser._initializeSnapXVIFileTargetAsString
  ///
  /// In en, this message translates to:
  /// **'Stations'**
  String get mpSnapTargetXVIFileStation;

  /// Title of the window that chooses what new and moved points snap to. Used on: lib/src/widgets/mp_snap_targets_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Snap targets'**
  String get mpSnapTargetsWindowTitle;

  /// The label for enabling snap targets from visible inactive scraps. Used on: _MPSnapTargetsWidgetState._buildInactiveScrapsCheckbox
  ///
  /// In en, this message translates to:
  /// **'Snap to inactive scraps'**
  String get mpSnapToInactiveScraps;

  /// The label for the XVI file snap. Used on: _MPSnapTargetsWidgetState._buildXVIFileTargetGroup
  ///
  /// In en, this message translates to:
  /// **'XVI file snap'**
  String get mpSnapXVIFileTargetsLabel;

  /// The label for the station names prefix type. Used on: lib/src/widgets/options/mp_station_names_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get mpStationNamesPrefixLabel;

  /// The error message for empty station names prefix. Used on: lib/src/widgets/options/mp_station_names_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Prefix empty'**
  String get mpStationNamesPrefixMessageEmpty;

  /// The label for the station names suffix type. Used on: lib/src/widgets/options/mp_station_names_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get mpStationNamesSuffixLabel;

  /// The error message for empty station names suffix. Used on: lib/src/widgets/options/mp_station_names_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Suffix empty'**
  String get mpStationNamesSuffixMessageEmpty;

  /// The warning message for the station type option. Used on: lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station not set'**
  String get mpStationTypeOptionWarning;

  /// The warning message for invalid survey part in station name type option. Used on: lib/src/widgets/options/mp_station_name_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid survey'**
  String get mpStationTypeSurveyInvalidWarning;

  /// The label for the survey part field in station name type option. Used on: lib/src/widgets/options/mp_station_name_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get mpStationTypeSurveyLabel;

  /// The warning message for empty unique part in station name type option. Used on: lib/src/widgets/options/mp_station_name_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station name not set'**
  String get mpStationTypeUniqueEmptyWarning;

  /// The warning message for invalid unique part in station name type option. Used on: lib/src/widgets/options/mp_station_name_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid station name'**
  String get mpStationTypeUniqueInvalidWarning;

  /// The label for the unique part field in station name type option. Used on: lib/src/widgets/options/mp_station_name_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station name'**
  String get mpStationTypeUniqueLabel;

  /// The label for the add field button. Used on: lib/src/widgets/options/mp_stations_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Add field'**
  String get mpStationsAddField;

  /// The error message for empty station name. Used on: lib/src/widgets/options/mp_stations_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station name empty'**
  String get mpStationsNameEmpty;

  /// The label for the station name type. Used on: lib/src/widgets/options/mp_stations_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get mpStationsNameLabel;

  /// The status bar message when editing a line point showing its orientation and length. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_edit_single_line.dart
  ///
  /// In en, this message translates to:
  /// **'Orientation {orientation}°{forcedOrientation}, LSize {lsize}{forcedLSize}'**
  String mpStatusBarMessageEditLinePointOrientationLSize(
    Object orientation,
    Object forcedOrientation,
    Object lsize,
    Object forcedLSize,
  );

  /// The forced label for the status bar message when editing a line point. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_edit_single_line.dart
  ///
  /// In en, this message translates to:
  /// **' (forced)'**
  String get mpStatusBarMessageEditLinePointOrientationLSizeForced;

  /// The status bar message when a single area is selected showing its area borders list. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - {areaBordersCount} area border(s): {areaBordersList}'**
  String mpStatusBarMessageSingleSelectedAreaAreaBordersList(
    Object areaBordersCount,
    Object areaBordersList,
  );

  /// The status bar message when a single area is selected with no area borders. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - no area borders'**
  String get mpStatusBarMessageSingleSelectedAreaNoAreaBorders;

  /// The status bar message when a single area is selected. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **'Area {areaType}'**
  String mpStatusBarMessageSingleSelectedAreaType(Object areaType);

  /// The status bar message when a single element is selected showing its ID. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **', ID: {elementID}'**
  String mpStatusBarMessageSingleSelectedElementID(Object elementID);

  /// Appended to the status bar message when a control point is selected in single line edit mode. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - selected: control point'**
  String get mpStatusBarMessageSingleSelectedElementSelectedControlPoint;

  /// Appended to the status bar message showing how many end points are selected in single line edit mode. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - selected: {count} end point(s)'**
  String mpStatusBarMessageSingleSelectedElementSelectedEndPoints(Object count);

  /// The status bar message when a single element with subtype is selected. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **', subtype {subtype}'**
  String mpStatusBarMessageSingleSelectedElementSubtype(Object subtype);

  /// The status bar message when a single line is selected showing its line segments count. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - {lineSegmentsCount} line segments ({straightLineSegmentsCount} straight, {bezierLineSegmentsCount} Bézier)'**
  String mpStatusBarMessageSingleSelectedLineLineSegmentsCount(
    Object lineSegmentsCount,
    Object straightLineSegmentsCount,
    Object bezierLineSegmentsCount,
  );

  /// The status bar message when a single line is selected with no line segments. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - no line segments'**
  String get mpStatusBarMessageSingleSelectedLineNoLineSegments;

  /// The status bar message when a single line is selected showing its parent area. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **' - border of {parentArea}'**
  String mpStatusBarMessageSingleSelectedLineParentArea(Object parentArea);

  /// The status bar message when a single line is selected. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **'Line {lineType}'**
  String mpStatusBarMessageSingleSelectedLineType(Object lineType);

  /// The status bar message when a single point is selected. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mixins/mp_th2_file_edit_page_single_element_selected_mixin.dart
  ///
  /// In en, this message translates to:
  /// **'Point {pointType}'**
  String mpStatusBarMessageSingleSelectedPointType(Object pointType);

  /// The mouse position shown in the TH2 edit status bar. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'x: {x}, y: {y}'**
  String mpTH2FileEditPageMousePosition(Object x, Object y);

  /// Shown in place of a tab's contents when its editor could not be found (should not happen). Used on: lib/src/widgets/mp_workspace_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Controller not found'**
  String get mpTabControllerNotFound;

  /// The label for the text type. Used on: lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get mpTextTextLabel;

  /// The warning message for the text type option. Used on: lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Text not set'**
  String get mpTextTypeOptionWarning;

  /// Error message shown when Therion command execution fails. Used on: lib/src/auxiliary/mp_flatpak_therion_runner.dart, lib/src/auxiliary/mp_linux_therion_runner.dart, lib/src/auxiliary/mp_macos_therion_runner.dart, lib/src/auxiliary/mp_windows_therion_runner.dart
  ///
  /// In en, this message translates to:
  /// **'Error executing command: {commandLine}'**
  String mpTherionCannotExecuteCommand(Object commandLine);

  /// Title of the dialog, and tooltip of the Run Therion button, when the Therion executable found exits with an error on start. Used on: MPTherionFailsToRunDialogWidget, TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Therion fails to run'**
  String get mpTherionFailsToRun;

  /// Advice below Therion's error output in the Therion fails to run dialog. Used on: MPTherionFailsToRunDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Mapiah can use Therion once it runs in a terminal. A message about a missing shared library (.so or .dll) usually means Therion was built for older versions of your system\'s libraries: reinstall it, or rebuild it if you built it yourself. To use another Therion executable, set its path in Mapiah settings.'**
  String get mpTherionFailsToRunAdvice;

  /// First paragraph of the Therion fails to run dialog, above Therion's own error output. Used on: MPTherionFailsToRunDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Mapiah found Therion at {executable}, but it stops with error code {exitCode} when started. Therion\'s message:'**
  String mpTherionFailsToRunMessage(String executable, int exitCode);

  /// Shown in place of Therion's error output when it wrote none. Used on: MPTherionFailsToRunDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion gave no message.'**
  String get mpTherionFailsToRunNoOutput;

  /// Message shown when a .th or .th2 file was opened through Open project and run Therion or the command line: Therion needs a configuration file, so it did not run. Used on: MPDialogAux.runTherionAndOpenProjectInBackground
  ///
  /// In en, this message translates to:
  /// **'Therion needs a configuration file to run. {fileName} was opened without running Therion.'**
  String mpTherionRunNeedsConfigFile(Object fileName);

  /// The label for the title type. Used on: lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get mpTitleTextLabel;

  /// Message shown when the system has no application to open a clicked link. Used on: lib/src/widgets/mp_url_text_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Cannot open URL: {url}'**
  String mpURLCannotOpen(String url);

  /// Message shown when a clicked link has a malformed address. Used on: lib/src/widgets/mp_url_text_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Invalid URL: {url}'**
  String mpURLInvalid(String url);

  /// Message shown when opening a clicked link fails with an error. Used on: lib/src/widgets/mp_url_text_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Failed to open URL: {url}'**
  String mpURLOpenFailed(String url);

  /// Line introducing the error text in the unexpected error dialog. Used on: MPDialogAux.showUnhandledErrorDialog
  ///
  /// In en, this message translates to:
  /// **'Unhandled exception:'**
  String get mpUnhandledErrorException;

  /// Line introducing the stack trace in the unexpected error dialog. Used on: MPDialogAux.showUnhandledErrorDialog
  ///
  /// In en, this message translates to:
  /// **'Stack trace:'**
  String get mpUnhandledErrorStackTrace;

  /// Title of the dialog shown when an unexpected error happens. Used on: MPDialogAux.showUnhandledErrorDialog
  ///
  /// In en, this message translates to:
  /// **'Unhandled error'**
  String get mpUnhandledErrorTitle;

  /// The label for the unrecognized command option. Used on: lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Unrecognized option'**
  String get mpUnrecognizedCommandOptionTextLabel;

  /// The tooltip of the zoom percentage in the TH2 edit status bar, which the user clicks to type a new zoom. Used on: lib/src/widgets/mp_zoom_percentage_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Click to type a zoom percentage'**
  String get mpZoomPercentageTooltip;

  /// The title of the dialog that says, at startup, that the Mapiah Multiwindow build runs as a single window, under Linux X11. Used on: MPDialogAux.showSingleWindowNotice
  ///
  /// In en, this message translates to:
  /// **'Multiple windows not available'**
  String get multiWindowSingleWindowDialogTitle;

  /// Shown at startup when the Mapiah Multiwindow build runs as a single window, under Linux X11: in a dialog at most once every 24 hours, and otherwise at the bottom of the window. Used on: MPDialogAux.showSingleWindowNotice
  ///
  /// In en, this message translates to:
  /// **'Mapiah Multiwindow runs as a single window here: multiple windows need a Wayland session.'**
  String get multiWindowSingleWindowNotice;

  /// Snackbar message shown when joining lines at coinciding ends finds no joinable ends. Used on: lib/src/controllers/th2_file_edit_split_merge_controller.dart
  ///
  /// In en, this message translates to:
  /// **'No coinciding ends found between selected lines'**
  String get noCoincidingLineExtremitiesFound;

  /// Snackbar message shown when split lines at crossings finds no intersections. Used on: lib/src/controllers/th2_file_edit_split_merge_controller.dart
  ///
  /// In en, this message translates to:
  /// **'No crossings found between selected lines'**
  String get noLinesAtCrossingsFound;

  /// Text of the question asked when the operating system sends a file of another project while a project is open. Used on: MPOpenAnotherProjectDialog
  ///
  /// In en, this message translates to:
  /// **'Mapiah has the project {openProject} open. What do you want to do with {newProject}?'**
  String openAnotherProjectDialogMessage(Object openProject, Object newProject);

  /// Button that starts a second Mapiah with the new project. Used on: MPOpenAnotherProjectDialog
  ///
  /// In en, this message translates to:
  /// **'Open in a new Mapiah window'**
  String get openAnotherProjectDialogNewWindow;

  /// Button that closes the open project and opens the new one. Used on: MPOpenAnotherProjectDialog
  ///
  /// In en, this message translates to:
  /// **'Replace the open project'**
  String get openAnotherProjectDialogReplace;

  /// Title of the question asked when the operating system sends a file of another project while a project is open. Used on: MPOpenAnotherProjectDialog
  ///
  /// In en, this message translates to:
  /// **'Open another project?'**
  String get openAnotherProjectDialogTitle;

  /// Message when files the operating system asked Mapiah to open don't exist. Used on: MPDialogAux
  ///
  /// In en, this message translates to:
  /// **'Files not found: {files}'**
  String openFilesNotFound(Object files);

  /// Message when a second Mapiah couldn't be started. Used on: MPDialogAux
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start a new Mapiah window for {file}.'**
  String openNewMapiahWindowFailed(Object file);

  /// The label for the parsing errors dialog. Used on: MPErrorDialog.build
  ///
  /// In en, this message translates to:
  /// **'Parsing errors'**
  String get parsingErrors;

  /// The label for the non-blocking parsing warnings dialog shown when a file opens despite some content being skipped. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Parsing warnings'**
  String get parsingWarnings;

  /// Shown when a rename had to be given up and the file couldn't get its old name back
  ///
  /// In en, this message translates to:
  /// **'{oldName} is now {newName} on disk, but the project still reads the old name. Rename the file back outside Mapiah.'**
  String projectFileLeftRenamedMessage(String oldName, String newName);

  /// Button that redoes a project command in all the files it changed, at least 2. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Redo in all {count} files'**
  String projectRedoDialogAll(int count);

  /// Button that leaves the rename of the file undone and redoes the next change to its contents. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Redo the next change'**
  String get projectRedoDialogNextChange;

  /// Question asked when redo reaches a project command that changed several files. command: the command's name, such as Rename station. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Redo \"{command}\" in all its files?'**
  String projectRedoDialogTitle(String command);

  /// Shown when the rename of a file can't be redone, only the line of this file
  ///
  /// In en, this message translates to:
  /// **'Only the text of this file was redone: {fileName} keeps its name on disk.'**
  String projectRedoKeepsFileNameMessage(String fileName);

  /// Message after redoing a project command only in one file, because other files prevented the rest. command: the command's name. files: the files' names. Used on: MPProjectUndoAux
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" was redone only in this file. These files changed since, or lost their undo history: {files}.'**
  String projectRedoOnlyHereMessage(String command, String files);

  /// Button that redoes the rename of a file. Its text must differ from the Cancel button beside it. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Redo the rename'**
  String get projectRedoRenameFileDialogButton;

  /// Title of the question before redoing the rename of a file
  ///
  /// In en, this message translates to:
  /// **'Redo \"{command}\"?'**
  String projectRedoRenameFileDialogTitle(String command);

  /// Tooltip for the back action returning from search mode to the project tree. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Back to project tree'**
  String get projectSearchBackToTreeTooltip;

  /// Tooltip for the multi-file search case-sensitivity toggle. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get projectSearchCaseSensitiveTooltip;

  /// Empty state shown when the multi-file search query is empty. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Enter text to search across files.'**
  String get projectSearchEmptyQuery;

  /// Per-file match count shown on a result group header. Used on: THProjectSearchResultWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 match} other {{count} matches}}'**
  String projectSearchFileMatchCount(int count);

  /// One-based line/column label for a match row. Used on: THProjectSearchResultWidget
  ///
  /// In en, this message translates to:
  /// **'Line {line}, column {column}'**
  String projectSearchMatchLocation(int line, int column);

  /// Empty state shown when a multi-file search finds nothing. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'No matches found.'**
  String get projectSearchNoMatches;

  /// Empty state shown for open-tabs scope when no text tabs are open. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'No open text tabs to search.'**
  String get projectSearchNoOpenTabs;

  /// Empty state shown for project scope when no project is loaded. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Open a project to search its files.'**
  String get projectSearchNoProject;

  /// Tooltip for the project sidebar header action that opens multi-file search. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Search in files'**
  String get projectSearchOpenTooltip;

  /// Hint text for the multi-file search query field. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get projectSearchQueryHint;

  /// Warning shown when some files could not be read during search. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 file could not be read} other {{count} files could not be read}}.'**
  String projectSearchReadFailures(int count);

  /// Tooltip for the multi-file search refresh/re-run action. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Refresh search'**
  String get projectSearchRefreshTooltip;

  /// Message shown when Replace All aborts before mutation due to a stale snapshot. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all was cancelled because the search results or project changed. Nothing was modified.'**
  String get projectSearchReplaceAborted;

  /// Label for the multi-file Replace All button. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get projectSearchReplaceAllButton;

  /// Cancel button of the Replace All confirmation dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get projectSearchReplaceCancelButton;

  /// Close button of the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get projectSearchReplaceCompleteCloseButton;

  /// Failed-file line in the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 file could not be saved} other {{count} files could not be saved}}.'**
  String projectSearchReplaceCompleteFailed(int count);

  /// Incomplete-file line in the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 file was not fully saved} other {{count} files were not fully saved}} because newer edits or a project change intervened.'**
  String projectSearchReplaceCompleteIncomplete(int count);

  /// Recovery-tab line in the Replace All completion dialog, including the standalone/no-current-writer case. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 file with unsaved replacements was left open in an editor tab} other {{count} files with unsaved replacements were left open in editor tabs}} for recovery.'**
  String projectSearchReplaceCompleteMaterialized(int count);

  /// Skipped-file line in the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 file was skipped} other {{count} files were skipped}} because its content or project membership changed.'**
  String projectSearchReplaceCompleteSkipped(int count);

  /// Success summary in the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Saved {matchCount, plural, one {1 match} other {{matchCount} matches}} in {fileCount, plural, one {1 file} other {{fileCount} files}}.'**
  String projectSearchReplaceCompleteSummary(int matchCount, int fileCount);

  /// Title of the Replace All completion dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all complete'**
  String get projectSearchReplaceCompleteTitle;

  /// Body of the Replace All confirmation dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace {matchCount, plural, one {1 match} other {{matchCount} matches}} in {fileCount, plural, one {1 file} other {{fileCount} files}}? The affected project files will be saved. To undo it, use Undo in any of these files.'**
  String projectSearchReplaceConfirmBody(int matchCount, int fileCount);

  /// Confirm button of the Replace All confirmation dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get projectSearchReplaceConfirmButton;

  /// Extra line in the Replace All confirmation dialog when search-only matches are excluded. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{matchCount, plural, one {1 search-only match} other {{matchCount} search-only matches}} in {fileCount, plural, one {1 file} other {{fileCount} files}} will not be changed.'**
  String projectSearchReplaceConfirmExcluded(int matchCount, int fileCount);

  /// Title of the Replace All confirmation dialog. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get projectSearchReplaceConfirmTitle;

  /// Explanation shown when Replace All is disabled because every match is search-only. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'All matches are in search-only files, so Replace all is unavailable.'**
  String get projectSearchReplaceOnlyStandalone;

  /// Message shown when Replace All preflight checks fail. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace all could not start because one or more files failed pre-checks. Nothing was modified.'**
  String get projectSearchReplacePreflightFailed;

  /// Hint text for the multi-file search replacement field. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get projectSearchReplacementHint;

  /// Progress label shown while a multi-file Replace All runs. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Replacing…'**
  String get projectSearchReplacing;

  /// Label for the multi-file search scope selector. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Scope'**
  String get projectSearchScopeLabel;

  /// Multi-file search scope: all open thconfig/.th text tabs. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Open text tabs'**
  String get projectSearchScopeOpenTabs;

  /// Multi-file search scope: all writable files in the loaded project. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Project files'**
  String get projectSearchScopeProjectFiles;

  /// Progress label shown while a multi-file search runs. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get projectSearchSearching;

  /// Badge on a result group for a file outside the loaded project. Used on: THProjectSearchResultWidget
  ///
  /// In en, this message translates to:
  /// **'Search only'**
  String get projectSearchStandaloneIndicator;

  /// Tooltip explaining the search-only indicator. Used on: THProjectSearchResultWidget
  ///
  /// In en, this message translates to:
  /// **'This file is not part of the loaded project. You can open it and navigate to matches, but Replace all will not modify or save it.'**
  String get projectSearchStandaloneTooltip;

  /// Compact result summary for multi-file search. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'{matchCount, plural, one {1 match} other {{matchCount} matches}} in {fileCount, plural, one {1 file} other {{fileCount} files}}'**
  String projectSearchSummary(int matchCount, int fileCount);

  /// Title of the multi-file search sidebar view. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Search in files'**
  String get projectSearchTitle;

  /// Tooltip for the multi-file search replace-row expand/collapse control. Used on: THProjectSearchWidget
  ///
  /// In en, this message translates to:
  /// **'Toggle replace'**
  String get projectSearchToggleReplaceTooltip;

  /// Tooltip for the button that closes the currently loaded project. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Close project'**
  String get projectTreeCloseProjectTooltip;

  /// Tooltip for the button that collapses the project tree sidebar. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Collapse project tree'**
  String get projectTreeCollapseSidebarTooltip;

  /// Project tree right-click entry that opens the coordinate systems dialog.
  ///
  /// In en, this message translates to:
  /// **'Coordinate systems…'**
  String get projectTreeCoordinateSystems;

  /// Entry of the right-click menu of the files not included in the project that copies the paths of the selected ones. Used on: MPFileLocationAux
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copy path} other{Copy {count} paths}}'**
  String projectTreeCopyPaths(int count);

  /// Project tree row menu entry of a missing .th or .th2 file that creates it. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Create file'**
  String get projectTreeCreateMissingFile;

  /// Shown when creating a missing file from its project tree row failed. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create {path}: {error}'**
  String projectTreeCreateMissingFileFailed(Object path, Object error);

  /// Message shown in the project tree sidebar when no project is open. Used on: THProjectTreeWidget._buildEmptyState
  ///
  /// In en, this message translates to:
  /// **'No project open'**
  String get projectTreeEmptyState;

  /// Project tree row menu entry that opens the Equate stations dialog. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Equate stations…'**
  String get projectTreeEquateStations;

  /// Summary text for project parse errors. Used on: _THProjectTreeErrorSummaryState.build
  ///
  /// In en, this message translates to:
  /// **'Project errors: {count}'**
  String projectTreeErrorSummary(int count);

  /// Line of the list of project errors: the file's path from the project's folder, then the error. Used on: _THProjectTreeErrorSummaryState
  ///
  /// In en, this message translates to:
  /// **'{file}: {message}'**
  String projectTreeErrorSummaryLine(String file, String message);

  /// Tooltip for the thin rail button that expands the project tree sidebar. Used on: TH2FileTabsPage body
  ///
  /// In en, this message translates to:
  /// **'Expand project tree'**
  String get projectTreeExpandSidebarTooltip;

  /// Project tree row menu entry that opens the Fix station dialog. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Fix station…'**
  String get projectTreeFixStation;

  /// Shown when the file to include is already read by the including file. Used on: MPDialogAux.includeExistingProjectFile
  ///
  /// In en, this message translates to:
  /// **'{file} is already included there.'**
  String projectTreeIncludeAlreadyIncluded(Object file);

  /// Button of the scrap id question that includes the file anyway. Used on: MPDialogAux.includeExistingProjectFile
  ///
  /// In en, this message translates to:
  /// **'Include anyway'**
  String get projectTreeIncludeAnyway;

  /// Last entry of an Include existing file submenu when it lists every file: opens a list of them with checkboxes to include several at once. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Choose several…'**
  String get projectTreeIncludeExistingChooseSeveral;

  /// Project tree row submenu listing not-included files to include with a line right after the row's element. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include existing file after'**
  String get projectTreeIncludeExistingFileAfter;

  /// Project tree row submenu listing not-included files to include with a line right before the row's element. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include existing file before'**
  String get projectTreeIncludeExistingFileBefore;

  /// Project tree row submenu listing not-included files to include with a line inside the row's file or survey. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include existing file inside'**
  String get projectTreeIncludeExistingFileInside;

  /// Last entry of an Include existing file submenu when there are more files than it lists; opens a list of them all. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'More…'**
  String get projectTreeIncludeExistingMore;

  /// Hint of the filter field of the dialog that lists the not-included files. Used on: MPUnincludedFilePickerDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get projectTreeIncludeExistingPickerFilterHint;

  /// Button of the dialog that lists the not-included files: includes the checked files. Used on: MPUnincludedFilePickerDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Include} =1{Include 1 file} other{Include {count} files}}'**
  String projectTreeIncludeExistingPickerInclude(int count);

  /// Tooltip of the checkbox above the list of not-included files that checks or unchecks every file the filter shows. Used on: MPUnincludedFilePickerDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Select all shown'**
  String get projectTreeIncludeExistingPickerSelectAll;

  /// Title of the dialog that lists every not-included file to choose one. Used on: MPUnincludedFilePickerDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Include existing file'**
  String get projectTreeIncludeExistingPickerTitle;

  /// Shown when the not-included file to include was deleted meanwhile. Used on: MPDialogAux.includeExistingProjectFile
  ///
  /// In en, this message translates to:
  /// **'{file} no longer exists.'**
  String projectTreeIncludeFileMissing(Object file);

  /// Menu entry and button tooltip that includes a not-included file at its default place, the file or survey named. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'Include in {file}'**
  String projectTreeIncludeIn(Object file);

  /// Submenu of a not-included file row listing every place it can be included in. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'Include in…'**
  String get projectTreeIncludeInMenu;

  /// Project tree row submenu that adds a new .th or .th2 file with a line right after the row's element. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include new file after'**
  String get projectTreeIncludeNewFileAfter;

  /// Project tree row submenu that adds a new .th or .th2 file with a line right before the row's element. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include new file before'**
  String get projectTreeIncludeNewFileBefore;

  /// Project tree row submenu that adds a new .th or .th2 file with a line inside the row's file or survey. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Include new file inside'**
  String get projectTreeIncludeNewFileInside;

  /// Shown when several not-included files are included at their default places and one of them has none. Used on: MPDialogAux.includeExistingProjectFilesAtDefaultPlaces
  ///
  /// In en, this message translates to:
  /// **'{file} has no default place in the project: use Include in….'**
  String projectTreeIncludeNoDefaultPlace(Object file);

  /// Question asked before including a .th2 file whose scrap ids are already used where it would be included; ids is a comma separated list. Used on: MPDialogAux.includeExistingProjectFile
  ///
  /// In en, this message translates to:
  /// **'{file} has scraps whose IDs are already used where it would be included: {ids}. Therion will report an error until they are renamed. Include it anyway?'**
  String projectTreeIncludeScrapClashMessage(Object file, Object ids);

  /// Title of the question asked before including a .th2 file whose scrap ids are already used where it would be included. Used on: MPDialogAux.includeExistingProjectFile
  ///
  /// In en, this message translates to:
  /// **'Scrap IDs already used'**
  String get projectTreeIncludeScrapClashTitle;

  /// Menu entry and button tooltip that includes the selected not-included files, each at its own default place, when those places differ. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'Include {count} files, each at its default place'**
  String projectTreeIncludeSeveralAtDefaultPlaces(int count);

  /// Menu entry and button tooltip that includes the selected not-included files in the file or survey named, their common default place or the one chosen. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'Include {count} files in {file}'**
  String projectTreeIncludeSeveralIn(int count, Object file);

  /// A survey as a place to include a file in: "survey" is the Therion keyword, then the survey name and the file it is in. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'survey {survey} ({file})'**
  String projectTreeIncludeTargetSurvey(Object survey, Object file);

  /// Entry of the project tree's row menus, and tooltip of the canvas button for the selected points and lines, that open the Join dialog, which writes a Therion join line. Used on: THProjectTreeNodeWidget, TH2ElementTreeRowWidget, TH2FileEditNonEmptySelectionContextFABsPanel
  ///
  /// In en, this message translates to:
  /// **'Join…'**
  String get projectTreeJoin;

  /// Project tree row menu entry that opens the list of join lines. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Joins…'**
  String get projectTreeJoins;

  /// Shown when the including file already reads the new file path. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This file is already included here.'**
  String get projectTreeNewFileAlreadyIncluded;

  /// Title of the folder picker of the New file dialog. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Choose where to create the file'**
  String get projectTreeNewFileChooseFolderDialogTitle;

  /// Shown when writing the new file failed. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the file: {error}'**
  String projectTreeNewFileCreateFailed(Object error);

  /// Title of the dialog that creates a new file inside the project; extension is .th or .th2. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'New {extension} file'**
  String projectTreeNewFileDialogTitle(Object extension);

  /// Shown when the new file path already exists. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'A file or folder with this name already exists here.'**
  String get projectTreeNewFileExists;

  /// Label of the folder the new file is created in. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get projectTreeNewFileFolderLabel;

  /// Preview of the line that includes the new file and where it goes. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Adds \"{line}\" to {file}, on line {lineNumber}.'**
  String projectTreeNewFileIncludeLine(
    Object line,
    Object file,
    int lineNumber,
  );

  /// Note that the including file gets an unsaved change. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} must then be saved for Therion to read the new file.'**
  String projectTreeNewFileIncludeLineUnsaved(Object file);

  /// Label of the new file name field, without extension; the name is also its survey or scrap id. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get projectTreeNewFileNameLabel;

  /// Shown when the include line has no place, as after a block without its closing line. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'There\'s no place for the include line here.'**
  String get projectTreeNewFileNoPlace;

  /// Shown when the project changed while the new file was being added. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The project changed meanwhile. Try again.'**
  String get projectTreeNewFileProjectChanged;

  /// The id of the scrap a new .th2 file starts with. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Its scrap: {scrapID}'**
  String projectTreeNewFileScrapID(Object scrapID);

  /// Caption above the path of the new file. Used on: MPNewProjectFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'File to be created:'**
  String get projectTreeNewFileToBeCreated;

  /// Button that opens the folder picker for the new project's location. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Browse…'**
  String get projectTreeNewProjectBrowse;

  /// Label for the button that creates a new project, shown in the empty project tree sidebar. Used on: THProjectTreeWidget._buildEmptyState
  ///
  /// In en, this message translates to:
  /// **'New project'**
  String get projectTreeNewProjectButton;

  /// Title of the folder picker that chooses the new project's folder. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Choose the project folder'**
  String get projectTreeNewProjectChooseLocationDialogTitle;

  /// Shown in the New project dialog when creating the folder or a file failed. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the project: {error}'**
  String projectTreeNewProjectCreateFailed(Object error);

  /// Button of the New project dialog that creates a folder and chooses it as the project folder, and title of the dialog that asks for its name. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get projectTreeNewProjectCreateFolder;

  /// Shown in the Create folder dialog when creating the folder failed. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the folder: {error}'**
  String projectTreeNewProjectCreateFolderFailed(Object error);

  /// Says in which folder Create folder makes the new folder. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Inside {folder}'**
  String projectTreeNewProjectCreateFolderIn(Object folder);

  /// Caption above the paths a new project will create. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Files to be created:'**
  String get projectTreeNewProjectFilesToBeCreated;

  /// Shown when the chosen project folder already has entries named like the starter files. files: their names, separated by commas. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The folder already has {files}.'**
  String projectTreeNewProjectFolderClashes(Object files);

  /// Label of the chosen project folder; its name is the project's name. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Project folder'**
  String get projectTreeNewProjectFolderLabel;

  /// Shown when the chosen project folder doesn't exist any more. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The folder doesn\'t exist.'**
  String get projectTreeNewProjectFolderMissing;

  /// Helper text under the folder name field of the Create folder dialog. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The folder\'s name is also the project\'s name.'**
  String get projectTreeNewProjectFolderNameHelper;

  /// Label of the name field of the Create folder dialog. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get projectTreeNewProjectFolderNameLabel;

  /// Shown in the Create folder dialog when the name is already taken in the parent folder. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'A file or folder with this name already exists here.'**
  String get projectTreeNewProjectFolderNameTaken;

  /// Shown when the new project name is empty. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get projectTreeNewProjectNameEmpty;

  /// Shown when the new project name has characters a Therion id can't have. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Use only unaccented letters, digits, \"_\" and \"-\".'**
  String get projectTreeNewProjectNameInvalidCharacters;

  /// Label of the new project's name, which is the chosen folder's name. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Project name'**
  String get projectTreeNewProjectNameLabel;

  /// Shown when the new project name starts with a dash. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The name can\'t start with \"-\".'**
  String get projectTreeNewProjectNameStartsWithDash;

  /// Shown when the new project name is too long. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters.'**
  String projectTreeNewProjectNameTooLong(Object max);

  /// Shown in the New project dialog before a folder is chosen. Used on: MPNewProjectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No folder chosen. Choose one with Browse… or Create folder.'**
  String get projectTreeNewProjectNoFolder;

  /// Item of the Include new file submenus that creates a .th2 file. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'.th2 file…'**
  String get projectTreeNewTH2File;

  /// Item of the Include new file submenus that creates a .th file. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'.th file…'**
  String get projectTreeNewTHFile;

  /// Entry of the right-click menu of files and tabs that shows the file in the system's file manager. Used on: MPFileLocationAux
  ///
  /// In en, this message translates to:
  /// **'Open containing folder'**
  String get projectTreeOpenContainingFolder;

  /// Message when no file manager could open the folder of a file. Used on: MPFileLocationAux
  ///
  /// In en, this message translates to:
  /// **'The folder couldn\'t be opened: {folder}'**
  String projectTreeOpenContainingFolderFailed(String folder);

  /// Entry of the right-click menu of the folders of the project tree that opens the folder in the system's file manager. Used on: MPFileLocationAux
  ///
  /// In en, this message translates to:
  /// **'Open folder'**
  String get projectTreeOpenFolder;

  /// Label for the button that opens a project or a .th/.th2 file from the empty project tree sidebar. Used on: THProjectTreeWidget._buildEmptyState
  ///
  /// In en, this message translates to:
  /// **'Open project/file'**
  String get projectTreeOpenProjectButton;

  /// Shown instead of the folder of a recent project whose file doesn't exist. Used on: THProjectTreeWidget
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get projectTreeRecentProjectNotFound;

  /// Caption of the recent projects/files list in the empty project tree. Used on: THProjectTreeRecentProjectsList
  ///
  /// In en, this message translates to:
  /// **'Recent projects/files'**
  String get projectTreeRecentProjectsCaption;

  /// Menu item that empties the recent projects list. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Clear list'**
  String get projectTreeRecentProjectsClear;

  /// Tooltip of the project tree header button that opens the recent projects/files menu. Used on: THProjectTreeRecentProjectsButton
  ///
  /// In en, this message translates to:
  /// **'Open recent project/file'**
  String get projectTreeRecentProjectsTooltip;

  /// Project tree right-click entry of the root file that redoes, in all its files, the last project command that changed several. command: the command's name, such as Rename station. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Redo \'{command}\''**
  String projectTreeRedoCommand(String command);

  /// Tooltip for the button that reloads the currently loaded project from disk. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Refresh project'**
  String get projectTreeRefreshProjectTooltip;

  /// Project tree row menu entry that comments out the row's include line.
  ///
  /// In en, this message translates to:
  /// **'Remove from project'**
  String get projectTreeRemoveFromProject;

  /// Text of the question asked before removing a .th file from the project.
  ///
  /// In en, this message translates to:
  /// **'Therion will no longer read {file}. The file stays on disk, and its line is commented out.'**
  String projectTreeRemoveFromProjectMessage(String file);

  /// Text of the question asked before removing a .th file that reads other files from the project.
  ///
  /// In en, this message translates to:
  /// **'Therion will no longer read {file}, nor {count, plural, =1{the file it reads} other{the {count} files it reads}}. The files stay on disk, and the line is commented out.'**
  String projectTreeRemoveFromProjectMessageWithFiles(String file, int count);

  /// Message when a file can't be removed from the project.
  ///
  /// In en, this message translates to:
  /// **'This row has no include line to comment out.'**
  String get projectTreeRemoveFromProjectNoLine;

  /// Button that removes a file from the project.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get projectTreeRemoveFromProjectRemove;

  /// Button that saves the files leaving the project, then removes the file from it.
  ///
  /// In en, this message translates to:
  /// **'Save and remove'**
  String get projectTreeRemoveFromProjectSaveAndRemove;

  /// Message after removing a file that another line still reads.
  ///
  /// In en, this message translates to:
  /// **'{file} is still read by {includingFile}, line {line}.'**
  String projectTreeRemoveFromProjectStillRead(
    String file,
    String includingFile,
    int line,
  );

  /// Title of the question asked before removing a .th file from the project.
  ///
  /// In en, this message translates to:
  /// **'Remove from the project?'**
  String get projectTreeRemoveFromProjectTitle;

  /// Added to the removal question when files leaving the project have unsaved changes.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes in {files} are saved first.'**
  String projectTreeRemoveFromProjectUnsaved(String files);

  /// Command of the project tree and of the Project menu of macOS that renames a file of the project. Used on: THProjectTreeNodeWidget, MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Rename file…'**
  String get projectTreeRenameFile;

  /// Entry of the row menus of files and scraps, and button of the scrap options window, that open the Rename scrap dialog. Used on: THProjectTreeNodeWidget, TH2ElementTreeRowWidget, MPScrapOptionsEditWidget
  ///
  /// In en, this message translates to:
  /// **'Rename scrap…'**
  String get projectTreeRenameScrap;

  /// Project tree row menu entry that opens the Rename station dialog. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Rename station…'**
  String get projectTreeRenameStation;

  /// Project tree row menu entry that opens the Rename survey dialog. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Rename survey…'**
  String get projectTreeRenameSurvey;

  /// Label for the button that picks a project file and runs Therion against it, shown in the empty project tree sidebar. Used on: THProjectTreeWidget._buildEmptyState
  ///
  /// In en, this message translates to:
  /// **'Run Therion'**
  String get projectTreeRunTherionButton;

  /// Hint text for the field that filters the project tree rows by label (it does not search inside files). Used on: _THProjectTreeSearchFieldState.build
  ///
  /// In en, this message translates to:
  /// **'Filter tree'**
  String get projectTreeSearchHint;

  /// Dialog title for selecting a thconfig, .th or .th2 file to open. Used on: MPDialogAux.pickProjectFile, MPDialogAux.pickProjectFileAndRunTherion
  ///
  /// In en, this message translates to:
  /// **'Select Therion project or file'**
  String get projectTreeSelectProjectDialogTitle;

  /// Tooltip of the button, and entry of the View menu of macOS, that shows the files of the project tree in their folders. Used on: THProjectTreeWidget, MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Show project tree by folder'**
  String get projectTreeShowByFolder;

  /// Tooltip of the button, and entry of the View menu of macOS, that shows each file of the project tree under the one that reads it. Used on: THProjectTreeWidget, MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Show project tree by project structure'**
  String get projectTreeShowByProjectStructure;

  /// Title shown in the project tree sidebar header. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projectTreeTitle;

  /// Project tree right-click entry of the root file that undoes, in all its files, the last project command that changed several. command: the command's name, such as Rename station. Used on: THProjectTreeNodeWidget
  ///
  /// In en, this message translates to:
  /// **'Undo \'{command}\''**
  String projectTreeUndoCommand(String command);

  /// Heading of the project tree section listing the .th and .th2 files in the project folder that the project does not read. Used on: THProjectUnincludedHeaderWidget
  ///
  /// In en, this message translates to:
  /// **'Not included in the project ({count})'**
  String projectTreeUnincludedHeader(int count);

  /// Menu entry of the not-included section heading that searches the project folder again. Used on: THProjectUnincludedHeaderWidget
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get projectTreeUnincludedRefresh;

  /// Tooltip of a not-included file row. Used on: THProjectUnincludedFileRowWidget
  ///
  /// In en, this message translates to:
  /// **'Not included in the project: Therion doesn\'t read this file.'**
  String get projectTreeUnincludedTooltip;

  /// Last row of the not-included section when the project folder was too big to search completely. Used on: THProjectTreeWidget
  ///
  /// In en, this message translates to:
  /// **'Not every folder was searched'**
  String get projectTreeUnincludedTruncated;

  /// Message when a project command couldn't be undone or redone in all its files, so it wasn't in any. files: the files' names. Used on: MPProjectUndoAux
  ///
  /// In en, this message translates to:
  /// **'No file was changed. These files changed since, or lost their undo history: {files}.'**
  String projectUndoBlockedMessage(String files);

  /// Button that undoes a project command in all the files it changed, at least 2. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Undo in all {count} files'**
  String projectUndoDialogAll(int count);

  /// What undoing or redoing the rename of a file does on disk
  ///
  /// In en, this message translates to:
  /// **'{oldName} is renamed to {newName} on disk at once.'**
  String projectUndoDialogFileRename(String oldName, String newName);

  /// Heading of the list of files a project command changed, at least 2. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'It changed {count} files:'**
  String projectUndoDialogFiles(int count);

  /// Button that undoes, or redoes, a project command only in the file where undo was asked for. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Only in this file'**
  String get projectUndoDialogOnlyHere;

  /// Button that keeps the rename of the file and undoes the change made to its contents before it. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Undo the previous change'**
  String get projectUndoDialogPreviousChange;

  /// Question asked when undo reaches a project command that changed several files. command: the command's name, such as Rename station. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Undo \"{command}\" in all its files?'**
  String projectUndoDialogTitle(String command);

  /// Above the names of the files that read the renamed one
  ///
  /// In en, this message translates to:
  /// **'These files also change, without being saved:'**
  String get projectUndoDialogUnsavedFiles;

  /// Shown when undo or redo, asked for in a renamed file, can't rename it. Used on: MPProjectUndoAux
  ///
  /// In en, this message translates to:
  /// **'{fileName} keeps its name: a file that reads it changed since, or its other name is taken.'**
  String projectUndoFileKeepsNameMessage(String fileName);

  /// Shown when undoing or redoing the rename of a file fails
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed, because {fileName} couldn\'t be renamed on disk.'**
  String projectUndoFileNotRenamedMessage(String fileName);

  /// Shown when the rename of a file can't be undone, only the line of this file
  ///
  /// In en, this message translates to:
  /// **'Only the text of this file was undone: {fileName} keeps its name on disk.'**
  String projectUndoKeepsFileNameMessage(String fileName);

  /// Message when a project command couldn't be undone or redone because a file was being saved. Used on: MPProjectUndoAux
  ///
  /// In en, this message translates to:
  /// **'No file was changed, because a file was busy. Try again.'**
  String get projectUndoNotNowMessage;

  /// Message after undoing a project command only in one file, because other files prevented the rest. command: the command's name. files: the files' names. Used on: MPProjectUndoAux
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" was undone only in this file. These files changed since, or lost their undo history: {files}.'**
  String projectUndoOnlyHereMessage(String command, String files);

  /// Button that undoes the rename of a file. Its text must differ from the Cancel button beside it. Used on: MPProjectUndoDialog
  ///
  /// In en, this message translates to:
  /// **'Undo the rename'**
  String get projectUndoRenameFileDialogButton;

  /// Title of the question before undoing the rename of a file
  ///
  /// In en, this message translates to:
  /// **'Undo \"{command}\"?'**
  String projectUndoRenameFileDialogTitle(String command);

  /// Error of the rename file dialog. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The file wasn\'t renamed, because Therion is running or a file is being read or saved. Try again afterwards.'**
  String get renameFileBusy;

  /// Title of the rename file dialog. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename {fileName}'**
  String renameFileDialogTitle(String fileName);

  /// Error of the rename file dialog without a name. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Type a name.'**
  String get renameFileEmptyName;

  /// Error of the rename file dialog for characters or names the system doesn't accept. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'A file can\'t have this name.'**
  String get renameFileInvalidName;

  /// Error of the rename file dialog. place: the file and line, such as cave.th:3. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Mapiah can\'t change the line that reads the file: {place}.'**
  String renameFileLineNotUnderstood(String place);

  /// Error of the rename file dialog when the name is used on disk, by an open tab or by a missing file of the project. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This folder, or the project, already has a file or folder with this name.'**
  String get renameFileNameTaken;

  /// Label of the new name field of the rename file dialog. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get renameFileNewNameLabel;

  /// Error of the rename file dialog. place: the file and line, such as cave.th:3. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The encoding of the file that reads it can\'t write this name: {place}.'**
  String renameFileNotInEncoding(String place);

  /// Error of the rename file dialog. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The file wasn\'t renamed, because the project couldn\'t be read with the new name.'**
  String get renameFileNotParsed;

  /// Error of the rename file dialog when the project changed since it opened. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This file is no longer part of the project.'**
  String get renameFileNotRenameable;

  /// Error of the rename file dialog. error: what the system says. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The file couldn\'t be renamed on disk: {error}'**
  String renameFileNotRenamedOnDisk(String error);

  /// Error of the rename file dialog. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The name of a configuration file can\'t end in .th or .th2: Mapiah would take it for another kind of file.'**
  String get renameFileOtherKind;

  /// Error of the rename file dialog when the search path of Therion leads a line to another file. place: the file and line, such as cave.th:3. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'With this name, Therion would read the wrong file in {place}, because of the folders it searches.'**
  String renameFileReadsAnotherFile(String place);

  /// Error of the rename file dialog when the name is the current one. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This is already the file\'s name.'**
  String get renameFileSameName;

  /// Under the lines the rename of a file changes. Used on: MPRenameFileDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The changed files stay unsaved. Save them: until then, the project on disk still reads the old name, and Therion won\'t find the file.'**
  String get renameFileUnsaved;

  /// Shown over a moving bar while a rename dialog looks for everything a rename changes, which takes a while in a big project. Used on: MPRenameNameDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Looking for the changes…'**
  String get renameLookingForChanges;

  /// Title of the rename scrap dialog. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename scrap'**
  String get renameScrapDialogTitle;

  /// Warning of the rename scrap dialog when the endscrap line loses its ID, because Therion doesn't accept the new one there. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept this ID on endscrap, so it will be removed from there. Nothing else depends on it.'**
  String get renameScrapEndscrapWarning;

  /// Error of the rename scrap dialog when the rename failed. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The scrap couldn\'t be renamed.'**
  String get renameScrapFailed;

  /// Error under the new ID field of the rename scrap dialog when another object has the ID, with its file and line. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{kind, select, area{An area} centreline{A centreline} line{A line} map{A map} point{A point} scrap{A scrap} station{A station} survey{A survey} other{Another object}} of the same survey already has this ID: {place}.'**
  String renameScrapIDTaken(String kind, String place);

  /// Error under the new ID field of the rename scrap dialog when Therion doesn't accept the ID. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept this ID: use letters without accents, digits, _, - and /, and, after the first character, also \', *, +, comma and period.'**
  String get renameScrapInvalidID;

  /// Helper under the new ID field of the rename scrap dialog: the ID goes without its survey. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Only the scrap\'s own ID: it stays where it is.'**
  String get renameScrapNewIDHelper;

  /// Label of the new ID field of the rename scrap dialog. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'New ID'**
  String get renameScrapNewIDLabel;

  /// Error under the new ID field of the rename scrap dialog when not even the scrap's line was found. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The project\'s files don\'t have this scrap.'**
  String get renameScrapNoReferences;

  /// Error under the new ID field of the rename scrap dialog when the new ID is the current one. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This is already the scrap\'s ID.'**
  String get renameScrapSameID;

  /// Label of the scrap field of the rename scrap dialog. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Scrap'**
  String get renameScrapScrapLabel;

  /// Error under the scrap field of the rename scrap dialog when its text names no scrap, or several. Used on: MPRenameScrapDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No scrap of the project has this ID.'**
  String get renameScrapUnknownScrap;

  /// Checkbox confirming a rename to a name already used. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename anyway'**
  String get renameStationConfirmMerge;

  /// Title of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename station'**
  String get renameStationDialogTitle;

  /// Error of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The station couldn\'t be renamed.'**
  String get renameStationFailed;

  /// Error under the new name field of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept this name: use letters, digits, _, - and /, and, after the first character, also \', *, +, comma and period.'**
  String get renameStationInvalidName;

  /// Warning of the rename station dialog when the new name is already used. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{station} already exists: renaming makes the two one station.'**
  String renameStationMerges(Object station);

  /// Helper under the new name field of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Without the survey: the station stays in its survey.'**
  String get renameStationNewNameHelper;

  /// Label of the new name field of the rename station dialog. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get renameStationNewNameLabel;

  /// Error of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No file of the project names this station.'**
  String get renameStationNoReferences;

  /// Error of the rename station dialog when a centreline or scrap adds a prefix or suffix the new name lacks. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} adds a station-names prefix or suffix this name doesn\'t have.'**
  String renameStationPrefixMismatch(Object file);

  /// Heading of the list of changes of the rename station dialog. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change:} other{{count} changes:}}'**
  String renameStationPreview(int count);

  /// Button of the rename station dialog. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameStationRenameButton;

  /// Error under the new name field of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This is already the station\'s name.'**
  String get renameStationSameName;

  /// Label of the station field of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get renameStationStationLabel;

  /// Error of the rename station dialog when a .th2 file can't be loaded. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} couldn\'t be read.'**
  String renameStationTH2NotLoaded(Object file);

  /// Error of the rename station dialog when a .th2 file in text mode can't leave it. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{file} is in text mode, with problems: fix them, then rename again.'**
  String renameStationTH2TextHasProblems(Object file);

  /// Error under the station field of the rename station dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No station of the project has this name.'**
  String get renameStationUnknownStation;

  /// Notice under the list of changes of the rename station dialog. Also used by the rename survey dialog. Used on: MPRenameStationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The changed files stay unsaved.'**
  String get renameStationUnsaved;

  /// Title of the rename survey dialog. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Rename survey'**
  String get renameSurveyDialogTitle;

  /// Error of the rename survey dialog when the rename failed. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The survey couldn\'t be renamed.'**
  String get renameSurveyFailed;

  /// Error under the new name field of the rename survey dialog when Therion doesn't accept the name as a survey id. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept this name: use letters without accents, digits, _ and /, and, after the first character, also -.'**
  String get renameSurveyInvalidName;

  /// Helper under the new name field of the rename survey dialog: the new name is the survey's own id, without its parent surveys. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Only the survey\'s own name: it stays where it is.'**
  String get renameSurveyNewNameHelper;

  /// Error under the new name field of the rename survey dialog when not even the survey's line was found. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'The project\'s files don\'t have this survey.'**
  String get renameSurveyNoReferences;

  /// Error under the new name field of the rename survey dialog when the new name is the current one. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'This is already the survey\'s name.'**
  String get renameSurveySameName;

  /// Error under the new name field of the rename survey dialog when a survey with the same parent already has the new name. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Another survey in the same place already has this name.'**
  String get renameSurveySiblingExists;

  /// Label of the survey field of the rename survey dialog. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get renameSurveySurveyLabel;

  /// Error under the survey field of the rename survey dialog when its text names no survey of the project. Used on: MPRenameSurveyDialogWidget
  ///
  /// In en, this message translates to:
  /// **'No survey of the project has this name.'**
  String get renameSurveyUnknownSurvey;

  /// Accept button label in the telemetry consent dialog. Used on: lib/src/widgets/mp_telemetry_consent_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Yes, participate'**
  String get telemetryConsentDialogAccept;

  /// Body text of the telemetry consent dialog. Used on: lib/src/widgets/mp_telemetry_consent_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Mapiah can collect anonymous, aggregated usage data to help improve the app. No personal information, file contents or identifying data is ever collected or transmitted. You can change this setting at any time in Settings.'**
  String get telemetryConsentDialogBody;

  /// Decline button label in the telemetry consent dialog. Used on: lib/src/widgets/mp_telemetry_consent_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get telemetryConsentDialogDecline;

  /// Link text in the telemetry consent dialog that opens the full telemetry details page. Used on: lib/src/widgets/mp_telemetry_consent_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Learn more about what is collected'**
  String get telemetryConsentDialogLearnMore;

  /// Title of the telemetry consent dialog shown on first launch. Used on: lib/src/widgets/mp_telemetry_consent_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Help improve Mapiah'**
  String get telemetryConsentDialogTitle;

  /// Link text on the settings page that re-opens the telemetry consent dialog. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Review telemetry details and consent'**
  String get telemetrySettingsReviewLink;

  /// Section title for telemetry settings. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Telemetry'**
  String get telemetrySettingsSectionTitle;

  /// Label for the telemetry consent toggle on the settings page. Used on: lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Share anonymous usage data'**
  String get telemetrySettingsToggleLabel;

  /// Kind shown next to a suggested area type in the .th2 text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'area type'**
  String get textEditorCompletionKindAreaType;

  /// Kind shown next to a suggested file path, after input or source in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'file'**
  String get textEditorCompletionKindFile;

  /// Kind shown next to the first point of a line, in the order of its file, as l1:0 in a join, in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'first point'**
  String get textEditorCompletionKindFirstLinePoint;

  /// Kind shown next to a suggested folder path, after input or source in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'folder'**
  String get textEditorCompletionKindFolder;

  /// Kind shown next to a suggested Therion command in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'keyword'**
  String get textEditorCompletionKindKeyword;

  /// Kind shown next to the last point of a line, in the order of its file, as l1:end in a join, in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'last point'**
  String get textEditorCompletionKindLastLinePoint;

  /// Kind shown next to a suggested layout name, after -layout in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'layout'**
  String get textEditorCompletionKindLayout;

  /// Kind shown next to a suggested line ID inside a .th2 area block in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'line ID'**
  String get textEditorCompletionKindLineId;

  /// Kind shown next to a line point named by a mark option, as l1:corner in a join, in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'mark'**
  String get textEditorCompletionKindLineMark;

  /// Kind shown next to a suggested line type in the .th2 text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'line type'**
  String get textEditorCompletionKindLineType;

  /// Kind shown next to a suggested map name in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'map'**
  String get textEditorCompletionKindMap;

  /// Kind shown next to a suggested Therion option, such as -title, in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'option'**
  String get textEditorCompletionKindOption;

  /// Kind shown next to a suggested point ID in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'point ID'**
  String get textEditorCompletionKindPointId;

  /// Kind shown next to a suggested point type in the .th2 text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'point type'**
  String get textEditorCompletionKindPointType;

  /// Kind shown next to a suggested scrap name in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'scrap'**
  String get textEditorCompletionKindScrap;

  /// Kind shown next to a suggested survey station name in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'station'**
  String get textEditorCompletionKindStation;

  /// Kind shown next to a suggested survey name in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'survey'**
  String get textEditorCompletionKindSurvey;

  /// Kind shown next to a suggested value of a Therion option or argument in the text editor autocomplete list; lowercase. Used on: lib/src/widgets/th_text_editor_completion_popup_widget.dart
  ///
  /// In en, this message translates to:
  /// **'value'**
  String get textEditorCompletionKindValue;

  /// Hint text shown in the text editor when the file has no content. Used on: THTextEditorWidget.build
  ///
  /// In en, this message translates to:
  /// **'Empty file'**
  String get textEditorEmptyHint;

  /// Tooltip for the text editor find bar's case-sensitivity toggle. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Match case'**
  String get textEditorFindCaseSensitiveTooltip;

  /// Tooltip for the text editor find bar's close button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Close find bar'**
  String get textEditorFindCloseTooltip;

  /// Hint text for the text editor find bar's search field. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get textEditorFindHint;

  /// Match position indicator in the text editor find bar, e.g. "3/12". Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'{current}/{total}'**
  String textEditorFindMatchCount(int current, int total);

  /// Tooltip for the text editor find bar's next-match button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Next match'**
  String get textEditorFindNextTooltip;

  /// Tooltip for the text editor find bar's previous-match button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Previous match'**
  String get textEditorFindPreviousTooltip;

  /// Tooltip for the text editor find bar's expand/collapse-replace-row button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Toggle replace'**
  String get textEditorFindToggleReplaceTooltip;

  /// Tooltip for the button that opens the text editor's find bar. Used on: THTextEditorWidget._buildToolbar
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get textEditorFindTooltip;

  /// Tooltip for the text editor's redo button. Used on: THTextEditorWidget._buildToolbar
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get textEditorRedoTooltip;

  /// Label for the text editor find bar's replace-all button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Replace all'**
  String get textEditorReplaceAllButton;

  /// Label for the text editor find bar's replace-one button. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get textEditorReplaceButton;

  /// Hint text for the text editor find bar's replacement field. Used on: THTextEditorWidget._buildFindBar
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get textEditorReplaceHint;

  /// Tooltip for the text editor's revert button. Used on: THTextEditorWidget._buildToolbar
  ///
  /// In en, this message translates to:
  /// **'Revert unsaved changes'**
  String get textEditorRevertTooltip;

  /// Tooltip for the text editor's save button. Used on: THTextEditorWidget._buildToolbar
  ///
  /// In en, this message translates to:
  /// **'Save file'**
  String get textEditorSaveTooltip;

  /// Shown in a text-editor tab when its file fails to load (e.g. deleted after the project tree loaded). Used on: THTextEditorTabBodyWidget
  ///
  /// In en, this message translates to:
  /// **'Failed to load file'**
  String get textEditorTabLoadFailedMessage;

  /// The label for the save as button/menu entry on a thconfig/.th text-editor tab. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get textEditorTabSaveAs;

  /// Error shown when a text-editor Save As destination is already a project node or an open tab. Used on: TH2FileTabsPage
  ///
  /// In en, this message translates to:
  /// **'This path is already open or already part of the project.'**
  String get textEditorTabSaveAsDestinationCollision;

  /// The title for the save as file picker dialog on a thconfig/.th text-editor tab. Used on: THTextEditorControllerBase.saveAs
  ///
  /// In en, this message translates to:
  /// **'Save file as'**
  String get textEditorTabSaveAsDialogTitle;

  /// Text editor context menu item that adds or removes # at the start of every non-empty line the selection touches; Ctrl+/ does the same. Used on: THTextEditorWidget._buildMainTextField
  ///
  /// In en, this message translates to:
  /// **'Toggle comment'**
  String get textEditorToggleComment;

  /// Tooltip for the text editor's undo button. Used on: THTextEditorWidget._buildToolbar
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get textEditorUndoTooltip;

  /// Tooltip of the disabled visibility button of the active scrap. Used on: TH2ElementTreeRowWidget
  ///
  /// In en, this message translates to:
  /// **'The active scrap can\'t be hidden'**
  String get th2ActiveScrapCantBeHiddenTooltip;

  /// Button and tooltip that copy the broken .th2 file path to the clipboard. Used on: TH2BrokenFileBodyWidget._buildPath
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get th2BrokenFileCopyPath;

  /// Disclosure that reveals the original parser diagnostic of one problem of a broken .th2 file. Used on: TH2BrokenFileBodyWidget._buildProblem
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get th2BrokenFileDetails;

  /// Button of the broken-file body that opens the file's disk text in text mode. Used on: TH2BrokenFileBodyWidget._buildEditAsTextButton
  ///
  /// In en, this message translates to:
  /// **'Edit as text'**
  String get th2BrokenFileEditAsText;

  /// Tooltip of the broken-file body's Edit as text button. Used on: TH2BrokenFileBodyWidget._buildEditAsTextButton
  ///
  /// In en, this message translates to:
  /// **'Edit as text'**
  String get th2BrokenFileEditAsTextTooltip;

  /// Explanation at the top of the body shown for a broken .th2 file. Used on: TH2BrokenFileBodyWidget.build
  ///
  /// In en, this message translates to:
  /// **'This file has structural or parsing errors, so Mapiah can\'t show it on the canvas. Fix it with Edit as text, or in another text editor and reload.'**
  String get th2BrokenFileExplanation;

  /// Message shown when Edit as text can't decode a broken .th2 file in the known encoding it declares (or UTF-8, with no encoding line). Used on: TH2FileEditController._brokenFileSourceFailureMessage
  ///
  /// In en, this message translates to:
  /// **'{filename} isn\'t valid {encoding} text, so it can\'t be edited here. Convert it to {encoding}, or add or fix its encoding line so it names the encoding the file uses, in another editor, then reload.'**
  String th2BrokenFileTextInvalidEncodingMessage(
    String filename,
    String encoding,
  );

  /// Message shown when Edit as text can't decode a broken .th2 file whose encoding line names an encoding Mapiah doesn't know, so it was read as UTF-8. Used on: TH2FileEditController._brokenFileSourceFailureMessage
  ///
  /// In en, this message translates to:
  /// **'Mapiah doesn\'t know the encoding {encoding} of {filename}, and the file isn\'t valid UTF-8 text, so it can\'t be edited here. Set its encoding line to the encoding it uses, in another editor, then reload.'**
  String th2BrokenFileTextUnknownEncodingMessage(
    String filename,
    String encoding,
  );

  /// Message shown when Edit as text can't read a broken .th2 file anymore. Used on: TH2FileEditController._brokenFileSourceFailureMessage
  ///
  /// In en, this message translates to:
  /// **'Mapiah can\'t read {filename} as text.'**
  String th2BrokenFileTextUnreadableMessage(String filename);

  /// Message shown after the create IDs commands gave ids to points, lines and areas that had none. Used on: TH2FileEditElementEditController.prepareCreateTHIDs
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Created 1 ID.} other {Created {count} IDs.}}'**
  String th2CreateTHIDsDoneMessage(int count);

  /// Tooltip of the button that switches a TH2 tab back to the canvas. Used on: TH2TextEditBodyWidget
  ///
  /// In en, this message translates to:
  /// **'Canvas'**
  String get th2EditModeCanvasTooltip;

  /// Tooltip of the button that switches a TH2 tab to text mode. Used on: TH2FileEditActionButtonsWidget
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get th2EditModeTextTooltip;

  /// Used on: THProjectTreeNodeWidget._menuChildren
  ///
  /// In en, this message translates to:
  /// **'Add scrap'**
  String get th2ElementTreeAddScrap;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Bring forward'**
  String get th2ElementTreeBringForward;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Bring to front'**
  String get th2ElementTreeBringToFront;

  /// First line of the tooltip of the broken badge on a .th2 file row. Used on: THProjectTreeNodeWidget._brokenBadgeTooltip
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 problem} other {{count} problems}}'**
  String th2ElementTreeBrokenBadgeTooltip(int count);

  /// Status row shown below a broken .th2 file in the project tree. Used on: TH2ElementTreeRowWidget._statusText
  ///
  /// In en, this message translates to:
  /// **'Broken file: fix it with Edit as text, or outside Mapiah and reload'**
  String get th2ElementTreeBrokenFile;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get th2ElementTreeCopy;

  /// Context menu entry of a .th2 file row in the project tree that gives an id to every point, line and area of the file that has none. Used on: THProjectTreeNodeWidget._menuChildren
  ///
  /// In en, this message translates to:
  /// **'Create IDs for all elements'**
  String get th2ElementTreeCreateAllTHIDs;

  /// Context menu entry of scrap rows in the project tree that gives an id to every point, line and area of the selected scraps that has none. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Create IDs for elements'**
  String get th2ElementTreeCreateScrapTHIDs;

  /// Context menu entry of point, line and area rows in the project tree that gives an id to the selected elements that have none. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Create IDs'**
  String get th2ElementTreeCreateTHIDs;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get th2ElementTreeCut;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get th2ElementTreeDelete;

  /// Used on: TH2ElementTreeRowWidget.build
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 element} other {{count} elements}}'**
  String th2ElementTreeDragCount(int count);

  /// Tooltip of the project tree header explaining the drawing order of .th2 element rows. Used on: THProjectTreeWidget._buildHeader
  ///
  /// In en, this message translates to:
  /// **'Rows are in file order: as in Therion, the top row is drawn last (on top) and the last row is drawn first (bottom of the stack).'**
  String get th2ElementTreeDrawingOrderTooltip;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get th2ElementTreeDuplicate;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get th2ElementTreeHide;

  /// Status row shown below a .th2 file in the project tree when loading it failed unexpectedly. Used on: TH2ElementTreeRowWidget._statusText
  ///
  /// In en, this message translates to:
  /// **'Could not load this file'**
  String get th2ElementTreeLoadError;

  /// Status row shown below a .th2 file in the project tree while it loads. Used on: TH2ElementTreeRowWidget._statusText
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get th2ElementTreeLoading;

  /// Last line of the broken badge tooltip when not every problem is listed. Used on: THProjectTreeNodeWidget._brokenBadgeTooltip
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {…and 1 more} other {…and {count} more}}'**
  String th2ElementTreeMoreProblems(int count);

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Move to scrap'**
  String get th2ElementTreeMoveToScrap;

  /// Used on: THProjectTreeWidget._buildRow
  ///
  /// In en, this message translates to:
  /// **'Open files outside the project'**
  String get th2ElementTreeOutsideProjectHeader;

  /// One problem line of a broken .th2 file: its line number and localized problem category (detail holds the category text, not the parser diagnostic). Used on: THProjectTreeNodeWidget._brokenBadgeTooltip, TH2BrokenFileBodyWidget._buildProblem
  ///
  /// In en, this message translates to:
  /// **'Line {lineNumber}: {detail}'**
  String th2ElementTreeProblemLine(int lineNumber, String detail);

  /// Context menu entry and broken-file body button that reload a broken or failed .th2 file from disk, also offered on the project tree after a broken file's fix was applied but not saved. Used on: THProjectTreeRowContextMenuWidget.reloadMenuItem, THProjectTreeNodeWidget._menuChildren, TH2BrokenFileBodyWidget.build
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get th2ElementTreeReload;

  /// Element tree menu entry of a station point that opens the Rename station dialog. Used on: TH2ElementTreeRowWidget
  ///
  /// In en, this message translates to:
  /// **'Rename station…'**
  String get th2ElementTreeRenameStation;

  /// Tooltip and semantics label of the mark on a collapsed scrap row that contains selected elements. Used on: TH2ElementTreeRowWidget._buildContainsSelectionMark
  ///
  /// In en, this message translates to:
  /// **'Contains selected elements'**
  String get th2ElementTreeScrapContainsSelection;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Options…'**
  String get th2ElementTreeScrapOptions;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Send backward'**
  String get th2ElementTreeSendBackward;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Send to back'**
  String get th2ElementTreeSendToBack;

  /// Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get th2ElementTreeShow;

  /// First line of the tooltip of the warning badge on a .th2 file row of the project tree: how many lines of the file Mapiah accepts but Therion reads differently, usually reporting an error. Used on: THProjectTreeNodeWidget._warningBadgeTooltip
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 line Therion reads differently} other {{count} lines Therion reads differently}}'**
  String th2ElementTreeWarningBadgeTooltip(int count);

  /// One warning in the tooltip of the warning badge on a .th2 file row of the project tree: the line Therion reads differently, then why. Used on: THProjectTreeNodeWidget._warningBadgeTooltip
  ///
  /// In en, this message translates to:
  /// **'{sourceLine}: {detail}'**
  String th2ElementTreeWarningLine(String sourceLine, String detail);

  /// Tooltip of the tab on the zoom loupe's top edge, which drags the loupe; a double click puts it back in its default corner. Used on: lib/src/widgets/mp_loupe_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Drag to move the loupe. Double-click to put it back in the corner.'**
  String get th2FileEditLoupeGripTooltip;

  /// The label for the add area button. Used on: lib/src/pages/th2_file_edit_page.dart
  ///
  /// In en, this message translates to:
  /// **'Add area'**
  String get th2FileEditPageAddArea;

  /// The status bar message for the add area tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_add_area.dart
  ///
  /// In en, this message translates to:
  /// **'Select a line to be included as border of a new {type} area'**
  String th2FileEditPageAddAreaStatusBarMessage(Object type);

  /// The label for the add element options button. Used on: lib/src/pages/th2_file_edit_page.dart
  ///
  /// In en, this message translates to:
  /// **'Add element'**
  String get th2FileEditPageAddElementOptions;

  /// The label for the add freehand line button. Used on: lib/src/pages/th2_file_edit_page.dart
  ///
  /// In en, this message translates to:
  /// **'Add freehand line'**
  String get th2FileEditPageAddFreehandLine;

  /// The status bar message for the freehand line tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_add_freehand_line.dart
  ///
  /// In en, this message translates to:
  /// **'Draw a freehand {type} line as a series of straight segments'**
  String th2FileEditPageAddFreehandLineStatusBarMessage(Object type);

  /// The label for the add image button. Used on: _MPAvailableImagesWidgetState.build, _TH2FileEditPageState._addElementButtons
  ///
  /// In en, this message translates to:
  /// **'Add image'**
  String get th2FileEditPageAddImageButton;

  /// The label for the add line button. Used on: lib/src/pages/th2_file_edit_page.dart
  ///
  /// In en, this message translates to:
  /// **'Add line'**
  String get th2FileEditPageAddLine;

  /// Tooltip for the add line segments FAB. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/single_line_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Add line segments between selected line segments'**
  String get th2FileEditPageAddLineSegments;

  /// The status bar message for the add line tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_add_line.dart
  ///
  /// In en, this message translates to:
  /// **'Click to add a {type} line'**
  String th2FileEditPageAddLineStatusBarMessage(Object type);

  /// The status bar message for the add line to area tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_add_line_to_area.dart
  ///
  /// In en, this message translates to:
  /// **'Select a line to be included as border of the selected {type} area'**
  String th2FileEditPageAddLineToAreaStatusBarMessage(Object type);

  /// The label for the add point button. Used on: lib/src/pages/th2_file_edit_page.dart
  ///
  /// In en, this message translates to:
  /// **'Add point'**
  String get th2FileEditPageAddPoint;

  /// The status bar message for the add point tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_add_point.dart
  ///
  /// In en, this message translates to:
  /// **'Click to add a {type} point'**
  String th2FileEditPageAddPointStatusBarMessage(Object type);

  /// The label for the add scrap button. Used on: TH2FileEditActionButtonsWidget._addElementButtons
  ///
  /// In en, this message translates to:
  /// **'Add scrap'**
  String get th2FileEditPageAddScrapButton;

  /// The title for the change image dialog. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Change images'**
  String get th2FileEditPageChangeImageTitle;

  /// The label for the change image tool button. Used on: _TH2FileEditPageState._changeImageButton
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get th2FileEditPageChangeImageTool;

  /// Tooltip for the convert line segments to Bézier FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Convert line segments to Bézier'**
  String get th2FileEditPageConvertLineSegmentsToBezier;

  /// Tooltip for the convert line segments to straight FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Convert line segments to straight'**
  String get th2FileEditPageConvertLineSegmentsToStraight;

  /// Tooltip for the copy elements FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Copy elements'**
  String get th2FileEditPageCopyElements;

  /// The tooltip for the copy scrap button. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Copy scrap'**
  String get th2FileEditPageCopyScrapButton;

  /// Tooltip for the create map connection lines FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Create map connection lines'**
  String get th2FileEditPageCreateMapConnectionLines;

  /// Tooltip for the cut elements FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Cut elements'**
  String get th2FileEditPageCutElements;

  /// The tooltip for the cut scrap button. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Cut scrap'**
  String get th2FileEditPageCutScrapButton;

  /// Tooltip for the deselect all elements FAB (when all are selected). Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Deselect all elements'**
  String get th2FileEditPageDeselectAllElements;

  /// Tooltip for the deselect all end points FAB (when all are selected). Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Deselect all line points'**
  String get th2FileEditPageDeselectAllEndPoints;

  /// Tooltip for disabling image edit mode from the available images list. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Stop editing image'**
  String get th2FileEditPageDisableImageEditModeButton;

  /// Tooltip for the duplicate elements FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Duplicate elements'**
  String get th2FileEditPageDuplicateElements;

  /// The tooltip for the duplicate scrap button. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Duplicate scrap'**
  String get th2FileEditPageDuplicateScrapButton;

  /// The status bar message shown while selected-element rotation mode is active. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_element_rotate.dart
  ///
  /// In en, this message translates to:
  /// **'Element rotate mode'**
  String get th2FileEditPageElementRotateStatusBarMessage;

  /// The status bar message for the empty selection. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_select_empty_selection.dart
  ///
  /// In en, this message translates to:
  /// **'Empty selection'**
  String get th2FileEditPageEmptySelectionStatusBarMessage;

  /// Tooltip for enabling image edit mode from the available images list. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Edit image'**
  String get th2FileEditPageEnableImageEditModeButton;

  /// The title for the TH2 File Edit help dialog. Used on: _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Drawing editor help'**
  String get th2FileEditPageHelpDialogTitle;

  /// Tooltip for the context FAB that hides the selected elements. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/non_empty_selection_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Hide selected elements'**
  String get th2FileEditPageHideSelectedElements;

  /// Tooltip for the grid visibility checkbox on each XVI image row. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Toggle grid visibility'**
  String get th2FileEditPageImageGridVisibilityTooltip;

  /// The label shown on the image while move edit mode is active. Used on: lib/src/widgets/mp_image_operation_overlay_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get th2FileEditPageImageMoveOverlayLabel;

  /// The status bar message for the Mapiah image move preparation state. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_image_move.dart
  ///
  /// In en, this message translates to:
  /// **'Image transform mode'**
  String get th2FileEditPageImageMoveStatusBarMessage;

  /// The label shown on the image while rotate edit mode is active. Used on: lib/src/widgets/mp_image_operation_overlay_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get th2FileEditPageImageRotateOverlayLabel;

  /// The status bar message for the Mapiah image rotate preparation state. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_image_rotate.dart
  ///
  /// In en, this message translates to:
  /// **'Image rotate mode'**
  String get th2FileEditPageImageRotateStatusBarMessage;

  /// The label shown on the image while scale edit mode is active. Used on: lib/src/widgets/mp_image_operation_overlay_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get th2FileEditPageImageScaleOverlayLabel;

  /// The status bar message for the Mapiah image scale preparation state. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_image_scale.dart
  ///
  /// In en, this message translates to:
  /// **'Image scale mode'**
  String get th2FileEditPageImageScaleStatusBarMessage;

  /// Tooltip for the visibility checkbox on each image row. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Toggle image visibility'**
  String get th2FileEditPageImageVisibilityTooltip;

  /// Tooltip for the interactive simplify lines FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Interactive simplify lines'**
  String get th2FileEditPageInteractiveSimplifyLines;

  /// Label for the canvas tolerance preview in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Canvas tolerance'**
  String get th2FileEditPageInteractiveSimplifyLinesCanvasToleranceLabel;

  /// Description shown in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Preview the selected lines while adjusting the simplification method and intensity.'**
  String get th2FileEditPageInteractiveSimplifyLinesDescription;

  /// Method label in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Force Bézier curves'**
  String get th2FileEditPageInteractiveSimplifyLinesForceBezier;

  /// Method label in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Force straight segments'**
  String get th2FileEditPageInteractiveSimplifyLinesForceStraight;

  /// Label for the intensity slider in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Intensity'**
  String get th2FileEditPageInteractiveSimplifyLinesIntensityLabel;

  /// Method label in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Keep original segment types'**
  String get th2FileEditPageInteractiveSimplifyLinesKeepOriginal;

  /// Label above the method options in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get th2FileEditPageInteractiveSimplifyLinesMethodLabel;

  /// Label for the screen tolerance preview in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Screen tolerance equivalent'**
  String get th2FileEditPageInteractiveSimplifyLinesScreenToleranceLabel;

  /// Column header for the 'after simplification' count in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusAfterLabel;

  /// Column header for the 'before simplification' count in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusBeforeLabel;

  /// Row label for Bézier segment counts in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Bézier'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusBezierLabel;

  /// Section header for the before/after segment count table in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Segment counts'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusLabel;

  /// Row label for straight segment counts in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Straight'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusStraightLabel;

  /// Row label for total segment counts in the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get th2FileEditPageInteractiveSimplifyLinesStatusTotalLabel;

  /// Title of the interactive line simplification dialog. Used on: MPInteractiveLineSimplificationDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Interactive simplify lines'**
  String get th2FileEditPageInteractiveSimplifyLinesTitle;

  /// Tooltip for the join lines at coinciding ends FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Join lines at coinciding ends'**
  String get th2FileEditPageJoinLinesAtCoincidingExtremities;

  /// The label for the load image button. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Load image'**
  String get th2FileEditPageLoadImageButton;

  /// The label for the loading file message. Used on: _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Loading file {filename}…'**
  String th2FileEditPageLoadingFile(Object filename);

  /// Tooltip for the merge areas FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Merge areas'**
  String get th2FileEditPageMergeAreas;

  /// Tooltip for the mirror elements horizontally FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mirror elements horizontally'**
  String get th2FileEditPageMirrorElementsHorizontally;

  /// Tooltip for the mirror elements vertically FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mirror elements vertically'**
  String get th2FileEditPageMirrorElementsVertically;

  /// Tooltip for the mirror image horizontally FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mirror image horizontally'**
  String get th2FileEditPageMirrorImageHorizontally;

  /// Tooltip for the mirror image vertically FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mirror image vertically'**
  String get th2FileEditPageMirrorImageVertically;

  /// The label for the no redo available message. Used on: _TH2FileEditPageState._stateActionButtons
  ///
  /// In en, this message translates to:
  /// **'No redo available'**
  String get th2FileEditPageNoRedoAvailable;

  /// The label for the no undo available message. Used on: _TH2FileEditPageState._stateActionButtons
  ///
  /// In en, this message translates to:
  /// **'No undo available'**
  String get th2FileEditPageNoUndoAvailable;

  /// The label for the node edit tool button. Used on: _TH2FileEditPageState._editElementButtons
  ///
  /// In en, this message translates to:
  /// **'Edit line'**
  String get th2FileEditPageNodeEditTool;

  /// Tooltip for the open option window FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Open options window'**
  String get th2FileEditPageOpenOptionWindow;

  /// The label for the option tool button. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Option edit'**
  String get th2FileEditPageOptionTool;

  /// Tooltip for the pan to other line end FAB. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/non_empty_selection_panel.dart, lib/src/widgets/th2_file_edit_state_context_fabs/single_line_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Pan to other end of line'**
  String get th2FileEditPagePanToOtherLineEnd;

  /// The label for the pan tool button. Used on: none
  ///
  /// In en, this message translates to:
  /// **'Pan'**
  String get th2FileEditPagePanTool;

  /// Tooltip for the paste elements FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Paste elements'**
  String get th2FileEditPagePasteElements;

  /// The label for the redo shortcut. Used on: TH2FileEditControllerBase.updateUndoRedoStatus
  ///
  /// In en, this message translates to:
  /// **'Redo \'{redoDescription}\''**
  String th2FileEditPageRedo(Object redoDescription);

  /// The label for the remove tool button. Used on: _TH2FileEditPageState._stateActionButtons
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get th2FileEditPageRemoveButton;

  /// The label for the remove image button. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get th2FileEditPageRemoveImageButton;

  /// The label for the remove scrap button. Used on: TH2ElementTreeRowWidget._menuItems
  ///
  /// In en, this message translates to:
  /// **'Remove scrap'**
  String get th2FileEditPageRemoveScrapButton;

  /// Tooltip for resetting image translation, scale and rotation from the available images list. Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Reset image transform'**
  String get th2FileEditPageResetImageButton;

  /// Tooltip for the reverse line FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Reverse line'**
  String get th2FileEditPageReverseLine;

  /// The label for the save button. Used on: _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get th2FileEditPageSave;

  /// The label for the save as button. Used on: _TH2FileEditPageState.build
  ///
  /// In en, this message translates to:
  /// **'Save as'**
  String get th2FileEditPageSaveAs;

  /// The title for the save as dialog. Used on: TH2FileEditControllerBase.saveAsTH2File
  ///
  /// In en, this message translates to:
  /// **'Save .th2 file as'**
  String get th2FileEditPageSaveAsDialogTitle;

  /// Add to selection button in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Add to selection'**
  String get th2FileEditPageSearchSelectAddToSelection;

  /// All option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get th2FileEditPageSearchSelectAll;

  /// Areas section title in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Areas'**
  String get th2FileEditPageSearchSelectAreas;

  /// Tooltip for the search and select button. Used on: _TH2FileEditPageState._stateActionButtons
  ///
  /// In en, this message translates to:
  /// **'Search and select'**
  String get th2FileEditPageSearchSelectButton;

  /// By ID option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'By ID'**
  String get th2FileEditPageSearchSelectByID;

  /// By line segment option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'By line segment option'**
  String get th2FileEditPageSearchSelectByLineSegmentOption;

  /// By option option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'By option'**
  String get th2FileEditPageSearchSelectByOption;

  /// By subtype option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'By subtype'**
  String get th2FileEditPageSearchSelectBySubtype;

  /// By type option in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'By type'**
  String get th2FileEditPageSearchSelectByType;

  /// Cancel button in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get th2FileEditPageSearchSelectCancel;

  /// Lines section title in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get th2FileEditPageSearchSelectLines;

  /// Status bar showing the number of matching elements in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'{count} elements match'**
  String th2FileEditPageSearchSelectMatchCount(Object count);

  /// Set option state in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get th2FileEditPageSearchSelectOptionSet;

  /// Undefined option state in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Undefined'**
  String get th2FileEditPageSearchSelectOptionUndefined;

  /// Unset option state in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Unset'**
  String get th2FileEditPageSearchSelectOptionUnset;

  /// Points section title in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get th2FileEditPageSearchSelectPoints;

  /// Remove from selection button in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Remove from selection'**
  String get th2FileEditPageSearchSelectRemoveFromSelection;

  /// Reset button in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get th2FileEditPageSearchSelectReset;

  /// Set selection button in the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Set selection'**
  String get th2FileEditPageSearchSelectSetSelection;

  /// Title for the search and select dialog. Used on: MPSearchSelectDialogWidget
  ///
  /// In en, this message translates to:
  /// **'Search and select'**
  String get th2FileEditPageSearchSelectTitle;

  /// Tooltip for the select all elements FAB (when not all are selected). Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Select all elements'**
  String get th2FileEditPageSelectAllElements;

  /// Tooltip for the select all end points FAB (when not all are selected). Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Select all line points'**
  String get th2FileEditPageSelectAllEndPoints;

  /// The label for the select tool button. Used on: _TH2FileEditPageState._editElementButtons
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get th2FileEditPageSelectTool;

  /// The status bar message for the draw zoom rectangle tool. Used on: lib/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state_selection_window_zoom.dart
  ///
  /// In en, this message translates to:
  /// **'Drag to draw the zoom rectangle'**
  String get th2FileEditPageSelectionWindowZoomStatusBarMessage;

  /// Tooltip for the context FAB that shows again every hidden element. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/empty_selection_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Show all hidden elements'**
  String get th2FileEditPageShowAllHiddenElements;

  /// Tooltip for the simplify lines FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Simplify lines'**
  String get th2FileEditPageSimplifyLines;

  /// Tooltip for the simplify lines forcing Bézier FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Simplify lines forcing Bézier'**
  String get th2FileEditPageSimplifyLinesForcingBezier;

  /// Tooltip for the simplify lines forcing straight FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Simplify lines forcing straight'**
  String get th2FileEditPageSimplifyLinesForcingStraight;

  /// Tooltip for the smooth line segments FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle smooth option on line segments'**
  String get th2FileEditPageSmoothLineSegments;

  /// The label for the snap tool button. Used on: _TH2FileEditPageState._stateActionButtons
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get th2FileEditPageSnapButton;

  /// Tooltip for the split line at selected end points FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Split at selected line points'**
  String get th2FileEditPageSplitLineAtSelectedEndPoints;

  /// Tooltip for the split selected lines at crossings FAB. Used on: lib/src/widgets/th2_file_edit_body_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Split selected lines at crossings'**
  String get th2FileEditPageSplitLinesAtCrossings;

  /// Tooltip for the toggle-all grid visibility button when all grids are visible (clicking will hide all). Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Hide all grids'**
  String get th2FileEditPageToggleAllGridsVisibilityHideAllTooltip;

  /// Tooltip for the toggle-all grid visibility button when any grid is hidden (clicking will show all). Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Show all grids'**
  String get th2FileEditPageToggleAllGridsVisibilityShowAllTooltip;

  /// Tooltip for the toggle-all image visibility button when all images are visible (clicking will hide all). Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Hide all images'**
  String get th2FileEditPageToggleAllImagesVisibilityHideAllTooltip;

  /// Tooltip for the toggle-all image visibility button when any image is hidden (clicking will show all). Used on: _MPAvailableImagesWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Show all images'**
  String get th2FileEditPageToggleAllImagesVisibilityShowAllTooltip;

  /// File-row menu label when all scraps are visible. Used on: THProjectTreeNodeWidget._menuChildren
  ///
  /// In en, this message translates to:
  /// **'Hide all but active'**
  String get th2FileEditPageToggleAllScrapsVisibilityHideOthersTooltip;

  /// File-row menu label when a scrap is hidden. Used on: THProjectTreeNodeWidget._menuChildren
  ///
  /// In en, this message translates to:
  /// **'Show all scraps'**
  String get th2FileEditPageToggleAllScrapsVisibilityShowAllTooltip;

  /// Tooltip of the button that toggles the close option of the selected lines, and its item in the menu bar of macOS. Used on: TH2FileEditStateContextFABs, MPMenuBarController
  ///
  /// In en, this message translates to:
  /// **'Toggle close option on selected lines'**
  String get th2FileEditPageToggleCloseOption;

  /// Tooltip for the toolbar FAB that toggles direction ticks on non-selected lines. Used on: lib/src/widgets/th2_file_edit_state_action_buttons_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle direction ticks on non-selected lines'**
  String get th2FileEditPageToggleDirectionTicks;

  /// Tooltip for the toolbar FAB that shows or hides the zoom loupe. Used on: lib/src/widgets/th2_file_edit_state_action_buttons_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle loupe'**
  String get th2FileEditPageToggleLoupe;

  /// Tooltip for the scrap-row eye button. Used on: TH2ElementTreeRowWidget._buildScrapVisibilityButton
  ///
  /// In en, this message translates to:
  /// **'Toggle scrap visibility'**
  String get th2FileEditPageToggleScrapVisibilityTooltip;

  /// Tooltip for the context FAB that toggles the border option on the selected slope lines. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/non_empty_selection_panel.dart, single_line_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle border option on selected slope lines'**
  String get th2FileEditPageToggleSlopeBorderOption;

  /// Menu item that turns all snapping on or off. Used on: lib/src/controllers/mp_menu_bar_controller.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle snap'**
  String get th2FileEditPageToggleSnap;

  /// Tooltip for the context FAB that toggles the visibility option on the selected elements. Used on: lib/src/widgets/th2_file_edit_state_context_fabs/non_empty_selection_panel.dart, single_line_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Toggle visibility option on selected elements'**
  String get th2FileEditPageToggleVisibilityOption;

  /// The label for the undo shortcut. Used on: TH2FileEditControllerBase.updateUndoRedoStatus
  ///
  /// In en, this message translates to:
  /// **'Undo \'{undoDescription}\''**
  String th2FileEditPageUndo(Object undoDescription);

  /// The label for the zoom in button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get th2FileEditPageZoomIn;

  /// The label for the zoom 1:1 button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Zoom 1:1'**
  String get th2FileEditPageZoomOneToOne;

  /// The label for the zoom options button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Zoom options'**
  String get th2FileEditPageZoomOptions;

  /// The label for the zoom out button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get th2FileEditPageZoomOut;

  /// The label for the show file zoom button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Show file'**
  String get th2FileEditPageZoomOutFile;

  /// The label for the show scrap zoom button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Show scrap'**
  String get th2FileEditPageZoomOutScrap;

  /// The label for the zoom to selection button. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Zoom to selection'**
  String get th2FileEditPageZoomToSelection;

  /// The label for the draw zoom rectangle button, which starts a tool that zooms to the rectangle the user drags. Used on: _TH2FileEditPageState._zoomButtonWithOptions
  ///
  /// In en, this message translates to:
  /// **'Draw zoom rectangle'**
  String get th2FileEditPageZoomToSelectionWindow;

  /// Label for the height field in the SVG import size dialog. Used on: MPDialogAux.promptSVGImportSize
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get th2FilePickSVGHeightLabel;

  /// Title for the SVG import error dialog. Used on: MPDialogAux.showSVGImportErrorsDialog
  ///
  /// In en, this message translates to:
  /// **'Unable to import SVG image'**
  String get th2FilePickSVGImportErrorTitle;

  /// Validation error for width/height fields in the SVG import size dialog. Used on: MPDialogAux.promptSVGImportSize
  ///
  /// In en, this message translates to:
  /// **'Enter a value greater than zero'**
  String get th2FilePickSVGInvalidDimensionError;

  /// Body text shown in the SVG import size dialog when both viewBox and width/height metadata are missing. Used on: MPDialogAux.promptSVGImportSize
  ///
  /// In en, this message translates to:
  /// **'This SVG file has neither a viewBox nor width/height metadata. Enter the image width and height to continue importing it.'**
  String get th2FilePickSVGMissingMetadataBody;

  /// Label shown before the list of missing SVG metadata fields. Used on: MPDialogAux.promptSVGImportSize
  ///
  /// In en, this message translates to:
  /// **'Missing metadata'**
  String get th2FilePickSVGMissingMetadataLabel;

  /// Label used when telling the user that the SVG file is missing a viewBox. Used on: MPDialogAux._describeMissingSVGMetadata
  ///
  /// In en, this message translates to:
  /// **'viewBox'**
  String get th2FilePickSVGViewBoxLabel;

  /// Label used when telling the user that the SVG file is missing width and height metadata. Used on: MPDialogAux._describeMissingSVGMetadata
  ///
  /// In en, this message translates to:
  /// **'width/height'**
  String get th2FilePickSVGWidthHeightLabel;

  /// Label for the width field in the SVG import size dialog. Used on: MPDialogAux.promptSVGImportSize
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get th2FilePickSVGWidthLabel;

  /// The label for the image file selection dialog. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Select an image file'**
  String get th2FilePickSelectImageFile;

  /// Problem category of a broken .th2 file. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Area border does not refer to a valid line'**
  String get th2FileProblemInvalidBorderReference;

  /// Problem category of a broken .th2 file. 'endarea' is a Therion command and is not translated. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Area missing endarea'**
  String get th2FileProblemMissingEndarea;

  /// Problem category of a broken .th2 file. 'endline' is a Therion command and is not translated. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Line missing endline'**
  String get th2FileProblemMissingEndline;

  /// Problem category of a broken .th2 file. 'endscrap' is a Therion command and is not translated. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Scrap missing endscrap'**
  String get th2FileProblemMissingEndscrap;

  /// Problem category of a broken .th2 file. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Unrecognized or invalid TH2 content'**
  String get th2FileProblemParseError;

  /// Problem category of a broken .th2 file. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Point, line or area outside a scrap'**
  String get th2FileProblemPlaOutsideScrap;

  /// Problem of a broken .th2 file: an element has the ID of another one before it. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'This ID is already used in the file'**
  String get th2FileProblemRepeatedID;

  /// Problem category of a broken .th2 file. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Scrap inside another scrap'**
  String get th2FileProblemScrapInsideScrap;

  /// Problem category of a broken .th2 file. 'endscrap' is a Therion command and is not translated. Used on: TH2FileProblemTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'endscrap without an open scrap'**
  String get th2FileProblemStrayEndscrap;

  /// Label for the Close button on the file properties page. Used on: TH2FilePropertiesPage
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get th2FilePropertiesPageClose;

  /// Description text for the encoding field on the file properties page. Used on: TH2FilePropertiesPage
  ///
  /// In en, this message translates to:
  /// **'The character encoding used when saving the file. Changing this does not re-encode existing content; it only affects how the file is written.'**
  String get th2FilePropertiesPageEncodingDescription;

  /// Label for the encoding field on the file properties page. Used on: TH2FilePropertiesPage
  ///
  /// In en, this message translates to:
  /// **'Encoding'**
  String get th2FilePropertiesPageEncodingLabel;

  /// Title of the TH2 file properties page. Used on: TH2FilePropertiesPage
  ///
  /// In en, this message translates to:
  /// **'File properties'**
  String get th2FilePropertiesPageTitle;

  /// Tooltip for the close button on a file tab in the multi-file editor. Used on: TH2FileTabsPage tab close button
  ///
  /// In en, this message translates to:
  /// **'Close file'**
  String get th2FileTabsPageCloseTabTooltip;

  /// Tooltip for the file properties button on a file tab. Used on: MPFileTabWidget properties button
  ///
  /// In en, this message translates to:
  /// **'File properties'**
  String get th2FileTabsPagePropertiesTabTooltip;

  /// Warning on a .th2 line Mapiah reads a comment in differently from Therion, as in 'station#x' (no comment in Therion) or '-text #b' (a comment in Therion). Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion reads this line\'s comment differently: it starts a comment only at a # that begins a word, outside quotes and brackets.'**
  String get th2FileWarningCommentStart;

  /// Warning on a .th2 endscrap line whose ID isn't its scrap's, or has a character Therion doesn't accept there, as in 'endscrap x.s'. Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept the ID on this endscrap: it must be the ID of its scrap, with only letters without accents, digits, _, / and -. You can also leave it out.'**
  String get th2FileWarningEndscrapID;

  /// Warning on a .th2 line whose command word or option name is not in lowercase, as in 'POINT 1 2 station' or '-Text'. Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion knows commands and option names only in lowercase, so it doesn\'t know one on this line, which Mapiah reads in any case.'**
  String get th2FileWarningNameCase;

  /// Warning on a .th2 line with a non-ASCII space, like a non-breaking space, inside a word outside quotes and brackets, as in 'point<NBSP>1 2 station'. Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t count a non-breaking space, or another non-ASCII space, as whitespace: it reads it as part of a word, so it reads this line\'s words differently.'**
  String get th2FileWarningNonAsciiSpace;

  /// Warning on a .th2 point whose -name, -station or -scrap value holds a double quote, as in '-name "c""d"'. Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion doesn\'t accept a double quote in a station name or scrap reference.'**
  String get th2FileWarningQuoteInName;

  /// Warning on a .th2 line whose multiple-choice option value is not in lowercase, as in '-align TOP' or 'smooth OFF'. Used on: TH2FileWarningTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion knows the values of options like -align, -clip or smooth only in lowercase, so it rejects one on this line, which Mapiah reads in any case.'**
  String get th2FileWarningValueCase;

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'{area} has a border reference that is not a line'**
  String th2MoveRejectedAreaBorderNotLine(String area);

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Border {line} also borders {area}; move every area using this border together'**
  String th2MoveRejectedAreaBorderShared(String line, String area);

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Border {line} is in another scrap'**
  String th2MoveRejectedAreaBorderWrongScrap(String line);

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Elements can only be moved within their own file'**
  String get th2MoveRejectedCrossFile;

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Points, lines and areas must be inside a scrap'**
  String get th2MoveRejectedDrawablePlacement;

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Cannot be placed here'**
  String get th2MoveRejectedGeneric;

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'{line} borders {area}; move every area using this border together'**
  String th2MoveRejectedLineBorderShared(String line, String area);

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Scraps cannot be moved together with points, lines or areas'**
  String get th2MoveRejectedMixedScrapsAndDrawables;

  /// Used on: TH2ElementTreeAux.moveRejectionMessage
  ///
  /// In en, this message translates to:
  /// **'Scraps can only be placed among scraps'**
  String get th2MoveRejectedScrapPlacement;

  /// Message shown when Save As targets a file open in another tab that the file dialog emptied and Mapiah couldn't restore. Used on: TH2FileEditController.saveAsTH2File
  ///
  /// In en, this message translates to:
  /// **'{filename} is open in another tab, so it wasn\'t overwritten, but the file dialog emptied it and Mapiah couldn\'t restore it.'**
  String th2SaveAsTargetOpenEmptiedMessage(String filename);

  /// Message shown when Save As targets a file open in another tab. Used on: TH2FileEditController.saveAsTH2File
  ///
  /// In en, this message translates to:
  /// **'{filename} is open in another tab, so it wasn\'t overwritten.'**
  String th2SaveAsTargetOpenMessage(String filename);

  /// Banner shown when the TH2 text can't be applied. Used on: TH2TextEditBodyWidget
  ///
  /// In en, this message translates to:
  /// **'The text has problems and can\'t be applied. Fix the marked lines, or discard the text changes.'**
  String get th2TextCantApplyBanner;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'A line break will be added at the end of this line'**
  String get th2TextDiagnosticAddedEnding;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'Text will be added near this line:\n{text}'**
  String th2TextDiagnosticAddedLine(String text);

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This text will be written differently'**
  String get th2TextDiagnosticGenericRewrite;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This setting will be moved to line {line}'**
  String th2TextDiagnosticMovedSetting(int line);

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This area border refers to a removed line and will be removed'**
  String get th2TextDiagnosticRemovedBorderOfShortLine;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This duplicate line point will be removed'**
  String get th2TextDiagnosticRemovedDuplicateLinePoint;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This area has no border and will be removed'**
  String get th2TextDiagnosticRemovedEmptyArea;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This line has fewer than two points and will be removed'**
  String get th2TextDiagnosticRemovedShortLine;

  /// TH2 text information diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'This line will be rewritten'**
  String get th2TextDiagnosticRewrittenLine;

  /// TH2 text diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'Character not representable in the {encoding} encoding'**
  String th2TextDiagnosticUnencodableCharacter(String encoding);

  /// TH2 text diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'The text could not be read'**
  String get th2TextDiagnosticUnreadableText;

  /// TH2 text diagnostic. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'Unsupported line ending: a carriage return without a line feed'**
  String get th2TextDiagnosticUnsupportedLineEnding;

  /// TH2 text diagnostic shown when validation fails unexpectedly. Used on: TH2TextEditController diagnostics
  ///
  /// In en, this message translates to:
  /// **'The text could not be checked'**
  String get th2TextDiagnosticValidationFailed;

  /// Button of the TH2 text can't-apply banner that discards the text edits. Used on: TH2TextEditBodyWidget
  ///
  /// In en, this message translates to:
  /// **'Discard text changes'**
  String get th2TextDiscardChangesButton;

  /// Tooltip of the Revert button of a TH2 text editor. Used on: TH2TextEditController.revertTooltip
  ///
  /// In en, this message translates to:
  /// **'Discard text changes'**
  String get th2TextEditorDiscardTooltip;

  /// Message shown when the TH2 text editor can't be reopened after a save or a canvas undo/redo. Used on: TH2FileEditController
  ///
  /// In en, this message translates to:
  /// **'The text editor couldn\'t be reopened, so Mapiah returned to the canvas. Nothing was lost; press F2 to edit the text again.'**
  String get th2TextEditorReopenFailedMessage;

  /// Button of the TH2 text can't-apply banner that hides it. Used on: TH2TextEditBodyWidget
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get th2TextKeepEditingButton;

  /// Tooltip of the text view's leave button while the file is broken. Used on: TH2TextEditBodyWidget.build
  ///
  /// In en, this message translates to:
  /// **'Leave text mode'**
  String get th2TextLeaveBrokenFileTooltip;

  /// Message shown when an undo or redo on the canvas leads to a text with errors, so text mode is opened. Used on: TH2FileEditController
  ///
  /// In en, this message translates to:
  /// **'This step of the text has errors, so Mapiah shows the text instead of the drawing. Keep undoing or redoing: the drawing comes back as soon as the text has no errors.'**
  String get th2TextShownByHistoryMessage;

  /// Message shown when a TH2 file can't be shown as text because of a lone carriage return. Used on: TH2FileEditController
  ///
  /// In en, this message translates to:
  /// **'This file contains a carriage return without a line feed, which the text editor doesn\'t support.'**
  String get th2TextUnsupportedLineEndingMessage;

  /// The label for the bedrock area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bedrock'**
  String get thAreaBedrock;

  /// The label for the blocks area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get thAreaBlocks;

  /// The label for the clay area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get thAreaClay;

  /// The label for the debris area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Debris'**
  String get thAreaDebris;

  /// The label for the flowstone area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flowstone'**
  String get thAreaFlowstone;

  /// The label for the ice area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get thAreaIce;

  /// The label for the moonmilk area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Moonmilk'**
  String get thAreaMoonmilk;

  /// The label for the mudcrack area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Mudcrack'**
  String get thAreaMudcrack;

  /// The label for the pebbles area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pebbles'**
  String get thAreaPebbles;

  /// The label for the pillar area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillar'**
  String get thAreaPillar;

  /// The label for the pillar with curtains area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillar with curtains'**
  String get thAreaPillarWithCurtains;

  /// The label for the pillars area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillars'**
  String get thAreaPillars;

  /// The label for the pillars with curtains area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillars with curtains'**
  String get thAreaPillarsWithCurtains;

  /// The label for the sand area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get thAreaSand;

  /// The label for the snow area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get thAreaSnow;

  /// The label for the stalactite area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactite'**
  String get thAreaStalactite;

  /// The label for the stalactite-stalagmite area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactite-stalagmite'**
  String get thAreaStalactiteStalagmite;

  /// The label for the stalagmite area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalagmite'**
  String get thAreaStalagmite;

  /// The label for the sump area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Sump'**
  String get thAreaSump;

  /// The label for the user defined area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get thAreaU;

  /// The label for the unknown area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get thAreaUnknown;

  /// The label for the water area type. Used on: MPTextToUser._initializeAreaTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get thAreaWater;

  /// The label for the adjust command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get thCommandOptionAdjust;

  /// The label for the align command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Align'**
  String get thCommandOptionAlign;

  /// The label for the altitude command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get thCommandOptionAltitude;

  /// The label for the altitude command option fix choice. Used on: lib/src/widgets/options/mp_altitude_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get thCommandOptionAltitudeFix;

  /// The label for the altitude value command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_altitude_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get thCommandOptionAltitudeValue;

  /// The label for the anchors command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Anchors'**
  String get thCommandOptionAnchors;

  /// The label for the custom attribute command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_attr_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Attribute (custom)'**
  String get thCommandOptionAttr;

  /// The label for the author command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_author_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get thCommandOptionAuthor;

  /// The label for the border command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get thCommandOptionBorder;

  /// The label for the Coordinate System command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_cs_option_widget.dart, lib/src/widgets/options/mp_pl_scale_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Coordinate system'**
  String get thCommandOptionCS;

  /// The label for the clip command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clip'**
  String get thCommandOptionClip;

  /// The label for the close command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get thCommandOptionClose;

  /// The label for the context command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_context_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Context'**
  String get thCommandOptionContext;

  /// The label for the copyright command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_copyright_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Copyright'**
  String get thCommandOptionCopyright;

  /// The label for the date value command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_date_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get thCommandOptionDateValue;

  /// The label for the dimensions value command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_dimensions_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get thCommandOptionDimensionsValue;

  /// The label for the dist command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get thCommandOptionDist;

  /// The label for the explored command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Explored'**
  String get thCommandOptionExplored;

  /// The label for the extend command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Extend'**
  String get thCommandOptionExtend;

  /// The label for the flip command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get thCommandOptionFlip;

  /// The label for the from command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get thCommandOptionFrom;

  /// The label for the head command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Head'**
  String get thCommandOptionHead;

  /// The label for the ID command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_id_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get thCommandOptionId;

  /// The label for the L size command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'L-size'**
  String get thCommandOptionLSize;

  /// The label for the length unit command option type. Used on: lib/src/widgets/options/mp_altitude_option_widget.dart, lib/src/widgets/options/mp_dimensions_option_widget.dart, lib/src/widgets/options/mp_distance_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get thCommandOptionLengthUnit;

  /// The label for the line direction command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get thCommandOptionLineDirection;

  /// The label for the line gradient command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get thCommandOptionLineGradient;

  /// The label for the line height command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_double_value_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get thCommandOptionLineHeight;

  /// The label for the line point direction command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get thCommandOptionLinePointDirection;

  /// The label for the line point gradient command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get thCommandOptionLinePointGradient;

  /// The label for the mark command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get thCommandOptionMark;

  /// The label for the station name command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_station_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get thCommandOptionName;

  /// The label for the orientation command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_orientation_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get thCommandOptionOrientation;

  /// The label for the outline command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get thCommandOptionOutline;

  /// The label for the point/line/line segment scale command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get thCommandOptionPLScale;

  /// The label for the passage height value command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Passage height'**
  String get thCommandOptionPassageHeightValue;

  /// The label for the place command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get thCommandOptionPlace;

  /// The label for the point height value command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get thCommandOptionPointHeightValue;

  /// The label for the projection command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get thCommandOptionProjection;

  /// The label for the rebelays command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rebelays'**
  String get thCommandOptionRebelays;

  /// The label for the reverse command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Reverse'**
  String get thCommandOptionReverse;

  /// The label for the scrap command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_scrap_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Scrap'**
  String get thCommandOptionScrap;

  /// The label for the scrap scale command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, _MPAddScrapDialogWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get thCommandOptionScrapScale;

  /// The label for the sketch command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_sketch_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Sketch'**
  String get thCommandOptionSketch;

  /// The label for the smooth command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Smooth'**
  String get thCommandOptionSmooth;

  /// The label for the station names command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_station_names_option_widget.dart, lib/src/widgets/options/mp_stations_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Station names'**
  String get thCommandOptionStationNames;

  /// The label for the stations command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stations'**
  String get thCommandOptionStations;

  /// The label for the subtype command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_subtype_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Subtype'**
  String get thCommandOptionSubtype;

  /// The label for the text command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get thCommandOptionText;

  /// The label for the title command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get thCommandOptionTitle;

  /// The label for the unrecognized command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString, lib/src/widgets/options/mp_text_type_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Unrecognized command option'**
  String get thCommandOptionUnrecognized;

  /// The label for the visibility command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get thCommandOptionVisibility;

  /// The label for the walls command option type. Used on: MPTextToUser._initializeCommandOptionTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Walls'**
  String get thCommandOptionWalls;

  /// The label for the area element type. Used on: MPTextToUser._initializeElementTypeAsString, lib/src/widgets/inputs/mp_pla_type_input_widget.dart, lib/src/widgets/mp_multiple_elements_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get thElementArea;

  /// The label for the area border ID element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Area border ID'**
  String get thElementAreaBorderTHID;

  /// The label for the Bézier curve line segment element type. Used on: MPLineSegmentTypeWidget.build, MPTextToUser._initializeElementTypeAsString, MPTextToUser.getLineSegmentTypeChoices, lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Bézier curve line segment'**
  String get thElementBezierCurveLineSegment;

  /// The label for the comment element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get thElementComment;

  /// The label for the empty line element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Empty line'**
  String get thElementEmptyLine;

  /// The label for the encoding element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Encoding'**
  String get thElementEncoding;

  /// The label for the end area element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'End area'**
  String get thElementEndArea;

  /// The label for the end comment element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'End comment'**
  String get thElementEndComment;

  /// The label for the end line element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'End line'**
  String get thElementEndLine;

  /// The label for the end scrap element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'End scrap'**
  String get thElementEndScrap;

  /// The label for the join element type, a join line of a .th2 file. Used on: MPTextToUser._initializeElementTypeAsString, TH2ElementTreeAux.buildLabel
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get thElementJoin;

  /// The label for the line element type. Used on: MPTextToUser._initializeElementTypeAsString, lib/src/widgets/inputs/mp_pla_type_input_widget.dart, lib/src/widgets/mp_multiple_elements_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get thElementLine;

  /// The label for the line segment element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Line segment'**
  String get thElementLineSegment;

  /// The label for the multiline comment element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Multiline comment'**
  String get thElementMultilineComment;

  /// The label for the multiline comment content element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Multiline comment content'**
  String get thElementMultilineCommentContent;

  /// The label for the point element type. Used on: MPTextToUser._initializeElementTypeAsString, lib/src/widgets/inputs/mp_pla_type_input_widget.dart, lib/src/widgets/mp_multiple_elements_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get thElementPoint;

  /// The label for the scrap element type. Used on: MPTextToUser._initializeElementTypeAsString, _MPScrapOptionsEditWidgetState.build
  ///
  /// In en, this message translates to:
  /// **'Scrap'**
  String get thElementScrap;

  /// The label for the straight line segment element type. Used on: MPLineSegmentTypeWidget.build, MPTextToUser._initializeElementTypeAsString, MPTextToUser.getLineSegmentTypeChoices, lib/src/widgets/mp_multiple_end_control_points_clicked_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Straight line segment'**
  String get thElementStraightLineSegment;

  /// The label for the unrecognized element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Unrecognized '**
  String get thElementUnrecognized;

  /// The label for the XTherion config element type. Used on: MPTextToUser._initializeElementTypeAsString
  ///
  /// In en, this message translates to:
  /// **'XTherion config'**
  String get thElementXTherionConfig;

  /// The label for the abyss entrance line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Abyss entrance'**
  String get thLineAbyssEntrance;

  /// The label for the arrow line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get thLineArrow;

  /// The label for the border line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get thLineBorder;

  /// The label for the ceiling meander line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ceiling meander'**
  String get thLineCeilingMeander;

  /// The label for the ceiling step line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ceiling step'**
  String get thLineCeilingStep;

  /// The label for the chimney line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Chimney'**
  String get thLineChimney;

  /// The label for the contour line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Contour'**
  String get thLineContour;

  /// The label for the dripline line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Dripline'**
  String get thLineDripline;

  /// The label for the fault line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Fault'**
  String get thLineFault;

  /// The label for the fixed ladder line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Fixed ladder'**
  String get thLineFixedLadder;

  /// The label for the floor meander line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Floor meander'**
  String get thLineFloorMeander;

  /// The label for the floor step line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Floor step'**
  String get thLineFloorStep;

  /// The label for the flowstone line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flowstone'**
  String get thLineFlowstone;

  /// The label for the gradient line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get thLineGradient;

  /// The label for the handrail line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Handrail'**
  String get thLineHandrail;

  /// The label for the joint line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Joint'**
  String get thLineJoint;

  /// The label for the label line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get thLineLabel;

  /// The label for the low ceiling line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Low ceiling'**
  String get thLineLowCeiling;

  /// The label for the map connection line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Map connection'**
  String get thLineMapConnection;

  /// The label for the moonmilk line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Moonmilk'**
  String get thLineMoonmilk;

  /// The label for the overhang line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Overhang'**
  String get thLineOverhang;

  /// The label for the pit line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pit'**
  String get thLinePit;

  /// The label for the pit chimney line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pit chimney'**
  String get thLinePitChimney;

  /// The label for the pitch line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get thLinePitch;

  /// The label for the rimstone dam line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rimstone dam'**
  String get thLineRimstoneDam;

  /// The label for the rimstone pool line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rimstone pool'**
  String get thLineRimstonePool;

  /// The label for the rock border line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rock border'**
  String get thLineRockBorder;

  /// The label for the rock edge line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rock edge'**
  String get thLineRockEdge;

  /// The label for the rope line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rope'**
  String get thLineRope;

  /// The label for the rope ladder line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rope ladder'**
  String get thLineRopeLadder;

  /// The label for the section line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get thLineSection;

  /// The label for the slope line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Slope'**
  String get thLineSlope;

  /// The label for the steps line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get thLineSteps;

  /// The label for the survey line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Survey'**
  String get thLineSurvey;

  /// The label for the U line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get thLineU;

  /// The label for the unknown line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get thLineUnknown;

  /// The label for the via ferrata line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Via ferrata'**
  String get thLineViaFerrata;

  /// The label for the walkway line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Walkway'**
  String get thLineWalkWay;

  /// The label for the wall line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Wall'**
  String get thLineWall;

  /// The label for the water flow line type. Used on: MPTextToUser._initializeLineTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Water flow'**
  String get thLineWaterFlow;

  /// The label for the horizontal adjust multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAdjustChoiceAsString, MPTextToUser._initializeMultipleChoiceFlipChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Horizontal'**
  String get thMultipleChoiceAdjustHorizontal;

  /// The label for the vertical adjust multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAdjustChoiceAsString, MPTextToUser._initializeMultipleChoiceFlipChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Vertical'**
  String get thMultipleChoiceAdjustVertical;

  /// The label for the bottom align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString, MPTextToUser._initializeMultipleChoicePlaceChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Bottom'**
  String get thMultipleChoiceAlignBottom;

  /// The label for the bottom left align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Bottom left'**
  String get thMultipleChoiceAlignBottomLeft;

  /// The label for the bottom right align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Bottom right'**
  String get thMultipleChoiceAlignBottomRight;

  /// The label for the center align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString, MPTextToUser._initializeMultipleChoiceLineGradientChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointGradientChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Center'**
  String get thMultipleChoiceAlignCenter;

  /// The label for the left align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get thMultipleChoiceAlignLeft;

  /// The label for the right align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get thMultipleChoiceAlignRight;

  /// The label for the top align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString, MPTextToUser._initializeMultipleChoicePlaceChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get thMultipleChoiceAlignTop;

  /// The label for the top left align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Top left'**
  String get thMultipleChoiceAlignTopLeft;

  /// The label for the top right align multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceAlignChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Top right'**
  String get thMultipleChoiceAlignTopRight;

  /// The label for the begin arrow position multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceArrowPositionChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointDirectionChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get thMultipleChoiceArrowPositionBegin;

  /// The label for the both arrow position multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceArrowPositionChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointDirectionChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get thMultipleChoiceArrowPositionBoth;

  /// The label for the end arrow position multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceArrowPositionChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointDirectionChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get thMultipleChoiceArrowPositionEnd;

  /// The label for the none flip multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceArrowPositionChoiceAsString, MPTextToUser._initializeMultipleChoiceFlipChoiceAsString, MPTextToUser._initializeMultipleChoiceLineGradientChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointDirectionChoiceAsString, MPTextToUser._initializeMultipleChoiceLinePointGradientChoiceAsString, MPTextToUser._initializeMultipleChoiceOutlineChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get thMultipleChoiceFlipNone;

  /// The label for the point line point gradient multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceLinePointGradientChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Point'**
  String get thMultipleChoiceLinePointGradientPoint;

  /// The label for the auto auto/on/off multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceOnOffAutoChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get thMultipleChoiceOnOffAutoAuto;

  /// The label for the off on/off multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceOnOffAutoChoiceAsString, MPTextToUser._initializeMultipleChoiceOnOffChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get thMultipleChoiceOnOffOff;

  /// The label for the on on/off multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceOnOffAutoChoiceAsString, MPTextToUser._initializeMultipleChoiceOnOffChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get thMultipleChoiceOnOffOn;

  /// The label for the in outline multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceOutlineChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get thMultipleChoiceOutlineIn;

  /// The label for the out outline multiple choice type. Used on: MPTextToUser._initializeMultipleChoiceOutlineChoiceAsString
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get thMultipleChoiceOutlineOut;

  /// The label for the default place multiple choice type. Used on: MPTextToUser._initializeMultipleChoicePlaceChoiceAsString, lib/src/pages/mp_settings_page.dart
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get thMultipleChoicePlaceDefault;

  /// The label for the air draught point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Air draught'**
  String get thPointAirDraught;

  /// The label for the altar point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Altar'**
  String get thPointAltar;

  /// The label for the altitude point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Altitude'**
  String get thPointAltitude;

  /// The label for the anastomosis point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Anastomosis'**
  String get thPointAnastomosis;

  /// The label for the anchor point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Anchor'**
  String get thPointAnchor;

  /// The label for the aragonite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Aragonite'**
  String get thPointAragonite;

  /// The label for the archeo excavation point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Archeo excavation'**
  String get thPointArcheoExcavation;

  /// The label for the archeo material point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Archeo material'**
  String get thPointArcheoMaterial;

  /// The label for the audio point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get thPointAudio;

  /// The label for the bat point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bat'**
  String get thPointBat;

  /// The label for the bedrock point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bedrock'**
  String get thPointBedrock;

  /// The label for the blocks point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get thPointBlocks;

  /// The label for the bones point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bones'**
  String get thPointBones;

  /// The label for the borehole point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Borehole'**
  String get thPointBorehole;

  /// The label for the breakdown choke point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Breakdown choke'**
  String get thPointBreakdownChoke;

  /// The label for the bridge point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bridge'**
  String get thPointBridge;

  /// The label for the camp point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Camp'**
  String get thPointCamp;

  /// The label for the cave pearl point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Cave pearl'**
  String get thPointCavePearl;

  /// The label for the clay point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get thPointClay;

  /// The label for the clay choke point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clay choke'**
  String get thPointClayChoke;

  /// The label for the clay tree point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clay tree'**
  String get thPointClayTree;

  /// The label for the continuation point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Continuation'**
  String get thPointContinuation;

  /// The label for the crystal point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Crystal'**
  String get thPointCrystal;

  /// The label for the curtain point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Curtain'**
  String get thPointCurtain;

  /// The label for the curtains point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Curtains'**
  String get thPointCurtains;

  /// The label for the danger point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get thPointDanger;

  /// The label for the date point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get thPointDate;

  /// The label for the debris point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Debris'**
  String get thPointDebris;

  /// The label for the dig point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Dig'**
  String get thPointDig;

  /// The label for the dimensions point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get thPointDimensions;

  /// The label for the disc pillar point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc pillar'**
  String get thPointDiscPillar;

  /// The label for the disc pillars point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc pillars'**
  String get thPointDiscPillars;

  /// The label for the disc stalactite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc stalactite'**
  String get thPointDiscStalactite;

  /// The label for the disc stalactites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc stalactites'**
  String get thPointDiscStalactites;

  /// The label for the disc stalagmite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc stalagmite'**
  String get thPointDiscStalagmite;

  /// The label for the disc stalagmites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disc stalagmites'**
  String get thPointDiscStalagmites;

  /// The label for the disk point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Disk'**
  String get thPointDisk;

  /// The label for the electric light point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Electric light'**
  String get thPointElectricLight;

  /// The label for the entrance point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Entrance'**
  String get thPointEntrance;

  /// The label for the ex voto point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ex voto'**
  String get thPointExVoto;

  /// The label for the extra point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get thPointExtra;

  /// The label for the fixed ladder point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Fixed ladder'**
  String get thPointFixedLadder;

  /// The label for the flowstone point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flowstone'**
  String get thPointFlowstone;

  /// The label for the flowstone choke point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flowstone choke'**
  String get thPointFlowstoneChoke;

  /// The label for the flute point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flute'**
  String get thPointFlute;

  /// The label for the gate point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get thPointGate;

  /// The label for the gradient point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gradient'**
  String get thPointGradient;

  /// The label for the guano point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Guano'**
  String get thPointGuano;

  /// The label for the gypsum point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gypsum'**
  String get thPointGypsum;

  /// The label for the gypsum flower point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Gypsum flower'**
  String get thPointGypsumFlower;

  /// The label for the handrail point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Handrail'**
  String get thPointHandrail;

  /// The label for the height point type. Used on: MPTextToUser._initializePointTypeAsString, lib/src/widgets/options/mp_point_height_option_widget.dart, lib/src/widgets/options/mp_scrap_scale_option_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get thPointHeight;

  /// The label for the helictite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Helictite'**
  String get thPointHelictite;

  /// The label for the helictites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Helictites'**
  String get thPointHelictites;

  /// The label for the human bones point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Human bones'**
  String get thPointHumanBones;

  /// The label for the ice point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get thPointIce;

  /// The label for the ice pillar point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice pillar'**
  String get thPointIcePillar;

  /// The label for the ice stalactite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice stalactite'**
  String get thPointIceStalactite;

  /// The label for the ice stalagmite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice stalagmite'**
  String get thPointIceStalagmite;

  /// The label for the karren point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Karren'**
  String get thPointKarren;

  /// The label for the label point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get thPointLabel;

  /// The label for the low end point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Low end'**
  String get thPointLowEnd;

  /// The label for the map connection point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Map connection'**
  String get thPointMapConnection;

  /// The label for the masonry point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Masonry'**
  String get thPointMasonry;

  /// The label for the moonmilk point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Moonmilk'**
  String get thPointMoonmilk;

  /// The label for the mud point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Mud'**
  String get thPointMud;

  /// The label for the mudcrack point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Mudcrack'**
  String get thPointMudcrack;

  /// The label for the name plate point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Name plate'**
  String get thPointNameplate;

  /// The label for the narrow end point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Narrow end'**
  String get thPointNarrowEnd;

  /// The label for the no equipment point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get thPointNoEquipment;

  /// The label for the no wheelchair point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'No wheelchair'**
  String get thPointNoWheelchair;

  /// The label for the paleo material point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Paleo material'**
  String get thPointPaleoMaterial;

  /// The label for the passage height point type. Used on: MPTextToUser._initializePointTypeAsString, lib/src/widgets/options/mp_passage_height_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Passage height'**
  String get thPointPassageHeight;

  /// The label for the pebbles point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pebbles'**
  String get thPointPebbles;

  /// The label for the pendant point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pendant'**
  String get thPointPendant;

  /// The label for the photo point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get thPointPhoto;

  /// The label for the pillar point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillar'**
  String get thPointPillar;

  /// The label for the pillar with curtains point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillar with curtains'**
  String get thPointPillarWithCurtains;

  /// The label for the pillars point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillars'**
  String get thPointPillars;

  /// The label for the pillars with curtains point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pillars with curtains'**
  String get thPointPillarsWithCurtains;

  /// The label for the popcorn point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Popcorn'**
  String get thPointPopcorn;

  /// The label for the raft point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Raft'**
  String get thPointRaft;

  /// The label for the raft cone point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Raft cone'**
  String get thPointRaftCone;

  /// The label for the remark point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Remark'**
  String get thPointRemark;

  /// The label for the rimstone dam point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rimstone dam'**
  String get thPointRimstoneDam;

  /// The label for the rimstone pool point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rimstone pool'**
  String get thPointRimstonePool;

  /// The label for the root point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get thPointRoot;

  /// The label for the rope point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rope'**
  String get thPointRope;

  /// The label for the rope ladder point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Rope ladder'**
  String get thPointRopeLadder;

  /// The label for the sand point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get thPointSand;

  /// The label for the scallop point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Scallop'**
  String get thPointScallop;

  /// The label for the section point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get thPointSection;

  /// The label for the seed germination point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Seed germination'**
  String get thPointSeedGermination;

  /// The label for the sink point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Sink'**
  String get thPointSink;

  /// The label for the snow point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get thPointSnow;

  /// The label for the soda straw point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Soda straw'**
  String get thPointSodaStraw;

  /// The label for the spring point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get thPointSpring;

  /// The label for the stalactite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactite'**
  String get thPointStalactite;

  /// The label for the stalactite stalagmite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactite stalagmite'**
  String get thPointStalactiteStalagmite;

  /// The label for the stalactites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactites'**
  String get thPointStalactites;

  /// The label for the stalactites stalagmites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalactites stalagmites'**
  String get thPointStalactitesStalagmites;

  /// The label for the stalagmite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalagmite'**
  String get thPointStalagmite;

  /// The label for the stalagmites point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Stalagmites'**
  String get thPointStalagmites;

  /// The label for the station point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Station'**
  String get thPointStation;

  /// The label for the station name point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Station name'**
  String get thPointStationName;

  /// The label for the steps point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get thPointSteps;

  /// The label for the traverse point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Traverse'**
  String get thPointTraverse;

  /// The label for the tree trunk point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Tree trunk'**
  String get thPointTreeTrunk;

  /// The label for the user defined point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get thPointU;

  /// The label for the unknown point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get thPointUnknown;

  /// The label for the vegetable debris point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Vegetable debris'**
  String get thPointVegetableDebris;

  /// The label for the via ferrata point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Via ferrata'**
  String get thPointViaFerrata;

  /// The label for the volcano point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Volcano'**
  String get thPointVolcano;

  /// The label for the walkway point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Walkway'**
  String get thPointWalkway;

  /// The label for the wall calcite point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Wall calcite'**
  String get thPointWallCalcite;

  /// The label for the water point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get thPointWater;

  /// The label for the water drip point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Water drip'**
  String get thPointWaterDrip;

  /// The label for the water flow point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Water flow'**
  String get thPointWaterFlow;

  /// The label for the wheelchair point type. Used on: MPTextToUser._initializePointTypeAsString
  ///
  /// In en, this message translates to:
  /// **'Wheelchair'**
  String get thPointWheelchair;

  /// Diagnostic shown when a project cannot be opened. Used on: THProjectController.openProject
  ///
  /// In en, this message translates to:
  /// **'Failed to open project: {error}'**
  String thProjectOpenFailed(Object error);

  /// Project tree warning on a .th or configuration file line whose command word is not in lowercase, as "INPUT cave.th". Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Therion knows commands only in lowercase, so it doesn\'t know \"{command}\" and stops with an error on this line. Mapiah reads it as \"{lowercase}\".'**
  String thProjectParseCommandCase(String command, String lowercase);

  /// Project tree warning on a file included again while it is already being loaded. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Cycle detected: \"{fileName}\" is already loaded.'**
  String thProjectParseCycleDetected(String fileName);

  /// Project tree warning on a survey, map, scrap, surface or centreline line with a word after its arguments that is not an option, as "survey s extra". Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'\"{argument}\" is one argument too many for \"{command}\", so Therion stops with an error on this line, reading it as an unknown option.'**
  String thProjectParseExtraArguments(String command, String argument);

  /// Project tree error on a source or input line whose file doesn't exist. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'File not found: {path}'**
  String thProjectParseFileNotFound(String path);

  /// Project tree error on an import line whose file doesn't exist. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Import file not found: {path}'**
  String thProjectParseImportFileNotFound(String path);

  /// Project tree warning on a file with bytes that aren't valid in its encoding. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'File is not valid {encoding} text. Its invalid bytes are shown as placeholder characters and saved unchanged. Add an \"encoding\" line declaring its actual encoding.'**
  String thProjectParseInvalidEncoding(String encoding);

  /// Project tree warning on a survey, map, scrap, equate or join line without the arguments Therion requires, as in "survey" alone or "equate 1". Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" doesn\'t have the arguments Therion requires (at least {count}), so Therion stops with an error on this line.'**
  String thProjectParseMissingArguments(String command, String count);

  /// Project tree warning on a source, input or import path that ends its line in a non-ASCII character. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Path \"{path}\" ends its line in a non-ASCII character. Therion drops it on x86-64 Linux, Windows and macOS but keeps it on ARM Linux, so the path names a different file depending on where Therion runs. Put the path in quotes, or a comment after it.'**
  String thProjectParsePathEndsInNonAscii(String path);

  /// Project tree error on a line of a .th or configuration file that can't be parsed. The detail is the parser's own text, in English. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'Syntax error at line {line}: {detail}'**
  String thProjectParseSyntaxError(String line, String detail);

  /// Project tree warning on an input, source or import line without exactly the one file name Therion expects, as in "input a b" or "input" alone. Used on: THProjectParseErrorTextAux.userMessage
  ///
  /// In en, this message translates to:
  /// **'\"{command}\" isn\'t followed by the one file name Therion expects, so Therion stops with an error on this line.'**
  String thProjectParseWrongArgumentCount(String command);

  /// Diagnostic shown when a project cannot be reloaded. Used on: THProjectController.reloadProject
  ///
  /// In en, this message translates to:
  /// **'Failed to reload project: {error}'**
  String thProjectReloadFailed(Object error);

  /// Diagnostic shown when Save As cannot write the destination file or rebuild the project around it. Used on: THProjectController.saveTextProjectFileAs
  ///
  /// In en, this message translates to:
  /// **'Failed to save {path} as {destination}: {error}'**
  String thProjectSaveAsFailed(Object path, Object destination, Object error);

  /// Diagnostic shown when a project file cannot be saved. Used on: THProjectController.saveProjectFile
  ///
  /// In en, this message translates to:
  /// **'Failed to save {path}: {error}'**
  String thProjectSaveFailed(Object path, Object error);

  /// Tooltip of the dot on a project tree file row whose file has unsaved changes. Used on: THProjectTreeNodeWidget._buildDirtyDot
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get thProjectTreeDirtyDotTooltip;

  /// One error or warning in the tooltip of the error dot on a project tree file row: its line in the file and its message. Used on: THProjectTreeNodeWidget._errorDotTooltip
  ///
  /// In en, this message translates to:
  /// **'Line {lineNumber}: {detail}'**
  String thProjectTreeErrorDotLine(int lineNumber, String detail);

  /// Last line of the tooltip of the error dot on a project tree file row when not every error is listed. Used on: THProjectTreeNodeWidget._errorDotTooltip
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {…and 1 more} other {…and {count} more}}'**
  String thProjectTreeErrorDotMore(int count);

  /// First line of the tooltip of the error dot on a project tree file row: how many errors and warnings the file has. Used on: THProjectTreeNodeWidget._errorDotTooltip
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 problem} other {{count} problems}}'**
  String thProjectTreeErrorDotTooltip(int count);

  /// Hint below the message of a missing .th or .th2 file. Used on: THMissingFileViewWidget._buildView
  ///
  /// In en, this message translates to:
  /// **'To create it, right-click its row in the project tree and choose \"Create file\".'**
  String get thProjectTreeMissingFileCreateHint;

  /// Drawing area content while the project tree row of a file that doesn't exist, named by a source or input line of another file, is selected. Used on: THMissingFileViewWidget._buildView
  ///
  /// In en, this message translates to:
  /// **'{path} doesn\'t exist. {includingFile} names it on line {line}.'**
  String thProjectTreeMissingFileMessage(
    String path,
    String includingFile,
    int line,
  );

  /// Drawing area content while the project tree row of a project root file that doesn't exist is selected. Used on: THMissingFileViewWidget._buildView
  ///
  /// In en, this message translates to:
  /// **'{path} doesn\'t exist.'**
  String thProjectTreeMissingRootMessage(String path);

  /// The label for the projection line type. Used on: _MPAddScrapDialogWidgetState.build, lib/src/widgets/options/mp_projection_option_overlay_window_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Projection'**
  String get thProjection;

  /// The error message for empty subtype. Used on: lib/src/widgets/options/mp_subtype_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Subtype empty'**
  String get thSubtypeEmpty;

  /// The label for the subtype type. Used on: lib/src/widgets/options/mp_subtype_option_widget.dart
  ///
  /// In en, this message translates to:
  /// **'Subtype'**
  String get thSubtypeLabel;

  /// The label for the invisible border subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Invisible'**
  String get thSubtypeLineBorderInvisible;

  /// The label for the presumed border subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Presumed'**
  String get thSubtypeLineBorderPresumed;

  /// The label for the temporary border subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Temporary'**
  String get thSubtypeLineBorderTemporary;

  /// The label for the visible border subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Visible'**
  String get thSubtypeLineBorderVisible;

  /// The label for the cave survey subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Cave'**
  String get thSubtypeLineSurveyCave;

  /// The label for the surface survey subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Surface'**
  String get thSubtypeLineSurveySurface;

  /// The label for the bedrock wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Bedrock'**
  String get thSubtypeLineWallBedrock;

  /// The label for the blocks wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Blocks'**
  String get thSubtypeLineWallBlocks;

  /// The label for the clay wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get thSubtypeLineWallClay;

  /// The label for the debris wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Debris'**
  String get thSubtypeLineWallDebris;

  /// The label for the flowstone wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Flowstone'**
  String get thSubtypeLineWallFlowstone;

  /// The label for the ice wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Ice'**
  String get thSubtypeLineWallIce;

  /// The label for the invisible wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Invisible'**
  String get thSubtypeLineWallInvisible;

  /// The label for the moonmilk wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Moonmilk'**
  String get thSubtypeLineWallMoonmilk;

  /// The label for the overlying wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Overlying'**
  String get thSubtypeLineWallOverlying;

  /// The label for the pebbles wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pebbles'**
  String get thSubtypeLineWallPebbles;

  /// The label for the pit wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Pit'**
  String get thSubtypeLineWallPit;

  /// The label for the presumed wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Presumed'**
  String get thSubtypeLineWallPresumed;

  /// The label for the sand wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get thSubtypeLineWallSand;

  /// The label for the underlying wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Underlying'**
  String get thSubtypeLineWallUnderlying;

  /// The label for the unsurveyed wall subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Unsurveyed'**
  String get thSubtypeLineWallUnsurveyed;

  /// The label for the conjectural water flow line subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Conjectural'**
  String get thSubtypeLineWaterFlowConjectural;

  /// The label for the intermittent water flow line subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Intermittent'**
  String get thSubtypeLineWaterFlowIntermittent;

  /// The label for the permanent water flow line subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get thSubtypeLineWaterFlowPermanent;

  /// The label for the summer subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get thSubtypePointAirDraughtSummer;

  /// The label for the undefined subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Undefined'**
  String get thSubtypePointAirDraughtUndefined;

  /// The label for the winter subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get thSubtypePointAirDraughtWinter;

  /// The label for the fixed subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Fixed'**
  String get thSubtypePointStationFixed;

  /// The label for the natural subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Natural'**
  String get thSubtypePointStationNatural;

  /// The label for the painted subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Painted'**
  String get thSubtypePointStationPainted;

  /// The label for the temporary subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Temporary'**
  String get thSubtypePointStationTemporary;

  /// The label for the intermittent water flow subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Intermittent'**
  String get thSubtypePointWaterFlowIntermittent;

  /// The label for the paleo water flow subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Paleo'**
  String get thSubtypePointWaterFlowPaleo;

  /// The label for the permanent water flow subtype. Used on: MPTextToUser._initializeSubtypeAsString
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get thSubtypePointWaterFlowPermanent;

  /// Button of the unsaved-changes question that drops the file's changes and goes on. Used on: MPUnsavedChangesDialog
  ///
  /// In en, this message translates to:
  /// **'Don\'t save'**
  String get unsavedChangesDialogDontSave;

  /// Explanation under the title of the unsaved-changes question. Used on: MPUnsavedChangesDialog
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost if you don\'t save them.'**
  String get unsavedChangesDialogMessage;

  /// Button of the unsaved-changes question that saves this file and every remaining one without asking, then goes on. Shown only when several files are asked about. Used on: MPUnsavedChangesDialog
  ///
  /// In en, this message translates to:
  /// **'Save all'**
  String get unsavedChangesDialogSaveAll;

  /// Title of the question asked before unsaved changes to a file would be dropped, such as when closing its tab or reloading it. Used on: MPUnsavedChangesDialog
  ///
  /// In en, this message translates to:
  /// **'Save changes to \"{fileName}\"?'**
  String unsavedChangesDialogTitle(Object fileName);

  /// Shown when a save started from the unsaved-changes question fails, which stops the action that would have dropped the changes. Used on: MPUnsavedChangesGuard
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save \"{fileName}\". Its changes are kept, and nothing was closed or reloaded.'**
  String unsavedChangesSaveFailedMessage(Object fileName);

  /// Body text for the update available dialog. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'A newer version is available.\n\nCurrent: {currentVersion}\nLatest: {latestVersion} ({tagName})\n\nDownload: {releaseUrl}'**
  String updateAvailableBody(
    Object currentVersion,
    Object latestVersion,
    Object tagName,
    Object releaseUrl,
  );

  /// Additional update dialog information showing how old the installed version is relative to the latest stable release, by commit count and days. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Installed version is {commitCount, plural, one {1 commit} other {{commitCount} commits}} and {dayCount, plural, one {1 day} other {{dayCount} days}} behind the latest release.'**
  String updateAvailableInstalledVersionAge(int commitCount, int dayCount);

  /// Title for the update available dialog. Used on: MPDialogAux.newVersionTitle, lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailableTitle;

  /// Title for the update available dialog including the number of newer versions. Used on: MPDialogAux.newVersionTitle, lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {1 newer Mapiah version available} other {{count} newer Mapiah versions available}}'**
  String updateAvailableTitleWithCount(int count);

  /// Body text for the update check failure dialog when a non-200 HTTP status is returned. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Update server returned HTTP {statusCode}.'**
  String updateCheckFailedHttpStatusBody(Object statusCode);

  /// Body text for the update check failure dialog when there is no response. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to check for updates because the server did not respond. Do you have an internet connection?'**
  String get updateCheckFailedNoAnswerBody;

  /// Body text for the update check failure dialog when parsing fails. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to read the latest version from the update server.'**
  String get updateCheckFailedParsingBody;

  /// Body text for the update check failure dialog when parsing fails and a tag is available. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to parse the latest version tag: {tagName}'**
  String updateCheckFailedParsingWithTagBody(Object tagName);

  /// Title for the update check failure dialog. Used on: lib/src/auxiliary/mp_dialog_aux.dart
  ///
  /// In en, this message translates to:
  /// **'Update check failed'**
  String get updateCheckFailedTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
