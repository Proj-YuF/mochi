# Tag chips

## Purpose

Tag chips show query state and open tag actions everywhere
tags render. One chip component is used everywhere.

## Anatomy

- Chip container, required, corner-small 8px in every state.
- Leading check indicator, included tags only.
- Label, semantic colour by tag type.
- Action menu, gap-separated groups, no dividers.

## MUSTs

- Semantic tag colours MUST stay. Types artist, copyright,
  character, metadata, unknown, and deprecated are semantic;
  only general tags are plain. Semantic colours are
  harmonized per scheme from the upstream hues and emitted
  as scheme variables in every scheme rule; runtime custom
  hues compute the same.
- Unselected semantic chip: transparent background,
  semantic-coloured label and icon, outline blended 80
  percent outline-variant and 20 percent semantic colour.
  Selected: container colour pair, no border. Excluded:
  line-through plus reduced brightness.
- Chip geometry follows the Material 3 spec: corner-small
  (8px) in every state, 16dp side padding, 8dp around a
  leading icon, 16dp end padding. Selected chips are
  rounded rectangles, not pills.
- The chip MUST check the current query itself; parent lists
  MUST NOT be responsible for passing inclusion state. The
  check indicator shows when the tag is included in the
  current query, everywhere except the search query list,
  where the check is redundant because that list is the
  query.
- Tag menus are distinct gap-separated group containers. No
  dividers. Outer padding matches labs/gb menu tokens. 20px
  leading icons.
- Phase 2 delta, menu vocabulary and order: group one is
  Remove, then Include or Exclude; group two is Open in new
  tab, Favorite, Hide tag. The word "blacklist" MUST NOT
  appear. Hide tag uses the `visibility_off` icon and
  normal text colour.
- Phase 2 delta, chip animation: FLIP every chip,
  neighbours and wrap reflow included, using the Material
  standard spatial default spring, damping ratio 0.9,
  stiffness 700. The shipped check-toggle animation is
  broken and MUST be fixed with a regression gate, verified
  on staging. Neighbours MUST NOT snap. FLIP applies to
  toggle reflow of existing chips only: a newly added chip
  MUST appear instantly, with no add animation (the upstream
  jiggle animation is removed).
- Reduced motion: chip FLIP MUST be off. Ripple follows
  upstream and is unchanged (see theme.md).

## Best practices

- Do keep inclusion logic inside the chip component.
- Do not restyle semantic types into the plain treatment.
- Do not use pill geometry for selected chips.

## Acceptance

- Search a tag: checkmark shows in Quick Tags and the info
  tab, and does not show in the search query list.
- Toggle a chip: every chip FLIPs, neighbours and wrap
  reflow included, verified moving on a real device.
- Semantic colours present in every scheme, light and dark.
- Menu groups, vocabulary, and icons match the phase 2
  delta once it lands; the word "blacklist" appears nowhere.
- Add a chip: it appears instantly, no jiggle or other add
  animation.

Menu container colour (maintainer ruling 2026-12-24): all
menu surfaces use surface-container-high, chip menu, dropdown,
Quick Tags, autocomplete, view-source. Deliberate deviation
from labs/gb menu surface-container-low.
