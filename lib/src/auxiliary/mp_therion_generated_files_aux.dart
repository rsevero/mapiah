// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_export.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/mp_file_read_write/th_config_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

/// Reads the content of the configuration file at an absolute path, or gives
/// `null` when it can't be read.
typedef MPTherionConfigContentReader = String? Function(String absolutePath);

/// The files a Therion run wrote, found from the `export` commands of the
/// configuration file it ran.
///
/// See `docs/plans/2026-12-13-open-generated-files.md`.
class MPTherionGeneratedFilesAux {
  MPTherionGeneratedFilesAux._();

  static const String _mapExportType = 'map';
  static const String _atlasExportType = 'atlas';
  static const String _modelExportType = 'model';
  static const String _databaseExportType = 'database';
  static const String _caveListExportType = 'cave-list';
  static const String _continuationListExportType = 'continuation-list';
  static const String _surveyListExportType = 'survey-list';

  /// The output file of each `map` and `atlas` export format, as
  /// `thexpmap.cxx`, `thexpuni.cxx` and `thexpshp.cxx` name it when there is
  /// no `-o`. An `atlas` export is always a PDF.
  static const Map<String, String> _mapFormatFileNames = <String, String>{
    'bbox': 'cave.bbox',
    'dxf': 'cave.dxf',
    'esri': 'cave.shp',
    'kml': 'cave.kml',
    'pdf': 'cave.pdf',
    'shapefile': 'cave.shp',
    'shapefiles': 'cave.shp',
    'shp': 'cave.shp',
    'survex': 'cave.3d',
    'svg': 'cave.svg',
    'th2': 'cave.th2',
    'xhtml': 'cave.xhtml',
    'xvi': 'cave.xvi',
  };
  static const String _mapDefaultFormat = 'pdf';

  /// The output file of each `model` export format (`thexpmodel.cxx`).
  /// VRML is `cave.wrl` on Windows: see [_vrmlFileName].
  static const Map<String, String> _modelFormatFileNames = <String, String>{
    '3d': 'cave.3d',
    '3dmf': 'cave.3dmf',
    'compass': 'cave.plt',
    'dxf': 'cave.dxf',
    'esri': 'cave.shp',
    'kml': 'cave.kml',
    'loch': 'cave.lox',
    'shapefile': 'cave.shp',
    'shapefiles': 'cave.shp',
    'shp': 'cave.shp',
    'survex': 'cave.3d',
    'vrml': 'cave.vrml',
  };
  static const String _modelDefaultFormat = 'loch';
  static const String _vrmlFormat = 'vrml';
  static const String _vrmlWindowsFileName = 'cave.wrl';

  /// The output file of each `database` export format (`thexpdb.cxx`).
  /// Without `-fmt` or `-o` Therion stops with an error.
  static const Map<String, String> _databaseFormatFileNames = <String, String>{
    'csv': 'cave.csv',
    'sql': 'cave.sql',
  };

  /// The output file of each format of the `cave-list`,
  /// `continuation-list` and `survey-list` exports (`thexptable.cxx`).
  static const Map<String, String> _tableFormatFileNames = <String, String>{
    'dbf': 'table.dbf',
    'html': 'table.html',
    'kml': 'table.kml',
    'text': 'table.txt',
    'txt': 'table.txt',
  };
  static const String _tableDefaultFormat = 'html';

  /// The file Therion writes for an export of [exportType] without `-o`,
  /// with the `-fmt` value [format] (`null` for none); `null` when Therion
  /// writes nothing for it, as for an unknown type or format. Types and
  /// formats are matched case-sensitively, as Therion matches them.
  static String? defaultOutputFileName({
    required String exportType,
    required String? format,
    bool? isWindows,
  }) {
    switch (exportType) {
      case _atlasExportType:
        return ((format == null) || (format == _mapDefaultFormat))
            ? _mapFormatFileNames[_mapDefaultFormat]
            : null;
      case _mapExportType:
        return _mapFormatFileNames[format ?? _mapDefaultFormat];
      case _modelExportType:
        final String modelFormat = format ?? _modelDefaultFormat;

        if ((modelFormat == _vrmlFormat) &&
            (isWindows ?? MPPlatform.isWindows)) {
          return _vrmlWindowsFileName;
        }

        return _modelFormatFileNames[modelFormat];
      case _databaseExportType:
        return (format == null) ? null : _databaseFormatFileNames[format];
      case _caveListExportType:
      case _continuationListExportType:
      case _surveyListExportType:
        return _tableFormatFileNames[format ?? _tableDefaultFormat];
      default:
        return null;
    }
  }

  /// The absolute paths [configFile]'s exports write, in file order. Therion
  /// (`thexport::get_output`) keeps an absolute `-o` and puts the directory
  /// of the configuration file holding the `export` line,
  /// [configFileAbsolutePath], in front of a relative one and of the default
  /// name.
  static List<String> outputPathsOf({
    required THConfigFile configFile,
    required String configFileAbsolutePath,
    bool? isWindows,
  }) {
    final List<String> paths = <String>[];

    for (final THConfigExport export in configFile.exports) {
      final String? outputPath = _outputPathOf(
        export: export,
        configFileAbsolutePath: configFileAbsolutePath,
        isWindows: isWindows,
      );

      if (outputPath != null) {
        paths.add(outputPath);
      }
    }

    return paths;
  }

  static String? _outputPathOf({
    required THConfigExport export,
    required String configFileAbsolutePath,
    required bool? isWindows,
  }) {
    final String? writtenOutput = export.outputFilePath;
    final String? rawPath =
        ((writtenOutput != null) && writtenOutput.isNotEmpty)
        ? writtenOutput
        : defaultOutputFileName(
            exportType: export.exportType,
            format: export.format,
            isWindows: isWindows,
          );

    if (rawPath == null) {
      return null;
    }

    return THProjectPathResolver.resolve(
      rawPath: rawPath,
      includingFileAbsolutePath: configFileAbsolutePath,
    );
  }

  /// Whether [path] is a log file, never opened as a generated file:
  /// `therion.log` or any file with a `.log` extension, case-insensitively.
  static bool isLogFile(String path) {
    final String name = p.basename(path).toLowerCase();

    return (name == mpTherionLogFileName) ||
        (p.extension(name) == mpLogFileExtension);
  }

  /// The paths the exports of the configuration file at [thConfigFilePath],
  /// and of the configuration files it reads with `input`, write: absolute,
  /// in the order Therion reads them, each once, log files left out.
  /// [readContent] reads a configuration file; one it can't read adds
  /// nothing.
  static List<String> candidatePaths({
    required String thConfigFilePath,
    required MPTherionConfigContentReader readContent,
    bool? isWindows,
  }) {
    final List<String> paths = <String>[];
    final Set<String> seenPaths = <String>{};
    final Set<String> visitedConfigFiles = <String>{};
    final THConfigFileParser parser = THConfigFileParser();

    void visit(String configFilePath) {
      final String canonicalPath = THProjectPathResolver.canonicalize(
        p.absolute(configFilePath),
      );

      if (!visitedConfigFiles.add(canonicalPath)) {
        return;
      }

      final String? content = readContent(canonicalPath);

      if (content == null) {
        return;
      }

      final THConfigFile configFile = parser.parseString(
        content,
        filename: canonicalPath,
      );

      for (final THConfigElement element in configFile.elements) {
        if (element is THConfigInput) {
          if (element.filePath.isNotEmpty) {
            visit(
              THProjectPathResolver.resolve(
                rawPath: element.filePath,
                includingFileAbsolutePath: canonicalPath,
              ),
            );
          }
        } else if (element is THConfigExport) {
          final String? outputPath = _outputPathOf(
            export: element,
            configFileAbsolutePath: canonicalPath,
            isWindows: isWindows,
          );

          if ((outputPath != null) &&
              !isLogFile(outputPath) &&
              seenPaths.add(outputPath)) {
            paths.add(outputPath);
          }
        }
      }
    }

    visit(thConfigFilePath);

    return paths;
  }

  /// The [candidates] that are regular files modified after [since]: the
  /// ones the run that started at [since] wrote. Missing files and folders
  /// (the shapefile exports write one) are left out.
  static Future<List<String>> generatedFiles({
    required List<String> candidates,
    required DateTime since,
  }) async {
    final List<String> files = <String>[];

    for (final String candidate in candidates) {
      final FileSystemEntityType type = await FileSystemEntity.type(candidate);

      if (type != FileSystemEntityType.file) {
        continue;
      }

      final DateTime lastModified = await File(candidate).lastModified();

      if (lastModified.isAfter(since)) {
        files.add(candidate);
      }
    }

    return files;
  }

  /// The files the run of the configuration file at [thConfigFilePath] that
  /// started at [since] wrote, log files left out. Configuration files are
  /// read from disk, decoded as a project load decodes them.
  static Future<List<String>> detect({
    required String thConfigFilePath,
    required DateTime since,
  }) {
    return generatedFiles(
      candidates: candidatePaths(
        thConfigFilePath: thConfigFilePath,
        readContent: readConfigContentFromDisk,
      ),
      since: since,
    );
  }

  /// Reads the configuration file at [absolutePath] from disk, or gives
  /// `null` when it doesn't exist or can't be read.
  static String? readConfigContentFromDisk(String absolutePath) {
    try {
      if (!File(absolutePath).existsSync()) {
        return null;
      }

      return THProjectParser.readFileContent(absolutePath).content;
    } on FileSystemException {
      return null;
    }
  }
}
