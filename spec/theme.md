# Theme

## Purpose

Seventeen preset colour schemes plus a freeform hue picker,
generated with material-color-utilities, applied through
design tokens. Default: Paper, Soft style, System mode.

## Anatomy

- Preset table, required, below.
- Scheme generator, build time for presets, lazy in browser
  for custom hues.
- Attribute contract on the root element.
- Theme settings UI at the top of Settings.
- Shared styles and tokens, ripple.

## Presets

| Preset | Seed | Styles |
| --- | --- | --- |
| Monochromatic | #666666 | Monochromatic only |
| Red | #FFB2B5 | Neutral / Soft / Bright / Bold |
| Orange | #FFB868 | Neutral / Soft / Bright / Bold |
| Sun | #A66800 | Neutral / Soft / Bright / Bold |
| Yellow | #E9C44A | Neutral / Soft / Bright / Bold |
| Green | #BAF293 | Neutral / Soft / Bright / Bold |
| Carbon | #0A8758 | Neutral / Soft / Bright / Bold |
| Blue | #96CBFF | Neutral / Soft / Bright / Bold |
| Classic | #FFFFFF | Neutral / Soft / Bright / Bold |
| Indigo | #CBBFFF | Neutral / Soft / Bright / Bold |
| Paper | #746BC1 | Neutral / Soft / Bright / Bold |
| Violet | #F5ACFB | Neutral / Soft / Bright / Bold |
| Yellow and red two-color palette | #FFEEB2 | Fruit Salad only |
| Green and orange two-color palette | #CCEE99 | Fruit Salad only |
| Blue and green two-color palette | #B1EBFF | Fruit Salad only |
| Light purple and blue two-color palette | #EBDCFF | Fruit Salad only |
| Pink and indigo two-color palette | #FFD8EB | Fruit Salad only |

Style mapping to material-color-utilities variants: Neutral
is SPRITZ, Soft is TONAL_SPOT, Bright is VIBRANT, Bold is
EXPRESSIVE. Two-color presets take a single seed; the
FRUIT_SALAD variant produces the two-tone scheme. No second
seed.

## MUSTs

- All preset scheme variants are pre-generated at build time.
  material-color-utilities is lazy-loaded in the browser only
  for custom hues and previews.
- The generator MUST pass spec version "2025" explicitly.
- Attribute contract on the root element: `data-md-seed`,
  `data-md-style` (neutral/soft/bright/bold, absent entirely
  for single-style seeds), `data-theme` (system/dark/light).
- Explicit Light or Dark mode MUST beat the operating system
  setting. System mode follows `prefers-color-scheme`.
  `color-scheme` is set on the root.
- The selected theme MUST be restored before first paint; no
  flash of default theme. Pre-paint script is CSP-hashed
  inline; CSP is delivered via a meta tag, not host headers.
- Persistence is device-local storage. Custom-hue generated
  variables are cached so pre-paint does not load the colour
  library.
- Switching from a custom hue to a preset MUST wipe the
  custom inline variables. The theme store owns this, with a
  round-trip test.
- Custom variables MUST recompute when mode or style changes
  while a custom hue is active. Preset selections are
  untouched by recompute.
- Theme controls sit at the top of Settings. No floating
  cards.
- Mode is a System/Light/Dark segmented control. Sentence
  case for copy authored by the patchset; upstream strings
  untouched.
- First tap on a preset circle sets the seed. Second tap on
  the selected preset opens the style picker
  (Neutral/Soft/Bright/Bold).
- Pickers are dialogs, not popovers or sheets.
- The freeform hue picker is labelled exactly "Freeform
  colour picker". It is hue-only: chroma and tone are fixed
  constants, the spectrum track is copied from the AOSP
  ThemePicker, and the whole UI re-themes live while
  dragging. No preview swatch.
- Preset previews are solid primary-palette tones, except
  two-color presets alternate tertiary/primary and
  Monochromatic is split. Style-picker preview gradients
  MUST NOT be hand-edited.
- Style picker preview gradients (Neutral/Soft/Bright/Bold)
  MUST recompute when the base seed colour changes. Shipped
  behaviour recomputes only after a style is selected; that
  is a phase 2 bug fix.
- On fine pointers, preset palettes form a wrapping grid. On
  coarse pointers, a horizontal scrolling row with
  scrollability fade.
- Design token variables are a MUST. Shape, space,
  typescale, motion, elevation, and geometry values are
  `var(--md-sys-…)` or component token properties, never
  literals copied from token files.
- Zero colour fallbacks: every `var(--md-sys-…)` is written
  bare. No hex or Sass fallback, no existence guards. The
  generator always emits all scheme variables.
- All styling derives from pinned labs/gb code and tokens.
  Explicit maintainer per-case instructions override where
  they speak. Where labs/gb tokens and the published
  Material 3 spec disagree, the spec page is read and the
  decision recorded.
- Hover and pressed colours are not generated tokens. Where
  the patchset derives states itself, it uses `color-mix()`
  in oklab, never `in oklch` when mixing with neutrals.
- Comments are brief and sparse: one-line provenance notes.
- Type stack is Roboto Flex, self-hosted via Fontsource. No
  external font requests.
- Semantic tag colours MUST stay (see chips.md).
- Ripple: one global delegated pointer handler mirrors the
  Lit ripple directive 1:1, tracking pointer location the
  same way. Scope includes everything interactive, tabs
  included.
- No nested ripples. Disabled targets get no ripple. Label
  presses redirect to the labelled control. Chip ripple
  paints on the chip itself, clipped to the chip.
- Reduced motion: ripple follows upstream Material Web,
  which has no reduced-motion handling, so ripple is
  unchanged. Chip FLIP and skeleton shimmer MUST be off
  under reduced motion (see chips.md and shell.md).

## Best practices

- Do derive state colours with `color-mix()` in oklab.
- Do keep new UI on real Material Web components (build.md).
- Do not hardcode spec values or add colour fallbacks.
- Do not animate theme changes; they are instant.

## Acceptance

- Explicit Light/Dark beat the OS setting in both
  directions; System follows the OS.
- No flash of default theme on load.
- Custom-to-preset switch leaves no stale variables, covered
  by a round-trip test.
- Changing the seed recomputes style preview gradients
  immediately, before any style is selected.
- Every preset and style renders in light and dark.
