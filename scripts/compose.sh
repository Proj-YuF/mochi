#!/usr/bin/env bash
# Compose a build tree: clone the pinned upstreams into a destination
# directory and apply this repository's patch series to each of them.
#
# Usage: compose.sh <dest-dir>
#
# Layout produced:
#   <dest-dir>/booruview/    upstream checkout at BOORUVIEW_PIN, patched
#   <dest-dir>/material-web/ upstream checkout at MATERIAL_WEB_PIN, patched
#   <dest-dir>/material-web.tgz built package used by booruview/client
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

booruview_url="https://codeberg.org/jessienyan/booruview.git"
booruview_pin="dabf6606b50488476fbedce6a86dce4c49ec6ace"
material_web_url="https://github.com/material-components/material-web.git"
material_web_pin="86a9ab8b346eb38c333f1fa81d870ef52587fc12"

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
    git -C "$dir" \
        -c user.name="Mochi build" \
        -c user.email="build@mochi.invalid" \
        am --keep-non-patch --committer-date-is-author-date "${patches[@]}"
}

clone_at_pin "$booruview_url" "$booruview_pin" "$dest/booruview"
clone_at_pin "$material_web_url" "$material_web_pin" "$dest/material-web"

apply_patches "$dest/booruview" "$repo_root/patches/booruview"
apply_patches "$dest/material-web" "$repo_root/patches/material-web"

# Material Web is consumed as a package. Build it from the pinned source
# using its committed npm lockfile, then place the archive at a stable path
# relative to booruview/client. The dependency and pnpm lockfile use this
# relative path so the composed tree works from any checkout or temp directory.
(
    cd "$dest/material-web"
    npm ci
    npm run build
    rm -rf node_modules
    npm_config_loglevel=error npm pack --ignore-scripts --pack-destination "$dest" >/dev/null
)

material_web_version="$(cd "$dest/material-web" && node -p 'require("./package.json").version')"
material_web_archive="$dest/material-web-${material_web_version}.tgz"
if [ ! -s "$material_web_archive" ]; then
    echo "compose: expected Material Web package at $material_web_archive" >&2
    exit 1
fi
mv "$material_web_archive" "$dest/material-web.tgz"

echo "compose: tree ready at $dest"
