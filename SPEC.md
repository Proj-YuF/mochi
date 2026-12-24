# Behaviour specification (draft)

Status: first-pass draft for maintainer review. Not yet authoritative.

This document specifies the behaviour of a Material 3 Expressive patchset
applied on top of a pinned upstream booru viewer. It is written so that a
fork can reproduce the behaviour without access to any private context.
Where this document and the shipped code disagree, the disagreement is a
bug in one of them and MUST be resolved explicitly, never by silently
editing this document to match code already written.

## 1. Purpose and scope

- The patchset restyles the upstream client to Material 3 Expressive,
  using exact specs and variables from the pinned Material Web labs/gb
  sources.
- The patchset is a pinned upstream revision plus numbered patches,
  composed at build time. Upstream source MUST NOT be committed to the
  patchset repository.
- Patches are mostly SCSS. Non-SCSS changes MUST be minimal, isolated,
  and justified in the commit message.
- One patch per component or domain. Layering prefixes: `[Upstream]`
  for changes suitable for upstream, `[Mochi]` for functional changes,
  `[M3]` for Material restyling.
- Fixes MUST be folded into the patch that introduced the bug, never
  layered as a patchset on the patchset.
- No patch may edit the upstream changelog file.
- Commit messages follow Gerrit crafting-changes: lines at most 72
  characters, short summary, blank line, present-tense body, Change-Id
  footer, one logical thing per change.

## 2. Non-goals

- No progressive or layered AVIF sample pipeline. Parked; MUST NOT be
  revived without an explicit maintainer decision recorded here.
- No theme-change animation. Theme changes are instant.
- No published `@material/web` npm package. Material Web is pinned by
  repository revision and vendored (see section 4).
- No new UI where upstream already has a page or popup; restyle the
  upstream surface instead.
- No hardcoded spec values in authored styles (see section 6).
- No account or hosting specifics in this document. Deployment details
  are out of scope for the behaviour spec.

## 3. Rebase protocol

- The mechanical rebase to the target upstream revision lands first,
  behaviour identical to the shipped series. Feature and fix deltas
  land afterwards as their own commits on top. No big-bang change that
  mixes rebasing with new behaviour.
- Adaptation required merely to build against the new upstream is
  mechanical. Any behaviour change is a phase 2 delta. Anything that
  cannot be classified stops for a maintainer decision.
- Per-patch gate: build, test, type-check, compose tree-diff check,
  then a staging preview deployment with human test instructions.
  Human testing on real devices is the gate; screenshots are
  supporting evidence.
- Checkpoints are batched by risk, not per patch. The batch map is
  approved by the maintainer before work starts.
- Splitting a shipped patch during the rebase is itself a checkpoint
  decision, not an implementer decision.
- Landing: direct to main after maintainer review of the verified
  series. No pull request.

## 4. Material Web dependency

- Material Web components are vendored from the pinned revision
  (patch 0004). The vendored import closure preserves repository-
  relative paths.
- New UI added by the patchset MUST use real Material Web components,
  customised via attributes and CSS variables only. Implementers MUST
  NOT pry into component internals or add ripple to stock components.
- Existing upstream UI is restyled by copying labs/gb styles onto
  existing classes with the most sensible component mapping. Near-
  perfect matches MAY swap markup to the real component element.
- A built-package route for Material Web is only a checkpointed
  experiment after the mechanical rebase, judged on build, visuals,
  and patch size. [NEEDS CLARIFICATION: criteria and timing for that
  experiment.]

## 5. Theme system (patches 0005, 0010)

### 5.1 Presets

Seventeen presets. Default: Paper, Soft style, System mode.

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

Style mapping to material-color-utilities variants: Neutral is SPRITZ,
Soft is TONAL_SPOT, Bright is VIBRANT, Bold is EXPRESSIVE. Two-color
presets take a single seed; the FRUIT_SALAD variant produces the
two-tone scheme. No second seed.

### 5.2 Generation and application

- All preset scheme variants are pre-generated at build time.
  material-color-utilities is lazy-loaded in the browser only for
  custom hues and previews.
- The generator MUST pass spec version "2025" explicitly.
- Attribute contract on the root element: `data-md-seed`,
  `data-md-style` (neutral/soft/bright/bold, absent entirely for
  single-style seeds), `data-theme` (system/dark/light).
- Explicit Light or Dark mode MUST beat the operating system setting.
  System mode follows `prefers-color-scheme`. `color-scheme` is set on
  the root.
- The selected theme MUST be restored before first paint; no flash of
  default theme. Pre-paint script is CSP-hashed inline; CSP is
  delivered via a meta tag, not host headers.
- Persistence is device-local storage. Custom-hue generated variables
  are cached so pre-paint does not load the colour library.
- Switching from a custom hue to a preset MUST wipe the custom inline
  variables. The theme store owns this, with a round-trip test.
- Custom variables MUST recompute when mode or style changes while a
  custom hue is active. Preset selections are untouched by recompute.

### 5.3 Theme settings UI (patch 0010)

- Theme controls sit at the top of Settings. No floating cards.
- Mode is a System/Light/Dark segmented control. Sentence case for
  copy authored by the patchset; upstream strings untouched.
- First tap on a preset circle sets the seed. Second tap on the
  selected preset opens the style picker (Neutral/Soft/Bright/Bold).
- Pickers are dialogs, not popovers or sheets.
- The freeform hue picker is labelled exactly "Freeform colour
  picker". It is hue-only: chroma and tone are fixed constants, the
  spectrum track is copied from the AOSP ThemePicker, and the whole
  UI re-themes live while dragging. No preview swatch.
- Preset previews are solid primary-palette tones, except two-color
  presets alternate tertiary/primary and Monochromatic is split.
  Style-picker preview gradients MUST NOT be hand-edited.
- On fine pointers, preset palettes form a wrapping grid. On coarse
  pointers, a horizontal scrolling row with scrollability fade.

## 6. Styling discipline (patches 0006, 0017)

- Design token variables are a MUST. Shape, space, typescale, motion,
  elevation, and geometry values are `var(--md-sys-…)` or component
  token properties, never literals copied from token files.
- Zero colour fallbacks: every `var(--md-sys-…)` is written bare. No
  hex or Sass fallback, no existence guards. The generator always
  emits all scheme variables.
- All styling derives from pinned labs/gb code and tokens. Explicit
  maintainer per-case instructions override where they speak. Where
  labs/gb tokens and the published Material 3 spec disagree, the spec
  page is read and the decision recorded.
- Hover and pressed colours are not generated tokens. Where the
  patchset derives states itself, it uses `color-mix()` in oklab,
  never `in oklch` when mixing with neutrals.
- Comments are brief and sparse: one-line provenance notes.
- Type stack is Roboto Flex, self-hosted via Fontsource. No external
  font requests.
- Semantic tag colours MUST stay (see section 8).

## 7. Ripple (patch 0007)

- One global delegated pointer handler mirrors the Lit ripple
  directive 1:1, tracking pointer location the same way.
- Scope includes everything interactive, tabs included.
- No nested ripples. Disabled targets get no ripple. Label presses
  redirect to the labelled control. Chip ripple paints on the chip
  itself, clipped to the chip.
- Reduced-motion preferences MUST be honoured.
  [NEEDS CLARIFICATION: exact reduced-motion treatment per surface.]

## 8. Tag chips and menus (patch 0008)

- Semantic tag colours MUST stay. Types artist, copyright, character,
  metadata, unknown, and deprecated are semantic; only general tags
  are plain. Semantic colours are harmonized per scheme from the
  upstream hues and emitted as scheme variables in every scheme rule;
  runtime custom hues compute the same.
- Unselected semantic chip: transparent background, semantic-coloured
  label and icon, outline blended 80 percent outline-variant and 20
  percent semantic colour. Selected: container colour pair, no
  border. Excluded: line-through plus reduced brightness.
- Chip geometry follows the Material 3 spec: corner-small (8px) in
  every state, 16dp side padding, 8dp around a leading icon, 16dp
  end padding. Selected chips are rounded rectangles, not pills.
- The check indicator shows when the tag is included in the current
  query. [NEEDS CLARIFICATION: which tag lists compute inclusion;
  shipped behaviour computes it in some lists and not others.]
- Tag menus are distinct gap-separated group containers. No dividers.
  Outer padding matches labs/gb menu tokens. 20px leading icons.
- Phase 2 delta, menu vocabulary and order: group one is Remove, then
  Include or Exclude; group two is Open in new tab, Favorite, Hide
  tag. The word "blacklist" MUST NOT appear. Hide tag uses the
  `visibility_off` icon and normal text colour.
- Phase 2 delta, chip animation: FLIP every chip, neighbours and wrap
  reflow included, using the Material standard spatial default spring,
  damping ratio 0.9, stiffness 700. The shipped check-toggle
  animation is broken and MUST be fixed with a regression gate,
  verified on staging. Neighbours MUST NOT snap.

## 9. Content preferences (patches 0003, 0009)

- A required first-visit dialog replaces the upstream first-start
  flow. It shows once, including to existing users. Choices are
  device-local, with account sync per section 15.
- Saved choices are kept as initial values. Defaults: General rating
  cap with controversial exclusions on.
- `real_life` belongs to the optional controversial preset, not
  hardcoded. No General-only auto-exclusions. No legacy rating
  migration.
- Enforcement covers search, cache, favorites, direct post access,
  thumbnails, viewer, and autocomplete. Changing preferences re-runs
  the last submitted search. Excluded autocomplete suggestions are
  suppressed; typed text is preserved.
- Dialog layout: General and Sensitive visible, the rest under
  "Additional options". A Settings-opened dialog discards its draft
  on close, Escape, or backdrop. Disabling controversial exclusions
  requires confirmation.
- [NEEDS CLARIFICATION: malformed exclusion-list recovery.]
- [NEEDS CLARIFICATION: invalid stored preference values.]
- [NEEDS CLARIFICATION: whether the viewer closes when the current
  post becomes excluded.]

## 10. Viewer (patch 0011)

- The viewer restyle preserves upstream interactions: native toolbar
  controls, keyboard navigation, media gestures, favorites, opening
  transitions.
- Interaction model follows the Astryx Lightbox: buttons and swipe,
  no tap-left/right navigation, zoomed edge drag hands off to the
  gallery, shared-element transition hides the source thumbnail,
  dismissal returns to the currently displayed post's thumbnail if
  onscreen, otherwise to void.
- Toolbar blur MUST NOT be disabled while movement is happening.
- Video swipe and swipe-down are allowed. Video autoplay and mute
  follow user preferences; looping and the high-quality setting are
  kept.
- [NEEDS CLARIFICATION: video behaviour detail against the reference
  implementation.]
- [NEEDS CLARIFICATION: touch momentum, edge resistance, and edge
  return constants. No iOS parity claim without real-device
  comparison.]

## 11. Sidebar, navigation, shell (patches 0012, 0017, 0018)

- Shipped mobile layout is preserved. Large screens get a fixed
  resizable sidebar; below a threshold it becomes the existing rail.
  [NEEDS CLARIFICATION: rail threshold value.]
- Mobile sidebar is full width minus a 16px right gap, no shadow,
  backdrop tap closes, scroll position preserved.
- Desktop width and rail state persist on device. No saved width
  means expanded. In rail mode the only panel is the Search/Favorites
  picker; no new rail panels may be invented.
- Sidebar transitions are kept. Shell styling is separate from panel
  styling; panels split per domain.
- App bar uses the tab bar background colour. App bar buttons use
  labs/gb icon-button Medium styles.
- Loading: no full-viewport spinner overlay; the shell renders
  immediately. Phase 2 delta: skeleton tiles matching grid columns
  and tile sizes with a 45 degree diagonal shimmer toward the bottom
  right, same for Favorites, static tile under reduced motion.
  [NEEDS CLARIFICATION: shimmer timing and contrast, to be grilled
  in phase 2.]
- [NEEDS CLARIFICATION: safe-area and dynamic viewport height
  handling for the blank-band issue on recent Android Chrome.]

## 12. Search (patches 0001, 0013)

- Search control accessibility improvements are upstream-suitable and
  retained without per-patch approval.
- Search bar is contained, surface coloured, no border, left radius
  half its height, right radius 4px, tags button overlaid trailing.
- Autocomplete is styled 1:1 with the labs/gb menu: count trailing,
  semantic colours, rows at least 44px.
- Mobile full-screen search is opt-in via a Settings toggle that
  syncs. It closes after every suggestion and returns without
  submitting.
- Recent and Saved searches are filled cards. Pagination uses
  Material arrow icons. Banners and tips use Material colours.
- Focus restoration after native search actions MUST be retained.

## 13. Panels, favorites, disclosures, feedback (0014, 0015, 0016)

- Account, help, news, and about panels use Material styling and
  symbols. Favorites navigation and import use Material styles.
  Favourites-import dismissal follows upstream.
- Disclosures expand immediately. Feedback keeps its draft, ignores
  backdrop dismissal while nonempty, restores focus, and thanks
  immediately. [NEEDS CLARIFICATION: feedback detail.]
- One snackbar at a time. Errors show HTTP status plus a readable
  message, never raw response bodies. No-response wording is exactly
  "Couldn't connect. Try again."
- Silent fallback when the experimental posts API is unavailable is
  kept, including retry after 503.
- Update notification wording is exactly "Update available, refresh
  to apply." for both frontend and API updates.

## 14. Icons (patch 0019)

- Material Symbols throughout. The unused upstream icon plugin is
  removed. Tests are configured for Material custom elements.
- Brand logos that are not Material Symbols are kept as-is.

## 15. Account sync and backend

- A backend patch for account sync is allowed. It MUST degrade
  gracefully on an unpatched upstream backend: sync unavailable,
  device-local values kept, never overwritten by absence.
- If a sync response lacks the patchset's fields, the client treats
  sync as unavailable. Client and backend MUST agree on the full
  settings field set, or an older client save would wipe newer
  fields.
- Content preferences sync rating cap and controversial exclusions,
  with per-device opt-out. Missing account fields preserve and upload
  the device values. Save locally first; sync is best-effort.
- Theme syncs via account with opt-out; missing fields follow
  upstream behaviour.
- Settings storage is a JSON blob; adding fields needs no database
  migration. Unknown fields sent to an upstream backend are ignored,
  not an error.
- [NEEDS CLARIFICATION: which phase the backend patch lands in.]

## 16. Build (patch 0002)

- The client builds and runs independently of the Material layer;
  removing the Material patches MUST NOT break the build.
- Toolchain follows upstream: current Node, pnpm, Vite, Vitest
  majors as adopted upstream.
- [NEEDS CLARIFICATION: exact pinned toolchain versions at rebase
  target.]

## 17. Acceptance checks

- Build, test, and type-check pass at every patch gate.
- Compose tree-diff shows only the intended delta per patch.
- Staging preview deployed; human test instructions issued; maintainer
  verifies on a phone and a tablet before the batch is accepted.
- Theme: explicit Light/Dark beat OS setting in both directions;
  no flash of default theme on load; custom-to-preset switch leaves
  no stale variables.
- Chips: semantic colours present in every scheme; FLIP animation
  verified moving on a real device, neighbours included.
- Content preferences: excluded content absent from search, cache,
  favorites, direct access, thumbnails, viewer, autocomplete.
- Sync: against an unpatched backend, local settings survive a save
  round-trip unchanged.

## 18. Traceability

| Patch | Spec sections |
| --- | --- |
| 0001 search accessibility | 12 |
| 0002 independent client build | 16 |
| 0003 content preferences enforcement | 9 |
| 0004 Material Web dependencies | 4 |
| 0005 theme foundation | 5 |
| 0006 shared styles and tokens | 6 |
| 0007 ripple | 7 |
| 0008 tag chips and menus | 8 |
| 0009 content preferences dialog | 9 |
| 0010 theme settings controls | 5 |
| 0011 viewer | 10 |
| 0012 sidebar and tab navigation | 11 |
| 0013 search controls and saved searches | 12 |
| 0014 sidebar information panels | 13 |
| 0015 favorites controls | 13 |
| 0016 disclosures and feedback | 13 |
| 0017 shell control colours | 6, 11 |
| 0018 application shell | 11 |
| 0019 Material Symbols | 14 |

## Bug fixes noted during review

- Style picker preview gradients (Neutral/Soft/Bright/Bold) MUST
  recompute when the base seed colour changes. Shipped behaviour
  recomputes only after a style is selected. Phase 2 fix.
- Tab key focus MUST move through the search box and tags button
  without trapping. Shipped behaviour traps focus there and Tab
  stops working. Phase 2 fix, regression test required.
- Parked audit (John, 2026-12-24): Free Muse audit packet for
  hardcoded values, colour fallbacks, inline styles, accessibility.
  Not during rebase momentum, follow up when rebase settles.
- Interacting with native video UI (seeking, volume, fullscreen)
  MUST NOT trigger viewer swipe actions. Phase 2 viewer fix.
- Navigation forms (John, 2026-12-24): narrow screens get a drawer
  opened by nav button. Large screens get a resizable rail/sidebar.
  No icon-rail collapse form.
- Feedback surfaces removed entirely (John, 2026-12-24): wired to
  nothing, never checked. Phase 2 removal patch.
- Correction (John, 2026-12-24): feedback surfaces stubbed out,
  not deleted. Early return, minimum lines changed, patch
  guidelines. Entry point hidden.

## Clarification resolutions (John, 2026-12-24)

1. Package experiment after rebase, judged build/screenshots/patch size.
2. Reduced motion: FLIP and shimmer off, ripple follows upstream.
3. Chip checks query itself, checkmark everywhere except search list.
4. Malformed exclusions: show content preferences again.
5. Invalid stored values: show content preferences again.
6. Viewer-close-on-excluded: non-issue, marker deleted.
7. Video Astryx behaviour investigated at viewer checkpoint.
8. Touch constants Flutter/Astryx, tuned on Pixel.
9. Drawer under 600dp, resizable sidebar 600dp and up.
10. Shimmer 1.2s, on-surface 16% opacity, 45 degree diagonal.
11. Safe-area investigated at shell checkpoint.
12. Feedback stubbed out, early return, entry hidden.
13. Backend sync patch phase 2.
14. Adopt upstream toolchain at rebase target.
- 18+ content dialog on first boot settled in post-mortem, decided
  at its patch checkpoint during mechanical rebase.
