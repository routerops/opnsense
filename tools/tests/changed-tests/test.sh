# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Checks which integration tests tools/changed-tests.sh picks for a change, in a throwaway repository with a copy of the files it reads.
# Usage: bash tools/tests/changed-tests/test.sh <catalog>; run from the repository root (make changed-tests-test).
set -euo pipefail

catalog=$PWD/$1
tmp=$(mktemp -d)
trap 'rm -r "$tmp" < /dev/null' EXIT
failed=0

mkdir -p "$tmp/tests" "$tmp/docs"
cp -R meta plugins tools "$tmp"
cp -R tests/integration "$tmp/tests"
cp -R docs/examples "$tmp/docs"
cd "$tmp"
git init -q -b main .
# commit <message>
commit() {
    git add -A
    git -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q -m "$1"
}
commit base

# picks <changed file> <text to append>: prints what the script picks for this one change.
picks() {
    printf '%s\n' "$2" >> "$1"
    local rc=0
    bash tools/changed-tests.sh main || rc=$?
    git checkout -q -- .
    return "$rc"
}
# expect <what> <wanted> <got>
expect() {
    if [ "$2" != "$3" ]; then
        printf 'changed-tests test: %s\nwanted:\n%s\ngot:\n%s\n' "$1" "$2" "$3" >&2
        failed=1
    fi
}

all=$(printf '%s\n' 'test-*' 'scenario-*')
module=$(picks plugins/modules/item.py '# change')
expect "a shared step runs every test" "$all" "$(picks tests/integration/tasks/item-add.yml '# change')"
expect "the tested release runs every test" "$all" "$(picks meta/release.yml '# change')"
expect "generated presets run no test" "" "$(picks plugins/module_utils/_presets.py '# change')"
expect "a changed test runs alone" test-auth-group-item "$(picks tests/integration/test-auth-group-item.yml '# change')"
expect "module_utils pick the same tests as a module" "$module" "$(picks plugins/module_utils/_client.py '# change')"
expect "every scenario runs after a module change" "$(find tests/integration -name "scenario-*.yml" -exec basename {} .yml \; | sort)" "$(grep '^scenario-' <<< "$module" || true)"

echo '# change' >> tests/integration/test-auth-group-item.yml
expect "a changed test runs next to the selection" "$(sort <<< "$module"$'\n'test-auth-group-item)" "$(picks plugins/modules/item.py '# change')"

[ "$(grep -c '^test-' <<< "$module")" -lt 12 ] || { echo "changed-tests test: a module change picks too many tests" >&2; failed=1; }

# The selection has to use every catalog key that changes how the modules work.
ids=$(grep '^test-' <<< "$module" | while read -r name; do
    [ ! -e "tests/integration/$name.yml" ] || sed -nE "s/^    opnsense_test_area: .*opnsense_areas\['([a-z0-9_]+)'\].*/\1/p" "tests/integration/$name.yml"
done)
missing=$(yq -o json '.opnsense_areas' "$catalog" | jq -r --arg ids "$ids" '
    ["path", "key", "area", "title", "module", "model", "privileges", "plugin", "min_version", "note", "examples"] as $plain
    | ([.[] | keys[]] | unique) - $plain - ([.[($ids | split("\n"))[]] // {} | keys[]] | unique) | join(", ")')
expect "the selection covers every catalog key" "" "$missing"

git mv tests/integration/test-cron-job-item.yml tests/integration/test-cron-jobs-item.yml
commit renamed
if picks plugins/modules/item.py '# change' > log 2>&1; then
    echo "changed-tests test: a selected test that does not exist was accepted" >&2
    failed=1
fi
exit "$failed"
