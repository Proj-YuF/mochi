<details>
<summary>Clanker comment using OpenAI</summary>

# Search and controls

## Trash ripple

Confirmed CSS conflict: recent and saved trash buttons set unlayered `background: none`. Global ripple uses layered `background-image`. The shorthand resets the image and wins the cascade, so the ripple handler can run without visible gradient.

Entries also disappear immediately after click, which may hide the ripple release. Preserve feedback on short taps and held presses. Give buttons accessible names and restore focus after removal.

## Search bar and actions

Search uses a generic 40px text input with 4px corners and a separate attached tonal quick-tags button. It does not implement the intended M3 search-bar treatment. Suggestions are positioned separately.

The container prevents every Tab keydown to invoke autocomplete, including on descendants. Preserve autocomplete without trapping keyboard navigation.

Search submit uses the shared extra-small Material button, 32px high. The existing Medium mixin uses 56px height plus its typography and spacing. Apply Medium to this action.

Erase and save are custom 36px buttons with 4px corners and borders, not Material icon buttons. Save and unsave replace each other conditionally, potentially losing focus. Use appropriate Material icon buttons and preserve state and focus.

The [M3 search specs page](https://m3.material.io/components/search/specs) required JavaScript and was unavailable to the text fetch. Verify exact measurements against the rendered spec or pinned components.

## Quick-tags popup

The dropdown's generic menu surface defaults to `surface-container-low`; its tab bar and content separately paint `surface-container`. Set all intended popup layers to `surface-container-high` locally. Preserve menu surfaces elsewhere, focus, Escape, and outside dismissal.

Sources: patches `0003`, `0004`, `0007`, `0008`, and `0011` under `patches/booruview/`; composed `SearchForm.vue`, `QuickTagsButton.vue`, and `SearchFooterButtons.vue`.

</details>
