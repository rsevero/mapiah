// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MPTaggedVersionInfo {
  final String tagName;
  final String commitSha;

  const MPTaggedVersionInfo({required this.tagName, required this.commitSha});
}

class MPInstalledVersionAgeInfo {
  final int commitsBehind;
  final int daysOld;

  const MPInstalledVersionAgeInfo({
    required this.commitsBehind,
    required this.daysOld,
  });
}

class MPVersionCheckResult {
  final String? latestStableTagName;
  final String? latestStableVersion;
  final int newerVersionCount;

  const MPVersionCheckResult({
    required this.latestStableTagName,
    required this.latestStableVersion,
    required this.newerVersionCount,
  });

  bool get hasNewerVersion =>
      (newerVersionCount > 0) &&
      (latestStableTagName != null) &&
      (latestStableVersion != null);

  bool get hasStableVersion =>
      (latestStableTagName != null) && (latestStableVersion != null);
}

/// What the new version available dialog, and the About dialog, tell about
/// a newer Mapiah version.
class MPNewVersionInfo {
  final String currentVersion;
  final String latestVersion;
  final String tagName;
  final String releaseUrl;
  final int newerVersionCount;
  final int? commitsBehind;
  final int? daysOld;

  const MPNewVersionInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.tagName,
    required this.releaseUrl,
    required this.newerVersionCount,
    this.commitsBehind,
    this.daysOld,
  });
}

/// Returns whether Mapiah should check for new versions now. A check is
/// allowed when none, successful or failed, happened in the last
/// [mpSecondsPauseBetweenUpdateChecks], or when [ignorePause] is set, and its
/// time is then saved.
Future<bool> claimUpdateCheck({
  required SharedPreferencesWithCache prefs,
  required DateTime now,
  required bool ignorePause,
}) {
  return _claimReport(
    prefs: prefs,
    settingID: MPSettingID.Internal_LastUpdateCheckMS,
    now: now,
    pauseInSeconds: mpSecondsPauseBetweenUpdateChecks,
    ignorePause: ignorePause,
  );
}

/// Returns whether a newer version should be reported to the user now. A
/// report is allowed when none happened in the last
/// [mpSecondsPauseBetweenNewVersionReports], when there are more than
/// [mpMaxNumberOfNewerVersionsToRespectReportPause] newer versions, or when
/// [ignorePause] is set, and its time is then saved.
Future<bool> claimNewVersionReport({
  required SharedPreferencesWithCache prefs,
  required DateTime now,
  required int newerVersionCount,
  required bool ignorePause,
}) {
  return _claimReport(
    prefs: prefs,
    settingID: MPSettingID.Internal_LastNewVersionReportMS,
    now: now,
    pauseInSeconds: mpSecondsPauseBetweenNewVersionReports,
    ignorePause:
        ignorePause ||
        (newerVersionCount > mpMaxNumberOfNewerVersionsToRespectReportPause),
  );
}

/// Returns whether a failed check for new versions should be reported to the
/// user now. A report is allowed when none happened in the last
/// [mpSecondsPauseBetweenUpdateCheckFailureReports], or when [ignorePause] is
/// set, and its time is then saved. Checks themselves are limited separately,
/// by [claimUpdateCheck].
Future<bool> claimUpdateCheckFailureReport({
  required SharedPreferencesWithCache prefs,
  required DateTime now,
  required bool ignorePause,
}) {
  return _claimReport(
    prefs: prefs,
    settingID: MPSettingID.Internal_LastUpdateCheckFailureReportMS,
    now: now,
    pauseInSeconds: mpSecondsPauseBetweenUpdateCheckFailureReports,
    ignorePause: ignorePause,
  );
}

Future<bool> _claimReport({
  required SharedPreferencesWithCache prefs,
  required MPSettingID settingID,
  required DateTime now,
  required int pauseInSeconds,
  required bool ignorePause,
}) async {
  final int lastReportMS = prefs.getInt(settingID.name) ?? 0;
  final DateTime lastReport = DateTime.fromMillisecondsSinceEpoch(
    lastReportMS,
    isUtc: true,
  );

  if (!ignorePause && (now.difference(lastReport).inSeconds < pauseInSeconds)) {
    return false;
  }

  await prefs.setInt(settingID.name, now.millisecondsSinceEpoch);

  return true;
}

int countNewerVersions({
  required List<dynamic> tags,
  required String currentVersion,
}) {
  final MPVersionCheckResult? versionCheckResult = summarizeNewerVersions(
    tags: tags,
    currentVersion: currentVersion,
  );

  return versionCheckResult?.newerVersionCount ?? 0;
}

MPVersionCheckResult? summarizeNewerVersions({
  required List<dynamic> tags,
  required String currentVersion,
}) {
  final _MPSemanticVersion? parsedCurrentVersion = _MPSemanticVersion.tryParse(
    input: currentVersion,
    pattern: mpMapiahStableReleaseTagPattern,
  );

  if (parsedCurrentVersion == null) {
    return null;
  }

  int newerVersionCount = 0;
  String? latestStableTagName;
  String? latestStableVersion;
  _MPSemanticVersion? latestParsedStableVersion;

  for (final dynamic tag in tags) {
    if (tag is! Map<Object?, Object?>) {
      continue;
    }

    final Object? rawTagName = tag['name'];
    final String tagName = rawTagName?.toString().trim() ?? '';
    final _MPSemanticVersion? parsedTagVersion = _MPSemanticVersion.tryParse(
      input: tagName,
      pattern: mpMapiahStableReleaseTagPattern,
    );

    if (parsedTagVersion == null) {
      continue;
    }

    final bool isNewLatestStableVersion =
        (latestParsedStableVersion == null) ||
        (parsedTagVersion.compareTo(latestParsedStableVersion) > 0);

    if (isNewLatestStableVersion) {
      latestParsedStableVersion = parsedTagVersion;
      latestStableTagName = tagName;
      latestStableVersion = parsedTagVersion.asString;
    }

    if (parsedTagVersion.compareTo(parsedCurrentVersion) > 0) {
      newerVersionCount += 1;
    }
  }

  return MPVersionCheckResult(
    latestStableTagName: latestStableTagName,
    latestStableVersion: latestStableVersion,
    newerVersionCount: newerVersionCount,
  );
}

MPTaggedVersionInfo? findTaggedVersionInfo({
  required List<dynamic> tags,
  required String currentVersion,
}) {
  final _MPSemanticVersion? parsedCurrentVersion = _MPSemanticVersion.tryParse(
    input: currentVersion,
    pattern: mpMapiahStableReleaseTagPattern,
  );

  if (parsedCurrentVersion == null) {
    return null;
  }

  for (final dynamic tag in tags) {
    if (tag is! Map<Object?, Object?>) {
      continue;
    }

    final Object? rawTagName = tag['name'];
    final String tagName = rawTagName?.toString().trim() ?? '';
    final _MPSemanticVersion? parsedTagVersion = _MPSemanticVersion.tryParse(
      input: tagName,
      pattern: mpMapiahStableReleaseTagPattern,
    );

    if (parsedTagVersion == null) {
      continue;
    }

    final bool isCurrentVersionTag =
        (parsedTagVersion.compareTo(parsedCurrentVersion) == 0);

    if (!isCurrentVersionTag) {
      continue;
    }

    final Object? rawCommit = tag['commit'];

    if (rawCommit is! Map<Object?, Object?>) {
      return null;
    }

    final Object? rawSha = rawCommit['sha'];
    final String commitSha = rawSha?.toString().trim() ?? '';

    if (commitSha.isEmpty) {
      return null;
    }

    return MPTaggedVersionInfo(tagName: tagName, commitSha: commitSha);
  }

  return null;
}

MPTaggedVersionInfo? findTaggedVersionInfoByTagName({
  required List<dynamic> tags,
  required String tagName,
}) {
  final String normalizedTagName = tagName.trim();

  if (normalizedTagName.isEmpty) {
    return null;
  }

  for (final dynamic tag in tags) {
    if (tag is! Map<Object?, Object?>) {
      continue;
    }

    final Object? rawTagName = tag['name'];
    final String currentTagName = rawTagName?.toString().trim() ?? '';

    if (currentTagName != normalizedTagName) {
      continue;
    }

    final Object? rawCommit = tag['commit'];

    if (rawCommit is! Map<Object?, Object?>) {
      return null;
    }

    final Object? rawSha = rawCommit['sha'];
    final String commitSha = rawSha?.toString().trim() ?? '';

    if (commitSha.isEmpty) {
      return null;
    }

    return MPTaggedVersionInfo(tagName: currentTagName, commitSha: commitSha);
  }

  return null;
}

MPInstalledVersionAgeInfo? summarizeInstalledVersionAge({
  required List<dynamic> commits,
  required String installedVersionCommitSha,
  required String latestReleaseCommitSha,
}) {
  final String normalizedInstalledCommitSha = installedVersionCommitSha
      .toLowerCase();
  final String normalizedLatestReleaseCommitSha = latestReleaseCommitSha
      .toLowerCase();

  int? installedCommitIndex;
  int? latestReleaseCommitIndex;
  DateTime? installedCommitDate;
  DateTime? latestReleaseCommitDate;

  for (int index = 0; index < commits.length; index += 1) {
    final dynamic commitItem = commits[index];

    if (commitItem is! Map<Object?, Object?>) {
      continue;
    }

    final Object? rawCommitSha = commitItem['sha'];
    final String commitSha =
        rawCommitSha?.toString().trim().toLowerCase() ?? '';

    if (commitSha.isEmpty) {
      continue;
    }

    final bool isInstalledCommitSha =
        (commitSha == normalizedInstalledCommitSha) ||
        commitSha.startsWith(normalizedInstalledCommitSha) ||
        normalizedInstalledCommitSha.startsWith(commitSha);
    final bool isLatestReleaseCommitSha =
        (commitSha == normalizedLatestReleaseCommitSha) ||
        commitSha.startsWith(normalizedLatestReleaseCommitSha) ||
        normalizedLatestReleaseCommitSha.startsWith(commitSha);

    final Object? rawCommitData = commitItem['commit'];

    DateTime? commitDate;
    if (rawCommitData is Map<Object?, Object?>) {
      final Object? rawAuthorData = rawCommitData['author'];

      if (rawAuthorData is Map<Object?, Object?>) {
        final Object? rawDate = rawAuthorData['date'];
        final String dateString = rawDate?.toString().trim() ?? '';
        if (dateString.isNotEmpty) {
          final DateTime? parsedDate = DateTime.tryParse(dateString);
          if (parsedDate != null) {
            commitDate = parsedDate.toUtc();
          }
        }
      }
    }

    if ((installedCommitIndex == null) && isInstalledCommitSha) {
      installedCommitIndex = index;
      installedCommitDate = commitDate;
    }

    if ((latestReleaseCommitIndex == null) && isLatestReleaseCommitSha) {
      latestReleaseCommitIndex = index;
      latestReleaseCommitDate = commitDate;
    }

    if ((installedCommitIndex != null) && (latestReleaseCommitIndex != null)) {
      break;
    }
  }

  if ((installedCommitIndex == null) || (latestReleaseCommitIndex == null)) {
    return null;
  }

  if ((installedCommitDate == null) || (latestReleaseCommitDate == null)) {
    return null;
  }

  final int rawCommitsBehind = installedCommitIndex - latestReleaseCommitIndex;
  final int commitsBehind = rawCommitsBehind < 0 ? 0 : rawCommitsBehind;

  final Duration ageDuration = latestReleaseCommitDate.difference(
    installedCommitDate,
  );
  final int daysOld = ageDuration.inDays < 0 ? 0 : ageDuration.inDays;

  return MPInstalledVersionAgeInfo(
    commitsBehind: commitsBehind,
    daysOld: daysOld,
  );
}

class _MPSemanticVersion implements Comparable<_MPSemanticVersion> {
  final int major;
  final int minor;
  final int patch;

  const _MPSemanticVersion({
    required this.major,
    required this.minor,
    required this.patch,
  });

  String get asString => '$major.$minor.$patch';

  static _MPSemanticVersion? tryParse({
    required String input,
    required String pattern,
  }) {
    final String trimmedInput = input.trim();
    final RegExp versionRegex = RegExp(pattern);
    final RegExpMatch? match = versionRegex.firstMatch(trimmedInput);

    if ((match == null) ||
        (match.groupCount < mpSemanticVersionComponentCount)) {
      return null;
    }

    final int? major = int.tryParse(match.group(1) ?? '');
    final int? minor = int.tryParse(match.group(2) ?? '');
    final int? patch = int.tryParse(match.group(3) ?? '');

    if ((major == null) || (minor == null) || (patch == null)) {
      return null;
    }

    return _MPSemanticVersion(major: major, minor: minor, patch: patch);
  }

  @override
  int compareTo(_MPSemanticVersion other) {
    final int majorComparison = major.compareTo(other.major);

    if (majorComparison != 0) {
      return majorComparison;
    }

    final int minorComparison = minor.compareTo(other.minor);

    if (minorComparison != 0) {
      return minorComparison;
    }

    return patch.compareTo(other.patch);
  }
}
