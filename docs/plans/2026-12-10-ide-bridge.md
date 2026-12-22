<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# IDE Bridge: a Live Link Between Mapiah and the Program That Started It

**Date:** 2026-12-10
**Status:** Implemented on 2026-12-10 in four parts, each usable on its own (section 9): 1 the link in `b6a271c9`, 2 selection and reveal in `78a7e4df`, 3 highlight layers in `1b902983`, 4 reload in `550f0a92` (tests `t4100` to `t4102` and `t4104` to `t4107`). Checked on 2026-12-22. The protocol itself is specified in `docs/ide_bridge_protocol.md`; this document describes the implementation and says which pull request brings each part. Off unless Mapiah is started with `--ide_bridge`.

## 1. Goal

Any program that starts Mapiah to edit a `.th2` drawing can stay linked with it while both run: an IDE for Therion projects, a Therion plugin for a general-purpose text editor, a project or survey-data manager, a script. This document calls that program "the IDE", after the option's name, but the protocol asks nothing of it beyond speaking the protocol. With the link:

* the user selects elements on Mapiah's canvas and the IDE shows their lines in its text editor;
* the IDE selects lines (or a station in a `.th` file) and Mapiah selects and shows the elements that own them;
* the IDE opens a `.th2` in the running Mapiah instead of starting a second one;
* the IDE highlights elements on the canvas without changing them, in generic highlight layers whose meaning only the IDE knows: for example the changes it finds in its git repository, stations it can't resolve, or its diagnostics. Mapiah has no git code, and this doesn't add any: git highlighting is one use an IDE can make of the layers, computed by the IDE;
* when the IDE changes a file on disk (a rename, a "fix all", a `git pull`), Mapiah reloads it.

Mapiah stays dumb about Therion projects. It knows files, lines and elements; the IDE does all the semantics (station resolution, equates, git). Every reference between the two apps is an absolute file path and a 1-based line range of the file **as it is on disk**, plus a few optional keys (`-id`, station `-name`, scrap id) for checking.

Nothing in it is specific to one program: the peer's name comes from the handshake and is only shown to the user, and every message is about files, lines and elements. Any tool that can listen on a loopback socket and read a `.th2` file can implement the other side; `scripts/ide_bridge_fake_peer.py` (section 7) is a minimal one in Python. The work was started for ThIDE, an IDE for Therion projects, whose complete implementation of the other side can serve as an example (section 7); it isn't in a ThIDE release yet.

Without `--ide_bridge` nothing changes: no socket, no extra work on load or save, no new UI.

## 2. What Mapiah already had

* **Line maps** (`TH2TextLineMap`, `lib/src/auxiliary/th2_text_line_map.dart`), made for text mode (`docs/plans/2026-10-12-th2-text-editing-phase1-line-maps-and-locator.md`): the element that owns each line of a `.th2` text, built either from the parser's line starts (`TH2TextLineMap.fromParserStartLines`, from `TH2FileParser.lineStarts` and `parsedLineCount`) or from the writer's ledger (`TH2FileWriter.serializeWithLineMap`). Text mode builds them when it needs them and throws them away; no controller kept a map of the text on disk.
* **The text → canvas locator** (`TH2TextElementLocator.locate`, `th2_text_element_locator.dart`): from a line to what the canvas selects for it (a point, line or area; a line and one of its line points; a scrap; nothing at file level). `TH2FileEditController.applyTextLocation` applies one the way leaving text mode does.
* **Reveal**: `TH2FileEditController.revealSelection` and `revealScraps` pan as little as possible and zoom out only when needed (`MPCanvasRevealAux`), and wait for the first layout of a new tab.
* **Reload**: `MPGeneralController.reloadTH2File` replaces a controller with a fresh load; `MPUnsavedChangesGuard.reloadTH2File` asks first.
* **Hover tooltips** on the canvas: `MPStationHoverTooltipWidget`, from the mouse position and the selectables' hit tests.
* **Workspace windows** (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`): each `MPWorkspaceWindowController` holds its own tabs, its active tab and its navigator; a file has a tab in at most one window. `MPGeneralController` lists every open file (`allOpenFiles`), finds the window of a file (`windowForFile`, `navigatorKeyForFile`), knows the window that last had the user's attention (`activeWindow`) and opens or activates a tab in the file's own window (`addFileTab`).

## 3. Decisions

1. **Off by default.** Everything starts from `--ide_bridge`. Without it, `MPLocator.mpIDEBridgeControllerIfCreated` is `null`, the canvas and the status bar add nothing, and `TH2FileEditControllerBase.keepsDiskLineMaps`, which is derived from that controller's existence, is false, so loads and saves do exactly what they did.
2. **Mapiah connects, the IDE listens.** The IDE picks a loopback port and passes it as `--ide_bridge=127.0.0.1:<port>` (a single token with `=`, so a Mapiah without the feature ignores it: its argument loop skips tokens starting with `-`). `--ide_bridge 127.0.0.1:<port>` (two tokens) works too. Only loopback hosts are accepted (`localhost`, `127.0.0.0/8`, `::1`, plain or in brackets); anything else is logged and ignored.
3. **A one-time token in the environment**, `MAPIAH_IDE_BRIDGE_TOKEN`, never in the arguments, which other local users can read. The IDE checks it; a wrong one closes the connection without an answer.
4. **Failures are only logged.** No dialog, no reconnect loop in version 1. The status bar of a drawing shows "IDE link: off" when Mapiah was started with `--ide_bridge` but isn't linked, and "Linked to <name>" while linked.
5. **Lines always refer to the text on disk.** See 3.1.
6. **Selection is debounced**: at most one `selection/changed` per 150 ms, after the selection has been still that long and no pointer is down, so a drag sends one message when it ends.
7. **No echo loop.** A selection that comes from the IDE's `reveal` is sent with `cause: "reveal"` and `inReplyTo` set to the reveal's `seq`; the IDE ignores those.
8. **Overlays are drawn under the elements**, between the other scraps and the drawing's elements, so they never hide an element or the selection highlight, and never change the model.
9. **Reload keeps the view.** A clean file is reloaded silently, keeping zoom and pan. A file with unsaved changes asks first, in a dialog styled as the unsaved-changes question: _Keep my changes_ (the default, also Escape) or _Load from disk_. Saving Mapiah's changes over the IDE's isn't offered: the IDE just wrote the file.
10. **Overlay tooltips use the canvas' hit tests**, so only elements of the active scrap show them, as only they can be clicked.

### 3.1 Line numbers on disk

PR 2 makes `TH2FileEditController` keep `diskLineMap` when `keepsDiskLineMaps` is true. It is a getter, true when the bridge controller exists (`mpLocator.mpIDEBridgeControllerIfCreated != null`), which `main` creates before any file loads; no switch has to be set or reset:

* **After a load or reload**: the parser's map of the text it read, `TH2TextLineMap.fromParserStartLines(lineStarts: parser.lineStarts, lineCount: parser.parsedLineCount, th2File: …)`, built in `_loadOnce` and committed in `_commitLoadResult`. A broken file has none.
* **After each save** (Save and Save As, both through `_writeFile`): the writer's map of the text written. With the bridge on, `_writeFile` serializes once with `serializeForTextMode()` (the same writer options as Save, so the same text), encodes it as `_encodedFileContents` does and writes it. A file whose line ending is a lone `\r`, which can't have a line map, is written as before, without a map. A test (`t4103`) checks that the bytes written are the same with and without the map.
* **While the file has unsaved changes** the map still describes the text on disk. Its MPIDs of elements removed since then name nothing, and every lookup skips them: their lines map to nothing, and overlay items on them are dropped. Elements added since then have no lines: `selection/changed` leaves out their `firstLine`/`lastLine` and sends `dirty: true`, so the IDE can locate them by `id`/`name`, or not at all.
* `diskTextRevision` (observable, PR 1) advances after each save's bookkeeping (`_commitSave`); the bridge sends `document/saved` when it changes for the same controller. A reload replaces the controller, so it isn't taken for a save.

Line ranges are mapped with `MPIDEBridgeLineAux.locateLines`: each line of the range that has an owner still in the model goes through `TH2TextElementLocator.locate`, and the distinct results are kept in line order. A line point's line names its line; a scrap's own lines name the scrap; file level lines name nothing.

## 4. Protocol, version 1

The protocol is specified in `docs/ide_bridge_protocol.md`: transport, framing, handshake, security model, every message, and how a later version would be negotiated. That document is the promise to other programs; this one only says how Mapiah implements it and which pull request brings each part:

| PR | Capability | Methods |
|---|---|---|
| 1 | (the link) | `initialize`, `initialized`, `shutdown`, `$/ping` |
| 1 | `documentEvents` | `document/opened`, `document/closed`, `document/dirty`, `document/saved` |
| 1 | `open` | `document/open`, `window/focus` |
| 2 | `selection`, `reveal` | `selection/changed`, `reveal` |
| 3 | `overlay` | `overlay/set`, `overlay/clear` |
| 4 | `reload` | `document/reload` |

## 5. Implementation

| File | PR | What |
|---|---|---|
| `lib/main.dart` | 1; 4 sets the reload question | Skips the two-token form's value in the argument loop; `_prepareIDEBridge` parses the option and creates the controller before `runApp` (which also makes controllers keep line maps, 3.1); `_startIDEBridge` connects after the first frame. |
| `lib/src/auxiliary/mp_ide_bridge_endpoint.dart` | 1 | `MPIDEBridgeEndpoint`: `optionValue` (both forms), `tryParse` (loopback only). |
| `lib/src/auxiliary/mp_ide_bridge_framing.dart` | 1 | `MPIDEBridgeFraming.encode`, `MPIDEBridgeFrameDecoder` (split and merged frames, multi-byte characters across chunks, size limits). |
| `lib/src/auxiliary/mp_ide_bridge_connection.dart` | 1 | `MPIDEBridgeConnection`: a JSON-RPC 2.0 peer over a `Socket`: requests with timeouts, notifications, answers and error codes. Knows nothing about Mapiah. |
| `lib/src/auxiliary/mp_ide_bridge_line_aux.dart` | 2 | Line ranges → locations (`locateLines`), the reveal plan (`planReveal`), the `Element` of a selected element (`describeElement`). Pure. |
| `lib/src/auxiliary/mp_ide_bridge_overlay.dart` | 3 | `MPIDEBridgeOverlayItem`, `MPIDEBridgeOverlayStyle` and the mapping of a file's layers to its elements (`MPIDEBridgeOverlayAux.elementOverlays`). Pure. |
| `lib/src/controllers/mp_ide_bridge_controller.dart` | 1, each later PR adds its methods | `MPIDEBridgeController` (MobX): `isEnabled`, `isConnected`, `peerName`, `overlaysRevision`; handshake, dispatch, `document/*` and `selection/changed` from two `autorun`s over the open tabs of every workspace window and the active window's active tab's selection, `reveal`, overlays (with a cache keyed by the model, disk text and overlay revisions), reload. Its socket, reload question, window raising and pointer tracking can be replaced in tests. |
| `lib/src/controllers/th2_file_edit_controller.dart` | 1 `diskTextRevision`; 2 the line map; 4 `setCanvasView` | `keepsDiskLineMaps`, `diskLineMap`, `diskTextRevision` (3.1); `setCanvasView`, which sets the view a reload keeps before the new controller's first layout. |
| `lib/src/auxiliary/mp_locator.dart` | 1; 2 the test hook | `mpIDEBridgeController` (created on first use) and `mpIDEBridgeControllerIfCreated`; `setIDEBridgeControllerForTesting`, so tests link their own controller. |
| `lib/src/widgets/mp_ide_bridge_overlay_widget.dart` | 3 | `MPIDEBridgeOverlayWidget` (the halos, under `MPNonSelectedElementsWidget`, a layer of `TH2FileCanvasLayersWidget`, so the zoom loupe shows them too) and `MPIDEBridgeOverlayTooltipWidget` (next to the station tooltip, in `TH2FileWidget`), both added only with the bridge. |
| `lib/src/widgets/mp_ide_bridge_status_widget.dart` | 1 | The status bar indicator. |
| `lib/src/widgets/mp_ide_bridge_reload_dialog.dart` | 4 | The reload question, shown in the window of its file (`MPGeneralController.navigatorKeyForFile`). |
| `lib/l10n/intl_*.arb` | 1 the status; 4 the reload question | `ideBridgeStatusLinked`, `ideBridgeStatusOff`, `ideBridgeReloadDialog*` (EN and PT). |
| `assets/help/*/mapiah_home_help.md` | 1, each later PR adds a line | The `--ide_bridge` option. |
| `scripts/ide_bridge_fake_peer.py` | 1, each later PR adds its commands | A fake IDE to try it by hand (section 7). |

## 6. Tests

* PR 1: `t4100_ide_bridge_framing_test.dart`: framing (byte lengths, one byte at a time, several frames in one chunk, a multi-byte character split between chunks, unknown headers, framing errors) and the option and endpoint parsing. `t4101_ide_bridge_connection_test.dart`: the JSON-RPC peer over a real loopback socket: answers, error answers, requests failed by a close, `-32601`/`-32603`/`-32700`, notifications never answered, a stream that can't be framed. `t4102_ide_bridge_link_test.dart`: the controller against a fake IDE on a local `ServerSocket` (`test/ide_bridge_test_aux.dart`): handshake with a good and a wrong token and with no IDE, `$/ping` and unknown requests, `document/*` (open, dirty, save, close), `document/open`, a tab moved to another workspace window, `window/focus`, the link closing.
* PR 2: `t4103_th2_disk_line_map_test.dart`: `diskLineMap` after load and save, none without the bridge, and the same bytes written with and without it. `t4104_ide_bridge_line_aux_test.dart`: line ranges to elements, line points, lines without owners, removed elements while dirty, the reveal plan, `Element` descriptions. `t4105_ide_bridge_selection_test.dart`: `selection/changed` (debounce, after a drag, its `Element`s) and `reveal` (one and several targets, files shown by the active and by another workspace window, a file not open).
* PR 3: `t4106_ide_bridge_highlights_test.dart`: overlay items, their mapping to elements and styles, layers per file, tooltips under the mouse, layers dropped when the link closes, the halos drawn on the canvas and in the loupe but not their tooltips.
* PR 4: `t4107_ide_bridge_reload_test.dart`: reload of a clean file keeping the view, of a dirty one asking first, of a dirty one in another workspace window, whose tab is shown there first, and the question itself, in the file's window.

## 7. Trying it by hand

`scripts/ide_bridge_fake_peer.py` (Python 3, standard library only) plays the IDE: it listens on a loopback port, prints every message Mapiah sends and sends what you type (`open`, `focus`, `ping`, `raw <json>` and `quit` from PR 1, `reveal` from PR 2, `overlay` and `clear` from PR 3, `reload` from PR 4; see its docstring). With `--mapiah <executable>` it starts Mapiah linked with it; with `--script <file>` it reads the commands from a file, with `sleep <seconds>` lines.

```bash
python3 scripts/ide_bridge_fake_peer.py --mapiah build/linux/x64/release/bundle/mapiah /path/to/cave.th2
reveal /path/to/cave.th2 12
overlay /path/to/cave.th2 git modified 10-14 Changed since HEAD
```

**With a complete IDE.** ThIDE (https://github.com/apgeo/ThIDE), for which this work was started, implements the other side as an example: selection both ways, git changes, station checks and diagnostics as highlight layers, reloads after its own edits. Its latest release (0.4.0-alpha.1) doesn't include it yet, so build it from its `main` branch with the .NET 8 SDK: `dotnet run --project ThIDE`. Then set Settings → External Tools → `mapiah` to the Mapiah built from these branches, and open a `.th2` with *Edit with Mapiah*.

## 8. Follow-ups

* Overlay tooltips only for the active scrap's elements (decision 10). Other scraps would need hit tests of their own.
* `removed` items draw a marker only; ghost drawings of removed elements are out of scope.
* No reconnect: if the IDE restarts, Mapiah must be restarted from it.
* A reveal selects in one scrap only; targets in other scraps of the same file are skipped.
* A selection in text mode isn't sent: the text cursor doesn't change the canvas selection.
* `window/focus` depends on the window manager allowing it (`docs/ide_bridge_protocol.md`, section 6).

## 9. Delivery

Four pull requests, each on top of the one before, each building, analyzing clean and passing its tests on its own, each usable without the next ones:

| PR | Branch | Brings |
|---|---|---|
| 1 | `ide-bridge/1-link` | `--ide_bridge`, the token, loopback endpoints, framing, the JSON-RPC connection, the handshake, `$/ping`, `shutdown`, `document/opened`/`closed`/`dirty`/`saved`, `document/open`, `window/focus`, the status bar indicator, this document, the protocol specification and the fake IDE. |
| 2 | `ide-bridge/2-selection` | Lines on disk (3.1, off without the bridge), `selection/changed` and `reveal`. |
| 3 | `ide-bridge/3-highlights` | Highlight layers: `overlay/set` and `overlay/clear`, the halos and their tooltips. |
| 4 | `ide-bridge/4-reload` | `document/reload` and its question for files with unsaved changes. |
