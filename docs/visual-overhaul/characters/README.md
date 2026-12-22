# P0 characters: boy, girl, Doel

Branch `art/p0-characters`. These are the first premium models: the
environment follows their style later.

| | Boy (`kid_boy`) | Girl (`kid_girl`) | Doel (`doel`) |
|---|---|---|---|
| Look | 5 to 7 years old, about 3.4 heads tall, warm brown skin, white crochet tupi, panjabi with an embroidered collar, placket, cuffs and hem, gold buttons, white pajama, sandals | Same face and body, soft hijab with a curved face opening and a rolled edge, a drape with folds over the shoulders, a long kameez (flower print, embroidered hem and cuffs), white salwar, shoes, eyelashes | Round magpie robin: big head, white-ringed brown eyes, black back and breast, white belly, white wing patch, raised tail with white outer feathers, small black beak in two parts, thin grey legs |
| Triangles | 7,496 | 7,028 | 2,620 |
| Meshes (draw calls) | 4 | 5 | 2 |
| Materials | 3: Body, Clothes (tinted), Trim | 4: Body, Clothes (tinted), Hijab (tinted), Trim | 1 |
| Textures | Body 1024, Trim 1024, Clothes 512 | Body 1024, Trim 1024, Clothes 512, Hijab 512 | 512 |
| Bones | 65 (Quaternius UAL humanoid, shrunk) | same rig | 15 |
| Face shape keys | Blink, Happy, Wide, Talk, Smile, Oh, BrowUp, BrowSad, BrowThink | same | Blink, Happy, Wide, Sad |
| GLB | 4.4 MB (textures and 34 clips inside) | 4.6 MB | 0.4 MB |

The budget was 5,000 to 8,000 triangles per kid, 1,500 to 3,000 for Doel,
textures up to 1024 (512 for Doel) and 1 to 3 materials. All three are within
it. The one exception is the girl's 4th material: the hijab gets its own
tint, a pastel of the dress colour.

Turnarounds (8 angles and the face): `kid_boy_turnaround.jpg`,
`kid_girl_turnaround.jpg`, `doel_turnaround.jpg` in this folder.

## How it is made (all by script, so any change can be rebuilt)

```
tools/blender/characters/
  kidlib.py         rig shrinking, lofted meshes, head as a radius function,
                    weights, render, sprites, GLB export
  kidparts.py       head and face (eyes, brows, mouth and their shape keys),
                    neck, ears, hands, feet, sandals; painted body atlas
  kidanim.py        UAL clips renamed and fitted to the child, hand-keyed clips
  build_boy.py      boy clothes and textures
  build_girl.py     hijab, kameez, salwar, shoes
  build_doel.py     Doel model, rig, clips, 2D sprites
  render_turnaround.py
```

Run (Windows, from the repo):

```
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" -b --python tools/blender/characters/build_boy.py -- render v1 poses export sprites
```

`render <tag>` renders the views, `poses` renders a pose sheet, `export`
writes `assets/premium/characters/<name>.glb`, `sprites` writes the 2D
pictures. Each run saves the editable `art_source/characters/work/<name>.blend`
(art_source is not in git). The UAL packs must be unzipped in
`art_source/characters/downloads/` (free downloads from quaternius.itch.io,
see CREDITS.md).

How the rig stays compatible with the UAL animations: every bone keeps its
direction and roll and only gets shorter. The clips are bone-local
rotations, so they fit as they are. Pelvis moves are scaled by 0.5, the upper
arms get an 11 degree outward turn so the hands clear the round body, and the
fingers get a relaxed curl.

## Animations

Kids (both have the same 34 clips):

| Clip | From | Used by the game now |
|---|---|---|
| Idle, Walk, Run, Sprint | UAL (Idle_Loop, Walk_Loop, Jog_Fwd_Loop, Sprint_Loop) | Idle, Walk, Run: yes |
| Jump_Start, Jump, Jump_Idle, Jump_Land | UAL | yes (runner jump states) |
| Slide_Loop, Hit_Knockback, Death | UAL | yes (runner) |
| PickUp, Digging (kneeling work), Sit, SitDown, StandUp, Driving, Talk, Happy (nod), Swim, Push, Carry, Dance | UAL | PickUp (treasure) |
| Wave, Clap, Think, Point, Celebrate, Victory, LookAround, Fishing, Cycling, Rowing, Reading | hand-keyed (`kidanim.custom_clips`) | Victory (celebrations) |
| Blink and faces | shape keys, driven by `scripts/player/kid_character.gd` | yes: blinks every 2 to 5 s; happy face on Victory and Celebrate, smile on Run and Jump, a worried face on a hit |

Doel (13 clips + blink): Idle, Talk (beak opens), HeadTilt, HappyJump,
WingCelebrate, Fly, Hover, Takeoff, Land, Point, Surprise, Think, Sleep. In
the game Doel plays Idle and switches to Fly by itself whenever a scene
moves it fast (home, village birds, guide-Doel-home).

The game does not call the new clips Wave, Clap, Think, Point, Cycling,
Rowing, Reading, Sit, Driving yet: that would mean changing ride and activity
code, and this batch is a feature freeze. They are in the models, ready.

## In the game

- `assets/premium/characters/kid_boy.tscn`, `kid_girl.tscn`, `doel.tscn`:
  the GLB inside a node with `kid_character.gd` (blink, faces, loops, cloth
  colour, Doel's fly-when-moving). The kids are scaled ×3 so they are the same
  size as the old models; `visual_scale`, collision and lane width did not
  change.
- `ThemeRegistry`: `bd_panjabi` → `kid_boy.tscn`, `bd_salwar` →
  `kid_girl.tscn`. Lungi, school, frock and school-girl outfits still use the
  old models (next batch).
- `PlayerOutfits.apply()`: a premium kid only gets its cloth colour (the 4
  colours and 3 festival colours, the saved colour index is unchanged).
- `Stage3D.add_doel()` / `add_friend()` place the new Doel where
  `Props3D.doel()` was (home, village, nest, guide-Doel, party, visitor
  games). The brown "bat" in treasure hunt still uses the old mesh on
  purpose.
- 2D screens: `StoryArt.doel()` draws the rendered Doel pictures (9 moods,
  the beak moves while Doel speaks); `StoryArt.hero()` draws the rendered
  kids (base + tinted cloth layers). The old drawings stay as the fallback.

## Performance (desktop only)

Measured with `tests/premium_shots.tscn` on the owner's Windows PC (RTX 3060
Ti), Compatibility renderer, 1600x900, graphics level "medium". Same hero
and colour before and after (`PREMIUM_HERO=bd_panjabi:1` for the boy; the
girl is the test's default). **No physical Android phone was measured**:
the phone numbers are still to be taken (OnePlus 9 and a 2 GB phone).

| Screen | Boy draw calls before → after | Boy triangles before → after | Girl draw calls before → after |
|---|---|---|---|
| Home | 502 → 505 | 138,122 → 156,566 | 509 → 510 |
| World 1 map | 392 → 372 | 21,143 → 20,418 | 392 → 373 |
| Letter intro | 359 → 329 | 32,471 → 44,170 | 367 → 333 |
| Fishing | 316 → 286 | 78,352 → 90,971 | 324 → 287 |
| Treasure | 339 → 306 | 112,122 → 123,247 | 347 → 310 |
| Train | 223 → 214 | 45,977 → 45,740 | 223 → 214 |
| Mission complete | 389 → 360 | 77,133 → 97,344 | 397 → 364 |

Every screen ran at the 16.6 ms vsync cap before and after, so the desktop
shows no frame-time difference either way. Draw calls went down by about 30
on most screens (one mesh per material instead of many pieces, and the new
Doel replaces a bird made of many code meshes). Triangles went up by 10k to
20k where the hero is on screen (a richer model, drawn again for its shadow).

Runner (letters mode, girl): draw calls 395 to 411 with the new Doel
companion against 395 to 407 with the old code-built bird in the same test,
so the difference is within run-to-run noise; about 3,000 more triangles.

Godot's imported files for all the new characters and pictures come to about
4.6 MB on the desktop (all texture formats), so the AAB stays far under 200 MB.

## Known limits and next steps

- The faces are painted and use shape keys, not a facial rig. They look
  good at game distance and in the hero maker; very close shots show the flat
  painted eyes.
- The hands are simple (four short fingers and a thumb), the boy's hair is
  a shell under the tupi, and the clothes are not simulated (they follow the
  legs by weights). Fast poses can still push a knee through the kameez for
  a frame.
- The lungi, school, frock and school-girl outfits still use the old models.
- The new clips that the game does not call yet are listed above.
- Phone FPS and memory must be measured on real phones before release.
