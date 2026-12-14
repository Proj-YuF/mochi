#!/usr/bin/env bash
# Compose a build tree: clone the pinned upstreams into a destination
# directory and apply this repository's patch series to each of them.
#
# Usage: compose.sh <dest-dir>
#
# Layout produced:
#   <dest-dir>/booruview/    upstream checkout at BOORUVIEW_PIN, patched
#   <dest-dir>/material-web/ upstream checkout at MATERIAL_WEB_PIN, patched
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

booruview_url="https://codeberg.org/jessienyan/booruview.git"
booruview_pin="a7c0163c2a3d736d854ba23dab41ec402544fc48"
material_web_url="https://github.com/material-components/material-web.git"
material_web_pin="46a045119726ee955824676abef18d1d7f355c4a"

dest="${1:?usage: compose.sh <dest-dir>}"
mkdir -p "$dest"

clone_at_pin() {
    local url="$1" pin="$2" dir="$3"
    git clone --quiet "$url" "$dir"
    git -C "$dir" checkout --quiet "$pin"
    local actual
    actual="$(git -C "$dir" rev-parse HEAD)"
    if [ "$actual" != "$pin" ]; then
        echo "compose: $dir is at $actual, expected pin $pin" >&2
        exit 1
    fi
}

apply_patches() {
    local dir="$1" patch_dir="$2"
    local patches=()
    while IFS= read -r -d '' f; do
        patches+=("$f")
    done < <(find "$patch_dir" -maxdepth 1 -name '*.patch' -print0 | sort -z)
    if [ "${#patches[@]}" -eq 0 ]; then
        echo "compose: no patches in $patch_dir"
        return
    fi
    echo "compose: applying ${#patches[@]} patch(es) to $dir"
    git -C "$dir" am --keep-non-patch "${patches[@]}"
}

clone_at_pin "$booruview_url" "$booruview_pin" "$dest/booruview"
clone_at_pin "$material_web_url" "$material_web_pin" "$dest/material-web"

apply_patches "$dest/booruview" "$repo_root/patches/booruview"
apply_patches "$dest/material-web" "$repo_root/patches/material-web"

echo "compose: tree ready at $dest"
