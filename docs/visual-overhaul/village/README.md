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

@@PERF@@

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
