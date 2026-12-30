# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Runs groups of make targets in parallel and the targets of one group in order. Prints the log of each failed target.
# Usage: bash tools/run-checks.sh "<target> [<target>...]"...; run from the repository root (make check).
set -uo pipefail

logs=build/check
mkdir -p "$logs"

run_group() {
    local target failed=0
    for target in "$@"; do
        if make --no-print-directory -o collection-tree -o collection-tree-oldest "$target" > "$logs/$target.log" 2>&1; then
            echo "ok      $target"
        else
            echo "FAILED  $target, see $logs/$target.log"
            tail -n 30 "$logs/$target.log" | sed 's/^/        /'
            failed=1
        fi
    done
    return "$failed"
}

pids=()
for group in "$@"; do
    read -r -a targets <<< "$group"
    run_group "${targets[@]}" &
    pids+=("$!")
done

failed=0
for pid in "${pids[@]}"; do
    wait "$pid" || failed=1
done
exit "$failed"
