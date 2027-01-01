// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/widgets/mp_dialog_buttons_widget.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:charset/charset.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_therion_generated_files_aux.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_url_launcher.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_therion_diagnostics_aux.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/help_button_widget.dart';
import 'package:mapiah/src/widgets/mp_dialog_bottom_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class _RerunTherionIntent extends Intent {
  const _RerunTherionIntent();
}

class _OpenGeneratedFilesIntent extends Intent {
  const _OpenGeneratedFilesIntent();
}

/// Opens the file at a path with its default application, telling whether it
/// could.
typedef MPGeneratedFileOpener = Future<bool> Function(String path);

class MPRunTherionDialogWidget extends StatefulWidget {
  final String therionExecutablePath;
  final String thConfigFilePath;
  final MPTherionRunner? therionRunner;

  /// Opens a generated file; `MPUrlLauncher.openFile` when `null`. Tests
  /// replace it.
  final MPGeneratedFileOpener? fileOpener;

  const MPRunTherionDialogWidget({
    required this.therionExecutablePath,
    required this.thConfigFilePath,
    this.therionRunner,
    this.fileOpener,
    super.key,
  });

  @override
  State<MPRunTherionDialogWidget> createState() =>
      _MPRunTherionDialogWidgetState();
}

class _MPRunTherionDialogWidgetState extends State<MPRunTherionDialogWidget> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<Duration> _elapsedNotifier = ValueNotifier<Duration>(
    Duration.zero,
  );
  late final TextEditingController _runParametersController;

  /// The files the last run wrote, to open with their default applications;
  /// empty while a run is going on. See
  /// `docs/plans/2026-12-13-open-generated-files.md`.
  final ValueNotifier<List<String>> _generatedFilesNotifier =
      ValueNotifier<List<String>>(const <String>[]);

  late final MPTherionRunner _therionRunner;
  StreamSubscription<String>? _outputSubscription;
  Timer? _elapsedTimer;
  DateTime? _startTime;
  bool _hasAppendedPostRunOutput = false;
  bool _isProcessingPostRun = false;

  /// The loaded broken `.th2` files of the project being run, taken when
  /// the dialog opens. Empty when the run is not the loaded project's.
  late final List<String> _brokenTH2FilePaths;

  /// The paths of [_brokenTH2FilePaths] whose fix was applied in Mapiah but
  /// not saved, taken with it.
  late final Set<String> _unsavedFixTH2FilePaths;

  @override
  void initState() {
    super.initState();

    _runParametersController = TextEditingController(
      text: mpLocator.mpSettingsController.getStringWithDefault(
        MPSettingID.Therion_RunParameters,
      ),
    );

    _updateStartTime(DateTime.now());
    _brokenTH2FilePaths = _isRunTargetingLoadedProject()
        ? mpLocator.mpGeneralController.loadedBrokenProjectTH2FilePaths()
        : const <String>[];
    _unsavedFixTH2FilePaths = <String>{
      for (final String path in _brokenTH2FilePaths)
        if (mpLocator.mpGeneralController
                .getTH2FileEditControllerIfExists(path)
                ?.hasUnsavedBaseline ??
            false)
          path,
    };

    final MPTherionRunner? injectedRunner = widget.therionRunner;

    if (injectedRunner != null) {
      _therionRunner = injectedRunner;
    } else {
      _therionRunner = MPTherionRunner(
        thConfigFilePath: widget.thConfigFilePath,
        onError: (error, stackTrace) {
          mpLocator.mpLog.e(
            'Failed to run Therion',
            error: error,
            stackTrace: stackTrace,
          );
        },
      );
    }

    _outputSubscription = _therionRunner.outputStream.listen(_appendOutput);

    unawaited(_startTherionRun());
  }

  bool _isRunTargetingLoadedProject() {
    final String canonicalRunConfigPath = THProjectPathResolver.canonicalize(
      p.absolute(widget.thConfigFilePath),
    );

    return canonicalRunConfigPath ==
        mpLocator.thProjectController.rootConfigPath;
  }

  Future<void> _onTherionRunFinished() async {
    if (_hasAppendedPostRunOutput) {
      return;
    }

    _hasAppendedPostRunOutput = true;

    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final DateTime endTime = DateTime.now();
    final DateTime? startTime = _startTime;

    final List<String> therionOutputLines = List<String>.from(
      _therionRunner.outputLinesNotifier.value,
    );

    final List<String> therionLogLines = await _readTherionLogLines(
      appLocalizations,
    );

    if (_isRunTargetingLoadedProject()) {
      mpLocator.thProjectController.applyTherionRunDiagnostics(
        parseTherionRunDiagnostics(
          outputLines: therionOutputLines,
          logLines: therionLogLines,
          workingDirectory: p.dirname(p.absolute(widget.thConfigFilePath)),
        ),
      );
    }

    final String? formattedStartTime = startTime != null
        ? _formatTimeOfDay(startTime)
        : null;
    final String formattedEndTime = _formatTimeOfDay(endTime);

    final List<String> therionOutputWithStartTime = <String>[];

    if (formattedStartTime != null) {
      therionOutputWithStartTime.add(
        appLocalizations.mapiahTherionRunStartTime(formattedStartTime),
      );
    }

    therionOutputWithStartTime.addAll(therionOutputLines);

    final List<String> postRunOutputLines = <String>[];
    postRunOutputLines.addAll(
      _buildSectionLines(
        beginHeader: appLocalizations.mapiahTherionRunTherionOutputBegin,
        endHeader: appLocalizations.mapiahTherionRunTherionOutputEnd,
        contentLines: therionOutputWithStartTime,
      ),
    );
    postRunOutputLines.addAll(
      _buildSectionLines(
        beginHeader: appLocalizations.mapiahTherionRunTherionLogBegin,
        endHeader: appLocalizations.mapiahTherionRunTherionLogEnd,
        contentLines: therionLogLines,
      ),
    );

    postRunOutputLines.add(
      appLocalizations.mapiahTherionRunEndTime(formattedEndTime),
    );

    _therionRunner.outputLinesNotifier.value = <String>[];
    _therionRunner.issuesNotifier.value = <MPTherionIssue>[];
    _therionRunner.appendOutputLines(postRunOutputLines);

    _syncElapsedWithNow();

    await _detectGeneratedFiles();
  }

  Future<void> _detectGeneratedFiles() async {
    final DateTime? startTime = _startTime;

    if (startTime == null) {
      return;
    }

    List<String> generatedFiles;

    try {
      generatedFiles = await MPTherionGeneratedFilesAux.detect(
        thConfigFilePath: widget.thConfigFilePath,
        since: startTime,
      );
    } on Object catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Failed to find the files Therion generated',
        error: error,
        stackTrace: stackTrace,
      );
      generatedFiles = const <String>[];
    }

    if (mounted) {
      _generatedFilesNotifier.value = generatedFiles;
    }
  }

  bool get _canOpenGeneratedFiles =>
      !_therionRunner.isRunningNotifier.value &&
      _generatedFilesNotifier.value.isNotEmpty;

  Future<void> _openGeneratedFiles() async {
    final List<String> files = List<String>.of(_generatedFilesNotifier.value);

    if (files.isEmpty) {
      return;
    }

    if (files.length > mpTherionGeneratedFilesConfirmThreshold) {
      final bool confirmed = await _confirmOpenGeneratedFiles(files);

      if (!confirmed) {
        return;
      }
    }

    final MPGeneratedFileOpener opener =
        widget.fileOpener ?? MPUrlLauncher.openFile;
    final List<String> failedFileNames = <String>[];

    for (final String file in files) {
      bool opened;

      try {
        opened = await opener(file);
      } on Object catch (error, stackTrace) {
        mpLocator.mpLog.e(
          'Failed to open generated file $file',
          error: error,
          stackTrace: stackTrace,
        );
        opened = false;
      }

      if (!opened) {
        failedFileNames.add(p.basename(file));
      }
    }

    if (failedFileNames.isNotEmpty && mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            mpLocator.appLocalizations.mapiahTherionRunOpenGeneratedFilesFailed(
              failedFileNames.join(mpGeneratedFileNamesSeparator),
            ),
          ),
        ),
      );
    }
  }

  Future<bool> _confirmOpenGeneratedFiles(List<String> files) async {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => MPDialogKeysWidget(
        child: AlertDialog(
          title: Text(
            appLocalizations.mapiahTherionRunOpenGeneratedFilesConfirmTitle(
              files.length,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  appLocalizations
                      .mapiahTherionRunOpenGeneratedFilesConfirmMessage,
                ),
                for (final String file in files) SelectableText(file),
              ],
            ),
          ),
          actions: <Widget>[
            MPDialogButtonsWidget(
              buttons: <MPDialogButton>[
                MPDialogButton(
                  key: const ValueKey<String>(
                    'MPRunTherionOpenGeneratedFilesCancel',
                  ),
                  label: appLocalizations.mpButtonCancel,
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  role: MPDialogButtonRole.cancel,
                ),
                MPDialogButton(
                  key: const ValueKey<String>(
                    'MPRunTherionOpenGeneratedFilesConfirm',
                  ),
                  label: appLocalizations
                      .mapiahTherionRunOpenGeneratedFilesConfirmButton,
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

  List<String> _buildSectionLines({
    required String beginHeader,
    required String endHeader,
    required List<String> contentLines,
  }) {
    final List<String> sectionLines = <String>[];

    sectionLines.add(
      '$mpTherionOutputSectionDelimiter $beginHeader '
      '$mpTherionOutputSectionDelimiter',
    );
    sectionLines.addAll(contentLines);
    sectionLines.add(
      '$mpTherionOutputSectionDelimiter $endHeader '
      '$mpTherionOutputSectionDelimiter',
    );

    return sectionLines;
  }

  Future<List<String>> _readTherionLogLines(
    AppLocalizations appLocalizations,
  ) async {
    final DateTime? startTime = _startTime;

    if (startTime == null) {
      return <String>[appLocalizations.mapiahTherionRunNoTherionOutputFound];
    }

    final String thConfigDirectoryPath = p.dirname(widget.thConfigFilePath);
    final String therionLogFilePath = p.join(
      thConfigDirectoryPath,
      mpTherionLogFileName,
    );
    final File therionLogFile = File(therionLogFilePath);
    final bool therionLogFileExists = await therionLogFile.exists();

    if (!therionLogFileExists) {
      return <String>[appLocalizations.mapiahTherionRunNoTherionOutputFound];
    }

    final DateTime therionLogLastModified = await therionLogFile.lastModified();
    final bool therionLogIsNewerThanStartTime = therionLogLastModified.isAfter(
      startTime,
    );

    if (!therionLogIsNewerThanStartTime) {
      return <String>[appLocalizations.mapiahTherionRunNoTherionOutputFound];
    }

    final List<String> decodingAttemptLines = <String>[];
    final Encoding? cp1252Encoding = Charset.getByName('cp1252');

    if (MPPlatform.isWindows && (cp1252Encoding == null)) {
      decodingAttemptLines.add(
        'Mapiah: cp1252 decoder unavailable on Windows; skipping cp1252 '
        'fallback.',
      );
    }

    final List<({String name, Encoding encoding})> logEncodings =
        <({String name, Encoding encoding})>[
          (name: 'utf8', encoding: utf8),
          if (cp1252Encoding != null)
            (name: 'cp1252', encoding: cp1252Encoding),
          (name: 'latin1', encoding: latin1),
        ];

    try {
      final List<int> therionLogFileBytes = await therionLogFile.readAsBytes();

      for (final ({String name, Encoding encoding}) logEncoding
          in logEncodings) {
        try {
          final String decodedLog = logEncoding.encoding.decode(
            therionLogFileBytes,
          );
          final List<String> therionLogLines = const LineSplitter().convert(
            decodedLog,
          );
          final String decodingSuccessLine =
              'Mapiah: successfully decoded Therion log with '
              '${logEncoding.name}.';

          return <String>[
            ...decodingAttemptLines,
            decodingSuccessLine,
            ...therionLogLines,
          ];
        } on FormatException catch (error, stackTrace) {
          final String decodingErrorLine =
              'Mapiah: failed to decode Therion log with '
              '${logEncoding.name}: $error';
          decodingAttemptLines.add(decodingErrorLine);

          mpLocator.mpLog.e(
            'Failed to decode Therion log file with ${logEncoding.name}',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }

      return <String>[
        ...decodingAttemptLines,
        appLocalizations.mapiahTherionRunNoTherionOutputFound,
      ];
    } on FileSystemException catch (error, stackTrace) {
      mpLocator.mpLog.e(
        'Failed to read Therion log file',
        error: error,
        stackTrace: stackTrace,
      );

      return <String>[
        ...decodingAttemptLines,
        'Mapiah: failed to read Therion log file: $error',
        appLocalizations.mapiahTherionRunNoTherionOutputFound,
      ];
    }
  }

  void _updateStartTime(DateTime baseTime) {
    _startTime = baseTime.subtract(mpTherionLogOlderLimitDuration);
  }

  void _startElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _syncElapsedWithNow();
    });
  }

  void _stopElapsedTimer() {
    _elapsedTimer?.cancel();
    _elapsedTimer = null;
    _syncElapsedWithNow();
  }

  void _syncElapsedWithNow() {
    final DateTime? startTime = _startTime;

    if (startTime != null) {
      _elapsedNotifier.value = DateTime.now().difference(startTime);
    }
  }

  Future<void> _startTherionRun() async {
    // Clear stale diagnostics at the start of both the initial run and every
    // in-dialog rerun. A run targeting another project must not disturb the
    // loaded project's diagnostics.
    if (_isRunTargetingLoadedProject()) {
      mpLocator.thProjectController.applyTherionRunDiagnostics(
        const <THProjectParseError>[],
      );
    }

    _generatedFilesNotifier.value = const <String>[];
    _startElapsedTimer();
    await _therionRunner.start();
    _stopElapsedTimer();

    if (_isProcessingPostRun || _hasAppendedPostRunOutput) {
      return;
    }

    if (mounted) {
      setState(() {
        _isProcessingPostRun = true;
      });
    } else {
      _isProcessingPostRun = true;
    }

    await _onTherionRunFinished();

    if (mounted) {
      setState(() {
        _isProcessingPostRun = false;
      });
    } else {
      _isProcessingPostRun = false;
    }
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _elapsedNotifier.dispose();
    _generatedFilesNotifier.dispose();
    _runParametersController.dispose();
    _outputSubscription?.cancel();

    _therionRunner.dispose();
    _scrollController.dispose();

    super.dispose();
  }

  void _appendOutput(String text) {
    if (text.isEmpty || !mounted) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  void _rerunTherion() {
    _updateStartTime(DateTime.now());
    _therionRunner.outputLinesNotifier.value = <String>[];
    _therionRunner.issuesNotifier.value = <MPTherionIssue>[];
    _hasAppendedPostRunOutput = false;
    _isProcessingPostRun = false;
    _elapsedNotifier.value = Duration.zero;
    unawaited(_startTherionRun());
  }

  void _closeDialog() {
    _therionRunner.stop();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations appLocalizations = mpLocator.appLocalizations;
    final ThemeData theme = Theme.of(context);
    final String thConfigFileName = p.basename(widget.thConfigFilePath);

    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        ...MPShortcut.runTherion.intentsTo(const _RerunTherionIntent()),
        ...MPShortcut.openGeneratedFiles.intentsTo(
          const _OpenGeneratedFilesIntent(),
        ),
        ...MPShortcut.close.intentsTo(const ActivateIntent()),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _RerunTherionIntent: CallbackAction<_RerunTherionIntent>(
            onInvoke: (_RerunTherionIntent intent) {
              if (!_therionRunner.isRunningNotifier.value) {
                _rerunTherion();
              }

              return null;
            },
          ),
          _OpenGeneratedFilesIntent: CallbackAction<_OpenGeneratedFilesIntent>(
            onInvoke: (_OpenGeneratedFilesIntent intent) {
              if (_canOpenGeneratedFiles) {
                unawaited(_openGeneratedFiles());
              }

              return null;
            },
          ),
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (ActivateIntent intent) {
              _closeDialog();

              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: AlertDialog(
            contentPadding: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(appLocalizations.mapiahTherionRunDialogTitle),
                Text(
                  appLocalizations.mapiahTherionRunTHConfigFileLabel(
                    thConfigFileName,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
            content: SizedBox(
              width: mpTherionRunDialogWidth,
              height: mpTherionRunDialogHeight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: mpTherionRunDialogContentPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ValueListenableBuilder<bool>(
                            valueListenable: _therionRunner.isRunningNotifier,
                            builder: (BuildContext context, bool isRunning, Widget? child) {
                              return ValueListenableBuilder<MPTherionRunStatus>(
                                valueListenable: _therionRunner.statusNotifier,
                                builder:
                                    (
                                      BuildContext context,
                                      MPTherionRunStatus runStatus,
                                      Widget? child,
                                    ) {
                                      final MPTherionRunStatus displayStatus =
                                          isRunning
                                          ? MPTherionRunStatus.running
                                          : runStatus;
                                      final String statusText = _statusText(
                                        appLocalizations,
                                        displayStatus,
                                      );
                                      final Color statusBackgroundColor =
                                          _statusBackgroundColor(displayStatus);

                                      return Row(
                                        children: [
                                          Text(
                                            appLocalizations
                                                .mapiahTherionRunStatusLabel,
                                          ),
                                          const SizedBox(
                                            width: mpTherionRunDialogSpacing,
                                          ),
                                          Container(
                                            constraints: const BoxConstraints(
                                              minWidth:
                                                  mpTherionRunStatusBoxMinWidth,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical:
                                                  mpSettingsPageFieldSpacing,
                                              horizontal:
                                                  mpSettingsPageCardPadding,
                                            ),
                                            decoration: BoxDecoration(
                                              color: statusBackgroundColor,
                                              border: Border.all(
                                                color:
                                                    theme.colorScheme.outline,
                                                width:
                                                    mpTherionRunOutputBorderWidth,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    mpDefaultButtonRadius,
                                                  ),
                                            ),
                                            child: Text(statusText),
                                          ),
                                        ],
                                      );
                                    },
                              );
                            },
                          ),
                          const SizedBox(height: mpTherionRunDialogSpacing),
                          Text(
                            appLocalizations.mapiahTherionRunParametersLabel,
                          ),
                          const SizedBox(height: mpSettingsPageFieldSpacing),
                          TextField(
                            controller: _runParametersController,
                            decoration: const InputDecoration(
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (String value) {
                              mpLocator.mpSettingsController.setString(
                                MPSettingID.Therion_RunParameters,
                                value,
                              );
                            },
                          ),
                          const SizedBox(height: mpTherionRunDialogSpacing),
                          if (_brokenTH2FilePaths.isNotEmpty) ...<Widget>[
                            _buildBrokenFilesWarning(appLocalizations, theme),
                            const SizedBox(height: mpTherionRunDialogSpacing),
                          ],
                          Text(appLocalizations.mapiahTherionRunOutputLabel),
                          const SizedBox(height: mpSettingsPageFieldSpacing),
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(
                                mpSettingsPageCardPadding,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: theme.colorScheme.outline,
                                  width: mpTherionRunOutputBorderWidth,
                                ),
                                borderRadius: BorderRadius.circular(
                                  mpDefaultButtonRadius,
                                ),
                              ),
                              child: ValueListenableBuilder<List<String>>(
                                valueListenable:
                                    _therionRunner.outputLinesNotifier,
                                builder:
                                    (
                                      BuildContext context,
                                      List<String> outputLines,
                                      Widget? child,
                                    ) {
                                      final TextSpan outputTextSpan =
                                          _buildOutputTextSpan(
                                            outputLines: outputLines,
                                            baseStyle:
                                                theme.textTheme.bodyMedium,
                                          );

                                      return SingleChildScrollView(
                                        controller: _scrollController,
                                        child: SelectionArea(
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Text.rich(
                                              outputTextSpan,
                                              textAlign: TextAlign.left,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                              ),
                            ),
                          ),
                          const SizedBox(height: mpTherionRunDialogSpacing),
                          ValueListenableBuilder<Duration>(
                            valueListenable: _elapsedNotifier,
                            builder:
                                (
                                  BuildContext context,
                                  Duration elapsed,
                                  Widget? child,
                                ) {
                                  return Text(
                                    appLocalizations
                                        .mapiahTherionRunElapsedLabel(
                                          _formatDuration(elapsed),
                                        ),
                                  );
                                },
                          ),
                          const SizedBox(height: mpTherionRunDialogSpacing),
                          ValueListenableBuilder<List<MPTherionIssue>>(
                            valueListenable: _therionRunner.issuesNotifier,
                            builder:
                                (
                                  BuildContext context,
                                  List<MPTherionIssue> issues,
                                  Widget? child,
                                ) {
                                  if (issues.isEmpty) {
                                    return const SizedBox.shrink();
                                  }

                                  return SizedBox(
                                    height: mpTherionRunIssuesListHeight,
                                    child: ListView.builder(
                                      itemCount: issues.length,
                                      itemBuilder: (BuildContext context, int index) {
                                        final MPTherionIssue issue =
                                            issues[index];
                                        final bool isError =
                                            issue.kind ==
                                            MPTherionIssueKind.error;
                                        final String issuePrefix = isError
                                            ? appLocalizations
                                                  .mapiahTherionRunStatusError
                                            : appLocalizations
                                                  .mapiahTherionRunStatusWarning;
                                        final Color issueColor = isError
                                            ? mpTherionRunOutputErrorColor
                                            : mpTherionRunOutputWarningColor;

                                        return InkWell(
                                          onTap: () =>
                                              _jumpToLine(issue.lineIndex),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical:
                                                  mpSettingsPageFieldSpacing,
                                            ),
                                            child: Text(
                                              '$issuePrefix: ${issue.lineText}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(color: issueColor),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                          ),
                        ],
                      ),
                    ),
                  ),
                  MPDialogBottomWidget(
                    child: Row(
                      children: [
                        MPHelpButtonWidget(
                          context,
                          mpHelpPageRunTherion,
                          appLocalizations.mapiahRunTherionHelpDialogTitle,
                        ),
                        Expanded(
                          child: Wrap(
                            alignment: WrapAlignment.end,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: mpButtonSpace,
                            runSpacing: mpButtonSpace,
                            children: <Widget>[
                              ListenableBuilder(
                                listenable: Listenable.merge(<Listenable>[
                                  _therionRunner.isRunningNotifier,
                                  _generatedFilesNotifier,
                                ]),
                                builder: (BuildContext context, Widget? child) {
                                  final List<String> generatedFiles =
                                      _generatedFilesNotifier.value;
                                  final bool canOpen = _canOpenGeneratedFiles;
                                  final String tooltip = canOpen
                                      ? MPShortcut.openGeneratedFiles.tooltip(
                                          appLocalizations
                                              .mapiahTherionRunOpenGeneratedFilesButtonTooltip(
                                                generatedFiles
                                                    .map(p.basename)
                                                    .join(
                                                      mpGeneratedFileNamesSeparator,
                                                    ),
                                              ),
                                        )
                                      : appLocalizations
                                            .mapiahTherionRunNoGeneratedFilesTooltip;

                                  return Tooltip(
                                    message: tooltip,
                                    child: ElevatedButton(
                                      key: const ValueKey<String>(
                                        'MPRunTherionOpenGeneratedFilesButton',
                                      ),
                                      onPressed: canOpen
                                          ? () =>
                                                unawaited(_openGeneratedFiles())
                                          : null,
                                      child: Text(
                                        appLocalizations
                                            .mapiahTherionRunOpenGeneratedFilesButtonLabel,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              ValueListenableBuilder<bool>(
                                valueListenable:
                                    _therionRunner.isRunningNotifier,
                                builder:
                                    (
                                      BuildContext context,
                                      bool isRunning,
                                      Widget? child,
                                    ) {
                                      return Tooltip(
                                        message: MPShortcut.runTherion.tooltip(
                                          appLocalizations
                                              .mapiahRunTherionButtonTooltip,
                                        ),
                                        child: ElevatedButton(
                                          onPressed: isRunning
                                              ? null
                                              : _rerunTherion,
                                          child: Text(
                                            appLocalizations
                                                .mapiahRunTherionButtonLabel,
                                          ),
                                        ),
                                      );
                                    },
                              ),
                              Tooltip(
                                message: MPShortcut.close.tooltip(
                                  appLocalizations
                                      .mapiahTherionRunCloseButtonTooltip,
                                ),
                                child: ElevatedButton(
                                  onPressed: _closeDialog,
                                  child: Text(appLocalizations.buttonClose),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _jumpToLine(int lineIndex) {
    final bool hasScrollClients = _scrollController.hasClients;
    final List<String> outputLines = _therionRunner.outputLinesNotifier.value;
    final int lineCount = outputLines.length;
    final bool hasEnoughLinesToScroll = lineCount > 1;

    if (!hasScrollClients || !hasEnoughLinesToScroll) {
      return;
    }

    final int lastLineIndex = lineCount - 1;
    final int clampedLineIndex = lineIndex.clamp(0, lastLineIndex);
    final double maxScrollExtent = _scrollController.position.maxScrollExtent;
    final double lineProgress = clampedLineIndex / lastLineIndex;
    final double targetOffset = (lineProgress * maxScrollExtent).clamp(
      0.0,
      maxScrollExtent,
    );

    _scrollController.animateTo(
      targetOffset,
      duration: mpTherionRunScrollAnimationDuration,
      curve: mpTherionRunScrollAnimationCurve,
    );
  }

  /// A bounded warning listing [_brokenTH2FilePaths] as selectable plain
  /// text; the list scrolls when it does not fit.
  Widget _buildBrokenFilesWarning(
    AppLocalizations appLocalizations,
    ThemeData theme,
  ) {
    return Container(
      key: const ValueKey<String>('MPRunTherionDialogBrokenFilesWarning'),
      width: double.infinity,
      constraints: const BoxConstraints(
        maxHeight: mpTherionRunBrokenFilesWarningMaxHeight,
      ),
      padding: const EdgeInsets.all(mpSettingsPageFieldSpacing),
      decoration: BoxDecoration(
        border: Border.all(
          color: mpTherionRunOutputWarningColor,
          width: mpTherionRunOutputBorderWidth,
        ),
        borderRadius: BorderRadius.circular(mpDefaultButtonRadius),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.warning_amber_outlined,
                color: mpTherionRunOutputWarningColor,
              ),
              const SizedBox(width: mpSettingsPageFieldSpacing),
              Expanded(
                child: Text(
                  appLocalizations.mapiahTherionRunBrokenFilesWarning(
                    _brokenTH2FilePaths.length,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: mpSettingsPageFieldSpacing),
          Flexible(
            child: SingleChildScrollView(
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    for (final String path in _brokenTH2FilePaths)
                      Text(
                        _unsavedFixTH2FilePaths.contains(path)
                            ? appLocalizations
                                  .mapiahTherionRunBrokenFileUnsavedFix(path)
                            : path,
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextSpan _buildOutputTextSpan({
    required List<String> outputLines,
    required TextStyle? baseStyle,
  }) {
    final List<TextSpan> outputSpans = <TextSpan>[];
    final int outputLineCount = outputLines.length;

    bool isInsideLoopErrorsSection = false;
    bool isInsideMetaPostSection = false;

    for (int lineIndex = 0; lineIndex < outputLineCount; lineIndex++) {
      final String outputLineText = outputLines[lineIndex];

      // MetaPost's errors are shown as warnings, as MPTherionRunner reports
      // them.
      if (MPTherionRunner.isMetaPostSectionHeaderLine(outputLineText)) {
        isInsideMetaPostSection = true;
      }

      final bool isErrorReportedAsWarning =
          isInsideMetaPostSection &&
          MPTherionRunner.isMetaPostErrorReportedAsWarning(outputLineText);

      if (MPTherionRunner.isMetaPostSectionFooterLine(outputLineText)) {
        isInsideMetaPostSection = false;
      }

      // Track loop errors section boundaries
      final bool isLoopErrorsHeader = RegExp(
        r'#.*loop errors.*#',
        caseSensitive: false,
      ).hasMatch(outputLineText);
      final bool isLoopErrorsFooter = RegExp(
        r'#.*end of loop errors.*#',
        caseSensitive: false,
      ).hasMatch(outputLineText);
      final bool shouldSkipHighlight =
          isLoopErrorsHeader || isLoopErrorsFooter || isInsideLoopErrorsSection;
      final List<TextSpan> highlightedLineSpans = _buildHighlightedSpans(
        outputLineText,
        skipHighlight: shouldSkipHighlight,
        isErrorReportedAsWarning: isErrorReportedAsWarning,
      );

      outputSpans.addAll(highlightedLineSpans);

      if (isLoopErrorsHeader) {
        isInsideLoopErrorsSection = true;
      }

      if (isLoopErrorsFooter) {
        isInsideLoopErrorsSection = false;
      }

      final bool isLastOutputLine = lineIndex == outputLineCount - 1;

      if (!isLastOutputLine) {
        outputSpans.add(const TextSpan(text: mpUnixLineBreak));
      }
    }

    return TextSpan(style: baseStyle, children: outputSpans);
  }

  String _statusText(
    AppLocalizations appLocalizations,
    MPTherionRunStatus status,
  ) {
    switch (status) {
      case MPTherionRunStatus.running:
        return appLocalizations.mapiahTherionRunStatusRunning;
      case MPTherionRunStatus.ok:
        return appLocalizations.mapiahTherionRunStatusOk;
      case MPTherionRunStatus.warning:
        return appLocalizations.mapiahTherionRunStatusWarning;
      case MPTherionRunStatus.error:
        return appLocalizations.mapiahTherionRunStatusError;
    }
  }

  Color _statusBackgroundColor(MPTherionRunStatus status) {
    switch (status) {
      case MPTherionRunStatus.running:
        return mpTherionRunStatusBackgroundRunningColor;
      case MPTherionRunStatus.ok:
        return mpTherionRunStatusBackgroundOkColor;
      case MPTherionRunStatus.warning:
        return mpTherionRunStatusBackgroundWarningColor;
      case MPTherionRunStatus.error:
        return mpTherionRunStatusBackgroundErrorColor;
    }
  }

  List<TextSpan> _buildHighlightedSpans(
    String lineText, {
    bool skipHighlight = false,
    bool isErrorReportedAsWarning = false,
  }) {
    // Skip highlighting for loop error section lines or when explicitly requested
    if (skipHighlight) {
      return <TextSpan>[TextSpan(text: lineText)];
    }

    final bool isAverageLoopError = RegExp(
      r'average loop error',
      caseSensitive: false,
    ).hasMatch(lineText);

    if (isAverageLoopError) {
      return <TextSpan>[TextSpan(text: lineText)];
    }

    final RegExp keywordRegex = RegExp(
      '($mpTherionWarningWord|$mpTherionErrorWord)',
      caseSensitive: false,
    );
    final List<TextSpan> spans = <TextSpan>[];
    int currentIndex = 0;

    for (final RegExpMatch match in keywordRegex.allMatches(lineText)) {
      if (match.start > currentIndex) {
        final String plainChunk = lineText.substring(currentIndex, match.start);
        spans.add(TextSpan(text: plainChunk));
      }

      final String matchedText = match.group(0) ?? '';
      final String loweredText = matchedText.toLowerCase();
      final bool isError =
          (loweredText == mpTherionErrorWord) && !isErrorReportedAsWarning;
      final Color keywordColor = isError
          ? mpTherionRunOutputErrorColor
          : mpTherionRunOutputWarningColor;

      spans.add(
        TextSpan(
          text: matchedText,
          style: TextStyle(color: keywordColor, fontWeight: FontWeight.bold),
        ),
      );

      currentIndex = match.end;
    }

    if (currentIndex < lineText.length) {
      final String trailingChunk = lineText.substring(currentIndex);

      spans.add(TextSpan(text: trailingChunk));
    }

    return spans;
  }

  String _formatDuration(Duration d) {
    final int hours = d.inHours;
    final int minutes = d.inMinutes.remainder(60);
    final double totalSeconds = d.inMilliseconds / 1000.0;
    final double seconds = totalSeconds - (hours * 3600) - (minutes * 60);

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    String secondsWithTenth() {
      final String s = seconds.toStringAsFixed(1);
      // Ensure two-digit integer part for seconds (e.g. 09.3)
      if (seconds < 10) {
        return '0$s';
      }
      return s;
    }

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${secondsWithTenth()}';
    } else if (minutes > 0) {
      return '${twoDigits(minutes)}:${secondsWithTenth()}';
    }

    return secondsWithTenth();
  }

  String _formatTimeOfDay(DateTime time) {
    final int hours = time.hour;
    final int minutes = time.minute;
    final double secondsWithFraction =
        time.second + (time.millisecond / 1000.0);

    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final String hoursText = twoDigits(hours);
    final String minutesText = twoDigits(minutes);

    final String rawSeconds = secondsWithFraction.toStringAsFixed(1);
    final bool hasSingleDigitSeconds = secondsWithFraction < 10.0;
    final String secondsText = hasSingleDigitSeconds
        ? '0$rawSeconds'
        : rawSeconds;

    return '$hoursText:$minutesText:$secondsText';
  }
}
