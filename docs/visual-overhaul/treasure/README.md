# P2-B.3 Treasure hunt

The treasure hunt in a forgotten village garden. **Questions, answers, voices, stars and saves are as
before**, and so is what a finger does: carry the spade to a heap (or tap a letter), rub the earth away
(or tap it), bring the key to the chest (or tap it).

![Before and after](before_after.jpg)

![Finding it](steps.jpg)

![New models](models.jpg)

![Low and High](low_vs_high.jpg)

## The hunt

1. The hero carries a real spade, looks where the child's finger takes it, and runs over.
2. The hero kneels and digs. With every rub the spade goes in, clods and little stones fly, dust
   rises, the heap sinks, the hole grows and the chest pushes up.
3. The key turns, the lid swings open on its hinge, warm light pours out, golden stars fall, a gem
   rises **with its letter above it**. The hero rejoices, Doel flies once round.
4. The gem flies to its cross on the map. From the key to the next question this takes 3.3 seconds
   (before: 2.8).

**Not the right heap:** a few puffs of dust, the hero thinks for a moment, the letter is said again.
Nothing is lost. There are no coins, no counting up and no luck: the chest always opens and always
holds one gem.

## The garden

- An old brick gate with terracotta bands and creepers, broken walls and pillars, a little cave with a
  lantern, a path of planks, clay pots, bamboo fences, flowers, palms, a gardener behind the gate.
  Always morning, nothing dark, nobody frightening.
- The treasure map shows the garden's sights: gate, palm, cave, water, compass.
- The letters are larger and stand over the heaps; the child no longer stands in front of one.
- Doel sits on a bamboo post.

## How it is made

`tools/blender/village/places.py` (ruins, planks, lantern, pots, digging places), `tools/blender/treasure/things.py`
(chest, key, spade, jewels, light), `tools/blender/places/` (one meadow for all such places, and
`plan.py`, which reads what stands where from `treasure_stage.gd` and paints paths and soft shadows).
The shared part of the pond moved to `place_stage.gd` and `place_activity.gd`, so the next places are
short. Editable files: `art_source/treasure/work/`, `art_source/village/work/`.

## Cost (this PC only)

Old = before P2-B.2 (`c56c904`), new = this branch. Median of five runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Treasure | 120 → 102 | 38 → 39 | 1.50 → 1.68 | 1.99 → 2.21 | 0.36 → 0.39 | 36 → 39 | 8 → 9 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Treasure | 169 → 103 | 109 → 60 | 1.76 → 1.89 | 2.31 → 2.47 | 0.73 → 0.73 | 79 → 82 | 9 → 10 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Treasure | 169 → 103 | 109 → 60 | 1.78 → 1.90 | 2.33 → 2.46 | 0.73 → 0.73 | 79 → 82 | 9 → 10 |

Sun shadows are off (they are painted on the land). **Not measured on a phone.**

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks.
- Played by the checks with drags, taps, slips, wrong and right answers, in five letter worlds.

Videos on the owner's PC: `art_source/p2b3_treasure.mp4` (with the game's sound), `art_source/p2b3_before_after.mp4`.
