# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Downloads the source of one API controller at an OPNsense tag and writes its draft to <out>/<module>-<controller>.yml. Needs network and gh.
# Usage: bash tools/draft-entry.sh <ref> <catalog> <out> <api path> [<plugin dir>], from the repository root (make draft).
set -euo pipefail

ref=$1
catalog=$2
out=$3
path=$4
plugin_dir=${5:-}
draft=$out/${path//\//-}.yml
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
fail() {
    echo "draft-entry: $1" >&2
    exit 1
}
[[ $path =~ ^[a-z0-9]+/[a-z0-9_]+$ ]] || fail "usage: make draft API=<module>/<controller> [PLUGIN_DIR=<category>/<name>]"
[[ -z $plugin_dir || $plugin_dir =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]] || fail "PLUGIN_DIR is the folder in opnsense/plugins, for example net/mdns-repeater"
[ ! -e "$draft" ] || fail "$draft already exists. Remove it to draft $path again"

fetch() {
    curl -fsSL --retry 3 --create-dirs -o "$tmp/src/$1/$2" "https://raw.githubusercontent.com/opnsense/$1/$ref/$2" || fail "the download of $2 from opnsense/$1 at $ref failed"
}

repo=core
[ -z "$plugin_dir" ] || repo=plugins
gh api "repos/opnsense/$repo/git/trees/$ref?recursive=1" > "$tmp/tree.json" || fail "cannot read the tree of opnsense/$repo at $ref"
[ "$(jq -r '.truncated' "$tmp/tree.json")" = false ] || fail "the tree of opnsense/$repo at $ref is truncated"
jq -r --arg prefix "${plugin_dir:+$plugin_dir/}" --arg module "${path%%/*}" '
    .tree[] | select(.type == "blob") | .path | select(startswith($prefix)) | . as $file | .[($prefix | length):]
    | select(. == "Makefile" and $prefix != ""
        or test("^src/opnsense/mvc/app/(controllers/OPNsense/\($module)/(Api/[^/]+Controller\\.php|forms/[^/]+\\.xml)|models/OPNsense/\($module)/.+\\.xml)$"; "i"))
    | $file' "$tmp/tree.json" > "$tmp/paths"
while read -r file; do fetch "$repo" "$file"; done < "$tmp/paths"
fetch core src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml

bash tools/render-draft.sh "$tmp/src" "$catalog" "$path" "$plugin_dir" > "$tmp/draft.yml"
mkdir -p "$out"
mv "$tmp/draft.yml" "$draft"
echo "$draft: fill in every TODO, then move the entries to meta/areas/"
