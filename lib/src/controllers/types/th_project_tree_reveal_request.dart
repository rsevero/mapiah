// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// A request for the project tree to scroll to rows.
class THProjectTreeRevealRequest {
  /// The rows to show, in tree order.
  final List<String> rowIds;

  /// Increases with every request, so the tree can tell a new request from
  /// one it already handled, even for the same rows.
  final int generation;

  const THProjectTreeRevealRequest({
    required this.rowIds,
    required this.generation,
  });
}
