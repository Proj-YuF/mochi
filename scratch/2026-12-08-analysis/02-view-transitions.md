<details>
<summary>Clanker comment using OpenAI</summary>

# View transitions

## Input blocking

Transition overlays intercept pointer input. `::view-transition { pointer-events: none; }` can expose nonparticipating content beneath them. Captured elements themselves do not receive hit tests during animation. The rule cannot make a captured button interactive at its animated position.

Post opening scopes the transition to `.app`, still a broad area. Narrow scopes or live transform/opacity transitions can preserve more interactivity. Element-scoped transitions have limited browser support; current helper falls back to immediate updates. Test rapid input and interrupted transitions.

References: [CSS View Transitions specification](https://www.w3.org/TR/css-view-transitions-1/), [Chrome scoped transitions](https://developer.chrome.com/docs/css-ui/view-transitions/element-scoped-view-transitions).

## Post opening

The requested shared-element approach is already present:

1. Name clicked thumbnail `opened-post`.
2. Start a transition on `.app`.
3. Clear source name, open viewer, and name the fullscreen image through `.opening-post` CSS.
4. Decode destination with an 80ms timeout. Missing `src`, failure, or timeout skips animation.
5. Remove transition class on completion.

Video, unloaded thumbnails, reduced motion, and unsupported scoped transitions also open immediately. The image group already uses spatial slow: 650ms and `cubic-bezier(0.39, 1.29, 0.35, 0.98)`. Old/new snapshot timing is not explicitly set alongside the group. Verify computed timing.

Jitter hypotheses: destination switches from preview to full image; pan/zoom initializes on mount; source and destination boxes or crops differ; no explicit snapshot sizing, clipping, or `object-fit` rules. The progressive image uses `object-fit: fill`. These causes require runtime proof.

Measure source and destination bounds, crop, decode, source changes, pan/zoom transforms, and transition promises. Test cold and cached images, portrait and landscape, pan/zoom on and off. [Jake Archibald's aspect-ratio analysis](https://jakearchibald.com/2024/view-transitions-handling-aspect-ratio-changes/) explains snapshot sizing and clipping tradeoffs. Do not apply `height: 100%` blindly: it can stretch content.

## Tab panels

Main search/recent/saved/news tabs only change `currentTab`; no animation. Footer about/help/settings/account uses scoped transitions with vertical keyframes for both switching and opening/closing. Unsupported scoped transitions update instantly.

Use direction-aware horizontal movement based on tab order. Treat footer open/close separately. Preserve `KeepAlive` state, scroll, and focus. Test rapid switching and reduced motion. Main buttons lack tab semantics; footer uses `aria-pressed` buttons. Review keyboard behavior with the animation.

Reference: [Modern Web Guidance: directional navigation transitions](https://developer.chrome.com/docs/modern-web-guidance/guides/ui-behaviors/directional-navigation-transitions).

Sources: patches `0043`, `0045`, `0048`, and `0053` under `patches/booruview/`.

## Motion quality

Fix the poor animations across the interface, not only the listed transitions. Audit existing motion, prioritize visible defects, and test interruption, timing, clipping, geometry, and reduced-motion behavior. Keep each correction tied to an observed problem.

</details>
