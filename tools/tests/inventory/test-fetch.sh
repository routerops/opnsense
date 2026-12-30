# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs tools/api-inventory.sh offline against the fixture tree and checks the spliced docs and the failure messages.
# Usage: bash tools/tests/inventory/test-fetch.sh, from the repository root (make inventory-test).
set -euo pipefail

fixtures=tools/tests/inventory
# shellcheck source=tools/tests/inventory/stubs.sh
source "$fixtures/stubs.sh"
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

fail() {
    echo "inventory-test: $1" >&2
    exit 1
}

reset_docs() {
    cp "$fixtures/doc.md" "$tmp/core.md"
    cp "$fixtures/doc.md" "$tmp/plugins.md"
}

run() {
    bash tools/api-inventory.sh "$fixtures/catalog.yml" 26.7.9 "$tmp/core.md" "$tmp/plugins.md" > "$tmp/log" 2>&1
}

unchanged() {
    cmp -s "$fixtures/doc.md" "$tmp/plugins.md" || fail "$1 changed the plugins doc"
}

reset_docs
run || { cat "$tmp/log" >&2; fail "the run against the fixture tree failed"; }
for doc in core plugins; do
    awk '/^<!-- END controllers/ { inside = 0 } inside { print } /^<!-- BEGIN controllers/ { inside = 1 }' "$tmp/$doc.md" \
        | diff -u "$fixtures/expected/$doc.md" - || fail "$doc.md holds the wrong table"
    diff <(sed '/^<!-- BEGIN controllers/,/^<!-- END controllers/d' "$fixtures/doc.md") \
        <(sed '/^<!-- BEGIN controllers/,/^<!-- END controllers/d' "$tmp/$doc.md") || fail "$doc.md changed outside the markers"
done

reset_docs
if STUB=truncated run; then fail "a truncated tree was accepted"; fi
grep -q 'opnsense/core.*26\.7\.9' "$tmp/log" || fail "the truncated-tree message does not name repository and tag"
unchanged "a truncated tree"

if STUB=missing run; then fail "a missing plugins tag was accepted"; fi
grep -q 'opnsense/plugins.*26\.7\.9' "$tmp/log" || fail "the missing-tag message does not name repository and tag"
cmp -s "$fixtures/doc.md" "$tmp/core.md" || fail "a missing plugins tag changed the core doc"

sed '/^<!-- END controllers/d' "$fixtures/doc.md" > "$tmp/core.md"
if run; then fail "a doc without the END marker was accepted"; fi
grep -q "$tmp/core.md" "$tmp/log" || fail "the marker message does not name the doc"
unchanged "a missing marker"
