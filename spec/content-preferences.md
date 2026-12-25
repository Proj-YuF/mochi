# Content preferences

## Purpose

A required first-visit dialog sets a rating cap and
controversial-tag exclusions, enforced everywhere content
can appear.

## Anatomy

- First-visit dialog, required, replaces the upstream
  first-start flow. This is the 18+ content dialog shown on
  first boot.
- Rating cap control, default General.
- Controversial exclusions, on by default, rest under
  "Additional options".
- Enforcement across search, cache, favorites, direct post
  access, thumbnails, viewer, and autocomplete.

## MUSTs

- The dialog shows once, including to existing users.
  Choices are device-local, with account sync per sync.md.
- Saved choices are kept as initial values. Defaults:
  General rating cap with controversial exclusions on.
- `real_life` belongs to the optional controversial preset,
  not hardcoded. No General-only auto-exclusions. No legacy
  rating migration.
- Enforcement covers search, cache, favorites, direct post
  access, thumbnails, viewer, and autocomplete. Changing
  preferences re-runs the last submitted search. Excluded
  autocomplete suggestions are suppressed; typed text is
  preserved.
- Dialog layout: General and Sensitive visible, the rest
  under "Additional options". A Settings-opened dialog
  discards its draft on close, Escape, or backdrop.
  Disabling controversial exclusions requires confirmation.
- Malformed stored exclusion data MUST show the content
  preferences dialog again so the user re-chooses. No silent
  fallback to defaults or to no exclusions.
- Invalid stored preference values MUST likewise show the
  content preferences dialog again.
- The 18+ first-boot dialog behaviour is settled in the
  rebase post-mortem decisions and is confirmed at its patch
  checkpoint during the mechanical rebase. Until the dialog
  patch lands, enforcement alone applies with the
  restrictive defaults above and no dialog shows.
- Less patch code is better: enforcement and dialog changes
  MUST stay as small as the behaviour allows.

## Best practices

- Do re-run the last search after a preference change.
- Do preserve typed autocomplete text while suppressing
  excluded suggestions.
- Do not silently drop exclusions on corrupt stored data.

## Acceptance

- Fresh profile: dialog shows once; existing users see it
  once too.
- Excluded content is absent from search, cache, favorites,
  direct access, thumbnails, viewer, and autocomplete.
- Corrupt or invalid stored values bring the dialog back.
- Disabling controversial exclusions asks for confirmation.
