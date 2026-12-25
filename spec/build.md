# Build

## Purpose

The client builds independently of the Material layer, on
the upstream toolchain, with Material Web vendored from a
pinned revision.

## Anatomy

- Pinned upstream revision plus numbered patches, composed
  at build time.
- Vendored Material Web import closure.
- Upstream toolchain: Node, pnpm, Vite, Vitest.

## MUSTs

- The client builds and runs independently of the Material
  layer; removing the Material patches MUST NOT break the
  build.
- Toolchain follows upstream: adopt the upstream toolchain
  at the rebase target, current Node, pnpm, Vite, and
  Vitest majors as adopted upstream.
- Material Web components are vendored from the pinned
  revision. The vendored import closure preserves
  repository-relative paths.
- New UI added by the patchset MUST use real Material Web
  components, customised via attributes and CSS variables
  only. Implementers MUST NOT pry into component internals
  or add ripple to stock components.
- Existing upstream UI is restyled by copying labs/gb styles
  onto existing classes with the most sensible component
  mapping. Near-perfect matches MAY swap markup to the real
  component element.
- A built-package route for Material Web is only a
  checkpointed experiment after the mechanical rebase,
  judged on build, screenshots, and patch size. Fail any
  criterion and the vendored route stays.

## Best practices

- Do customise stock components via attributes and CSS
  variables only.
- Do not edit vendored component internals.
- Do not use the published `@material/web` npm package.

## Acceptance

- Build, test, and type-check pass with the Material
  patches applied and with them removed.
- Toolchain versions match the upstream rebase target.
- The package experiment, if run, is judged on build,
  screenshots, and patch size before any adoption.
