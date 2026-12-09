<details>
<summary>Clanker comment using OpenAI</summary>

# Fullscreen viewer

## Toolbar layout and icons

Toolbar is absolutely positioned over content. Info panel adds only a fixed 3.5rem side inset for vertical toolbar anchors. Horizontal anchors get no top or bottom clearance. Parent padding does not reflect toolbar height. This explains the reported overlap.

Reserve clearance in scrollable content for every anchor and orientation, including safe areas. Verify the last item can scroll clear of the toolbar. Test image sizing and pan/zoom separately; clearance changes transition geometry.

`md-gb-icon-button` defaults to small, with a 24px icon token. Icons are slotted Bootstrap SVGs, so verify their actual dimensions when setting a larger size. Selected buttons paint containers. Make container colors transparent for all relevant states while retaining visible focus.

## Heart state and color

Viewer binds `selected` to `isFavorited` on a `type="toggle"` Material component. The component also toggles its own selected state after click dispatch. Store updates and component updates can compete. Content/info toggles use the same pattern. Verify update ordering and rapid presses.

Local favorites update immediately. Account updates optimistically mutate state before the request, but failure throws without rollback. Viewer does not await or catch the operation. Test success, failure, rapid presses, navigation, and persistence separately.

Use tertiary roles for hearts and love indicators. Audit viewer, navigation, chips, menus, and suggestions. Some inherit text or tag colors. Keep contrast and transparent toolbar containers.

## Touch gestures

Pan/zoom attaches to the image. Its `onTouch` callback returns false to avoid blocking touch. No explicit viewer `touch-action` policy exists in app source. `mobile-noscroll` addresses overflow and pull-to-refresh, not pinch zoom. This strongly suggests a cause; verify on Android and iOS.

Scope gesture policy to image manipulation. Preserve image zoom, pan, tap navigation, info-panel scrolling, and accessibility zoom. `touch-action: manipulation` permits browser pinch zoom; `none` disables browser pan and zoom on that surface. See [MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/Reference/Properties/touch-action).

Sources: `patches/booruview/0049-Use-the-Material-toolbar-in-the-viewer.patch`, upstream `FullscreenView.vue`, `ContentTab.vue`, `composable.ts`, and `store.ts` at the pinned revision.

## Fine-pointer edge clicks

Clicking the left or right of the fullscreen viewer with a fine pointer should dismiss the viewer. Current hidden left/right regions navigate posts when `enableClickImageToChange` is enabled; image clicks can be forwarded to those regions. Replace or adapt that behavior for fine pointers without breaking touch gestures, pan/zoom, toolbar controls, or explicit previous/next actions. Test clicks versus drags and both settings states.

</details>
