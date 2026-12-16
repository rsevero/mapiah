<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# IDE Bridge Protocol, Version 1

The protocol of the live link between Mapiah and the program that started it: an IDE for Therion projects, a Therion plugin for a text editor, a project manager, a script. This document calls that program "the IDE". It is the contract between Mapiah and those programs, kept stable across Mapiah releases (section 7). How Mapiah implements it is in `docs/plans/2026-12-10-ide-bridge.md`; `scripts/ide_bridge_fake_peer.py` is a minimal IDE in Python.

Mapiah knows files, lines and elements; the IDE does all the semantics (station resolution, equates, git). Every reference between the two is an absolute file path and a 1-based line range of the file as it is on disk, plus a few optional keys (`-id`, station `-name`, scrap id) for checking. Mapiah only takes part when it is started with `--ide_bridge`; without it there is no socket.

## 1. Start-up and transport

* The IDE listens on TCP, on a loopback address, on a port the operating system picks. It starts Mapiah with `--ide_bridge=127.0.0.1:<port>` and a token it made for this start in the environment variable `MAPIAH_IDE_BRIDGE_TOKEN`.
* The single-token form with `=` is recommended: a Mapiah without the link ignores it, as it ignores any argument starting with `-`. `--ide_bridge 127.0.0.1:<port>` (two tokens) works too.
* A Mapiah started with `--ide_bridge` always runs on its own, as with `--new_instance`: it neither hands its files to a Mapiah already running nor receives files from later launches, so the link always belongs to the Mapiah the IDE started. Each start of Mapiah by the IDE is a new Mapiah with its own link.
* On macOS, the IDE starts Mapiah's executable directly, `Mapiah.app/Contents/MacOS/Mapiah --ide_bridge=127.0.0.1:<port> …`, which is always a new process with its own arguments. `open -a Mapiah --args …` doesn't work while a Mapiah is running: macOS brings the running Mapiah to the front and drops the arguments, so no link is made. `open -n -a Mapiah --args …` always starts a new Mapiah and works too.
* Only loopback hosts are accepted: `localhost`, `127.0.0.0/8`, `::1`, plain or in brackets. Anything else is logged and ignored.
* The token goes in the environment, never in the arguments, which other local users can read.
* Mapiah connects after its window first shows (5 s timeout). If the connection fails or drops, Mapiah works as without the link and only logs it. There is no reconnection: a new link needs a new start of Mapiah.

## 2. Framing and envelope

* **JSON-RPC 2.0** messages, framed as the Language Server Protocol does: `Content-Length: <bytes>\r\n\r\n<UTF-8 JSON>`. The length counts bytes, not characters. Other headers are allowed and ignored; header names are case-insensitive. A body may be at most 16 MiB.
* Requests have an `id`; notifications don't. A side that receives an unknown method answers a request with error `-32601` and ignores a notification. Unknown fields are ignored. That is how the two programs can be released independently (see 7).
* A body that isn't JSON gets a `-32700` error answer with `id: null`; a stream that can't be framed (no or invalid `Content-Length`, a header longer than 4 KiB) closes the connection.
* Paths are absolute and OS-native. Mapiah sends its own keys for open files: absolute and normalized (`p.normalize(p.absolute(path))`), symbolic links not resolved. On receipt, it matches a path with its open tabs by normalized path, then case-insensitively on Windows, then with symbolic links resolved.
* Lines are 1-based, inclusive, and refer to the file's text **as it is on disk**, never to unsaved changes. While a file has unsaved changes, elements removed since the last load or save have no lines any more and elements added since then have none yet (see `selection/changed`).

## 3. Handshake

1. Mapiah → IDE, request `initialize`:
   ```json
   {"protocolVersion": 1, "token": "<MAPIAH_IDE_BRIDGE_TOKEN>",
    "client": {"name": "Mapiah", "version": "1.4.0"},
    "capabilities": ["reveal", "selection", "overlay", "documentEvents", "open", "reload"]}
   ```
   An empty `token` when the variable isn't set; `version` is the app's version, or empty if it can't be read. `capabilities` names the groups of methods this Mapiah handles, so an IDE can tell what to expect; the tables in 5 and 6 give each method's capability. An IDE may send methods Mapiah doesn't list: unknown notifications are ignored and unknown requests answered with `-32601`.
2. The IDE checks the token (with a constant-time comparison). Wrong token: it closes the socket without answering. Right token: result
   ```json
   {"protocolVersion": 1, "server": {"name": "<IDE name>", "version": "…"}, "capabilities": […]}
   ```
   Mapiah requires `protocolVersion: 1` (see 7) and shows `server.name` ("IDE" when missing). It doesn't read the IDE's `capabilities` in version 1. No answer within 10 s fails the handshake.
3. Mapiah → IDE, notification `initialized` `{}`. Then it sends `document/opened` (and `document/dirty` with `dirty: true` when it applies) for every `.th2` tab already open.
4. Either side may send the notification `shutdown` `{}` before closing. Closing the socket is always allowed. Mapiah sends nothing on quit: its socket just closes.

## 4. Security model

What the link protects, and what it doesn't:

* **The token proves Mapiah's identity to the IDE.** Any local process can connect to a loopback port; only the Mapiah the IDE started knows the token. The IDE compares it in constant time and closes a connection with a wrong token without answering. An IDE should make a new random token for every start of Mapiah and accept one connection with it.
* **Mapiah does not check the IDE's identity.** It trusts whatever answers on the port it was given. This is acceptable because the IDE started Mapiah and chose the port (a program that can choose Mapiah's arguments already controls it), the IDE listens before it starts Mapiah, and everything stays on the loopback interface.
* **The IDE can't make Mapiah write files.** No message writes, saves or deletes anything. `document/open` and `document/reload` only read `.th2` files, the highlight layers are drawn and never change the drawing, and a reload of a file with unsaved changes asks the user first. The worst a program impersonating the IDE could do is open or reload `.th2` files the user can read, select elements, draw highlights, raise the window and read what Mapiah sends: the paths of its open `.th2` files and the lines and keys of the selection.
* **No encryption.** The traffic doesn't leave the machine; anyone who can read loopback traffic or Mapiah's environment is already the same user or an administrator.
* **Limits.** A body may be at most 16 MiB and a header 4 KiB; `reveal` and highlight messages are read up to a fixed number of targets, lines and items. A peer can't make the other side allocate without bound.

## 5. Mapiah → IDE

All notifications.

| Method | Capability | Params | When |
|---|---|---|---|
| `selection/changed` | `selection` | `{seq, file, dirty, cause, inReplyTo?, elements}` | The selection of the active `.th2` tab (the active tab of the active workspace window) changed (on the canvas, in the element tree, from a reveal), or another `.th2` tab with a selection became active; debounced: at most one message per 150 ms, sent after the selection has been still that long and no pointer is down, so a drag sends one message when it ends. Opening, switching to or reloading a tab with nothing selected sends nothing: the user didn't change the selection. |
| `document/opened` | `documentEvents` | `{file}` | A `.th2` tab with a file opened, in any workspace window (a new, never saved file has none: it is announced when Save As gives it one). Moving a tab to another window neither closes nor opens it. |
| `document/closed` | `documentEvents` | `{file}` | A `.th2` tab closed (its highlight layers are dropped too). |
| `document/dirty` | `documentEvents` | `{file, dirty}` | The tab's unsaved-changes state flipped (canvas undo history, text mode edits, a broken file's fix). |
| `document/saved` | `documentEvents` | `{file}` | Mapiah finished writing the file (Save, Save As, Save all). Sent before the `document/dirty` `false` that follows it. |

`selection/changed`:

* `seq`: Mapiah's own counter, from 1.
* `file`: the active tab's file; `dirty`: whether it has unsaved changes.
* `cause`: `"user"`, or `"reveal"` when the selection came from a `reveal`; then `inReplyTo` is that reveal's `seq` (left out otherwise).
* `elements`: one `Element` per selected element, possibly none (selection cleared):
  ```json
  {"kind": "point|line|area|scrap|other", "type": "station", "id": "p1",
   "name": "1@a", "scrap": "s1", "firstLine": 12, "lastLine": 12}
  ```
  `type` is the point, line or area type as written in the file (`station`, `wall`, `u:mytype`…), left out for others. `id` is the Therion `-id` (for a scrap, its id), `name` the station point's `-name`, `scrap` the id of the scrap it is in; each left out when there is none. `firstLine`/`lastLine` are the element's range on disk: from its first line to the last line of its last descendant (a line's `endline`, an area's `endarea`), left out for an element added since the last load or save.

## 6. IDE → Mapiah

| Method | Capability | Kind | Params | Meaning |
|---|---|---|---|---|
| `document/open` | `open` | request → `{ok, error?}` | `{file, focus?}` | Opens the `.th2` file in a tab, or shows its tab in the workspace window that has it, and raises that window unless `focus` is `false`. A project file opens as clicking it in the project tree does; any other as a file outside the project. `{ok: false, error}` for a missing file or one that isn't a `.th2`. |
| `reveal` | `reveal` | notification | `{seq, targets: [{file, firstLine, lastLine?}], open?, focus?}` | Selects the elements that own these lines and moves the view to show them. See below. |
| `overlay/set` | `overlay` | notification | `{file, layer, items: [OverlayItem]}` | Replaces one named layer of one file. No items removes the layer. |
| `overlay/clear` | `overlay` | notification | `{layer, file?}` | Removes a layer of one file, or of every file. |
| `document/reload` | `reload` | notification | `{file}` | The IDE changed the file on disk. Not dirty: reloaded at once, keeping zoom and pan. Dirty: its tab is shown and the user is asked whether to keep Mapiah's changes or load the file from disk, over the window that shows it. A file with no controller is ignored. Several reloads of one file while one runs make one more reload. |
| `window/focus` | `open` | notification | `{}` | Raises Mapiah's window (restores it if minimized). Window managers may refuse to give focus to another app's request (Wayland especially); then the window may only be marked as wanting attention. |

`reveal`, in detail:

* `lastLine` defaults to `firstLine`. At most 10,000 targets and 100,000 lines per target are read.
* The tab used is one already shown when a target is in it: the active tab of the active workspace window, then of the other windows; otherwise the first target whose file has a tab, or, with `open: true`, the first one that can be opened. Targets in other files are ignored. Targets in files without a tab are skipped unless `open: true`.
* Only one scrap can be active, so only one scrap's elements are selected: the scrap of the first located target. One located target is applied exactly as leaving text mode on that line does (a line point line selects the line and that line point, in _Line edit_ mode); several select every point, line and area located in that scrap. A scrap's own line makes it active, with an empty selection, and shows the whole scrap.
* Creation modes are left first, as a click on the element tree does.
* In text mode, the text cursor moves to the first element instead, and nothing is selected.
* No element found: nothing changes and nothing is answered. Found: `selection/changed` with `cause: "reveal"` and `inReplyTo: seq` follows, even if the selection didn't change. With `focus: true`, the window is raised.

`overlay/set` and `overlay/clear` manage generic highlight layers: Mapiah draws them and knows nothing of what they mean. `OverlayItem` = `{"firstLine": 12, "lastLine": 12, "style": "added|modified|removed|error|warning|info|equated", "tooltip": "…"?}`:

* `lastLine` defaults to `firstLine`. An item with an unknown style or invalid lines is ignored. At most 10,000 items per message are read.
* Mapiah maps the lines to the points, lines and areas that own them (any overlap) and draws a translucent halo around each one in the style's colour: a disc around a point, a wide stroke along a line or along an area's border lines. Several styles on one element are drawn as rings, the most severe outermost (error, warning, removed, modified, added, equated, info).
* `removed` draws a small solid marker on the first point of the element that owns the line (usually the line after the removed text) instead of a halo. Ghost drawings of removed elements are out of scope.
* A hover over an element with tooltips shows them, one line per item and element, all layers together, left of the cursor (the station name tooltip is on its right) and above it in the bottom half of the canvas.
* Layers are independent and named by the IDE (for example `git`, `stations`, `diagnostics`). They are kept per file until the file's tab closes or the link closes, and are mapped again through the current map whenever the overlays, the model or the text on disk change, so after a save or reload they follow the new lines. The IDE resends them after `document/saved` anyway.

Both sides: `$/ping` request `{}` → `{}`. Either side may send it; Mapiah answers it.

## 7. Compatibility and versions

* **Additions don't change the version.** A new method, a new optional field or a new value of an open set (a new highlight style, a new `kind`) is added to version 1, with a new capability name when it is a new group of methods. Both sides ignore unknown fields and unknown notifications and answer unknown requests with `-32601`, so an older peer keeps working with a newer one: it just doesn't use what it doesn't know. A peer that needs to know whether the other side handles something checks the capabilities of the handshake.
* **Only an incompatible change makes a new version**: a method or field whose meaning changes, a field that becomes required, a change in framing or in the handshake.
* **Negotiation.** `protocolVersion` in `initialize` is the highest version Mapiah speaks. The IDE answers with the highest version it speaks that isn't above it; an IDE that speaks none of them closes the connection. Mapiah closes the connection if the answer is a version it doesn't speak. An IDE written for version 1 therefore answers `1` to a later Mapiah, and that Mapiah falls back to version 1 if it still speaks it.
* A version 2 would add its own sections to this document, or a new document, and keep version 1 as it is.
