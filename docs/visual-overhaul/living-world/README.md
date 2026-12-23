# P1-D.3 Living world: every place

The 16 villagers (P1-D.2) and 18 animals (P1-D.1) now live in all the places of
the game, not only in Home. No new model was needed. Lessons, letters, sounds,
controls, difficulty and saves are unchanged.

![Every run, before and after](before_after.jpg)

![Learning games and My Village, before and after](before_after_stages.jpg)

## Who is where

| Place | People | Animals and boats |
|---|---|---|
| Village road | farmers cutting and planting rice, a farmer driving his cow home, pupils with books, mother and child hand in hand, an elder with his stick, families in their yards | cows, goats, hens with chicks, ducks in the ponds, egrets hunting in the rice |
| River ghat | a waiting family, fruit seller, tea seller with his guests, fisherman at the lift net, boatman at the jetty, passengers | ferry and country boats with rowing boatmen, sail boats, ducks, a leaping fish |
| Sylhet | tea workers picking behind the hedges, one bringing her full basket down, a visitor | sparrows, butterflies, a flock of egrets |
| Sundarbans | fishermen and a boatman on the creek | deer on both banks, monkeys, crabs, egrets, fish |
| Fair | shopkeepers, fruit and tea sellers with customers, a balloon seller with children round him, families strolling | the Ferris wheel turns, now on Low too |
| Sea beach, Marine Drive | fishermen throwing nets, families under the umbrellas, father and child on the sand | gulls on the sand and over the surf, crabs, fishing boats and sail boats under way |
| Barishal | fruit sellers on their boats, boatmen, guava pickers, families on the bank | the floating market, boats going down the canal, ducks, egrets, fish |
| Tanguar Haor | fishermen throwing nets from boats, boatmen, a family on the island | ducks with ducklings, egrets, leaping fish, sail boats |
| Airplane | the life of the place below it | twice as many flocks, always at a distance |
| My Village | farmers in the rice, a family on the lane, mother and child over the bridge, imam and elder by the mosque, children playing, shopkeeper, station master | cattle, goats, ducks and a fish in the pond, butterflies in the garden, an egret |
| Maktab | the teacher teaching, pupils reading, a boy arriving with his book who greets with salam | |
| Fishing | fishermen on the bank throwing nets, elder and child watching | ducks, a hunting egret, a leaping fish |
| Railway station | waiting passengers, tea seller; the station master raises his flag and the child waves when the train leaves | |
| Other games | market keepers and customers, a yard with mother and children, orchard, valley, riverbank | cow, hens, goat and kid, ducks, egrets |

What the child earns in My Village comes with its people: the bridge brings the
mother and child, the pond the ducks, the shop its keeper, the station its master.
The duck, hen and cow the child may put down are the real models now and potter
about where they stand.

## What moves besides

Wind in trees, grass and rice was there already. New: the paper flags swing in the
wind, clouds drift in the learning games, boats rock and leave wakes, fish leave rings,
birds fly over in a loose V. Everybody has his own pace, pauses and order of
doing things, so nobody moves in step.

## Letters come first

- On a run nobody stands or flies nearer than **4.3 m** to the middle of the road
  below 9 m. The letter cards end at 3 m, so nothing can come between the child
  and a card. `tests/script_check` builds the road of all eight places and
  follows everybody for 125 m of road: nobody may cross that line. While it was written
  it caught ducklings, crabs, sparrows and a turning boat that did.
- Seven metres before and behind the cards nobody walks along the road.
- In the learning games everybody is at the back or the edge, busy with small
  quiet things. Letter bubbles are drawn over the 3D picture, so they are never covered.
- At the fair (night) no birds fly.

## How it stays light

- `scripts/world/run_life.gd` looks at what the scenery planner has put on a piece of road
  (houses, stalls, boats, ponds) and places people there. They leave with it.
- `scripts/world/animals.gd` draws one list per kind. New for the road:
  - **reuse:** lists grow when needed and are filled again, nothing is created or freed per person;
  - **culling:** who is behind the runner or further than 44 m (Low), 60 m (Medium), 78 m (High) is neither moved nor drawn;
  - **LOD:** the light model from 15 m on (Low: always);
  - **distance-based updates:** every 2nd frame from 15 m, every 4th from 32 m; Low at most 31 times a second;
  - boats are drawn the same way, so moving ones cost no more than still ones.
- **Low has about a quarter of the company** of High, but every place keeps its own work:
  someone always cuts rice, picks tea, sells fruit, throws a net.
- Models of a place are loaded before the run starts, not during it.

![Low and High](low_high.jpg)

| Place | Low | Medium | High |
|---|---|---|---|
| Village road | 15 | 40 | 72 |
| River ghat | 16 | 42 | 89 |
| Sylhet | 10 | 18 | 43 |
| Sundarbans | 20 | 42 | 84 |
| Fair | 12 | 40 | 62 |
| Beach | 16 | 40 | 75 |
| Barishal | 19 | 37 | 49 |
| Tanguar Haor | 24 | 28 | 81 |

People, animals and boats near enough to be drawn at one moment of a run (it changes from
moment to moment). One update of all of them takes 0.05-0.18 ms on Low, 0.11-0.32 ms on Medium,
0.16-0.53 ms on High: script only, on this PC.

## Cost (this PC only)

Old = P1-D.2 (`52e692a`), new = this branch. Median of five runs each, old and new in turn, nothing
else running; 1600x900, no frame limit. "p95" is the median of the five p95 values.

#### Low

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 164 → 165 | 95 → 95 | 1.74 → 1.79 | 2.09 → 2.20 | 0.51 → 0.51 | 42 → 42 |
| My Village | 156 → 164 | 43 → 66 | 1.82 → 1.90 | 2.16 → 2.25 | 0.65 → 0.60 | 41 → 41 |
| Fishing | 79 → 86 | 18 → 23 | 1.32 → 1.46 | 1.60 → 1.83 | 0.36 → 0.41 | 44 → 44 |
| Train | 53 → 58 | 15 → 21 | 0.91 → 0.97 | 1.08 → 1.16 | 0.31 → 0.29 | 44 → 44 |
| Village run | 184 → 191 | 67 → 77 | 2.48 → 2.76 | 3.15 → 3.41 | 0.66 → 0.68 | 65 → 65 |
| Bicycle, Sylhet | 220 → 223 | 66 → 85 | 2.41 → 2.51 | 2.87 → 3.01 | 0.69 → 0.70 | 66 → 66 |
| Car, Marine Drive | 216 → 232 | 87 → 114 | 2.50 → 2.82 | 2.94 → 3.35 | 0.77 → 0.85 | 66 → 67 |
| Boat, haor | 203 → 225 | 61 → 84 | 2.51 → 2.86 | 3.02 → 3.56 | 0.75 → 0.83 | 68 → 68 |
| Airplane | 181 → 192 | 57 → 69 | 2.14 → 2.32 | 2.67 → 2.84 | 0.59 → 0.65 | 68 → 68 |
| River ghat | 197 → 218 | 63 → 85 | 2.52 → 2.86 | 3.00 → 3.46 | 0.78 → 0.83 | 71 → 71 |
| Sundarbans | 208 → 215 | 65 → 71 | 2.55 → 2.75 | 3.15 → 3.47 | 0.78 → 0.83 | 71 → 72 |
| Fair | 185 → 194 | 69 → 87 | 2.47 → 2.67 | 3.24 → 3.32 | 0.76 → 0.83 | 74 → 75 |
| Boat, Barishal | 205 → 217 | 83 → 97 | 2.49 → 2.74 | 3.01 → 3.31 | 0.71 → 0.78 | 75 → 76 |

#### Medium

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 198 → 200 | 253 → 253 | 2.23 → 2.19 | 2.95 → 2.64 | 1.06 → 1.07 | 104 → 104 |
| My Village | 193 → 219 | 123 → 288 | 1.98 → 2.31 | 2.28 → 2.68 | 1.02 → 0.97 | 66 → 66 |
| Fishing | 96 → 112 | 44 → 95 | 1.53 → 1.78 | 1.87 → 2.16 | 0.70 → 0.75 | 87 → 87 |
| Train | 59 → 73 | 32 → 88 | 1.08 → 1.19 | 1.28 → 1.40 | 0.55 → 0.56 | 87 → 87 |
| Village run | 268 → 273 | 147 → 174 | 3.12 → 3.73 | 3.96 → 4.77 | 0.84 → 1.01 | 70 → 70 |
| Bicycle, Sylhet | 243 → 249 | 105 → 156 | 2.85 → 3.18 | 3.43 → 3.75 | 0.80 → 0.89 | 71 → 71 |
| Car, Marine Drive | 262 → 280 | 139 → 198 | 2.96 → 3.62 | 3.50 → 4.29 | 0.95 → 1.09 | 71 → 71 |
| Boat, haor | 240 → 255 | 99 → 139 | 3.09 → 3.54 | 3.81 → 4.27 | 0.88 → 1.06 | 73 → 73 |
| Airplane | 259 → 261 | 127 → 159 | 2.60 → 3.27 | 3.26 → 3.99 | 0.79 → 0.88 | 73 → 73 |
| River ghat | 272 → 264 | 129 → 192 | 3.30 → 3.79 | 3.80 → 4.39 | 0.90 → 1.10 | 76 → 76 |
| Sundarbans | 236 → 261 | 123 → 159 | 2.79 → 3.50 | 3.31 → 4.11 | 0.86 → 1.08 | 76 → 76 |
| Fair | 252 → 269 | 118 → 200 | 2.92 → 3.49 | 3.64 → 4.33 | 0.90 → 1.11 | 79 → 80 |
| Boat, Barishal | 252 → 270 | 165 → 213 | 2.92 → 3.47 | 3.53 → 4.12 | 0.85 → 1.00 | 80 → 80 |

#### High

| Scene | Draw calls | Triangles (k) | Frame ms, median | Frame ms, p95 | GPU ms, median | Textures MB |
|---|---|---|---|---|---|---|
| Home | 198 → 200 | 253 → 253 | 2.09 → 2.19 | 2.43 → 2.61 | 1.06 → 1.07 | 104 → 104 |
| My Village | 193 → 219 | 123 → 288 | 2.00 → 2.28 | 2.28 → 2.62 | 1.02 → 0.97 | 66 → 66 |
| Fishing | 96 → 112 | 44 → 95 | 1.53 → 1.78 | 1.88 → 2.22 | 0.70 → 0.75 | 87 → 87 |
| Train | 59 → 73 | 32 → 88 | 1.08 → 1.19 | 1.26 → 1.39 | 0.55 → 0.56 | 87 → 87 |
| Village run | 317 → 318 | 409 → 561 | 3.68 → 3.90 | 4.41 → 4.74 | 1.63 → 1.17 | 71 → 71 |
| Bicycle, Sylhet | 264 → 275 | 259 → 424 | 2.86 → 3.26 | 3.39 → 3.81 | 0.90 → 0.99 | 73 → 73 |
| Car, Marine Drive | 315 → 352 | 244 → 433 | 3.35 → 4.04 | 3.95 → 4.72 | 1.00 → 1.14 | 73 → 73 |
| Boat, haor | 268 → 293 | 145 → 235 | 3.29 → 3.75 | 3.81 → 4.33 | 0.99 → 1.09 | 74 → 75 |
| Airplane | 338 → 326 | 389 → 521 | 3.39 → 3.49 | 4.09 → 4.40 | 1.76 → 1.07 | 74 → 75 |
| River ghat | 347 → 366 | 351 → 548 | 3.70 → 4.30 | 4.42 → 5.00 | 1.39 → 1.34 | 78 → 78 |
| Sundarbans | 347 → 294 | 400 → 458 | 3.81 → 3.65 | 4.41 → 4.22 | 1.91 → 1.15 | 78 → 78 |
| Fair | 293 → 328 | 282 → 494 | 3.15 → 3.68 | 3.86 → 4.28 | 0.99 → 1.27 | 81 → 82 |
| Boat, Barishal | 301 → 336 | 391 → 521 | 3.22 → 3.98 | 3.77 → 4.64 | 1.06 → 1.17 | 82 → 82 |

- Low costs 0.05 to 0.35 ms more per frame, Medium up to 0.7 ms, High up to 0.8 ms (the Sundarbans
  on High are a little cheaper than before: the old deer had skeletons of their own).
- Read Low with care: its living things move at most 31 times a second, and this PC draws more than 350
  frames a second there, so most measured frames contain no update. On a phone at 30 FPS every frame has one.
- Texture memory hardly changes: all people share one picture. No new model or picture was added to the game.

**Not measured on a phone.** 30 FPS on a low-end Android phone (2-3 GB) is the target,
not a result. `build/android/Tajweed FPS test.apk` from P1-D must be rebuilt from
this branch before it can answer that.

## Checked

The whole suite passes on the final code: 40 of 40 parts, 0 failed checks (script, adventure, game feel,
learning world, learning input, Qaida, Qaida 5-7, world 2, tutorial).

## Looking at it

Videos on the owner's PC: `art_source/p1d3_runs.mp4` (every run as the child sees it),
`p1d3_roadside.mp4` (the roadsides from close by), `p1d3_games.mp4` (My Village and the learning games).

`tests/life_film.tscn` films any place: `FILM=village|ghat|tea|sundarbans|fair|beach|guava|haor|car|plane|my_village|fishing|train|teacher|...`,
`FILM_LEVEL=low|medium|high`, `FILM_SIDE=8` looks at the roadside from close by.

Not done on purpose: nothing for P2 has been started.
