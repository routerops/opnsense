# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Starts tools/key-agent.py with a throwaway value and checks hand-out, socket mode, stop and expiry.
# Usage: bash tools/tests/key-agent/test.sh, from the repository root (make key-agent-test).
set -euo pipefail

tmp=$(mktemp -d)
socket=$tmp/agent/key.sock
trap 'python3 tools/key-agent.py stop "$socket" 2> /dev/null || true; rm -r "$tmp"' EXIT

fail() {
    echo "key-agent-test: $1" >&2
    exit 1
}

agent() {
    python3 tools/key-agent.py "$1" "$socket"
}

start() {
    printf 'one\ntwo\n' | python3 tools/key-agent.py serve "$socket" --ttl "$1" &
    for _ in $(seq 50); do
        if agent get > /dev/null 2>&1; then return; fi
        sleep 0.1
    done
    fail "the agent did not start"
}

if agent get > /dev/null 2>&1; then fail "get succeeded without an agent"; fi
start 60
[ "$(agent get)" = "$(printf 'one\ntwo')" ] || fail "get returned another value"
[ -z "$(find "$tmp/agent" \( -perm -040 -o -perm -004 \))" ] || fail "socket or directory is open to other users"
agent stop
if agent get > /dev/null 2>&1; then fail "get succeeded after stop"; fi
start 60
for round in 1 2 3 4 5; do
    printf '%s\n' "$round" | python3 tools/key-agent.py serve "$socket" &
    for _ in $(seq 50); do
        [ "$(agent get 2> /dev/null)" != "$round" ] || break
        sleep 0.1
    done
    sleep 0.2
    [ "$(agent get)" = "$round" ] || fail "a replaced agent took the socket of its successor away"
done
agent stop
if agent stop 2> /dev/null; then fail "stop succeeded without an agent"; fi
printf 'old\n' | python3 tools/key-agent.py serve "$socket" &
slow=$!
for _ in $(seq 50); do
    [ "$(agent get 2> /dev/null)" != old ] || break
    sleep 0.1
done
kill -STOP "$slow"
start 60
kill -CONT "$slow"
wait "$slow"
[ "$(agent get)" = "$(printf 'one\ntwo')" ] || fail "an agent that answers stop late removed the socket of its successor"
agent stop
start 3
rm "$socket"
start 60
sleep 4
[ "$(agent get)" = "$(printf 'one\ntwo')" ] || fail "an agent without a socket removed the one of its successor"
agent stop
start 2
sleep 3
if agent get > /dev/null 2>&1; then fail "get succeeded after the expiry"; fi
