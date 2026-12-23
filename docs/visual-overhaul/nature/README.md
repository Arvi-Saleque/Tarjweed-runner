# P1-C: nature, ground, water and light

Home first (approved by the owner), then every other place. Nothing in
gameplay, curriculum, recordings, saves or button functions changed.

![Home before and after](home_before_after.jpg)
![Places before and after](places_before_after.jpg)
![My Village and mini-games](games_before_after.jpg)
![Low and High](low_vs_high.jpg)
![Plants](plants.jpg)

## Every place has its own character

Triangles: full / Low version.

| Place | What makes it that place | Models |
|---|---|---|
| Home and village | Mango, jackfruit, krishnachura, banana, bamboo, coconut, palmyra, rice, mustard | `mango` 468 / 380, `jackfruit` 310 / 252, `krishnachura` 366 / 272, `tree_round` 198 / 140, `tree_tall` 240 / 170, `coconut` 560 / 336, `coconut_b` 516 / 316, `taal` 150 / 106, `banana` 932 / 572, `bamboo` 504 / 252, `bush` 116 / 86, `bush_hibiscus` 138 / 104, `bush_pink` 142 / 106, `rice_a` 48 / 30, `rice_b` 48 / 30, `mustard` 48 / 30 |
| Village roads | Rice in rows beside a dirt road, mustard now and then, ponds with a ghat, woods on the horizon | `grass_a` 33 / 21, `grass_b` 27 / 18, `flower_red` 38 / 24, `flower_yellow` 38 / 24, `flower_purple` 38 / 24, `flower_pink` 38 / 24 |
| River ghat | Kash, reeds and taro on a sandy bank, pale road, noon light | `kash` 6 / 4, `reed` 6 / 4, `taro` 48 / 30, `fern` 54 / 36 |
| Sylhet tea gardens (bicycle, stage 3) | Clipped tea on terraces, red laterite road, koroi shade trees, green morning mist, tea hills | `tea_terrace_a` 498 / 242, `tea_terrace_b` 498 / 242, `tea_hill` 504 / 240, `shade_tree` 244 / 186 |
| Barishal guava canal (boat) | Guava orchards on raised beds, green canal, three fruit boats side by side as the floating market, water hyacinth | `guava_tree` 542 / 340, `guava_bed` 104 / 56, `hyacinth` 50 / 30, `lily` 120 / 62, `lily_pad` 2 / 2 |
| Tanguar Haor (boat) | Open water that mirrors a pale sky, hijol standing in it, shapla, the Meghalaya hills | `hijol` 326 / 242, `kanda` 304 / 208, `blue_hill` 48 / 30 |
| Sundarbans (stage 4) | Sundari, keora leaning over the creek, golpata, breathing roots, dusk | `sundari` 179 / 128, `keora` 210 / 146, `golpata` 200 / 84, `garan` 112 / 86, `roots` 128 / 72 |
| Cox's Bazar (car, stage 6) | Turquoise sea with surf, casuarina, screw pine, crescent moon boats, parasols with loungers, wooded hills | `jhau` 232 / 166, `pandan` 70 / 44, `forest_hill` 236 / 112, `rock_a` 188 / 112, `rock_b` 134 / 80, `rock_c` 287 / 172 |
| Fair (stage 5) | Trodden earth, bamboo rails between the stalls, the striped tent, flowers; night light | `treeline` 4 / 4 |

Each place also has its own earth (`NatureMeshes.LANDS`: red laterite in
Sylhet, tidal mud in the Sundarbans, sand at the beach), its own water
(`WATERS`), its own air (`EnvironmentEffects.PLACE_AIR`) and its own horizon
(`SkyClouds.HORIZONS`). What grows along a road is one table
(`VillageScenery.VERGES`): low plants only, never on the road, so the letters
ahead stay free.

## How it is made

- **Plants** (`tools/blender/nature/plants.py`): a crown is a few dark leafy
  balls with ragged leaf cards round them. The leaves, ferns, flowers, bark
  and rock are cut from Quaternius' Stylized Nature MegaKit and laid together
  again. The pack's own trees have 3,000 to 10,000 triangles each, too many
  for a 2 GB phone; the heaviest of ours has 932.
- **One texture, one material** for every plant (`T_Nature.png`, 1024). The
  vertex colour carries the paint; its alpha says how far the wind moves that
  point, so plants still sway after being joined into one mesh.
- **Old names stay**: `NatureMeshes.ALIAS` maps `mango`, `kit_palm_tall`,
  `tea_terrace_a` ... to the new models in the old sizes. The code-built plants
  are gone.
- **Ground**: one shader for road and land, so the road ends in ragged grass
  instead of a hard line. It moves with the run: before, the grass pattern
  stood still while the road slid past. Stages draw yards, lanes and shores
  into it (`Stage3D.add_patch`). Home has a painted map (`T_HomeMap.png`).
- **Water**: colour by depth, foam at the bank, surf at the sea, short wave
  strokes on open water, rings round Home's ducks. It reads a small texture
  instead of computing noise, so Low has real water now, too.
- **Rice** stands in rows on every level (Low had flat colour), one draw call
  per crop.
- **Light**: less glare and no yellow tint; sky and shade per time and place.
- **Clouds**: heaped, lit clouds painted by script on cards.
- **Low graphics**: soft contact shadows under the child and Doel on stages.
- **Home**: Doel is 17 % smaller, the water is a calmer blue-green, blossoms sit
  on the bushes, grass varies in height and shade.
- Old textures and models that nothing uses any more are kept in the
  repository but marked with `.gdignore` (`assets/ground`, `assets/road`,
  `assets/world/quaternius_nature`, `assets/Kit/nature/unused`,
  `assets/Kit/sky`): Godot neither imports nor exports them.

```
python tools/blender/nature/paint.py
blender -b --python tools/blender/nature/build_nature.py -- all export
```

Moving something on Home: change `home_plan.py` and `home_village.gd` together.

## Cost compared with P1-B

**PC only** (RTX 3060 Ti, 1600x900, Compatibility renderer, vsync off). Each
number is the median of three runs; each run measures 240 frames, the two
versions in turn. p95 is the time that 95 of 100 frames stay under (median of
the three runs). Same scenes, seed and moment. Home's camera moved on
purpose, and the runs draw their random numbers in another order now, so
trees and letters do not stand on exactly the same spots.

"Map alone" did not change at all and still moves by up to 17 %: smaller
differences than that mean nothing here.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 145 → 155 | 110 → 79 | 1.86 → 2.09 | 2.69 → 3.18 | 0.53 → 0.57 | 36 → 39 |
| Map alone | 134 → 134 | 30 → 30 | 1.59 → 1.71 | 2.16 → 2.54 | 0.12 → 0.13 | 45 → 47 |
| My Village | 151 → 156 | 72 → 43 | 2.11 → 2.05 | 3.02 → 2.89 | 0.62 → 0.62 | 38 → 40 |
| Fishing | 81 → 81 | 32 → 18 | 1.69 → 1.69 | 2.40 → 2.67 | 0.37 → 0.37 | 39 → 42 |
| Treasure | 114 → 114 | 42 → 33 | 1.86 → 1.70 | 3.01 → 2.45 | 0.42 → 0.40 | 39 → 42 |
| Train | 50 → 52 | 26 → 15 | 1.05 → 0.99 | 1.75 → 1.38 | 0.31 → 0.30 | 39 → 42 |
| Village run | 195 → 185 | 68 → 66 | 3.16 → 2.79 | 5.04 → 4.27 | 0.73 → 0.71 | 73 → 62 |
| Bicycle, Sylhet | 222 → 219 | 80 → 62 | 3.16 → 3.11 | 4.76 → 4.34 | 0.71 → 0.67 | 64 → 54 |
| Car, Marine Drive | 209 → 215 | 95 → 86 | 3.03 → 2.94 | 4.12 → 4.04 | 0.67 → 0.75 | 65 → 55 |
| Boat, haor | 202 → 205 | 73 → 64 | 3.08 → 3.02 | 4.29 → 4.14 | 0.72 → 0.73 | 66 → 56 |
| Airplane | 168 → 180 | 60 → 57 | 2.51 → 2.48 | 3.81 → 3.52 | 0.67 → 0.66 | 66 → 57 |
| Map over Home | 135 → 135 | 30 → 30 | 1.64 → 1.81 | 2.24 → 2.41 | 0.21 → 0.22 | 81 → 77 |
| Mission over Home | 146 → 147 | 20 → 20 | 2.70 → 2.99 | 3.75 → 4.22 | 0.78 → 0.74 | 85 → 80 |
| Fishing in a mission | 98 → 99 | 38 → 24 | 2.77 → 2.85 | 3.84 → 3.86 | 0.72 → 0.71 | 89 → 84 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 169 → 173 | 187 → 180 | 2.37 → 2.08 | 3.00 → 3.31 | 1.03 → 1.05 | 98 → 101 |
| Map alone | 134 → 134 | 30 → 30 | 1.86 → 1.58 | 2.55 → 2.15 | 0.13 → 0.11 | 45 → 47 |
| My Village | 199 → 193 | 175 → 122 | 2.47 → 2.59 | 3.13 → 3.60 | 1.03 → 1.03 | 62 → 65 |
| Fishing | 100 → 98 | 65 → 44 | 1.89 → 1.91 | 2.43 → 2.74 | 0.69 → 0.71 | 82 → 85 |
| Treasure | 159 → 156 | 86 → 77 | 2.11 → 2.10 | 3.25 → 3.18 | 0.66 → 0.72 | 82 → 85 |
| Train | 56 → 58 | 49 → 32 | 1.44 → 1.32 | 2.06 → 2.12 | 0.55 → 0.57 | 82 → 85 |
| Village run | 250 → 265 | 123 → 145 | 4.07 → 4.16 | 5.75 → 5.96 | 0.88 → 0.93 | 74 → 67 |
| Bicycle, Sylhet | 230 → 236 | 108 → 96 | 3.58 → 3.46 | 5.17 → 5.33 | 0.75 → 0.71 | 65 → 59 |
| Car, Marine Drive | 242 → 256 | 145 → 138 | 3.41 → 3.64 | 4.78 → 5.43 | 0.76 → 0.82 | 66 → 60 |
| Boat, haor | 233 → 235 | 116 → 103 | 3.53 → 3.71 | 4.86 → 5.48 | 0.84 → 0.82 | 66 → 61 |
| Airplane | 240 → 257 | 106 → 126 | 3.13 → 3.55 | 4.35 → 4.78 | 0.75 → 0.75 | 66 → 62 |
| Map over Home | 135 → 135 | 30 → 30 | 1.86 → 1.81 | 2.86 → 2.65 | 0.17 → 0.17 | 148 → 144 |
| Mission over Home | 156 → 156 | 31 → 31 | 2.91 → 3.19 | 3.85 → 4.52 | 0.89 → 0.96 | 151 → 147 |
| Fishing in a mission | 127 → 125 | 83 → 62 | 3.48 → 3.62 | 5.13 → 4.89 | 1.45 → 1.49 | 198 → 194 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 169 → 173 | 187 → 180 | 2.15 → 2.48 | 3.29 → 3.86 | 1.06 → 1.09 | 98 → 101 |
| Map alone | 134 → 134 | 30 → 30 | 1.90 → 1.83 | 3.13 → 3.19 | 0.13 → 0.13 | 45 → 47 |
| My Village | 199 → 193 | 175 → 122 | 2.80 → 2.47 | 4.73 → 4.03 | 1.07 → 1.04 | 62 → 65 |
| Fishing | 100 → 98 | 65 → 44 | 2.11 → 2.24 | 3.62 → 4.49 | 0.71 → 0.78 | 82 → 85 |
| Treasure | 159 → 156 | 86 → 77 | 2.18 → 2.36 | 3.51 → 4.77 | 0.70 → 0.72 | 82 → 85 |
| Train | 56 → 58 | 49 → 32 | 1.46 → 1.20 | 2.25 → 1.85 | 0.56 → 0.56 | 82 → 85 |
| Village run | 311 → 307 | 340 → 378 | 4.63 → 4.19 | 6.04 → 6.01 | 1.46 → 1.48 | 76 → 69 |
| Bicycle, Sylhet | 245 → 265 | 231 → 231 | 3.45 → 3.51 | 5.41 → 5.44 | 0.86 → 0.88 | 67 → 61 |
| Car, Marine Drive | 296 → 317 | 265 → 245 | 3.91 → 3.95 | 5.78 → 5.10 | 0.90 → 0.91 | 68 → 62 |
| Boat, haor | 288 → 255 | 196 → 181 | 4.00 → 3.86 | 5.25 → 5.02 | 1.06 → 0.88 | 68 → 63 |
| Airplane | 323 → 341 | 342 → 390 | 4.04 → 3.98 | 5.28 → 5.33 | 1.78 → 1.76 | 68 → 64 |
| Map over Home | 135 → 135 | 30 → 30 | 1.79 → 1.90 | 2.65 → 2.94 | 0.19 → 0.17 | 150 → 146 |
| Mission over Home | 156 → 156 | 31 → 31 | 3.10 → 2.88 | 4.06 → 3.85 | 0.92 → 0.90 | 153 → 149 |
| Fishing in a mission | 127 → 125 | 83 → 62 | 3.51 → 3.28 | 4.80 → 4.66 | 1.43 → 1.47 | 200 → 196 |

- Fishing and Treasure on High showed a p95 24 to 36 % higher in the table.
  Measured again, five runs each on a quieter PC, they are level: fishing
  1.89 → 1.92 ms, treasure 1.89 → 1.86 ms.
- Low: triangles go down almost everywhere; draw calls stay within 12 of P1-B.
- Medium and High: the village run and the airplane draw 11 to 20 % more
  triangles (rice in every field in sight).
- Texture memory: about 10 MB less on Low runs, 2 to 3 MB more on Home and stages.
- **Export size:** 43.2 → 36.8 MB of packed game files, 6.4 MB smaller (the
  owner's new voice files, 3.8 MB, not counted).

**Android: not verified.** No phone was connected. Leaf cards are cut out with
alpha, which costs a phone's graphics chip more than a PC's, so 30 FPS on a 2
to 3 GB phone is a target, not a result.

## After the review: letters first

The airplane hid up to 92 % of the middle letter card. Its cards now hang at
5.25 m, above the plane, so it flies under them. `tests/adventure_check` looks
at every card from 35 m to 5 m, again and again as it comes closer, and counts how
much of it lies behind the ride: **0 %** for the runner, bicycle, car, boat and
all six airplanes. The check fails above 10 %.

![Letters on the five rides](letters_five_rides.jpg)

Also from the review: tea rows swing with the hill, the Sundarbans have more
golpata and breathing roots on wet, greener mud, and the hijol trees of the
haor stand in groves of old and young ones with open water between.

![Tea and mangrove, before and after](tea_and_mangrove.jpg)

## Sources and licenses

| Used | Author | Source | License | In |
|---|---|---|---|---|
| Leaves, fern, flowers, bark, rock texture; three rocks | Quaternius, "Stylized Nature MegaKit" (Standard, free) | [quaternius.itch.io/stylized-nature-megakit](https://quaternius.itch.io/stylized-nature-megakit) | CC0 1.0 | `T_Nature.png`, `rock_a` to `rock_c` |
| Ground054, Ground103 (earth) | ambientCG | [Ground054](https://ambientcg.com/a/Ground054), [Ground103](https://ambientcg.com/a/Ground103) | CC0 1.0 | green channel of `T_Ground.png` |

Everything else (fronds, banana leaf, bamboo, rice, reeds, kash, shapla,
clouds, grass blades, all plant shapes) is painted or built by the scripts.

Downloaded and not used: ambientCG Ground037, Ground048, Grass001, Grass004;
nine Quaternius models from Poly Pizza (five palms, two bamboos, a lily pad,
a plant), all CC0, too angular beside the new set. Seen and not taken: the
banana trees, water lilies and lotus on Poly Pizza are CC-BY; no free mango,
jackfruit or rice model with a clear license was found. A second search there
for tea plant, casuarina, beach umbrella, deck chair, sampan, fishing boat,
guava, mangrove and water hyacinth found CC-BY models or other things, so
those were made by script too.
