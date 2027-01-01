// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:math' as math;

import 'package:flutter/services.dart' show appFlavor;
import 'package:mapiah/src/elements/parts/th_angle_unit_part.dart';
import 'package:mapiah/src/elements/parts/types/th_length_unit_type.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:material_ui/material_ui.dart';

/// mpMinimumInt and mpMaximumInt: the Dart VM's 64-bit limits on Linux, macOS
/// and Windows, and the smaller limits that are exact on the web.
export 'package:mapiah/src/constants/mp_int_limits_native.dart'
    if (dart.library.js_interop) 'mp_int_limits_web.dart';

// Optional release information constants. If empty, they are not shown
// in the About dialog.
const String mpReleaseName = 'Workaholic';
const String mpReleaseURL = 'https://en.wikipedia.org/wiki/Workaholic';

const String thDebugPath =
    '/home/rodrigo/devel/mapiah/test/auxiliary/unused/th2parser';
const bool mpDebugMousePosition = bool.fromEnvironment(
  'debugMousePosition',
  defaultValue: false,
);

const int mpMaximumRestoredWindowDisplayCount = 64;
const double mpMinimumRestoredWindowVisibleLength = 64;

/// The smallest size the user can give a Mapiah window. The project panel
/// overflows at less than about 160 of height; the rest is room for bars and
/// dialogs.
const Size mpMinWindowSize = Size(480, 360);

// Compile-time flag to indicate we built the app as a Flatpak (set with
// `--dart-define=isFlatpak=true` when building). Defaults to false.
const bool mpIsFlatpak = bool.fromEnvironment('isFlatpak', defaultValue: false);

// Compile-time flag to indicate we built the app as an AppImage (set with
// `--dart-define=isAppImage=true` when building). Defaults to false.
const bool mpIsAppImage = bool.fromEnvironment(
  'isAppImage',
  defaultValue: false,
);

/// The build flavor of the experimental Mapiah Multiwindow build
/// (`flutter build <platform> --flavor multiwindow`). See
/// `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`.
const String mpMultiWindowFlavor = 'multiwindow';

/// Whether this is the Mapiah Multiwindow build. A compile-time constant, so
/// the regular build doesn't contain the multi-window code.
const bool mpMultiWindowBuild = appFlavor == mpMultiWindowFlavor;

/// The main window's size when the Multiwindow build starts.
const Size mpMultiWindowMainWindowSize = Size(1280, 720);

/// The smallest size the user can give a popped-out overlay window of the
/// Mapiah Multiwindow build, as [mpMinWindowSize]: its title row, with some of its
/// content, which scrolls.
const Size mpMultiWindowMinPanelSize = Size(180, 120);

/// The edges and corners that resize a popped-out window without the
/// system's title bar, on Linux, and the line around it.
const double mpPanelResizeEdgeSize = 5.0;
const double mpPanelResizeCornerSize = 12.0;
const Color mpPanelBorderColor = Color(0xFF8C8C8C);

/// Up to this width or height, in logical pixels, a new window doesn't have
/// its real size yet: on Linux it starts with a single physical pixel.
const double mpPlaceholderWindowMaxLength = 1;

// Compile-time flag to indicate we built the app for the Windows installer
// (set with `--dart-define=isWindowsInstaller=true` when building). Defaults
// to false.
const bool mpIsWindowsInstaller = bool.fromEnvironment(
  'isWindowsInstaller',
  defaultValue: false,
);

// Compile-time flag to indicate we built the app for the macOS DMG (set with
// `--dart-define=isMacOSDmg=true` when building). Defaults to false.
const bool mpIsMacOSDmg = bool.fromEnvironment(
  'isMacOSDmg',
  defaultValue: false,
);

// What the file `data/package` of the AUR package, the deb, the rpm and the
// tar.xz says:
// see MPPlatform.linuxPackageMarker. Keep them in step with
// packaging/linux/aur/PKGBUILD.in and packaging/linux/native/build_packages.sh.
const String mpLinuxPackageMarkerAur = 'aur';
const String mpLinuxPackageMarkerDeb = 'deb';
const String mpLinuxPackageMarkerRpm = 'rpm';
const String mpLinuxPackageMarkerTarball = 'tarball';

// Debug compile-time flag to force showing the new version dialog even
// when the remote version is not newer. Set with
// `--dart-define=debugAlwaysShowVersions=true` for debugging.
const bool mpDebugAlwaysShowVersions = bool.fromEnvironment(
  'debugAlwaysShowVersions',
  defaultValue: false,
);

// Debug constant to override the current version used when comparing to the
// newest version available. If empty, the actual current version is used.
const String mpDebugNewVersionInterfaceCurrentVersion = '';

// When true, debug builds also record and send telemetry, which they otherwise
// never do. Needed to try the telemetry in a debug build: combine it with
// debugTelemetryLogOnly=true to send nothing to the production server.
// Set with `--dart-define=debugTelemetryInDebugBuilds=true`.
const bool mpDebugTelemetryInDebugBuilds = bool.fromEnvironment(
  'debugTelemetryInDebugBuilds',
  defaultValue: false,
);

// When true, telemetry HTTP calls (submit, opt-in, opt-out) are replaced by
// console log output. No network traffic is produced. Useful for verifying the
// full telemetry pipeline without touching the production server.
// Set with `--dart-define=debugTelemetryLogOnly=true`.
const bool mpDebugTelemetryLogOnly = bool.fromEnvironment(
  'debugTelemetryLogOnly',
  defaultValue: false,
);

// When true, the telemetry consent dialog is always shown on startup regardless
// of whether the user has already made a choice. Useful for iterating on the
// dialog UI without clearing SharedPreferences between runs.
// Set with `--dart-define=debugTelemetryAlwaysShowConsent=true`.
const bool mpDebugTelemetryAlwaysShowConsent = bool.fromEnvironment(
  'debugTelemetryAlwaysShowConsent',
  defaultValue: false,
);

// When true, the telemetry consent dialog is never shown on startup, so tests
// and scripted runs can start Mapiah in a clean state without answering it.
// No choice is stored, so no telemetry is sent. Takes precedence over
// debugTelemetryAlwaysShowConsent. The dialog can still be opened from
// Settings.
// Set with `--dart-define=debugTelemetrySkipConsent=true`.
const bool mpDebugTelemetrySkipConsent = bool.fromEnvironment(
  'debugTelemetrySkipConsent',
  defaultValue: false,
);

// When non-empty, overrides the stored Internal_TelemetryCurrentDate with this
// value on every _tryRolloverAndSend call so that day rollover always fires.
// Use any date in the past, e.g. '2000-01-01'.
// Change this value directly in source to activate; leave empty in production.
const String mpDebugTelemetryOverrideDate = '';

// When true, logs every step of the telemetry pipeline (rollover detection,
// record building, HTTP request/response, timer events, and individual event
// recording). Does NOT suppress real HTTP calls — combine with
// debugTelemetryLogOnly=true to log everything without hitting the server.
// Set with `--dart-define=debugTelemetryVerbose=true`.
const bool mpDebugTelemetryVerbose = bool.fromEnvironment(
  'debugTelemetryVerbose',
  defaultValue: false,
);

const String mpHelpPagePath = 'assets/help';

const String mpCommentChar = '#';
const String mpDecimalSeparator = '.';
const String mpUnixLineBreak = '\n';
const String mpWindowsLineBreak = '\r\n';
const String mpCarriageReturn = '\r';
const int mpSpaceByte = 0x20;
const int mpTabByte = 0x09;
const int mpLineFeedByte = 0x0A;
const int mpCarriageReturnByte = 0x0D;
const int mpCommentCharCode = 0x23;
const int mpDoubleQuoteCharCode = 0x22;
const int mpOpenBracketCharCode = 0x5B;
const int mpCloseBracketCharCode = 0x5D;
const int mpBackslashCharCode = 0x5C;

/// The highest character code Therion treats as whitespace (the space): it
/// splits words at every byte up to it. See [mpWhitespaceChars].
const int mpMaxTherionWhitespaceCharCode = 0x20;

/// The largest ASCII character code.
const int mpMaxAsciiCharCode = 0x7F;

const String mpDoubleQuote = '"';
const String mpDoubleQuotePair = r'""';

/// This char is from the private-use chars.
// See [https://www.unicode.org/faq/private_use.html]
const String mpDoubleQuotePairEncoded = '\uE001';

/// Characters the grammars treat as whitespace. As in Therion, which compares
/// each byte with `< 33` when it splits words and strips line ends, that is
/// every character from U+0000 to U+0020: space, tab and the other control
/// characters, including a stray carriage return. The line feed is left out
/// because it ends the line.
const String mpWhitespaceChars =
    ' \t\r\x00\x01\x02\x03\x04\x05\x06\x07\x08\x0B\x0C\x0E\x0F'
    '\x10\x11\x12\x13\x14\x15\x16\x17\x18\x19\x1A\x1B\x1C\x1D\x1E\x1F';

const String mpIndentation = '  ';

const int mpthMaxEncodingLength = 20;
const int mpMaxFileLineLength = 80;

/// The fewest points a line needs to be drawn. A line of a file with fewer is
/// kept only as text.
const int mpMinimumLinePoints = 2;
const int mpMaxDecimalPositions = 6;
const int mpDefaultDecimalPositions = 4;
const int mpDefaultDecimalPositionsAzimuth = 1;
const double mpDefaultSnapOnScreenDistance = 9;
const double mpSnapGridCellSizeFactor = 1.1;

const String mpDefaultEncoding = 'UTF-8';

const String mpNullValueAsString = '!!! property has null value !!!';

const double mpCanvasVisibleMargin = 0.1;
const double mpCanvasOutOfSightMargin = 2.0;
const double mpScrapBackgroundPadding = 0.02;

const double mpRegularZoomFactor = math.sqrt2;
const double mpRoundToFactor = mpRegularZoomFactor - 1;
const double mpFineZoomFactor = mpRoundToFactor / 2 + 1;
const double mpCanvasMovementFactor = 0.1;

/// Screen pixels near each screen edge where a line end doesn't count as
/// visible for "pan to other line end": an end there may be hidden by a
/// button or be too close to the edge to be seen.
const double mpPanToOtherLineEndScreenMargin = 32.0;

/// How much the distance between two fingers on a trackpad must change, as
/// |ln(scale)|, before a two-finger gesture starts zooming: ln(1.05), a 5%
/// change. Avoids zooming during a plain two-finger drag, whose finger
/// distance is never exactly constant.
const double mpTrackpadPinchZoomStartThreshold = 0.04879016416943205;

/// Undoes, on Linux, the scale Flutter's GTK embedder applies to touchpad
/// two-finger drags: it multiplies each GTK scroll delta by 53, the pixels
/// of a mouse wheel tick, while one GTK touchpad delta unit is about 10
/// pixels of finger movement. Without it, the drawing moved about 5 times
/// as far as the fingers.
const double mpLinuxTrackpadPanDeltaCorrection = 10.0 / 53.0;

/// Default and range of the `TH2Edit_TwoFingerDragSpeed` setting, the
/// multiplier of how far a two-finger trackpad drag moves the drawing.
const double mpTwoFingerDragSpeedDefault = 1.0;
const double mpTwoFingerDragSpeedMin = 0.1;
const double mpTwoFingerDragSpeedMax = 10.0;

/// The mouse position stored when the pointer leaves the canvas: far from
/// any drawing, so nothing on the canvas is hovered.
const Offset mpMousePositionOutsideCanvas = Offset(-1000000.0, -1000000.0);
const double mpCanvasRoundFactor = 25.0;

/// Significant digits of the zoom percentage shown in the status bar.
const int mpScalePercentageSignificantDigits = 3;

const double mpImageTransformHandleHitBoxSizeOnScreen = 18.0;
const double mpImageTransformHandleBaseSizeOnScreen = 15.0;
const double mpImageTransformHandleLengthOnScreen = 16.0;
const double mpImageTransformHandleThicknessOnScreen = 10.0;
const double mpImageTransformHandleOffsetOnScreen = 10.0;

/// Tolerances used to decide if a Mapiah image transform is close enough to
/// identity to be saved in the XTherion image insert format.
const double mpImageInsertXTherionScaleTolerance = 1e-4;
const double mpImageInsertXTherionRotationDegTolerance = 1e-3;

const double mpDoubleNextEpsilon = 2.220446049250313e-16;

/// Layout of an IEEE 754 double read as two big-endian unsigned 32-bit words,
/// as `MPNextAfterWeb` reads it: 8 bytes, the high word (sign, exponent and
/// top of the significand) first and the low word at byte 4.
const int mpDoubleByteSize = 8;
const int mpDoubleLowWordByteOffset = 4;
const int mpUint32MaxValue = 0xFFFFFFFF;

const double mpDoubleComparisonEpsilon = 1e-9;
const double mpDoubleComparisonEpsilonSquared =
    mpDoubleComparisonEpsilon * mpDoubleComparisonEpsilon;

/// Smallest *normalized* positive double (DBL_MIN). Note this is different
/// from `double.minPositive` (the smallest positive subnormal value).
const double mpDoubleMinNormalized = 2.2250738585072014e-308;

const double mpCompleteBezierArcT = 1.0;
const double mpHalfBezierArcPart = 0.5;
const int mpArcBezierLengthSteps = 5;
const int mpSplitBezierCurveAtHalfLengthIterations = 5;
const double mpConvertBezierToStraightFactor = 10.0;

/// Number of evenly spaced samples used to find the Bézier curve parameter t
/// closest to a point before refining it.
const int mpBezierClosestTSamples = 50;

/// Number of halving steps used to refine the Bézier curve parameter t closest
/// to a point after sampling.
const int mpBezierClosestTRefineIterations = 20;

/// Limits of the curve parameter t used when dragging a Bézier curve by a
/// point on it: near the end points the control point offsets grow without
/// bound, so t is kept inside [mpBezierCurveDragMinT, mpBezierCurveDragMaxT].
const double mpBezierCurveDragMinT = 0.05;
const double mpBezierCurveDragMaxT = 0.95;

/// Curve parameter t below which a Bézier curve drag moves only the first
/// control point, and above which ([mpBezierCurveDragOnlySecondControlPointT])
/// it moves only the second one.
const double mpBezierCurveDragOnlyFirstControlPointT = 1.0 / 6.0;
const double mpBezierCurveDragOnlySecondControlPointT = 5.0 / 6.0;

/// Degree of the cubic Bézier curves used by Therion: the factor 3 in the
/// Bernstein polynomial terms 3t(1-t)² and 3t²(1-t).
const double mpCubicBezierDegree = 3.0;

/// Maximum element nesting depth walked when checking which multiline
/// command is still open at the end of a parsed TH2 file.
const int mpMaxParseNestingDepth = 64;

/// Maximum recursion depth for the Bézier-Bézier AABB subdivision algorithm.
const int mpBezierBezierMaxDepth = 50;

/// AABB size threshold below which the Bézier-Bézier subdivision is considered
/// converged and an intersection point is reported.
const double mpBezierBezierConvergenceThreshold = 1e-6;

/// t-parameter tolerance used to deduplicate intersection results that converged
/// to the same point via different subdivision paths.
const double mpBezierBezierDeduplicationEpsilon = 1e-6;

/// Fraction used to inset connection lines from endpoints (e.g., 1/20).
const double mpConnectionLineInsetFraction = 1.0 / 20.0;

/// Factor for converting Catmull-Rom tangent vectors to cubic Bézier control
/// point offsets. Derived from the cubic Bézier derivative: B'(0) = 3*(P1-P0),
/// so P1 = P0 + tangent/3.
const double mpCatmullRomToBezierHandleFactor = 1.0 / 3.0;

/// Length of the control point handles of the Bézier curve that closes a line,
/// as a fraction of the distance between the end and the start of the line.
const double mpClosingBezierHandleLengthFactor = 1.0 / 3.0;

/// Standard Catmull-Rom centripetal parameter for interior anchor tangent
/// estimation: tangent = 0.5 * (P[i+1] - P[i-1]).
const double mpCatmullRomInteriorTangentFactor = 0.5;

/// Fraction of the average segment length used as the fitting tolerance when
/// converting straight line segments to Bézier curves. This makes the
/// tolerance adapt to the data's geometric scale, enabling meaningful merging
/// of segments regardless of coordinate magnitude.
const double mpStraightToBezierFittingToleranceFraction = 0.1;

const double mpLogN10 = math.ln10;
const double mp45DegreesInRad = math.pi / 4;
const double mp60DegreesInRad = math.pi / 3;
const double mp90DegreesInRad = math.pi / 2;
const double mp180DegreesInRad = math.pi;
const double mp360DegreesInRad = 2 * math.pi;
const double mp1DegreeInRads = math.pi / 180;
const double mp1RadInDegrees = 180 / math.pi;
const double mp1OverPi = 1 / math.pi;
const double mpDegreesInCircle = 360.0;

const double mpLineSimplifyEpsilonOnScreen = 1.0;
const int mpInteractiveLineSimplificationInitialIntensity = 1;
const int mpInteractiveLineSimplificationMaxIntensity = 40;
const double mpInteractiveLineSimplificationDialogWidth = 720;
const double mpJoinLineExtremityToleranceOnScreen = 3.0;
const double mpJoinLineExtremityToleranceOnScreenSquared =
    mpJoinLineExtremityToleranceOnScreen * mpJoinLineExtremityToleranceOnScreen;

/// Minimum distance, in logical screen pixels, between two consecutive
/// accepted samples while capturing a freehand line stroke. This is an
/// input-gesture concern and intentionally stays in screen space regardless
/// of the current zoom.
const double mpFreehandMinimumSampleSpacingOnScreen = 1.0;

/// Minimum length, in logical screen pixels, a committed freehand stroke's
/// raw bounding diagonal must reach for a line to be created. Shorter
/// drags are treated as an accidental tap and create nothing.
const double mpFreehandMinimumCommittedStrokeLengthOnScreen = 5.0;

/// Maximum number of samples retained in a freehand stroke's in-memory
/// buffer. When reached, the buffer is compacted (see
/// `TH2FileEditFreehandLineCreationController`) rather than truncating the
/// stroke, keeping every compaction loop bounded for arbitrarily long
/// stylus gestures.
const int mpFreehandMaximumSampleCount = 200000;

/// Divisor applied to a freehand stroke's raw bounding-box largest
/// dimension to obtain the Douglas-Peucker simplification epsilon, matching
/// SexyTopo's `Space2DUtils` behavior. Deliberately independent of zoom.
const double mpFreehandSimplificationExtentDivisor = 500.0;

/// Absolute floor, in canvas/data units, for the freehand simplification
/// epsilon, matching SexyTopo's `Space2DUtils` behavior. Prevents a
/// vanishingly small or empty bounding box from producing a near-zero
/// epsilon that keeps every raw sample.
const double mpFreehandMinimumSimplificationEpsilon = 0.001;

const double mpMinimumSizeForDrawing = 10.0;

const int mpFirstMPIDForTH2Files = -1;
const int mpFirstMPIDForElements = 1;

/// The `windowID` of the main workspace window, which holds the startup
/// work and can't be closed: see
/// `docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`.
const int mpMainWorkspaceWindowID = 0;

const double mpDesiredSegmentLengthOnScreen = 15.0;

const int mpMaximumPathMetricContours = 10000;
const int mpMaximumPathMetricSamplesPerContour = 100000;
const double mpRandomMinimumNonZeroValue = 1e-12;

/// Therion MetaPost pen widths, expressed as a fraction of one symbol unit
/// (`u`). See `PenA`..`PenX` in therion-mpost/therion.mp.
// Therion SBE lines (`uSBE.mp`'s `l_*_SBE` macros), in units of `u`.

/// `adjust_step` length of `l_abyssentrance_SBE`, `l_dripline_SBE`,
/// `l_fault_SBE`, `l_lowceiling_SBE` and `l_pitchimney_SBE`.
const double mpTherionSBEShortElementUnits = 0.5;

/// `adjust_step` length of `l_joint_SBE`.
const double mpTherionSBEJointElementUnits = 1.0;

/// `adjust_step` length of `l_rimstonedam_SBE` and `l_rimstonepool_SBE`.
const double mpTherionSBERimstoneElementUnits = 0.9;

/// `adjust_step` length of `l_walkway_SBE`.
const double mpTherionSBEWalkwayElementUnits = 0.2;

/// Half the length of `SBE_Tick`, `(0,0.1u) -- (0,-0.1u)`, across the line.
const double mpTherionSBECrossTickHalfUnits = 0.1;

/// Length of `SBE_T`/`SBE_Tsmall`, `(0,0) -- (0,-0.1u)`, on the line's left.
const double mpTherionSBESideTickUnits = 0.1;

/// Length of `l_pitchimney_SBE`'s `SBE_Tlarge`, `(0,0) -- (0,-0.175u)`.
const double mpTherionSBEPitChimneyLongTickUnits = 0.175;

/// `l_fault_SBE`'s `distance`: how far left of the line its marks are.
const double mpTherionSBEFaultOffsetUnits = 0.2;

/// Half the length of `l_fault_SBE`'s `SBE_Dot`, `(0,-0.05u) -- (0,0.05u)`.
const double mpTherionSBEFaultDotHalfUnits = 0.05;

/// `l_walkway_SBE`'s `distance`: how far each dash is from the line.
const double mpTherionSBEWalkwayOffsetUnits = 0.1;

/// A cap on the elements drawn along one SBE line, so a huge line at a tiny
/// symbol unit can't stall a repaint.
/// `pillar_main_SBE`'s `borderWidth`: how far into the area its white band
/// reaches, in units of `u`.
const double mpTherionSBEPillarBandUnits = 0.3;

/// `a_pillarwithcurtains_SBE`'s curtain spacing (`adjust_step` length), in
/// units of `u`.
const double mpTherionSBECurtainElementUnits = 0.5;

/// Points sampled along a border line to tell which side is its inside.
const int mpTherionSBEOrientationSamples = 64;

const int mpTherionSBEMaximumLineElements = 20000;

/// `l_chimney_NZSS` puts a dot every `0.25u`, from the line's start to its end.
const double mpTherionNZSSChimneyStepUnits = 0.25;

/// `l_chimney_NZSS`'s dot is the segment `(0.20u,-0.20u) -- (0.21u,-0.21u)`
/// in the line's frame: this far ahead and to the right of the line...
const double mpTherionNZSSChimneyDotStartUnits = 0.2;

/// ...to this far.
const double mpTherionNZSSChimneyDotEndUnits = 0.21;

/// `l_wall_presumed_NZSS` repeats one dash and one V every `1.5u`.
const double mpTherionNZSSWallPresumedStepUnits = 1.5;

/// `l_wall_presumed_NZSS`'s V reaches `0.2u` back and ahead along the line...
const double mpTherionNZSSWallPresumedVHalfWidthUnits = 0.2;

/// ...and `0.4u` to the line's right, from its apex on the line.
const double mpTherionNZSSWallPresumedVDepthUnits = 0.4;

/// One PostScript point (bp) in `u`, at Therion's default `1:200` layout
/// scale (`thlayout.cxx`'s `scale = 0.005`), where `therion.mp`'s
/// `initialize` sets `u` to `12bp`. Therion sizes dash patterns and
/// arrowheads in bp (times `optical_zoom`, `1` at the layout's own scale),
/// so their size relative to `u` depends on the scale; Mapiah draws them as
/// Therion does at its default scale.
const double mpTherionBpUnits = 1 / 12;

/// plain.mp's `evenly` (`dashpattern(on 3 off 3)`): each dash and each gap
/// is `3bp`.
const double mpTherionEvenlyDashUnits = 3 * mpTherionBpUnits;

/// plain.mp's `withdots` (`dashpattern(off 2.5 on 0 off 2.5)`): one dot of
/// the pen's diameter every `5bp`, the first `2.5bp` from the start.
const double mpTherionWithDotsPitchUnits = 5 * mpTherionBpUnits;

const double mpTherionPenA = 0.1;
const double mpTherionPenB = 0.07;
const double mpTherionPenC = 0.05;
const double mpTherionPenD = 0.035;
const double mpTherionPenX = 0.12;

/// `l_slope_SKBB`'s alternate ticks are this fraction of the full length.
const double mpTherionSlopeShortTick = 0.333;

/// `l_slope_BCRA`'s triangles are `mojkrok / 2.5` wide to each side.
const double mpTherionSlopeBCRABaseDivisor = 2.5;

/// `l_gradient_BCRA`'s arrows start and end `u / 3` inside their segment.
const double mpTherionGradientBCRAInsetUnits = 1 / 3;

/// `l_gradient_BCRA`'s arrows are `.25u` wide to each side at their base.
const double mpTherionGradientBCRAHalfWidthUnits = 0.25;
const double mpTherionAreaPatternTileUnitPixels = 100.0;

/// `pattern_water_UIS`'s lines are `.18u` apart.
const double mpTherionUISWaterSpacingUnits = 0.18;

/// `pattern_water_UIS` and `pattern_sump_UIS` draw with
/// `pensquare scaled (0.02u)`.
const double mpTherionUISWaterPenUnits = 0.02;

/// `pattern_sump_UIS`'s grid lines are `.27u` apart: its step is its
/// `.25u` picture's bounding box, pen included.
const double mpTherionUISSumpSpacingUnits = 0.27;

/// SKBB scatter tiles repeat after this many of their macro's steps.
const int mpTherionSKBBScatterCount = 4;

/// `a_sand_UIS` tiles repeat after this many of its `u` steps.
const int mpTherionUISSandGridSize = 4;

/// `pattern_debris_SKBB`'s step, its picture's bounding box: 19.27025bp by
/// 17.84834bp at `u` = 12bp.
const double mpTherionUISDebrisCellXUnits = 19.27025 / 12;
const double mpTherionUISDebrisCellYUnits = 17.84834 / 12;
const double mpTherionUISMoonmilkCellXUnits = 1.0;
const double mpTherionUISMoonmilkCellYUnits = 0.6;
const double mpTherionUISMoonmilkStaggerXUnits = 0.5;
const double mpTherionUISMoonmilkStaggerYUnits = 0.3;
const double mpTherionUISMoonmilkControlLengthFactor = 2 / 3;
const double mpTherionUISMoonmilkLineStepUnits = 0.3;
const double mpTherionUISMoonmilkLineAngleOffsetDegrees = 80;
const double mpTherionUISSmallTStepUnits = 0.8;
const double mpTherionUISSmallTStemLengthUnits = 0.2;
const double mpTherionUISSmallTCapHalfStepFactor = 0.3;
const double mpTherionUISPitFloorStepTickStepUnits = 0.25;
const double mpTherionUISPitFloorStepTickLengthUnits = 0.2;
const List<double> mpTherionUISMoonmilkScallopXUnits = <double>[
  -0.5,
  -0.1666,
  0.1666,
  0.5,
];

/// `pattern_debris_SKBB`'s strokes: angle in degrees and centre in `u`.
const List<(double, double, double)> mpTherionUISDebrisTicks =
    <(double, double, double)>[
      (-40.0, 0.2, 0.3),
      (70.0, 0.9, 1.5),
      (20.0, 1.5, 0.8),
    ];
const int mpMaximumRandomSeed = 0x3fffffff;

const Set<String> mpImageTransformHandleTypesWithoutXScaling = <String>{
  'topCenter',
  'bottomCenter',
};

const Set<String> mpImageTransformHandleTypesWithoutYScaling = <String>{
  'centerLeft',
  'centerRight',
};

const double mpDesiredGraphicalScaleScreenPointLength = 200.0;
const double mpGraphicalScalePadding = 20.0;
const double mpGraphicalScaleUptickLength = 8.0;
const double mpGraphicalScaleFontSize = 12.0;

const THLengthUnitType thDefaultLengthUnit = THLengthUnitType.meter;
final String thDefaultLengthUnitAsString = thDefaultLengthUnit.name;
const THAngleUnitType thDefaultAngleUnit = THAngleUnitType.degree;
final String thDefaultAngleUnitAsString = thDefaultAngleUnit.name;
const double mpAzimuthConstraintAngle = 15.0;

// keyword . a sequence of A-Z, a-z, 0-9 and _-/ characters (not starting with ‘-’).
final RegExp mpKeywordRegex = RegExp(r'^[a-zA-Z0-9_][a-zA-Z0-9_-]*$');

// ext keyword . keyword that can also contain +*.,’ characters, but not on the first
// position.
final RegExp mpExtKeywordRegex = RegExp(
  r'''^[a-zA-Z0-9_][a-zA-Z0-9_+*.,'-]*$''',
);

// date . a date (or a time interval) specification in the format
// YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]] [- YYYY[.MM[.DD[@HH[:MM[:SS[.SS]]]]]]]
// or ‘-’ to leave a date unspecified.
final RegExp mpDatetimeRegex = RegExp(
  r'^(?<year>\d{4}(\.(?<month>(0[1-9]|1[0-2]))(\.(?<day>(0[1-9]|[12][0-9]|3[01]))(\@(?<hour>(0[0-9]|1[0-9]|2[0-4]))(\:(?<minute>(0[0-9]|[1-5][0-9]))(\:(?<second>(0[0-9]|[1-5][0-9]))(\.(?<fractional>(0[0-9]|[1-5][0-9])))?)?)?)?)?)?)$',
);

const String mpConfigDirectory = 'Config';
const String mpMainDirectory = 'Mapiah';
const String mpProjectsDirectory = 'Projects';

/// The folder, inside each platform's folder for application state, that
/// holds the auto save backups (`MPDirectoryAux.autosave`, see
/// `docs/plans/2026-12-08-auto-save-backups.md`, decision 3).
const String mpAutosaveDirectory = 'Autosave';

const String mpMainConfigFilename = 'mapiah.toml';
const String mpDefaultLocaleID = 'sys';
const String mpEnglishLocaleID = 'en';
const String mpPathEnvironmentVariableName = 'PATH';
const String mpPathEnvironmentEntrySeparatorUnix = ':';
const String mpPathEnvironmentEntrySeparatorMacOS =
    mpPathEnvironmentEntrySeparatorUnix;
const String mpPathEnvironmentEntrySeparatorWindows = ';';
const String mpWindowsExecutableExtension = '.exe';
const String mpTherionExecutableName = 'therion';
const String mpTherionLogFileName = 'therion.log';
const String mpTherionWindowsExecutableName =
    '$mpTherionExecutableName$mpWindowsExecutableExtension';
const String mpTherionDefaultExecutableCommand = mpTherionExecutableName;
const String mpEnvironmentHome = 'HOME';
const String mpEnvironmentHomeDrive = 'HOMEDRIVE';
const String mpEnvironmentHomePath = 'HOMEPATH';
const String mpTherionHomeFolderName = '.therion';
const String mpTherionWindowsDefaultSearchFolder = 'C:/Program files/Therion';
const List<String> mpTherionUnixDefaultSearchFolders = <String>[
  '/usr/share/therion',
  '/usr/local/share/therion',
];
const String mpTherionPrintEncodingsArgument = '--print-encodings';
const String mpFlatpakSpawnExecutableName = 'flatpak-spawn';
const String mpFlatpakSpawnHostArgument = '--host';
const String mpFlatpakSpawnDirectoryFlag = '--directory';
const String mpFlatpakSandboxSafeWorkingDirectory = '/';
const String mpTherionVersionArgument = '--version';
const String mpSettingsMainSection = 'Main';
const String mpSettingsTherionSection = 'Therion';
const String mpSettingsTH2EditSection = 'TH2Edit';
const String mpSettingsTextEditorSection = 'TextEditor';
const String mpSettingsProjectTreeSection = 'ProjectTree';
const String mpSettingsInternalSection = 'Internal';
const String mpSettingsStringListSeparator = ', ';

/// Default, minimum and maximum of the `Main_RecentProjectsCount` setting:
/// how many projects the recent projects list keeps.
const int mpRecentProjectsDefaultCount = 5;
const int mpRecentProjectsMinCount = 1;
const int mpRecentProjectsMaxCount = 20;

/// Default, minimum and maximum of the `Main_AutoSaveIntervalMinutes`
/// setting: the minutes between auto save backups; 0 turns them off. See
/// `docs/plans/2026-12-08-auto-save-backups.md`, decision 5.
const int mpAutosaveDefaultIntervalMinutes = 2;
const int mpAutosaveMinIntervalMinutes = 0;
const int mpAutosaveMaxIntervalMinutes = 60;

/// The scrap of the new file a recovered `.th2` backup without an existing
/// original is put in; the backup's text replaces it at once.
const String mpAutosaveRecoveredNewFileScrapTHID = 'scrap1';

/// A recovered text file whose project can't be opened is written next to
/// its original as `<name><suffix><backup time>`, the time formatted with
/// the timestamp format, e.g. `cave.th.recovered-20261209-103000`.
const String mpAutosaveRecoveredCopySuffix = '.recovered-';
const String mpAutosaveRecoveredCopyTimestampFormat = 'yyyyMMdd-HHmmss';

/// The width of the auto save recovery dialog.
const double mpAutosaveRecoveryDialogWidth = 640;

/// How many projects Mapiah remembers the way of showing the project tree of,
/// and what separates it from the project's path in the setting.
const int mpProjectTreeViewsMaxCount = 200;
const String mpProjectTreeViewSeparator = ':';

/// The folder shown for a recent project inside the home folder starts with
/// this, on Linux and macOS.
const String mpRecentProjectsHomeFolderAbbreviation = '~';

const double mpTherionRunDialogWidth = 900;
const double mpTherionRunDialogHeight = 600;
const double mpTherionRunDialogSpacing = 12;

/// The Run Therion dialog's content padding, AlertDialog's default except at
/// the bottom, where MPDialogBottomWidget spans the dialog's full width.
const EdgeInsets mpTherionRunDialogContentPadding = EdgeInsets.fromLTRB(
  24,
  16,
  24,
  0,
);
const double mpTherionRunStatusBoxMinWidth = 120;
const double mpTherionRunOutputBorderWidth = 1;
const double mpTherionRunIssuesListHeight = 120;

/// Maximum height of the broken-file warning of the Run Therion dialog;
/// its path list scrolls beyond it.
const double mpTherionRunBrokenFilesWarningMaxHeight = 110;
const Duration mpTherionRunScrollAnimationDuration = Duration(
  milliseconds: 250,
);
const Curve mpTherionRunScrollAnimationCurve = Curves.easeInOut;
const int mpTherionLogOlderLimitInMilliseconds = 1500;
final Duration mpTherionLogOlderLimitDuration = Duration(
  milliseconds: mpTherionLogOlderLimitInMilliseconds,
);

/// The Run Therion dialog asks before opening more generated files than this
/// at once.
const int mpTherionGeneratedFilesConfirmThreshold = 5;

/// The extension of log files, never opened as generated files.
const String mpLogFileExtension = '.log';

/// Separates the file names the Run Therion dialog lists in its messages.
const String mpGeneratedFileNamesSeparator = ', ';

/// How long a file picker waits to learn whether its initial directory exists
/// before opening in the operating system's default directory instead. A
/// directory on an unreachable network share can take much longer to answer.
const Duration mpPickerInitialDirectoryCheckTimeout = Duration(seconds: 2);

const Color mpTherionRunStatusBackgroundRunningColor = Colors.yellow;
const Color mpTherionRunStatusBackgroundOkColor = Colors.green;
const Color mpTherionRunStatusBackgroundWarningColor = Colors.orange;
const Color mpTherionRunStatusBackgroundErrorColor = Colors.red;

const Color mpTherionRunOutputWarningColor =
    mpTherionRunStatusBackgroundWarningColor;
const Color mpTherionRunOutputErrorColor =
    mpTherionRunStatusBackgroundErrorColor;

const String mpTherionWarningWord = 'warning';
const String mpTherionErrorWord = 'error';
const String mpTherionOutputSectionDelimiter = '====================';

const double mpFloatingActionIconSize = 32;
const double mpFloatingActionZoomIconSize = 24;
const double mpFloatingStateActionZoomIconSize = 24;
const double mpSmallIconSize = 20;
const double mpFinePixelAdjustment = 1.0;
const double mpDragDropIndicatorHeight = 10.0;
const double mpDragFeedbackOpacity = 0.8;
const double mpButtonSpace = 8;
const double mpAboutDialogSectionSpace = 24;
const double mpDefaultButtonRadius = 8;
const double mpButtonMargin = mpButtonSpace * 4;

/// The bottom status bar of the TH2 file edit page.
const double mpStatusBarHeight = 40.0;
const double mpStatusBarHorizontalPadding = 16.0;

/// Small enough to leave room for the zoom percentage field's text.
const double mpStatusBarVerticalPadding = 4.0;

/// Text the zoom percentage field is never narrower than.
const String mpZoomPercentageFieldMinWidthText = '100';

/// Horizontal padding inside the zoom percentage field, on each side.
const double mpZoomPercentageFieldHorizontalPadding = 4.0;

/// Vertical padding inside the zoom percentage field, above and below.
const double mpZoomPercentageFieldVerticalPadding = 2.0;

const double mpZoomPercentageFieldCursorWidth = 2.0;

/// Gap Flutter's text fields keep before the cursor (`kCaretGap`).
const double mpTextFieldCaretGap = 1.0;

/// Shown after the number in the zoom percentage field.
const String mpZoomPercentageSuffix = '%';

const double mpResponsiveAppBarExpandedActionsMinWidth = 600;
const double mpResponsiveAppBarOverflowMenuMinWidth = kMinInteractiveDimension;
const double mpOverlayWindowPadding = 16;

/// The parts of [mpOverlayWindowPadding] around a title that stays in view and
/// around what scrolls below it.
const EdgeInsets mpOverlayWindowTitlePadding = EdgeInsets.fromLTRB(
  mpOverlayWindowPadding,
  mpOverlayWindowPadding,
  mpOverlayWindowPadding,
  0,
);
const EdgeInsets mpOverlayWindowBelowTitlePadding = EdgeInsets.fromLTRB(
  mpOverlayWindowPadding,
  0,
  mpOverlayWindowPadding,
  mpOverlayWindowPadding,
);

/// The icons of the pop out, put back and close buttons in an overlay
/// window's title (detachable tabs phase 3A, step 7D).
const double mpOverlayWindowTitleButtonIconSize = 18;
const double mpOverlayWindowCornerRadius = 18;

/// The corners of a popped-out window on Linux, where Mapiah draws them: the
/// ones it would have in the drawing area.
const BorderRadius mpPanelBorderRadius = BorderRadius.all(
  Radius.circular(mpOverlayWindowCornerRadius),
);
const double mpOverlayWindowBlockPadding = 12;
const double mpOverlayWindowBlockCornerRadius = 14;
const double mpOverlayWindowBlockElevation = 2;

/// The corners of a file tab's context menu, as those of the blocks of an
/// overlay window.
const double mpTabContextMenuCornerRadius = mpOverlayWindowBlockCornerRadius;
const double mpOverlayWindowOutsidePadding = 32;

/// The line that shows where a dragged file tab lands, and the space around
/// it.
const double mpTabDropMarkerWidth = 2;
const double mpTabDropMarkerSpace = 40;

/// Added to the size of a popped-out overlay window's content: its native
/// window has a whole number of pixels, so it can lose up to one.
const double mpPanelSizeRoundingMargin = 1;

/// Left free of the screen by the largest popped-out overlay window, for its
/// title bar and the taskbar.
const double mpPanelScreenMargin = 100;
const double mpSwitchScaleFactor = 0.7;
const int mpTileWidgetOnHoverAlpha = 50;
const double mpTileWidgetEdgeInset = 12;
const double mpTileWidgetEdgeInsetDense = 8;
const EdgeInsets mpOverlayWindowBlockEdgeInsets = EdgeInsets.only(
  top: mpOverlayWindowBlockPadding,
  bottom: mpOverlayWindowBlockPadding / 2,
  left: mpOverlayWindowBlockPadding,
  right: mpOverlayWindowBlockPadding,
);
// Extra padding adjustments used by specific overlay blocks when they need
// slightly different spacing to visually align with sibling blocks.
const double mpOverlayWindowBlockExtraLeftPadding = 8.0;
const double mpOverlayWindowBlockExtraBottomPadding = 8.0;
const double mpOverlayWindowMinWidth = 180;
const double mpCompactHelpDialogMaxWidth = 640;

/// The largest second-level window of a popped-out overlay window (phase 3A,
/// step 7C2) shown as a popup, which fits its content up to it. Only the
/// screen limits a satellite window, which fits its content too.
const Size mpSubPanelMaxSize = Size(320, 480);

/// On Linux, how long no window of a popup's group may be active before the
/// popup hides: going from one of them to another leaves none active for a
/// moment.
const Duration mpPopupHideDelay = Duration(milliseconds: 100);

/// How long a closed window's view stays in memory on Linux, for Flutter to
/// end the handling of the key that closed it.
const Duration mpClosedWindowKeepDuration = Duration(seconds: 5);

/// The width and height of a window that fits its content are multiples of
/// this, a whole number of the screen's pixels with Windows' usual scales
/// (125%, 150%, 175%), so none is cut by a fraction of a pixel.
const double mpContentSizedPanelStep = 4;
const double mpSettingsPageOuterPadding = 16;
const double mpSettingsPageSectionSpacing = 12;
const double mpSettingsPageCardPadding = 12;
const double mpSettingsPageFieldSpacing = 8;
const double mpSettingsPageButtonSpacing = 8;
const double mpSettingsEditableFieldMinWidth = 320;

/// The size of the up and down buttons of `MPIntSpinBoxWidget`.
const double mpIntSpinBoxButtonHeight = 22;
const double mpIntSpinBoxButtonWidth = 32;
const double mpIntSpinBoxButtonIconSize = 22;

/// The height of the text editor font list on the settings page.
const double mpSettingsTextEditorFontMenuHeight = 320;
const double mpSketchFilenameFieldWidth = 520;

/// What a menu needs beside the text of its items, with its margins in the
/// window.
const double mpSketchImageMenuItemMargin = 64;

/// The lines that the message below a field can take where a panel makes the
/// field narrower than the message.
const int mpTextFieldErrorMaxLines = 2;
const int mpDefaultMinDigitsForTextFields = 6;
const int mpDefaultMinCharsForTextFields = 10;
const int mpDefaultMaxCharsForTextFields = 20;

const double mpTabBarHeight = 46.0;
const double mpTabCloseIconSize = 14.0;
const double mpTabFileKindIconSize = 16.0;
const double mpTabFileKindIconSpacing = 6.0;
const double mpTabLabelMaxWidth = 160.0;
const double mpFilePropertiesEncodingDropdownMinWidth = 200.0;

const int mpETRSMin = 28;
const int mpETRSMax = 37;
const int mpEPSGESRIMin = 1;
const int mpEPSGESRIMax = 99999;
const int mpUTMMin = 1;
const int mpUTMMax = 60;

const double mpClickDragThreshold = 2.0;
const double mpClickDragThresholdSquared =
    mpClickDragThreshold * mpClickDragThreshold;
const double mpStationHoverTooltipCursorDistance = 12.0;
const double mpStationHoverTooltipScreenMargin = 8.0;
const double mpStationHoverTooltipMaxWidth = 260.0;
const double mpStationHoverTooltipEstimatedMaxHeight = 180.0;
const double mpStationHoverTooltipPadding = 8.0;
const double mpStationHoverTooltipBorderRadius = 4.0;
const double mpStationHoverTooltipOpacity = 0.92;
const double mpStationHoverTooltipFontSize = 12.0;
const double mpStationHoverTooltipTextHeight = 1.2;
const double mpStationHoverTooltipTitleBottomPadding = 4.0;
const double mpDefaultSelectionTolerance = 7.0;
const double mpDefaultNudgeFactor = 2.0;
const double mpDefaultPointRadius = 7.0;
const double mpDefaultLineThickness = 2.0;
const double mpLinePointRadiusToLineThicknessFactor = 2.0;

/// How much of the drawing outside the screen a reused recording of the
/// canvas (see `THElementsPainter`'s `reuseRecording`) also holds, on each
/// side, as a fraction of the screen's width or height: pans within it
/// reuse the recording.
const double mpCanvasRecordingMarginFactor = 0.5;

/// The width and height, in physical pixels, of the tiles a heavy reused
/// recording of the canvas is drawn into for pans (see `THElementsPainter`'s
/// `rasterizeRecording`).
const int mpCanvasTileSize = 512;

/// How many tiles a reused recording keeps at most, each of
/// [mpCanvasTileSize] squared pixels (1 MB at 512): beyond it, those
/// farthest from the screen are dropped. A pan back over the kept ones
/// costs nothing. A drawing area of 3840 by 2160 pixels shows about 40, or
/// 70 with the ring around it that pans make beforehand.
const int mpCanvasTilesMaxCount = 512;

/// As [mpCanvasTileSize], for the zoom loupe. Making an image takes longer the
/// larger it is, however little it draws, and the loupe is small.
const int mpLoupeTileSize = 128;

/// As [mpCanvasTilesMaxCount], for the zoom loupe's magnified tiles, each of
/// [mpLoupeTileSize] squared pixels (64 KB at 128). It shows from 4 to 9 at a
/// device pixel ratio of 1, and up to 25 at 2.5.
const int mpLoupeTilesMaxCount = 384;

/// The size, in bytes (`Picture.approximateBytesUsed`), from which a reused
/// recording of the canvas is drawn into tiles (see `THElementsPainter`'s
/// `rasterizeRecording`). Lighter recordings, of nearly empty drawings, draw
/// about as fast as tiles. It is low because the tiles serve every frame of
/// the window, also those that only move the loupe: drawing the recording
/// of a drawing of some 2,000 lines of text takes about 50 ms each time.
const int mpCanvasRecordingRasterizeMinBytes = 16 * 1024;

/// How long the canvas must stay without being recorded again, as zooms and
/// edits do, before its recording is drawn into tiles (see
/// `THElementsPainter`'s `onTilesNeeded`).
const Duration mpCanvasTilesIdleDelay = Duration(milliseconds: 250);

/// How long after the last step of a zoom the drawing starts to be drawn sharp,
/// in pieces that a new step interrupts. It is shorter than the time between
/// two quick steps of the mouse wheel only when they are slow, as preparing the
/// pieces of a big drawing also takes a while.
const Duration mpCanvasZoomEndDelay = Duration(milliseconds: 100);

/// The most that each piece of the sharp drawing after a zoom draws, in line
/// segments of an XVI sketch. A piece can't be interrupted: with no 3D
/// acceleration, one takes about 25 ms.
const int mpCanvasPieceMaxWeight = 1500;

/// How often the sharp drawing being made after a zoom is shown: each time
/// also delays its end.
const Duration mpCanvasPiecesShowInterval = Duration(milliseconds: 200);

/// How long an element takes to be drawn, about, in [mpCanvasPieceMaxWeight]'s
/// line segments.
const int mpElementDrawingWeight = 3;

/// How far, in logical pixels, the drawing of an image's painter may reach
/// beyond its points and still be drawn when they are outside a reused
/// recording's area. The painters of elements give their own area instead (see
/// `MPElementPainter.cullBounds`).
const double mpCanvasCullingMarginOnScreen = 256.0;

/// How far, in logical pixels, the smoothed edges of an element may reach
/// beyond its `MPElementPainter.cullBounds`.
const double mpElementEdgeMarginOnScreen = 2.0;

/// How far a Therion point symbol may reach from its point, in symbol units.
/// `t4261` draws them all to check it.
const double mpPointSymbolReachInSymbolUnits = 1.5;

/// How far a line's decoration or an area's pattern may reach from the line, in
/// symbol units, besides the `l-size` of a slope. `t4261` draws them all to
/// check it. In a zoomed out drawing, each line that seems to reach far from
/// itself is drawn again for changes far from it.
const double mpLineSymbolReachInSymbolUnits = 0.5;

/// As [mpLineSymbolReachInSymbolUnits], for the decorations with random shapes,
/// different in each line.
const double mpRandomLineSymbolReachInSymbolUnits = 1.0;

/// How far a placeholder shape may reach from its point, in point radii,
/// without its strokes.
const double mpPointShapeReachInRadii = 2.0;

/// How long the tip of a sharp corner of a stroke may be, in stroke widths:
/// what Flutter uses by default, as the strokes of lines and point shapes do.
/// `Paint.strokeMiterLimit` doesn't always say it.
const double mpDefaultStrokeMiterLimit = 4.0;

/// How many lines of `.th2` files keep what their warnings need, by their text:
/// see `TH2FileWarningAux`.
const int mpTH2LineChecksMaxCount = 200000;

/// How many XVI segments share a bounding box for culling.
const int mpXVISegmentsPerCullingChunk = 256;
const double mpTherionLabelAnchorRadiusToLinePointRadiusFactor = 0.75;
const double mpDefaultSnapAngle = 15.0;

/// The symbol unit Therion's point symbols and labels use, in logical screen
/// pixels at every zoom level.
const double mpDefaultPointSymbolUnitOnScreen = 25.0;

/// The symbol unit Therion's line symbols use, in logical screen pixels at
/// every zoom level.
const double mpDefaultLineSymbolUnitOnScreen = 40.0;

/// The symbol unit Therion's area patterns and area painters use, in logical
/// screen pixels at every zoom level: smaller than
/// [mpDefaultLineSymbolUnitOnScreen], so area fills stay fine-grained.
const double mpDefaultAreaSymbolUnitOnScreen = 20.0;
const double mpControlLineThicknessFactor = 0.5;
const double mpControlPointRadiusFactor = 1.5;
const double mpControlPointSelectionToleranceFactor = 1.5;
const double mpSelectedEndControlPointFactor = 1.25;
const double xviPointFactor = 0.5;
const double mpSelectionWindowBorderPaintDashInterval = 5.0;
const double mpSelectionHandleSize = 7.0;
const double mpSelectionHandleThresholdMultiplier = 10.0;
const double mpSelectionHandleSizeAmplifier = 1.5;
const double mpSelectionHandleDistance = 10.0;
const double mpSelectionHandleLineThickness = 2.0;
final Paint mpSelectionHandleFillPaint = Paint()
  ..color = Colors.black
  ..style = PaintingStyle.stroke;
final Paint mpLinePointPaint = Paint()
  ..color = Colors.black
  ..style = PaintingStyle.fill;

/// Line points of a dark line, such as a black one, where
/// [mpLinePointPaint]'s black points wouldn't show.
final Paint mpLinePointOnDarkLinePaint = Paint()
  ..color = Colors.blue
  ..style = PaintingStyle.fill;

/// A line whose color's luminance is below this is dark: its line points use
/// [mpLinePointOnDarkLinePaint].
const double mpDarkLineLuminanceThreshold = 0.2;
final Paint mpTherionLabelAnchorPaint = Paint()
  ..color = Colors.orange
  ..style = PaintingStyle.fill;
const double mpWhiteBackgroundIncrease = 1.5;
const double mpOverlayWindowOuterAnchorMargin = 15.0;
const double mpDiamondLongerDiagonalRatio = math.sqrt2;
const int mpAreaFillTransparency = 30;

/// The alpha of the fill of a selected area: stronger than
/// [mpAreaFillTransparency], but still showing what is under the area.
const int mpSelectedAreaFillTransparency = 80;

/// Default, minimum and maximum of the `TH2Edit_AreaPatternOpacityPercent`
/// setting: the opacity, in percent, of a Therion area's fill (its
/// background clean, pattern or painted shapes), with or without a
/// background, so what lies beneath the area shows through. Therion's
/// default layout (`transparency on`, `opacity 0.75`) draws `thclean` at
/// 75%; Mapiah's default is less, so what lies beneath is easier to see
/// while editing.
const int mpAreaPatternOpacityDefaultPercent = 35;
const int mpAreaPatternOpacityMinPercent = 0;
const int mpAreaPatternOpacityMaxPercent = 100;
const int mpScrapBackgroundFillTransparency = 15;

const double mpLineDirectionTickLength = 10.0;

/// How much longer the direction ticks of a selected line are, and the first
/// tick of any line.
const double mpLongLineDirectionTickFactor = 1.5;
const double mpAverageTangentDelta = 0.1;
const int mpLineSegmentsPerDirectionTick = 5;
const double mpXVILineThickness = 1.0;

const double mpSqrt2 = math.sqrt2;
final double mpSqrt3 = math.sqrt(3);
final double mpSqrt3Over2 = mpSqrt3 / 2;

const String mpMainConfigSection = 'Main';
const String mpMainConfigLocale = 'Locale';
const String mpFileEditConfigSection = 'FileEdit';
const String mpFileEditConfigSelectionTolerance = 'SelectionTolerance';
const String mpFileEditConfigPointRadius = 'PointRadius';
const String mpFileEditConfigLineThickness = 'LineThickness';

final Paint mpSelectionWindowFillPaint = Paint()
  ..color = Colors.redAccent.withValues(alpha: 0.3)
  ..style = PaintingStyle.fill;
final Paint mpSelectionWindowBorderPaint = Paint()
  ..color = Colors.blue
  ..style = PaintingStyle.stroke;
const double mpSelectionWindowBorderPaintStrokeWidth = 2;

const double mpCompass45DegreeLineFactor = 0.87;
const double mpCompass90DegreeLineFactor = 0.68;
const double mpCompassArrowBaseLengthFactor = 0.78;
const double mpCompassArrowBodyWidthFactor = 2.0;
const double mpCompassArrowScreenBodyWidth = 3.0;
const double mpCompassArrowHeadReferenceLengthOnScreen = 18.0;
const double mpCompassArrowSideFactor = 0.5;
const double mpCompassArrowTipBaseFactor = 0.5;
const double mpCompassBoxSizeFactor = 0.8;
const double mpCompassCardinalDirectionsFontSizeFactor = 0.1;
const double mpCompassCardinalDirectionsTextOffsetFactor = 0.83;
const double mpCompassCentralCircleFactor = 0.3;
const double mpSlopeLinePointDefaultLSize = 40.0;

/// The `l-size` and `orientation` arrow of the slope line points, with the
/// measures of xTherion's: the width of its line and those of Tk's arrow heads.
const double mpLSizeOrientationArrowDefaultLengthOnScreen = 30.0;
const double mpLSizeOrientationArrowBodyHalfWidthOnScreen = 2.5;
const double mpLSizeOrientationArrowHeadHalfWidthOnScreen = 5.5;
const double mpLSizeOrientationArrowHeadNeckLengthOnScreen = 8.0;
const double mpLSizeOrientationArrowHeadLengthOnScreen = 10.0;
const int mpLSizeOptionDecimalPlaces = 1;
const int mpOrientationOptionDecimalPlaces = 1;

const double mpCentimeterToMeter = 0.01;
const double mpMeterToCentimeter = 100.0;
const double mpInchToCentimeter = 2.54;
const double mpFeetToInch = 12.0;
const double mpYardToFeet = 3.0;

const double mpMeterToInch = mpMeterToCentimeter / mpInchToCentimeter;
const double mpFeetToCentimeter = mpFeetToInch * mpInchToCentimeter;
const double mpMeterToFeet = mpMeterToCentimeter / mpFeetToCentimeter;
const double mpYardToCentimeter =
    mpYardToFeet * mpFeetToInch * mpInchToCentimeter;
const double mpMeterToYard = mpMeterToCentimeter / mpYardToCentimeter;
const double mpInchToMeter = mpInchToCentimeter / mpMeterToCentimeter;
const double mpFeetToMeter = mpFeetToCentimeter / mpMeterToCentimeter;
const double mpYardToMeter = mpYardToCentimeter / mpMeterToCentimeter;
const double mpCentimeterToInch = 1 / mpInchToCentimeter;
const double mpCentimeterToFeet = 1 / mpFeetToCentimeter;
const double mpCentimeterToYard = 1 / mpYardToCentimeter;
const double mpInchToFeet = 1 / mpFeetToInch;
const double mpYardToInch = mpFeetToInch * mpYardToFeet;
const double mpInchToYard = 1 / mpYardToInch;
const double mpFeetToYard = 1 / mpYardToFeet;

const Map<THLengthUnitType, Map<THLengthUnitType, double>>
lengthConversionFactors = {
  THLengthUnitType.centimeter: {
    THLengthUnitType.feet: mpCentimeterToFeet,
    THLengthUnitType.inch: mpCentimeterToInch,
    THLengthUnitType.meter: mpCentimeterToMeter,
    THLengthUnitType.yard: mpCentimeterToYard,
  },
  THLengthUnitType.feet: {
    THLengthUnitType.centimeter: mpFeetToCentimeter,
    THLengthUnitType.inch: mpFeetToInch,
    THLengthUnitType.meter: mpFeetToMeter,
    THLengthUnitType.yard: mpFeetToYard,
  },
  THLengthUnitType.inch: {
    THLengthUnitType.centimeter: mpInchToCentimeter,
    THLengthUnitType.feet: mpInchToFeet,
    THLengthUnitType.meter: mpInchToMeter,
    THLengthUnitType.yard: mpInchToYard,
  },
  THLengthUnitType.meter: {
    THLengthUnitType.centimeter: mpMeterToCentimeter,
    THLengthUnitType.feet: mpMeterToFeet,
    THLengthUnitType.inch: mpMeterToInch,
    THLengthUnitType.yard: mpMeterToYard,
  },
  THLengthUnitType.yard: {
    THLengthUnitType.centimeter: mpYardToCentimeter,
    THLengthUnitType.feet: mpYardToFeet,
    THLengthUnitType.inch: mpYardToInch,
    THLengthUnitType.meter: mpYardToMeter,
  },
};

const double mpDefaultTH2FileScale = 1.0;
const THLengthUnitType mpDefaultTH2FileLengthUnit = THLengthUnitType.meter;

const THPointType thDefaultPointType = THPointType.station;
const THLineType thDefaultLineType = THLineType.wall;
const THAreaType thDefaultAreaType = THAreaType.water;

const String mpUnsetOptionID = 'UNSET';
const String mpUnrecognizedOptionID = 'UNRECOGNIZED';
const String mpNonMultipleChoiceSetID = 'SET';

const String thPointHeightValuePresumedPlus = '+?';
const String thPointHeightValuePresumedMinus = '-?';

const String mpScrapFromFileTHID = 'FROM_FILE';
const String mpScrapFreeTextTHID = 'FREE_TEXT';

const String mpUnknownPLAType = 'unknown';
const String mpPLATypeSubtypeSeparator = ':';
const String mpSubtypeIDSeparator = '|';
const String mpLastUsedAreaLineAreaPrefix = 'area';
const String mpLastUsedAreaLineLinePrefix = 'line';
const String mpToUserOptionsSeparator = ' | ';
const String mpPointSubtypeIDPrefix = 'point$mpSubtypeIDSeparator';
const String mpLineSubtypeIDPrefix = 'line$mpSubtypeIDSeparator';
const String mpAreaSubtypeIDPrefix = 'area$mpSubtypeIDSeparator';

const String mpAreaTHIDPrefix = 'area';
const String mpLineTHIDPrefix = 'line';
const String mpPointTHIDPrefix = 'point';
const String mpScrapTHIDPrefix = 'scrap';

const String mpNewFilePrefix = 'NEW_TH2_FILE';

/// The name Save As suggests for a new `.th2` file with no name to offer.
const String mpUntitledTH2FileName = 'untitled.th2';

const String mpAutomaticMapConnectionPrefix = 'mp-xs-';

const int mpParentMPIDPlaceholder = 0;

const int mpScrapScaleMaxValues = 8;
const String mpScrapScale1ValueID = 'ONE_VALUE';
const String mpScrapScale2ValuesID = 'TWO_VALUES';
const String mpScrapScale8ValuesID = 'EIGHT_VALUES';

const int mpMultipleElementsClickedAllChoiceID = 0;
const int mpMultipleElementsClickedNoneChoiceID = -1;

const int mpMaxLastUsedTypes = 5;
const int mpMaxMostUsedTypes = 5;

const String mpNoSubtypeID = 'NO_SUBTYPE';

const String mpChangelogURL =
    'https://github.com/rsevero/mapiah/blob/main/CHANGELOG.md';
const String mpLicenseURL =
    'https://github.com/rsevero/mapiah/blob/main/LICENSE.md';

/// Mapiah's application ID: the Linux GTK application ID (`APPLICATION_ID`
/// in `linux/CMakeLists.txt`), and the ID of the Flatpak and the AppImage.
/// See `docs/plans/2026-12-08-single-app-id.md`.
const String mpApplicationID = 'org.mapiah.mapiah';

/// The Linux application ID before [mpApplicationID]: settings stored under
/// it are copied once to [mpApplicationID]'s folder.
const String mpLegacyApplicationID = 'io.github.rsevero.mapiah';

const String mpXTherionImageInsertConfigID = 'xth_me_image_insert';
const String mpMapiahImageInsertConfigID = 'image_insert_v1';
const String mpSVGExtension = '.svg';
const String mpXVIExtension = '.xvi';
const String mpXTherionConfigID = '##XTHERION##';
const String mpMapiahConfigID = '##MAPIAH##';
const String mpImageInsertFormatRaster = 'raster';
const String mpImageInsertFormatSVG = 'svg';
const String mpImageInsertFormatXVI = 'xvi';
const String mpStationSourceTherion = 'Therion';
const String mpStationSourceXVI = 'XVI';

const String mpXTherionImageInsertButtonImagePath =
    'assets/icons/change-image-tool.png';
const String mpScrapButtonImagePath = 'assets/icons/change-scrap-tool.png';
const String mpAddPointButtonImagePath =
    'assets/icons/add_element-addPoint.png';
const String mpAddLineButtonImagePath = 'assets/icons/add_element-addLine.png';
const String mpAddAreaButtonImagePath = 'assets/icons/add_element-addArea.png';

// Help page identifiers (match files under assets/help/<lang>/)
const String mpHelpPageKeyboardShortcutsMain = 'keyboard_shortcuts_main';
const String mpHelpPageKeyboardShortcutsEdit = 'keyboard_shortcuts_edit';
const String mpHelpPageNoTherionFound = 'no_therion_found';
const String mpHelpPageMapiahHome = 'mapiah_home_help';
const String mpHelpPageRunTherion = 'run_therion_help';
const String mpHelpPageSettings = 'mp_settings_page_help';
const String mpHelpPageTh2FileEdit = 'th2_file_edit_page_help';

const int mpAddChildAtEndMinusOneOfParentChildrenList = -1;
const int mpAddChildAtEndOfParentChildrenList = -2;
const int mpAddChildAtStartOfParentChildrenList = 0;

const int mpCreateNewMPIDForElement = 0;

const int mpMapiahReleasesAPIPerPage = 100;
const int mpMapiahCommitsAPIPerPage = 100;
const int mpMapiahTagsAPIMaxPages = 10;
const int mpMapiahCommitsAPIMaxPages = 50;
const int mpSemanticVersionComponentCount = 3;
const String mpMapiahStableReleaseTagPattern = r'^v?(\d+)\.(\d+)\.(\d+)$';
const String mpMapiahReleasesAPIURL =
    'https://api.github.com/repos/rsevero/mapiah/tags?per_page=$mpMapiahReleasesAPIPerPage';
const String mpMapiahCommitsAPIURL =
    'https://api.github.com/repos/rsevero/mapiah/commits?per_page=$mpMapiahCommitsAPIPerPage';
const String mpMapiahReleasesAPIHeaderAccept = 'application/vnd.github+json';
const String mpHttpHeaderAccept = 'Accept';
const String mpHttpHeaderAcceptEncoding = 'Accept-Encoding';
const String mpHttpHeaderUserAgent = 'User-Agent';
const String mpHttpHeaderAcceptEncodingGzip = 'gzip';
const String mpHttpUserAgent = 'Mapiah';
const String mpApplicationName = 'Mapiah';
const String mpMultiWindowApplicationName = 'Mapiah Multiwindow';
const String mpMapiahGithubReleasesURL =
    'https://github.com/rsevero/mapiah/releases/tag/';
// The GitHub API address of a release, by its tag name, listing its assets.
const String mpMapiahReleaseByTagAPIURL =
    'https://api.github.com/repos/rsevero/mapiah/releases/tags/';
const String mpGitHubReleaseAssetUploadedState = 'uploaded';
// The web version has no release asset to wait for: a new release counts as
// available to it once it was published at least this long ago, so its own
// deployment had time to finish.
const int mpSecondsMinimumReleaseAgeForWeb = 60 * 60; // 1 hour
// The names of the release assets the release workflows upload, one for each
// package published on the release page: keep them in step with
// .github/workflows/linux.yml, macos.yml, windows.yml and codemagic.yaml. The
// names of the AppImage, the deb, the rpm and the tar.xz have the version
// without the "v" of its tag; the others have the tag. The Multiwindow build's
// files add "multiwindow-" after the prefix.
// The Flatpak isn't on the release page: the Linux release workflow deploys
// it to its own repository, with this file naming the version it serves.
const String mpMapiahFlatpakVersionMarkerURL =
    'https://flatpak.mapiah.org/mapiah_version.json';
// The same for the Flatpak of the Multiwindow build, which a release may lack.
const String mpMapiahMultiWindowFlatpakVersionMarkerURL =
    'https://flatpak.mapiah.org/mapiah_multiwindow_version.json';
// The same for the Flatpaks for 64-bit ARM, which a release may also lack.
const String mpMapiahFlatpakVersionMarkerArm64URL =
    'https://flatpak.mapiah.org/mapiah_version_aarch64.json';
const String mpMapiahMultiWindowFlatpakVersionMarkerArm64URL =
    'https://flatpak.mapiah.org/mapiah_multiwindow_version_aarch64.json';
const String mpMapiahFlatpakVersionMarkerVersionField = 'version';
// The AUR package isn't on the release page either: the AUR answers here with
// the version of the package it has.
const String mpAurPackageInfoURLPrefix =
    'https://aur.archlinux.org/rpc/v5/info?arg[]=';
// The page of a package in the AUR, for its users to see the new version.
const String mpAurPackagePageURLPrefix = 'https://aur.archlinux.org/packages/';
const String mpMapiahAurPackageName = 'mapiah-bin';
const String mpMapiahMultiWindowAurPackageName = 'mapiah-multiwindow-bin';
// Separates Mapiah's version from the release of the package, as in 1.8.0-1.
const String mpAurPackageReleaseSeparator = '-';
const String mpMapiahReleaseAssetPrefix = 'Mapiah-';
const String mpMapiahReleaseAssetMultiWindowInfix = 'multiwindow-';
// The suffixes with Arm64 are those of the files for 64-bit ARM. There is no
// AppImage for it yet: Mapiah then tells about no new version.
const String mpMapiahReleaseAssetAppImageArm64Suffix =
    '-linux-aarch64.AppImage';
const String mpMapiahReleaseAssetAppImageSuffix = '-linux-x86_64.AppImage';
const String mpMapiahReleaseAssetDebArm64Suffix = '-linux-arm64.deb';
const String mpMapiahReleaseAssetDebSuffix = '-linux-amd64.deb';
const String mpMapiahReleaseAssetMacOSDmgSuffix = '-macOS-universal.dmg';
const String mpMapiahReleaseAssetRpmArm64Suffix = '-linux-aarch64.rpm';
const String mpMapiahReleaseAssetRpmSuffix = '-linux-x86_64.rpm';
const String mpMapiahReleaseAssetTarballArm64Suffix = '-linux-aarch64.tar.xz';
const String mpMapiahReleaseAssetTarballSuffix = '-linux-x86_64.tar.xz';
const String mpMapiahReleaseAssetWindowsInstallerArm64Suffix =
    '-windows-arm64.exe';
const String mpMapiahReleaseAssetWindowsInstallerSuffix = '-windows-x64.exe';
const String mpMapiahGithubRawContentURLPrefix =
    'https://raw.githubusercontent.com/rsevero/mapiah/main';
// Relative path under the repository containing the releases summary JSON.
const String mpMapiahReleasesSummaryRelativePath =
    'releases/releases_summary.json';
// Full raw URL to the releases summary JSON on GitHub.
const String mpMapiahReleasesSummaryRawURL =
    '$mpMapiahGithubRawContentURLPrefix/$mpMapiahReleasesSummaryRelativePath';
const String mpMapiahGithubHelpPagesURLPrefix =
    '$mpMapiahGithubRawContentURLPrefix/assets/help';

const int mpSecondsPauseBetweenUpdateChecks = 60 * 60; // 1 hour
const int mpSecondsPauseBetweenNewVersionReports = 24 * 60 * 60; // 24 hours
const int mpMaxNumberOfNewerVersionsToRespectReportPause = 3;
const int mpSecondsPauseBetweenUpdateCheckFailureReports =
    24 * 60 * 60; // 24 hours
const int mpSecondsPauseBetweenSingleWindowDialogs = 24 * 60 * 60; // 24 hours

const bool mpDefaultDefaultBoolSetting = false;
const double mpDefaultDefaultDoubleSetting = 0.0;
const int mpHttpStatusOk = 200;
const int mpDefaultDefaultIntSetting = 0;
const int mpProcessExitCodeSuccess = 0;
const String mpDefaultDefaultStringSetting = '';
const List<String> mpDefaultDefaultStringListSetting = [];

const String mpWindowsRegistryTherionMachinePath =
    r'HKEY_LOCAL_MACHINE\SOFTWARE\Therion';
const String mpWindowsRegistryTherionUserPath =
    r'HKEY_CURRENT_USER\SOFTWARE\Therion';
const String mpWindowsRegistryInstallDirValueName = 'InstallDir';

const String mpWindowsForwardSlash = '/';
const String mpWindowsBackslashPair = '\\';

const String mpWindowsCmdExecutable = 'cmd.exe';
const String mpWindowsCommandExecutable = 'command.com';
const String mpWindowsShellExecuteFlag = '/c';
const String mpWindowsRegistryQueryCommand = 'reg';
const String mpWindowsRegistryQuerySubcommand = 'query';
const String mpWindowsRegistryQueryValueSwitch = '/v';
const String mpWindowsRegistryQuery64BitSwitch = '/reg:64';
const String mpWindowsRegistryQuery32BitSwitch = '/reg:32';
const String mpWindowsSystemRootEnvironmentVariable = 'SystemRoot';
const String mpWindowsSystem32Directory = 'System32';

const String mpTherionWindowsDebugPrefix = '[Mapiah][Therion][Debug]';
const String mpTherionRunDebugPrefix = '$mpTherionWindowsDebugPrefix[Run]';
const String mpTherionStartupDebugPrefix =
    '$mpTherionWindowsDebugPrefix[Startup]';
const String mpTherionWindowsRegistryLookupHeader =
    '$mpTherionWindowsDebugPrefix Registry lookup results:';
const String mpTherionWindowsRegistryLookupStatusFound = 'FOUND';
const String mpTherionWindowsRegistryLookupStatusMissing = 'NOT_FOUND_OR_EMPTY';
const String mpTherionWindowsRegistryLookupFallbackMessage =
    '$mpTherionWindowsDebugPrefix Falling back to executable from PATH.';
const String mpTherionWindowsRegistryLookupCacheHitMessage =
    '$mpTherionWindowsDebugPrefix Using cached executable path from previous registry lookup.';
const String mpTherionWindowsRegistryLookupValueUnavailable = '<unavailable>';

const int mpWindowsRegistryQueryValueStartTokenIndex = 2;
const int mpWindowsRegistryQueryMinimumTokens =
    mpWindowsRegistryQueryValueStartTokenIndex + 1;

const String mpTherionCompileFlag = '-x';
const String mpTherionBezierInterpolationFlag = '-b';
const String mpTherionConfigFileExtension = '.thconfig';
const String mpTherionDataFileExtension = '.th';
const String mpTH2FileExtension = '.th2';

/// The name of a configuration file without an extension.
const String mpTherionConfigFileName = 'thconfig';

// Autocomplete names (docs/plans/2026-12-13-text-editor-autocomplete.md,
// phase 4).

/// How long a folder listing or a drawing's scrap IDs are kept before they
/// are read again.
const int mpTextCompletionDiskCacheSeconds = 5;

/// The most entries of a folder the autocomplete list offers.
const int mpTextCompletionFolderMaximumEntries = 1000;

// New project (docs/plans/2026-12-07-new-project.md).
const int mpNewProjectNameMaxLength = 64;
const String mpNewProjectScrapIDSuffix = '-s1';
const String mpNewProjectExportExtension = '.pdf';
const double mpNewProjectDialogWidth = 520;

/// Width of `MPOpenAnotherProjectDialog`.
const double mpOpenAnotherProjectDialogWidth = 720;

// New files inside a project (docs/plans/2026-12-11-new-files-in-project.md).
const String mpNewProjectFileScrapIDPrefix = '-s';
const String mpNewProjectFileChildIndentation = '  ';

/// Most suggestions an _Equate stations_ field lists at once. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decision 3.
const int mpEquateMaxSuggestions = 50;

/// The fewest items Therion accepts in a `join` line.
const int mpJoinMinimumItems = 2;

/// The scraps one `join` line joins.
const int mpJoinScrapItems = 2;

/// The least value Therion accepts for the `-count` option of `join`.
const int mpJoinMinimumCount = 2;

/// Most lines of the text under an item field of the _Join_ dialog.
const int mpJoinDialogHelperMaxLines = 4;

/// Most digits of the number of connections in the _Join_ dialog.
const int mpJoinCountMaxDigits = 3;

const double mpJoinsDialogWidth = 640;

/// Fewest stations an `equate` joins.
const int mpEquateMinStations = 2;

const double mpEquateStationsDialogWidth = 560;

/// Height of the suggestion list under an _Equate stations_ field.
const double mpEquateSuggestionsMaxHeight = 240;

/// The width of the _Fix station…_ dialog.
const double mpFixStationDialogWidth = 560;

/// Width of the dialogs that rename a station, a survey or a scrap.
const double mpRenameNameDialogWidth = 600;

/// The coordinate system the _Fix station…_ dialog starts with when neither
/// the centreline nor the project's `fix` lines give one: Therion's default.
const String mpFixStationLocalSystem = 'local';

/// The lines an error under a field of the _Fix station…_ dialog may take.
const int mpFixStationErrorMaxLines = 3;

/// The space above the helper under the coordinates of the _Fix station…_
/// dialog.
const double mpFixStationHelperSpace = 4;

/// Suggestion lists under autocomplete fields: their elevation, and where
/// the highlighted suggestion is scrolled to (0.5: the middle of the list).
const double mpAutocompleteOptionsElevation = 4;
const double mpAutocompleteHighlightAlignment = 0.5;

/// Coordinate systems (docs/plans/2026-12-13-project-commands-equate-and-cs.md,
/// decision 6). The zones are those of Therion's `thcsdata.tcl`.
const int mpCoordinateSystemMaxSuggestions = 50;
const int mpCoordinateSystemUtmMaxZone = 60;
const int mpCoordinateSystemEtrsMinZone = 28;
const int mpCoordinateSystemEtrsMaxZone = 37;
const double mpCoordinateSystemsDialogWidth = 640;

const String mpNewProjectFileEncodingLine = 'encoding UTF-8';
const String mpTherionSourceCommand = 'source';
const String mpTherionInputCommand = 'input';

const String mpCommandSeparatorSpace = ' ';
const String mpEmptyString = '';

// macOS therion path search – well-known package-manager installation
// directories probed in priority order (most common first).
const String mpMacOSHomebrewArmBinDirectory = '/opt/homebrew/bin';
const String mpMacOSHomebrewIntelBinDirectory = '/usr/local/bin';
const String mpMacOSMacPortsBinDirectory = '/opt/local/bin';
const String mpMacOSFinkBinDirectory = '/sw/bin';

const List<String> mpTherionMacOSSearchDirectories = <String>[
  mpMacOSHomebrewArmBinDirectory,
  mpMacOSHomebrewIntelBinDirectory,
  mpMacOSMacPortsBinDirectory,
  mpMacOSFinkBinDirectory,
];

const String mpTherionMacOSDebugPrefix = '[Mapiah][Therion][Debug][macOS]';
const String mpTherionMacOSPathSearchHeader =
    '$mpTherionMacOSDebugPrefix Path search results:';
const String mpTherionMacOSPathSearchStatusFound = 'FOUND';
const String mpTherionMacOSPathSearchStatusMissing = 'NOT_FOUND_OR_MISSING';
const String mpTherionMacOSPathSearchFallbackMessage =
    '$mpTherionMacOSDebugPrefix Falling back to executable from PATH.';
const String mpTherionMacOSPathSearchCacheHitMessage =
    '$mpTherionMacOSDebugPrefix Using cached executable path from previous path search.';

// Linux therion process runner – diagnostic constants.
const String mpTherionLinuxDebugPrefix = '[Mapiah][Therion][Debug][Linux]';
const String mpTherionLinuxPathSearchCacheHitMessage =
    '$mpTherionLinuxDebugPrefix Using cached executable path.';
const String mpTherionLinuxPathSearchFallbackMessage =
    '$mpTherionLinuxDebugPrefix Falling back to executable from PATH.';

// Telemetry server endpoints.
const String mpTelemetryBaseURL = String.fromEnvironment(
  'telemetryBaseURL',
  defaultValue: 'https://api.mapiah.org',
);
const String mpTelemetrySubmitEndpoint = '$mpTelemetryBaseURL/v1/telemetry';
const String mpTelemetryOptInEndpoint =
    '$mpTelemetryBaseURL/v1/telemetry/opt-in';
const String mpTelemetryOptOutEndpoint =
    '$mpTelemetryBaseURL/v1/telemetry/opt-out';
const int mpTelemetryRetryIntervalMinutes = 15;
const int mpTelemetryHttpTimeoutSeconds = 15;

// Telemetry processor architecture identifiers.
const String mpTelemetryArchArm64 = 'arm64';
const String mpTelemetryArchX64 = 'x64';

// Telemetry build type identifiers.
const String mpTelemetryBuildTypeAppImage = 'AppImage';
const String mpTelemetryBuildTypeAur = 'aur';
const String mpTelemetryBuildTypeDeb = 'deb';
const String mpTelemetryBuildTypeFlatpak = 'Flatpak';
const String mpTelemetryBuildTypeOther = 'Other';
const String mpTelemetryBuildTypeRpm = 'rpm';
const String mpTelemetryBuildTypeTarball = 'tar.xz';

// Telemetry help page asset name (without path or extension).
const String mpHelpPageTelemetry = 'telemetry';

// Telemetry consent dialog body markdown asset name (without path or extension).
const String mpHelpPageTelemetryConsent = 'telemetry_consent';

// Therion project incremental re-parsing.
const int mpProjectReparseDebounceMilliseconds = 300;

/// The program that asks Linux's file manager to select a file, and how long
/// it waits for one that may have to start first.
const String mpGDBusExecutableName = 'gdbus';
const int mpFileManagerTimeoutSeconds = 10;

// Therion project tree sidebar sizing and interaction constants.
const double mpProjectTreeSidebarDefaultWidth = 240.0;
const double mpProjectTreeSidebarMinWidth = 180.0;
const double mpProjectTreeSidebarMaxWidth = 560.0;
const double mpProjectTreeMinimumWorkspaceWidth = 240.0;
const double mpProjectTreeResizeDividerWidth = 6.0;
const double mpProjectTreeDropZoneHalfFraction = 0.5;
const int mpProjectTreeDragHoverExpandDelayMilliseconds = 700;
const double mpProjectTreeDragAutoScrollEdgeExtent = 24.0;
const double mpProjectTreeDragAutoScrollVelocityScalar = 20.0;
const double mpProjectTreeRowHeight = 28.0;

/// The project tree header's icon buttons keep their 28-pixel size on every
/// platform, instead of the 48-pixel tap target Material gives them on
/// touch platforms (and in tests), which would overflow a narrow sidebar.
const ButtonStyle mpProjectTreeHeaderIconButtonStyle = ButtonStyle(
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
);
const double mpProjectTreeOutsideProjectHeaderHeight = 36.0;
const double mpProjectTreeOutsideProjectHeaderPadding = 8.0;
const int mpTreeCanvasOverlayMaxWaitFrames = 3;
const double mpProjectTreeIndent = 16.0;

// Files in the project folder that the project doesn't read. See
// `docs/plans/2026-12-13-unincluded-project-files.md`.

/// How many folder entries the scan for them visits before it stops.
const int mpProjectUnincludedScanMaxEntries = 10000;

/// How many of them an _Include existing file_ submenu lists before _More…_.
const int mpProjectUnincludedMenuMaxItems = 30;

/// The opacity of their rows' icon and label.
const double mpProjectUnincludedRowOpacity = 0.6;

/// The width and height of the dialog that lists them all.
const double mpProjectUnincludedPickerWidth = 480.0;
const double mpProjectUnincludedPickerHeight = 400.0;

// Drawing area content shown while a missing file's tree row is selected.
const double mpMissingFileViewPadding = 16.0;
const double mpMissingFileViewIconSize = 48.0;
const double mpProjectTreeStatusDotSize = 8.0;

/// Free space at the end of the project tree's rows. The scrollbar is drawn
/// over the rows and takes the pointer in its whole track, 12 pixels wide:
/// its thickness of 8 under the pointer and a margin of 2 on each side.
const double mpProjectTreeRowEndPadding = 12.0;

/// How many problems the broken badge tooltip of a `.th2` file row lists
/// before summarizing the rest.
const int mpTH2ElementTreeBadgeTooltipMaxProblems = 5;
const int mpProjectTreeErrorDotTooltipMaxErrors = 5;

/// Spacing between the broken-file body's buttons, also between their rows.
const double mpTH2BrokenFileBodyButtonSpacing = 8;

/// Size of the progress indicator of the broken-file body's _Edit as text_
/// button while the file is being opened as text.
const double mpTH2BrokenFileBodyEditAsTextProgressSize = 16;

// Element-type previews of TH2 element tree rows. Lengths are logical
// pixels; preview content is drawn on a Y-up canvas centered on the icon.
const double mpTH2ElementTypeIconSize = mpSmallIconSize;
const double mpTH2ElementTypeIconFrameThickness = 1.0;
const double mpTH2ElementTypeIconFrameCornerRadius = 3.0;

/// Effective Therion symbol unit (`u`) of the previews.
const double mpTH2ElementTypeIconSymbolUnit = 8.0;

/// Drawing length of one real-world meter in the previews (the SKBB
/// handrail point's stem height).
const double mpTH2ElementTypeIconOneMeter = 7.0;
const double mpTH2ElementTypeIconLineThickness = 1.5;
const double mpTH2ElementTypeIconPointRadius = 5.0;

/// Canvas length of one dash-pattern length unit in line previews.
const double mpTH2ElementTypeIconDashScale = 0.4;

/// Half width and half height of the line sample's cubic S-curve.
const double mpTH2ElementTypeIconLineHalfWidth = 6.5;
const double mpTH2ElementTypeIconLineHalfHeight = 4.0;

/// Cubic segments the S-curve is split into for decorators that build
/// rails from segment knots (SKBB `fixed-ladder`).
const int mpTH2ElementTypeIconLineSubdivisions = 8;

/// Half the gap between the two rails of the SKBB `steps` sample.
const double mpTH2ElementTypeIconStepsRailHalfGap = 3.5;

/// `l-size` of every point of the line sample (SKBB `slope` ticks).
const double mpTH2ElementTypeIconSlopeLSize = 3.5;

/// Half width and half height of the area sample's oval.
const double mpTH2ElementTypeIconAreaHalfWidth = 6.5;
const double mpTH2ElementTypeIconAreaHalfHeight = 5.0;

/// MPID seeding the decorators' procedural randomness in line previews.
const int mpTH2ElementTypeIconSyntheticMPID = 1;

/// How many recorded previews the app-wide cache keeps.
const int mpTH2ElementTypeIconCacheLimit = 256;
const double mpProjectTreeRailWidth = 32.0;
const double mpProjectTreeErrorSummaryMaxHeight = 120.0;
const int mpProjectTreeUIPersistDebounceMilliseconds = 250;

// Therion text editor (thconfig/.th) sizing, debounce, and interaction
// constants.
const int mpTextEditorReparseDebounceMilliseconds = 300;

/// The pause in typing after which a search or filter field acts on what
/// was typed, so typing a word acts once, not once per letter: the text
/// editor's and the help pages' find bars, the project-wide search and the
/// project tree's filter (`MPTypingPause`).
const int mpTypingPauseMilliseconds = 250;

/// The matches of a find bar, in the text editors and the help pages: those
/// of VS Code's light theme, for its `editor.findMatchHighlightBackground` and
/// `editor.findMatchBackground`.
const Color mpFindMatchColor = Color(0x55EA5C00);
const Color mpActiveFindMatchColor = Color(0xFFA8AC94);

/// How long a help page takes to scroll to a match of its find bar.
const Duration mpHelpFindScrollDuration = Duration(milliseconds: 150);

/// The space kept above and below the active match of a help page's find bar.
const double mpHelpFindMatchMargin = 64;

/// How many characters a widget among text counts as, for Flutter.
const int mpPlaceholderSpanLength = 1;

/// The length, in characters, of the `.th` and thconfig files of a project
/// from which the references to rename are looked for in another isolate.
const int mpBackgroundReferencesSearchMinLength = 50000;

/// How many parsed `.th` texts `THParsedTextCache` keeps: moving a `join`
/// line to another file reads two.
const int mpParsedTextCacheSize = 2;

/// The longest pause between two typed changes that still makes them one
/// undo step. A bit longer than the 500 ms of Flutter's text field history,
/// so a short hesitation doesn't split a step.
const int mpTextUndoGroupMilliseconds = 750;

/// How long an undo or redo that read a drawing's text goes on ignoring undo
/// and redo, for the keys pressed while the app was busy reading it.
const int mpTextHistoryQueuedKeysMilliseconds = 20;

/// The gzip level of what a drawing's undo history keeps compressed: the
/// fastest one, as it is done on each text edit.
const int mpUndoHistoryCompressionLevel = 1;

/// Default of the `TextEditor_FontSize` setting.
const double mpTextEditorFontSize = 13.0;
const double mpTextEditorMinFontSize = 6.0;
const double mpTextEditorMaxFontSize = 48.0;

/// The text editor autocomplete list: its width, the most rows it shows at
/// once (it scrolls for more, and Page Up/Down move by this many) and the
/// room around each row's text.
const double mpTextEditorCompletionPopupWidth = 320.0;
const int mpTextEditorCompletionMaxVisibleItems = 10;
const double mpTextEditorCompletionRowPadding = 4.0;
const double mpTextEditorCompletionKindFontScale = 0.85;

// Monospaced font bundled in assets/fonts (see pubspec.yaml) so text editors
// render with fixed-width glyphs on every platform. The generic 'monospace'
// family is only resolved on Linux, so it is kept as a last-resort fallback.
const String mpMonospaceFontFamily = 'NotoSansMono';
const List<String> mpMonospaceFontFamilyFallback = ['monospace'];

/// The `TextEditor_FontFamily` value meaning the bundled
/// [mpMonospaceFontFamily], so the default can change without touching saved
/// settings.
const String mpTextEditorBuiltInFontFamilySetting = '';

/// Sample Therion text the settings page draws in the chosen editor font.
const String mpTextEditorFontPreviewText = 'point 12.5 -3 station -name 1';

/// Common monospaced families the editor font picker offers when they are
/// installed. Flutter can't list installed fonts, so each is probed.
const List<String> mpCommonMonospaceFontFamilies = [
  'Andale Mono',
  'Cascadia Code',
  'Cascadia Mono',
  'Consolas',
  'Courier New',
  'DejaVu Sans Mono',
  'Fira Code',
  'Fira Mono',
  'Hack',
  'Inconsolata',
  'JetBrains Mono',
  'Liberation Mono',
  'Lucida Console',
  'Menlo',
  'Monaco',
  'Noto Mono',
  'SF Mono',
  'Source Code Pro',
  'Ubuntu Mono',
];

/// Font probing: texts laid out to tell one font from another, at a size
/// large enough for small differences to show.
const List<String> mpFontProbeTexts = ['mmmmmmmmmmlli', 'WwIi0Oo|.,'];
const String mpFontMonospaceNarrowProbe = 'iiiiiiiiii';
const String mpFontMonospaceWideProbe = 'WWWWWWWWWW';
const double mpFontProbeFontSize = 40.0;

/// Width difference, in pixels at [mpFontProbeFontSize], under which the
/// narrow and wide probes count as equally wide.
const double mpFontMonospaceTolerance = 0.5;

/// A family name no installed font has.
const String mpFontProbeMissingFamily = 'MapiahNoSuchFont-7f3a';

/// Lists the installed monospaced families that cover English on Linux.
const String mpFontconfigListExecutable = 'fc-list';
const List<String> mpFontconfigListMonospacedArguments = [
  ':spacing=mono:lang=en',
  'family',
];

// Multi-file project search (Ctrl/Cmd+Shift+F) sizing constants.
const int mpProjectSearchPreviewMaxLength = 200;
const double mpProjectSearchResultRowHeight = 24.0;
const double mpProjectSearchGroupRowHeight = 28.0;
const double mpProjectSearchHeaderSpacing = 4.0;

/// The narrowest the project search's scope selector may get beside the
/// Replace All button; a narrower search panel puts the button below it.
const double mpProjectSearchScopeSelectorMinWidth = 140.0;

/// The widest the project search's Replace All button gets, in any
/// language, used to decide whether it fits beside the scope selector.
const double mpProjectSearchReplaceAllButtonMaxWidth = 180.0;

/// The space between the project search's scope selector and its Replace
/// All button.
const double mpProjectSearchScopeRowSpacing = 8.0;
const double mpTextEditorLineHeight = 1.4;
const double mpTextEditorLineNumberGutterMinWidth = 32.0;
const double mpTextEditorLineNumberGutterPadding = 8.0;
const double mpTextEditorDiagnosticMarkerSize = 8.0;
const double mpTextEditorFoldToggleSize = 14.0;

/// How many lines the text editor shows above and below the cursor's line when
/// a `.th2` file enters text mode, and the change when an undo or redo on the
/// canvas shows the text, if it has as many.
const int mpTextEditorContextLines = 5;

/// The least number of lines the text editor's syntax overlay lays out
/// above and below the visible ones.
const int mpTextEditorOverlayWindowMinMarginLines = 50;

/// The stripe of the line marks between the text editor's line numbers and
/// its text, in the middle of the gutter's right padding, and the height of
/// the mark of removed lines, as wide as that padding.
const double mpTextEditorLineMarkWidth = 4.0;
const double mpTextEditorLineMarkRemovalHeight = 2.0;

/// The text editor's overview ruler, at its right edge: its width, the least
/// height of a dash and the opacity of the box of the visible part of the
/// file.
const double mpTextEditorOverviewRulerWidth = 12.0;
const double mpTextEditorOverviewRulerMinDashHeight = 3.0;
const double mpTextEditorOverviewRulerRemovalDashHeight = 2.0;
const double mpTextEditorOverviewRulerViewportOpacity = 0.12;

/// The most lines of a file the overview ruler measures in the text field's
/// layout; it interpolates the others.
const int mpTextEditorOverviewRulerMaxLineSamples = 512;

/// How many bytes at the start of two texts the `ParagraphCache` of Skia
/// compares to tell a text being typed (its `NOCACHE_PREFIX_LENGTH`).
const int mpParagraphCacheComparedLength = 40;

/// Above this many lines, the overview ruler compares the text with the
/// saved one only after the text stops changing for
/// [mpTextEditorReparseDebounceMilliseconds].
const int mpTextEditorOverviewRulerDiffDebounceLineCount = 5000;

/// The line diff of the overview ruler marks every line between the common
/// start and end as changed when they are more than this many lines on both
/// sides, or need more than this many line insertions and removals.
const int mpTextLineDiffMaxMiddleLines = 20000;
const int mpTextLineDiffMaxEditDistance = 2000;

/// The text editor's context menu items, as Flutter's desktop text selection
/// toolbar buttons draw their labels, with the item's shortcut after a gap.
const double mpTextEditorContextMenuFontSize = 14.0;
const double mpTextEditorContextMenuLetterSpacing = -0.15;
const double mpTextEditorContextMenuShortcutGap = 16.0;
const double mpTextEditorContextMenuShortcutOpacity = 0.6;

/// The idle delay before a TH2 text buffer is validated after a change.
const int mpTH2TextValidationIdleMilliseconds = 500;

/// From this length on, a TH2 text buffer is validated in slices, so the
/// editor answers meanwhile. A shorter one takes less than some 30 ms.
const int mpTH2TextSlicedValidationMinLength = 50000;

/// How long the slices of a long work on the thread of the interface take.
const int mpSlicedWorkSliceMilliseconds = 8;

// Zoom loupe: the small window over the drawing area with a magnified view
// centered on the mouse cursor. Sizes are in logical pixels.

/// The width and height of the loupe.
const double mpLoupeSize = 200.0;

/// The distance from the loupe to the drawing area's left edge.
const double mpLoupeMargin = 16.0;

/// The height the scrap scale bar and its label take above
/// [mpGraphicalScalePadding], which the loupe stays clear of.
const double mpLoupeScaleBarClearance = 36.0;

/// The distance from the loupe to the drawing area's bottom edge: above the
/// scrap scale bar.
const double mpLoupeBottomMargin =
    mpGraphicalScalePadding + mpLoupeScaleBarClearance;

/// The drawing area must be at least this many loupe sizes wide and high
/// for the loupe to show.
const double mpLoupeMinScreenSizeFactor = 2.0;

/// The size of the tab on the loupe's top edge that drags it.
const double mpLoupeGripWidth = 48.0;
const double mpLoupeGripHeight = 14.0;
const double mpLoupeGripIconSize = 14.0;

/// The separator of the two fractions stored in `Internal_LoupePosition`.
const String mpLoupePositionSeparator = ',';

const double mpLoupeCornerRadius = 8.0;
const double mpLoupeBorderWidth = 2.0;
const double mpLoupeShadowBlurRadius = 6.0;
const double mpLoupeShadowAlpha = 0.3;

/// The length of each arm of the crosshair at the loupe's center.
const double mpLoupeCrosshairArmLength = 8.0;

/// The empty space between the loupe's center and each crosshair arm.
const double mpLoupeCrosshairGap = 3.0;
const double mpLoupeCrosshairStrokeWidth = 1.0;

/// The width of the light stroke drawn under the crosshair so it shows on
/// dark content.
const double mpLoupeCrosshairHaloStrokeWidth = 3.0;

/// Default of the `TH2Edit_LoupeMagnification` setting, relative to the
/// current zoom.
const double mpLoupeDefaultMagnification = 4.0;
const double mpLoupeMinMagnification = 2.0;
const double mpLoupeMaxMagnification = 10.0;

// IDE bridge: the live link with an IDE started with `--ide_bridge`. See
// `docs/ide_bridge_protocol.md`.
const String mpIDEBridgeOption = '--ide_bridge';
const String mpIDEBridgeTokenEnvironmentVariable = 'MAPIAH_IDE_BRIDGE_TOKEN';
const int mpIDEBridgeProtocolVersion = 1;
const String mpIDEBridgeClientName = 'Mapiah';
const List<String> mpIDEBridgeCapabilities = <String>[
  'reveal',
  'selection',
  'overlay',
  'documentEvents',
  'open',
  'reload',
];
const Duration mpIDEBridgeConnectTimeout = Duration(seconds: 5);
const Duration mpIDEBridgeRequestTimeout = Duration(seconds: 10);
const Duration mpIDEBridgeSelectionDebounce = Duration(milliseconds: 150);

/// The largest message body accepted, in bytes.
const int mpIDEBridgeMaxMessageBytes = 16 * 1024 * 1024;

/// The largest message header accepted, in bytes.
const int mpIDEBridgeMaxHeaderBytes = 4096;

/// The most lines one reveal target or overlay item is mapped line by line.
const int mpIDEBridgeMaxLinesPerRange = 100000;

/// The most targets of one reveal and items of one overlay layer read.
const int mpIDEBridgeMaxItemsPerMessage = 10000;

/// Halo widths and marker radius, in screen pixels.
const double mpIDEBridgeOverlayHaloWidth = 12.0;
const double mpIDEBridgeOverlayHaloWidthStep = 4.0;
const double mpIDEBridgeOverlayHaloMinimumWidth = 4.0;
const double mpIDEBridgeOverlayPointHaloRadius = 9.0;
const double mpIDEBridgeOverlayRemovedMarkerRadius = 5.0;
const double mpIDEBridgeOverlayHaloOpacity = 0.45;
const Color mpIDEBridgeOverlayAddedColor = Color(0xFF2E9E44);
const Color mpIDEBridgeOverlayModifiedColor = Color(0xFF2F7FD8);
const Color mpIDEBridgeOverlayRemovedColor = Color(0xFFD03030);
const Color mpIDEBridgeOverlayErrorColor = Color(0xFFE02020);
const Color mpIDEBridgeOverlayWarningColor = Color(0xFFF0A000);
const Color mpIDEBridgeOverlayInfoColor = Color(0xFF20A0C0);
const Color mpIDEBridgeOverlayEquatedColor = Color(0xFF9040C0);
const double mpIDEBridgeStatusIconSize = 14.0;

/// What the IDE link indicator of the status bar takes without its text.
const double mpIDEBridgeStatusMinWidth =
    mpButtonMargin + mpIDEBridgeStatusIconSize + (mpButtonMargin / 2);

/// Starts the title of a window with unsaved changes, on Linux and Windows.
const String mpUnsavedTitleMark = '\u2022 ';

/// How long after a frame the menu bar of macOS is made again.
const Duration mpMenuBarRefreshDelay = Duration(milliseconds: 100);

const double mpProjectUndoDialogWidth = 480;
