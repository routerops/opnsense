# shellcheck shell=bash
# Checks tools/coverage-check.sh against the real files with one fault at a time. Usage: bash tools/tests/coverage/test.sh <catalog>, from the repository root.
set -euo pipefail

catalog=$1
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT

core_doc=docs/core.md
check() { bash tools/coverage-check.sh "$tmp/catalog.yml" "$tmp/uncovered.yml" "$core_doc" docs/plugins.md > "$tmp/log" 2>&1; }

# expect <message> <yq expression for the catalog> <yq expression for the uncovered list>
expect() {
    yq "$2" "$catalog" > "$tmp/catalog.yml"
    yq "$3" meta/uncovered.yml > "$tmp/uncovered.yml"
    if check || ! grep -qF "$1" "$tmp/log" || [ "$(wc -l < "$tmp/log")" -ne 1 ]; then
        echo "coverage-check test: expected only '$1', got:" >&2
        cat "$tmp/log" >&2
        exit 1
    fi
}

expect 'cron/settings has neither' 'del(.opnsense_areas.cron_job)' .
expect 'unbound/settings addAcl has neither' 'del(.opnsense_areas.unbound_acl)' .
expect 'nodeexporter/general (os-node_exporter) has neither' 'del(.opnsense_areas.nodeexporter_general)' .
expect 'cron/settings has a catalog entry; remove its line' . '.opnsense_uncovered["cron/settings"] = "a reason"'
expect 'unbound/settings addAcl has a catalog entry; remove its line' . '.opnsense_uncovered["unbound/settings addAcl"] = "a reason"'
expect '"no/such" in' . '.opnsense_uncovered["no/such"] = "a reason"'
expect '"core/firmware" has no reason' . '.opnsense_uncovered["core/firmware"] = ""'
expect 'os-nothing is not in' . '.opnsense_plugins_tested += ["os-nothing"]'
expect 'core/firmware does not fit, but its actions are not listed' . 'del(.opnsense_limits["core/firmware"])'
expect 'trust/crl has other actions now' . '.opnsense_limits["trust/crl"] = "search"'
expect '"auth/user" in opnsense_limits' . '.opnsense_limits["auth/user"] = "search"'
sed 's/.auth_group.//' docs/core.md > "$tmp/core.md"
core_doc=$tmp/core.md
expect 'auth_group is missing in the Catalog column' . .
sed 's/.auth_group./&, auth_gone/' docs/core.md > "$tmp/core.md"
core_doc=$tmp/core.md
expect 'auth_gone in the Catalog column' . .
