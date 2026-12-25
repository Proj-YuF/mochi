# Panels

## Purpose

Sidebar information panels, favorites controls, disclosures,
and feedback surfaces, plus snackbar and error reporting.

## Anatomy

- Account, help, news, and about panels.
- Favorites navigation and import.
- Disclosure surfaces that expand immediately.
- Feedback entry point, stubbed out.
- Single snackbar.

## MUSTs

- Account, help, news, and about panels use Material
  styling and symbols. Favorites navigation and import use
  Material styles. Favourites-import dismissal follows
  upstream.
- Disclosures expand immediately.
- Phase 2 delta: feedback surfaces are stubbed out, not
  deleted: early
  return, minimum lines changed, entry point hidden, per
  the patch guidelines. They are wired to nothing and never
  checked, so no feedback UI is reachable. Upstream code
  stays in place for rebase ease.
- One snackbar at a time. Errors show HTTP status plus a
  readable message, never raw response bodies. No-response
  wording is exactly "Couldn't connect. Try again."
- Silent fallback when the experimental posts API is
  unavailable is kept, including retry after 503.
- Update notification wording is exactly "Update available,
  refresh to apply." for both frontend and API updates.

## Best practices

- Do stub gated-off features by hiding the entry point or
  early return, carrying no feature code.
- Do not delete upstream surfaces to disable them.
- Do not show raw error response bodies.

## Acceptance

- Panels and favorites render with Material styling and
  symbols; import dismissal matches upstream.
- No feedback UI is reachable; the stub is an early return
  with the entry point hidden.
- Errors show status plus readable message; the
  no-response and update wordings match exactly.

Phase 2 delta (maintainer, 2026-12-24): settings items MUST
render as segmented list items, gapped, switches matching the
M3 list component. Shipped panels do not deliver this.
Maintainer clarification: shipped switches and list items do
not match the Material 3 specification. Phase 2 MUST bring
both to spec, gb list and switch styles, not approximations.
Defect logged 2026-12-24 staging: import/export buttons
overlap their text fields. Acceptance: button and field sit
side by side, no overlap, M3 text field and button geometry.
