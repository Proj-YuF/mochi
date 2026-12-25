# Viewer

## Purpose

Fullscreen media viewer. The restyle preserves upstream
interactions; the interaction model follows the Astryx
Lightbox.

## Anatomy

- Viewer overlay, required.
- Media, image or video, required.
- Close, previous, and next buttons.
- Toolbar with native controls and blur.
- Source thumbnail for the shared-element transition.

## MUSTs

- Preserve upstream interactions: native toolbar controls,
  keyboard navigation, media gestures, favorites, opening
  transitions.
- Buttons and swipe navigate; no tap-left/right navigation.
  Zoomed edge drag hands off to the gallery. The
  shared-element transition hides the source thumbnail.
  Dismissal returns to the currently displayed post's
  thumbnail if onscreen, otherwise to void.
- Toolbar blur MUST NOT be disabled while movement is
  happening.
- Video swipe and swipe-down are allowed. Video autoplay
  and mute follow user preferences; looping and the
  high-quality setting are kept.
- Interacting with native video UI (seeking, volume,
  fullscreen) MUST NOT trigger viewer swipe actions. Phase
  2 viewer fix.
- Video behaviour detail follows the Astryx web reference
  implementation, investigated at the viewer checkpoint.
- Touch-scroll momentum, edge resistance, and edge return
  follow the Flutter/Astryx constants, copied at the viewer
  checkpoint and tuned on a real phone. No iOS parity claim
  without real-device comparison.
- Media fallback: optimized media URLs can be generated
  before the optimized files exist and return errors for
  recent posts. The fallback chain MUST include the
  original lowres and full URLs after the optimized
  variants, in the grid and the viewer, so recent posts
  render instead of blank tiles.

## Best practices

- Do keep native video controls working without gesture
  conflicts.
- Do not disable toolbar blur during movement.
- Do not claim iOS parity without a real-device comparison.

## Acceptance

- Swipe, buttons, keyboard, zoom, and edge handoff all work
  on a real phone and tablet.
- Seeking a video does not change the post.
- Toolbar blur stays during movement.
- A recent post whose optimized media is missing still
  renders from the original URL.
Maintainer note 2026-12-24: swipe-down dismiss MUST be
adjustable while entry animation is still running, gesture
interrupts and takes over animation, no waiting for settle.
