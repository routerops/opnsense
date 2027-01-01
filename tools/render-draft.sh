# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Prints draft catalog entries for one API controller, read from the source trees <src>/core and <src>/plugins. Works offline.
# Usage: bash tools/render-draft.sh <src> <catalog> <api path> [<plugin dir>], from the repository root. tools/draft-entry.sh downloads the trees.
set -euo pipefail
export LC_ALL=C

src=$1
catalog=$2
path=$3
plugin_dir=${4:-}
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
fail() {
    echo "render-draft: $1" >&2
    exit 1
}
[[ $path =~ ^[a-z0-9]+/[a-z0-9_]+$ ]] || fail "usage: API=<module>/<controller>, for example interfaces/loopback_settings"

tree=$src/core
[ -z "$plugin_dir" ] || tree=$src/plugins/$plugin_dir
app=$tree/src/opnsense/mvc/app
core_acl=$src/core/src/opnsense/mvc/app/models/OPNsense/Core/ACL/ACL.xml

# Prints the controller file of an API path, or nothing.
controller_file() {
    local wanted
    wanted=$(tr -d _ <<< "$1")
    find "$app/controllers/OPNsense" -path '*/Api/*Controller.php' 2> /dev/null | awk -F / -v wanted="$wanted" '
        { name = $NF; sub(/Controller\.php$/, "", name) }
        !found && tolower($(NF - 2) "/" name) == wanted { print; found = 1 }'
}

# Prints a controller and its parents from the same folder, controller first. Stops at a parent from another namespace.
with_parents() {
    local file=$1 parent
    while [ -f "$file" ]; do
        echo "$file"
        parent=$(sed -nE 's/^((abstract|final) )?class +[A-Za-z0-9_]+ +extends +([A-Za-z0-9_\\]+).*/\3/p' "$file" | awk 'NR == 1')
        [[ $parent != *\\* ]] || break
        file=$(dirname "$file")/$parent.php
    done
}

# Prints base class, literal static properties and functions of a controller and its parents as JSON. The controller wins over a parent.
# Each function lists its getBase() style calls with their leading literal arguments, and the actions it calls on $this.
parse() {
    awk '
        function literal(    quote, end, value) {
            sub(/^[ \t]+/, "", rest)
            quote = substr(rest, 1, 1)
            if (quote != "\"" && quote != "\047") return ""
            rest = substr(rest, 2)
            end = index(rest, quote)
            value = substr(rest, 1, end - 1)
            rest = substr(rest, end + 1)
            sub(/^[ \t]+/, "", rest)
            return rest ~ /^[,)]/ && value ~ /^[A-Za-z0-9_.-]+$/ ? value : ""
        }
        function emit(name, body,    calls, runs, kind, first, second) {
            if (name in seen) return
            seen[name] = 1
            rest = body
            while (match(rest, /->(get|add|set|del|search)Base\(/)) {
                kind = substr(rest, RSTART + 2, RLENGTH - 7)
                rest = substr(rest, RSTART + RLENGTH)
                first = literal()
                second = ""
                if (first != "" && kind !~ /^(del|search)$/ && rest ~ /^,/) { rest = substr(rest, 2); second = literal() }
                calls = calls (calls == "" ? "" : ",") sprintf("{\"kind\":\"%s\",\"first\":\"%s\",\"second\":\"%s\"}", kind, first, second)
            }
            rest = body
            while (match(rest, /\$this->[A-Za-z0-9_]+Action\(/)) {
                runs = runs (runs == "" ? "" : ",") "\"" substr(rest, RSTART + 7, RLENGTH - 14) "\""
                rest = substr(rest, RSTART + RLENGTH)
            }
            functions = functions (functions == "" ? "" : ",") sprintf("{\"name\":\"%s\",\"calls\":[%s],\"runs\":[%s]}", name, calls, runs)
        }
        function flush(    name, next_name, start) {
            name = ""
            while (match(text, /function[ \t]+&?[A-Za-z0-9_]+[ \t]*\(/)) {
                start = RSTART + RLENGTH
                next_name = substr(text, RSTART, RLENGTH)
                gsub(/function|[ \t&(]/, "", next_name)
                if (name != "") emit(name, substr(text, 1, RSTART - 1))
                name = next_name
                text = substr(text, start)
            }
            if (name != "") emit(name, text)
            text = ""
        }
        FNR == 1 { flush() }
        /^[ \t]*(\/\/|\/\*|\*|#)/ { next }
        /^((abstract|final) )?class .* extends / {
            base = $0
            sub(/^.* extends +/, "", base)
            sub(/[ \t\r{].*$/, "", base)
            sub(/^.*\\/, "", base)
        }
        /static +\$internalModel(Name|Class) *= *["\047]/ {
            value = $0
            sub(/^[^=]*= *["\047]/, "", value)
            sub(/["\047].*$/, "", value)
            gsub(/\\+/, "/", value)
            sub(/^\//, "", value)
            if ($0 ~ /internalModelName/) { if (model_name == "") model_name = value }
            else if (model_class == "") model_class = value
        }
        { sub(/\r$/, ""); text = text " " $0 }
        END {
            flush()
            printf "{\"base\":\"%s\",\"name\":\"%s\",\"class\":\"%s\",\"functions\":[%s]}\n", base, model_name, model_class, functions
        }
    ' "$@"
}

read_controller() {
    local files=() file
    while read -r file; do files+=("$file"); done < <(with_parents "$1")
    parse "${files[@]}"
}

controller=$(controller_file "$path")
[ -n "$controller" ] || fail "no controller for $path in ${plugin_dir:-opnsense/core}. For a plugin, set PLUGIN_DIR to its folder, see docs/plugins.md"
read_controller "$controller" > "$tmp/controller.json"
class=$(jq -r .class "$tmp/controller.json")
[ -n "$class" ] || fail "$path sets no internalModelClass, so this tool cannot read it. Check the controller yourself to see if the API fits"
[[ $class == OPNsense/* ]] || fail "the model $class of $path is outside the OPNsense folder, which model.file of a catalog entry cannot name"
model=${class#OPNsense/}.xml
xml=$app/models/OPNsense/$model
[ -f "$xml" ] || fail "the model $model of $path is not in ${plugin_dir:-opnsense/core}"

service=$(controller_file "${path%%/*}/service")
if [ -n "$service" ]; then read_controller "$service"; else echo null; fi > "$tmp/service.json"

# Privileges from the model's folder come first, then those from Core.
for acl in "$(dirname "$xml")/ACL/ACL.xml" "$core_acl"; do
    [ -f "$acl" ] || continue
    folder=$(basename "$(dirname "$(dirname "$acl")")")
    yq -p xml -o json '.acl' "$acl" | jq -c --arg acl "$folder" 'to_entries[] | select(.value | type == "object")
        | {name: .key, title: .value.name, acl: $acl, patterns: ([.value.patterns.pattern?] | flatten | map(select(type == "string")))}'
done | jq -s . > "$tmp/acl.json"

# An existing entry of the same API module decides the area.
area=$(M=${path%%/*} yq '[.opnsense_areas[] | select((.path // "") | split("/") | .[0] == strenv(M)) | .area] | unique | .[0] // strenv(M)' "$catalog")

# The IDs of the password fields in the forms of the module.
forms=$(dirname "$(dirname "$controller")")/forms
for form in "$forms"/*.xml; do
    [ ! -f "$form" ] || yq -p xml -o json '.' "$form" | jq '.. | objects | select(.type? == "password") | .id | strings'
done | jq -s 'unique' > "$tmp/passwords.json"

plugin=
if [ -n "$plugin_dir" ]; then
    plugin=$(awk '/^PLUGIN_NAME[ \t]*[?:]?=/ { sub(/^[^=]*=[ \t]*/, ""); sub(/[ \t\r].*$/, ""); print; exit }' "$tree/Makefile")
    [ -n "$plugin" ] || fail "no PLUGIN_NAME in $plugin_dir/Makefile"
fi

# Fields outside the item lists: root is true if the model root has some, containers names every container that holds some.
yq -p xml -o json '.model.items' "$xml" | jq -c '(objects // {}) |
    def field: type == "object" and has("+@type") and (.["+@type"] | test("ArrayField$") | not);
    def holds: type == "object" and (has("+@type") | not) and any(.[]; field or holds);
    {root: any(.[]; field), containers: [to_entries[] | select(.value | holds) | .key]}' > "$tmp/settings.json"

# The fields of each item type. Null when tools/extract-fields.sh cannot read the node.
jq -r '[.functions[].calls[] | select(.kind == "get") | .second | select(. != "")] | unique[]' "$tmp/controller.json" | while read -r node; do
    if bash tools/extract-fields.sh "$xml" "$node" > "$tmp/fields.yml" 2> /dev/null; then
        yq -o json -I0 '.' "$tmp/fields.yml"
    else
        echo null
    fi | jq -c --arg node "$node" '{($node): .}'
done | jq -s 'add // {}' > "$tmp/fields.json"
if bash tools/extract-fields.sh "$xml" > "$tmp/fields.yml" 2> /dev/null; then
    yq -o json '.' "$tmp/fields.yml"
else
    echo null
fi > "$tmp/root.json"

read -r -d '' program <<'JQ' || true
def snake: gsub("(?<a>[a-z0-9])(?<b>[A-Z])"; "\(.a)_\(.b)") | ascii_downcase;
def todo: "TODO " + . | @json;
def names: join(", ");
($path | split("/")[0]) as $module
| $controller[0] as $c
| [$c.functions[] | select(.name | endswith("Action")) | .name |= rtrimstr("Action")] as $actions
| $fields[0] as $fields

# The action named after role and item is used if it makes the matching call (search: always). A named add may also run one that sets the item.
# Without a named action, another one counts if its name fits no other role or item type, such as update or searchJobs.
| def does($role; $key; $node):
    any(.calls[]; .kind == $role and (if $role == "del" or $role == "search" then .first == $node else .first == $key and .second == $node end));
  def action($role; $item):
    ($actions | map(select(does($role; $item.key; $item.node) and (if $role == "search" then .name | startswith("search")
        else (.name | test("^(get|add|set|del|search)") | not) and (.name | endswith($item.suffix)) end)))) as $clear
    | ($actions | map(select((.name | ascii_downcase) == ($role + $item.suffix | ascii_downcase))) | first) as $named
    | if $named == null then
        if ($clear | length) == 1 then $clear[0].name
        elif $clear == [] then "TODO no \($role) action found"
        else "TODO one of \($clear | map(.name) | names)" end
      elif ($named | does($role; $item.key; $item.node)) or $role == "search" then $named.name
      elif $role == "add" and any($named.runs[] as $run | $actions[] | select(.name == $run); does("set"; $item.key; $item.node)) then $named.name
      else "TODO \($named.name) makes no matching model call, check what it returns" end;

[$actions[] | select(.name | test("^get"; "i")) | .name as $name | [.calls[] | select(.kind == "get" and .first != "" and .second != "")] | first
    | select(. != null) | {suffix: $name[3:], key: .first, node: .second}] as $found
| [$found[] | . as $item | .actions = ([["search", "get", "add", "set", "del"][] | {key: ., value: action(.; $item)}] | from_entries)] as $all
| [$all[] | select((.actions.set | startswith("TODO no ")) and (.actions.del | startswith("TODO no ")))] as $skipped
| ($all - $skipped) as $items

# A privilege covers the API when its pattern ends with * and matches every action below the path.
| def covering($api): [$acl[0][] | .pattern = ([.patterns[] | select(startswith("api/") and endswith("*")) | select(.[:-1] as $start | "api/\($api)/" | startswith($start))] | first) | select(.pattern)];
  def privileges($api): covering($api) | if . == [] then . else .[0].acl as $folder | map(select(.acl == $folder)) end;
  def privilege: ["      - name: \(.name)", "        title: \(.title | @json)", "        pattern: \(.pattern)", "        acl: \(.acl)"];

[$actions[].name | select(test("^(reconfigure|apply)")) | "\($path)/\(.)"] as $own
| ($service[0] | if . == null then [] else
    [.functions[].name | select(test("^(reconfigure|apply).*Action$")) | rtrimstr("Action")]
    + (if .base == "ApiMutableServiceControllerBase" then ["reconfigure"] else [] end) | unique | map("\($module)/service/\(.)") end) as $served
| ($own + $served | unique) as $apply
| privileges($path) as $rights
| (if ($apply | length) == 1 and $own == [] then
    privileges($served[0]) | if any(.[]; .name as $name | any($rights[]; .name == $name)) then [] else . end else [] end) as $apply_rights

| def apply_lines:
    if $apply == [] then ["    apply: " + ("no apply action found. Look in the other controllers. If a change is active as soon as it is saved, remove this line" | todo)]
    elif ($apply | length) > 1 then ["    apply: " + ("one of \($apply | names)" | todo)]
    elif $own != [] then ["    apply: \($own[0])"]
    else ["    # TODO check that the web page for this API applies changes this way. If not, remove apply", "    apply: \($served[0])"] end;
  def privilege_lines:
    if $rights == [] then ["    privileges: " + ("no privilege covers api/\($path)/*, search the ACL.xml files" | todo)]
    else (if ($rights | length) > 1 then ["    # TODO keep only the privilege of the page that edits this"] else [] end)
        + ["    privileges:"] + ($rights | map(privilege[]))
        + (if $apply_rights == [] then [] else ["      # TODO keep this only if you keep apply"] + ($apply_rights | map(privilege[])) end) end;
  def plugin_lines: if $plugin == "" then [] else ["    plugin: os-\($plugin)"] end;
  def model_lines($node): ["    model:"] + (if $plugin_dir == "" then [] else ["      plugin_dir: \($plugin_dir)"] end)
    + ["      file: \($model)"] + (if $node == "" then [] else ["      node: \($node)"] end);

# Secrets by field name and by the password fields of the forms, whose IDs start with the key.
  def secrets($key):
    map(select(.name as $name | ($passwords[0] | index("\($key).\($name)")) or ((.type | IN("BooleanField", "IntegerField", "OptionField", "ModelRelationField") | not)
        and ($name | test("pass|pwd|pw$|secret|token|credential|psk|priv|prv|key|auth|seed|hmac|otp|api$|device_?id$"; "i")))) | .name);
  def secret_lines:
    if . == [] then [] else ["    secret_fields: " + ("a list, or write_only for fields OPNsense never returns. Fields that look secret: \(names)" | todo)] end;

  def item_lines:
    . as $item | $fields[$item.node] as $list
    | [$list // [] | .[] | select(.required and (has("default") | not)) | .name] as $required
    | (if $list == null then "its fields could not be read from the model" elif $required == [] then "no field is required" else "required fields: \($required | names)" end) as $needs
    | ["  \($area)_\(if $item.suffix == "" or $item.suffix == "Item" then $item.key else $item.suffix end | snake):",
       "    area: \($area)", "    title: " + ("a short name for the item type" | todo), "    module: item", "    path: \($path)", "    key: \($item.key)",
       "    lookup: " + ("a list of the fields that identify an item (\($needs))" | todo)]
    + ([$item.actions | to_entries[] | select(.value != .key + "Item" and .value != .key + "_item")
        | "      \(.key): " + (.value | if startswith("TODO") then @json else . end)] | if . == [] then . else ["    actions:"] + . end)
    + ($list // [] | secrets($item.key) | secret_lines)
    + apply_lines + model_lines($item.node) + privilege_lines + plugin_lines
    + ["    examples: " + ("a list with at least one example (\($needs))" | todo)];

  def settings_lines:
    $settings[0] as $s
    | ["  \($area)_\($path | split("/")[1] | if . == "settings" or . == "general" then "general" else . + "_general" end):",
       "    area: \($area)", "    title: " + ("a short name for the settings" | todo), "    module: settings", "    path: \($path)",
       "    key: " + (if $s.containers == [] then $c.name
         else "one of \((if $s.root then [$c.name] else [] end) + ($s.containers | map($c.name + "." + .)) | names). Put the part after the dot in model.node" | todo end)]
    + (if any($actions[]; .name == "get" or .name == "set") then ["    # TODO the controller has its own get or set action. Check that it returns and accepts every field"] else [] end)
    + (if $root[0] == null then ["    secret_fields: " + ("the fields could not be read from the model. List the ones that hold a secret" | todo)] else ($root[0] | secrets($c.name) | secret_lines) end)
    + apply_lines + model_lines("") + privilege_lines + plugin_lines
    + ["    examples: " + ("a list with at least one example" | todo)];

  ($settings[0] | (.root or .containers != []) and ($items + $skipped | any(.suffix == "") | not)) as $has_settings
| if $items == [] and ($has_settings | not) then "render-draft: \($path) has no item type and no settings this tool can read. Check the controller yourself to see if the API fits\n" | halt_error(1) else . end
| ["# SPDX-FileCopyrightText" + ": routerops.opnsense contributors", "# SPDX-License-Identifier" + ": GPL-3.0-or-later",
   "# Draft of catalog entries for \($path), read from the OPNsense source. Check every value, rename the IDs, and remove the entries you do not need.",
   "# The draft never includes always_send, api_fields, id_format, min_version, ordered_fields, separators or note. The list of secret fields can be incomplete."]
  + ($skipped | map("# Left out \(.key) (\(.node)) because it has no set and no del action."))
  + ["---", "opnsense_areas:"]
  + ($items | map(item_lines[])) + (if $has_settings then settings_lines else [] end)
| .[]
JQ

jq -nr --arg path "$path" --arg area "$area" --arg model "$model" --arg plugin "$plugin" --arg plugin_dir "$plugin_dir" \
    --slurpfile controller "$tmp/controller.json" --slurpfile service "$tmp/service.json" --slurpfile acl "$tmp/acl.json" \
    --slurpfile settings "$tmp/settings.json" --slurpfile fields "$tmp/fields.json" --slurpfile root "$tmp/root.json" --slurpfile passwords "$tmp/passwords.json" "$program"
