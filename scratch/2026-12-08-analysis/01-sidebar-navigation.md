<details>
<summary>Clanker comment using OpenAI</summary>

# Sidebar and navigation

## Mobile sidebar

Confirmed: sidebar is a full-width absolute `header`, not a modal. No scrim, focus trap, inert background, Escape dismissal, or outside dismissal. Right edge is flush.

Opening changes app flex direction. Closing focuses the main scroll container without `preventScroll`; keyboard activation also refocuses the toggle. These are plausible scroll-jump causes. Reproduce on devices before assigning a single cause.

Use modal behavior on small screens. Preserve main scroll position, manage initial and returned focus, trap focus, and support Escape and outside dismissal. Leave about 24px at right plus safe-area considerations. Match `md-gb-dialog` scrim. Test background scroll containment and Safari fallback.

## Desktop sidebar

The whole sidebar header uses an element-scoped view transition and changes width. Its button and container morph together. Mobile slide uses the 500ms default spatial token. Use a panel slide with the existing 650ms spatial slow token for desktop. Test interruption and reduced motion.

## Navigation

Search and Favourites are `RouterLink` controls in the app bar. Move them to bottom navigation on small screens and a nav rail on large screens. Preserve last routes, route selection, history, keyboard access, and deep links. Reserve safe-area and content space.

Pinned Material source contains `labs/gb/components/navbar` and `navrail`. Their items extend a tab-oriented accessibility base. Verify route-link semantics and native link behavior during integration.

## App bar

Mixin specifies 64px minimum height and 4px inline edge padding. Leading control is a wide tonal button; trailing controls are standard links. Different container widths and icon bounds make spacing appear uneven. Measure visual and touch bounds after navigation moves.

Sources: `patches/booruview/0043-Theme-the-sidebar-and-make-controls-keyboard-accessi.patch`, `0045-Slide-the-sidebar-and-its-tab-panels.patch`, `0021-Style-the-top-bar-as-a-Material-3-app-bar.patch`.

## Desktop sidebar sizing

Keep the sidebar always expanded on large screens. Remove desktop collapse behavior. Make its width resizable and persistent, with reasonable bounds and keyboard-accessible resizing. Keep mobile modal behavior separate.

## Home screen

Add a recent posts view to the home screen. Turn existing home links into clickable cards. Preserve routes, labels, keyboard access, and focus. Clarify data loading, empty states, and how recent posts interact with content filters during implementation.

## Grid width

Lower the default Max Column Width from 400px to 390px. Preserve existing user-selected values unless a migration is explicitly chosen. The default is `columnWidth: 400` in upstream `store.ts`; grid sizing uses it in `PostContainer.vue`.

</details>
