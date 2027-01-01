# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Writes the start of an integration test for a catalog entry to <out>/test-<id>-<module>.yml. Works offline and overwrites nothing.
# Usage: bash tools/draft-test.sh <catalog> <fields directory> <out> <id>, from the repository root (make draft-test).
set -euo pipefail

catalog=$1
fields=$2
out=$3
id=${4:-}
fail() {
    echo "draft-test: $1" >&2
    exit 1
}
[[ $id =~ ^[a-z0-9_]+$ ]] || fail "usage: make draft-test ID=<id of a catalog entry>"
entry=$(yq -o json ".opnsense_areas.$id" "$catalog")
[ "$entry" != null ] || fail "no catalog entry '$id'"
[ -f "$fields/$id.yml" ] || fail "$fields/$id.yml is missing, run make fields ID=$id"
module=$(jq -r .module <<< "$entry")
test=$out/test-${id//_/-}-$module.yml
[ ! -e "$test" ] || fail "$test already exists"

required=$(yq -o json '.fields' "$fields/$id.yml" | jq -r '[.[] | select(.required and (has("default") | not)) | "\(.name) (\(.type))"] | join(", ")')
lookup=$(jq -r '.lookup // [] | join(", ")' <<< "$entry")

# Prints a wrapped Jinja expression for a YAML block. It fails with the hint until you put a value in its place.
unset_value() {
    printf '>-\n'
    printf "{{ undef(hint='%s') }}" "$1" | fold -s -w 130 | sed 's/ *$//; s/^/      /'
}

start() {
    printf '# SPDX-%s: routerops.opnsense contributors\n# SPDX-%s: GPL-3.0-or-later\n' FileCopyrightText License-Identifier
    cat << YAML
---
- name: Test the $module module with the preset $id
  hosts: localhost
  gather_facts: false
  vars_files:
    - ../../build/areas.yml
  module_defaults:
    group/routerops.opnsense.opnsense:
      preset: $id
  vars:
    opnsense_test_area: "{{ opnsense_areas['$id'] }}"
YAML
}

item_test() {
    start
    cat << YAML
    opnsense_test_one: $(unset_value "the fields of the first item, including the lookup fields ($lookup). Required without a default: ${required:-none}")
    opnsense_test_two: $(unset_value "the fields of a second item, with other values for $lookup")
    opnsense_test_change: $(unset_value "the fields to change on the first item, without $lookup")
    opnsense_test_wrong: $(unset_value "a field with a value OPNsense rejects")
  tasks:
    - name: Run the $id tests
      block:
        - name: Add the items
          ansible.builtin.include_tasks: tasks/item-add.yml

        - name: Update the first item
          ansible.builtin.include_tasks: tasks/item-update.yml

        - name: Delete the items
          ansible.builtin.include_tasks: tasks/item-delete.yml

        - name: Add an item with an invalid value
          routerops.opnsense.item:
            items:
              - fields: "{{ opnsense_test_one | combine(opnsense_test_wrong) }}"
          register: opnsense_test_invalid
          ignore_errors: true

        - name: Assert that OPNsense rejected the value
          ansible.builtin.assert:
            that:
              - opnsense_test_invalid['failed']
              - opnsense_test_invalid['validations'] is defined

        - name: Run the catalog examples
          ansible.builtin.include_tasks: tasks/item-examples.yml
      always:
        - name: Clean up
          ansible.builtin.include_tasks: tasks/item-cleanup.yml
YAML
}

settings_test() {
    start
    cat << YAML
    opnsense_test_fields: $(unset_value "the fields to read and restore. Include all fields from the examples and from opnsense_test_change, with any value")
    opnsense_test_change: $(unset_value "the fields to change, with values that differ from the original ones in opnsense_test_original")
    opnsense_test_wrong: $(unset_value "a field with a value OPNsense rejects")
  tasks:
    - name: Read the original settings
      ansible.builtin.include_tasks: tasks/settings-read.yml

    - name: Run the $id tests
      block:
        - name: Change the settings
          ansible.builtin.include_tasks: tasks/settings-change.yml

        - name: Set an invalid value
          routerops.opnsense.settings:
            fields: "{{ opnsense_test_wrong }}"
          register: opnsense_test_invalid
          ignore_errors: true

        - name: Assert that OPNsense rejected the value
          ansible.builtin.assert:
            that:
              - opnsense_test_invalid['failed']
              - not opnsense_test_invalid['changed']
              - opnsense_test_invalid['validations'] is defined

        - name: Run the catalog examples
          ansible.builtin.include_tasks: tasks/settings-examples.yml
      always:
        - name: Restore the settings
          ansible.builtin.include_tasks: tasks/settings-restore.yml
YAML
}

mkdir -p "$out"
"${module}_test" > "$test"
echo "$test: replace every undef() and add test cases specific to $id"
