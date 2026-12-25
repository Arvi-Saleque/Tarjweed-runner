# P2-B.6 My Village

> Replaced by the village one walks through: [village-walk](../village-walk/README.md). The models below are still used; the
> meadow, `village_land.gd`, `village_shots` and `village_poke_check` are gone.

The child's own village as a small living world. **What was earned, what was placed and where, the rewards of the
missions and every control are as before; no save is changed** (the setting `my_village` keeps its form, and the
old 2D coordinates map to the same places on the ground).

![Before and after](before_after.jpg)

![Evening, night and rain](times.jpg)

![New things](models.jpg)

![Low and High](low_vs_high.jpg)

## What the missions bring

Everything that was put together from boxes and balls is now a real model: the treasure pot (jewels, no coins), lane
lamps, the string of stars, the mysterious door that swings open, the tower of light, the hill of tanween with its two lamps,
three flowers, three swings, three bells, drums, flags, tall bamboos with pinwheels, kites with tails on one string,
the friendship gate, school boards, the word sign, the book table, the islet with its palm. The Arabic on boards and signs
is the same text as before.

The little train is the one of the alphabet train: turning wheels, smoke, real rails.

When a mission has just brought something, the village shows it once: stars over it, and it does its thing.

## What the child places

- New: hand pump with pitcher, clay pots, flower garden in a bamboo bed, tea bushes, lantern post, bird house, firefly jar,
  tiger cub, letter board, lotus pond with reeds and stones.
- With a mouse a soft green ring shows beforehand where the chosen thing would stand.
- A new thing grows out of the ground, stays under the finger until it lets go (so it can still be moved), then comes down with
  a little give, dust and stars.
- A touched thing gets a golden ring; carried, it swings a little behind the finger; over the basket the ring turns red and
  the thing gets small.

## The land

One painted meadow with the lane, yards and paths; reeds round the pond; clear colours by day, golden evening, moonlit
night, rain. The camera stands a little higher, so the front is no longer cut off.

## Cost (this PC only)

Old = before P2-B.2 (`c56c904`), new = this branch, ten missions done. Median of five runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| My Village | 174 → 168 | 66 → 79 | 1.97 → 2.05 | 2.52 → 2.64 | 0.71 → 0.70 | 36 → 37 | 15 → 11 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| My Village | 231 → 224 | 287 → 324 | 2.37 → 2.47 | 2.97 → 3.01 | 1.02 → 1.04 | 61 → 62 | 14 → 15 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| My Village | 231 → 224 | 287 → 324 | 2.40 → 2.45 | 3.00 → 3.00 | 1.02 → 1.04 | 61 → 62 | 16 → 15 |

**Not measured on a phone.**

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks (save space round trip, every piece has a model, dragging saves, times of day).
- `tests/village_shots.tscn` shows the full village, every piece in rows, or a child's visit as a film.

How it is made: `tools/blender/village/places.py` (section "My Village"), `village_land.gd` and `tools/blender/places/plan.py` (land).
Everything here is our own. Videos on the owner's PC: `art_source/p2b6_my_village.mp4` (with the game's sound),
`art_source/p2b6_before_after.mp4`.
