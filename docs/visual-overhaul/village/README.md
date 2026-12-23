# P1-B: the Bangladesh village

Real models for every building, bridge, boat and fair ride in the game, and a
new Home scene. No gameplay, curriculum, recording or save change.

![Home before and after](before_after_home.jpg)

## How it is made

- **One material for the whole village.** `T_Village.png` (1024 x 1024) is a
  strip atlas: brick, plaster, tin, thatch, tiles, wood, stone, bamboo, books,
  lattice, border. The paint and a baked soft shadow sit in the vertex
  colours. So any number of buildings can be joined into one draw call.
- **Built by script** in `tools/blender/village/`:
  `atlas.py` (texture), `kit.py` (walls with arches, roofs, domes, bamboo,
  downloaded pieces, baked shade), `buildings.py`, `props.py`, `land.py`
  (Home's river, island, paths, paddy) and `build_village.py`:

  ```
  blender -b --python tools/blender/village/build_village.py -- all export
  blender -b --python tools/blender/village/build_village.py -- mosque render=out size=720
  ```

  The `.blend` files are saved in `art_source/village/work/` (not in git: the
  scripts make them again; the downloads they read are listed below).
- **In the game** `scripts/world/premium_meshes.gd` maps the old names
  (`house_tin`, `stall`, `boat`, ...) to models, so every stage, mini-game and
  run gets them. Low graphics take the `_low` version. The code-built houses,
  stalls, boats, wheel and bridges are gone.
- **StaticBatch** has a new look, "village": it keeps the UVs and joins all
  still buildings of a stage. On runs `WorldBatch` draws one call per model.
- **Home** (`home_village.gd`) follows the owner's concept picture: maktab on
  the left bank, river with a red sail, bamboo bridge to an island with a
  cave, fair on the right, paddy. The mosque stands on the far bank as the
  landmark. New warm light: mood `golden` in `stage3d.gd`.
- The round pictures over the maktab, the cave and the fair now sit exactly
  over them. Before, they and the touch areas were 20 % off: the 3D point was
  used on the 1600 x 900 button board without converting it.

## Models

Triangles, detailed / Low version. Sizes, origins and directions of the old
shapes are kept, so nothing moved on the runs.

| | Model and triangles | |
|---|---|---|
| Mosque | `mosque` 8,739 / 4,943 | Green ribbed dome, minaret at the back corner, arched door, veranda with a prayer carpet |
| Maktab | `maktab` 5,541 / 2,773 | Brick and cream arches, open veranda, carpet, rehals with books, bookcases |
| Tin-roof houses | `house_tin_a` 1,516 / 910, `house_tin_b` 1,876 / 1,078, `house_tin_c` 1,174 / 826, `house_tin_d` 2,653 / 1,641 | Blue tin walls; red hip roof; brick and tin with a bamboo kitchen; brick with a blue porch |
| Traditional rural houses | `house_mud_a` 1,408 / 824, `house_mud_b` 1,702 / 1,264 | Mud walls with white alpona and a thatched roof; bamboo mat house on posts |
| Shops | `shop_tea` 1,689 / 730, `shop_grocery` 2,230 / 1,148 | Tea shop with kettle, jars and benches; grocery with sacks, bananas and an awning |
| Railway station | `station` 2,205 / 1,320, `track` 150 | Raised platform, ticket house, shade with benches; 2 m of track |
| Bridges | `bridge_bamboo` 3,112 / 864, `bridge_wood` 1,420, `sanko` 1,584 | Arched bamboo bridge, plank bridge, high bamboo sanko over the canal |
| Water side | `dock` 1,174, `jetty` 1,624, `ghat` 1,016 | Rope dock with a lantern, long river jetty, brick ghat with seats |
| Fences and gates | `fence` 336, `gate` 1,286 | Bamboo fence module (2.4 m), thatched bamboo gate with bunting |
| Playground | `swing_frame` 244, `swing_seat` 64, `slide` 592, `seesaw` 260 | The seat is its own model so the script can swing it |
| Fair | `ferris_stand` 374 / 206, `ferris_wheel` 3,140 / 1,692, `fair_tent` 818 / 672, `stall` 689 / 458, `stall_b` 1,354 / 1,050, `stall_c` 1,374 / 818, `bunting` 230, `pinwheel_pot` 106, `pinwheel` 56 | The wheel turns and its cabins stay upright (vertex shader, one draw call) |
| Boats | `nouka` 1,276 / 1,212, `sail_boat` 1,154 / 1,064, `market_boat` 1,892 | Covered country boat, red sail boat, floating market boat |
| Other | `minaret` 646, `cave_hill` 3,142, `rocks_a` 194, `rocks_b` 90, `haystack` 468, `well` 1,100, `rehal_stand` 178, `bookcase` 240 | Cave with a flag for the island, rocks, small things |
| Home land | `home_land` 9,164, `home_water` 2,192 | Banks, island, paths, paddy, hills; the river's surface with its depth in the colour |

Renders of each building:

![Buildings](buildings.jpg)
![Bridges, fair, playground, boats](props.jpg)

## Low and High

![Low and High](low_vs_high.jpg)

## Before and after

![My Village, mini-games and runs](before_after_places.jpg)

## Cost compared with P1-A

Same PC (RTX 3060 Ti, Compatibility renderer, 1600x900, vsync off), same seed,
frame and camera, one run at a time, 240 frames each
(`tests/perf_profile.tscn`). "Before" is `main` after PR #62. Differences of
0.1 to 0.3 ms come and go between runs of the same build.

Short answer: draw calls and frame time stay where P1-A left them, triangles
go up. Home uses 6 fewer draw calls but has 20 % more triangles on Low and
48 % more on Medium and High (the shadow draws them a second time there); My
Village has 25 to 36 % more. This PC does not feel it. Whether a 2 GB phone
does has to be measured on one.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms | CPU ms | GPU ms | Textures MB |
|---|---|---|---|---|---|---|
| Living village home | 151 → 145 | 92 → 110 | 1.7 → 1.6 | 0.8 → 0.7 | 0.52 → 0.50 | 36 → 36 |
| Map alone | 134 → 134 | 30 → 30 | 1.4 → 1.4 | 0.5 → 0.5 | 0.12 → 0.12 | 44 → 45 |
| My Village | 150 → 151 | 58 → 72 | 1.7 → 1.8 | 0.8 → 0.8 | 0.58 → 0.58 | 37 → 38 |
| Fishing | 80 → 81 | 29 → 32 | 1.3 → 1.3 | 0.5 → 0.5 | 0.31 → 0.33 | 39 → 39 |
| Treasure | 113 → 114 | 40 → 42 | 1.4 → 1.4 | 0.6 → 0.6 | 0.36 → 0.36 | 39 → 39 |
| Train | 51 → 50 | 21 → 26 | 0.9 → 0.9 | 0.4 → 0.4 | 0.29 → 0.29 | 39 → 39 |
| Run | 195 → 195 | 67 → 68 | 2.5 → 2.5 | 1.3 → 1.3 | 0.67 → 0.80 | 72 → 73 |
| Bicycle | 222 → 222 | 80 → 80 | 2.8 → 2.4 | 1.4 → 1.2 | 0.68 → 0.65 | 64 → 64 |
| Car | 209 → 209 | 95 → 95 | 3.4 → 2.5 | 1.7 → 1.3 | 0.75 → 0.67 | 64 → 65 |
| Boat | 202 → 202 | 69 → 73 | 2.5 → 2.5 | 1.2 → 1.2 | 0.76 → 0.75 | 65 → 66 |
| Airplane | 168 → 168 | 60 → 60 | 2.0 → 2.0 | 1.1 → 1.1 | 0.64 → 0.63 | 65 → 66 |
| Map opened from home | 135 → 135 | 30 → 30 | 1.5 → 1.5 | 0.5 → 0.5 | 0.30 → 0.25 | 80 → 81 |
| Mission opened from home | 145 → 146 | 19 → 20 | 2.3 → 2.2 | 0.8 → 0.8 | 0.66 → 0.79 | 84 → 85 |
| Fishing inside a mission | 96 → 98 | 34 → 38 | 2.4 → 2.3 | 0.8 → 0.8 | 0.67 → 0.69 | 88 → 89 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms | CPU ms | GPU ms | Textures MB |
|---|---|---|---|---|---|---|
| Living village home | 175 → 169 | 126 → 187 | 1.7 → 1.7 | 0.9 → 0.9 | 0.95 → 1.02 | 98 → 98 |
| Map alone | 134 → 134 | 30 → 30 | 1.4 → 1.4 | 0.5 → 0.5 | 0.11 → 0.11 | 44 → 45 |
| My Village | 197 → 199 | 127 → 173 | 2.0 → 2.0 | 1.0 → 1.0 | 0.94 → 0.94 | 62 → 62 |
| Fishing | 98 → 100 | 59 → 65 | 1.5 → 1.6 | 0.7 → 0.7 | 0.69 → 0.67 | 82 → 82 |
| Treasure | 157 → 159 | 82 → 85 | 1.6 → 1.6 | 0.8 → 0.8 | 0.64 → 0.63 | 82 → 82 |
| Train | 58 → 56 | 37 → 49 | 1.1 → 1.1 | 0.5 → 0.5 | 0.50 → 0.51 | 82 → 82 |
| Run | 250 → 250 | 119 → 122 | 3.2 → 3.1 | 1.6 → 1.6 | 0.94 → 0.94 | 73 → 74 |
| Bicycle | 230 → 230 | 108 → 108 | 2.5 → 2.5 | 1.2 → 1.2 | 0.71 → 0.74 | 65 → 65 |
| Car | 242 → 242 | 145 → 145 | 2.8 → 2.8 | 1.4 → 1.4 | 0.77 → 0.83 | 65 → 66 |
| Boat | 233 → 233 | 111 → 116 | 2.9 → 2.9 | 1.5 → 1.5 | 0.85 → 0.93 | 66 → 66 |
| Airplane | 239 → 240 | 103 → 106 | 2.6 → 2.5 | 1.4 → 1.4 | 0.78 → 0.73 | 66 → 66 |
| Map opened from home | 135 → 135 | 30 → 30 | 1.5 → 1.5 | 0.5 → 0.5 | 0.26 → 0.18 | 147 → 148 |
| Mission opened from home | 154 → 156 | 29 → 31 | 2.5 → 2.5 | 0.9 → 0.9 | 0.86 → 0.87 | 151 → 151 |
| Fishing inside a mission | 123 → 127 | 74 → 83 | 2.9 → 2.8 | 1.2 → 1.1 | 1.42 → 1.42 | 198 → 198 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms | CPU ms | GPU ms | Textures MB |
|---|---|---|---|---|---|---|
| Living village home | 175 → 169 | 126 → 187 | 1.7 → 1.8 | 0.9 → 0.9 | 0.93 → 1.01 | 98 → 98 |
| Map alone | 134 → 134 | 30 → 30 | 1.4 → 1.4 | 0.5 → 0.5 | 0.11 → 0.11 | 44 → 45 |
| My Village | 197 → 199 | 127 → 173 | 1.9 → 2.0 | 1.0 → 1.0 | 0.93 → 0.94 | 62 → 62 |
| Fishing | 98 → 100 | 59 → 65 | 1.5 → 1.5 | 0.7 → 0.7 | 0.68 → 0.67 | 82 → 82 |
| Treasure | 157 → 159 | 82 → 85 | 1.6 → 1.6 | 0.8 → 0.8 | 0.64 → 0.63 | 82 → 82 |
| Train | 58 → 56 | 37 → 49 | 1.1 → 1.1 | 0.5 → 0.5 | 0.50 → 0.50 | 82 → 82 |
| Run | 303 → 307 | 320 → 334 | 3.5 → 3.5 | 1.9 → 1.9 | 1.38 → 1.38 | 75 → 76 |
| Bicycle | 245 → 245 | 231 → 231 | 2.7 → 2.7 | 1.3 → 1.3 | 0.84 → 0.84 | 67 → 67 |
| Car | 297 → 296 | 264 → 265 | 3.0 → 3.0 | 1.6 → 1.6 | 0.91 → 0.91 | 67 → 68 |
| Boat | 288 → 288 | 179 → 196 | 3.5 → 3.3 | 1.8 → 1.7 | 1.11 → 1.06 | 68 → 68 |
| Airplane | 316 → 323 | 331 → 342 | 3.2 → 3.3 | 1.9 → 1.9 | 1.78 → 1.78 | 68 → 68 |
| Map opened from home | 135 → 135 | 30 → 30 | 1.5 → 1.5 | 0.5 → 0.5 | 0.24 → 0.15 | 149 → 150 |
| Mission opened from home | 154 → 156 | 29 → 31 | 2.5 → 2.5 | 0.9 → 0.9 | 0.86 → 0.86 | 152 → 153 |
| Fishing inside a mission | 123 → 127 | 74 → 83 | 2.8 → 3.0 | 1.1 → 1.2 | 1.41 → 1.41 | 200 → 200 |

- **My Village opens a little later** the first time: about 80 → 125 ms on this
  PC (more vertices to join). Nothing later in the page is slower.
- **Memory:** one new texture, 0.7 MB on every level.
- **Export size:** the packed game files grew by 3.4 MB (39.8 → 43.2 MB; the
  owner's new voice files, 3.8 MB, not counted). The raw downloads (170 MB)
  and the `.blend` files are not in the export (checked in the packed file).

## Sources and licenses

Only CC0 files were taken. No paid asset, no script from a download was run.

| Used | Author | Source | License | In |
|---|---|---|---|---|
| Medieval Village MegaKit (Standard, free) | Quaternius | [quaternius.itch.io/medieval-village-megakit](https://quaternius.itch.io/medieval-village-megakit) | CC0 1.0 | brick, plaster, tile, wood, stone strips of `T_Village.png`; crate in `station` |

Single models from Poly Pizza, all kept in `art_source/village/downloads/`
(not in git, not in the app):

| Model | Author | Source | License | In |
|---|---|---|---|---|
| Dock Wide | Quaternius | [poly.pizza/m/XndOrGa7rN](https://poly.pizza/m/XndOrGa7rN) | CC0 1.0 | `dock`, `jetty` |
| Open Book | Quaternius | [poly.pizza/m/FsCIGEfTEs](https://poly.pizza/m/FsCIGEfTEs) | CC0 1.0 | `maktab`, `rehal_stand` |
| Small Bridge | Quaternius | [poly.pizza/m/j4KsIuJYnq](https://poly.pizza/m/j4KsIuJYnq) | CC0 1.0 | `bridge_wood` |
| Well | Quaternius | [poly.pizza/m/QlqncKYxXb](https://poly.pizza/m/QlqncKYxXb) | CC0 1.0 | `well` |
| Arch | Kay Lousberg | [poly.pizza/m/uS8wgBVxOL](https://poly.pizza/m/uS8wgBVxOL) | CC0 1.0 | not used |
| Bamboo | Quaternius | [poly.pizza/m/xBPj13w3JQ](https://poly.pizza/m/xBPj13w3JQ) | CC0 1.0 | not used |
| Barracks | Quaternius | [poly.pizza/m/lnyADheSvA](https://poly.pizza/m/lnyADheSvA) | CC0 1.0 | not used |
| Boat | Quaternius | [poly.pizza/m/OknDJkGeJ8](https://poly.pizza/m/OknDJkGeJ8) | CC0 1.0 | not used |
| Bookcase with Books | Quaternius | [poly.pizza/m/tACDGJ4CGW](https://poly.pizza/m/tACDGJ4CGW) | CC0 1.0 | not used |
| Bush with Flowers | Quaternius | [poly.pizza/m/U1ymDy8tbY](https://poly.pizza/m/U1ymDy8tbY) | CC0 1.0 | not used |
| Cart | Quaternius | [poly.pizza/m/l7bDe7ak6j](https://poly.pizza/m/l7bDe7ak6j) | CC0 1.0 | not used |
| Cottage | CreativeTrio | [poly.pizza/m/YDGLLT0emC](https://poly.pizza/m/YDGLLT0emC) | CC0 1.0 | not used |
| Dock Long No Rope | Quaternius | [poly.pizza/m/ix2wcFtQ8G](https://poly.pizza/m/ix2wcFtQ8G) | CC0 1.0 | not used |
| Fence | Quaternius | [poly.pizza/m/r0n40F7FKx](https://poly.pizza/m/r0n40F7FKx) | CC0 1.0 | not used |
| Ferris Wheel | CreativeTrio | [poly.pizza/m/6CepsZjXBw](https://poly.pizza/m/6CepsZjXBw) | CC0 1.0 | not used |
| House | Quaternius | [poly.pizza/m/roqiHdrpgc](https://poly.pizza/m/roqiHdrpgc) | CC0 1.0 | not used |
| Hut | Quaternius | [poly.pizza/m/4MJWbyd6vw](https://poly.pizza/m/4MJWbyd6vw) | CC0 1.0 | not used |
| Market Stand | Quaternius | [poly.pizza/m/DGIM5HGISb](https://poly.pizza/m/DGIM5HGISb) | CC0 1.0 | not used |
| Market Stand | Quaternius | [poly.pizza/m/hts7l0NZxW](https://poly.pizza/m/hts7l0NZxW) | CC0 1.0 | not used |
| Potted Plant | Kenney | [poly.pizza/m/23Dx9CC95C](https://poly.pizza/m/23Dx9CC95C) | CC0 1.0 | not used |
| Potted Plant | CreativeTrio | [poly.pizza/m/GJ3Bm5FDE4](https://poly.pizza/m/GJ3Bm5FDE4) | CC0 1.0 | not used |
| Railway Track Straight | Quaternius | [poly.pizza/m/huCpr8nhu0](https://poly.pizza/m/huCpr8nhu0) | CC0 1.0 | not used |
| Rug | Quaternius | [poly.pizza/m/7H5qKjuxVY](https://poly.pizza/m/7H5qKjuxVY) | CC0 1.0 | not used |
| Sail Boat | Quaternius | [poly.pizza/m/BgSZXwmm7k](https://poly.pizza/m/BgSZXwmm7k) | CC0 1.0 | not used |
| Storage shed | Quaternius | [poly.pizza/m/fkTsDdpQAA](https://poly.pizza/m/fkTsDdpQAA) | CC0 1.0 | not used |

Looked for and not found with a CC0 license: a mosque, a maktab, a swing, a
slide, Bangladeshi houses, a country boat. The free mosque models are CC-BY or
have no clear license. Those are original models. Several downloaded models
(ferris wheel 10,672 triangles, bookcase 10,948) were too heavy for a 2 GB
phone, so lighter ones were made instead.

## Not checked

- **No real phone was measured.** The numbers above are from a PC. A 2 GB
  Android phone still has to be tried before anyone promises 30 FPS.
- The second concept picture (evening light) did not arrive: the same picture
  came twice. The evening light here is our own reading of "warm evening".
- Trees, palms, flowers and grass are still the old ones (P1-C).
