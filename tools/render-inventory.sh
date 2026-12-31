# shellcheck shell=bash
# SPDX-FileCopyrightText: routerops.opnsense contributors
# SPDX-License-Identifier: GPL-3.0-or-later
# Writes <out>/core.md and <out>/plugins.md, the API controller tables of the source trees <src>/core and <src>/plugins.
# Usage: bash tools/render-inventory.sh <src> <catalog> <ref> <out>, from the repository root. Works offline.
set -euo pipefail
export LC_ALL=C

src=$1
catalog=$2
ref=$3
out=$4
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
api=src/opnsense/mvc/app/controllers/OPNsense

# Prints file, module, API path, base class and actions of every controller that is not abstract, separated by tabs.
controllers() {
    awk '
        function flush(    parts, n, name, path, i, c) {
            if (file == "" || abstract) return
            if (base == "") {
                print "render-inventory: no class ... extends in " file > "/dev/stderr"
                bad = 1
                return
            }
            n = split(file, parts, "/")
            name = parts[n]
            sub(/Controller\.php$/, "", name)
            path = tolower(parts[n - 2]) "/"
            for (i = 1; i <= length(name); i++) {
                c = substr(name, i, 1)
                path = path (i > 1 && c ~ /[A-Z]/ ? "_" : "") tolower(c)
            }
            print file "\t" parts[n - 2] "\t" path "\t" base "\t" actions
        }
        FNR == 1 { flush(); file = FILENAME; abstract = 0; base = ""; actions = "" }
        /^[ \t]*abstract[ \t]+class[ \t]/ { abstract = 1 }
        /^[ \t]*(final[ \t]+)?class[ \t]+[A-Za-z0-9_]+[ \t]+extends[ \t]/ {
            base = $0
            sub(/^.*[ \t]extends[ \t]+/, "", base)
            sub(/[ \t\r{].*$/, "", base)
            sub(/^.*\\/, "", base)
        }
        /^[ \t]*((public|final|static)[ \t]+)*function[ \t]+[A-Za-z0-9_]+Action[ \t]*\(/ {
            action = $0
            sub(/^.*function[ \t]+/, "", action)
            sub(/Action[ \t]*\(.*$/, "", action)
            actions = actions (actions == "" ? "" : ", ") action
        }
        END { flush(); exit bad }
    ' "$@"
}

# Prints file, set and add actions that never answer "saved", del actions that never answer "deleted", and 1 when the controller writes
# settings, separated by tabs. Goes by the code of each action. A del action without a set or add action for the same thing is left out.
writes() {
    awk '
        function close_action(    kind, thing) {
            if (stored != "" && index(answer, "return " stored ";")) good = 1
            kind = substr(action, 1, 3)
            thing = substr(action, 4)
            if (kind == "set" || kind == "add") {
                things[thing] = own = 1
                if (!good) unsaved = unsaved (unsaved == "" ? "" : ", ") action
            } else if (kind == "del" && !good) del[++dels] = thing
            action = ""
        }
        function flush(    i, undeleted) {
            close_action()
            if (file != "" && !abstract) {
                for (i = 1; i <= dels; i++) if (del[i] in things) undeleted = undeleted (undeleted == "" ? "" : ", ") "del" del[i]
                print file "\t" unsaved "\t" undeleted "\t" (own || mutable) + 0
            }
            split("", things)
            dels = 0
        }
        FNR == 1 { flush(); file = FILENAME; abstract = mutable = own = 0; unsaved = "" }
        /^[ \t]*abstract[ \t]+class[ \t]/ { abstract = 1 }
        /^[ \t]*(final[ \t]+)?class[ \t]+[A-Za-z0-9_]+[ \t]+extends[ \t]/ { mutable = !/[ \t\\](ApiControllerBase|[A-Za-z]*ServiceController(Base)?)([ \t\r{]|$)/ }
        /^[ \t]*((public|protected|private|final|static)[ \t]+)*function[ \t]/ {
            close_action()
            good = 0
            stored = answer = ""
            if ($0 ~ /function[ \t]+(set|add|del)[A-Za-z0-9_]*Action[ \t]*\(/) {
                action = $0
                sub(/^.*function[ \t]+/, "", action)
                sub(/Action[ \t]*\(.*$/, "", action)
            }
        }
        action ~ /^(set|add)/ && /["'\'']saved["'\'']|(return|=).*((set|add)Base|validateAndSave|[$]this->save)\(|return .*(parent::|[$]this->)(set|add)[A-Za-z0-9_]*Action\(/ { good = 1 }
        action ~ /^del/ && /["'\'']deleted["'\'']|(return|=).*delBase\(|return .*(parent::|[$]this->)del[A-Za-z0-9_]*Action\(/ { good = 1 }
        action != "" && /[$][a-z]+ = parent::(set|add|del)[A-Za-z0-9_]*Action\(/ { stored = $1 }
        stored != "" && index($0, stored "[") && /\[["'\'']result["'\'']\] = / { stored = "" }
        action != "" && /^[ \t]*return[ \t]/ { answer = $0 }
        END { flush() }
    ' "$@"
}

# Prints the start of a section about actions that do not fit, up to the header of its table.
misfit_header() {
    # shellcheck disable=SC2016
    printf '### %s\n\n`item` and `settings` cannot use these actions. [Usage](usage.md#use-an-api-without-a-preset) lists what an API must do. The other actions can still work. OPNsense can save a change even though the task fails. The table comes from reading the source, not from a test. %s\n\n| %s | Actions | Why |\n|---|---|---|\n' "$@"
}

yq -r '.opnsense_areas | to_entries | .[] | [.value.path, .value.plugin // "", .key] | @tsv' "$catalog" > "$tmp/catalog"

(cd "$src/core" && writes "$api"/*/Api/*Controller.php) > "$tmp/core-writes"
(cd "$src/core" && controllers "$api"/*/Api/*Controller.php) | sort -t "$(printf '\t')" -k 3,3 > "$tmp/core"
# shellcheck disable=SC2016
{
    printf 'Generated by `make api-inventory` from `opnsense/core` tag `%s`: %d API controllers.\n\n' "$ref" "$(wc -l < "$tmp/core")"
    printf '| Area | API path | Base class | Actions | Catalog |\n|---|---|---|---|---|\n'
    awk -F '\t' '
        NR == FNR { if ($2 == "") ids[$1] = ids[$1] (ids[$1] == "" ? "" : ", ") "`" $3 "`"; next }
        { print "| " $2 " | `" $3 "` | `" $4 "` | " $5 " | " ids[$3] " |" }
    ' "$tmp/catalog" "$tmp/core"
    printf '\n'
    misfit_header 'Actions that do not fit' '[`meta/uncovered.yml`](../meta/uncovered.yml) has the APIs that do not fit for another reason, such as a missing add action.' 'API path'
    awk -F '\t' '
        NR == FNR { path[$1] = $3; next }
        $2 != "" { print "| `" path[$1] "` | " $2 " | do not answer `saved` |" }
        $3 != "" { print "| `" path[$1] "` | " $3 " | do not answer `deleted` |" }
    ' "$tmp/core" "$tmp/core-writes"
} > "$tmp/core.md"

# shellcheck disable=SC2035
(cd "$src/plugins" && controllers */*/"$api"/*/Api/*Controller.php) | sort -t "$(printf '\t')" -k 3,3 > "$tmp/plugin-controllers"
(
    cd "$src/plugins"
    for makefile in */*/Makefile; do
        name=$(awk '/^PLUGIN_NAME[ \t]*[?:]?=/ { sub(/^[^=]*=[ \t]*/, ""); sub(/[ \t\r].*$/, ""); print; exit }' "$makefile")
        if [ -z "$name" ]; then
            echo "render-inventory: no PLUGIN_NAME in $makefile" >&2
            exit 1
        fi
        printf '%s\tos-%s\n' "$(dirname "$makefile")" "$name"
    done
) > "$tmp/plugins"
# shellcheck disable=SC2035
(cd "$src/plugins" && writes */*/"$api"/*/Api/*Controller.php) > "$tmp/plugin-writes"
header=$(misfit_header 'Plugins that do not fit' 'A plugin that holds no settings only shows information or runs actions.' Package)
header=$header awk -F '\t' -v ref="$ref" '
    FILENAME == ARGV[1] { ids[$2, $1] = ids[$2, $1] (ids[$2, $1] == "" ? "" : ", ") "`" $3 "`"; next }
    FILENAME == ARGV[2] {
        split($1, parts, "/")
        plugin = parts[1] "/" parts[2]
        paths[plugin] = paths[plugin] (paths[plugin] == "" ? "" : "\t") $3
        path[$1] = $3
        next
    }
    FILENAME == ARGV[3] {
        split($1, parts, "/")
        plugin = parts[1] "/" parts[2]
        if ($4) settings[plugin] = 1
        if ($2 != "") unfit[plugin] = unfit[plugin] "\t`" path[$1] "`: " $2 "\tdo not answer `saved`"
        if ($3 != "") unfit[plugin] = unfit[plugin] "\t`" path[$1] "`: " $3 "\tdo not answer `deleted`"
        next
    }
    {
        total++
        if (!($1 in paths)) { without = without "| `" $1 "` | `" $2 "` |\n"; next }
        count++
        n = split(paths[$1], list, "\t")
        cell = found = ""
        for (i = 1; i <= n; i++) {
            cell = cell (i > 1 ? ", " : "") "`" list[i] "`"
            if (($2, list[i]) in ids) found = found (found == "" ? "" : ", ") ids[$2, list[i]]
        }
        with = with "| `" $1 "` | `" $2 "` | " cell " | " found " |\n"
        if (!($1 in settings)) misfits = misfits "| `" $2 "` | all | hold no settings |\n"
        n = split(unfit[$1], list, "\t")
        for (i = 2; i < n; i += 2) misfits = misfits "| `" $2 "` | " list[i] " | " list[i + 1] " |\n"
    }
    END {
        printf "Generated by `make api-inventory` from `opnsense/plugins` tag `%s`: %d plugins, %d with an MVC API.\n\n", ref, total, count
        printf "| Plugin | Package | API paths | Catalog |\n|---|---|---|---|\n%s\n", with
        printf "%s\n", ENVIRON["header"]
        printf "%s\n", misfits
        printf "### Plugins without an MVC API\n\n| Plugin | Package |\n|---|---|\n%s", without
    }
' "$tmp/catalog" "$tmp/plugin-controllers" "$tmp/plugin-writes" "$tmp/plugins" > "$tmp/plugins.md"

mkdir -p "$out"
mv "$tmp/core.md" "$tmp/plugins.md" "$out/"
