# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Prints the integration tests a branch affects, one name per line: changed playbooks and the playbooks of changed catalog entries.
# Module code adds a fixed selection and every scenario. A shared step or the tested release prints "test-*" and "scenario-*". Usage: bash tools/changed-tests.sh <base>
# The generated _presets.py does not count as module code, because the changed catalog entries already name the tests.
set -euo pipefail

base=$(git merge-base HEAD "$1")
changed=$({ git diff --name-only "$base"; git ls-files --others --exclude-standard; } | { grep -vx plugins/module_utils/_presets.py || true; } | sort -u)
tests=tests/integration
# Together these use every catalog key that changes how the modules work, checked by make changed-tests-test.
selection="test-cron-job-item test-interfaces-assignment-item test-interfaces-vip-item test-kea-dhcpv4-subnet-item
    test-nodeexporter-general-settings test-trust-cert-item test-unbound-general-settings test-wireguard-peer-item"

if grep -qE "^($tests/tasks/|meta/release\.yml$|meta/runtime\.yml$)" <<< "$changed"; then
    printf '%s\n' 'test-*' 'scenario-*'
    exit 0
fi

# Prints id and content of every catalog entry of the file on stdin, one line per entry.
entries() { yq -o json -I 0 '.opnsense_areas // {} | to_entries | .[]' | jq -Sc .; }

{
    if grep -qE "^plugins/(modules|module_utils)/" <<< "$changed"; then
        for name in $selection; do
            if [ ! -e "$tests/$name.yml" ]; then
                echo "changed-tests: the selected test $name does not exist" >&2
                exit 1
            fi
            echo "$name"
        done
        for file in "$tests"/scenario-*.yml; do basename "$file" .yml; done
    fi
    sed -nE "s,^$tests/((test|scenario)-[^/]*)\.yml$,\1,p" <<< "$changed"
    sed -nE "s,^docs/examples/([^/]*)\.yml$,scenario-\1,p" <<< "$changed"
    { grep '^meta/areas/' <<< "$changed" || true; } | while read -r file; do
        old=$({ git show "$base:$file" 2> /dev/null || true; } | entries)
        new=$({ cat "$file" 2> /dev/null || true; } | entries)
        { comm -3 <(sort <<< "$old") <(sort <<< "$new") | jq -r .key | sort -u; } | while read -r id; do
            grep -lE "opnsense_areas\['$id'\]|preset: $id\b" "$tests"/test-*.yml "$tests"/scenario-*.yml | xargs -I{} basename {} .yml || true
        done
    done
} | sort -u | while read -r name; do
    if [ -e "$tests/$name.yml" ]; then echo "$name"; fi
done
