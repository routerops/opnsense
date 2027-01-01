# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Merges <meta>/release.yml and <meta>/areas/*.yml into one catalog file.
# Usage: bash tools/merge-catalog.sh <meta> <out> (make catalog)
# The tests, the docs generator and the tools read the result.
set -euo pipefail

meta=$1
out=$2
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
fail() {
    echo "merge-catalog: $1" >&2
    exit 1
}

for file in "$meta"/areas/*.yml; do
    area=$(basename "$file" .yml)
    [ "$(yq 'keys | join(",")' "$file")" = opnsense_areas ] || fail "$file must hold only opnsense_areas"
    other=$(AREA=$area yq '.opnsense_areas[] | select(.area != strenv(AREA)) | .area' "$file" | head -1)
    [ -z "$other" ] || fail "$file holds an entry of the area '$other'"
    todo=$(awk '/(^|[^A-Za-z])TODO([^A-Za-z]|$)/ && !found { print FNR; found = 1 }' "$file")
    [ -z "$todo" ] || fail "$file:$todo still has a TODO"
    # Read from the text, because yq keeps only the last of two equal keys.
    sed -n 's/^  \([^ #][^:]*\):$/\1/p' "$file" >> "$tmp/ids"
done
duplicate=$(sort "$tmp/ids" | uniq -d | head -1)
[ -z "$duplicate" ] || fail "catalog entry '$duplicate' exists twice"

{
    cat "$meta/release.yml"
    echo "opnsense_areas:"
    for file in "$meta"/areas/*.yml; do sed '1,/^opnsense_areas:$/d' "$file"; done
} > "$tmp/catalog"
[ "$(yq '.opnsense_areas | length' "$tmp/catalog")" = "$(wc -l < "$tmp/ids" | tr -d ' ')" ] || fail "the merged catalog lost an entry"
mkdir -p "$(dirname "$out")"
mv "$tmp/catalog" "$out"
