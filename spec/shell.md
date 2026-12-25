# Shell

## Purpose

Application shell: navigation, sidebar or drawer, app bar,
loading states, and icons. Shell styling is separate from
panel styling; panels split per domain (see panels.md).

## Anatomy

- Drawer with nav button, narrow screens.
- Resizable sidebar, large screens.
- App bar with icon buttons.
- Results grid with skeleton loading tiles.
- Material Symbols icon set.

## MUSTs

- Navigation forms: narrow screens get a drawer opened by a
  nav button. Large screens get a resizable sidebar. There
  is no icon-rail collapse form.
- Threshold: drawer below 600dp, resizable sidebar at 600dp
  and up.
- Shipped mobile layout is preserved. Mobile sidebar is
  full width minus a 16px right gap, no shadow, backdrop
  tap closes, scroll position preserved.
- Desktop sidebar width persists on device. No saved width
  means expanded. Sidebar transitions are kept.
- App bar uses the tab bar background colour. App bar
  buttons use labs/gb icon-button Medium styles.
- Loading: no full-viewport spinner overlay; the shell
  renders immediately.
- Phase 2 delta: skeleton tiles matching grid columns and
  tile sizes, same for Favorites, with a 45 degree diagonal
  shimmer toward the bottom right. The shimmer band is
  on-surface at 16 percent opacity, token-derived, on a
  1.2s cycle. Under reduced motion the tile is static, no
  shimmer.
- Safe-area and dynamic viewport height handling for the
  blank-band issue on recent Android Chrome is investigated
  at the shell checkpoint, on a real phone and tablet.
- Material Symbols throughout. The unused upstream icon
  plugin is removed. Tests are configured for Material
  custom elements.
- Brand logos that are not Material Symbols are kept as-is.

## Best practices

- Do keep shell and panel styling in separate patches.
- Do derive the shimmer colour from tokens so it works in
  every theme.
- Do not invent new navigation panels or forms.

## Acceptance

- Below 600dp the drawer opens from the nav button; at
  600dp and up the sidebar resizes and its width persists.
- Backdrop tap closes the mobile drawer; scroll position
  is preserved.
- Loading shows skeleton tiles, never a spinner overlay;
  reduced motion shows static tiles.
- Icons are Material Symbols; brand logos unchanged.
Drawer width (maintainer, 2026-12-24): viewport minus 64px,
max width 420dp, whichever is smaller. Deliberate deviation
from M3 fixed 360dp navigation drawer.
Superseded same day: expanded navigation rail, 220 to 360dp,
M3 Expressive replacement for navigation drawer. Drawer
viewport-minus-64 max-420 ruling withdrawn.
Final ruling same day: drawer max width 306dp, keep current
16px gap from screen edge. Width is viewport minus 16px,
capped 306dp. Expanded rail and 420 rulings withdrawn.
Back navigation (maintainer, 2026-12-24): browser/Android back
MUST dismiss the topmost open menu, dialog, or mobile drawer
before navigating away. Closing a surface from the UI MUST NOT
leave a dead history entry in the normal flow, and forward MUST
skip dismissed entries to the route beyond.
Bottom gap outcome 2026-12-24: shell height 100dvh, no bottom
safe-area padding on shell, grid bleeds under gesture bar,
main keeps bottom inset as scroll end clearance.
Maintainer 2026-12-24: remove current swipe-to-change-page
logic, janky. Replacement spike separately: horizontal flick
on main viewport left to right, inertial spring opening
sidebar, well tuned, interruptible, polish in spike before
app integration.
Maintainer 2026-12-24: sidebar flick overbounce uses
progressive contents stretch, unclipped. Drawer background
fixed, content stretches beyond drawer edge, strongest at
leading edge diminishing with distance, Android non-linear
stretch model. Spike parameters pending maintainer tuning.
Maintainer 2026-12-24: custom preference "Sidebar gestures"
gates sidebar flick, progressive stretch, and haptic click.
Swipe-to-change-page removal unconditional, preference off
does not restore it.
