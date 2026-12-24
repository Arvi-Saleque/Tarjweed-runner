# P2-B.4 Alphabet train

The alphabet train at a real village railway halt. **Questions, answers, voices, stars and saves are as
before**, and so is what a finger does: drag the right carriage to the glowing hook (or tap it), push the
engine on (or tap it), pull the lever at the end (or tap it).

![Before and after](before_after.jpg)

![One round](steps.jpg)

![The engine and the new models](models.jpg)

![Low and High](low_vs_high.jpg)

## The train

- A green and red steam engine with brass bands. Its wheels turn as far as it rolls, and the side rods and
  main rods follow the cranks.
- Six carriages: two coaches, an open summer carriage, wagons with mangoes, flowers and clay pots. Which one
  carries which letter changes every round, so a carriage is never a clue.
- The right carriage is lifted over, set down on the rails, rolls up and couples with a clank and steam; its letter
  shows above it, the hero claps. The other letters step back so that the train can be seen.
- Whistle, steam at the cylinders, the signal's arm moves, the station master waves his flag, the child on the
  platform waves, smoke and chuffing. At the end the lever really moves, everybody waves and Doel flies along.
- **Not the right carriage:** it only rocks. Nothing is lost.

## The halt

Red-roofed station with ticket door, benches, clock (strokes, no figures), luggage, name board without
writing, water tower, signal, points and a side track that swings over to the main line; people waiting, a tea
seller, a farmer in the rice, homes and trees behind.

## How it is made

`tools/blender/train/train.py` (engine, wheels, rods), `tools/blender/village/places.py` (carriages and the halt's
things), `train_stage.gd` (what stands where), `tools/audio/train_sounds.py` (whistle, chuff, clank and steam, made
from tones and noise, no recording and no music). Editable files: `art_source/train/work/`.

## Cost (this PC only)

Old = before P2-B.2 (`c56c904`), new = this branch. Median of five runs each, in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Train | 58 → 121 | 21 → 51 | 0.99 → 1.47 | 1.30 → 1.95 | 0.28 → 0.39 | 22 → 38 | 8 → 10 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Train | 73 → 124 | 88 → 94 | 1.22 → 1.73 | 1.60 → 2.28 | 0.57 → 0.77 | 65 → 82 | 9 → 12 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Train | 73 → 124 | 88 → 94 | 1.20 → 1.70 | 1.60 → 2.21 | 0.59 → 0.77 | 65 → 82 | 9 → 12 |

About 0.5 ms more per frame, now like the other places: the old halt was nearly empty. **Not measured on a phone.**

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks.
- Played by the checks with drags, taps, slips, wrong and right answers.

Videos on the owner's PC: `art_source/p2b4_train.mp4` (with the game's sound), `art_source/p2b4_before_after.mp4`.
