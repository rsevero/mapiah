// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:mapiah/src/constants/mp_constants.dart';

/// Where the IDE bridge connects: a loopback host and a port.
class MPIDEBridgeEndpoint {
  final String host;
  final int port;

  const MPIDEBridgeEndpoint({required this.host, required this.port});

  /// The endpoint [value] names, as `host:port`, `[ipv6]:port` or
  /// `ipv6:port`, or `null` when it isn't one, or when its host isn't a
  /// loopback address (`localhost`, `127.0.0.0/8` or `::1`): the bridge only
  /// links with an IDE on the same computer.
  static MPIDEBridgeEndpoint? tryParse(String value) {
    final String trimmed = value.trim();
    final int colon = trimmed.lastIndexOf(':');

    if (colon <= 0) {
      return null;
    }

    final String rawHost = trimmed.substring(0, colon);
    final int? port = int.tryParse(trimmed.substring(colon + 1));

    if ((port == null) || (port <= 0) || (port > 65535)) {
      return null;
    }

    final bool isBracketed = rawHost.startsWith('[') && rawHost.endsWith(']');
    final String host = isBracketed
        ? rawHost.substring(1, rawHost.length - 1)
        : rawHost;

    if (!isLoopbackHost(host)) {
      return null;
    }

    return MPIDEBridgeEndpoint(host: host, port: port);
  }

  /// Whether [host] names this computer: `localhost` or a loopback IP.
  static bool isLoopbackHost(String host) {
    if (host.toLowerCase() == 'localhost') {
      return true;
    }

    final InternetAddress? address = InternetAddress.tryParse(host);

    return (address != null) && address.isLoopback;
  }

  /// The value of the `--ide_bridge` option in [arguments], in the
  /// `--ide_bridge=host:port` or `--ide_bridge host:port` form, or `null`
  /// when it isn't given. With several, the last one counts.
  static String? optionValue(List<String> arguments) {
    String? value;
    final String prefix = '$mpIDEBridgeOption=';

    for (int index = 0; index < arguments.length; index++) {
      final String argument = arguments[index];

      if (argument.startsWith(prefix)) {
        value = argument.substring(prefix.length);
      } else if ((argument == mpIDEBridgeOption) &&
          ((index + 1) < arguments.length)) {
        value = arguments[index + 1];
        index++;
      }
    }

    return value;
  }

  @override
  bool operator ==(Object other) =>
      (other is MPIDEBridgeEndpoint) &&
      (other.host == host) &&
      (other.port == port);

  @override
  int get hashCode => Object.hash(host, port);

  @override
  String toString() => 'MPIDEBridgeEndpoint($host:$port)';
}
