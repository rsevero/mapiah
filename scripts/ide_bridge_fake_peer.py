#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2023- Mapiah Ltda
"""A fake IDE for trying Mapiah's IDE bridge by hand.

See docs/ide_bridge_protocol.md for the protocol.

It listens on a loopback port, prints every message Mapiah sends, answers
`initialize` when the token matches (and closes the connection without an
answer when it doesn't, as a real IDE does) and sends what you type:

    python3 scripts/ide_bridge_fake_peer.py --mapiah build/linux/x64/release/bundle/mapiah cave.th2

starts Mapiah linked with it. Without --mapiah it prints the port and the
token, so Mapiah can be started by hand:

    MAPIAH_IDE_BRIDGE_TOKEN=<token> mapiah --ide_bridge=127.0.0.1:<port> cave.th2

Commands, one per line (also read from --script, one per line, with
`sleep <seconds>` and `#` comments):

    open <file> [nofocus]                    document/open request
    reveal <file> <first>[-<last>] ...       reveal notification (seq counts up)
    revealopen <file> <first>[-<last>]       reveal with "open": true
    overlay <file> <layer> <style> <first>[-<last>] [tooltip...]
                                             overlay/set with one item
    clear <layer> [<file>]                   overlay/clear
    reload <file>                            document/reload
    focus                                    window/focus
    ping                                     $/ping request
    unknown                                  an unknown request (expects -32601)
    raw <json>                               sends the JSON message as is
    quit                                     sends shutdown and exits

Uses only the Python standard library.
"""

import argparse
import json
import os
import secrets
import socket
import subprocess
import sys
import threading
import time

_lock = threading.Lock()
_next_id = [1]
_next_seq = [1]


def log(direction, message):
    with _lock:
        print(f"{direction} {json.dumps(message, ensure_ascii=False)}", flush=True)


def send(connection, message):
    body = json.dumps(message, ensure_ascii=False).encode("utf-8")
    header = f"Content-Length: {len(body)}\r\n\r\n".encode("ascii")
    connection.sendall(header + body)
    log(">>", message)


def read_messages(connection):
    """Yields every JSON message Mapiah sends, until the socket closes."""
    buffer = b""
    while True:
        chunk = connection.recv(65536)
        if not chunk:
            return
        buffer += chunk
        while True:
            header_end = buffer.find(b"\r\n\r\n")
            if header_end < 0:
                break
            length = None
            for line in buffer[:header_end].decode("ascii").split("\r\n"):
                name, _, value = line.partition(":")
                if name.strip().lower() == "content-length":
                    length = int(value.strip())
            if length is None:
                raise ValueError("No Content-Length header")
            body_start = header_end + 4
            if len(buffer) < body_start + length:
                break
            body = buffer[body_start:body_start + length]
            buffer = buffer[body_start + length:]
            yield json.loads(body.decode("utf-8"))


def lines_of(text):
    first, _, last = text.partition("-")
    return int(first), int(last or first)


def request(connection, method, params):
    with _lock:
        request_id = _next_id[0]
        _next_id[0] += 1
    send(connection, {"jsonrpc": "2.0", "id": request_id, "method": method, "params": params})


def notify(connection, method, params):
    send(connection, {"jsonrpc": "2.0", "method": method, "params": params})


def next_seq():
    with _lock:
        seq = _next_seq[0]
        _next_seq[0] += 1
    return seq


def run_command(connection, words):
    """Sends what one command line asks for. Returns False to quit."""
    command = words[0]
    if command == "quit":
        notify(connection, "shutdown", {})
        return False
    if command == "open":
        request(connection, "document/open",
                {"file": os.path.abspath(words[1]), "focus": "nofocus" not in words[2:]})
    elif command in ("reveal", "revealopen"):
        targets = []
        for index in range(1, len(words) - 1, 2):
            first, last = lines_of(words[index + 1])
            targets.append({"file": os.path.abspath(words[index]), "firstLine": first, "lastLine": last})
        notify(connection, "reveal",
               {"seq": next_seq(), "targets": targets, "open": command == "revealopen"})
    elif command == "overlay":
        first, last = lines_of(words[4])
        item = {"firstLine": first, "lastLine": last, "style": words[3]}
        if len(words) > 5:
            item["tooltip"] = " ".join(words[5:])
        notify(connection, "overlay/set",
               {"file": os.path.abspath(words[1]), "layer": words[2], "items": [item]})
    elif command == "clear":
        params = {"layer": words[1]}
        if len(words) > 2:
            params["file"] = os.path.abspath(words[2])
        notify(connection, "overlay/clear", params)
    elif command == "reload":
        notify(connection, "document/reload", {"file": os.path.abspath(words[1])})
    elif command == "focus":
        notify(connection, "window/focus", {})
    elif command == "ping":
        request(connection, "$/ping", {})
    elif command == "unknown":
        request(connection, "no/such/method", {})
    elif command == "raw":
        send(connection, json.loads(" ".join(words[1:])))
    else:
        print(f"?? unknown command: {command}", flush=True)
    return True


def handle_mapiah(connection, token, handshake_done):
    """Reads Mapiah's messages: answers initialize and prints the rest."""
    try:
        for message in read_messages(connection):
            log("<<", message)
            if message.get("method") != "initialize":
                continue
            if message.get("params", {}).get("token") != token:
                print("!! wrong token: closing without an answer", flush=True)
                connection.close()
                return
            send(connection, {"jsonrpc": "2.0", "id": message["id"], "result": {
                "protocolVersion": 1,
                "server": {"name": "FakeIDE", "version": "0.1"},
                "capabilities": ["reveal", "overlay", "open", "reload"],
            }})
            handshake_done.set()
    except (OSError, ValueError) as error:
        print(f"!! {error}", flush=True)
    print("-- Mapiah closed the connection", flush=True)
    handshake_done.set()


def command_lines(script_path):
    if script_path is None:
        for line in sys.stdin:
            yield line
        return
    with open(script_path, encoding="utf-8") as script:
        for line in script:
            yield line


def main():
    parser = argparse.ArgumentParser(description="A fake IDE for Mapiah's IDE bridge.")
    parser.add_argument("--port", type=int, default=0, help="port to listen on (default: any free port)")
    parser.add_argument("--token", default=None, help="token to expect (default: a random one)")
    parser.add_argument("--mapiah", default=None, help="Mapiah executable to start, linked")
    parser.add_argument("--script", default=None, help="file with commands to run instead of reading stdin")
    parser.add_argument("files", nargs="*", help="files passed to Mapiah")
    arguments = parser.parse_args()

    token = arguments.token or secrets.token_hex(16)
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind(("127.0.0.1", arguments.port))
    server.listen(1)
    port = server.getsockname()[1]
    print(f"-- listening on 127.0.0.1:{port}, token {token}", flush=True)

    process = None
    if arguments.mapiah:
        environment = dict(os.environ, MAPIAH_IDE_BRIDGE_TOKEN=token)
        process = subprocess.Popen(
            [arguments.mapiah, f"--ide_bridge=127.0.0.1:{port}", *arguments.files], env=environment)
        print(f"-- started Mapiah, pid {process.pid}", flush=True)
    else:
        print(f"-- start Mapiah with: MAPIAH_IDE_BRIDGE_TOKEN={token} mapiah "
              f"--ide_bridge=127.0.0.1:{port} <files>", flush=True)

    connection, _ = server.accept()
    print("-- Mapiah connected", flush=True)
    handshake_done = threading.Event()
    reader = threading.Thread(target=handle_mapiah, args=(connection, token, handshake_done), daemon=True)
    reader.start()
    handshake_done.wait()

    try:
        for line in command_lines(arguments.script):
            words = line.split()
            if (not words) or words[0].startswith("#"):
                continue
            if words[0] == "sleep":
                time.sleep(float(words[1]))
                continue
            if not run_command(connection, words):
                break
    except OSError as error:
        print(f"!! {error}", flush=True)
    finally:
        time.sleep(0.5)
        connection.close()
        server.close()
        if process is not None:
            print(f"-- Mapiah (pid {process.pid}) is left running; close it when done", flush=True)


if __name__ == "__main__":
    main()
