# shellcheck shell=bash
# Checks tools/render-draft.sh and tools/draft-test.sh against expected drafts, tools/draft-entry.sh with offline stand-ins, and the TODO check of tools/merge-catalog.sh.
# Usage: bash tools/tests/drafts/test.sh <ansible-playbook>, from the repository root (make drafts-check).
set -euo pipefail

fixtures=tools/tests/drafts
playbook=$1
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
fail() {
    echo "drafts-check: $1" >&2
    exit 1
}

draft() {
    local expected=$1
    shift
    bash tools/render-draft.sh "$fixtures/src" "$fixtures/catalog.yml" "$@" > "$tmp/$expected" || fail "no draft for $*"
    yq '.opnsense_areas | keys' "$tmp/$expected" > /dev/null || fail "the draft for $* is not valid YAML"
    diff -u "$fixtures/expected/$expected" "$tmp/$expected" || fail "wrong draft for $*"
}

# refuse <message> <argument>...
refuse() {
    local message=$1
    shift
    if bash tools/render-draft.sh "$fixtures/src" "$fixtures/catalog.yml" "$@" > "$tmp/out" 2> "$tmp/log"; then fail "$* was accepted"; fi
    grep -qF "$message" "$tmp/log" || { cat "$tmp/log" >&2; fail "$*: expected '$message'"; }
}

draft plain.yml plain/thing_settings
draft many.yml many/settings
draft odd-accounts.yml odd/accounts net/odd
draft odd-general.yml odd/general net/odd
draft odd-sso.yml oddsso/settings net/odd
refuse 'PLUGIN_DIR' odd/accounts
refuse 'sets no internalModelClass' many/service
refuse 'usage' plain

# Serves the fixture tree instead of GitHub.
gh() {
    local repo=${2#repos/opnsense/}
    (cd "tools/tests/drafts/src/${repo%%/*}" && find . -type f | sed 's|^\./||') | jq -R '{path: ., type: "blob"}' | jq -s '{truncated: false, tree: .}'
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
    cp "tools/tests/drafts/src/${path%%/*}/${path#*/*/}" "$out"
}
export -f gh curl
bash tools/draft-entry.sh 26.7.11 "$fixtures/catalog.yml" "$tmp/drafts" odd/accounts net/odd > "$tmp/log" 2>&1 || { cat "$tmp/log" >&2; fail "draft-entry failed"; }
diff -u "$fixtures/expected/odd-accounts.yml" "$tmp/drafts/odd-accounts.yml" || fail "draft-entry wrote a different draft"
if bash tools/draft-entry.sh 26.7.11 "$fixtures/catalog.yml" "$tmp/drafts" odd/accounts net/odd > "$tmp/log" 2>&1; then fail "an existing draft was overwritten"; fi
grep -qF 'exists' "$tmp/log" || fail "the message about an existing draft is missing"

# The drafted tests. Left unfilled, they fail with the hint of the first missing value.
integration=$tmp/tests/integration
for id in plain_thing many_general; do
    bash tools/draft-test.sh "$fixtures/catalog.yml" "$fixtures/fields" "$integration" "$id" > /dev/null || fail "no test for $id"
done
diff -u "$fixtures/expected/test-item.txt" "$integration/test-plain-thing-item.yml" || fail "wrong item test"
diff -u "$fixtures/expected/test-settings.txt" "$integration/test-many-general-settings.yml" || fail "wrong settings test"
if bash tools/draft-test.sh "$fixtures/catalog.yml" "$fixtures/fields" "$integration" plain_thing > "$tmp/log" 2>&1; then fail "an existing test was overwritten"; fi
grep -qF 'exists' "$tmp/log" || fail "the message about an existing test is missing"
if bash tools/draft-test.sh "$fixtures/catalog.yml" "$fixtures/fields" "$integration" no_entry > "$tmp/log" 2>&1; then fail "an unknown entry was accepted"; fi
grep -qF "no catalog entry 'no_entry'" "$tmp/log" || fail "the message about an unknown entry is missing"
cp -R tests/integration/tasks "$integration/"
mkdir "$tmp/build"
cp "$fixtures/catalog.yml" "$tmp/build/areas.yml"
for unfilled in 'plain-thing-item:the fields of the first item' 'many-general-settings:the fields to read and restore'; do
    if OPNSENSE_URL=https://127.0.0.1:1 OPNSENSE_API_KEY=x OPNSENSE_API_SECRET=x ANSIBLE_COLLECTIONS_PATH=$PWD/build \
        "$playbook" "$integration/test-${unfilled%%:*}.yml" > "$tmp/log" 2>&1; then fail "an unfilled test passed"; fi
    grep -qF "${unfilled#*:}" "$tmp/log" || { cat "$tmp/log" >&2; fail "the unfilled test failed without its hint"; }
done

# A leftover TODO in a catalog file stops the merge, both in a value and in a comment.
mkdir -p "$tmp/meta/areas"
cp meta/release.yml "$tmp/meta/"
cp meta/areas/routes.yml "$tmp/meta/areas/"
bash tools/merge-catalog.sh "$tmp/meta" "$tmp/catalog.yml" || fail "a finished catalog file was refused"
for todo in 's/    title:.*/    title: "TODO a short name"/' 's/    apply:.*/& # TODO confirm/'; do
    sed "$todo" meta/areas/routes.yml > "$tmp/meta/areas/routes.yml"
    if bash tools/merge-catalog.sh "$tmp/meta" "$tmp/catalog.yml" 2> "$tmp/log"; then fail "a catalog file with a TODO was merged"; fi
    grep -qF 'still has a TODO' "$tmp/log" || fail "the merge failed for another reason"
done
