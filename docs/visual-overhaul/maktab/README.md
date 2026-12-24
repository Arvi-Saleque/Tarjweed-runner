# P2-B.1 The maktab

The room where every lesson begins, new from the floor up. **Lessons, questions, voices, saves and
buttons are as before**; only what stands behind them changed. The other places of P2-B
wait for the owner's review.

![Before and after](before_after.jpg)

![Rendered in Blender](renders.jpg)

![The class](class.jpg)

![All six games of the maktab](games.jpg)

![Your own hero, all six outfits](six_outfits.jpg)

![Low and High](low_vs_high.jpg)

## What is there

- **Room:** cream walls, arched windows with coloured glass, glazed tiles, carved walnut, beamed ceiling, a
  big green board under an arch, eight-point-star carpet and prayer-row runners, bookcases, chests, globe, plants, brass lanterns.
- **Morning:** the sun falls through the left windows onto the carpet. Curtains sway, two fans turn slowly, and the
  village (homes, mango, bananas, palms) lies outside.
- **The class:** the imam teaches with his hands; four pupils read with a finger on the line, say it aloud, look up and nod.
  The child's **own hero** sits in front in the chosen clothes and colour, reads and turns a page.
- **Doel** sits on her own wooden perch, never on a book, and speaks from there. When it is quiet she flies to the window or to the carpet beside the hero.
  Only one Doel is ever on the screen.
- **The way in:** the camera comes from the hero's open book back to the whole class (2.8 s the first time, 1.3 s after that).
  A tap skips it. During the lesson the camera stands still.
- **The carpet steps back** while a child answers: its pattern is about half as strong behind the games' buttons.
- **No writing** in the patterns and books: no made-up Arabic. The only letters are the lesson's own cards.

Where it shows: the start of every mission (World 2's start used to have a flat drawing behind it) and the games
নুকতা বসাও, অক্ষর জোড়া, আজ তুমি শিক্ষক, দোয়েলের ভুল ধরো, দোয়েলের ভুল হরকত, নিজে পড়ো. In নুকতা বসাও the hint at
the bottom got a dark band, so that it can be read on the carpet.

## How it is made

- `tools/blender/maktab/atlas.py` draws the patterns from their geometry into one picture (`T_Maktab.png`).
- `room.py` builds the room and places the downloaded furniture. Cycles then works out sun, sky and shadows, `light.py` makes
  `L_Maktab.png` of that. So the whole room is **one draw call and no lights**, on every level.
- `people/maktab_moves.py`: sitting cross-legged, reading, saying, listening, teaching. The clothes lie in the lap
  (a second model for the five people and for each of the six outfits), because a skirt sewn for standing tears when its wearer sits.
- `scripts/learning/stage/maktab_stage.gd` puts it together. `tests/maktab_shots.tscn` photographs or films every maktab screen.

Rebuild: `atlas.py`, `room.py -- export light`, `light.py`; `build_people.py -- maktab_imam maktab_boy maktab_boy_b
maktab_girl maktab_girl_b export rigs`, `pack_animals.gd`; `build_maktab_kids.py -- all clips`.

| | Low | Medium | High |
|---|---|---|---|
| Room, light, curtains, fans, class, hero, Doel | yes | yes | yes |
| People | light models | full | full |
| Sunbeams in the air | no | yes | yes |
| Glow, smooth edges | no | yes | yes |
| 3D picture | half size | full | full |

## Search and licenses

37 searches on Poly Pizza, and Sketchfab, itch.io and CGTrader through web search. No free, commercially usable
mosque interior or rehal was found that fits a phone (the Islamic sets are paid), so architecture, carpets and rehals come from our own
village workshop, the furniture from ten downloaded models: eight CC0, two CC BY 3.0. The list with links is in `CREDITS.md`.

## Cost (this PC only)

Old = P1-D.3 with the vehicles (`a82677c`), new = this branch. Median of five runs each, old and new in turn, 1600x900, no frame limit.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Lesson's start | 151 → 158 | 25 → 58 | 1.68 → 1.76 | 2.12 → 2.24 | 0.63 → 0.63 | 38 → 41 | 7 → 9 |
| Teacher game | 37 → 48 | 10 → 46 | 0.76 → 0.92 | 0.99 → 1.27 | 0.25 → 0.34 | 39 → 43 | 7 → 9 |
| Dots game | 43 → 55 | 10 → 46 | 0.88 → 1.08 | 1.11 → 1.46 | 0.27 → 0.31 | 43 → 47 | 7 → 9 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Lesson's start | 162 → 158 | 73 → 76 | 1.94 → 1.89 | 2.38 → 2.44 | 0.84 → 0.88 | 100 → 103 | 8 → 12 |
| Teacher game | 44 → 49 | 48 → 63 | 0.97 → 1.08 | 1.31 → 1.46 | 0.53 → 0.63 | 82 → 86 | 7 → 12 |
| Dots game | 50 → 56 | 49 → 63 | 1.09 → 1.24 | 1.43 → 1.61 | 0.54 → 0.64 | 86 → 90 | 7 → 12 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB | Buffers MB |
|---|---|---|---|---|---|---|---|
| Lesson's start | 162 → 158 | 73 → 76 | 1.97 → 1.90 | 2.45 → 2.40 | 0.84 → 0.88 | 100 → 103 | 8 → 10 |
| Teacher game | 44 → 49 | 48 → 63 | 0.97 → 1.09 | 1.30 → 1.48 | 0.53 → 0.63 | 82 → 86 | 7 → 10 |
| Dots game | 50 → 56 | 49 → 63 | 1.09 → 1.23 | 1.41 → 1.63 | 0.54 → 0.64 | 86 → 90 | 7 → 10 |

The games take 0.1 to 0.2 ms more per frame, the lesson's start about the same as before. Low draws
46,000 to 58,000 triangles instead of 10,000 to 25,000; Home on Low draws about 95,000. Added to the game: about 3.8 MB before packaging.
**Not measured on a phone.** 30 FPS on a low-end Android phone stays a target, not a result.

## Checked

- The whole suite: 40 of 40 parts, 0 failed checks.
- New in `script_check`: everybody has a seat, the hero sits and reads in all six outfits, the way in ends in the lesson's view and calls the lesson once.
- By hand: a tap skips the way in, closing the screen during it leaves nothing behind, Doel's first tour still works.

Videos on the owner's PC: `art_source/p2b1_maktab.mp4`, `art_source/p2b1_before_after.mp4`.
