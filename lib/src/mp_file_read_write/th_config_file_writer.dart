// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:typed_data';

import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/elements/th_config/th_config_comment.dart';
import 'package:mapiah/src/elements/th_config/th_config_element.dart';
import 'package:mapiah/src/elements/th_config/th_config_export.dart';
import 'package:mapiah/src/elements/th_config/th_config_file.dart';
import 'package:mapiah/src/elements/th_config/th_config_input.dart';
import 'package:mapiah/src/elements/th_config/th_config_layout.dart';
import 'package:mapiah/src/elements/th_config/th_config_select.dart';
import 'package:mapiah/src/elements/th_config/th_config_setting.dart';
import 'package:mapiah/src/elements/th_config/th_config_source.dart';
import 'package:mapiah/src/mp_file_read_write/th_directive_line_aux.dart';

/// Serializer for Therion configuration (`thconfig`) files.
class THConfigFileWriter {
  /// Serializes a [THConfigFile] to its string representation.
  String serialize(
    THConfigFile configFile, {
    String? lineEnding,
    bool forceReformat = false,
  }) {
    final String effectiveLineEnding = lineEnding ?? configFile.lineEnding;

    final StringBuffer buffer = StringBuffer();

    for (int i = 0; i < configFile.elements.length; i++) {
      final THConfigElement element = configFile.elements[i];

      if (!forceReformat &&
          !element.isModified &&
          element.originalLine.isNotEmpty) {
        buffer.write(element.originalLine);
      } else {
        buffer.write(_serializeElement(element, effectiveLineEnding));
      }

      if (i < (configFile.elements.length - 1)) {
        buffer.write(effectiveLineEnding);
      }
    }

    return buffer.toString();
  }

  /// Serializes a [THConfigFile] into encoded bytes.
  Uint8List serializeToBytes(
    THConfigFile configFile, {
    String? lineEnding,
    bool forceReformat = false,
  }) {
    final String text = serialize(
      configFile,
      lineEnding: lineEnding,
      forceReformat: forceReformat,
    );

    return MPEncodingAux.encode(text, configFile.encoding);
  }

  String _serializeElement(THConfigElement element, String lineEnding) {
    if (element is THConfigComment) {
      return element.isEmptyLine ? '' : element.commentText;
    }

    if (element is THConfigSource) {
      if (element.isMultiLine) {
        final StringBuffer sb = StringBuffer('source$lineEnding');
        for (final String line in element.inlineCommands) {
          sb.write('$line$lineEnding');
        }
        sb.write('endsource');
        return sb.toString();
      }
      return '${element.indentation ?? ''}source '
          '${THDirectiveLineAux.argument(element.filePath)}'
          '${element.trailingComment}';
    }

    if (element is THConfigInput) {
      return '${element.indentation ?? ''}input '
          '${THDirectiveLineAux.argument(element.filePath)}'
          '${element.trailingComment}';
    }

    if (element is THConfigLayout) {
      final StringBuffer sb = StringBuffer(
        'layout ${element.layoutId}$lineEnding',
      );
      for (final String line in element.rawLines) {
        sb.write('$line$lineEnding');
      }
      sb.write('endlayout');
      return sb.toString();
    }

    if (element is THConfigExport) {
      final StringBuffer sb = StringBuffer('export ${element.exportType}');
      if (element.rawOptions.isNotEmpty) {
        sb.write(' ${element.rawOptions.join(' ')}');
      }
      return sb.toString();
    }

    if (element is THConfigSelect) {
      final String cmd = element.isSelect ? 'select' : 'unselect';
      final StringBuffer sb = StringBuffer('$cmd ${element.targetObjectId}');
      if (element.rawOptions.isNotEmpty) {
        sb.write(' ${element.rawOptions.join(' ')}');
      }
      return sb.toString();
    }

    if (element is THConfigSetting) {
      final StringBuffer sb = StringBuffer(element.keyword);
      if (element.arguments.isNotEmpty) {
        sb.write(' ${element.arguments.join(' ')}');
      }
      return sb.toString();
    }

    return element.originalLine;
  }
}
