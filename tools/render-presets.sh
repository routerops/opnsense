# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Prints plugins/module_utils/_presets.py: the options of each catalog entry that the modules read.
# Usage: bash tools/render-presets.sh <catalog> (make docs)
set -euo pipefail

cat <<'PY'
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: BSD-2-Clause
# Internal to routerops.opnsense, not a public API. It may change in any release.
# Generated from meta/areas/ by make docs; do not edit.

from __future__ import annotations

PY
yq -o=json '.opnsense_areas' "$1" | jq -r '
  def python(indent):
    if type == "object" then
      "{\n" + (to_entries | map(indent + "    " + (.key | tojson) + ": " + (.value | python(indent + "    ")) + ",\n") | add) + indent + "}"
    elif type == "array" and length > 10 then "[\n" + (map(indent + "    " + tojson + ",\n") | add) + indent + "]"
    elif type == "array" then "[" + (map(tojson) | join(", ")) + "]"
    else tojson end;
  ["module", "path", "key", "lookup", "actions", "apply", "id_format", "always_send", "ordered_fields", "separators", "secret_fields",
   "plugin", "min_version"] as $keys
  | with_entries(.value |= (. as $entry | reduce ($keys[] | select($entry[.] != null)) as $key ({}; .[$key] = $entry[$key])))
  | "PRESETS = " + python("")'
