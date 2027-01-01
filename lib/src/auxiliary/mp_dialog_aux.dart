// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/auxiliary/mp_file_manager_aux.dart';
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_survey_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_written_join_aux.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/widgets/inputs/mp_decimal_separator_formatter.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_joins_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_scrap_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_survey_dialog_widget.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_error_dialog.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_file_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/widgets/mp_rename_file_dialog_widget.dart';
import 'package:mapiah/src/auxiliary/mp_build_description.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_development_build_info.dart';
import 'package:mapiah/src/auxiliary/mp_new_instance_aux.dart';
import 'package:mapiah/src/auxiliary/mp_system_open_files_aux.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/widgets/mp_coordinate_systems_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_open_another_project_dialog.dart';
import 'package:mapiah/src/auxiliary/mp_svg_aux.dart';
import 'package:mapiah/src/auxiliary/mp_url_launcher.dart';
import 'package:mapiah/src/auxiliary/mp_version_check_aux.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/xvi/xvi_file.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/xvi_file_parser.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_modal_overlay_widget.dart';
import 'package:mapiah/src/widgets/mp_new_project_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_new_project_file_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_equate_stations_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_fix_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_unincluded_file_picker_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_therion_fails_to_run_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_therion_run_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_url_text_widget.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_scope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

class MPDialogAux {
  // Prevent multiple stacked error dialogs
  static bool _isXVIErrorDialogOpen = false;
  static bool _isSVGErrorDialogOpen = false;
  static bool _isUnhandledErrorDialogOpen = false;
  static bool _isUpdateDialogOpen = false;
  static bool _isUpdateCheckRunning = false;

  static final Map<MPFilePickerType, bool> _isFilePickerOpen = {
    for (var type in MPFilePickerType.values) type: false,
  };

  /// The directory file pickers open in: the last accessed one, or the debug
  /// test files in debug builds, when it still exists; otherwise null, so the
  /// picker opens in the operating system's default directory.
  static Future<String?> pickerInitialDirectory() {
    final String lastAccessedDirectory =
        mpLocator.mpGeneralController.lastAccessedDirectory;

    return MPDirectoryAux.pickerInitialDirectory(
      lastAccessedDirectory.isEmpty
          ? (kDebugMode ? thDebugPath : null)
          : lastAccessedDirectory,
    );
  }

  /// Logs [error], raised while opening a file picker, and tells the user
  /// about it: otherwise the command that asked for the picker would seem to
  /// do nothing (#48).
  static Future<void> showFilePickerErrorDialog(
    String logMessage,
    Object error,
    StackTrace stackTrace,
  ) async {
    mpLocator.mpLog.e(logMessage, error: error, stackTrace: stackTrace);

    final BuildContext? context =
        mpLocator.mpGeneralController.activeWindow.navigatorKey.currentContext;

    if ((context == null) || !context.mounted) {
      return;
    }

    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) => MPErrorDialog(
        title: appLocalizations.filePickerErrorTitle,
        errorMessages: <String>[
          appLocalizations.filePickerErrorBody(error.toString()),
        ],
      ),
    );
  }

  /// Picks an image or XVI file.
  /// Returns:
  ///   - XVIFile (parsed) if an .xvi file was chosen.
  ///   - ui.Image if a raster image (png/jpg/jpeg/webp/gif) was chosen.
  ///   - null if cancelled or error.
  static Future<PickImageFileReturn> pickImageFile(
    BuildContext context, {
    List<String>? allowedExtensions,
  }) async {
    if (_isFilePickerOpen[MPFilePickerType.image] == true) {
      return PickImageFileReturn(type: PickImageFileReturnType.empty);
    }

    _isFilePickerOpen[MPFilePickerType.image] = true;

    allowedExtensions = getMulticaseList(
      (allowedExtensions == null || allowedExtensions.isEmpty)
          ? [
              'gif',
              'jpeg',
              'jpg',
              'png',
              'svg',

              /// PNM and PPM are not supported by dart:ui package.
              // 'pnm',
              // 'ppm',
              'xvi',
            ]
          : allowedExtensions,
    ).toList();

    try {
      final PlatformFile? picked;

      try {
        picked = await FilePicker.pickFile(
          dialogTitle: mpLocator.appLocalizations.th2FilePickSelectImageFile,
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
          linuxOptions: const LinuxOptions(lockParentWindow: true),
          windowsOptions: const WindowsOptions(lockParentWindow: true),
          initialDirectory: await pickerInitialDirectory(),
        );
      } catch (e, st) {
        unawaited(
          showFilePickerErrorDialog('Error picking image/XVI file', e, st),
        );

        return PickImageFileReturn(type: PickImageFileReturnType.empty);
      }

      if (picked == null) {
        mpLocator.mpLog.i('No file selected (image/XVI).');

        return PickImageFileReturn(type: PickImageFileReturnType.empty);
      }

      final String filename = picked.path ?? picked.name;
      final String lowerName = filename.toLowerCase();

      final Uint8List bytes = await picked.readAsBytes();
      final String? pickedPath = picked.path;

      if (pickedPath != null) {
        mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(
          pickedPath,
        );
      }

      if (lowerName.endsWith('.xvi')) {
        try {
          final (XVIFile? xviFile, bool isSuccessful, List<String> errors) =
              await XVIFileParser.parseInBackground(filename, fileBytes: bytes);

          if (!isSuccessful || errors.isNotEmpty || xviFile == null) {
            await showXVIParsingErrorsDialog(context, errors);

            return PickImageFileReturn(type: PickImageFileReturnType.empty);
          }

          return PickImageFileReturn(
            type: PickImageFileReturnType.xviFile,
            xviFile: xviFile,
            filename: filename,
          );
        } catch (e, st) {
          mpLocator.mpLog.e(
            'Failed to parse XVI file',
            error: e,
            stackTrace: st,
          );
          await showXVIParsingErrorsDialog(context, [e.toString()]);

          return PickImageFileReturn(type: PickImageFileReturnType.empty);
        }
      }

      if (lowerName.endsWith(mpSVGExtension)) {
        try {
          final String svgText = utf8.decode(bytes);
          final MPSVGMetadataInfo metadataInfo = MPSVGAux.parseMetadataInfo(
            svgText,
          );
          final MPSVGIntrinsicSizeInfo? intrinsicSizeInfo =
              metadataInfo.hasViewBox || metadataInfo.hasWidthAndHeight
              ? metadataInfo.resolveIntrinsicSizeInfo()
              : await promptSVGImportSize(
                  context: context,
                  metadataInfo: metadataInfo,
                );

          if (intrinsicSizeInfo == null) {
            return PickImageFileReturn(type: PickImageFileReturnType.empty);
          }

          return PickImageFileReturn(
            type: PickImageFileReturnType.svgImage,
            svgIntrinsicSizeInfo: intrinsicSizeInfo,
            filename: filename,
          );
        } catch (e, st) {
          mpLocator.mpLog.e(
            'Failed to parse SVG file',
            error: e,
            stackTrace: st,
          );
          await showSVGImportErrorsDialog(context, <String>[e.toString()]);

          return PickImageFileReturn(type: PickImageFileReturnType.empty);
        }
      }

      Future<ui.Image> decodeImage(Uint8List data) async {
        final ui.Codec codec = await ui.instantiateImageCodec(data);
        final ui.FrameInfo frame = await codec.getNextFrame();

        return frame.image;
      }

      try {
        final ui.Image image = await decodeImage(bytes);

        return PickImageFileReturn(
          type: PickImageFileReturnType.rasterImage,
          image: image,
          filename: filename,
        );
      } catch (e, st) {
        mpLocator.mpLog.e('Failed to decode image', error: e, stackTrace: st);

        return PickImageFileReturn(type: PickImageFileReturnType.empty);
      }
    } catch (e, st) {
      mpLocator.mpLog.e(
        'Error picking image/XVI file',
        error: e,
        stackTrace: st,
      );

      return PickImageFileReturn(type: PickImageFileReturnType.empty);
    } finally {
      _isFilePickerOpen[MPFilePickerType.image] = false;
    }
  }

  static Set<String> getMulticaseList(Iterable<String> items) {
    final Set<String> multicase = {};
    final Set<String> lowerSet = {};

    for (final String item in items) {
      lowerSet.add(item.toLowerCase());
    }
    for (final String item in lowerSet) {
      multicase.add(item);
      multicase.add(item.toUpperCase());
    }

    return multicase;
  }

  static Future<void> showUnhandledErrorDialog(
    Object error,
    StackTrace? stackTrace, {
    BuildContext? context,
  }) async {
    if (_isUnhandledErrorDialogOpen) {
      return;
    }

    _isUnhandledErrorDialogOpen = true;

    final List<String> errorMessages = <String>[
      mpLocator.appLocalizations.mpUnhandledErrorException,
      error.toString(),
    ];

    if (stackTrace != null) {
      final String stack = stackTrace.toString().trimRight();
      if (stack.isNotEmpty) {
        errorMessages.add('');
        errorMessages.add(
          mpLocator.appLocalizations.mpUnhandledErrorStackTrace,
        );
        errorMessages.addAll(stack.split('\n'));
      }
    }

    void showNow() {
      final BuildContext? ctx =
          mpLocator
              .mpGeneralController
              .activeWindow
              .navigatorKey
              .currentContext ??
          context;
      if (ctx == null) {
        _isUnhandledErrorDialogOpen = false;
        return;
      }

      showDialog<void>(
        context: ctx,
        useRootNavigator: true,
        barrierDismissible: true,
        builder: (ctx2) => MPErrorDialog(
          title: mpLocator.appLocalizations.mpUnhandledErrorTitle,
          errorMessages: errorMessages,
        ),
      ).whenComplete(() {
        _isUnhandledErrorDialogOpen = false;
      });
    }

    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle) {
      showNow();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => showNow());
    }
  }

  /// The newer version found by the last successful check of this session,
  /// or null when there is none.
  static MPNewVersionInfo? _newVersionInfo;

  /// Whether a check of this session succeeded, so that [_newVersionInfo] is
  /// known.
  static bool _isNewVersionInfoKnown = false;

  /// Returns the newer version available, or null when there is none or it
  /// can't be found out. Reuses the result of an earlier successful check of
  /// this session; otherwise checks now, without telling the user about
  /// failures, as the About dialog only adds the information when it has it.
  static Future<MPNewVersionInfo?> getNewVersionInfo() async {
    if (_isNewVersionInfoKnown) {
      return _newVersionInfo;
    }

    try {
      final List<dynamic>? tags = await _fetchReleasesSummaryFromWeb(
        reportFailures: false,
      );

      if ((tags == null) || tags.isEmpty) {
        return null;
      }

      return await updateNewVersionInfoFromSummary(tags);
    } catch (e, st) {
      mpLocator.mpLog.e('Update check failed', error: e, stackTrace: st);

      return null;
    }
  }

  /// The newer version found by the last successful check of this session,
  /// if any, without checking.
  static MPNewVersionInfo? get knownNewVersionInfo => _newVersionInfo;

  /// Sets the result of this session's check, as if it had succeeded, or
  /// forgets it when [isKnown] is false.
  @visibleForTesting
  static void setNewVersionInfoForTesting({
    required MPNewVersionInfo? newVersionInfo,
    required bool isKnown,
  }) {
    _newVersionInfo = newVersionInfo;
    _isNewVersionInfoKnown = isKnown;
  }

  /// Checks whether the package of this build, for the release [tagName] of
  /// version [version], can already be downloaded. Replaced in tests.
  @visibleForTesting
  static Future<bool> Function({
    required String tagName,
    required String version,
  })
  isPackageReleaseAvailableCheck = _isPackageReleaseAvailable;

  /// Finds out the newer version available in [tags], the releases summary,
  /// and keeps it for [getNewVersionInfo] and the About dialog. Returns null
  /// when there is none. Any check that gets an answer replaces what an
  /// earlier one found, so the information about a newer version is cleared
  /// when there is no newer version anymore, or when the summary has no stable
  /// version to compare with. A failed check keeps it.
  ///
  /// A newer version whose release doesn't have the package of this build yet,
  /// as its release workflow hasn't finished, is not reported: it is left
  /// unknown, so that a later check finds it again.
  @visibleForTesting
  static Future<MPNewVersionInfo?> updateNewVersionInfoFromSummary(
    List<dynamic> tags,
  ) async {
    final bool isDebugVersionOverrideActive =
        mpDebugNewVersionInterfaceCurrentVersion.isNotEmpty;
    final PackageInfo info = await PackageInfo.fromPlatform();
    final String currentVersion = isDebugVersionOverrideActive
        ? mpDebugNewVersionInterfaceCurrentVersion
        : info.version;
    final MPVersionCheckResult? versionCheckResult = summarizeNewerVersions(
      tags: tags,
      currentVersion: currentVersion,
    );

    _newVersionInfo = null;
    _isNewVersionInfoKnown = true;

    if ((versionCheckResult == null) ||
        !versionCheckResult.hasStableVersion ||
        (!mpDebugAlwaysShowVersions && !versionCheckResult.hasNewerVersion)) {
      return null;
    }

    final String tagName = versionCheckResult.latestStableTagName!;
    final String latestVersion = versionCheckResult.latestStableVersion!;

    // Only checked once the summary found a newer version.
    if (!await isPackageReleaseAvailableCheck(
      tagName: tagName,
      version: latestVersion,
    )) {
      _isNewVersionInfoKnown = false;
      mpLocator.mpLog.i(
        'Mapiah $tagName is out, but its package for this build is not '
        'available yet',
      );

      return null;
    }

    final MPInstalledVersionAgeInfo? installedVersionAgeInfo =
        await _getInstalledVersionAgeInfoFromSummary(
          summary: tags,
          currentVersion: currentVersion,
          latestStableTagName: tagName,
        );

    _newVersionInfo = MPNewVersionInfo(
      currentVersion: currentVersion,
      latestVersion: latestVersion,
      tagName: tagName,
      releaseUrl: newVersionPageURL(
        package: MPBuildDescription.currentPackage,
        tagName: tagName,
        isMultiWindow: mpMultiWindowBuild,
      ),
      newerVersionCount: versionCheckResult.newerVersionCount,
      commitsBehind: installedVersionAgeInfo?.commitsBehind,
      daysOld: installedVersionAgeInfo?.daysOld,
    );

    return _newVersionInfo;
  }

  static Future<void> checkForUpdates() async {
    if (_isUpdateCheckRunning) {
      return;
    }

    _isUpdateCheckRunning = true;

    try {
      final SharedPreferencesWithCache prefs =
          mpLocator.mpSettingsController.prefs;
      final bool isDebugVersionOverrideActive =
          mpDebugNewVersionInterfaceCurrentVersion.isNotEmpty;
      // Checked, successfully or not, at most once every
      // mpSecondsPauseBetweenUpdateChecks. The reports to the user are limited
      // further, by claimNewVersionReport() and
      // claimUpdateCheckFailureReport().
      if (!await claimUpdateCheck(
        prefs: prefs,
        now: DateTime.now().toUtc(),
        ignorePause: isDebugVersionOverrideActive || mpDebugAlwaysShowVersions,
      )) {
        return;
      }

      final List<dynamic>? tags = await _fetchReleasesSummaryFromWeb(
        reportFailures: true,
      );

      if (tags == null) {
        _showUpdateCheckFailedDialog(type: MPUpdateCheckFailureType.noAnswer);
        return;
      }

      if (tags.isEmpty) {
        _showUpdateCheckFailedDialog(type: MPUpdateCheckFailureType.parsing);
        return;
      }

      final MPNewVersionInfo? newVersionInfo =
          await updateNewVersionInfoFromSummary(tags);

      if (newVersionInfo == null) {
        return;
      }

      if (_isUpdateDialogOpen ||
          (mpLocator
                  .mpGeneralController
                  .activeWindow
                  .navigatorKey
                  .currentContext ==
              null) ||
          !await claimNewVersionReport(
            prefs: prefs,
            now: DateTime.now().toUtc(),
            newerVersionCount: newVersionInfo.newerVersionCount,
            ignorePause:
                isDebugVersionOverrideActive || mpDebugAlwaysShowVersions,
          )) {
        return;
      }

      _showUpdateDialog(newVersionInfo);
    } catch (e, st) {
      mpLocator.mpLog.e('Update check failed', error: e, stackTrace: st);
      _showUpdateCheckFailedDialog(type: MPUpdateCheckFailureType.noAnswer);
    } finally {
      _isUpdateCheckRunning = false;
    }
  }

  /// The title of the new version available dialog, also the heading of the
  /// new version information in the About dialog.
  static String newVersionTitle(MPNewVersionInfo newVersionInfo) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;

    return (newVersionInfo.newerVersionCount > 0)
        ? appLocalizations.updateAvailableTitleWithCount(
            newVersionInfo.newerVersionCount,
          )
        : appLocalizations.updateAvailableTitle;
  }

  /// The body of the new version available dialog, also shown in the About
  /// dialog: the current and latest versions, the release page link and,
  /// when known, how old the installed version is.
  static Widget newVersionContent(
    BuildContext context,
    MPNewVersionInfo newVersionInfo,
  ) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String updateBody = appLocalizations.updateAvailableBody(
      newVersionInfo.currentVersion,
      newVersionInfo.latestVersion,
      newVersionInfo.tagName,
      newVersionInfo.releaseUrl,
    );
    final int? commitsBehind = newVersionInfo.commitsBehind;
    final int? daysOld = newVersionInfo.daysOld;
    final String versionAgeText = ((commitsBehind != null) && (daysOld != null))
        ? appLocalizations.updateAvailableInstalledVersionAge(
            commitsBehind,
            daysOld,
          )
        : mpEmptyString;
    final String updateBodyWithVersionAge = versionAgeText.isEmpty
        ? updateBody
        : '$updateBody\n\n$versionAgeText';

    return _commonUpdateContent(
      context,
      updateBodyWithVersionAge,
      newVersionInfo.releaseUrl,
    );
  }

  static void _showUpdateDialog(MPNewVersionInfo newVersionInfo) {
    if (_isUpdateDialogOpen) {
      return;
    }

    _isUpdateDialogOpen = true;

    final BuildContext? ctx =
        mpLocator.mpGeneralController.activeWindow.navigatorKey.currentContext;

    if (ctx == null) {
      _isUpdateDialogOpen = false;

      return;
    }

    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String dialogTitle = newVersionTitle(newVersionInfo);

    showDialog<void>(
      context: ctx,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (ctx2) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(dialogTitle),
          content: SingleChildScrollView(
            child: newVersionContent(ctx2, newVersionInfo),
          ),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  label: appLocalizations.buttonClose,
                  onPressed: () =>
                      Navigator.of(ctx2, rootNavigator: true).pop(),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      _isUpdateDialogOpen = false;
    });
  }

  static Widget _commonUpdateContent(
    BuildContext ctx2,
    String updateBodyWithVersionAge,
    String releaseUrl,
  ) {
    final int urlIndex = updateBodyWithVersionAge.indexOf(releaseUrl);
    final String beforeUrl = urlIndex >= 0
        ? updateBodyWithVersionAge.substring(0, urlIndex)
        : updateBodyWithVersionAge;
    final String afterUrl = urlIndex >= 0
        ? updateBodyWithVersionAge.substring(urlIndex + releaseUrl.length)
        : '';

    return SelectableText.rich(
      TextSpan(
        style: Theme.of(ctx2).textTheme.bodyLarge,
        children: <TextSpan>[
          TextSpan(text: beforeUrl),
          if (urlIndex >= 0)
            TextSpan(
              text: releaseUrl,
              style: TextStyle(
                color: Theme.of(ctx2).colorScheme.primary,
                decoration: TextDecoration.underline,
              ),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  MPUrlLauncher.openUrl(Uri.parse(releaseUrl));
                },
            ),
          TextSpan(text: afterUrl),
        ],
      ),
    );
  }

  static Future<List<dynamic>?> _fetchReleasesSummaryFromWeb({
    required bool reportFailures,
  }) async {
    final Uri rawUrl = Uri.parse(mpMapiahReleasesSummaryRawURL);
    final Map<String, String> headers = <String, String>{
      mpHttpHeaderAcceptEncoding: mpHttpHeaderAcceptEncodingGzip,
    };

    try {
      final http.Response response = await http
          .get(rawUrl, headers: headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != mpHttpStatusOk) {
        if (!reportFailures) {
          return null;
        }

        _showUpdateCheckFailedDialog(
          type: MPUpdateCheckFailureType.httpStatus,
          httpStatusCode: response.statusCode,
        );

        return null;
      }

      final dynamic responseBody = jsonDecode(response.body);

      if (responseBody is! List<dynamic>) {
        return null;
      }

      return responseBody;
    } catch (_) {
      return null;
    }
  }

  /// Whether the package of this build, for the release [tagName] of version
  /// [version], can already be downloaded:
  /// * the AppImage, the deb, the rpm, the tar.xz, the DMG and the Windows
  ///   installer, of Mapiah or of the Multiwindow build, when their file is on
  ///   the GitHub release page;
  /// * the Flatpak, when its repository's version marker
  ///   ([flatpakVersionMarkerURL]) names [version] or a later one;
  /// * the AUR package, when the AUR has it with [version] or a later one;
  /// * the web version, without a file there, when the release was published
  ///   at least [mpSecondsMinimumReleaseAgeForWeb] ago.
  ///
  /// A build of no package, as one from a checkout, has nothing to wait for. A
  /// failure of the check itself counts as not available: the new version is
  /// reported only once a check confirms its package.
  static Future<bool> _isPackageReleaseAvailable({
    required String tagName,
    required String version,
  }) async {
    final MPBuildPackage? package = MPBuildDescription.currentPackage;

    try {
      if (package == MPBuildPackage.flatpak) {
        final http.Response response = await _getForReleaseCheck(
          Uri.parse(
            flatpakVersionMarkerURL(
              isMultiWindow: mpMultiWindowBuild,
              isArm64: MPPlatform.isArm64,
            ),
          ),
        );

        return isFlatpakRepositoryUpToDate(
          statusCode: response.statusCode,
          body: response.body,
          version: version,
        );
      }

      if (package == MPBuildPackage.aur) {
        final String packageName = aurPackageName(
          isMultiWindow: mpMultiWindowBuild,
        );
        final http.Response response = await _getForReleaseCheck(
          Uri.parse('$mpAurPackageInfoURLPrefix$packageName'),
        );

        return isAurPackageUpToDate(
          packageName: packageName,
          statusCode: response.statusCode,
          body: response.body,
          version: version,
        );
      }

      final String? assetName = (package == null)
          ? null
          : releaseAssetNameForPackage(
              package: package,
              tagName: tagName,
              version: version,
              isMultiWindow: mpMultiWindowBuild,
              isArm64: MPPlatform.isArm64,
            );

      if (!kIsWeb && (assetName == null)) {
        return true;
      }

      final http.Response response = await _getForReleaseCheck(
        Uri.parse('$mpMapiahReleaseByTagAPIURL$tagName'),
      );

      if (kIsWeb) {
        return isReleaseAvailableForWeb(
          statusCode: response.statusCode,
          body: response.body,
          now: DateTime.now().toUtc(),
        );
      }

      return isReleaseAssetAvailable(
        statusCode: response.statusCode,
        body: response.body,
        assetName: assetName!,
      );
    } catch (e, st) {
      mpLocator.mpLog.e(
        'Check of the release package availability failed',
        error: e,
        stackTrace: st,
      );

      return false;
    }
  }

  static Future<http.Response> _getForReleaseCheck(Uri url) {
    return http
        .get(
          url,
          headers: <String, String>{
            mpHttpHeaderAccept: mpMapiahReleasesAPIHeaderAccept,
            mpHttpHeaderUserAgent: mpHttpUserAgent,
          },
        )
        .timeout(const Duration(seconds: 10));
  }

  static Future<MPInstalledVersionAgeInfo?>
  _getInstalledVersionAgeInfoFromSummary({
    required List<dynamic> summary,
    required String currentVersion,
    required String latestStableTagName,
  }) async {
    // The summary is expected to be an ordered list (newest first) of
    // objects with fields: `name` (tag), `datetime` (ISO8601) and `commits`
    // (number of commits since previous release). Compute commits behind
    // by summing `commits` for releases newer than the installed one,
    // and compute days old by subtracting datetimes.

    int? installedIndex;
    int? latestIndex;

    for (int i = 0; i < summary.length; i += 1) {
      final dynamic item = summary[i];
      if (item is! Map<Object?, Object?>) {
        continue;
      }

      final Object? rawName = item['name'];
      final String name = rawName?.toString().trim() ?? '';

      if (name.isEmpty) {
        continue;
      }

      if (name == latestStableTagName) {
        latestIndex = i;
      }

      if (name == currentVersion || ('v$currentVersion' == name)) {
        installedIndex = i;
      }

      if ((installedIndex != null) && (latestIndex != null)) {
        break;
      }
    }

    if ((installedIndex == null) || (latestIndex == null)) {
      return null;
    }

    // If installed is newer or equal to latest, no behind commits.
    if (installedIndex <= latestIndex) {
      return MPInstalledVersionAgeInfo(commitsBehind: 0, daysOld: 0);
    }

    int commitsBehind = 0;
    DateTime? installedDate;
    DateTime? latestDate;

    for (int i = 0; i < summary.length; i += 1) {
      final dynamic item = summary[i];
      if (item is! Map<Object?, Object?>) {
        continue;
      }

      final Object? rawName = item['name'];
      final String name = rawName?.toString().trim() ?? '';

      final Object? rawDatetime = item['datetime'];
      final String datetimeStr = rawDatetime?.toString().trim() ?? '';

      final DateTime? parsedDate = DateTime.tryParse(datetimeStr)?.toUtc();

      if (name == latestStableTagName) {
        latestDate = parsedDate;
      }

      if (name == currentVersion || ('v$currentVersion' == name)) {
        installedDate = parsedDate;
      }

      // Entries with index < installedIndex are newer than installed.
      if (i < installedIndex) {
        final Object? rawCommits = item['commits'];
        final int parsedCommits =
            int.tryParse(rawCommits?.toString() ?? '') ?? 0;
        commitsBehind += parsedCommits;
      }
    }

    if ((installedDate == null) || (latestDate == null)) {
      return null;
    }

    final int daysOld = latestDate.difference(installedDate).inDays;

    return MPInstalledVersionAgeInfo(
      commitsBehind: commitsBehind < 0 ? 0 : commitsBehind,
      daysOld: daysOld < 0 ? 0 : daysOld,
    );
  }

  /// Shows that a check for new versions failed, at most once every
  /// [mpSecondsPauseBetweenUpdateCheckFailureReports], so that starting
  /// Mapiah without internet doesn't show it every time.
  static Future<void> _showUpdateCheckFailedDialog({
    required MPUpdateCheckFailureType type,
    String? tagName,
    int? httpStatusCode,
  }) async {
    if (_isUpdateDialogOpen ||
        (mpLocator
                .mpGeneralController
                .activeWindow
                .navigatorKey
                .currentContext ==
            null)) {
      return;
    }

    _isUpdateDialogOpen = true;

    final bool mayReport = await claimUpdateCheckFailureReport(
      prefs: mpLocator.mpSettingsController.prefs,
      now: DateTime.now().toUtc(),
      ignorePause: mpDebugNewVersionInterfaceCurrentVersion.isNotEmpty,
    );
    final BuildContext? ctx =
        mpLocator.mpGeneralController.activeWindow.navigatorKey.currentContext;

    if (!mayReport || (ctx == null)) {
      _isUpdateDialogOpen = false;
      return;
    }

    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String body = switch (type) {
      MPUpdateCheckFailureType.noAnswer =>
        appLocalizations.updateCheckFailedNoAnswerBody,
      MPUpdateCheckFailureType.httpStatus =>
        appLocalizations.updateCheckFailedHttpStatusBody(httpStatusCode ?? 0),
      MPUpdateCheckFailureType.parsing =>
        (tagName == null)
            ? appLocalizations.updateCheckFailedParsingBody
            : appLocalizations.updateCheckFailedParsingWithTagBody(tagName),
    };

    showDialog<void>(
      context: ctx,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (ctx2) => MPErrorDialog(
        title: appLocalizations.updateCheckFailedTitle,
        errorMessages: <String>[body],
      ),
    ).whenComplete(() {
      _isUpdateDialogOpen = false;
    });
  }

  static Future<void> showXVIParsingErrorsDialog(
    BuildContext context,
    List<String> errors,
  ) async {
    if (errors.isEmpty) {
      return;
    }
    // If one is already open, don’t open another (avoids double-tap to dismiss)
    if (_isXVIErrorDialogOpen) {
      return;
    }
    _isXVIErrorDialogOpen = true;

    final Completer<void> completer = Completer<void>();

    void showNow() {
      final BuildContext ctx = _windowNavigatorContext(context) ?? context;

      showDialog<void>(
        context: ctx,
        useRootNavigator: true, // ensure a single, top-level dialog
        barrierDismissible: true, // allow outside tap to dismiss if desired
        builder: (ctx2) => MPDialogKeysWidget(
          child: AlertDialog(
            title: Text(mpLocator.appLocalizations.mpErrorReadingXVIFile),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: errors
                      .map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '• $e',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
            actions: <Widget>[
              MPDialogButtonsWidget(
                buttons: <MPDialogButton>[
                  MPDialogButton(
                    label: mpLocator.appLocalizations.mpButtonOK,
                    onPressed: () =>
                        Navigator.of(ctx2, rootNavigator: true).pop(),
                    role: MPDialogButtonRole.main,
                  ),
                ],
              ),
            ],
          ),
        ),
      ).whenComplete(() {
        _isXVIErrorDialogOpen = false; // clear guard
        if (!completer.isCompleted) completer.complete();
      });
    }

    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;
    if (phase == SchedulerPhase.idle) {
      showNow();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => showNow());
    }

    return completer.future;
  }

  static Future<void> showSVGImportErrorsDialog(
    BuildContext context,
    List<String> errors,
  ) async {
    if (errors.isEmpty) {
      return;
    }

    if (_isSVGErrorDialogOpen) {
      return;
    }

    _isSVGErrorDialogOpen = true;

    final Completer<void> completer = Completer<void>();

    void showNow() {
      final BuildContext ctx = _windowNavigatorContext(context) ?? context;

      showDialog<void>(
        context: ctx,
        useRootNavigator: true,
        barrierDismissible: true,
        builder: (ctx2) => MPErrorDialog(
          title: mpLocator.appLocalizations.th2FilePickSVGImportErrorTitle,
          errorMessages: errors,
        ),
      ).whenComplete(() {
        _isSVGErrorDialogOpen = false;
        if (!completer.isCompleted) {
          completer.complete();
        }
      });
    }

    final SchedulerPhase phase = SchedulerBinding.instance.schedulerPhase;

    if (phase == SchedulerPhase.idle) {
      showNow();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => showNow());
    }

    return completer.future;
  }

  static Future<MPSVGIntrinsicSizeInfo?> promptSVGImportSize({
    required BuildContext context,
    required MPSVGMetadataInfo metadataInfo,
  }) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final TextEditingController widthController = TextEditingController(
      text: metadataInfo.width?.toString() ?? '',
    );
    final FocusNode widthFocusNode = FocusNode();
    final TextEditingController heightController = TextEditingController(
      text: metadataInfo.height?.toString() ?? '',
    );
    final String missingInfo = _describeMissingSVGMetadata(
      metadataInfo: metadataInfo,
      appLocalizations: appLocalizations,
    );

    MPSVGIntrinsicSizeInfo? result;
    String? widthError;
    String? heightError;

    await showDialog<void>(
      context: _windowNavigatorContext(context) ?? context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (widthFocusNode.canRequestFocus) {
            widthFocusNode.requestFocus();
          }
        });

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return MPDialogKeysWidget(
              child: AlertDialog(
                title: Text(appLocalizations.th2FilePickSVGImportErrorTitle),
                content: SizedBox(
                  width: 420.0,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          appLocalizations.th2FilePickSVGMissingMetadataBody,
                        ),
                        const SizedBox(height: 8.0),
                        Text(
                          '${appLocalizations.th2FilePickSVGMissingMetadataLabel}: $missingInfo',
                        ),
                        const SizedBox(height: 16.0),
                        TextField(
                          controller: widthController,
                          inputFormatters: const <TextInputFormatter>[
                            MPDecimalSeparatorFormatter(),
                          ],
                          focusNode: widthFocusNode,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                appLocalizations.th2FilePickSVGWidthLabel,
                            errorText: widthError,
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        TextField(
                          controller: heightController,
                          inputFormatters: const <TextInputFormatter>[
                            MPDecimalSeparatorFormatter(),
                          ],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: false,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                appLocalizations.th2FilePickSVGHeightLabel,
                            errorText: heightError,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: <Widget>[
                  MPDialogButtonsWidget(
                    buttons: <MPDialogButton>[
                      MPDialogButton(
                        label: appLocalizations.mpButtonCancel,
                        onPressed: () {
                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop();
                        },
                        role: MPDialogButtonRole.cancel,
                      ),
                      MPDialogButton(
                        label: appLocalizations.mpButtonOK,
                        onPressed: () {
                          final double? parsedWidth = double.tryParse(
                            widthController.text.trim(),
                          );
                          final double? parsedHeight = double.tryParse(
                            heightController.text.trim(),
                          );
                          final bool isWidthValid =
                              (parsedWidth != null) && (parsedWidth > 0.0);
                          final bool isHeightValid =
                              (parsedHeight != null) && (parsedHeight > 0.0);

                          if (!isWidthValid || !isHeightValid) {
                            setState(() {
                              widthError = isWidthValid
                                  ? null
                                  : appLocalizations
                                        .th2FilePickSVGInvalidDimensionError;
                              heightError = isHeightValid
                                  ? null
                                  : appLocalizations
                                        .th2FilePickSVGInvalidDimensionError;
                            });

                            return;
                          }

                          result = metadataInfo.resolveIntrinsicSizeInfo(
                            fallbackWidth: parsedWidth,
                            fallbackHeight: parsedHeight,
                          );

                          Navigator.of(
                            dialogContext,
                            rootNavigator: true,
                          ).pop();
                        },
                        role: MPDialogButtonRole.main,
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    widthController.dispose();
    widthFocusNode.dispose();
    heightController.dispose();

    return result;
  }

  static String _describeMissingSVGMetadata({
    required MPSVGMetadataInfo metadataInfo,
    required AppLocalizations appLocalizations,
  }) {
    final List<String> missingItems = <String>[];

    if (!metadataInfo.hasViewBox) {
      missingItems.add(appLocalizations.th2FilePickSVGViewBoxLabel);
    }

    if (!metadataInfo.hasWidthAndHeight) {
      missingItems.add(appLocalizations.th2FilePickSVGWidthHeightLabel);
    }

    return missingItems.join(', ');
  }

  /// _Open project/file_: picks a file and opens it by its kind (see
  /// [openPickedFile]). TH2FileTabsPage (which hosts the project tree) is
  /// always the app's root route, so no navigation is needed afterwards.
  ///
  /// The open project's unsaved files are asked about after the pick, and
  /// only when the picked file opens as a project: a `.th2` leaves the open
  /// project alone. See `docs/plans/2026-12-09-open-loose-th-th2-files.md`.
  static Future<void> pickProjectFile(
    BuildContext context, {
    MPProjectFilePicker? pickFile,
  }) async {
    final PlatformFile? picked = await (pickFile ?? _pickProjectFilePath)();

    if (picked == null) {
      return;
    }

    final String? pickedFilePath = picked.path;

    if (pickedFilePath == null) {
      return;
    }

    await openPickedFile(pickedFilePath);
  }

  /// Opens [path], an entry of the recent projects/files list, by its kind
  /// (see [openPickedFile]).
  static Future<void> openRecentProject(
    BuildContext context,
    String path,
  ) async {
    await openPickedFile(path);
  }

  /// Opens [path] by its kind (`MPOpenFileAux.kindOf`):
  /// * a `.th2` opens in a canvas tab outside the project, leaving the open
  ///   project alone;
  /// * a `.th` opens as a project without a configuration file, and any
  ///   other file as a project whose root is a `thconfig`, both after asking
  ///   about the open project's unsaved files.
  ///
  /// The file pickers then start in [path]'s folder. Returns whether [path]
  /// was opened: `false` when the unsaved-changes question was cancelled.
  static Future<bool> openPickedFile(String path) async {
    final MPOpenFileKind kind = MPOpenFileAux.kindOf(path);

    if (kind == MPOpenFileKind.th2) {
      mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(path);
      mpLocator.mpGeneralController.openStandaloneTH2File(path);

      return true;
    }

    if (!await mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()) {
      return false;
    }

    mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(path);

    await mpLocator.thProjectController.openProject(
      path,
      rootShape: MPOpenFileAux.shapeFor(kind),
    );

    return true;
  }

  /// Opens [paths], files the operating system asks Mapiah to open while it
  /// runs (on macOS, a double-click in Finder), by the rules of
  /// `docs/plans/2026-12-13-file-associations.md`, section 6.2: a `.th2` in
  /// a tab; a file of the open project in place; another project after the
  /// question of decision 15; without running Therion (decision 11).
  static Future<void> openSystemFiles(List<String> paths) =>
      _openReceived(paths);

  /// Opens a command line another launch of Mapiah sent to this one, read
  /// as at startup, with relative paths taken from the sender's working
  /// directory (decision 14). Its `--thconfig` file goes first and runs
  /// Therion; the other files follow [openSystemFiles]'s rules.
  static Future<void> openReceivedCommandLine(
    MPReceivedCommandLine received,
  ) async {
    final MPCommandLine commandLine;

    try {
      commandLine = MPCommandLineAux.parse(
        received.arguments,
        cwd: received.cwd,
      );
    } on MPCommandLineException catch (e) {
      mpLocator.mpLog.w('Ignoring a received command line: ${e.message}');

      return;
    }

    if (commandLine.unknownOptions.isNotEmpty) {
      mpLocator.mpLog.w(
        'Ignoring unknown options of a received command line: '
        '${commandLine.unknownOptions.join(' ')}',
      );
    }

    final String? therionRunParameters = commandLine.therionRunParameters;

    if (therionRunParameters != null) {
      mpLocator.mpSettingsController.setString(
        MPSettingID.Therion_RunParameters,
        therionRunParameters,
      );
    }

    await _openReceived(<String>[
      ...commandLine.positionalFiles,
      ...commandLine.th2Files,
    ], thConfigToRun: commandLine.thConfigFile);
  }

  /// Asks what to do with another project's file (decision 15). Tests
  /// replace it.
  @visibleForTesting
  static Future<MPOpenAnotherProjectDecision> Function(
    BuildContext context, {
    required String openProjectName,
    required String newProjectName,
    required bool offerNewWindow,
  })
  askOpenAnotherProject = MPOpenAnotherProjectDialog.show;

  static Future<void> _openReceived(
    List<String> paths, {
    String? thConfigToRun,
  }) async {
    final THProjectController projectController = mpLocator.thProjectController;
    final List<String> missingPaths = <String>[];
    final List<String> allPaths = <String>[?thConfigToRun, ...paths];
    String? projectPath;
    bool runTherion = false;

    for (int i = 0; i < allPaths.length; i++) {
      final String canonicalPath = THProjectPathResolver.canonicalize(
        p.absolute(allPaths[i]),
      );

      /// Decision 23: a file that doesn't exist isn't opened.
      if (!File(canonicalPath).existsSync()) {
        missingPaths.add(canonicalPath);

        continue;
      }

      switch (MPOpenFileAux.actionFor(
        canonicalPath,
        rootConfigPath: projectController.rootConfigPath,
        isProjectFile: projectController.isProjectFile,
      )) {
        case MPOpenFileAction.th2Tab:
          await openPickedFile(canonicalPath);
        case MPOpenFileAction.projectFileTab:
          mpLocator.mpGeneralController.getTextEditorController(canonicalPath);
          mpLocator.mpGeneralController.addFileTab(canonicalPath);
        case MPOpenFileAction.projectRoot:
          break;
        case MPOpenFileAction.openProject:
        case MPOpenFileAction.askOtherProject:
          if (projectPath == null) {
            projectPath = canonicalPath;
            runTherion = (thConfigToRun != null) && (i == 0);
          } else {
            mpLocator.mpLog.i(
              'Not opening $canonicalPath, $projectPath is the project.',
            );
          }
      }
    }

    if (missingPaths.isNotEmpty) {
      mpLocator.mpLog.w('Files to open not found: ${missingPaths.join(', ')}');
      showMessage(
        mpLocator.appLocalizations.openFilesNotFound(missingPaths.join(', ')),
      );
    }

    if (projectPath != null) {
      await _openReceivedProject(projectPath, runTherion: runTherion);
    }
  }

  /// Opens [path] as the project: at once when no project is open, after
  /// the question of decision 15 otherwise.
  static Future<void> _openReceivedProject(
    String path, {
    required bool runTherion,
  }) async {
    final String openRootPath = mpLocator.thProjectController.rootConfigPath;

    if (openRootPath.isNotEmpty) {
      final BuildContext? context =
          mpLocator.mpGeneralController.mainWindow.navigatorKey.currentContext;

      if ((context == null) || !context.mounted) {
        mpLocator.mpLog.w('No window to ask about opening $path');

        return;
      }

      final MPOpenAnotherProjectDecision decision = await askOpenAnotherProject(
        context,
        openProjectName: p.basename(openRootPath),
        newProjectName: p.basename(path),
        offerNewWindow: MPNewInstanceAux.isSupported,
      );

      switch (decision) {
        case MPOpenAnotherProjectDecision.cancel:
          return;
        case MPOpenAnotherProjectDecision.newWindow:
          final bool started = await MPNewInstanceAux.start(<String>[
            if (runTherion) MPCommandLineAux.thConfigFlag,
            path,
          ]);

          if (!started) {
            showMessage(
              mpLocator.appLocalizations.openNewMapiahWindowFailed(
                p.basename(path),
              ),
            );
          }

          return;
        case MPOpenAnotherProjectDecision.replace:
          break;
      }
    }

    if (!await mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()) {
      return;
    }

    mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(path);

    if (runTherion) {
      final BuildContext? context =
          mpLocator.mpGeneralController.mainWindow.navigatorKey.currentContext;

      if ((context != null) && context.mounted) {
        await runTherionAndOpenProjectInBackground(context, path);

        return;
      }
    }

    await mpLocator.thProjectController.openProject(
      path,
      rootShape: MPOpenFileAux.shapeForPath(path),
    );
  }

  /// Shows [message] in a snack bar of the app's root page. Tests replace
  /// it to read the message.
  @visibleForTesting
  static void Function(String message) showMessage = showSnackBar;

  /// Shows the file [path] in the system's file manager, or says that its
  /// folder couldn't be opened. See
  /// `docs/plans/2027-01-01-project-file-locations.md`, decision 4.
  static Future<void> openContainingFolder(String path) async {
    if (!await MPFileManagerAux.instance.openContainingFolder(path)) {
      _showFolderNotOpened(p.dirname(path));
    }
  }

  /// Opens [folder] in the system's file manager, or says that it couldn't
  /// be opened.
  static Future<void> openFolder(String folder) async {
    if (!await MPFileManagerAux.instance.openFolder(folder)) {
      _showFolderNotOpened(folder);
    }
  }

  static void _showFolderNotOpened(String folder) => showMessage(
    mpLocator.appLocalizations.projectTreeOpenContainingFolderFailed(folder),
  );

  static void showSnackBar(String message) {
    final BuildContext? context =
        mpLocator.mpGeneralController.activeWindow.navigatorKey.currentContext;

    if (context == null) {
      return;
    }

    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Says that the Multiwindow build runs as a single window here: in a
  /// dialog the user has to close, at most once every
  /// [mpSecondsPauseBetweenSingleWindowDialogs], and otherwise in a notice at
  /// the bottom. Ends when the dialog is closed.
  static Future<void> showSingleWindowNotice(BuildContext context) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final bool isDialog = await claimSingleWindowDialog(
      prefs: mpLocator.mpSettingsController.prefs,
      now: DateTime.now().toUtc(),
    );

    if (!isDialog || !context.mounted) {
      showSnackBar(appLocalizations.multiWindowSingleWindowNotice);

      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(appLocalizations.multiWindowSingleWindowDialogTitle),
          content: Text(appLocalizations.multiWindowSingleWindowNotice),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  label: appLocalizations.mpButtonOK,
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Future<PlatformFile?> _pickProjectFilePath() async {
    if (_isFilePickerOpen[MPFilePickerType.project] == true) {
      return null;
    }

    _isFilePickerOpen[MPFilePickerType.project] = true;

    try {
      final PlatformFile? picked = await FilePicker.pickFile(
        dialogTitle:
            mpLocator.appLocalizations.projectTreeSelectProjectDialogTitle,
        type: FileType.any,
        linuxOptions: const LinuxOptions(lockParentWindow: true),
        windowsOptions: const WindowsOptions(lockParentWindow: true),
        initialDirectory: await pickerInitialDirectory(),
      );

      if (picked == null) {
        mpLocator.mpLog.i('No project file selected.');

        return null;
      }

      final String? pickedFilePath = picked.path;

      if (pickedFilePath == null) {
        return null;
      }

      mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(
        pickedFilePath,
      );

      return picked;
    } catch (e, st) {
      unawaited(showFilePickerErrorDialog('Error picking project file', e, st));

      return null;
    } finally {
      _isFilePickerOpen[MPFilePickerType.project] = false;
    }
  }

  /// The project tree's _New project_: asks the unsaved-changes guard, then
  /// the New project dialog, and opens the project it creates. See
  /// `docs/plans/2026-12-07-new-project.md`, §4.3.
  static Future<void> newProject(
    BuildContext context, {
    MPNewProjectDialogOpener? openDialog,
  }) async {
    if (_isFilePickerOpen[MPFilePickerType.newProject] == true) {
      return;
    }

    _isFilePickerOpen[MPFilePickerType.newProject] = true;

    try {
      if (!await mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()) {
        return;
      }

      final String initialLocation =
          await pickerInitialDirectory() ?? _homeDirectory();

      if (!context.mounted) {
        return;
      }

      final String? configPath = await (openDialog ?? _openNewProjectDialog)(
        context,
        initialLocation,
      );

      if (configPath == null) {
        return;
      }

      mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(
        p.dirname(configPath),
      );

      await mpLocator.thProjectController.openProject(
        configPath,
        rootShape: THProjectShape.config,
      );
    } finally {
      _isFilePickerOpen[MPFilePickerType.newProject] = false;
    }
  }

  static Future<String?> _openNewProjectDialog(
    BuildContext context,
    String initialLocation,
  ) {
    return MPNewProjectDialogWidget.show(
      context,
      initialLocation: initialLocation,
      pickDirectory: _pickNewProjectLocation,
    );
  }

  static Future<String?> _pickNewProjectLocation(
    String initialDirectory,
  ) async {
    try {
      final Uri? picked = await FilePicker.pickDirectory(
        dialogTitle: mpLocator
            .appLocalizations
            .projectTreeNewProjectChooseLocationDialogTitle,
        initialDirectory: initialDirectory,
        linuxOptions: const LinuxOptions(lockParentWindow: true),
        windowsOptions: const WindowsOptions(lockParentWindow: true),
      );

      return picked?.toFilePath();
    } catch (e, st) {
      unawaited(
        showFilePickerErrorDialog('Error picking new project location', e, st),
      );

      return null;
    }
  }

  /// A project tree row's _Include new file before/inside/after_: the New
  /// file dialog, then the new file and its include line, and the new file
  /// is selected and opened. See
  /// `docs/plans/2026-12-11-new-files-in-project.md`, decisions 1, 2 and 8.
  static Future<void> newProjectFile(
    BuildContext context, {
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required MPNewProjectFileType type,
  }) async {
    if (_isFilePickerOpen[MPFilePickerType.newProjectFile] == true) {
      return;
    }

    _isFilePickerOpen[MPFilePickerType.newProjectFile] = true;

    /// The new file opens in the window of the row's menu.
    final MPWorkspaceWindowController window = MPWorkspaceWindowScope.of(
      context,
      listen: false,
    );

    try {
      final THProjectController controller = mpLocator.thProjectController;
      final String? newFilePath = await MPNewProjectFileDialogWidget.show(
        context,
        type: type,
        initialFolder: THProjectNewFileAux.startFolder(
          controller,
          node,
          anchor,
        ),
        pickDirectory: _pickNewProjectFileFolder,
        planFor: (String path) => THProjectNewFileAux.plan(
          controller: controller,
          node: node,
          anchor: anchor,
          newFilePath: path,
        ),
        createFile: (String path, String content) =>
            controller.addFileToProject(
              node: node,
              anchor: anchor,
              newFilePath: path,
              newFileContent: content,
            ),
      );

      if (newFilePath != null) {
        _openNewProjectFile(newFilePath, window);
      }
    } finally {
      _isFilePickerOpen[MPFilePickerType.newProjectFile] = false;
    }
  }

  /// _Equate stations…_ on a project tree row: the dialog that writes an
  /// `equate` line, suggesting the stations of [node]'s survey first when it
  /// is a survey or a centreline. See
  /// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 3.
  static Future<void> equateStations(
    BuildContext context, {
    required THProjectNode node,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final THSurveyNode? preferredSurvey = _preferredSurveyOf(node);

    await MPEquateStationsDialogWidget.show(
      context,
      index: controller.stationIndex,
      preferredSurvey: preferredSurvey,
      placesFor:
          (
            List<THStationIndexEntry> stations, {
            required bool hasTypedStations,
          }) => THEquateAux.candidatePlaces(
            stations: stations,
            root: controller.projectRootNode,
            hasTypedStations: hasTypedStations,
          ),
      planFor: (List<THEquateStation> stations, THProjectCommandPlace place) =>
          controller.planEquate(stations: stations, place: place),
      apply: (List<THEquateStation> stations, THProjectCommandPlace place) =>
          controller.addEquate(stations: stations, place: place),
    );
  }

  /// _Join…_ on a project tree row: the dialog that writes a `join` line,
  /// suggesting the objects of [node]'s survey first. It starts with
  /// [node]'s scrap, when it is one written in a `.th` file, or with the
  /// elements [mpIDs] of its `.th2` file, those without an id getting one
  /// when the line is written. See `docs/plans/2026-12-22-join-command.md`,
  /// phases 3 and 4.
  static Future<void> join(
    BuildContext context, {
    required THProjectNode node,
    Iterable<int> mpIDs = const <int>[],
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final Set<int> initialMPIDs = mpIDs.toSet();

    await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPJoinDialogWidget(
        loadIndex: () => controller.joinIndex(
          newIDNode: (node is TH2FileNode) ? node : null,
          newIDMPIDs: initialMPIDs,
        ),
        isInitial: (THJoinObject object) =>
            identical(object.node, node) &&
            ((node is THScrapNode) || initialMPIDs.contains(object.mpID)),
        preferredSurvey: _preferredSurveyOf(node),
        placesFor: (List<THJoinEntry> entries) => THJoinAux.candidatePlaces(
          entries: entries,
          root: controller.projectRootNode,
        ),
        planFor: (MPJoinRequest request, THProjectCommandPlace place) =>
            controller.planJoin(
              entries: request.entries,
              place: place,
              isSmooth: request.isSmooth,
              count: request.count,
            ),
        apply: (MPJoinRequest request, THProjectCommandPlace place) =>
            controller.addJoin(
              entries: request.entries,
              place: place,
              isSmooth: request.isSmooth,
              count: request.count,
            ),
      ),
    );
  }

  /// _Joins…_ on the project's root row, or on [survey]'s: the list of the
  /// `join` lines written there, to edit or remove. [onShow] shows a line in
  /// its file. See `docs/plans/2026-12-22-join-command.md`, phase 5.
  static Future<void> joins(
    BuildContext context, {
    required void Function(THWrittenJoin written) onShow,
    THSurveyNode? survey,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => MPJoinsDialogWidget(
        surveyName: survey?.survey.surveyId,
        joins: () => controller.writtenJoins(survey: survey),
        loadTH2Joins: () => controller.writtenTH2Joins(survey: survey),
        onEdit: _editJoin,
        onRemove: controller.removeJoin,
        onShow: onShow,
      ),
    );
  }

  static Future<void> _editJoin(
    BuildContext context,
    THWrittenJoin written,
  ) async {
    final THProjectController controller = mpLocator.thProjectController;

    await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPJoinDialogWidget.edit(
        loadIndex: controller.joinIndex,
        preferredSurvey: written.context,
        editing: MPJoinEditing(
          entriesOf: (THJoinIndex index) =>
              THWrittenJoinAux.entriesOf(written, index),
          isSmooth: written.join.isSmooth,
          count: written.join.rawCount ?? '',
          planFor: (MPJoinRequest request) => controller.planJoinEdit(
            written: written,
            entries: request.entries,
            isSmooth: request.isSmooth,
            count: request.count,
          ),
          apply: (MPJoinRequest request) => controller.editJoin(
            written: written,
            entries: request.entries,
            isSmooth: request.isSmooth,
            count: request.count,
          ),
        ),
      ),
    );
  }

  /// _Fix station…_ on a project tree row: the dialog that writes or edits
  /// a station's `fix` line with a `cs` line right before it, suggesting
  /// the stations of [node]'s survey first when it is a survey or a
  /// centreline. See `docs/plans/2026-12-16-fix-station-dialog.md`.
  static Future<void> fixStation(
    BuildContext context, {
    required THProjectNode node,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final THSurveyNode? preferredSurvey = _preferredSurveyOf(node);

    await MPFixStationDialogWidget.show(
      context,
      index: controller.stationIndex,
      preferredSurvey: preferredSurvey,
      infoFor: controller.fixInfo,
      planFor:
          (
            THStationIndexEntry station,
            String x,
            String y,
            String z,
            String system,
          ) => controller.planFix(
            station: station,
            x: x,
            y: y,
            z: z,
            system: system,
          ),
      apply:
          (
            THStationIndexEntry station,
            String x,
            String y,
            String z,
            String system,
          ) => controller.setFix(
            station: station,
            x: x,
            y: y,
            z: z,
            system: system,
          ),
    );
  }

  /// The survey whose stations the project commands opened on [node]'s
  /// row suggest first: the row's survey; on a `.th` file row, the first
  /// survey of the file; otherwise the survey around the row.
  static THSurveyNode? _preferredSurveyOf(THProjectNode node) {
    if (node is THSurveyNode) {
      return node;
    }

    if (node is THDataFileNode) {
      final THSurveyNode? fileSurvey = node.children
          .whereType<THSurveyNode>()
          .firstOrNull;

      if (fileSurvey != null) {
        return fileSurvey;
      }
    }

    return THStationIndexAux.namespaceSurveysOf(node).firstOrNull;
  }

  /// _Rename station…_: renames a station in the whole project. From a
  /// project tree row ([node]), the row's surveys are suggested first; from
  /// a station point ([station]), the dialog starts with its station. See
  /// `docs/plans/2026-12-16-rename-station.md`.
  static Future<void> renameStation(
    BuildContext context, {
    THProjectNode? node,
    THStationIndexEntry? station,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final THSurveyNode? preferredSurvey = (node == null)
        ? station?.survey
        : _preferredSurveyOf(node);

    await MPRenameStationDialogWidget.show(
      context,
      index: controller.stationIndex,
      preferredSurvey: preferredSurvey,
      initialStation: station,
      planFor: (THStationIndexEntry station, String newName) =>
          controller.planStationRename(station: station, newName: newName),
      apply: (THStationIndexEntry station, String newName) =>
          controller.renameStation(station: station, newName: newName),
    );
  }

  /// _Rename file…_: renames the project file at [filePath] on disk, and
  /// changes the lines that read it. See
  /// `docs/plans/2026-12-27-rename-project-file.md`.
  static Future<void> renameFile(
    BuildContext context, {
    required String filePath,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;

    /// Found only once, as the name is planned again at each letter.
    final List<THIncludeLine> includeLines = controller.allIncludeLines();

    await MPRenameFileDialogWidget.show(
      context,
      filePath: filePath,
      fixedExtension: THFileRenameAux.fixedExtensionOf(
        filePath,
        isConfig: MPOpenFileAux.kindOf(filePath) == MPOpenFileKind.config,
      ),
      planFor: (String newName) => controller.planFileRename(
        filePath: filePath,
        newName: newName,
        includeLines: includeLines,
      ),
      apply: (String newName) =>
          controller.renameProjectFile(filePath: filePath, newName: newName),
    );
  }

  /// _Rename scrap…_: renames a scrap in the whole project. From a scrap,
  /// written in a `.th` file ([node]) or the element [scrapMPID] of the
  /// `.th2` file at [th2FilePath], the dialog starts with it; from a file row
  /// ([node]), its scraps are suggested first, then those of the files it
  /// inputs. See `docs/plans/2026-12-25-rename-scrap.md`.
  static Future<void> renameScrap(
    BuildContext context, {
    THProjectNode? node,
    String? th2FilePath,
    int? scrapMPID,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final List<THScrapEntry> scraps = await controller.projectScraps();

    if (!context.mounted) {
      return;
    }

    final String? scrapPath = (node is THScrapNode)
        ? node.sourceFilePath
        : th2FilePath;
    final THScrapEntry? initialScrap = scraps
        .where(
          (THScrapEntry scrap) =>
              (scrapPath != null) &&
              p.equals(scrap.filePath, scrapPath) &&
              ((node is THScrapNode)
                  ? ((scrap.elementMPID == null) &&
                        (scrap.lineNumber == node.lineNumber))
                  : (scrap.elementMPID == scrapMPID)),
        )
        .firstOrNull;

    await MPRenameScrapDialogWidget.show(
      context,
      scraps: _scrapsOfFileFirst(scraps, node),
      initialScrap: initialScrap,
      planFor: (THScrapEntry scrap, String newID) => controller.planScrapRename(
        scrapID: scrap.id,
        surveyPath: scrap.surveyPath,
        newID: newID,
      ),
      apply: (THScrapEntry scrap, String newID) => controller.renameScrap(
        scrapID: scrap.id,
        surveyPath: scrap.surveyPath,
        newID: newID,
      ),
    );
  }

  /// [scraps] with those of the file [node] first, then those of the files
  /// it inputs; as they are when [node] isn't a file.
  static List<THScrapEntry> _scrapsOfFileFirst(
    List<THScrapEntry> scraps,
    THProjectNode? node,
  ) {
    if (node is! THProjectFileNode) {
      return scraps;
    }

    final Set<String> inputPaths = <String>{
      for (final THProjectFileNode inside
          in node.withDescendants().skip(1).whereType<THProjectFileNode>())
        p.canonicalize(inside.absolutePath),
    };

    final List<THScrapEntry> own = <THScrapEntry>[];
    final List<THScrapEntry> ofInputs = <THScrapEntry>[];
    final List<THScrapEntry> others = <THScrapEntry>[];

    for (final THScrapEntry scrap in scraps) {
      if (p.equals(scrap.filePath, node.absolutePath)) {
        own.add(scrap);
      } else if (inputPaths.contains(p.canonicalize(scrap.filePath))) {
        ofInputs.add(scrap);
      } else {
        others.add(scrap);
      }
    }

    return <THScrapEntry>[...own, ...ofInputs, ...others];
  }

  /// _Rename survey…_: renames a survey in the whole project. From a survey
  /// row ([survey]), the dialog starts with that survey. See
  /// `docs/plans/2026-12-21-rename-survey.md`.
  static Future<void> renameSurvey(
    BuildContext context, {
    THSurveyNode? survey,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final List<THSurveyEntry> surveys = controller.projectSurveys();
    final String? initialFullName = (survey == null)
        ? null
        : THSurveyRenameAux.fullNameOf(controller.surveyFullPathOf(survey));

    await MPRenameSurveyDialogWidget.show(
      context,
      surveys: surveys,
      initialSurvey: surveys
          .where((THSurveyEntry entry) => entry.fullName == initialFullName)
          .firstOrNull,
      planFor: (THSurveyEntry survey, String newName) => controller
          .planSurveyRename(surveyFullPath: survey.fullPath, newName: newName),
      apply: (THSurveyEntry survey, String newName) => controller.renameSurvey(
        surveyFullPath: survey.fullPath,
        newName: newName,
      ),
    );
  }

  /// _Coordinate systems…_ of the project tree's root row: shows the
  /// project's coordinate systems and writes the changes as unsaved edits.
  /// See `docs/plans/2026-12-13-project-commands-equate-and-cs.md`,
  /// decision 6.
  static Future<void> coordinateSystems(BuildContext context) async {
    final THProjectController controller = mpLocator.thProjectController;

    await MPCoordinateSystemsDialogWidget.show(
      context,
      index: controller.stationIndex,
      showOutput: controller.hasConfigRoot,
      apply:
          ({
            required String? outputCs,
            required Map<THFixedStationGroup, String?> inputCs,
          }) => controller.setCoordinateSystems(
            outputCs: outputCs,
            inputCs: inputCs,
          ),
    );
  }

  /// A missing file row's _Create file_: writes the file and opens it, or
  /// says why it couldn't.
  static Future<void> createMissingProjectFile(
    BuildContext context,
    THMissingFileNode node,
  ) async {
    /// The new file opens in the window of the row's menu.
    final MPWorkspaceWindowController window = MPWorkspaceWindowScope.of(
      context,
      listen: false,
    );
    final THProjectAddFileResult result = await mpLocator.thProjectController
        .createMissingFile(node);

    if (result.status == THProjectAddFileStatus.added) {
      _openNewProjectFile(result.newFilePath!, window);

      return;
    }

    if (context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            mpLocator.appLocalizations.projectTreeCreateMissingFileFailed(
              node.absolutePath,
              result.message ?? '',
            ),
          ),
        ),
      );
    }
  }

  /// Selects and reveals the new file's row and opens it in [window], as a
  /// tap would.
  static void _openNewProjectFile(
    String newFilePath,
    MPWorkspaceWindowController window,
  ) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(newFilePath),
    );
    final THProjectFileNode? node = mpLocator.thProjectController
        .nodeByCanonicalPath(path);

    mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(path);

    if (node != null) {
      mpLocator.thProjectTreeUIController.expandAncestorsOf(node);
      mpLocator.thProjectController.selectNode(node.id);
    }

    if (MPNewProjectFileAux.typeOfPath(path) == MPNewProjectFileType.th2) {
      mpLocator.mpGeneralController.getTH2FileEditController(filename: path);
    } else {
      mpLocator.mpGeneralController.getTextEditorController(path);
    }

    mpLocator.mpGeneralController.addFileTab(path, window: window);
  }

  /// Includes the existing file at [path] next to or inside [node], as
  /// [anchor] says, asking first when its scrap ids are already used there;
  /// then selects and reveals its row. A refusal is shown in a snack bar.
  /// See `docs/plans/2026-12-13-unincluded-project-files.md`, decisions 8
  /// to 10.
  static Future<void> includeExistingProjectFile(
    BuildContext context, {
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required String path,
  }) => includeExistingProjectFiles(
    context,
    node: node,
    anchor: anchor,
    paths: <String>[path],
  );

  /// Includes the existing files at [paths] next to or inside [node], as
  /// [anchor] says, one line each, in that order, in one edit. Asks first,
  /// file by file, about each `.th2` file whose scrap ids are already used
  /// there, or by a file included before it; a file the user declines is
  /// left out. Then selects the last file included and reveals them all.
  /// Refusals are shown in snack bars. See
  /// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
  static Future<void> includeExistingProjectFiles(
    BuildContext context, {
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required List<String> paths,
  }) async {
    final THProjectController controller = mpLocator.thProjectController;
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final List<String> accepted = <String>[];
    final Set<String> taken = <String>{};
    bool hasPlan = false;

    for (final String path in paths) {
      if (MPNewProjectFileAux.typeOfPath(path) != MPNewProjectFileType.th2) {
        accepted.add(path);
        continue;
      }

      final THProjectIncludePlan? plan = THProjectNewFileAux.plan(
        controller: controller,
        node: node,
        anchor: anchor,
        newFilePath: path,
      );

      if (plan == null) {
        accepted.add(path);
        continue;
      }

      if (!hasPlan) {
        taken.addAll(plan.takenScrapIDs);
        hasPlan = true;
      }

      final Set<String> scrapIDs = THProjectNewFileAux.scrapIDsIn(path);
      final List<String> clashes = scrapIDs.intersection(taken).toList()
        ..sort();

      if (clashes.isNotEmpty &&
          (!context.mounted ||
              !await _confirmScrapClash(context, p.basename(path), clashes))) {
        continue;
      }

      taken.addAll(scrapIDs);
      accepted.add(path);
    }

    if (accepted.isEmpty) {
      return;
    }

    final THProjectIncludeFilesResult result = await controller
        .includeExistingFiles(node: node, anchor: anchor, filePaths: accepted);

    for (final String path in result.alreadyIncludedPaths) {
      showMessage(
        appLocalizations.projectTreeIncludeAlreadyIncluded(p.basename(path)),
      );
    }

    if (result.missingPaths.isNotEmpty) {
      for (final String path in result.missingPaths) {
        mpLocator.thProjectUnincludedFilesController.forget(path);
        showMessage(
          appLocalizations.projectTreeIncludeFileMissing(p.basename(path)),
        );
      }

      unawaited(mpLocator.thProjectUnincludedFilesController.refresh());
    }

    switch (result.status) {
      case THProjectAddFileStatus.added:
        _selectIncludedFiles(result.includedPaths);
      case THProjectAddFileStatus.alreadyIncluded:
      case THProjectAddFileStatus.fileMissing:
        break;
      case THProjectAddFileStatus.failed:
        showMessage(appLocalizations.projectTreeNewFileNoPlace);
      case THProjectAddFileStatus.projectChanged:
        showMessage(appLocalizations.projectTreeNewFileProjectChanged);
    }
  }

  /// Includes each of the not-included files at [paths] at its default
  /// place ([THProjectUnincludedFilesAux.defaultIncludeTarget]), the files
  /// that share a place in one edit. A file without a default place is left
  /// out and named in a snack bar. See
  /// `docs/plans/2026-12-13-include-several-unincluded-files.md`.
  static Future<void> includeExistingProjectFilesAtDefaultPlaces(
    BuildContext context,
    List<String> paths,
  ) async {
    final THProjectController controller = mpLocator.thProjectController;
    final List<String> remaining = List<String>.of(paths);
    final List<String> included = <String>[];

    while (remaining.isNotEmpty && context.mounted) {
      final String first = remaining.removeAt(0);

      /// Each include reparses the project and rebuilds its nodes, so the
      /// places are looked up again on the current tree.
      final THProjectNode? target =
          THProjectUnincludedFilesAux.defaultIncludeTarget(controller, first);

      if (target == null) {
        showMessage(
          mpLocator.appLocalizations.projectTreeIncludeNoDefaultPlace(
            p.basename(first),
          ),
        );
        continue;
      }

      final List<String> group = <String>[
        first,
        ...remaining.where(
          (String path) =>
              THProjectUnincludedFilesAux.defaultIncludeTarget(
                controller,
                path,
              )?.id ==
              target.id,
        ),
      ];

      remaining.removeWhere(group.contains);
      await includeExistingProjectFiles(
        context,
        node: target,
        anchor: MPIncludeAnchor.inside,
        paths: group,
      );
      included.addAll(
        group.where(
          (String path) => controller.nodeByCanonicalPath(path) != null,
        ),
      );
    }

    _selectIncludedFiles(included);
  }

  /// Selects the last of the included files at [paths] and reveals them
  /// all.
  static void _selectIncludedFiles(List<String> paths) {
    final THProjectController controller = mpLocator.thProjectController;
    final List<THProjectFileNode> nodes = paths
        .map(controller.nodeByCanonicalPath)
        .whereType<THProjectFileNode>()
        .toList();

    if (nodes.isEmpty) {
      return;
    }

    for (final THProjectFileNode node in nodes) {
      mpLocator.thProjectTreeUIController.expandAncestorsOf(node);
    }

    controller.selectNode(nodes.last.id);
    mpLocator.thProjectTreeUIController.revealRows(<String>[
      for (final THProjectFileNode node in nodes) node.id,
    ]);
  }

  /// The _More…_ entry of an _Include existing file_ submenu: lists [paths],
  /// the files the project doesn't read that can go there, and includes the
  /// ones picked.
  static Future<void> pickAndIncludeExistingProjectFile(
    BuildContext context, {
    required THProjectNode node,
    required MPIncludeAnchor anchor,
    required List<String> paths,
  }) async {
    final List<String>? picked = await MPUnincludedFilePickerDialogWidget.show(
      context,
      paths: paths,
      projectFolder: mpLocator.thProjectUnincludedFilesController.projectFolder,
    );

    if ((picked == null) || picked.isEmpty || !context.mounted) {
      return;
    }

    await includeExistingProjectFiles(
      context,
      node: node,
      anchor: anchor,
      paths: picked,
    );
  }

  /// _Remove from project_ on a project tree row: comments out its include
  /// line. A `.th` file asks first, saving the unsaved files that would
  /// leave the project when the user chooses so, and its text tab closes.
  /// See `docs/plans/2026-12-13-remove-from-project.md`, decisions 3 to 8.
  static Future<void> removeFileFromProject(
    BuildContext context,
    THProjectNode node,
  ) async {
    if (node is! THProjectFileNode) {
      return;
    }

    final THProjectController controller = mpLocator.thProjectController;
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String path = THProjectPathResolver.canonicalize(node.absolutePath);
    final String name = p.basename(path);
    final bool isTextFile =
        (node is THDataFileNode) || (node is THConfigFileNode);
    final List<String> leavingTextFiles = <String>[];

    if (isTextFile) {
      final Set<String> readOnlyThrough = controller.filesReadOnlyThrough(path);

      leavingTextFiles.addAll(
        <String>[path, ...readOnlyThrough].where((String leaving) {
          final THProjectFileNode? leavingNode = controller.nodeByCanonicalPath(
            leaving,
          );

          return (leavingNode is THDataFileNode) ||
              (leavingNode is THConfigFileNode);
        }),
      );

      final List<String> dirty = leavingTextFiles
          .where(controller.isFileDirty)
          .toList();
      final _MPRemoveFromProjectChoice choice = await _confirmRemoveFromProject(
        context,
        name: name,
        readCount: readOnlyThrough.length,
        dirtyNames: dirty.map(p.basename).toList()..sort(),
      );

      if (choice == _MPRemoveFromProjectChoice.cancel) {
        return;
      }

      for (final String dirtyPath in dirty) {
        final THProjectFileSaveResult saved = await controller.saveProjectFile(
          dirtyPath,
        );

        if (!saved.isComplete) {
          showMessage(
            appLocalizations.unsavedChangesSaveFailedMessage(
              p.basename(dirtyPath),
            ),
          );

          return;
        }
      }
    }

    final THProjectRemoveFileResult result = await controller
        .removeFileFromProject(node);

    switch (result.status) {
      case THProjectRemoveFileStatus.removed:
      case THProjectRemoveFileStatus.stillIncluded:
        if (result.status == THProjectRemoveFileStatus.removed) {
          for (final String leaving in leavingTextFiles) {
            if (mpLocator.mpGeneralController.allOpenFiles.contains(leaving)) {
              mpLocator.mpGeneralController.removeFileTab(filename: leaving);
            }
          }
        } else {
          showMessage(
            appLocalizations.projectTreeRemoveFromProjectStillRead(
              name,
              p.basename(result.stillReadBy!),
              result.stillReadAtLine!,
            ),
          );
        }

        final THProjectFileNode? including = controller.nodeByCanonicalPath(
          result.includingFilePath!,
        );

        if (including != null) {
          mpLocator.thProjectTreeUIController.expandAncestorsOf(including);
          controller.selectNode(including.id);
          mpLocator.thProjectTreeUIController.revealRows(<String>[
            including.id,
          ]);
        }
      case THProjectRemoveFileStatus.failed:
        showMessage(appLocalizations.projectTreeRemoveFromProjectNoLine);
      case THProjectRemoveFileStatus.projectChanged:
        showMessage(appLocalizations.projectTreeNewFileProjectChanged);
    }
  }

  static Future<_MPRemoveFromProjectChoice> _confirmRemoveFromProject(
    BuildContext context, {
    required String name,
    required int readCount,
    required List<String> dirtyNames,
  }) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final String message = (readCount == 0)
        ? appLocalizations.projectTreeRemoveFromProjectMessage(name)
        : appLocalizations.projectTreeRemoveFromProjectMessageWithFiles(
            name,
            readCount,
          );
    final bool hasDirty = dirtyNames.isNotEmpty;
    final _MPRemoveFromProjectChoice?
    choice = await showDialog<_MPRemoveFromProjectChoice>(
      context: context,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(appLocalizations.projectTreeRemoveFromProjectTitle),
          content: Text(
            hasDirty
                ? '$message '
                      '${appLocalizations.projectTreeRemoveFromProjectUnsaved(dirtyNames.join(', '))}'
                : message,
          ),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  key: const ValueKey<String>('MPRemoveFromProjectCancel'),
                  label: appLocalizations.mpButtonCancel,
                  onPressed: () =>
                      Navigator.of(dialogContext)
                          .pop(_MPRemoveFromProjectChoice.cancel),
                  role: MPDialogButtonRole.cancel,
                ),
                MPDialogButton(
                  key: const ValueKey<String>('MPRemoveFromProjectConfirm'),
                  label: hasDirty
                      ? appLocalizations
                            .projectTreeRemoveFromProjectSaveAndRemove
                      : appLocalizations.projectTreeRemoveFromProjectRemove,
                  onPressed: () =>
                      Navigator.of(dialogContext)
                          .pop(_MPRemoveFromProjectChoice.remove),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return choice ?? _MPRemoveFromProjectChoice.cancel;
  }

  static Future<bool> _confirmScrapClash(
    BuildContext context,
    String name,
    List<String> clashes,
  ) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(appLocalizations.projectTreeIncludeScrapClashTitle),
          content: Text(
            appLocalizations.projectTreeIncludeScrapClashMessage(
              name,
              clashes.join(', '),
            ),
          ),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  key: const ValueKey<String>('MPIncludeScrapClashCancel'),
                  label: appLocalizations.mpButtonCancel,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  role: MPDialogButtonRole.cancel,
                ),
                MPDialogButton(
                  key: const ValueKey<String>('MPIncludeScrapClashConfirm'),
                  label: appLocalizations.projectTreeIncludeAnyway,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  role: MPDialogButtonRole.main,
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return confirmed ?? false;
  }

  static Future<String?> _pickNewProjectFileFolder(
    String initialDirectory,
  ) async {
    try {
      final Uri? picked = await FilePicker.pickDirectory(
        dialogTitle: mpLocator
            .appLocalizations
            .projectTreeNewFileChooseFolderDialogTitle,
        initialDirectory: initialDirectory,
        linuxOptions: const LinuxOptions(lockParentWindow: true),
        windowsOptions: const WindowsOptions(lockParentWindow: true),
      );

      return picked?.toFilePath();
    } catch (e, st) {
      unawaited(
        showFilePickerErrorDialog('Error picking new file folder', e, st),
      );

      return null;
    }
  }

  /// The user's home folder, or the current folder when it isn't known.
  static String _homeDirectory() {
    final Map<String, String> environment = MPPlatform.environment;
    final String? home = MPPlatform.isWindows
        ? environment['USERPROFILE']
        : environment['HOME'];

    return ((home != null) && home.isNotEmpty) ? home : Directory.current.path;
  }

  static Future<void> runTherion(
    BuildContext context, {
    required String thConfigFilePath,
  }) async {
    final String trimmedPath = thConfigFilePath.trim();

    if (trimmedPath.isEmpty) {
      return;
    }

    final String configuredExecutablePath = mpLocator.mpSettingsController
        .getStringWithDefault(MPSettingID.Therion_ExecutablePath)
        .trim();

    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return MPRunTherionDialogWidget(
          therionExecutablePath: configuredExecutablePath,
          thConfigFilePath: trimmedPath,
        );
      },
    );
  }

  /// Picks a project file, then immediately starts a Therion run against it
  /// while loading it as the open project in the background (see
  /// [runTherionAndOpenProjectInBackground]).
  static Future<void> pickProjectFileAndRunTherion(
    BuildContext context, {
    MPProjectFilePicker? pickFile,
    MPProjectLauncher? launch,
  }) async {
    if (!await isTherionAvailableRechecked()) {
      if (context.mounted) {
        showTherionUnavailableDialog(context);
      }

      return;
    }

    final MPProjectLauncher launchProjectAndRun =
        launch ?? runTherionAndOpenProjectInBackground;
    final PlatformFile? picked = await (pickFile ?? _pickProjectFilePath)();

    if (picked == null) {
      return;
    }

    final String? pickedFilePath = picked.path;

    if (pickedFilePath == null) {
      return;
    }

    /// Asked after the pick, and only for a file that opens as a project:
    /// a `.th2` leaves the open project alone.
    if ((MPOpenFileAux.kindOf(pickedFilePath) != MPOpenFileKind.th2) &&
        !await mpLocator.mpUnsavedChangesGuard.confirmDiscardProject()) {
      return;
    }

    if (!context.mounted) {
      return;
    }

    await launchProjectAndRun(context, pickedFilePath);
  }

  /// Closes whichever project is currently loaded
  /// (`THProjectController.rootConfigPath`). No-ops if no project is open.
  ///
  /// The project-owned canvas/text tab cleanup now lives in
  /// `THProjectController.closeProject` itself (via
  /// `MPGeneralController.closeProjectFileTabs`), so direct
  /// `openProject`/`reloadProject`/`closeProject` calls cannot bypass it.
  /// `.th2`/text tabs opened standalone, unrelated to this project, are left
  /// untouched. The project's unsaved files are asked about first.
  static Future<void> closeOpenProject(BuildContext context) async {
    if (mpLocator.thProjectController.rootConfigPath.isEmpty) {
      return;
    }

    await mpLocator.mpUnsavedChangesGuard.closeProject();
  }

  /// Reloads whichever project is currently loaded from disk, asking first
  /// about its unsaved files. No-ops if no project is open. The project
  /// tree's _Refresh project_ button calls it.
  static Future<void> reloadOpenProject(BuildContext context) async {
    if (mpLocator.thProjectController.rootConfigPath.isEmpty) {
      return;
    }

    await mpLocator.mpUnsavedChangesGuard.reloadProject();
  }

  /// The navigator context of the window that shows [context], for the
  /// dialogs about a file: the active window's outside every window.
  static BuildContext? _windowNavigatorContext(BuildContext context) =>
      (MPWorkspaceWindowScope.maybeOf(context, listen: false) ??
              mpLocator.mpGeneralController.activeWindow)
          .navigatorKey
          .currentContext;

  /// The localized text with the release name, whose name is a link to
  /// [mpReleaseURL].
  static Widget _releaseNameLink(AppLocalizations appLocalizations) {
    final String text = appLocalizations.aboutMapiahDialogReleaseNoUrl(
      mpReleaseName,
    );
    final int nameStart = text.indexOf(mpReleaseName);
    final String before = text.substring(0, nameStart);
    final String after = text.substring(nameStart + mpReleaseName.length);

    // Wraps instead of overflowing when the window is narrow.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (before.isNotEmpty) Text(before),
        const MPURLTextWidget(url: mpReleaseURL, label: mpReleaseName),
        if (after.isNotEmpty) Text(after),
      ],
    );
  }

  /// Shows the _About Mapiah_ dialog: the version, the release, the
  /// changelog and license links and, when there is one, the newer version.
  /// It always shows the platform, package, window mode, build mode and the
  /// Flutter and Dart versions that compiled it (see [MPBuildDescription]). A
  /// build that isn't exactly a release also shows the latest release it is
  /// based on, its commit and its branch (see [MPDevelopmentBuildInfo]).
  static Future<void> showAboutDialog(BuildContext context) async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();

    final String version = packageInfo.version;
    if (!context.mounted) {
      return;
    }

    final AppLocalizations appLocalizations = AppLocalizations.of(context);
    final String? compilerDescription =
        MPBuildDescription.currentCompilerDescription(appLocalizations);
    final Future<MPNewVersionInfo?> newVersionInfoFuture =
        MPDialogAux.getNewVersionInfo();
    final Future<MPDevelopmentBuildInfo?> developmentBuildInfoFuture =
        MPDevelopmentBuildInfo.get();

    await showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return MPDialogKeysWidget(
          child: AlertDialog(
            key: const ValueKey('TH2FileTabsPageAboutDialog'),
            title: Text(appLocalizations.aboutMapiahDialogWindowTitle),
            content: SingleChildScrollView(
              child: ListBody(
                children: <Widget>[
                  // Version
                  Text(
                    appLocalizations.aboutMapiahDialogMapiahVersion(version),
                  ),
                  // Platform, package, window mode and build mode.
                  Text(
                    MPBuildDescription.currentPlatformDescription(
                      appLocalizations: appLocalizations,
                      supportsMultipleWindows:
                          mpLocator.mpWindowHost.supportsMultipleWindows,
                    ),
                    key: const ValueKey('TH2FileTabsPageAboutDialogPlatform'),
                  ),
                  Text(
                    MPBuildDescription.currentBuildModeDescription(
                      appLocalizations,
                    ),
                    key: const ValueKey('TH2FileTabsPageAboutDialogBuildMode'),
                  ),
                  if (compilerDescription != null)
                    Text(
                      compilerDescription,
                      key: const ValueKey(
                        'TH2FileTabsPageAboutDialogCompiledWith',
                      ),
                    ),
                  SizedBox(height: mpButtonSpace),
                  // Development build information: latest release and commit.
                  FutureBuilder<MPDevelopmentBuildInfo?>(
                    future: developmentBuildInfoFuture,
                    builder:
                        (
                          BuildContext context,
                          AsyncSnapshot<MPDevelopmentBuildInfo?> snapshot,
                        ) {
                          final MPDevelopmentBuildInfo? info = snapshot.data;

                          if (info == null) {
                            return const SizedBox.shrink();
                          }

                          final String? latestRelease = info.latestRelease;

                          return Column(
                            key: const ValueKey(
                              'TH2FileTabsPageAboutDialogDevelopmentBuildInfo',
                            ),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                appLocalizations
                                    .aboutMapiahDialogDevelopmentBuild,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              if (latestRelease != null)
                                Text(
                                  appLocalizations
                                      .aboutMapiahDialogDevelopmentBuildLatestRelease(
                                        latestRelease,
                                      ),
                                ),
                              SelectableText(
                                appLocalizations
                                    .aboutMapiahDialogDevelopmentBuildCommit(
                                      info.commitId,
                                      info.formattedCommitDateTime,
                                    ),
                              ),
                              if (info.branch != null)
                                SelectableText(
                                  appLocalizations
                                      .aboutMapiahDialogDevelopmentBuildBranch(
                                        info.branch!,
                                      ),
                                ),
                              if (info.hasUncommittedChanges)
                                Text(
                                  appLocalizations
                                      .aboutMapiahDialogDevelopmentBuildUncommittedChanges,
                                ),
                              SizedBox(height: mpButtonSpace),
                            ],
                          );
                        },
                  ),
                  // Optional release information (handle name-only, url-only, and both)
                  if (mpReleaseName.isNotEmpty && mpReleaseURL.isNotEmpty) ...[
                    // The release name, inside its localized text, is the link.
                    _releaseNameLink(appLocalizations),
                    SizedBox(height: mpButtonSpace),
                  ] else if (mpReleaseName.isNotEmpty) ...[
                    Text(
                      appLocalizations.aboutMapiahDialogReleaseNoUrl(
                        mpReleaseName,
                      ),
                    ),
                    SizedBox(height: mpButtonSpace),
                  ] else if (mpReleaseURL.isNotEmpty) ...[
                    // Only URL present: show it as a clickable link
                    MPURLTextWidget(url: mpReleaseURL, label: mpReleaseURL),
                    SizedBox(height: mpButtonSpace),
                  ],
                  // Changelog and license links
                  MPURLTextWidget(
                    url: mpChangelogURL,
                    label: appLocalizations.aboutMapiahDialogChangelog,
                  ),
                  SizedBox(height: mpButtonSpace),
                  MPURLTextWidget(
                    url: mpLicenseURL,
                    label: appLocalizations.aboutMapiahDialogLicense,
                  ),
                  // New version information, the same as in the new version
                  // available dialog, when there is a newer version.
                  FutureBuilder<MPNewVersionInfo?>(
                    future: newVersionInfoFuture,
                    initialData: MPDialogAux.knownNewVersionInfo,
                    builder:
                        (
                          BuildContext context,
                          AsyncSnapshot<MPNewVersionInfo?> snapshot,
                        ) {
                          final MPNewVersionInfo? newVersionInfo =
                              snapshot.data;

                          if (newVersionInfo == null) {
                            return const SizedBox.shrink();
                          }

                          return Column(
                            key: const ValueKey(
                              'TH2FileTabsPageAboutDialogNewVersionInfo',
                            ),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              const Divider(height: mpAboutDialogSectionSpace),
                              Text(
                                MPDialogAux.newVersionTitle(newVersionInfo),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              SizedBox(height: mpButtonSpace),
                              MPDialogAux.newVersionContent(
                                context,
                                newVersionInfo,
                              ),
                            ],
                          );
                        },
                  ),
                ],
              ),
            ),
            actions: <Widget>[
              MPDialogButtonsWidget(
                buttons: <MPDialogButton>[
                  MPDialogButton(
                    label: appLocalizations.buttonClose,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    role: MPDialogButtonRole.main,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// Runs Therion against whichever project is currently loaded
  /// (`THProjectController.rootConfigPath`), replacing the old
  /// "run with last picked thconfig" flow — the project tree's own state is
  /// now the single source of truth for what "Rerun Therion" targets.
  ///
  /// [window] is the workspace window the request comes from, whose active
  /// tab decides whether Therion can run: when `null`, the window of
  /// [context], or the active window outside every window.
  static Future<void> rerunTherionForOpenProject(
    BuildContext context, {
    MPWorkspaceWindowController? window,
    MPRunTherionStarter? runTherionStarter,
    MPTherionAvailabilityChecker? therionAvailabilityChecker,
  }) async {
    final String rootConfigPath = mpLocator.thProjectController.rootConfigPath;

    /// Therion needs a configuration file: a project opened from a `.th`
    /// has none, and a loose file in the active tab isn't part of the
    /// project. Checked here too because the canvas's own `T` shortcut
    /// calls this directly.
    if (rootConfigPath.isEmpty ||
        !mpLocator.thProjectController.hasConfigRoot ||
        mpLocator.mpGeneralController.isActiveTabLooseFile(
          window ??
              MPWorkspaceWindowScope.maybeOf(context, listen: false) ??
              mpLocator.mpGeneralController.activeWindow,
        )) {
      return;
    }

    final bool isTherionAvailable = (therionAvailabilityChecker != null)
        ? therionAvailabilityChecker()
        : await isTherionAvailableRechecked();

    if (!context.mounted) {
      return;
    }

    if (isTherionAvailable) {
      final MPRunTherionStarter startRun = runTherionStarter ?? runTherion;

      await startRun(context, thConfigFilePath: rootConfigPath);
    } else {
      showTherionUnavailableDialog(context);
    }
  }

  /// Starts a Therion run against [thConfigFilePath] immediately, without
  /// waiting for [thConfigFilePath] to also finish loading as the open
  /// project — the project load is kicked off in the background so the
  /// project tree populates concurrently with the compile. Shared by the
  /// "open project and run Therion" picker flow and CLI startup
  /// (`--thconfig`/positional argument).
  static Future<void> runTherionAndOpenProjectInBackground(
    BuildContext context,
    String thConfigFilePath, {
    MPProjectLoader? projectLoader,
    MPRunTherionStarter? runTherionStarter,
  }) {
    final MPProjectLoader loadProject =
        projectLoader ?? mpLocator.thProjectController.openProject;
    final MPRunTherionStarter startRun = runTherionStarter ?? runTherion;
    final MPOpenFileKind kind = MPOpenFileAux.kindOf(thConfigFilePath);

    /// Therion needs a configuration file: a `.th2` or a `.th` opens
    /// without a run, and a message says why.
    if (kind != MPOpenFileKind.config) {
      if (kind == MPOpenFileKind.th2) {
        mpLocator.mpGeneralController.openStandaloneTH2File(thConfigFilePath);
      } else {
        unawaited(
          loadProject(
            thConfigFilePath,
            rootShape: MPOpenFileAux.shapeFor(kind),
          ),
        );
      }

      showMessage(
        mpLocator.appLocalizations.mpTherionRunNeedsConfigFile(
          p.basename(thConfigFilePath),
        ),
      );

      return Future<void>.value();
    }

    // Load the project in the background regardless of Therion availability
    // (and without waiting for a run that did start to finish), so "Rerun
    // Therion" becomes enabled the moment the project loads even if Therion
    // itself isn't available yet. TH2FileTabsPage (which hosts the project
    // tree) is always the app's root route, so no navigation is needed once
    // the load completes.
    unawaited(loadProject(thConfigFilePath, rootShape: THProjectShape.config));

    return _runTherionIfAvailable(context, thConfigFilePath, startRun);
  }

  static Future<void> _runTherionIfAvailable(
    BuildContext context,
    String thConfigFilePath,
    MPRunTherionStarter startRun,
  ) async {
    if (!await isTherionAvailableRechecked()) {
      if (context.mounted) {
        showTherionUnavailableDialog(context);
      }

      return;
    }

    if (!context.mounted) {
      return;
    }

    await startRun(context, thConfigFilePath: thConfigFilePath);
  }

  /// Whether Therion is available, checking again when it wasn't: the user
  /// may have installed or fixed it since the last check.
  static Future<bool> isTherionAvailableRechecked() async {
    final MPSettingsController settingsController =
        mpLocator.mpSettingsController;

    if (settingsController.isTherionAvailable) {
      return true;
    }

    return settingsController.recheckTherionAvailability();
  }

  static Future<String?> pickExecutableFilePath(
    BuildContext context, {
    required String dialogTitle,
  }) async {
    if (_isFilePickerOpen[MPFilePickerType.executable] == true) {
      return null;
    }

    _isFilePickerOpen[MPFilePickerType.executable] = true;

    try {
      final PlatformFile? picked = await FilePicker.pickFile(
        dialogTitle: dialogTitle,
        type: FileType.any,
        linuxOptions: const LinuxOptions(lockParentWindow: true),
        windowsOptions: const WindowsOptions(lockParentWindow: true),
        initialDirectory: await pickerInitialDirectory(),
      );

      if (picked == null) {
        mpLocator.mpLog.i('No executable selected.');

        return null;
      }

      final String? pickedFilePath = picked.path;

      if (pickedFilePath == null) {
        return null;
      }

      mpLocator.mpGeneralController.lastAccessedDirectory = p.dirname(
        pickedFilePath,
      );

      return pickedFilePath;
    } catch (e, st) {
      unawaited(
        showFilePickerErrorDialog('Error picking executable file', e, st),
      );

      return null;
    } finally {
      _isFilePickerOpen[MPFilePickerType.executable] = false;
    }
  }

  /// Tells why Therion can't be run: the executable found fails to run, with
  /// Therion's own message, or no Therion was found.
  static void showTherionUnavailableDialog(BuildContext context) {
    final MPTherionRunFailure? failure =
        mpLocator.mpSettingsController.therionRunFailure;

    if (failure == null) {
      showHelpDialog(
        context,
        mpHelpPageNoTherionFound,
        mpLocator.appLocalizations.mpNoTherionFound,
        compact: true,
      );

      return;
    }

    MPModalOverlayWidget.show(
      context: context,
      scrollChild: false,
      childBuilder: (VoidCallback onPressedClose) =>
          MPTherionFailsToRunDialogWidget(
            failure: failure,
            onPressedClose: onPressedClose,
          ),
    );
  }

  static void showHelpDialog(
    BuildContext context,
    String helpPage,
    String title, {
    MPHelpPageSource source = MPHelpPageSource.asset,
    VoidCallback? onDismissed,
    bool compact = false,
  }) {
    MPModalOverlayWidget.show(
      context: context,
      onDismissed: onDismissed,
      scrollChild: !compact,
      childBuilder: (onPressedClose) => MPHelpDialogWidget(
        helpPage: helpPage,
        title: title,
        onPressedClose: onPressedClose,
        source: source,
        compact: compact,
      ),
    );
  }
}

enum MPFilePickerType {
  image,
  th2,
  executable,
  project,
  newProject,
  newProjectFile,
}

typedef MPProjectFilePicker = Future<PlatformFile?> Function();

typedef MPNewProjectDialogOpener = Future<String?> Function(
  BuildContext context,
  String initialLocation,
);

typedef MPNewProject = Future<void> Function(BuildContext context);

typedef MPOpenRecentProject = Future<void> Function(
  BuildContext context,
  String path,
);

typedef MPPickProjectAndRunTherion = Future<void> Function(
  BuildContext context,
);

typedef MPRerunTherionForOpenProject = Future<void> Function(
  BuildContext context,
);

typedef MPTherionAvailabilityChecker = bool Function();

typedef MPProjectLauncher = Future<void> Function(
  BuildContext context,
  String thConfigFilePath,
);

typedef MPProjectLoader = Future<void> Function(
  String configFilePath, {
  THProjectShape? rootShape,
});

typedef MPRunTherionStarter = Future<void> Function(
  BuildContext context, {
  required String thConfigFilePath,
});

enum MPUpdateCheckFailureType { httpStatus, noAnswer, parsing }

enum PickImageFileReturnType { empty, rasterImage, svgImage, xviFile }

class PickImageFileReturn {
  final PickImageFileReturnType type;
  final ui.Image? image;
  final MPSVGIntrinsicSizeInfo? svgIntrinsicSizeInfo;
  final XVIFile? xviFile;
  final String? filename;

  PickImageFileReturn({
    required this.type,
    this.image,
    this.svgIntrinsicSizeInfo,
    this.xviFile,
    this.filename,
  });
}

/// The answer to the question of _Remove from project_.
enum _MPRemoveFromProjectChoice { cancel, remove }
