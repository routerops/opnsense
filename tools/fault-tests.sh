# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Breaks one step of the shared integration test tasks at a time, in a copy, and expects the matching assert to fail.
# Usage: bash tools/fault-tests.sh <ansible-playbook> <test playbook>...; leaves items on the test firewall, so reset it afterwards.
set -uo pipefail

playbook_bin=$1
shift
work=$(mktemp -d build/fault.XXXXXX)
trap 'rm -r "$work"' EXIT
changed='"{{ opnsense_test_one | combine(opnsense_test_change, recursive=true) }}"'
original='"{{ opnsense_test_one }}"'
failed=0

# fault <task file> <task name> <yq change to its module arguments or the task> <assertion that must fail>
fault() {
    local file=$1 task=$2 change=$3 assertion=$4 copy="$work/tests/integration" test log
    for test in "${tests[@]}"; do
        grep -q "tasks/$file\$" "$test" || continue
        mkdir -p "$work/tests" "$work/build" && cp build/areas.yml "$work/build/" && cp -R tests/integration "$work/" && mv "$work/integration" "$copy"
        TASK=$task yq -i "(.[] | select(.name == strenv(TASK))) |= ($change)" "$copy/tasks/$file"
        log="build/fault-$(basename "$test" .yml).log"
        if cmp -s "tests/integration/tasks/$file" "$copy/tasks/$file"; then
            echo "FAILED  $(basename "$test"): the fault for '$task' changes nothing in $file"
            failed=1
        elif ANSIBLE_COLLECTIONS_PATH=$PWD/build "$playbook_bin" "$copy/$(basename "$test")" > "$log" 2>&1; then
            echo "FAILED  $(basename "$test"): no assert noticed the fault in '$task'"
            failed=1
        elif ! grep -qF "\"assertion\": \"$assertion\"" "$log"; then
            echo "FAILED  $(basename "$test"): the fault in '$task' failed elsewhere, see $log"
            failed=1
        elif [[ $file == settings-* && $file != settings-restore.yml ]] &&
            ! grep -q "All assertions passed" <<< "$(grep -A3 -F "TASK [Assert that the original settings are back]" "$log")"; then
            echo "FAILED  $(basename "$test"): after the fault in '$task' the original settings are not back, see $log"
            failed=1
        else
            echo "ok      $(basename "$test"): '$task'"
        fi
        rm -r "$copy" "$work/build"
    done
}

tests=("$@")
module='.["routerops.opnsense.item"]'

fault item-add.yml 'Add the first item in check mode' 'del(.check_mode)' "opnsense_test_check_add['outcomes'][0]['uuid'] is none"
fault item-add.yml 'Add both items again' "$module.items[0].fields = $changed" "not opnsense_test_again['changed']"
fault item-add.yml 'Add both items again in check mode' "$module.items[0].fields = $changed" "not opnsense_test_again_check['changed']"
fault item-update.yml 'Update the first item' "$module.items[0].fields = $original" "opnsense_test_update['changed']"
fault item-update.yml 'Update the first item again' "$module.items[0].fields = $original" "not opnsense_test_update_again['changed']"
fault item-delete.yml 'Remove both items' "$module.items[1].state = \"query\"" \
    "opnsense_test_delete['outcomes'] | map(attribute='action') | list == ['deleted', 'deleted']"
fault item-examples.yml 'Run each catalog example twice in a row' \
    "$module.items = \"{{ item[0]['items'] | map('combine', {'state': 'absent'} if item[1] == 2 else {}) | list }}\"" \
    "opnsense_test_example_runs['results'] | selectattr('item.1', '==', 2) | selectattr('changed') | list | length == 0"
fault item-cleanup.yml 'Remove the catalog examples' "$module.items = \"{{ item['items'] | map('combine', {'state': 'present'}) | list }}\"" \
    "opnsense_test_examples_left['results'] | map(attribute='outcomes') | flatten | map(attribute='uuid') | select | list | length == 0"
fault item-cleanup.yml 'Remove both test items' "$module.items[0].state = \"present\"" \
    "opnsense_test_left['outcomes'] | map(attribute='uuid') | select | list | length == 0"

module='.["routerops.opnsense.settings"]'
change='"{{ opnsense_test_change }}"'
original="\"{{ opnsense_test_original['settings'] }}\""

fault settings-change.yml 'Change the settings in check mode' 'del(.check_mode)' "not opnsense_test_after_check['changed']"
fault settings-change.yml 'Change the settings' "$module.fields = $original" "opnsense_test_changed['changed']"
fault settings-change.yml 'Change the settings again' "$module.fields = $original" "not opnsense_test_again['changed']"
fault settings-change.yml 'Change the settings again in check mode' "$module.fields = $original" "not opnsense_test_again_check['changed']"
fault settings-examples.yml 'Run each catalog example twice in a row' \
    "$module.fields = \"{{ item[0]['fields'] if item[1] == 1 else opnsense_test_original['settings'] }}\"" \
    "opnsense_test_example_runs['results'] | selectattr('item.1', '==', 2) | selectattr('changed') | list | length == 0"
fault settings-restore.yml 'Restore the original settings' "$module.fields = $change" "not opnsense_test_restored['changed']"
exit "$failed"
