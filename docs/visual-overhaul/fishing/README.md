# P2-B.2 Fishing

The fishing game in a real village pond, and a catch that feels like one. **Questions,
answers, timing, voices, stars and saves are as before**, and so is what a finger does:
row (or tap a fish), then pull the rod (or tap it).

![Before and after](before_after.jpg)

![The catch](catch.jpg)

![Five fish of Bangladesh](fish.jpg)

![Low and High](low_vs_high.jpg)

## The moment of the catch

1. The right fish turns to the hook, nibbles twice, the float bobs, then goes under; the rod bends.
2. The child pulls: the rod springs back, the water bursts, the fish leaps with drops flying.
3. It lands in the child's hands. The child laughs, holds it up high **with its letter above it**,
   the boat rocks, golden petals fall, Doel flies once round with beating wings. The camera leans in and back.
4. The fish goes into the basket, where it stays to be seen.

From the pull to the next question this takes 3.0 seconds (before: 1.5).

**Not the right one:** the fish sniffs, shakes its head, swims off and comes back after a while.
The child thinks for a moment, the line comes up, the letter is said again. Nothing is lost.

## The pond

- Rui, katla, koi, tilapia and shing swim **under** clear water. Tails, fins and turns are bent in the shader, so there are no skeletons.
  Which fish carries which letter changes every round: a fish is never a clue.
- Ragged shore, brick ghat, bamboo platform, lift net (bhesal), fish traps (polo), baskets, lotus, water lilies, hyacinth, reeds.
- A fisherman throws his net, an elder and a child sit on the ghat, egrets, ducks, dragonflies, butterflies.
- The water mirrors the far bank. The camera stands still while playing, so one small picture taken beforehand is enough, on every phone.
- Doel sits on a bamboo post; when she points at an answer she flies there as before.
- The letters are larger, little bubbles tie each to its fish, and the boat goes back to its place after every round so that no letter hangs over the child.

## Also here: two wishes for the maktab

- Doel sits on a wooden stand, never on a book.
- The carpets step back while a child answers, so the buttons stand out.

## How it is made

`tools/blender/fishing/`: `fish.py` (fish), `things.py` (land, water, rod, float, lotus, dragonfly), `plan.py` (the map with
paths, wet sand and soft shadows). What stands where is written once, in `pond_stage.gd`. After a change there run `plan.py`,
`things.py` and `tests/pond_mirror.tscn`. Editable files: `art_source/fishing/work/`.

## Cost (this PC only)

Old = after P2-B.1 (`c56c904`), new = this branch. Median of five runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Fishing | 91 → 115 | 23 → 50 | 1.52 → 1.82 | 2.00 → 2.29 | 0.38 → 0.43 | 35 → 40 | 8 → 9 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Fishing | 119 → 118 | 95 → 85 | 1.79 → 2.12 | 2.25 → 2.64 | 0.76 → 0.79 | 79 → 83 | 9 → 11 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Fishing | 119 → 118 | 95 → 85 | 1.81 → 2.08 | 2.29 → 2.59 | 0.75 → 0.79 | 79 → 83 | 11 → 11 |

About 0.3 ms more per frame. Sun shadows are off (they are painted on the land), all drops are one draw, all rings another.
**Not measured on a phone.**

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks.
- Played by the checks with drags, taps, slips, wrong and right answers, in five letter worlds.

Videos on the owner's PC: `art_source/p2b2_fishing.mp4` (with the game's sound), `art_source/p2b2_before_after.mp4`.
