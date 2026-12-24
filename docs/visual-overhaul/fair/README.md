# P2-B.5 Village fair games

The two games of the village fair (mela): the balloon adventure and the little shop. **Questions, answers,
voices, stars and saves are as before**, and so is what a finger does. The third game that used the market
place, the harakat factory of World 4, is part of P2-B.7 with the other games of its worlds.

![Balloon adventure: before and after](balloon.jpg)

![Little shop: before and after](shop.jpg)

![New models](models.jpg)

![Low and High](low_vs_high.jpg)

## Balloon adventure: a bright day over the fair

- A big striped balloon with a wicker basket, and the child's own hero in it. The basket swings when it flies.
- Below: a turning wheel, a merry-go-round with painted wooden horses, stalls, a striped tent, pinwheels, flags,
  a balloon seller, families walking.
- Letter balloons in seven colours, dealt anew every round: a colour is never a clue.
- The right one is tied to the basket with its string and stays there till the end; its letter shows once more,
  stars, the hero rejoices, Doel flies round. **Not the right one** only bobs away and comes back.

## Little shop: late afternoon at the child's own stall

- The hero stands behind a painted counter, under a striped awning, in front of shelves with drums, dolls, wooden
  horses, pinwheels, tops and presents. Strings of little lamps, the wheel turning far off, golden light.
- The customers are the people of the village (child, mother, elder, farmer, students ...). They walk up, greet,
  and ask for a letter.
- The right card hops into a jute bag, its letter shows over it. Handed over, the customer takes the bag, waves and
  carries it home. No money changes hands, as before.
- **Not the right card:** it wobbles and stays.

Only the wheel, the merry-go-round and the pinwheels move behind the letters, and slowly.

## How it is made

`tools/blender/village/places.py` (section "The fair"), `tools/blender/fair/things.py` (letter balloon), `fair_stage.gd`
and `shop_stage.gd` (what stands where), `tools/blender/places/plan.py` (painted land). Everything here is our own.
Editable files: `art_source/fair/work/`, `art_source/village/work/`.

## Cost (this PC only)

Old = before P2-B.2 (`c56c904`), new = this branch. Median of five runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Balloon | 79 → 92 | 20 → 33 | 1.18 → 1.40 | 1.56 → 1.90 | 0.32 → 0.34 | 22 → 38 | 8 → 8 |
| Little shop | 63 → 64 | 17 → 28 | 0.96 → 1.12 | 1.27 → 1.53 | 0.30 → 0.36 | 22 → 38 | 8 → 9 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Balloon | 98 → 95 | 81 → 70 | 1.44 → 1.64 | 1.90 → 2.17 | 0.54 → 0.67 | 65 → 82 | 9 → 10 |
| Little shop | 83 → 66 | 79 → 55 | 1.20 → 1.35 | 1.58 → 1.80 | 0.55 → 0.67 | 65 → 82 | 9 → 10 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Balloon | 98 → 95 | 81 → 70 | 1.45 → 1.64 | 1.90 → 2.19 | 0.54 → 0.67 | 65 → 82 | 9 → 10 |
| Little shop | 83 → 66 | 79 → 55 | 1.21 → 1.36 | 1.59 → 1.83 | 0.55 → 0.67 | 65 → 82 | 9 → 10 |

**Not measured on a phone.**

## Checked

- The whole suite, 40 parts: 39 passed at once. In the part with fishing, treasure and train one check about a hand
  slip while fishing failed once while the PC was also taking pictures; run alone it passed four times out of four.
- Played by the checks with drags, taps, slips, wrong and right answers.

Videos on the owner's PC: `art_source/p2b5_fair.mp4` (with the game's sound), `art_source/p2b5_before_after.mp4`.
