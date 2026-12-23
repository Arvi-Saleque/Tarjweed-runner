# P1-A: environment performance

Goal: a smooth game on phones with 2 GB RAM, before any new environment
model is made. Same picture, less work. No gameplay, curriculum, audio or
save change.

## What cost the time (measured first)

| Found | Where | Cost |
|---|---|---|
| Pages were drawn over a home screen and a map that kept drawing under them | every lesson and every mini-game inside a mission | fishing in a mission: 1,179 draw calls on Low; fishing alone: 130 |
| Every still tree, bush and tuft was its own draw call, and again up to four times for the sun's shadow | home, My Village, activity stages | My Village on Medium: 446 of 770 draws were shadows |
| Each road chunk drew its own copies of the same palms, grass, field ridges and road pieces | all runs and rides | run on Medium: 768 draws |
| A warning was written for every kit model name in every new chunk | car and boat | a 25 to 45 ms stutter every two seconds on a fast PC |
| Round buttons made of 10 to 27 circles, one draw each | map, home | map: 484 draws, all 2D |
| Road photo textures without mipmaps and compression, also loaded where they never show | run | see the memory table |

The characters were not the problem (4 to 8 % of the triangles).

## What changed

- **Nothing is drawn under a page** (`home_hub.gd`, `mission_screen.gd`,
  `Stage3D.freeze()`). The home and the map come back when the page closes.
- **`static_batch.gd`** joins the still things of a stage into one mesh per
  look (vertex colours, plain colours, swaying plants). Whatever a script
  keeps in a variable stays free to move. Stage shadows use one map, not
  four: the camera stands still over a small place.
- **`world_batch.gd`**: one MultiMesh per kind for the whole road ahead.
  Chunks hand over their copies; copies behind the camera or beyond the
  view range leave the list. Placement uses the same random order, so every
  tree stands where it stood.
- **`coin_batch.gd`**: all coins in one draw call; each still spins and flies.
- Fireflies and letter cards: small parts joined. Their glow trails end at 45 m.
- **`SoftDraw.Paint`** draws a round button's shapes in one call.
- Tufts and flowers cast shadows only on High, bushes from Medium up.
- Road textures: compressed, with mipmaps, loaded only on Low (Medium and
  High paint the road and never used them).

## Graphics levels

| | Low | Medium | High |
|---|---|---|---|
| Aim | steady 30 FPS on 2 GB phones | looks and speed | best light and density |
| 3D size | 0.75 on runs, half on stages | full | full |
| Sun shadow | hero, coins, vehicles on runs; none on stages | + bushes; stages have it | + tufts, flowers, soft |
| View distance | 70 m | 100 m | 120 m |
| Glow on runs, wind extras | off | wind and water | all |

The interface and the Arabic letters are drawn at the screen's own
resolution on every level: only the 3D picture is scaled.

## Before and after (desktop)

Measured with `tests/perf_profile.tscn` on the owner's PC (RTX 3060 Ti,
Compatibility renderer, 1600x900, vsync off, fixed 60 steps per second), one
run at a time. "Before" is `main` after PR #61. Both use the same random
seed, frame and camera, so they show the same place. Frame, CPU and GPU time
are averages of 240 frames. Run to run they move by about 0.1 to 0.3 ms, so
smaller differences mean nothing. "Longest frame" is the worst single frame
of those 240: the stutter a child feels.

#### Low

| Scene | Draw calls | Frame ms | CPU ms | GPU ms | Longest frame ms | Opening ms | Triangles (k) |
|---|---|---|---|---|---|---|---|
| Living village home | 310 → 151 (-51%) | 2.6 → 1.6 (-39%) | 1.2 → 0.7 (-36%) | 0.79 → 0.62 (-22%) | 3 → 3 (-24%) | 1549 → 935 (-40%) | 91 → 92 (+1%) |
| Map alone | 484 → 134 (-72%) | 3.2 → 1.4 (-57%) | 1.6 → 0.5 (-70%) | 0.36 → 0.12 (-67%) | 6 → 2 (-71%) | 573 → 130 (-77%) | 22 → 30 (+37%) |
| My Village | 324 → 150 (-54%) | 1.9 → 1.8 (-6%) | 0.9 → 0.8 (-14%) | 0.60 → 0.58 (-3%) | 3 → 4 (+44%) | 69 → 75 (+9%) | 57 → 58 (+2%) |
| Fishing | 130 → 80 (-38%) | 1.5 → 1.3 (-12%) | 0.6 → 0.5 (-12%) | 0.33 → 0.32 (-3%) | 2 → 2 (-21%) | 121 → 132 (+9%) | 27 → 29 (+10%) |
| Treasure | 149 → 113 (-24%) | 1.5 → 1.4 (-11%) | 0.6 → 0.6 (-8%) | 0.37 → 0.35 (-5%) | 2 → 2 (-23%) | 108 → 79 (-27%) | 38 → 40 (+8%) |
| Train | 95 → 51 (-46%) | 1.0 → 0.9 (-15%) | 0.4 → 0.4 (-16%) | 0.32 → 0.28 (-12%) | 2 → 1 (-11%) | 59 → 45 (-24%) | 17 → 21 (+22%) |
| Run | 507 → 195 (-62%) | 3.3 → 2.5 (-24%) | 1.9 → 1.3 (-34%) | 0.90 → 0.66 (-27%) | 7 → 6 (-15%) | 1607 → 754 (-53%) | 118 → 67 (-43%) |
| Bicycle | 391 → 222 (-43%) | 3.0 → 2.5 (-18%) | 1.6 → 1.2 (-23%) | 0.89 → 0.69 (-22%) | 5 → 5 (-2%) | 129 → 38 (-71%) | 68 → 79 (+17%) |
| Car | 407 → 209 (-49%) | 3.4 → 2.5 (-27%) | 1.8 → 1.3 (-27%) | 0.84 → 0.73 (-13%) | 51 → 25 (-52%) | 155 → 49 (-68%) | 78 → 95 (+22%) |
| Boat | 328 → 202 (-38%) | 3.3 → 2.6 (-22%) | 1.6 → 1.3 (-21%) | 0.64 → 0.81 (+27%) | 35 → 6 (-83%) | 126 → 34 (-73%) | 53 → 69 (+30%) |
| Airplane | 421 → 168 (-60%) | 2.8 → 2.0 (-28%) | 1.7 → 1.1 (-36%) | 0.82 → 0.63 (-23%) | 5 → 4 (-24%) | 143 → 37 (-74%) | 115 → 60 (-48%) |
| Map opened from home | 804 → 135 (-83%) | 5.8 → 1.5 (-75%) | 2.8 → 0.5 (-82%) | 2.70 → 0.19 (-93%) | 7 → 2 (-72%) | 298 → 101 (-66%) | 113 → 30 (-74%) |
| Mission opened from home | 1047 → 145 (-86%) | 7.9 → 2.2 (-72%) | 3.9 → 0.8 (-80%) | 4.22 → 0.70 (-83%) | 9 → 3 (-66%) | 49 → 34 (-31%) | 131 → 19 (-86%) |
| Fishing inside a mission | 1179 → 96 (-92%) | 9.5 → 2.4 (-75%) | 4.5 → 0.8 (-83%) | 4.92 → 0.69 (-86%) | 10 → 4 (-60%) | 34 → 32 (-6%) | 158 → 34 (-78%) |

#### Medium

| Scene | Draw calls | Frame ms | CPU ms | GPU ms | Longest frame ms | Opening ms | Triangles (k) |
|---|---|---|---|---|---|---|---|
| Living village home | 460 → 175 (-62%) | 2.8 → 1.8 (-37%) | 1.4 → 0.9 (-35%) | 1.03 → 0.94 (-9%) | 4 → 3 (-29%) | 1093 → 906 (-17%) | 154 → 126 (-19%) |
| Map alone | 484 → 134 (-72%) | 2.9 → 1.4 (-50%) | 1.4 → 0.5 (-65%) | 0.14 → 0.11 (-21%) | 4 → 3 (-27%) | 327 → 128 (-61%) | 22 → 30 (+37%) |
| My Village | 770 → 197 (-74%) | 2.4 → 2.0 (-17%) | 1.4 → 1.0 (-28%) | 1.02 → 0.93 (-9%) | 3 → 3 (-9%) | 70 → 84 (+20%) | 183 → 127 (-30%) |
| Fishing | 288 → 98 (-66%) | 1.9 → 1.5 (-18%) | 0.9 → 0.7 (-24%) | 0.73 → 0.69 (-5%) | 2 → 2 (-15%) | 122 → 138 (+13%) | 90 → 59 (-34%) |
| Treasure | 308 → 157 (-49%) | 1.9 → 1.6 (-15%) | 1.0 → 0.8 (-19%) | 0.68 → 0.64 (-6%) | 3 → 2 (-13%) | 79 → 80 (+1%) | 122 → 82 (-33%) |
| Train | 215 → 58 (-73%) | 1.3 → 1.1 (-20%) | 0.7 → 0.5 (-27%) | 0.56 → 0.50 (-11%) | 2 → 2 (-13%) | 49 → 47 (-4%) | 46 → 37 (-21%) |
| Run | 768 → 250 (-67%) | 4.7 → 3.0 (-35%) | 2.7 → 1.5 (-44%) | 1.18 → 0.90 (-24%) | 12 → 10 (-18%) | 1027 → 803 (-22%) | 214 → 122 (-43%) |
| Bicycle | 429 → 231 (-46%) | 3.5 → 2.5 (-26%) | 1.9 → 1.3 (-34%) | 0.96 → 0.81 (-16%) | 6 → 6 (+0%) | 129 → 34 (-74%) | 97 → 108 (+12%) |
| Car | 561 → 242 (-57%) | 4.1 → 2.8 (-33%) | 2.3 → 1.4 (-39%) | 0.85 → 0.82 (-4%) | 43 → 7 (-84%) | 146 → 47 (-68%) | 130 → 145 (+11%) |
| Boat | 395 → 233 (-41%) | 3.6 → 3.0 (-18%) | 1.9 → 1.5 (-22%) | 0.84 → 0.90 (+7%) | 34 → 7 (-78%) | 142 → 43 (-70%) | 94 → 111 (+18%) |
| Airplane | 642 → 239 (-63%) | 3.8 → 2.5 (-35%) | 2.4 → 1.4 (-43%) | 1.03 → 0.70 (-32%) | 6 → 6 (-3%) | 135 → 34 (-75%) | 180 → 103 (-43%) |
| Map opened from home | 954 → 135 (-86%) | 6.7 → 1.5 (-78%) | 3.4 → 0.5 (-86%) | 2.85 → 0.17 (-94%) | 8 → 2 (-75%) | 301 → 101 (-66%) | 176 → 30 (-83%) |
| Mission opened from home | 1284 → 154 (-88%) | 9.4 → 2.4 (-74%) | 4.8 → 0.9 (-81%) | 4.06 → 0.86 (-79%) | 18 → 3 (-83%) | 39 → 31 (-21%) | 218 → 29 (-87%) |
| Fishing inside a mission | 1574 → 123 (-92%) | 11.1 → 2.8 (-75%) | 5.8 → 1.2 (-80%) | 5.29 → 1.42 (-73%) | 12 → 4 (-71%) | 36 → 33 (-8%) | 307 → 74 (-76%) |

#### High

| Scene | Draw calls | Frame ms | CPU ms | GPU ms | Longest frame ms | Opening ms | Triangles (k) |
|---|---|---|---|---|---|---|---|
| Living village home | 460 → 175 (-62%) | 2.8 → 1.7 (-38%) | 1.4 → 0.9 (-37%) | 1.04 → 0.93 (-11%) | 4 → 2 (-40%) | 1075 → 919 (-15%) | 154 → 126 (-19%) |
| Map alone | 484 → 134 (-72%) | 3.0 → 1.4 (-52%) | 1.4 → 0.5 (-66%) | 0.14 → 0.11 (-21%) | 5 → 2 (-60%) | 333 → 128 (-62%) | 22 → 30 (+37%) |
| My Village | 770 → 197 (-74%) | 2.4 → 2.0 (-19%) | 1.4 → 1.0 (-30%) | 1.00 → 0.93 (-7%) | 3 → 3 (-14%) | 67 → 80 (+19%) | 183 → 127 (-30%) |
| Fishing | 288 → 98 (-66%) | 1.8 → 1.5 (-19%) | 0.9 → 0.7 (-24%) | 0.73 → 0.69 (-5%) | 2 → 2 (-10%) | 125 → 133 (+6%) | 90 → 59 (-34%) |
| Treasure | 308 → 157 (-49%) | 1.9 → 1.6 (-15%) | 1.0 → 0.8 (-20%) | 0.68 → 0.64 (-6%) | 3 → 2 (-5%) | 76 → 78 (+3%) | 122 → 82 (-33%) |
| Train | 215 → 58 (-73%) | 1.4 → 1.1 (-22%) | 0.7 → 0.5 (-30%) | 0.55 → 0.50 (-9%) | 2 → 2 (-11%) | 49 → 46 (-6%) | 46 → 37 (-21%) |
| Run | 870 → 307 (-65%) | 4.7 → 3.5 (-26%) | 3.0 → 1.9 (-35%) | 1.62 → 1.43 (-12%) | 29 → 27 (-7%) | 1092 → 808 (-26%) | 362 → 316 (-13%) |
| Bicycle | 489 → 245 (-50%) | 3.2 → 2.7 (-17%) | 1.9 → 1.4 (-28%) | 0.89 → 0.86 (-3%) | 7 → 6 (-4%) | 177 → 35 (-80%) | 190 → 232 (+22%) |
| Car | 754 → 297 (-61%) | 4.3 → 3.0 (-31%) | 2.6 → 1.6 (-39%) | 1.05 → 0.91 (-13%) | 44 → 7 (-85%) | 194 → 48 (-75%) | 212 → 264 (+24%) |
| Boat | 596 → 288 (-52%) | 4.2 → 3.4 (-18%) | 2.4 → 1.7 (-26%) | 1.05 → 1.01 (-4%) | 28 → 7 (-73%) | 187 → 43 (-77%) | 152 → 179 (+17%) |
| Airplane | 803 → 316 (-61%) | 4.3 → 3.2 (-26%) | 2.8 → 1.9 (-34%) | 1.84 → 1.79 (-3%) | 9 → 7 (-14%) | 183 → 35 (-81%) | 329 → 331 (+1%) |
| Map opened from home | 954 → 135 (-86%) | 6.2 → 1.5 (-76%) | 3.1 → 0.5 (-84%) | 2.64 → 0.15 (-94%) | 8 → 2 (-74%) | 294 → 100 (-66%) | 176 → 30 (-83%) |
| Mission opened from home | 1284 → 154 (-88%) | 8.7 → 2.4 (-72%) | 4.5 → 0.9 (-79%) | 3.90 → 0.85 (-78%) | 10 → 3 (-66%) | 39 → 31 (-21%) | 218 → 29 (-87%) |
| Fishing inside a mission | 1574 → 123 (-92%) | 11.1 → 2.7 (-76%) | 5.8 → 1.1 (-81%) | 5.28 → 1.42 (-73%) | 13 → 4 (-72%) | 37 → 34 (-8%) | 307 → 74 (-76%) |

#### Memory (MB)

| Scene | Level | Textures | Static memory | Visible objects |
|---|---|---|---|---|
| Living village home | low | 36 → 36 (+0%) | 87 → 87 (-0%) | 855 → 590 (-31%) |
| Run | low | 84 → 72 (-14%) | 131 → 130 (-1%) | 626 → 313 (-50%) |
| Car | low | 85 → 73 (-14%) | 131 → 131 (-0%) | 523 → 325 (-38%) |
| Fishing inside a mission | low | 84 → 89 (+6%) | 142 → 142 (-0%) | 2586 → 113 (-96%) |
| Living village home | medium | 98 → 98 (+0%) | 87 → 87 (-0%) | 1005 → 614 (-39%) |
| Run | medium | 89 → 73 (-18%) | 133 → 132 (-1%) | 888 → 369 (-58%) |
| Car | medium | 90 → 74 (-18%) | 134 → 133 (-1%) | 678 → 360 (-47%) |
| Fishing inside a mission | medium | 256 → 199 (-22%) | 144 → 143 (-1%) | 2982 → 140 (-95%) |
| Living village home | high | 98 → 98 (+0%) | 87 → 87 (-0%) | 1005 → 614 (-39%) |
| Run | high | 96 → 75 (-22%) | 134 → 133 (-1%) | 987 → 424 (-57%) |
| Car | high | 97 → 75 (-22%) | 135 → 134 (-1%) | 871 → 414 (-52%) |
| Fishing inside a mission | high | 258 → 201 (-22%) | 144 → 144 (-1%) | 2982 → 140 (-95%) |

**What got worse.** One list for the whole road cannot skip copies at the
left and right edge of the screen, so the triangle count rises on the bicycle,
car and boat (11 to 30 %). On the boat the GPU time on Low rises by about
0.1 to 0.2 ms; the whole frame is still 18 to 22 % shorter. The map draws more
triangles because round buttons are now one mesh with its own soft edge.
Static (CPU) memory hardly changed.

Pictures: `before_after_places.jpg`, `before_after_rides.jpg` (Medium) and
`before_after_low.jpg` (Low), before on the left. The gameplay video is on the
owner's PC (`art_source/p1a_gameplay.mp4`, not in git).

## Physical phone

**The new code has not been measured on a phone yet**, so mobile performance
is unverified. The desktop numbers above are not phone frame rates.

What is known from the old build (before P1-A): the owner played it on a
OnePlus 9RT (Snapdragon 888, 8 GB, Android 14, Medium, release build with an
FPS counter) for about three minutes. Most seconds ran at 60 FPS, the
game's own limit. The menu scene, which holds the home, the map and the
missions, reached 1,074 draw calls, and opening screens stopped the picture for
0.1 to 0.5 s, up to 2.5 s at the first start.

Still to do: the same scenes before and after on this phone, then on a phone
with 2 to 3 GB of memory. A fast phone says little about a slow one.

## Tools

- `tests/perf_profile.tscn`: PERF_LEVEL, PERF_ONLY, PERF_DIR, PERF_TAG; also
  writes a list of what is on screen. PERF_SPLIT=1 splits the draw calls into
  shadows, 3D and 2D.
- `tests/learning_world_check` ("cover:" checks) and `tests/adventure_check`
  ("show from the start") guard the new drawing rules.

## Rules for new scenery (P1-B and later)

- Along a run: hand copies to the generator's `batch` (`WorldBatch.add`), do
  not add a node per tree.
- On a stage: build it, then call `stage.join_still(self)`. Keep a variable
  for everything that moves.
- One vertex-colour material per look; a new material is a new draw call.
- Never write a warning in code that runs for each chunk.

