# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
"""Hold the API key of the test VM in memory and hand it out on a Unix socket, like ssh-agent.

Usage: python3 tools/key-agent.py serve <socket> [--ttl SECONDS] < key | get <socket> | stop <socket>
"""
from __future__ import annotations

import argparse
import os
import signal
import socket
import sys
import time


def request(path, verb):
    """Send a verb to the agent and return its answer, or None when no agent listens."""
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as client:
        client.settimeout(2)
        try:
            client.connect(path)
            client.sendall(verb)
            return b"".join(iter(lambda: client.recv(4096), b""))
        except OSError:
            return None


def owns(path, identity):
    """Tell whether the socket at the path is still the one with this device and inode."""
    try:
        status = os.stat(path)
    except FileNotFoundError:
        return False
    return (status.st_dev, status.st_ino) == identity


def serve(path, ttl):
    """Read the secret from stdin and answer requests until stop or the end of the lifetime."""
    secret = sys.stdin.buffer.read()
    if not secret.strip():
        sys.stderr.write("key-agent: nothing on stdin\n")
        return 1
    request(path, b"stop")
    os.makedirs(os.path.dirname(path), mode=0o700, exist_ok=True)
    if os.path.exists(path):
        os.unlink(path)
    os.umask(0o177)
    signal.signal(signal.SIGTERM, lambda *args: sys.exit(0))
    deadline = time.time() + ttl
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as server:
        server.bind(path)
        server.listen()
        status = os.stat(path)
        identity = (status.st_dev, status.st_ino)
        try:
            while time.time() < deadline and owns(path, identity):
                # Check the wall clock at least every minute, so time the machine sleeps counts too.
                server.settimeout(max(0.1, min(deadline - time.time(), 60)))
                try:
                    connection = server.accept()[0]
                except socket.timeout:
                    continue
                with connection:
                    connection.settimeout(2)
                    try:
                        verb = connection.recv(16)
                        if verb == b"stop":
                            # Unlink before the connection closes, because the successor binds this path right after.
                            if owns(path, identity):
                                os.unlink(path)
                            identity = None
                            return 0
                        if verb == b"get" and time.time() < deadline:
                            connection.sendall(secret)
                    except OSError:
                        continue
            return 0
        finally:
            if owns(path, identity):
                os.unlink(path)


def main():
    """Run the command given on the command line."""
    parser = argparse.ArgumentParser(prog="key-agent.py")
    parser.add_argument("command", choices=["serve", "get", "stop"])
    parser.add_argument("socket")
    parser.add_argument("--ttl", type=int, default=43200)
    args = parser.parse_args()
    if args.command == "serve":
        return serve(args.socket, args.ttl)
    answer = request(args.socket, args.command.encode())
    if answer is None or (args.command == "get" and not answer):
        sys.stderr.write("key-agent: not running\n")
        return 1
    sys.stdout.write(answer.decode())
    return 0


if __name__ == "__main__":
    sys.exit(main())
