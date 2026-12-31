# shellcheck shell=bash
# Checks that tools/check-doc-examples.sh accepts the usage page and reports each deliberate mistake in a copy of it.
# Usage: bash tools/tests/doc-examples/test.sh <catalog>; run from the repository root (make docs-examples).
set -euo pipefail

catalog=$1
tmp=$(mktemp -d)
trap 'rm -r "$tmp"' EXIT
failed=0

# mistake <perl substitution on the usage page> <expected message>
mistake() {
    perl -0pe "$1" docs/usage.md > "$tmp/page.md"
    if cmp -s "$tmp/page.md" docs/usage.md; then
        echo "doc-examples test: '$1' changes nothing" >&2
        failed=1
    elif bash tools/check-doc-examples.sh "$catalog" meta/fields "$tmp/page.md" > "$tmp/log" 2>&1; then
        echo "doc-examples test: '$1' was accepted" >&2
        failed=1
    elif ! grep -qF "$2" "$tmp/log"; then
        echo "doc-examples test: '$1' was not reported as: $2" >&2
        failed=1
    fi
}

mistake 's/          rr: A\n//' "field 'rr' is missing"
mistake 's/preset: auth_user/preset: auth_usr/' "unknown preset 'auth_usr'"
mistake 's/preset: unbound_general/preset: cron_job/' "preset 'cron_job' belongs to routerops.opnsense.item"
mistake 's/txtsupport/txtsuport/' "field 'txtsuport' is not in the model"
mistake 's/          password:/          pasword:/' "field 'pasword' is not in the model"
mistake 's/preset: /presett: /g' "no example with a preset found"
exit "$failed"
