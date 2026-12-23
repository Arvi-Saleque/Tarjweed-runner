# Premium characters: six outfits and Doel

P0 (PR #60) made the boy, the girl and Doel. P0.5 (`art/p0.5-characters`)
finished them: all six outfits, one shared clip library, a lighter model for
the "low" graphics level, the clips switched on in the game, and a source
backup. The P0 notes further down are kept as history.

## P0.5 at a glance

| Outfit (game id) | Clothes | Tinted with the picked colour | Triangles: detailed / low |
|---|---|---|---|
| Panjabi (`bd_panjabi`) | tupi, embroidered panjabi, pajama, sandals | panjabi | 7,720 / 4,197 |
| Lungi (`bd_lungi`) | fotua with short sleeves, check lungi, red gamchha, sandals | fotua | 7,472 / 4,196 |
| School (`bd_school`) | white shirt, tie, trousers, belt, socks, black shoes | trousers and tie | 7,516 / 4,196 |
| Salwar-kameez (`bd_salwar`) | hijab with drape and lace, kameez, salwar, shoes | kameez; hijab as a pastel | 7,196 / 4,195 |
| Frock (`bd_frock`) | frock with puff sleeves over white sleeves, leggings, orna, two plaits with ribbons | frock and ribbons; orna as a pastel | 7,800 / 4,196 |
| School girl (`bd_school_girl`) | white hijab, tunic, white belt, salwar, black shoes | tunic | 6,908 / 4,195 |
| Doel | | | 2,620 / 1,300 |

- Every outfit has the same head, face, hands, body and rig: changing the
  outfit keeps the child. Saved outfit ids and colour indexes are unchanged.
- Files: `assets/premium/characters/kid_<outfit>.tscn` (what the game
  loads), `models/kid_<outfit>.gltf` and `kid_<outfit>_low.gltf`,
  `models/textures/` (shared: `T_Kid_Body` for every outfit, two cloth
  textures, the hijab texture, one trim atlas per outfit), `kid_anims.glb`
  (the 35 clips, shared by every outfit), `doel.glb` and `doel_low.glb`.
- `kid_character.gd` adds the model when the scene is instantiated: the
  low model on the "low" graphics level (2 GB phones), otherwise the
  detailed one; then the shared clips. Only the outfit in use is loaded.
- Fixes: lower legs inside the trousers (no hole at the ankle when a hem
  lifts), fingers held together and a little curled, white cloth painted
  below pure white (no glare), smaller knee lifts in Run and Sprint and
  fuller skirts (the knee stays inside), shoe colours kept inside their
  texture, the trim textures really exported (P0 shipped the boy's trim for
  the girl too).

### Clips switched on in the game

| Where | What the hero or Doel does now |
|---|---|
| Home | waves on arrival; turns to Doel while Doel's voice plays; Doel's beak moves while it speaks |
| Letter intro (maktab) | the hero reads a book |
| Fishing | fishing pose in the boat, cheers on a catch, back to fishing |
| Treasure hunt | kneels and digs once per dig (no restarts), claps when the pot comes up |
| A wrong answer in fishing / treasure | the hero thinks for a moment |
| Mission complete | cheers, then claps; the 3D Doel does a wing celebration; the corner Doel hides so only one Doel is on screen |
| Car, jeep, CNG-style rides | `RideDrive` (seated, hands on the wheel; the hips go on the seat) |
| Bicycle | `Cycling` (seated, pedalling) |
| Boat (dingi) | `Rowing` (seated, pulling the oars) |
| Plane | the hero is hidden in the plane, as before |
| Doel (3D) | flies when moved, lands with wings out, tilts its head now and then while resting |
| Doel (2D corner) | its beak moves while the voice plays |

Not switched on (no place for them yet without new gameplay): Point,
LookAround, Push, Carry, Dance, Swim, Sit/SitDown/StandUp, Sprint, Doel's
Takeoff, Hover, Surprise and Sleep.

### Pictures and videos

- `p05_six_outfits.jpg`: all six outfits side by side (colour 1 each).
- `p05_outfits_in_game.jpg`: lungi at home, school boy and frock at the
  party (one Doel on screen), frock fishing, school girl reading in the
  maktab, lungi at the treasure hunt.
- `p05_rides_seated.jpg`: seated in the jeep, the dingi, on the bicycle and
  in the car (hands on the wheel).
- `p05_lod_detailed_vs_low.jpg`: detailed and low models side by side.
- `p05_portraits.jpg`: the 2D portraits of the new outfits.
- Videos (owner's PC, not in git): `art_source/characters/work/video/p05_animations.mp4`
  (every clip on all six outfits, then Doel) and `p05_gameplay_lungi.mp4`
  (the premium tour with the lungi outfit, with the game's audio).

### Source backup

`art_source/backups/characters_p0.5_2026-12-23_v2.zip` (273 MB): the nine
.blend files, the textures, the scripts, the two UAL packs (CC0), credits,
docs, rebuild steps and SHA-256 sums. art_source is outside git and Godot
does not import it, so none of it goes into the Android game. Keep a copy
off this PC (Drive or a USB stick).

### P0.5 performance (desktop only, measured)

`tests/premium_shots.tscn` on the owner's PC (RTX 3060 Ti, Compatibility
renderer, 1600x900, **vsync off** with `PREMIUM_NOVSYNC=1`, frame time =
average of 60 frames). "Before" is `main` after PR #60 (P0), run from a
separate git worktree; "after" is this branch. Same hero and colour.
**No Android phone was measured.** Run to run, frame time moves by about
±0.3 ms on this PC, so smaller differences mean nothing.

Graphics level **low** (what 2-3 GB phones get), triangles drawn per frame:

| Screen | Girl before → after | Boy before → after |
|---|---|---|
| Home | 96,437 → 92,284 | 95,665 → 92,287 |
| Letter intro | 20,666 → 17,833 | 21,138 → 17,840 |
| Fishing | 28,633 → 27,232 | 28,561 → 27,983 |
| Treasure | 40,867 → 38,034 | 41,269 → 37,973 |
| Mission complete | 37,936 → 33,781 | 38,408 → 33,788 |

On "low" the lighter models cut 1,400 to 4,600 triangles per screen (up to
11 % of the frame). Draw calls (96 to 373), texture memory (26 to 42 MB) and
static memory (87 to 105 MB) did not change, and frame time stayed within
the noise (0.98 to 2.92 ms before, 0.99 to 2.92 ms after).

Graphics level **medium**: the detailed models are a little richer than
P0 (about +900 triangles on a screen with the hero, e.g. home 154,433 →
155,329); draw calls, texture memory and frame time unchanged within noise.

What the numbers say: the characters are not the expensive part. A frame
on "medium" draws 200 to 500 draw calls and 20,000 to 157,000 triangles,
and the hero is 4 to 8 % of the triangles and 4 or 5 draw calls. The
village, trees and props (P1 and P7) are where phone time will be won.

Export size (Android data pack, `--export-pack "Android"`): the character
files are 6.1 MB in this branch against 3.9 MB in P0 (+2.2 MB for six
outfits with two levels of detail, the shared clips, sprites and textures).
The 430 MB of 4K sky pictures in `assets/premium/sky/hdri_local/` stay on
the owner's PC for Blender and the environment work. They are ignored by git
and left out of all three export presets, together with `tests/`, `docs/`,
`tools/`, `art_source/` and `android/`.

**Checked on a real AAB** (debug, built on the owner's PC from a copy of the
project that held the HDRIs): 98.5 MB, of which game data 44.8 MB and the
Godot engine libraries 51.5 MB. None of its 2,499 files is an HDRI, a
Blender source, a backup, a test, a doc or a tool; two marker files planted in
`art_source/` and `tools/` stayed out as well. It includes the owner's
recordings that are not in git yet. A signed release AAB was not built.

### Clothes over legs

`tools/blender/characters/check_clipping.py` counts the points of an inner
layer (trousers, shins) that come out through the cloth over it, over 12
clips. Mean points per clip, before and after this fix: frock 1.4 → 0.8,
salwar kameez 4.0 → 1.1, panjabi 2.3 → 1.3, school girl 1.8 → 1.2. Walk and
run look clean in renders of all three girls' outfits. Known limits: seated
and deep-crouch poses can still show a few points, and the unused `Sprint`
clip shows a hairline on the kameez for two frames. The count is only fair
between shapes with rings at the same heights: rings right above a hem are
counted when the leg is simply seen below the lifted cloth.


---

# P0 notes (PR #60)

Branch `art/p0-characters`. These were the first premium models.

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
