#!/usr/bin/env bash
# Runs the tests of the experimental Mapiah Multiwindow build with its flavor
# (`flutter test --flavor multiwindow`), where they check what only that build
# does: its flavor, Flutter's multi-window API and the window host and
# platform over its WindowControllers. Every other test runs without a flavor,
# in the regular suite (scripts/test_fast.sh or flutter test), which runs
# these files too. See
# docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
#
# Usage: scripts/test_multiwindow.sh [flutter test args...]
#
# Used by the release and test workflows (.github/workflows/, codemagic.yaml)
# after the regular suite. Add a test file here when it checks something only
# the Multiwindow build does.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

flutter test --flavor multiwindow "$@" \
  test/t4158_mp_multi_window_build_test.dart \
  test/t4159_mp_multi_window_api_test.dart \
  test/t4110_mp_flutter_window_host_test.dart \
  test/t4112_mp_window_controller_platform_test.dart
