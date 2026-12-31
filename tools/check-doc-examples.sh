# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Checks the tasks with a preset in the YAML blocks of hand-written pages: preset, module, lookup and always_send fields, field names.
# Usage: bash tools/check-doc-examples.sh <catalog> <fields directory> <page>... (make docs-examples)
# new_field stands for a field of a future OPNsense release and is allowed.
set -euo pipefail

catalog=$(yq -o=json -I0 '.opnsense_areas' "$1")
fields=$2
shift 2
checked=0
failed=0
problem() {
    echo "$1" >&2
    failed=1
}

for page in "$@"; do
    tasks=$(awk '/^```yaml$/ { block = 1; next } /^```/ { if (block) print "---"; block = 0 } block' "$page" | yq -o=json -I0 '.' |
        jq -c '.. | objects | select(has("name")) | .name as $name | to_entries[]
            | select((.key | startswith("routerops.opnsense.")) and (.value | type == "object" and has("preset")))
            | {name: $name, module: (.key | ltrimstr("routerops.opnsense.")), args: .value}')
    while read -r task; do
        [ -n "$task" ] || continue
        checked=$((checked + 1))
        preset=$(jq -r .args.preset <<< "$task")
        where="$page: '$(jq -r .name <<< "$task")'"
        entry=$(jq -c --arg id "$preset" '.[$id] // empty' <<< "$catalog")
        if [ -z "$entry" ]; then
            problem "$where: unknown preset '$preset'"
            continue
        fi
        module=$(jq -r .module <<< "$entry")
        [ "$module" = "$(jq -r .module <<< "$task")" ] || problem "$where: preset '$preset' belongs to routerops.opnsense.$module"
        known=$(yq -o=json -I0 '[.fields[].name]' "$fields/$preset.yml")
        while read -r message; do
            [ -z "$message" ] || problem "$where: $message"
        done <<< "$(jq -r --argjson entry "$entry" --argjson known "$known" '
            def names: [paths(type != "object") | select(all(.[]; type == "string")) | join(".")];
            ($known + ($entry.api_fields // {} | keys) + ["new_field"]) as $allowed
            | (.args.lookup // $entry.lookup // []) as $lookup
            | (.args.always_send // $entry.always_send // []) as $always
            | (.args.items // [{fields: .args.fields}])
            | if type == "array" then .[] else empty end
            | (.state // "present") as $state
            | (.fields | names) as $fields
            | ((.write_only // {}) | names) as $write_only
            | (($lookup + if $state == "present" then $always else [] end) - $fields | unique[] | "field \u0027\(.)\u0027 is missing"),
              (($fields + $write_only) - $allowed | unique[] | "field \u0027\(.)\u0027 is not in the model")' <<< "$task")"
    done <<< "$tasks"
done
[ "$checked" -gt 0 ] || problem "no example with a preset found"
[ "$failed" = 0 ] && echo "$checked examples checked"
exit "$failed"
