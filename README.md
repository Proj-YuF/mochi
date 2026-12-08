# Mochi

Mochi is a patchset that applies a Material 3 Expressive theme to the
[booruview](https://codeberg.org/jessienyan/booruview) web client. The
repository contains no upstream source: each upstream is pinned to a
full commit SHA, cloned at build time into an ephemeral tree, and the
theme is carried entirely as an ordered series of patches under
`patches/`, grouped by the upstream they apply to.

## Build

Requires `git`, `just`, and `pnpm`.

```sh
just build
```

This composes a tree from the pinned upstreams, applies the patches,
installs the client's dependencies, builds the client, and copies the
result to `dist/`.

Other recipes:

- `just apply` — compose the patched tree only, and print its path.
- `just export-patches <component>` — not implemented yet.
- `just rebase <component> <new-sha>` — not implemented yet.

## License

GPL-3.0. See `LICENSE`.
