# Account sync

## Purpose

Settings and content preferences sync through the account,
with a backend patch that degrades gracefully on an
unpatched upstream backend.

## Anatomy

- Device-local settings, saved first.
- Account settings blob, JSON, no database migration.
- Per-device opt-out for synced preferences.
- Backend patch extending the upstream settings fields.

## MUSTs

- A backend patch for account sync is allowed. It lands in
  phase 2, after the mechanical rebase.
- The client MUST degrade gracefully on an unpatched
  upstream backend: sync unavailable, device-local values
  kept, never overwritten by absence.
- If a sync response lacks the patchset's fields, the
  client treats sync as unavailable. Client and backend
  MUST agree on the full settings field set, or an older
  client save would wipe newer fields.
- Content preferences sync rating cap and controversial
  exclusions, with per-device opt-out. Missing account
  fields preserve and upload the device values. Save
  locally first; sync is best-effort.
- Theme syncs via account with opt-out; missing fields
  follow upstream behaviour.
- Settings storage is a JSON blob; adding fields needs no
  database migration. Unknown fields sent to an upstream
  backend are ignored, not an error.

## Best practices

- Do save locally first and treat sync as best-effort.
- Do not overwrite local values with missing fields.
- Do not let an older client save wipe newer fields.

## Acceptance

- Against an unpatched backend, local settings survive a
  save round-trip unchanged.
- With the backend patch, rating cap, controversial
  exclusions, and theme sync, and per-device opt-out stops
  sync on that device.
- Missing account fields preserve and upload device values
  for content preferences.
