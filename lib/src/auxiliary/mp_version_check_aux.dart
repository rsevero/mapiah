// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:mapiah/src/auxiliary/mp_build_description.dart';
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

  /// Where the user gets the newer version: see [newVersionPageURL].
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

/// Returns whether the Multiwindow build, running as a single window, should
/// say so in a dialog now, instead of in a notice at the bottom. The dialog is
/// allowed when none was shown in the last
/// [mpSecondsPauseBetweenSingleWindowDialogs], and its time is then saved.
Future<bool> claimSingleWindowDialog({
  required SharedPreferencesWithCache prefs,
  required DateTime now,
}) {
  return _claimReport(
    prefs: prefs,
    settingID: MPSettingID.Internal_LastSingleWindowDialogMS,
    now: now,
    pauseInSeconds: mpSecondsPauseBetweenSingleWindowDialogs,
    ignorePause: false,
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

/// The name of the asset of [package] on the GitHub release page of the
/// release [tagName], whose version is [version], or null when [package]
/// isn't published there, as the Flatpak, published in its own repository, and
/// the AUR package, published in the AUR.
/// [isMultiWindow] names the file of the Multiwindow build, which has an
/// AppImage, a DMG and a Windows installer of its own. [isArm64] names the
/// Linux or Windows file for 64-bit ARM; macOS has one file for all.
String? releaseAssetNameForPackage({
  required MPBuildPackage package,
  required String tagName,
  required String version,
  required bool isMultiWindow,
  required bool isArm64,
}) {
  final String prefix = isMultiWindow
      ? '$mpMapiahReleaseAssetPrefix$mpMapiahReleaseAssetMultiWindowInfix'
      : mpMapiahReleaseAssetPrefix;

  return switch (package) {
    MPBuildPackage.appImage =>
      '$prefix$version'
          '${isArm64 ? mpMapiahReleaseAssetAppImageArm64Suffix : mpMapiahReleaseAssetAppImageSuffix}',
    MPBuildPackage.deb =>
      '$prefix$version'
          '${isArm64 ? mpMapiahReleaseAssetDebArm64Suffix : mpMapiahReleaseAssetDebSuffix}',
    MPBuildPackage.macOSDmg =>
      '$prefix$tagName$mpMapiahReleaseAssetMacOSDmgSuffix',
    MPBuildPackage.rpm =>
      '$prefix$version'
          '${isArm64 ? mpMapiahReleaseAssetRpmArm64Suffix : mpMapiahReleaseAssetRpmSuffix}',
    MPBuildPackage.tarball =>
      '$prefix$version'
          '${isArm64 ? mpMapiahReleaseAssetTarballArm64Suffix : mpMapiahReleaseAssetTarballSuffix}',
    MPBuildPackage.windowsInstaller =>
      '$prefix$tagName'
          '${isArm64 ? mpMapiahReleaseAssetWindowsInstallerArm64Suffix : mpMapiahReleaseAssetWindowsInstallerSuffix}',
    MPBuildPackage.aur || MPBuildPackage.flatpak => null,
  };
}

/// Whether the GitHub API answer about a release, with [statusCode] and
/// [body], shows that its asset [assetName] can already be downloaded.
///
/// The release workflows of each package finish at different times, so a
/// new release may be out before the asset of a package is uploaded. Only a
/// release with the uploaded asset counts: a release not found, one without
/// the asset, and any answer that can't be understood, like a rate limit or
/// an unexpected body, mean it isn't available, so that a new version is
/// reported only once the check confirms it.
bool isReleaseAssetAvailable({
  required int statusCode,
  required String body,
  required String assetName,
}) {
  final Map<String, dynamic>? release = _decodeJSONObjectAnswer(
    statusCode: statusCode,
    body: body,
  );

  if (release == null) {
    return false;
  }

  final Object? assets = release['assets'];

  if (assets is! List<dynamic>) {
    return false;
  }

  for (final dynamic asset in assets) {
    if (asset is! Map<String, dynamic>) {
      continue;
    }

    if (asset['name'] != assetName) {
      continue;
    }

    final Object? state = asset['state'];

    return (state == null) || (state == mpGitHubReleaseAssetUploadedState);
  }

  return false;
}

/// Whether the GitHub API answer about a release, with [statusCode] and
/// [body], shows that the web version of it is available at [now]: the web
/// version has no asset on the release page, so the release must have been
/// published at least [mpSecondsMinimumReleaseAgeForWeb] ago, for its
/// deployment to finish. A release not found or not published yet, and any
/// answer that can't be understood, mean it isn't available, as in
/// [isReleaseAssetAvailable].
bool isReleaseAvailableForWeb({
  required int statusCode,
  required String body,
  required DateTime now,
}) {
  final Map<String, dynamic>? release = _decodeJSONObjectAnswer(
    statusCode: statusCode,
    body: body,
  );

  if (release == null) {
    return false;
  }

  // Null for a draft, not published yet.
  final DateTime? publishedAt = DateTime.tryParse(
    release['published_at']?.toString() ?? '',
  );

  if (publishedAt == null) {
    return false;
  }

  return now.toUtc().difference(publishedAt.toUtc()).inSeconds >=
      mpSecondsMinimumReleaseAgeForWeb;
}

/// The address of the file naming the version the Flatpak repository serves
/// of Mapiah or, when [isMultiWindow], of the Multiwindow build, for 64-bit
/// ARM when [isArm64].
String flatpakVersionMarkerURL({
  required bool isMultiWindow,
  required bool isArm64,
}) => switch ((isMultiWindow, isArm64)) {
  (false, false) => mpMapiahFlatpakVersionMarkerURL,
  (false, true) => mpMapiahFlatpakVersionMarkerArm64URL,
  (true, false) => mpMapiahMultiWindowFlatpakVersionMarkerURL,
  (true, true) => mpMapiahMultiWindowFlatpakVersionMarkerArm64URL,
};

/// Whether the answer, with [statusCode] and [body], of the Flatpak
/// repository's version marker ([flatpakVersionMarkerURL]) shows that
/// the repository already serves [version] or a later one. A marker not found
/// or naming an earlier version, and any answer that can't be understood,
/// mean it isn't available, as in [isReleaseAssetAvailable].
bool isFlatpakRepositoryUpToDate({
  required int statusCode,
  required String body,
  required String version,
}) {
  final Map<String, dynamic>? marker = _decodeJSONObjectAnswer(
    statusCode: statusCode,
    body: body,
  );

  if (marker == null) {
    return false;
  }

  return _isVersionServed(
    servedVersion:
        marker[mpMapiahFlatpakVersionMarkerVersionField]?.toString() ?? '',
    version: version,
  );
}

/// The name of the AUR package of Mapiah or, when [isMultiWindow], of the
/// Multiwindow build.
String aurPackageName({required bool isMultiWindow}) =>
    isMultiWindow ? mpMapiahMultiWindowAurPackageName : mpMapiahAurPackageName;

/// The page where a user of [package] gets the release [tagName]: the AUR page
/// of its package for the AUR package, of the Multiwindow build when
/// [isMultiWindow], and the GitHub release page for any other, or for a build
/// of no package.
String newVersionPageURL({
  required MPBuildPackage? package,
  required String tagName,
  required bool isMultiWindow,
}) => (package == MPBuildPackage.aur)
    ? '$mpAurPackagePageURLPrefix${aurPackageName(isMultiWindow: isMultiWindow)}'
    : '$mpMapiahGithubReleasesURL$tagName';

/// Whether the answer of the AUR about [packageName]
/// ([mpAurPackageInfoURLPrefix]), with [statusCode] and [body], shows that the
/// AUR already has [version] or a later one. A package not found or with an
/// earlier version, and any answer that can't be understood, mean it isn't
/// available, as in [isReleaseAssetAvailable].
bool isAurPackageUpToDate({
  required String packageName,
  required int statusCode,
  required String body,
  required String version,
}) {
  final Object? packages = _decodeJSONObjectAnswer(
    statusCode: statusCode,
    body: body,
  )?['results'];

  if (packages is! List<dynamic>) {
    return false;
  }

  for (final dynamic package in packages) {
    if ((package is! Map<String, dynamic>) ||
        (package['Name'] != packageName)) {
      continue;
    }

    return _isVersionServed(
      servedVersion: (package['Version']?.toString() ?? '')
          .split(mpAurPackageReleaseSeparator)
          .first,
      version: version,
    );
  }

  return false;
}

/// Whether [servedVersion] is [version] or a later one. False when either
/// isn't a stable version.
bool _isVersionServed({
  required String servedVersion,
  required String version,
}) {
  final _MPSemanticVersion? parsedServedVersion = _MPSemanticVersion.tryParse(
    input: servedVersion,
    pattern: mpMapiahStableReleaseTagPattern,
  );
  final _MPSemanticVersion? wantedVersion = _MPSemanticVersion.tryParse(
    input: version,
    pattern: mpMapiahStableReleaseTagPattern,
  );

  if ((parsedServedVersion == null) || (wantedVersion == null)) {
    return false;
  }

  return parsedServedVersion.compareTo(wantedVersion) >= 0;
}

/// The JSON object of a successful HTTP answer with [statusCode] and [body],
/// or null when the answer failed or isn't a JSON object.
Map<String, dynamic>? _decodeJSONObjectAnswer({
  required int statusCode,
  required String body,
}) {
  if (statusCode != mpHttpStatusOk) {
    return null;
  }

  final Object? decoded;

  try {
    decoded = jsonDecode(body);
  } on FormatException {
    return null;
  }

  return (decoded is Map<String, dynamic>) ? decoded : null;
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
