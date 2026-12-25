# Acceptance

## Purpose

Cross-cutting gates every patch and batch must pass.
Per-domain acceptance checks live in each domain file;
this file holds the shared gate.

## Anatomy

- Per-patch gate: build, test, type-check, compose check.
- Staging preview deployment with human test instructions.
- Maintainer verification on real devices.

## MUSTs

- Build, test, and type-check pass at every patch gate.
- Compose tree-diff shows only the intended delta per
  patch.
- A staging preview is deployed and human test instructions
  are issued for every checkpoint batch. The maintainer
  verifies on a phone and a tablet before the batch is
  accepted. Human testing is the gate; screenshots are
  supporting evidence.
- Checkpoints are batched by risk, with the batch map
  approved before work starts.
- A recurring bug MUST get a regression test or gate.
- Landing is direct to main after maintainer review of the
  verified series. No pull request.

## Cross-cutting checks

- Theme: explicit Light/Dark beat the OS setting in both
  directions; no flash of default theme on load;
  custom-to-preset switch leaves no stale variables
  (theme.md).
- Chips: semantic colours present in every scheme; FLIP
  animation verified moving on a real device, neighbours
  included (chips.md).
- Content preferences: excluded content absent from search,
  cache, favorites, direct access, thumbnails, viewer, and
  autocomplete (content-preferences.md).
- Sync: against an unpatched backend, local settings
  survive a save round-trip unchanged (sync.md).
- Media: recent posts render even when optimized media is
  missing (viewer.md).

## Best practices

- Do issue concrete human test instructions with every
  staging push: what to open, what to tap, what to expect.
- Do not call a batch accepted on tests alone.
- Do not ship a phase 2 delta inside a mechanical port.

## Acceptance

- Every checkpoint batch has a staging deployment, human
  test instructions, and maintainer verification recorded
  before the next batch starts.
