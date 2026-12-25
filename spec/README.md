# Behaviour specification

Status: first-pass draft for maintainer review. Not yet
authoritative. This specification is split per domain, one file
per surface, so a change loads only the file it touches.

It specifies the behaviour of a Material 3 Expressive patchset
applied on top of a pinned upstream booru viewer. It is written
so a fork can reproduce the behaviour without access to any
private context. Where this specification and the shipped code
disagree, the disagreement is a bug in one of them and MUST be
resolved explicitly, never by silently editing this
specification to match code already written.

The former single-file `SPEC.md` is replaced by this directory.
Start here, then read only the domain file for the surface
being changed.

## Index

- [theme.md](theme.md): presets, generation, settings UI,
  styling discipline, ripple.
- [chips.md](chips.md): tag chips, semantic colours, menus,
  chip animation.
- [content-preferences.md](content-preferences.md): first-visit
  dialog, enforcement, recovery.
- [viewer.md](viewer.md): fullscreen viewer, gestures, video.
- [shell.md](shell.md): sidebar, drawer, navigation, app bar,
  loading, icons.
- [search.md](search.md): search bar, autocomplete, saved
  searches, focus.
- [panels.md](panels.md): information panels, favorites,
  disclosures, feedback stub, snackbar, errors.
- [sync.md](sync.md): account sync and the backend patch.
- [build.md](build.md): independent build, toolchain, Material
  Web dependency.
- [acceptance.md](acceptance.md): gates and cross-cutting
  acceptance checks.

## Purpose

- The patchset restyles the upstream client to Material 3
  Expressive, using exact specs and variables from the pinned
  Material Web labs/gb sources.
- The patchset is a pinned upstream revision plus numbered
  patches, composed at build time.

## Anatomy

- Pinned upstream revision, never committed to this repository.
- Numbered patches, one per component or domain.
- This specification, split per domain.
- A staging preview deployment for human testing.

## MUSTs

- Upstream source MUST NOT be committed to the patchset
  repository.
- Patches are mostly SCSS. Non-SCSS changes MUST be minimal,
  isolated, and justified in the commit message.
- Layering prefixes: `[Upstream]` for changes suitable for
  upstream, `[Mochi]` for functional changes, `[M3]` for
  Material restyling.
- Fixes MUST be folded into the patch that introduced the bug,
  never layered as a patchset on the patchset.
- No patch may edit the upstream changelog file.
- Commit messages follow Gerrit crafting-changes: lines at
  most 72 characters, short summary, blank line, present-tense
  body, Change-Id footer, one logical thing per change.
- No progressive or layered AVIF sample pipeline. Parked; MUST
  NOT be revived without an explicit maintainer decision
  recorded here.
- No theme-change animation. Theme changes are instant.
- No published `@material/web` npm package. Material Web is
  pinned by repository revision and vendored (see build.md).
- No new UI where upstream already has a page or popup;
  restyle the upstream surface instead.
- No hardcoded spec values in authored styles (see theme.md).
- No account or hosting specifics in this specification.
  Deployment details are out of scope.

## Rebase protocol

- The mechanical rebase to the target upstream revision lands
  first, behaviour identical to the shipped series. Feature
  and fix deltas land afterwards as their own commits on top.
  No big-bang change that mixes rebasing with new behaviour.
- Adaptation required merely to build against the new upstream
  is mechanical. Any behaviour change is a phase 2 delta.
  Anything that cannot be classified stops for a maintainer
  decision.
- Per-patch gate: build, test, type-check, compose tree-diff
  check, then a staging preview deployment with human test
  instructions. Human testing on real devices is the gate;
  screenshots are supporting evidence.
- Checkpoints are batched by risk, not per patch. The batch
  map is approved by the maintainer before work starts.
- Splitting a shipped patch during the rebase is itself a
  checkpoint decision, not an implementer decision.
- Landing: direct to main after maintainer review of the
  verified series. No pull request.
- After the mechanical rebase, this specification MUST be
  updated to stay authoritative and evergreen: phase 2 deltas
  fold in as plain MUSTs, resolved clarifications replace
  their markers, traceability follows the new patch numbers.
- Parked: an audit for hardcoded values, colour fallbacks,
  inline styles, and accessibility. Not during rebase
  momentum; follow up when the rebase settles.

## Best practices

- Do load only the domain file for the surface being changed.
- Do resolve specification/code disagreements explicitly with
  the maintainer.
- Do not edit this specification to match code already
  written; that is drift laundering.
- Do not invent UI, copy, constants, or thresholds that this
  specification does not state; stop for a decision instead.

## Acceptance

- Every patch passes the gate in acceptance.md.
- A fork can reproduce the behaviour from these files alone,
  with no private context.

## Traceability

| Patch | Spec file |
| --- | --- |
| 0001 search accessibility | search.md |
| 0002 independent client build | build.md |
| 0003 content preferences enforcement | content-preferences.md |
| 0004 Material Web dependencies | build.md |
| 0005 theme foundation | theme.md |
| 0006 shared styles and tokens | theme.md |
| 0007 ripple | theme.md |
| 0008 tag chips and menus | chips.md |
| 0009 content preferences dialog | content-preferences.md |
| 0010 theme settings controls | theme.md |
| 0011 viewer | viewer.md |
| 0012 sidebar and tab navigation | shell.md |
| 0013 search controls and saved searches | search.md |
| 0014 sidebar information panels | panels.md |
| 0015 favorites controls | panels.md |
| 0016 disclosures and feedback | panels.md |
| 0017 shell control colours | theme.md, shell.md |
| 0018 application shell | shell.md |
| 0019 Material Symbols | shell.md |
| 0020 original media fallback | viewer.md, shell.md |
Maintainer direction 2026-12-24: a big UI revamp with wide
reaching changes is coming soon. Until then, changes on top of
upstream MUST be minimally invasive, SCSS-first, small diffs,
easy to drop or rework when revamp lands.
