#!/usr/bin/env bash
# Regenerate a component's patch series from a working tree.
#
# Usage: export-patches.sh <component> <tree> [base]
#
# <tree> is a checkout of the component whose history is the base
# commit plus the series as commits on top of it — for example the
# booruview directory of a `just apply` tree, after editing or
# reordering its commits. The commits are written back to
# patches/<component>/ with git format-patch, replacing the series
# there. Patch contents are the commits; only the file names and
# the From/Date headers are regenerated. [base] defaults to the
# component's pin in compose.sh; rebase.sh passes the new pin
# explicitly because it exports before it moves the pin.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

component="${1:?usage: export-patches.sh <component> <tree> [base]}"
tree="${2:?usage: export-patches.sh <component> <tree> [base]}"

# The pin variable for a component, as named in compose.sh.
case "$component" in
    booruview) pin_var="booruview_pin" ;;
    material-web) pin_var="material_web_pin" ;;
    *) echo "export-patches: unknown component '$component'" >&2; exit 1 ;;
esac
pin="${3:-$(sed -n "s/^${pin_var}=\"\([0-9a-f]*\)\"/\1/p" "$repo_root/scripts/compose.sh")}"
if [ -z "$pin" ]; then
    echo "export-patches: no pin for '$component' in compose.sh" >&2
    exit 1
fi

if ! git -C "$tree" rev-parse --git-dir >/dev/null 2>&1; then
    echo "export-patches: '$tree' is not a git checkout" >&2
    exit 1
fi
if ! git -C "$tree" merge-base --is-ancestor "$pin" HEAD; then
    echo "export-patches: pin $pin is not an ancestor of $tree's HEAD" >&2
    exit 1
fi
count="$(git -C "$tree" rev-list --count "$pin..HEAD")"
if [ "$count" -eq 0 ]; then
    echo "export-patches: no commits on top of the pin in '$tree'" >&2
    exit 1
fi

patch_dir="$repo_root/patches/$component"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
git -C "$tree" format-patch --quiet --no-numbered \
    --output-directory "$tmp" "$pin"
mkdir -p "$patch_dir"
rm -f "$patch_dir"/*.patch
mv "$tmp"/*.patch "$patch_dir"/
echo "export-patches: wrote $count patch(es) to patches/$component/"
