# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Tests tools/manual-checks.sh with a small list and made-up source trees, offline.
# Usage: bash tools/tests/manual-checks/test.sh, from the repository root (make manual-checks).
set -euo pipefail

tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
list=$tmp/list.yml
sources=$tmp/sources.yml

trees() { # <core sha> <plugin sha or empty>
    mkdir -p "$tmp/trees"
    jq -n --arg sha "$1" '{truncated: false, tree: [{path: "src/cron", sha: $sha}]}' > "$tmp/trees/core.json"
    jq -n --arg sha "$2" '{truncated: false, tree: [{path: "acme/src", sha: $sha} | select(.sha != "")]}' > "$tmp/trees/plugins.json"
}
update() { bash tools/manual-checks.sh update "$list" "$sources" "$1" "$tmp/trees" > /dev/null; }
packages() { RELEASE=$1 VERSION=$2 yq -i '.opnsense_manual_sources[strenv(RELEASE)].packages["acme.sh"] = strenv(VERSION)' "$sources"; }
expect() { # <release> <exit code> <text in the output, empty for none>
    local out rc=0
    out=$(bash tools/manual-checks.sh check "$list" "$sources" "$1" 2>&1) || rc=$?
    if [ "$rc" -ne "$2" ] || { [ -n "$3" ] && ! grep -qF -- "$3" <<< "$out"; } || { [ -z "$3" ] && [ -n "$out" ]; }; then
        echo "manual-checks test: release $1, expected exit $2 and '$3', got $rc and:" >&2
        echo "$out" >&2
        exit 1
    fi
}

cat > "$list" <<'LIST'
opnsense_manual_checks:
  cron_apply:
    fact: The apply answers ok
    reason: The test VM cannot make cron fail
    check: Read the controller
    core: [src/cron]
    checked: "26.7.1"
  acme_issue:
    fact: Signing contacts the CA
    reason: No CA is reachable
    check: Read the script
    plugins: [acme/src]
    packages: [acme.sh]
    checked: "26.7.1"
LIST

trees a b
expect 26.7.1 1 'run make manual-sources'
update 26.7.1
expect 26.7.1 1 'acme.sh'
packages 26.7.1 3.1.0
expect 26.7.1 0 ''
expect 26.7.2 1 'cron_apply has no stored sources for 26.7.1 and 26.7.2'

update 26.7.2
packages 26.7.2 3.1.0
expect 26.7.2 0 ''

packages 26.7.2 3.1.1
expect 26.7.2 1 'acme_issue is due: package acme.sh changed from 3.1.0 to 3.1.1'

trees c b
update 26.7.3
packages 26.7.3 3.1.0
expect 26.7.3 1 'cron_apply is due: core/src/cron changed'

trees a ''
update 26.7.4
packages 26.7.4 3.1.0
expect 26.7.4 1 'acme_issue is due: plugins/acme/src is gone'

trees a c
update 26.7.5
packages 26.7.5 3.2.0
expect 26.7.5 1 'acme_issue is due: plugins/acme/src changed, package acme.sh changed from 3.1.0 to 3.2.0. Read the script. Changes: https://github.com/opnsense/plugins/compare/26.7.1...26.7.5'

trees a b
update 27.1
packages 27.1 3.10
expect 27.1 1 'cron_apply is due: 27.1 is a new major release'

yq -i '.opnsense_manual_checks[].checked = "27.1"' "$list"
expect 27.1 0 ''
update 27.1
update 27.1
[ "$(yq '.opnsense_manual_sources | keys | join(" ")' "$sources")" = 27.1 ] || { echo "manual-checks test: update kept a release no entry needs" >&2; exit 1; }
[ "$(yq '.opnsense_manual_sources["27.1"].packages["acme.sh"]' "$sources")" = 3.10 ] || { echo "manual-checks test: update lost the package versions" >&2; exit 1; }

yq -i '.opnsense_manual_checks.cron_apply.core = ["src/typo"]' "$list"
if bash tools/manual-checks.sh update "$list" "$sources" 27.1 "$tmp/trees" > /dev/null 2>&1; then
    echo "manual-checks test: a path that never existed was accepted" >&2
    exit 1
fi

expect 27.1 1 'cron_apply has no stored checksum of core/src/typo'

yq -i 'del(.opnsense_manual_checks.cron_apply.check)' "$list"
expect 27.1 1 "cron_apply needs 'check'"
