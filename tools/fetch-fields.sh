# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Writes meta/fields/<id>.yml from each entry's model XML at the tested release; needs network.
# Usage: bash tools/fetch-fields.sh <catalog> [<id>]; without an id it also writes the release to meta/fields.yml; run from the repository root (make fields).
set -euo pipefail

catalog=$1
only=${2:-}
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
mkdir -p meta/fields

version=$(yq '.opnsense_tested' "$catalog")
if [ -n "$only" ] && [ "$(yq '.opnsense_fields_release' meta/fields.yml)" != "$version" ]; then
    echo "fetch-fields: meta/fields.yml is for another release than $version; run make fields without ID" >&2
    exit 1
fi

ids=$(yq '.opnsense_areas | keys | .[]' "$catalog")
if [ -n "$only" ] && ! grep -qx "$only" <<<"$ids"; then
    echo "fetch-fields: no catalog entry '$only' in $catalog" >&2
    exit 1
fi

for id in $ids; do
    [ -z "$only" ] || [ "$id" = "$only" ] || continue
    plugin_dir=$(yq ".opnsense_areas.$id.model.plugin_dir // \"\"" "$catalog")
    file=$(yq ".opnsense_areas.$id.model.file" "$catalog")
    node=$(yq ".opnsense_areas.$id.model.node // \"\"" "$catalog")
    base=core/$version
    [ -z "$plugin_dir" ] || base=plugins/$version/$plugin_dir
    url="https://raw.githubusercontent.com/opnsense/$base/src/opnsense/mvc/app/models/OPNsense/$file"
    if ! curl -fsSL "$url" -o "$tmp/$id.xml"; then
        echo "fetch-fields: entry '$id': download of $url failed" >&2
        exit 1
    fi
    if ! bash tools/extract-fields.sh "$tmp/$id.xml" "$node" > "$tmp/$id.fields.yml"; then
        echo "fetch-fields: entry '$id' failed" >&2
        exit 1
    fi
    {
        printf '# SPDX-%s: routerops.opnsense contributors\n' FileCopyrightText
        printf '# SPDX-%s: GPL-3.0-or-later\n' License-Identifier
        printf '# Generated from the OPNsense model XML by make fields; do not edit.\n---\n'
        F="$tmp/$id.fields.yml" \
            yq -n '.fields = load(strenv(F)) | (.. | select(tag == "!!str")) style = "double"'
    } > "$tmp/$id.out"
    mv "$tmp/$id.out" "meta/fields/$id.yml"
    echo "meta/fields/$id.yml: $version"
done

if [ -z "$only" ]; then
    {
        printf '# SPDX-%s: routerops.opnsense contributors\n' FileCopyrightText
        printf '# SPDX-%s: GPL-3.0-or-later\n' License-Identifier
        printf '# The OPNsense release meta/fields/ was read from; written by make fields, do not edit.\n---\n'
        printf 'opnsense_fields_release: "%s"\n' "$version"
    } > meta/fields.yml
fi
