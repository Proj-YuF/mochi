#!/usr/bin/env bash
# Move a component's pin to a new upstream revision and regenerate
# its patch series against the new base.
#
# Usage: rebase.sh <component> <new-sha>
#
# Clones the component's upstream at <new-sha> into a temp tree and
# applies the current series with git am. On a clean apply the
# series is re-exported from that tree (so the patches are relative
# to the new base) and the pin is updated in scripts/compose.sh and
# the Justfile. On a conflict nothing in this repository changes:
# the tree is left in place and the failing patch is named, so the
# conflict can be resolved there by hand; re-run export-patches
# against the resolved tree afterwards.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

component="${1:?usage: rebase.sh <component> <new-sha>}"
new_sha="${2:?usage: rebase.sh <component> <new-sha>}"

case "$component" in
    booruview)
        url_var="booruview_url"; pin_var="booruview_pin" ;;
    material-web)
        url_var="material_web_url"; pin_var="material_web_pin" ;;
    *) echo "rebase: unknown component '$component'" >&2; exit 1 ;;
esac
url="$(sed -n "s/^${url_var}=\"\(.*\)\"/\1/p" "$repo_root/scripts/compose.sh")"
old_pin="$(sed -n "s/^${pin_var}=\"\([0-9a-f]*\)\"/\1/p" "$repo_root/scripts/compose.sh")"
if [ -z "$url" ] || [ -z "$old_pin" ]; then
    echo "rebase: no URL or pin for '$component' in compose.sh" >&2
    exit 1
fi

dest="$(mktemp -d)"
tree="$dest/$component"
echo "rebase: cloning $component at $new_sha"
git clone --quiet "$url" "$tree"
if ! git -C "$tree" checkout --quiet "$new_sha" 2>/dev/null; then
    echo "rebase: $new_sha is not reachable in $url" >&2
    echo "rebase: tree left at $dest" >&2
    exit 1
fi

patches=()
while IFS= read -r -d '' f; do
    patches+=("$f")
done < <(find "$repo_root/patches/$component" -maxdepth 1 -name '*.patch' -print0 | sort -z)
if [ "${#patches[@]}" -eq 0 ]; then
    echo "rebase: no patches in patches/$component" >&2
    exit 1
fi
echo "rebase: applying ${#patches[@]} patch(es)"
if ! git -C "$tree" am --keep-non-patch "${patches[@]}"; then
    echo "rebase: the series does not apply cleanly to $new_sha" >&2
    echo "rebase: resolve the conflict in $tree, then run" >&2
    echo "rebase:   just export-patches $component $tree" >&2
    echo "rebase: and move the pin by hand. Nothing was changed." >&2
    exit 1
fi

"$repo_root/scripts/export-patches.sh" "$component" "$tree" "$new_sha"
sed -i "s/$old_pin/$new_sha/g" "$repo_root/scripts/compose.sh" "$repo_root/Justfile"
rm -rf "$dest"
echo "rebase: $component pin moved $old_pin -> $new_sha"
echo "rebase: review the changes and commit them."
