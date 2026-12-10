# Mochi

Mochi is a patchset that applies a Material 3 Expressive theme to the
[booruview](https://codeberg.org/jessienyan/booruview) web client. The
repository contains no upstream source: each upstream is pinned to a
full commit SHA, cloned at build time into an ephemeral tree, and the
theme is carried entirely as an ordered series of patches under
`patches/`, grouped by the upstream they apply to.

Patch subjects use one of three prefixes.

- `[Upstream]` — Fixes and accessibility improvements that apply directly to Booruview.
- `[Mochi]` — Mochi-specific changes that work independently of Material 3.
- `[M3]` — Material 3 foundations, styling, and features that rely on them.

Fold a follow-up correction into the patch that introduced the change. Keep each patch focused on a change that can be reviewed and built on its own place in the queue.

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

## Writing style


Use short sentences, active voice, sentence-style headings, direct instructions, and clear steps. Documentation is evergreen; it should not constantly reflect the state of the technical code, only the end user facing needs. See [Google Markdown Style Guide](https://google.github.io/styleguide/docguide/style.html).

Commit messages follow the [Gerrit guide to crafting changes](https://gerrit-review.googlesource.com/Documentation/dev-crafting-changes.html). Keep subjects short and imperative. Keep bodies succinct, and explain why the change is needed.

AI-assisted or generated changes **must** use the Assisted-By git trailer. For example, `Assisted-By: Meta`, `Assisted-By: OpenAI`, or `Assisted-By: Google` for transparency.
