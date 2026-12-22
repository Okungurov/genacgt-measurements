# Motion in a macOS Live Activity (2026-12-22)

**Status:** Go — in GenACGT's main (4fc3739, 2e7acf4, ccc9efa)

## Goal
The Dock icon's flowing DNA strand in the Live Activity too, in the menu bar's pill and in the open card.

## Hypothesis
A Live Activity runs no clock, so a strand that never stops would have to be glides between the app's updates.

## Setup
M5 Pro, macOS 27.3. A small probe app with GenACGT's own widget extension; the menu bar recorded with `screencapture -v`,
the frames laid out side by side. Processor time by `top`, against the same Mac with no activity.

## Numbers
| what | seen in the menu bar |
|---|---|
| updates once a second, each a glide | works; the strand never stops |
| overlapping glides | they add up: `timingCurve(0.48, 0, 0.52, 1)` over 2 s, one a second, is one even speed within 5% |
| a glide longer than 2 s | cut off at 2 s |
| a fade by the view's own opacity | takes the whole glide; a fade by place (a mask) is right |
| `.blendMode(.sourceAtop)` and `.destinationOut` in a `.compositingGroup()` | work |
| a delay per letter (`.spring.delay(i × 0.09)`) | works: a word rolls in letter by letter, about 1 s |
| a band of light moved across a word | not seen in either of two forms, cause not found; a wave of letters instead works |
| a view per base in a bar (hundreds) | the archive cannot be read back, the pill is black; two gradients with hard stops work |
| `GeometryReader` | handed a NaN width, the extension crashed; a `Layout` works |

Cost while it flows, in % of one core over the baseline: WindowServer 53, the widget renderer 34, the extension 17; together
**about 0.85 of a core** net. Near zero at rest. Measured for the pill and the earlier, shorter strand in the card; not
measured again for the strand over the card's whole height.

## Verdict
Go, with a rest rule: after 3 minutes without key or mouse, with the display asleep, with Reduce Motion, when paused or when
waiting for the network, the app updates every 15 s and the strand stands.

## Do not retry because
- One long animation in place of updates: macOS cuts it at 2 s.
- A view per base: the archive fails.

## Next
The cost again with the card open, if a build is seen to lose time to it.
