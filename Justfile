# Patch-queue distribution for a Material 3 Expressive theme over the
# booruview web client. Upstream sources are never committed here; they
# are cloned at pinned revisions and composed at build time.
#
# Pins (full commit SHAs):
#   booruview    dabf6606b50488476fbedce6a86dce4c49ec6ace
#   material-web 86a9ab8b346eb38c333f1fa81d870ef52587fc12
# The pins also live in scripts/compose.sh, which is the single place
# that performs the cloning; keep the two in sync when a pin moves.

set shell := ["bash", "-euo", "pipefail", "-c"]

# List available recipes.
default:
    @just --list

# Clone the pinned upstreams into an ephemeral tree and apply the
# patch series. Prints the tree path; the tree is left in place for
# inspection and is the caller's responsibility to delete.
apply:
    dest="$(mktemp -d)" && scripts/compose.sh "$dest" && echo "apply: tree at $dest"

# Compose a tree, install the client's dependencies, and build it.
# The built client is copied to ./dist/ in this repository.
build:
    build_id="$(git rev-parse HEAD)" \
      && dest="$(mktemp -d)" && scripts/compose.sh "$dest" \
      && cd "$dest/booruview/client" && pnpm install --frozen-lockfile \
      && VITE_MOCHI_BUILD_ID="$build_id" pnpm build \
      && rm -rf "{{justfile_directory()}}/dist" \
      && cp -r "$dest/booruview/client/dist" "{{justfile_directory()}}/dist" \
      && printf '{"version":"%s"}\n' "$build_id" > "{{justfile_directory()}}/dist/mochi-version.json" \
      && grep -Fxq "{\"version\":\"$build_id\"}" "{{justfile_directory()}}/dist/mochi-version.json" \
      && grep -R --include='*.js' -F -q -- "$build_id" "{{justfile_directory()}}/dist/assets" \
      && echo "build: client dist copied to {{justfile_directory()}}/dist"

# Regenerate a component's patch series from a working tree: a
# checkout of the component whose history is the pin plus the series
# as commits (for example the booruview directory of a `just apply`
# tree, after editing its commits). The commits are written back to
# patches/<component>/ with git format-patch.
export-patches component tree:
    scripts/export-patches.sh {{component}} {{tree}}

# Move a component's pin to a new upstream revision: clone upstream
# at the new revision, apply the current series, re-export the
# patches against the new base, and update the pin here and in
# scripts/compose.sh. On a conflict nothing changes; the tree is
# left in place and the failing patch is named.
rebase component new_sha:
    scripts/rebase.sh {{component}} {{new_sha}}
