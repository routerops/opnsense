# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Checks that every writable API controller and each of its add actions has a catalog entry or a line in <uncovered>, and that no line is stale.
# A controller that does not fit also has its actions in opnsense_limits, so a changed controller fails the check.
# Usage: bash tools/coverage-check.sh <catalog> <uncovered> <core-doc> <plugins-doc>
# Reads the tables that make api-inventory wrote. Works offline.
set -euo pipefail

catalog=$1
uncovered=$2
core_doc=$3
plugins_doc=$4
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

yq -r '.opnsense_areas | to_entries | .[] | [.value.path, .value.module, .value.actions.add // "add_item", .key] | @tsv' "$catalog" > "$tmp/catalog"
yq -r '.opnsense_uncovered | to_entries | .[] | [.key, .value] | @tsv' "$uncovered" > "$tmp/uncovered"
yq -r '.opnsense_plugins_tested[]' "$uncovered" > "$tmp/plugins"
yq -r '(.opnsense_limits // {}) | to_entries | .[] | [.key, .value] | @tsv' "$uncovered" > "$tmp/limits"

awk -F '\t' '
    function plain(action) { action = tolower(action); gsub(/_/, "", action); return action }
    function trim(text) { gsub(/^[ `]+|[ `]+$/, "", text); return text }
    function fail(text) { print "coverage-check: " text > "/dev/stderr"; bad = 1 }
    function listed(key) { if (key in reason) { used[key] = 1; return 1 } return 0 }
    # Controllers with these base classes write no model through get and set.
    function readonly(base) { return base ~ /^(ApiControllerBase|ApiMutableServiceControllerBase|LeasesController)$/ }
    function note_ids(text,   list, n, i) { n = split(text, list, ","); for (i = 1; i <= n; i++) if (trim(list[i]) != "") shown[trim(list[i])] = 1 }
    function inside_table() {
        if (/^<!-- BEGIN controllers/) table = 1
        if (/^<!-- END controllers/ || /^### /) table = 0
        return table && /^\| .*`/
    }
    FILENAME == ARGV[1] { entry[$1] = 1; id[$4] = 1; if ($2 == "item") added[$1, plain($3)] = 1; next }
    FILENAME == ARGV[2] && $1 == "" { next }
    FILENAME == ARGV[2] { if ($2 == "") fail("\"" $1 "\" has no reason"); reason[$1] = $2; next }
    FILENAME == ARGV[3] { tested[$1] = 1; next }
    FILENAME == ARGV[4] { limit[$1] = $2; next }
    FILENAME == ARGV[5] {
        if (!inside_table()) next
        split($0, cell, "|")
        path = trim(cell[3])
        base = trim(cell[4])
        rows++
        known[path] = 1
        actions[path] = trim(cell[5])
        note_ids(cell[6])
        n = split(cell[5], action, ",")
        for (i = 1; i <= n; i++) known[path " " trim(action[i])] = 1
        if (!readonly(base)) known[path " set"] = 1
        if (!(path in entry)) {
            if (!readonly(base) && !listed(path)) fail(path " has neither a catalog entry nor a line in " ARGV[2])
            next
        }
        for (i = 1; i <= n; i++) {
            name = trim(action[i])
            if (name !~ /^add/ || name ~ /ApiKey$/) continue
            if ((path, plain(name)) in added) covered[path " " name] = 1
            else if (!listed(path " " name)) fail(path " " name " has neither a catalog entry nor a line in " ARGV[2])
        }
        next
    }
    {
        if (!inside_table()) next
        split($0, cell, "|")
        package = trim(cell[3])
        plugin[package] = 1
        note_ids(cell[5])
        n = split(cell[4], list, ",")
        for (i = 1; i <= n; i++) {
            path = trim(list[i])
            known[path] = 1
            if (package in tested && path !~ /\/service$/ && !(path in entry) && !listed(path))
                fail(path " (" package ") has neither a catalog entry nor a line in " ARGV[2])
        }
    }
    END {
        if (rows == 0) fail("no controller table in " ARGV[5])
        for (package in tested) if (!(package in plugin)) fail(package " is not in " ARGV[6])
        for (key in reason) {
            if (!(key in known)) fail("\"" key "\" in " ARGV[2] " names no API controller or action")
            else if (key in entry) fail(key " has a catalog entry; remove its line from " ARGV[2] " or name the missing action")
            else if (key in covered) fail(key " has a catalog entry; remove its line from " ARGV[2])
        }
        for (key in reason) if (reason[key] ~ /^does not fit/ && !(key in limit)) fail(key " does not fit, but its actions are not listed in opnsense_limits")
        for (key in limit) {
            if (!(key in reason) || (reason[key] != "" && reason[key] !~ /^does not fit/)) fail("\"" key "\" in opnsense_limits has no line that starts with \"does not fit\"")
            else if (limit[key] != actions[key]) fail(key " has other actions now: " actions[key] ". Decide again whether it fits, then update opnsense_limits")
        }
        for (key in id) if (!(key in shown)) fail(key " is missing in the Catalog column of " ARGV[5] " or " ARGV[6] "; run make api-inventory")
        if (!bad) for (key in shown) if (!(key in id)) fail(key " in the Catalog column has no catalog entry; run make api-inventory")
        exit bad
    }
' "$tmp/catalog" "$tmp/uncovered" "$tmp/plugins" "$tmp/limits" "$core_doc" "$plugins_doc" 2> "$tmp/errors" || {
    sed "s|$tmp/uncovered|$uncovered|" "$tmp/errors" | sort >&2
    exit 1
}
