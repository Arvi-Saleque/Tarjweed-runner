# P1-D.1 Living world: the animals

First checkpoint: all animals are made and move; **only Home** has them so far.
The people (P1-D.2) and the other places (P1-D.3) wait for the owner's approval.

![All animals](animals.jpg)

## The animals and what they can do

| Animal | Clips |
|---|---|
| Duck | stand, walk, eat, flap, fly, glide, swim, dabble (head under water) |
| Duckling | stand, walk, eat, swim |
| Hen | stand, walk, peck, flap |
| Rooster | stand, walk, peck, flap, crow |
| Chick | stand, walk, peck |
| Cow, calf | stand, look round, graze, walk |
| Goat, kid | stand, walk, graze, jump |
| Cat | stand, walk, eat, jump, sit, stretch |
| White egret, sparrow, seagull | stand, walk (the sparrow hops), eat, flap, fly, glide |
| Deer | stand, walk, graze, jump |
| Monkey | stand, walk, eat, jump, sit and nibble |
| Butterfly | fly, rest on a flower |
| Fish | swim, leap |
| Crab | stand, walk, wave a claw |

![The clips](clips.jpg)

## Home

![Home before and after, Medium](home_before_after.jpg)

A duck leads four ducklings round the bend of the river and dabbles now and
then. A hen has four chicks behind her, the rooster crows by the maktab. The
goat and the cow graze with their young, the kid jumps. The cat sits on the
dock, stretches and sits down again. Egrets glide between the banks and the
rice, sparrows peck on the path and fly up to the fence and the roofs,
butterflies land on the flowers, a fish leaps with rings on the water. Nobody
moves in step: every animal has its own time and its own choice of what to do.

A tap on the pond (it already made a duck dive) now makes the duck dabble and
the fish leap. No other button, screen, sound or lesson changed. Deer, monkey,
crab and seagull are ready, but they do not belong in this village; they wait
for the Sundarbans and Cox's Bazar.

![Home over half a minute](home_living.jpg)

**Low** keeps every family with fewer little ones: 19 animals instead of 28,
lighter models, soft round shadows, 30 steps a second at most.

![Home on Low](home_low.jpg)

## After the owner's review

![Cow, cat and goat](polish.jpg)

- **Cow and calf:** round ribs and rump instead of a box, the hump and the fold
  under the neck of a country cow, soft ears, nostrils and a mouth; the tail
  swings and flicks at flies.
- **Cat:** large green eyes, pink nose, white muzzle, whiskers, soft stripes; the
  tail has four joints and moves in a slow wave.
- **Goat and kid:** round belly, fuller shoulders and thighs that run softly into
  the legs, drooping ears.
- **Place:** two rice plots nearest the path became a meadow, where the cow and
  the calf graze, away from the stalls.
- **Behaviour:** two that stand near each other turn and look at each other for a
  while; one may halt on its way; each has its own pace; nobody walks to a place
  that is taken, and whoever stands too close steps aside.

## How it works

- `tools/blender/animals/` (`rig.py`, `species.py`, `build_animals.py`) takes the
  downloads and makes them the game's: corners softened, heads and legs a little
  bigger, large eyes that blink, colours of the village, opening wings, two
  bones for every point, all clips. The cow keeps its author's own clips.
- The clips are saved as small pictures of bone matrices (`<kind>.res`), and the
  graphics chip bends the bodies (`scripts/world/animals.gd`). There is no
  skeleton or animation player per animal; each kind is **one draw call however
  many there are**.
- `animals.gd` also holds the ways of life: roam, follow, swim, perch, flit,
  leap, stay. It stops when the stage is hidden or put away.
- Editable Blender files with skeleton and actions, one per animal:
  `art_source/animals/work/*.blend` on the owner's PC (`blend` in the build
  script makes them again). After a change: `export`, then
  `godot --headless --path . --script res://tools/godot/pack_animals.gd`.
- `tests/animal_gallery.tscn` shows every animal and clip; `script_check` tests
  all models and lets each way of life run for two minutes.

## Cost of the living Home (PC only)

Same PC, five runs of each build in turn, 240 frames each; the middle run.

| Home | Draw calls | Triangles | Frame, median | Frame, p95 | Graphics chip | Textures |
|---|---|---|---|---|---|---|
| Low | 155 → 159 | 79k → 86k | 1.62 → 1.78 ms | 1.99 → 2.25 ms | 0.50 → 0.52 ms | 39 → 40 MB |
| Medium | 173 → 187 | 180k → 222k | 1.85 → 2.20 ms | 2.26 → 2.65 ms | 1.05 → 1.07 ms | 101 → 102 MB |
| High | 173 → 187 | 180k → 222k | 1.90 → 2.16 ms | 2.30 → 2.56 ms | 1.04 → 1.07 ms | 101 → 102 MB |

So Home costs more: 0.16 ms on Low (10 %), about 0.3 ms on Medium and High
(14 to 19 %), nearly all of it on the processor. The game grows by about 1.8 MB.

**Android: not verified.** No phone was connected. A weak phone's processor is
many times slower than this PC's, so 30 FPS there is a target, not a result.

## Sources and licenses

All from [poly.pizza](https://poly.pizza), license as shown on each model's page
on 23 December 2026. [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)
allows commercial use and changes when the maker is named and the change is
mentioned: the names stand in `CREDITS.md` and inside the app (Settings, ছবি).

| Model | Maker | Page | License | Used for |
|---|---|---|---|---|
| "Duck" | Poly by Google | https://poly.pizza/m/6HpauUCfIAb | CC-BY 3.0 | duck |
| "Duckling" | Poly by Google | https://poly.pizza/m/cGH2xtNdS4i | CC-BY 3.0 | duckling |
| "Hen" | Poly by Google | https://poly.pizza/m/8Unya0rw9tR | CC-BY 3.0 | hen |
| "Rooster" | Poly by Google | https://poly.pizza/m/6NTegstc5Jy | CC-BY 3.0 | rooster |
| "Baby chick" | Poly by Google | https://poly.pizza/m/fozJTmMX5yv | CC-BY 3.0 | chick |
| "Goat" | Poly by Google | https://poly.pizza/m/d7dImmjtF8E | CC-BY 3.0 | goat, kid |
| "Cat" | Poly by Google | https://poly.pizza/m/6dM1J6f6pm9 | CC-BY 3.0 | cat |
| "Great egret" | Poly by Google | https://poly.pizza/m/4GacWAa1lit | CC-BY 3.0 | egret |
| "Sparrow" | Poly by Google | https://poly.pizza/m/eVTHotZ9Bc_ | CC-BY 3.0 | sparrow |
| "Seagull" | Poly by Google | https://poly.pizza/m/0WRzrtCIIRp | CC-BY 3.0 | seagull |
| "Flying gull" | Poly by Google | https://poly.pizza/m/eMNhHDZakYp | CC-BY 3.0 | the opening wings of duck, hen, rooster, egret, sparrow and seagull |
| "Mule Deer" | Poly by Google | https://poly.pizza/m/a4srWJqGtdR | CC-BY 3.0 | deer |
| "Squirrel monkey" | Poly by Google | https://poly.pizza/m/8J_6QDW6au1 | CC-BY 3.0 | monkey |
| "Crab" | Poly by Google | https://poly.pizza/m/2DgM36qZW2u | CC-BY 3.0 | crab |
| "Butterfly" | Poly by Google | https://poly.pizza/m/814CINpG3H1 | CC-BY 3.0 | butterfly |
| "Fish" | Poly by Google | https://poly.pizza/m/aEyLrUMMoUK | CC-BY 3.0 | fish |
| "Cow" | Quaternius | https://poly.pizza/m/26zM1outCr | CC0 1.0 | cow, calf (with its own skeleton and clips) |

Changed: re-shaped, recoloured, eyes and wings added, rigged, animated.
Downloaded and not used: mallard, a plain fawn, a second goat, kitten, sitting
monkey, flying stork, two gulls, sparrow, crab, two fish and two butterflies
(all Poly by Google or Google Data Arts Team, CC BY 3.0), Quaternius' deer (CC0).
Looked at and left: styloo's animal packs and KAG3D's duck (paid), vertexcat's
farm animals (CC0, no skeletons).
