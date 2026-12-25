# Search

## Purpose

Search controls, autocomplete, recent and saved searches,
and pagination, restyled to Material 3 with upstream
accessibility improvements retained.

## Anatomy

- Contained search bar with overlaid tags button.
- Autocomplete list, labs/gb menu styling.
- Recent and Saved search cards.
- Pagination with Material arrow icons.

## MUSTs

- Search control accessibility improvements are
  upstream-suitable and retained without per-patch approval.
- Search bar is contained, surface coloured, no border,
  left radius half its height, right radius 4px, tags
  button overlaid trailing.
- Autocomplete is styled 1:1 with the labs/gb menu: count
  trailing, semantic colours, rows at least 44px.
- Mobile full-screen search is opt-in via a Settings toggle
  that syncs. It closes after every suggestion and returns
  without submitting.
- Recent and Saved searches are filled cards. Pagination
  uses Material arrow icons. Banners and tips use Material
  colours.
- Focus restoration after native search actions MUST be
  retained.
- Tab key focus MUST move through the search box and tags
  button without trapping. Shipped behaviour traps focus
  there and Tab stops working; that is a phase 2 bug fix
  with a regression test required.

## Best practices

- Do keep autocomplete counts trailing and rows at least
  44px.
- Do not submit a search when full-screen search returns
  from a suggestion.

## Acceptance

- Keyboard-only: Tab reaches and leaves the search box and
  tags button, covered by a regression test.
- Autocomplete matches the labs/gb menu look, semantic
  colours included.
- Full-screen search opt-in syncs and closes after every
  suggestion without submitting.
Defect logged 2026-12-24 staging: filter tag button overlaps
search field edge. Acceptance: contained search bar, tags
button overlaid trailing cleanly, no clipping or overlap.

Menu container colour is surface-container-high by maintainer
ruling, including Quick Tags and autocomplete, deviating from
labs/gb menu surface-container-low. See spec/chips.md.
