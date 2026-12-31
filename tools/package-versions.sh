# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Stores the versions of the watched packages from the test firewall. Reads OPNSENSE_URL and the admin key from the environment (make package-versions).
# Usage: bash tools/package-versions.sh <list> <sources> <release>, from the repository root.
set -euo pipefail

list=$1
sources=$2
release=$3
: "${OPNSENSE_URL:?}" "${OPNSENSE_ADMIN_API_KEY:?}" "${OPNSENSE_ADMIN_API_SECRET:?}"
tls=()
[ "${OPNSENSE_VALIDATE_CERTS:-true}" != false ] || tls=(--insecure)

# the key goes in on stdin, so that it never shows up in the process list
info=$(printf 'user = "%s:%s"\n' "$OPNSENSE_ADMIN_API_KEY" "$OPNSENSE_ADMIN_API_SECRET" |
    curl -fsS -m 60 ${tls[@]+"${tls[@]}"} -K - "$OPNSENSE_URL/api/core/firmware/info")

running=$(jq -r '.product.product_version' <<< "$info")
if [[ "$running" != "$release" && "$running" != "${release}_"* && "$running" != "${release}p"* ]]; then
    echo "package-versions: the test firewall runs $running, not $release" >&2
    exit 1
fi

for name in $(yq '.opnsense_manual_checks[].packages[]' "$list" | sort -u); do
    version=$(jq -r --arg name "$name" '.package[] | select(.name == $name and .installed == "1") | .version' <<< "$info")
    [ -n "$version" ] || { echo "package-versions: $name is not installed on the test firewall" >&2; exit 1; }
    RELEASE=$release NAME=$name VERSION=$version yq -i \
        '.opnsense_manual_sources[strenv(RELEASE)].packages[strenv(NAME)] = strenv(VERSION) | .opnsense_manual_sources[strenv(RELEASE)].packages[strenv(NAME)] style = "double"' "$sources"
    echo "$name $version"
done
