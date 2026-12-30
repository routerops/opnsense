# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Offline stand-ins for gh and curl that serve tools/tests/inventory/src. STUB=truncated and STUB=missing make gh fail.
# Usage: source it, then run tools/api-inventory.sh with bash from the repository root.

gh() {
    local repo=${2#repos/opnsense/}
    repo=${repo%%/*}
    case ${STUB:-}:$repo in
        truncated:*) echo '{"truncated": true, "tree": []}' ;;
        missing:plugins) echo 'gh: Not Found (HTTP 404)' >&2; return 1 ;;
        *) (cd "tools/tests/inventory/src/$repo" && find . -type f | sed 's|^\./||') \
            | jq -R '{path: ., type: "blob"}' | jq -s '{truncated: false, tree: .}' ;;
    esac
}

curl() {
    local out url path
    while [ $# -gt 0 ]; do
        case $1 in
            -o) out=$2; shift 2 ;;
            https://*) url=$1; shift ;;
            *) shift ;;
        esac
    done
    path=${url#https://raw.githubusercontent.com/opnsense/}
    mkdir -p "$(dirname "$out")"
    cp "tools/tests/inventory/src/${path%%/*}/${path#*/*/}" "$out"
}

export -f gh curl
