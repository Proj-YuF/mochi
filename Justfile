# Patch-queue distribution over booruview. Upstreams are cloned
# at the pins below and composed at build time

set shell := ["bash", "-euo", "pipefail", "-c"]

booruview_url := "https://codeberg.org/jessienyan/booruview.git"
booruview_pin := "dabf6606b50488476fbedce6a86dce4c49ec6ace"
material_web_url := "https://github.com/material-components/material-web.git"
material_web_pin := "46a045119726ee955824676abef18d1d7f355c4a"

# List available recipes
default:
    @"{{just_executable()}}" --list

# Clone pinned upstreams into dest and apply the patch series
[private]
[positional-arguments]
compose dest:
    #!/usr/bin/env bash
    set -euo pipefail
    dest="$1"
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

    clone_at_pin "{{booruview_url}}" "{{booruview_pin}}" "$dest/booruview"
    clone_at_pin "{{material_web_url}}" "{{material_web_pin}}" "$dest/material-web"
    apply_patches "$dest/booruview" "{{justfile_directory()}}/patches/booruview"
    apply_patches "$dest/material-web" "{{justfile_directory()}}/patches/material-web"
    echo "compose: tree ready at $dest"

# Compose a tree, print its path, leave it for inspection
apply:
    dest="$(mktemp -d)" && "{{just_executable()}}" compose "$dest" && echo "apply: tree at $dest"

# Compose, install dependencies, build the client into ./dist/
build:
    build_id="$(git rev-parse HEAD)" \
      && dest="$(mktemp -d)" && "{{just_executable()}}" compose "$dest" \
      && cd "$dest/booruview/client" && pnpm install --frozen-lockfile \
      && VITE_MOCHI_BUILD_ID="$build_id" pnpm build \
      && rm -rf "{{justfile_directory()}}/dist" \
      && cp -r "$dest/booruview/client/dist" "{{justfile_directory()}}/dist" \
      && printf '{"version":"%s"}\n' "$build_id" > "{{justfile_directory()}}/dist/mochi-version.json" \
      && echo "build: client dist copied to {{justfile_directory()}}/dist"

# Regenerate patches/<component>/ from a tree of base plus series commits
[positional-arguments]
export-patches component tree base="":
    #!/usr/bin/env bash
    set -euo pipefail
    component="$1" tree="$2" base="${3:-}"
    case "$component" in
        booruview)    pin="{{booruview_pin}}" ;;
        material-web) pin="{{material_web_pin}}" ;;
        *) echo "export-patches: unknown component '$component'" >&2; exit 1 ;;
    esac
    pin="${base:-$pin}"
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
    patch_dir="{{justfile_directory()}}/patches/$component"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    git -C "$tree" format-patch --quiet --no-numbered \
        --output-directory "$tmp" "$pin"
    mkdir -p "$patch_dir"
    rm -f "$patch_dir"/*.patch
    mv "$tmp"/*.patch "$patch_dir"/
    echo "export-patches: wrote $count patch(es) to patches/$component/"

# Move a pin to new_sha and regenerate its series. On conflict,
# nothing changes and the tree is left for hand resolution
[positional-arguments]
rebase component new_sha:
    #!/usr/bin/env bash
    set -euo pipefail
    component="$1" new_sha="$2"
    case "$component" in
        booruview)    url="{{booruview_url}}";    old_pin="{{booruview_pin}}" ;;
        material-web) url="{{material_web_url}}"; old_pin="{{material_web_pin}}" ;;
        *) echo "rebase: unknown component '$component'" >&2; exit 1 ;;
    esac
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
    done < <(find "{{justfile_directory()}}/patches/$component" -maxdepth 1 -name '*.patch' -print0 | sort -z)
    if [ "${#patches[@]}" -eq 0 ]; then
        echo "rebase: no patches in patches/$component" >&2
        exit 1
    fi
    echo "rebase: applying ${#patches[@]} patch(es)"
    if ! git -C "$tree" am --3way --keep-non-patch "${patches[@]}"; then
        echo "rebase: the series does not apply cleanly to $new_sha" >&2
        echo "rebase: resolve the conflict in $tree, then run" >&2
        echo "rebase:   just export-patches $component $tree" >&2
        echo "rebase: and move the pin by hand. Nothing was changed." >&2
        printf '%s\n%s %s\n' "$tree" "$component" "$new_sha" > rebase-failed-tree.txt
        exit 1
    fi
    if [ "$component" = booruview ]; then
        (cd "$tree/client" && pnpm install --lockfile-only)
        git -C "$tree" add client/pnpm-lock.yaml
        git -C "$tree" diff --cached --quiet || \
            git -C "$tree" commit --amend --no-edit
    fi
    "{{just_executable()}}" export-patches "$component" "$tree" "$new_sha"
    sed -i "s/$old_pin/$new_sha/g" "{{justfile()}}"
    rm -rf "$dest"
    echo "rebase: $component pin moved $old_pin -> $new_sha"
    echo "rebase: review the changes and commit them."

# Print drift per component. Exit 0 current, 3 drift, 1 error
upstream-check:
    #!/usr/bin/env bash
    set -euo pipefail
    status=0
    check() {
        local component="$1" url="$2" pin="$3"
        local head
        head="$(git ls-remote "$url" HEAD | cut -f1)"
        if [ -z "$head" ]; then
            echo "upstream-check: no HEAD from $url" >&2
            exit 1
        fi
        if [ "$head" = "$pin" ]; then
            echo "$component $pin $head current"
        else
            echo "$component $pin $head drift"
            status=3
        fi
    }
    check booruview "{{booruview_url}}" "{{booruview_pin}}"
    check material-web "{{material_web_url}}" "{{material_web_pin}}"
    exit "$status"

# Tip gate: compose, test, build
verify:
    dest="$(mktemp -d)" && "{{just_executable()}}" compose "$dest" \
      && cd "$dest/booruview/client" && pnpm install --frozen-lockfile \
      && pnpm test && pnpm build

# Resume conflict artifact tree, regenerate lockfile, export
upstream-resume tree component="booruview" target="":
    #!/usr/bin/env bash
    set -euo pipefail
    cd "{{tree}}/client" && pnpm install --lockfile-only
    git -C "{{tree}}" add client/pnpm-lock.yaml
    git -C "{{tree}}" diff --cached --quiet || \
        git -C "{{tree}}" commit --amend --no-edit
    "{{just_executable()}}" --justfile "{{justfile()}}" export-patches "{{component}}" "{{tree}}" "{{target}}"
