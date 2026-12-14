# Mochi Product Specification

This document is the single source of truth for Mochi's features, UX, and behavior on top of the pinned Booruview client (`a7c0163c2a3d736d854ba23dab41ec402544fc48`). Code and tests should be built to match this specification.

---

## 1. Architecture, Build & Layering

Mochi is distributed as an ordered patch queue in `patches/booruview/`:

1. **`[Upstream]`** — Fixes and accessibility improvements that apply directly to Booruview and remain suitable for upstream submission.
2. **`[Mochi]`** — Mochi-specific behavior that works independently of Material 3. `[Upstream]` + `[Mochi]` must apply and build cleanly even if all `[M3]` patches are omitted.
3. **`[M3]`** — Material 3 foundations, styling, and features that rely on them. Every patch in this layer follows the [Material Web requirements](#material-web-requirements).

- **Tests:** Patches must not add new test files to Booruview. Edit an existing test only when a Mochi behavior change breaks it, and keep the edit to the broken cases.
- **Tokens:** Ship the complete Material 3 token set (`_md-sys-tokens.scss`) unpruned; declaration sites use the tokens.

### Build, Release Metadata & API Fallback (`[Mochi]`)
- **Vite 8 build:** Client builds with Vite 8 (`vite build` + `vue-tsc --build`).
- **Frontend release metadata:** `Justfile` passes `VITE_MOCHI_BUILD_ID` (git SHA) and writes `dist/mochi-version.json` (`{"version":"<build_id>"}`). Client checks `/mochi-version.json` against `import.meta.env.VITE_MOCHI_BUILD_ID`. When `VITE_MOCHI_BUILD_ID` is set, disable code splitting (`codeSplitting: !process.env.VITE_MOCHI_BUILD_ID`).
- **Experimental API v2 fallback:** When `/api/v2/posts` returns `503`, retry the standard posts endpoint while preserving search filters. Use the existing Gelbooru handler if Kimochii is unconfigured.

---

## 2. Navigation, Layout & Motion

- **Upstream layout:** Preserve Booruview's navigation and layout (no desktop rail, mobile bottom navigation, sidebar resize, or home cards/feed).
- **Safe areas & swipe:** Respect device viewport safe areas and initialize swipe gestures in production builds (independent of M3).
- **Motion:** Preserve upstream motion and M3 micro-interactions (buttons, sliders, chips, dialogs, ripples).

---

## 3. Material 3 Theme & Components

### Material Web requirements

- **Source of truth.** Every `[M3]` patch, component, and shared style must derive its Material 3 design and interaction behavior from the project's pinned `@material/web` source, including `labs/gb`. Use the corresponding component and variant as the reference.
- **New controls.** Use the applicable Material Web components directly, including `labs/gb` controls and the Material Web dialog for the theme picker and content preferences. Use their public APIs, slots, and supported tokens. Leave component internals intact and retain their built-in layouts, states, and micro-interactions. The existing internal change required by the freeform hue slider is the sole exception.
- **Existing Booruview controls.** When the spec calls for retaining a native control, port the relevant declarations and state styling from the matching Material Web SCSS into shared Mochi SCSS. Keep the upstream markup and behavior wherever styling alone is sufficient. The native viewer toolbar uses this approach.
- **Tokens and interaction states.** Use Material Web component and system tokens for color, typography, shape, spacing, elevation, state layers, and motion wherever defined. Preserve the reference variant's applicable hover, focus, press, selected, and disabled states, plus ripple ownership, motion duration and easing, and reduced-motion behavior.
- **Unclear details.** Read the pinned `labs/gb` implementation and its SCSS first. If a detail is still unclear, search the [official Material 3 guidelines](https://m3.material.io/) for the corresponding component or behavior. Ask the user for clarification before implementing an unresolved design choice.
- **Acceptance.** For each changed control, identify the Material Web component and variant it uses or ports. For a retrofit, check its SCSS and token mappings against that reference and verify that supported input methods still trigger the upstream action and the appropriate visual states.

- **Theme and presets:**
  - **17 presets** (11 styled presets supporting `neutral`, `soft`, `bright`, `bold`; 6 single-style presets omitting `data-md-style`, with two-color presets using Material Color Utilities' `FRUIT_SALAD` variant):
    - Single style: `monochromatic` (Monochromatic, `#666666`)
    - Styled: `red` (Red, `#FFB2B5`), `orange` (Orange, `#FFB868`), `sun` (Sun, `#A66800`), `yellow` (Yellow, `#E9C44A`), `green` (Green, `#BAF293`), `carbon` (Carbon, `#0A8758`), `blue` (Blue, `#96CBFF`), `classic` (Classic, `#FFFFFF`), `indigo` (Indigo, `#CBBFFF`), `paper` (Paper, `#746BC1`), `violet` (Violet, `#F5ACFB`)
    - Two-color, single style (`FRUIT_SALAD`): `yellow-and-red-two-color-palette` (Yellow and Red, `#FFEEB2`), `green-and-orange-two-color-palette` (Green and Orange, `#CCEE99`), `blue-and-green-two-color-palette` (Blue and Green, `#B1EBFF`), `light-purple-and-blue-two-color-palette` (Light Purple and Blue, `#EBDCFF`), `pink-and-indigo-two-color-palette` (Pink and Indigo, `#FFD8EB`)
  - `System / Light / Dark` mode, and `Neutral / Soft / Bright / Bold` styles.
  - Default theme: **Paper / Soft** (`paper` / `soft` / `system`).
  - Persist via `localStorage` keys `mochi.seed` (`data-md-seed`), `mochi.style` (`data-md-style`, omitted for single-style/two-color presets), and `mochi.theme` (`data-theme`), applied in an inline `<head>` script before first paint to avoid FOUC.
  - Theme picker uses `md-dialog`, `md-gb-button`, `md-gb-button-group`, and `md-gb-icon-button`.
  - Preserve the freeform hue picker and saved selections, including recomputation when mode or style changes. Do not use theme-switch view transitions.
- **Ripple:**
  - Transient active class: `.mochi-md-active`.
  - Visuals & timing: 8% hover wash, 10% press opacity; press enters over 100 ms, releases over 375 ms; radial expansion runs for 450 ms with `cubic-bezier(0.2, 0, 0, 1)`; minimum press duration 225 ms (repeat presses restart animation and timer). Pointer presses originate at pointer position and move toward center; keyboard-originated clicks originate at center. Respect `prefers-reduced-motion`.
  - Apply only to real interactive actions: buttons, tabs, inline links, actionable images, and actionable chips.
  - Skip static chips, disabled controls, non-interactive containers/labels, and images with no tap action.
  - Retarget associated `<label>`s to their actual control; avoid duplicate ripples on nested targets or GB controls that own their own ripple.
- **Icons:** Preserve the existing Material Symbols icon replacement.
- **Tag chips & favorites:**
  - Semantic text/icons use `--mochi-sys-color-<type>`; outline is an OKLab mix of 20% semantic color and 80% `--md-sys-color-outline-variant`. Selected chips use semantic `-container` and `on-…-container` roles (or secondary-container roles when no semantic override applies).
  - Default corner is the small corner token (`full` corner when selected); icon gap is `--md-sys-space-100`; leading padding is `--md-sys-space-200` (`--md-sys-space-100` with a leading icon), with centered labels when no icon is present.
  - Preserve chip actions, visibility, order, and the grouped menu layout. Do not animate chip width or reflow.
  - Favorite heart indicators use `--md-sys-color-tertiary` (and tertiary-container / on-tertiary-container roles when selected in the toolbar).

---

## 4. Viewer & Search

### Viewer
- Preserve upstream gestures, pan/zoom, video behavior, favorite behavior (queue updates and restore failed optimistic changes), toolbar actions/positions, and rotation.
- **Scrim & touch navigation:**
  - Fine-pointer (mouse/trackpad) scrim clicks dismiss the post.
  - Touch/pen taps navigate left/right only at default zoom and only when `enableClickImageToChange` is enabled; while zoomed, taps and drags manipulate the image.
  - Preserve explicit previous/next controls.
- **Toolbar:**
  - Restyle the native upstream toolbar via a shared SCSS mixin (do not replace with a custom GB toolbar).
  - Keep enabled native actions and the download link in Tab order.
  - Arrow keys move in visual order, skip disabled controls, and stop at ends.
  - Preserve viewer-level shortcuts outside the toolbar.

### Search
- Preserve upstream behavior for search, reset, save, recent/saved deletion, quick tags, and suggestions. Use a GB control for the search submit button; retain upstream markup for other controls with style-only retrofits.
- Accessible labels: `Quick tags`, `Clear search`, `Save search` / `Unsave search`, `Remove search from history`, and `Remove saved search`.
- Focus restoration: after deleting a recent/saved search item, move focus to the control at the removed item's index (clamped to remaining controls, or to the list if none remain).

---

## 5. Content Policy & Persistence

### Defaults & Entry Point
- **No first-run or consent gates:** Remove Booruview's first-run content choice and subsequent consent gates. No returning-user migration prompt.
- **Initial state:** **General-only** maximum rating with **Controversial content exclusions enabled**.
- **Sole entry point:** **Settings → Exclude → Content preferences**. Use **Exclude** in all visible product text (keep upstream API/internal names for compatibility).

### Rating Cap
- Users choose one **maximum** rating: `General`, `Sensitive`, `Questionable`, or `Explicit`. Lower ratings are included.
- **Legacy mapping:**
  - Preserve a clearly recorded choice if it maps safely.
  - For non-contiguous legacy selections, pick the highest maximum that does not newly include a previously excluded rating.
  - Ambiguous or unrecorded choices start at `General`.

### Exclusions
- **Mandatory exclusion:** `real_life` (always enforced, not user-toggleable).
- **Optional controversial preset** (managed only in the Content preferences dialog):
  - `all_the_way_through`, `guro`, `loli`, `rape`, `scat`, `shota`, `torture`, `vomit`.
- The preset applies independently of normal manual exclusions. When enabled, all eight tags are enforced by the preset and individual editing is unavailable for them; when disabled, they can be excluded individually through the normal upstream interface. Preserve existing manual exclusions without extra migration UI.
- The mandatory `real_life` exclusion is not user-editable. Legacy rating exclusions are mapped to the local cap and no longer override it locally.

### Storage & Enforcement
- Store rating cap and controversial preset toggle locally in the browser (`localStorage`).
- Keep normal account/guest exclusions using upstream's resolution and editing interface (no Mochi-only account API fields or prompt-version state).
- Resolve account and guest exclusions using upstream behavior.
- Enforce across search results, cached pages, favorites, direct posts, thumbnails, and the open viewer:
  - Close an open viewer immediately if its post becomes excluded.
  - Keep favorites stored so they can reappear if preferences change.
  - Suppress known excluded autocomplete suggestions and preserve user-entered query edits.

---

## 6. Content Preferences Dialog (GB / Material Web)

Built with Material Web dialogs and GB selectable list item action components using built-in Material Web layout.

### Main Dialog
- **Title:** `Content preferences`
- **Intro:** `If you are under the age of majority in your jurisdiction, do not select additional options.`
- **Rating heading:** `Maximum content rating`
- **Rating rows before disclosure:** `General`, `Sensitive`
- **Disclosure:** `Additional options` (collapsed on defaults; open on entry if saved rating is `Questionable`/`Explicit` or controversial exclusions are `Disabled`)
  - **Rating rows inside disclosure:** `Questionable`, `Explicit`
  - **Section heading inside disclosure:** `Controversial content exclusions`
  - **Choices:** `Enabled (recommended)`, `Disabled`
  - **Persistent warning below `Disabled` while selected:** `You may see content considered controversial or extreme.`
- **Actions:** `More information`, `Save`
- **Save error:** `Couldn’t save your content preferences. Try again.` (preserve draft state on error)
- **Dismissal:** Close icon or `Escape` discards changes; backdrop click does not dismiss; `Save` is the only save action.

### Disable Confirmation Dialog
- Triggered when clicking `Disabled` while `Enabled` is selected (every `Enabled → Disabled` transition requires confirmation).
- **Title:** `Disable controversial content exclusions?`
- **Warning:** `You are fully responsible for compliance with any laws, regulations, and rules that apply to accessing, using, or distributing content. By continuing to disable controversial content exclusions, you acknowledge that you have fully read this warning and Mochi will not be held liable in any way for any possible consequences should there be any due to your usage of the feature.`
- **Actions (both filled buttons):**
  - `Disable controversial content exclusions` (updates draft only; parent `Save` still required to persist)
  - `Keep enabled` (focused first)
- **Dismissal:** `Escape` keeps it enabled; backdrop click leaves confirmation open.

### More Information Dialog
- **Title:** `About content preferences`
- **External link (outside spoiler):** `[Danbooru’s guide to ratings](https://danbooru.donmai.us/wiki_pages/howto%3Arate)`
- **Text before spoiler:** `Tags may be controversial or extreme. Be warned.`
- **Spoiler label:** `Show excluded tags` (reveals only the controversial preset's tag names)
- **Action:** `OK` (returns to parent dialog with draft preserved and restores focus to the invoker)

---

## 7. Post-mortem: blank live site after the rebase (2026-12-14)

### Summary

After the Booruview rebase push (`9c156d0`), https://mochi.yuri.foundation/
served a blank white page. The deployed JavaScript bundle contained raw
TypeScript decorator syntax (`@H({…})`) that browsers reject with
`SyntaxError: Invalid or unexpected token`, so the app never mounted.
Restoring one deleted configuration file fixed it (`bcabdfc`). The site
was down from the rebase deploy until the fix deploy, roughly half an
hour including investigation.

### Timeline (UTC, 2026-12-14)

- ~01:41 — Rebase and slimming complete; verification builds and tests pass.
- ~01:5x — `9c156d0` pushed; Cloudflare Pages deploys it automatically.
- ~02:05 — Asked to check the live site, I confirmed HTTP 200, asset
  loads, a matching CSP hash, and a 200 from `/api/version`. All of
  that was true, and none of it meant the app ran.
- ~02:10 — Headless Chromium screenshot: blank page. Console:
  `Uncaught SyntaxError: Invalid or unexpected token` in the main
  bundle at line 59, plus a pre-existing CSP warning about Cloudflare
  Rocket Loader's own inline bootstrap script (unrelated noise).
- ~02:11 — Local rebuild from the pushed commit reproduced the syntax
  error. Parsing the bundle pinpointed `Unexpected character '@'`
  inside a vendored Lit class: decorators had passed through the
  bundler untransformed.
- ~02:12 — Fix verified locally: bundle parses as a module, and a
  headless render of the local build mounts the app.
- ~02:13 — Fix pushed (`bcabdfc`). The first post-deploy check hit a
  stale edge serving the previous HTML/bundle pair, which looked
  identical to the breakage; the next check showed the new version
  (`mochi-version.json`) and the new bundle, rendering correctly.

### Root cause

The slimming audit deleted `client/src/material-web/tsconfig.json`,
reasoning that no tsconfig references it and the vendored files carry
`// @ts-nocheck`. Both facts are true for type-checking and irrelevant
for transpilation: vite/rolldown (esbuild) discovers the nearest
`tsconfig.json` per source file and reads `experimentalDecorators`
(and `useDefineForClassFields`) from it. The vendored `@material/web`
Lit components rely on that file to compile legacy decorators.
Without it, rolldown emitted the decorator syntax verbatim. The build
still succeeded because the bundler transforms inputs without
re-parsing its own output, and `vue-tsc` was unaffected
(`@ts-nocheck`).

### Why verification missed it

1. **Builds validate inputs, not outputs.** Nothing in the pipeline
   parse-checked the emitted bundle as a browser module.
2. **Tests never executed the affected code.** The jsdom suite mocks
   the material-web entry points, and 25–26 test files already fail
   at import on pristine upstream (top-level `localStorage` access in
   `store.ts`), which normalized file-level failures and hid signal.
   The one suite that imports `main.ts` mocks the icon module.
3. **No render check before pushing.** I noted the view-transition
   fixes were build-verified only, but did not generalize that caveat
   to the deployment as a whole, and did not render the built site
   before pushing a deploy-triggering commit.

Two other defects in the same rebase were caught by the pipeline and
are worth contrasting: a stray `"` merged into a stylesheet (Sass
error) and an unreachable-looking guard whose removal broke
`vue-tsc` narrowing. Both failed loudly at build time. This one was
silent precisely because every check ran on the input side.

### Fix

Restore `client/src/material-web/tsconfig.json` byte-identical to the
original (blob `f5b81c2`) inside patch 0004, re-export the queue, and
push. The resulting bundle parses cleanly (`node --check` on an `.mjs`
copy, and an acorn parse) and renders logged-out home content with
the Paper/Soft theme.

### Lessons and preventive actions

- **Never delete a configuration file on reference-grep evidence
  alone.** Bundlers and compilers discover per-directory config
  (`tsconfig.json`, Babel, Sass load paths, browserslist) that no
  import graph mentions. Treat unknown-purpose config as load-bearing
  until a build *and* a runtime render prove otherwise.
- **Parse-check the emitted bundle** as an ES module after every
  build that touches vendoring or transforms (e.g. `node --check` on
  an `.mjs` copy). A bundler exit code is not evidence the output is
  valid JavaScript for a browser.
- **Render before deploy.** Screenshot the built site headlessly and
  check the console before pushing anything that triggers a deploy.
  HTTP 200 plus asset 200s plus API 200s are compatible with a blank
  page.
- **Compare test failures to baseline, but also ask what executed.**
  Matching the pristine-upstream failure count showed no regression
  in runnable tests; it did not show that the vendored components
  ever ran.
- **Verify deploys by asset, not version alone.** Edge caches can
  serve the previous HTML/bundle pair after `mochi-version.json`
  flips; check which bundle the served HTML references.
- The Rocket Loader inline-script CSP console warning is pre-existing
  and benign here (Cloudflare injects that script; the app bundle
  itself is trusted via `strict-dynamic`). It was a red herring
  during diagnosis.
