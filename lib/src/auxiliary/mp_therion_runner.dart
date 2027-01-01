// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_flatpak_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_linux_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_macos_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_platform_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_therion_cache.dart';
import 'package:mapiah/src/auxiliary/mp_windows_therion_runner.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

typedef MPTherionRunnerErrorCallback = void Function(
  Object error,
  StackTrace stackTrace,
);

enum MPTherionRunStatus { running, ok, warning, error }

enum MPTherionIssueKind { warning, error }

class MPTherionIssue {
  final MPTherionIssueKind kind;
  final int lineIndex;
  final String lineText;

  const MPTherionIssue({
    required this.kind,
    required this.lineIndex,
    required this.lineText,
  });
}

/// A Therion executable that starts but fails its availability check:
/// `therion --version` exits with an error, for example because a shared
/// library it was built with is missing.
class MPTherionRunFailure {
  final String executable;
  final int exitCode;

  /// What Therion wrote to stderr and stdout, trimmed.
  final String output;

  const MPTherionRunFailure({
    required this.executable,
    required this.exitCode,
    required this.output,
  });

  @override
  bool operator ==(Object other) {
    return (other is MPTherionRunFailure) &&
        (other.executable == executable) &&
        (other.exitCode == exitCode) &&
        (other.output == output);
  }

  @override
  int get hashCode => Object.hash(executable, exitCode, output);
}

/// The result of [MPTherionRunner.checkTherionAvailability]. When Therion
/// isn't available, [failure] tells a Therion that fails to run from one that
/// wasn't found, which leaves it null.
class MPTherionAvailability {
  final bool isAvailable;
  final MPTherionRunFailure? failure;

  const MPTherionAvailability.available() : isAvailable = true, failure = null;

  const MPTherionAvailability.unavailable({this.failure}) : isAvailable = false;
}

class MPTherionRunner {
  /// The configuration file as given to Therion, which runs in its
  /// directory: its name. Therion puts the directory of the file it was
  /// given in front of every `input` path of it, absolute ones too, so
  /// `therion thconfig` run in the project's directory, the usual way, reads
  /// an absolute `input` of the configuration file as written, and the whole
  /// path wouldn't. In a Flatpak too: `flatpak-spawn --directory` runs
  /// Therion on the host in that directory.
  static String therionFileArgument({required String thConfigFilePath}) {
    return p.basename(thConfigFilePath);
  }

  static void clearSearchedTherionExecutablePathCache() {
    MPTherionCache.clearSearchedTherionExecutablePathCache();
  }

  /// Checks whether a viable Therion executable is available.
  ///
  /// See [checkTherionAvailability].
  static Future<bool> isTherionAvailable() async {
    return (await checkTherionAvailability()).isAvailable;
  }

  /// Checks whether a viable Therion executable is available, and when it
  /// isn't, whether one was found that fails to run.
  ///
  /// The check prefers a cached path from a previous successful check (via
  /// `MPTherionCache`), then checks the user-configured setting (via
  /// `mpLocator`), and finally attempts an automatic probe (default executable
  /// name / platform probes). Results are cached for the process lifetime; call
  /// `clearSearchedTherionExecutablePathCache()` to force a re-check.
  ///
  /// An executable that can't be started counts as not found. One that starts
  /// but whose `--version` exits with an error is a [MPTherionRunFailure]; the
  /// configured executable's failure is the one reported when both fail.
  static Future<MPTherionAvailability> checkTherionAvailability() async {
    final String? cached = MPTherionCache.cachedSearchedTherionExecutablePath;

    if ((cached != null) && cached.isNotEmpty) {
      return const MPTherionAvailability.available();
    }

    // A clear while this check runs makes its result out of date: then it
    // doesn't cache it.
    final int generation = MPTherionCache.generation;
    MPTherionRunFailure? firstFailure;

    Future<bool> validateExecutable(String executable) async {
      try {
        final ProcessResult result;

        // Inside a Flatpak sandbox the host filesystem is not directly
        // accessible, so any executable on the host (including therion) must
        // be launched via `flatpak-spawn --host`.
        if (mpIsFlatpak) {
          result = await Process.run(mpFlatpakSpawnExecutableName, <String>[
            mpFlatpakSpawnHostArgument,
            executable,
            mpTherionVersionArgument,
          ]);
        } else {
          result = await Process.run(executable, <String>[
            mpTherionVersionArgument,
          ]);
        }

        final bool success = result.exitCode == mpProcessExitCodeSuccess;
        if (success) {
          MPTherionCache.cacheSearchedTherionExecutablePath(
            executable,
            generation: generation,
          );
        } else {
          firstFailure ??= MPTherionRunFailure(
            executable: executable,
            exitCode: result.exitCode,
            output: <String>[
              result.stderr.toString().trim(),
              result.stdout.toString().trim(),
            ].where((String text) => text.isNotEmpty).join('\n'),
          );
        }

        return success;
      } on Object {
        // The executable couldn't be started: not found.
        return false;
      }
    }

    final String configured =
        MPPlatformTherionRunner.getUserDefinedTherionExecutablePath();

    if (configured.isNotEmpty) {
      final bool configuredOk = await validateExecutable(configured);

      if (configuredOk) {
        return const MPTherionAvailability.available();
      }
    }

    // Automatic probe: delegate to the platform-specific runner so that the
    // full search strategy (registry lookup on Windows, filesystem scan on
    // macOS, PATH-based default on Linux/other) is encapsulated in each
    // subclass rather than hardcoded here.
    final String candidate;

    if (MPPlatform.isWindows) {
      candidate = MPWindowsTherionRunner.probeForTherionExecutablePath();
    } else if (MPPlatform.isMacOS) {
      candidate = MPMacOSTherionRunner.probeForTherionExecutablePath();
    } else if (mpIsFlatpak) {
      candidate = MPFlatpakTherionRunner.probeForTherionExecutablePath();
    } else {
      candidate = MPLinuxTherionRunner.probeForTherionExecutablePath();
    }

    if (await validateExecutable(candidate)) {
      return const MPTherionAvailability.available();
    }

    return MPTherionAvailability.unavailable(failure: firstFailure);
  }

  final String therionExecutablePath;
  final String thConfigFilePath;
  final MPTherionRunnerErrorCallback? onError;
  final MPLocator mpLocator = MPLocator();

  final StreamController<String> _outputController =
      StreamController<String>.broadcast();

  static int _runningCount = 0;

  /// Whether Therion is running from any window, and so reading the files of
  /// a project.
  static bool get isAnyRunning => _runningCount > 0;

  @visibleForTesting
  static set runningCountForTesting(int count) => _runningCount = count;

  final ValueNotifier<bool> isRunningNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<MPTherionRunStatus> statusNotifier =
      ValueNotifier<MPTherionRunStatus>(MPTherionRunStatus.ok);
  final ValueNotifier<List<String>> outputLinesNotifier =
      ValueNotifier<List<String>>(<String>[]);
  final ValueNotifier<List<MPTherionIssue>> issuesNotifier =
      ValueNotifier<List<MPTherionIssue>>(<MPTherionIssue>[]);

  Process? _process;
  StreamSubscription<String>? _stdoutSubscription;
  StreamSubscription<String>? _stderrSubscription;
  String _pendingLine = '';
  bool _isInsideLoopErrorsSection = false;
  bool _isInsideMetaPostSection = false;
  int _runAttemptCount = 0;

  static final RegExp _warningRegex = RegExp(
    '\\b$mpTherionWarningWord\\b\\s*(?::|--)',
    caseSensitive: false,
  );
  static final RegExp _errorRegex = RegExp(
    '\\b$mpTherionErrorWord\\b\\s*(?::|--)',
    caseSensitive: false,
  );

  /// Therion runs MetaPost to draw the maps, and MetaPost writes its own
  /// output, from this first line to [_metaPostSectionFooterRegex]'s, among
  /// Therion's. The macros of Therion's `therion.mp` report problems in it
  /// as `[Error: …]` or `[Warning: …]`, such as `[Error: area borders …
  /// don't intersect in scrap …]`, but Therion doesn't count them: the map is
  /// still produced and xtherion shows the run as OK. Mapiah reports an error
  /// there as a warning (issue #65). When MetaPost itself fails, Therion
  /// writes its own error line, `therion: error -- metapost exit code -- …`,
  /// which is still an error.
  static final RegExp _metaPostSectionHeaderRegex = RegExp(
    r'\bthis is metapost\b',
    caseSensitive: false,
  );
  static final RegExp _metaPostSectionFooterRegex = RegExp(
    r'\btranscript written on\b',
    caseSensitive: false,
  );

  /// Therion's own error marker, `<command>: error -- …`, which stays an error
  /// even inside the MetaPost section.
  static final RegExp _therionOwnErrorRegex = RegExp(
    '\\b$mpTherionErrorWord\\b\\s*--',
    caseSensitive: false,
  );
  static final RegExp _loopErrorsSectionHeaderRegex = RegExp(
    r'#.*loop errors.*#',
    caseSensitive: false,
  );
  static final RegExp _loopErrorsSectionFooterRegex = RegExp(
    r'#.*end of loop errors.*#',
    caseSensitive: false,
  );
  static final RegExp _averageLoopErrorRegex = RegExp(
    r'average loop error',
    caseSensitive: false,
  );

  MPTherionRunner({
    this.therionExecutablePath = 'therion',
    required this.thConfigFilePath,
    this.onError,
  });

  Stream<String> get outputStream => _outputController.stream;

  /// Whether [line] starts MetaPost's output (see
  /// [_metaPostSectionHeaderRegex]).
  static bool isMetaPostSectionHeaderLine(String line) {
    return _metaPostSectionHeaderRegex.hasMatch(line);
  }

  /// Whether [line] ends MetaPost's output.
  static bool isMetaPostSectionFooterLine(String line) {
    return _metaPostSectionFooterRegex.hasMatch(line);
  }

  /// Whether [line], from MetaPost's output, reports an error that Mapiah
  /// shows as a warning: any error but Therion's own `error --` marker.
  static bool isMetaPostErrorReportedAsWarning(String line) {
    return _errorRegex.hasMatch(line) && !_therionOwnErrorRegex.hasMatch(line);
  }

  void appendOutputLines(List<String> lines) {
    if (lines.isEmpty) {
      return;
    }

    final String appendedText =
        '${lines.join(mpUnixLineBreak)}$mpUnixLineBreak';
    _handleOutput(appendedText);
  }

  Future<void> start() async {
    _runAttemptCount++;
    _resetRunParsingState();

    final String workingDirectory = p.dirname(thConfigFilePath);
    final String absoluteThConfigFilePath = p.absolute(thConfigFilePath);
    final String configuredRunParameters = mpLocator.mpSettingsController
        .getStringWithDefault(MPSettingID.Therion_RunParameters)
        .trim();
    final bool isTherionDebugLog1Enabled =
        mpLocator.mpSettingsController.isTherionDebugLog1Enabled;
    final List<String> diagnosticLines = isTherionDebugLog1Enabled
        ? _buildRunDiagnosticLines(
            workingDirectory: workingDirectory,
            absoluteThConfigFilePath: absoluteThConfigFilePath,
            configuredRunParameters: configuredRunParameters,
          )
        : <String>[];

    bool hasExecutionFailure = false;

    _runningCount++;
    isRunningNotifier.value = true;
    statusNotifier.value = MPTherionRunStatus.running;
    mpLocator.mpTelemetryController.recordTherionStarted(thConfigFilePath);

    if (isTherionDebugLog1Enabled) {
      appendOutputLines(diagnosticLines);
      _logRunDiagnostics(diagnosticLines);
    }

    try {
      final MPPlatformTherionRunner platformRunner = _createPlatformRunner();
      final MPTherionExecutionResult executionResult = await platformRunner
          .runCompile(
            therionOptions: mpEmptyString,
            therionFileName: therionFileArgument(
              thConfigFilePath: thConfigFilePath,
            ),
            workingDirectory: workingDirectory,
          );

      hasExecutionFailure = !executionResult.success;

      final String? localizedErrorMessage =
          executionResult.localizedErrorMessage;
      final bool hasLocalizedErrorMessage =
          (localizedErrorMessage != null) && localizedErrorMessage.isNotEmpty;

      if (hasLocalizedErrorMessage) {
        _handleOutput('$localizedErrorMessage\n');
      }
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);
      _handleOutput('$error\n');
      _escalateStatus(MPTherionRunStatus.error);
      hasExecutionFailure = true;
    } finally {
      _runningCount--;
      _flushPendingLine();
      isRunningNotifier.value = false;
      _finalizeRunStatus(hasExecutionFailure: hasExecutionFailure);
      mpLocator.mpTelemetryController.recordTherionStopped();
    }
  }

  void _resetRunParsingState() {
    _pendingLine = '';
    _isInsideLoopErrorsSection = false;
    _isInsideMetaPostSection = false;
  }

  List<String> _buildRunDiagnosticLines({
    required String workingDirectory,
    required String absoluteThConfigFilePath,
    required String configuredRunParameters,
  }) {
    final List<String> diagnosticLines = <String>[
      '$mpTherionRunDebugPrefix attempt=$_runAttemptCount '
          'platform=${MPPlatform.operatingSystem}',
      '$mpTherionRunDebugPrefix thConfigFilePath=$thConfigFilePath',
      '$mpTherionRunDebugPrefix absoluteThConfigFilePath='
          '$absoluteThConfigFilePath',
      '$mpTherionRunDebugPrefix processWorkingDirectory=$workingDirectory',
      '$mpTherionRunDebugPrefix appCurrentDirectory=${Directory.current.path}',
      '$mpTherionRunDebugPrefix configuredTherionExecutablePath='
          '${MPPlatformTherionRunner.getUserDefinedTherionExecutablePath()}',
      '$mpTherionRunDebugPrefix configuredRunParameters='
          '$configuredRunParameters',
    ];

    return diagnosticLines;
  }

  void _logRunDiagnostics(List<String> diagnosticLines) {
    for (final String diagnosticLine in diagnosticLines) {
      mpLocator.mpLog.i(diagnosticLine);
    }
  }

  MPPlatformTherionRunner _createPlatformRunner() {
    final bool isWindowsPlatform = MPPlatform.isWindows;
    final bool isMacOSPlatform = MPPlatform.isMacOS;
    final String configFileExtension = p
        .extension(thConfigFilePath)
        .toLowerCase();
    final bool isTherionConfigFile =
        configFileExtension == mpTherionConfigFileExtension;

    if (isWindowsPlatform && isTherionConfigFile) {
      return MPWindowsTherionRunner(
        mpLocator: mpLocator,
        registryReader: MPDefaultWindowsRegistryReader(),
        shellProbe: _MPTherionRunnerWindowsShellProbe(),
        processRunner: _MPTherionRunnerWindowsProcessRunner(
          onProcessStarted: (Process process) {
            _process = process;
          },
          onOutput: _handleOutput,
          onError: onError,
        ),
      );
    }

    if (isMacOSPlatform && isTherionConfigFile) {
      return MPMacOSTherionRunner(
        mpLocator: mpLocator,
        processRunner: _MPUnixLikeTherionRunnerProcessRunner(
          onProcessStarted: (Process process) {
            _process = process;
          },
          onOutput: _handleOutput,
          onError: onError,
        ),
      );
    }

    // Flatpak packaging: wrap all Therion invocations with flatpak-spawn --host.
    if (mpIsFlatpak) {
      return MPFlatpakTherionRunner(
        mpLocator: mpLocator,
        processRunner: _MPUnixLikeTherionRunnerProcessRunner(
          onProcessStarted: (Process process) {
            _process = process;
          },
          onOutput: _handleOutput,
          onError: onError,
        ),
      );
    }

    // Default: Linux (and other Unix-like platforms).
    return MPLinuxTherionRunner(
      mpLocator: mpLocator,
      processRunner: _MPUnixLikeTherionRunnerProcessRunner(
        onProcessStarted: (Process process) {
          _process = process;
        },
        onOutput: _handleOutput,
        onError: onError,
      ),
    );
  }

  void _finalizeRunStatus({required bool hasExecutionFailure}) {
    if (hasExecutionFailure) {
      statusNotifier.value = MPTherionRunStatus.error;

      return;
    }

    if (statusNotifier.value == MPTherionRunStatus.running) {
      statusNotifier.value = MPTherionRunStatus.ok;
    }
  }

  void stop() {
    if (isRunningNotifier.value) {
      _process?.kill();
    }
  }

  void dispose() {
    _stdoutSubscription?.cancel();
    _stderrSubscription?.cancel();
    stop();
    _outputController.close();
    isRunningNotifier.dispose();
    statusNotifier.dispose();
    outputLinesNotifier.dispose();
    issuesNotifier.dispose();
  }

  void _handleOutput(String text) {
    _emitOutput(text);
    _parseOutput(text);
  }

  void _parseOutput(String text) {
    final String normalizedText = _normalizeOutputLineBreaks(text);
    final String combinedText = '$_pendingLine$normalizedText';
    final List<String> splitLines = combinedText.split(mpUnixLineBreak);

    _pendingLine = splitLines.removeLast();

    for (final String line in splitLines) {
      _registerOutputLine(line);
    }
  }

  String _normalizeOutputLineBreaks(String text) {
    final String normalizedWindowsLineBreakText = text.replaceAll(
      mpWindowsLineBreak,
      mpUnixLineBreak,
    );
    final String normalizedText = normalizedWindowsLineBreakText.replaceAll(
      mpCarriageReturn,
      mpUnixLineBreak,
    );

    return normalizedText;
  }

  void _flushPendingLine() {
    if (_pendingLine.isEmpty) {
      return;
    }

    final String trailingLine = _pendingLine;
    _pendingLine = '';
    _registerOutputLine(trailingLine);
  }

  void _registerOutputLine(String line) {
    final List<String> currentLines = List<String>.from(
      outputLinesNotifier.value,
    );
    final int lineIndex = currentLines.length;

    currentLines.add(line);
    outputLinesNotifier.value = currentLines;

    // Track MetaPost's output, whose errors are reported as warnings.
    if (isMetaPostSectionHeaderLine(line)) {
      _isInsideMetaPostSection = true;
    }

    final bool isInsideMetaPostSection = _isInsideMetaPostSection;

    if (isMetaPostSectionFooterLine(line)) {
      _isInsideMetaPostSection = false;
    }

    // Track loop errors sections to avoid treating loop closure reports as errors
    final bool isLoopErrorsHeader = _loopErrorsSectionHeaderRegex.hasMatch(
      line,
    );
    final bool isLoopErrorsFooter = _loopErrorsSectionFooterRegex.hasMatch(
      line,
    );

    if (isLoopErrorsHeader) {
      _isInsideLoopErrorsSection = true;

      return;
    }

    if (isLoopErrorsFooter) {
      _isInsideLoopErrorsSection = false;

      return;
    }

    // Skip error/warning detection while inside loop errors section
    if (_isInsideLoopErrorsSection) {
      return;
    }

    // Skip error detection for average loop error summary lines
    final bool isAverageLoopError = _averageLoopErrorRegex.hasMatch(line);
    if (isAverageLoopError) {
      return;
    }

    final bool isErrorReportedAsWarning =
        isInsideMetaPostSection && isMetaPostErrorReportedAsWarning(line);
    final bool containsWarning =
        isErrorReportedAsWarning || _warningRegex.hasMatch(line);
    final bool containsError =
        !isErrorReportedAsWarning && _errorRegex.hasMatch(line);

    if (!containsWarning && !containsError) {
      return;
    }

    final List<MPTherionIssue> currentIssues = List<MPTherionIssue>.from(
      issuesNotifier.value,
    );

    if (containsWarning) {
      currentIssues.add(
        MPTherionIssue(
          kind: MPTherionIssueKind.warning,
          lineIndex: lineIndex,
          lineText: line,
        ),
      );
      _escalateStatus(MPTherionRunStatus.warning);
    }

    if (containsError) {
      currentIssues.add(
        MPTherionIssue(
          kind: MPTherionIssueKind.error,
          lineIndex: lineIndex,
          lineText: line,
        ),
      );
      _escalateStatus(MPTherionRunStatus.error);
    }

    issuesNotifier.value = currentIssues;
  }

  void _escalateStatus(MPTherionRunStatus nextStatus) {
    final MPTherionRunStatus currentStatus = statusNotifier.value;

    if (currentStatus == MPTherionRunStatus.error) {
      return;
    }

    if (nextStatus == MPTherionRunStatus.error) {
      statusNotifier.value = MPTherionRunStatus.error;

      return;
    }

    if (currentStatus == MPTherionRunStatus.warning) {
      return;
    }

    if (nextStatus == MPTherionRunStatus.warning) {
      statusNotifier.value = MPTherionRunStatus.warning;
    }
  }

  void _emitOutput(String text) {
    if (text.isEmpty || _outputController.isClosed) {
      return;
    }

    _outputController.add(text);
  }
}

class _MPTherionRunnerWindowsShellProbe implements MPWindowsShellProbe {
  @override
  bool isCmdExeAvailable() {
    final String? systemRootDirectory =
        MPPlatform.environment[mpWindowsSystemRootEnvironmentVariable];
    if (systemRootDirectory == null) {
      return false;
    }

    final String trimmedSystemRootDirectory = systemRootDirectory.trim();
    if (trimmedSystemRootDirectory.isEmpty) {
      return false;
    }

    final String cmdExecutablePath = p.join(
      trimmedSystemRootDirectory,
      mpWindowsSystem32Directory,
      mpWindowsCmdExecutable,
    );
    final File cmdExecutable = File(cmdExecutablePath);
    final bool cmdExecutableExists = cmdExecutable.existsSync();

    return cmdExecutableExists;
  }
}

// Explanation:

// Purpose: _MPTherionRunnerWindowsProcessRunner is a private implementation of
// MPTherionProcessRunner used to run Therion (or shell commands) on Windows.
// It's used by MPTherionRunner when Windows-specific execution is needed.

// Constructor:

// Requires three callbacks:
// onProcessStarted(Process process): notified immediately after the Process is
// created so the caller can retain/inspect it.
// onOutput(String outputText): called whenever a chunk of stdout/stderr is
// received.
// onError(MPTherionRunnerErrorCallback? onError): optional callback invoked
// when stream errors or process-start exceptions occur.
// run(...) behavior:

// Parameters: commandLine, workingDirectory, optional executablePath, optional
// arguments.
// If executablePath is provided and non-empty (trimmed), the runner starts that
// executable directly with processArguments (the arguments list).
// If no executablePath is given, it constructs shellArguments =
// [mpWindowsShellExecuteFlag, commandLine] and starts mpWindowsCmdExecutable
// (typically cmd.exe) with those shell args. This uses Windows shell execution
// (cmd /c <commandLine>).
// It sets workingDirectory and runInShell: false for Process.start.
// Output handling:

// Uses utf8.decoder.bind(process.stdout).listen(...) and similarly for
//  process.stderr.
// For each chunk received, it appends to standardOutputBuffer or
// standardErrorBuffer and invokes onOutput(outputChunk).
// Stream onError handlers record the error text, call onOutput with an
// error-looking line, and invoke the provided onError callback with the
// exception and stack trace.
// Completion and return:

// Waits for process.exitCode, then cancels both stdout/stderr subscriptions.
// Determines success by comparing processExitCode to mpProcessExitCodeSuccess.
// Returns MPTherionExecutionResult containing:
// success (bool),
// commandLine (the input commandLine),
// standardOutput and standardError (the collected buffers),
// localizedErrorMessage: null (not produced here).
// Error handling:

// A try/catch surrounds the process start and stream setup. If an exception is
// thrown, the code:
// Calls onError?.call(error, stackTrace),
// Calls onOutput with the error text,
// Returns a failure MPTherionExecutionResult with standardError set to the
// error text.
// Resource management:

// Subscriptions are awaited/cancelled after process exit to avoid leaking
// stream listeners.
// onProcessStarted gives the caller the Process reference so it can be
// killed/stopped elsewhere.
// Important notes / edge cases:

// The runner passes raw chunk strings to onOutput (not line-normalized), so
// consumers should handle partial lines.
// When using shell mode (cmd.exe), the commandLine is passed to the shell; when
// executablePath is used, commandLine is not executed by a shell—arguments are
// used instead.
// No localized error messages are produced here; any localization is handled
// upstream if needed.
// The implementation expects the constants mpWindowsCmdExecutable,
// mpWindowsShellExecuteFlag, and mpProcessExitCodeSuccess from
// mp_constants.dart.

class _MPTherionRunnerWindowsProcessRunner implements MPTherionProcessRunner {
  final void Function(Process process) onProcessStarted;
  final void Function(String outputText) onOutput;
  final MPTherionRunnerErrorCallback? onError;

  const _MPTherionRunnerWindowsProcessRunner({
    required this.onProcessStarted,
    required this.onOutput,
    required this.onError,
  });

  @override
  Future<MPTherionExecutionResult> run({
    required String commandLine,
    required String workingDirectory,
    String? executablePath,
    List<String>? arguments,
  }) async {
    final StringBuffer standardOutputBuffer = StringBuffer();
    final StringBuffer standardErrorBuffer = StringBuffer();
    final Completer<void> stdoutDoneCompleter = Completer<void>();
    final Completer<void> stderrDoneCompleter = Completer<void>();
    final String? trimmedExecutablePath = executablePath?.trim();
    final bool hasExecutablePath =
        trimmedExecutablePath != null && trimmedExecutablePath.isNotEmpty;
    final List<String> processArguments = arguments ?? const <String>[];

    try {
      final Process process;

      if (hasExecutablePath) {
        process = await Process.start(
          trimmedExecutablePath,
          processArguments,
          workingDirectory: workingDirectory,
          runInShell: false,
        );
      } else {
        final List<String> shellArguments = <String>[
          mpWindowsShellExecuteFlag,
          commandLine,
        ];

        process = await Process.start(
          mpWindowsCmdExecutable,
          shellArguments,
          workingDirectory: workingDirectory,
          runInShell: false,
        );
      }

      onProcessStarted(process);
      _closeProcessStdin(process);

      final StreamSubscription<String> stdoutSubscription = utf8.decoder
          .bind(process.stdout)
          .listen(
            (String outputChunk) {
              standardOutputBuffer.write(outputChunk);
              onOutput(outputChunk);
            },
            onError: (Object error, StackTrace stackTrace) {
              final String errorText = '$error';
              standardErrorBuffer.write('$errorText\n');
              onOutput('$errorText\n');
              onError?.call(error, stackTrace);
            },
            onDone: () {
              if (!stdoutDoneCompleter.isCompleted) {
                stdoutDoneCompleter.complete();
              }
            },
          );

      final StreamSubscription<String> stderrSubscription = utf8.decoder
          .bind(process.stderr)
          .listen(
            (String outputChunk) {
              standardErrorBuffer.write(outputChunk);
              onOutput(outputChunk);
            },
            onError: (Object error, StackTrace stackTrace) {
              final String errorText = '$error';
              standardErrorBuffer.write('$errorText\n');
              onOutput('$errorText\n');
              onError?.call(error, stackTrace);
            },
            onDone: () {
              if (!stderrDoneCompleter.isCompleted) {
                stderrDoneCompleter.complete();
              }
            },
          );

      final int processExitCode = await process.exitCode;

      await stdoutDoneCompleter.future;
      await stderrDoneCompleter.future;

      await stdoutSubscription.cancel();
      await stderrSubscription.cancel();

      final bool success = processExitCode == mpProcessExitCodeSuccess;

      return MPTherionExecutionResult(
        success: success,
        commandLine: commandLine,
        standardOutput: standardOutputBuffer.toString(),
        standardError: standardErrorBuffer.toString(),
        localizedErrorMessage: null,
      );
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);

      final String errorText = '$error';
      onOutput('$errorText\n');

      return MPTherionExecutionResult(
        success: false,
        commandLine: commandLine,
        standardOutput: standardOutputBuffer.toString(),
        standardError: errorText,
        localizedErrorMessage: null,
      );
    }
  }
}

class _MPUnixLikeTherionRunnerProcessRunner implements MPTherionProcessRunner {
  final void Function(Process process) onProcessStarted;
  final void Function(String outputText) onOutput;
  final MPTherionRunnerErrorCallback? onError;

  const _MPUnixLikeTherionRunnerProcessRunner({
    required this.onProcessStarted,
    required this.onOutput,
    required this.onError,
  });

  @override
  Future<MPTherionExecutionResult> run({
    required String commandLine,
    required String workingDirectory,
    String? executablePath,
    List<String>? arguments,
  }) async {
    final StringBuffer standardOutputBuffer = StringBuffer();
    final StringBuffer standardErrorBuffer = StringBuffer();
    final Completer<void> stdoutDoneCompleter = Completer<void>();
    final Completer<void> stderrDoneCompleter = Completer<void>();
    final String? trimmedExecutablePath = executablePath?.trim();
    final bool hasExecutablePath =
        trimmedExecutablePath != null && trimmedExecutablePath.isNotEmpty;
    final String resolvedExecutablePath = hasExecutablePath
        ? trimmedExecutablePath
        : mpTherionExecutableName;
    final List<String> processArguments = arguments ?? const <String>[];

    try {
      final Process process = await Process.start(
        resolvedExecutablePath,
        processArguments,
        workingDirectory: workingDirectory,
        runInShell: false,
      );

      onProcessStarted(process);
      _closeProcessStdin(process);

      final StreamSubscription<String> stdoutSubscription = utf8.decoder
          .bind(process.stdout)
          .listen(
            (String outputChunk) {
              standardOutputBuffer.write(outputChunk);
              onOutput(outputChunk);
            },
            onError: (Object error, StackTrace stackTrace) {
              final String errorText = '$error';
              standardErrorBuffer.write('$errorText\n');
              onOutput('$errorText\n');
              onError?.call(error, stackTrace);
            },
            onDone: () {
              if (!stdoutDoneCompleter.isCompleted) {
                stdoutDoneCompleter.complete();
              }
            },
          );

      final StreamSubscription<String> stderrSubscription = utf8.decoder
          .bind(process.stderr)
          .listen(
            (String outputChunk) {
              standardErrorBuffer.write(outputChunk);
              onOutput(outputChunk);
            },
            onError: (Object error, StackTrace stackTrace) {
              final String errorText = '$error';
              standardErrorBuffer.write('$errorText\n');
              onOutput('$errorText\n');
              onError?.call(error, stackTrace);
            },
            onDone: () {
              if (!stderrDoneCompleter.isCompleted) {
                stderrDoneCompleter.complete();
              }
            },
          );

      final int processExitCode = await process.exitCode;

      await stdoutDoneCompleter.future;
      await stderrDoneCompleter.future;

      await stdoutSubscription.cancel();
      await stderrSubscription.cancel();

      final bool success = processExitCode == mpProcessExitCodeSuccess;

      return MPTherionExecutionResult(
        success: success,
        commandLine: commandLine,
        standardOutput: standardOutputBuffer.toString(),
        standardError: standardErrorBuffer.toString(),
        localizedErrorMessage: null,
      );
    } on Object catch (error, stackTrace) {
      onError?.call(error, stackTrace);

      final String errorText = '$error';
      onOutput('$errorText\n');

      return MPTherionExecutionResult(
        success: false,
        commandLine: commandLine,
        standardOutput: standardOutputBuffer.toString(),
        standardError: errorText,
        localizedErrorMessage: null,
      );
    }
  }
}

/// Closes [process]'s stdin so anything reading from it gets end of input
/// instead of blocking forever on the open pipe.
///
/// Windows Therion builds pause on fatal errors with "Press ENTER to exit!"
/// and a `getchar()` call, and MetaPost/pdfTeX (started by Therion with the
/// same stdin) wait for terminal input on errors. With stdin closed they all
/// proceed to exit with an error code, so the run finishes instead of staying
/// in the running state indefinitely.
void _closeProcessStdin(Process process) {
  // A process that already exited may fail the close with a broken pipe; that
  // is harmless here.
  process.stdin.close().ignore();
}
