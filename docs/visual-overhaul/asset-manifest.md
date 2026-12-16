# Asset manifest: premium visual overhaul

Feature freeze: this round only replaces how things look and sound.
Gameplay, controls, learning, difficulty and saved progress stay as they are.

Every link below was opened on 2026-12-16 and its license read on the source
page. Download on your own PC (kenney.nl and quaternius.com block cloud
machines). Put raw downloads in `art_source/` (ignored by git and Godot), bake
or customise them in Blender, and only the finished `.glb` / textures go into
the `assets/premium/...` folder named in each row. Add one line per file to
`CREDITS.md` when it goes in.

Licenses:
- **CC0** = free, commercial use, no credit needed (we credit anyway).
- **Royalty-free (Sonniss)** = commercial use in a game is fine, no credit
  needed, never share the sound files on their own.
- **MIT** = keep the author's notice in the file.

## 1. What is low quality now and what replaces it

| Now (file / code) | Problem | Replace with | Priority |
|---|---|---|---|
| CNG, pickup, rickshaw, bikes, scooter, boats: code-built in `scripts/adventure/vehicle_builder.gd` | primitive boxes and tubes | Blender-made models from kit bases (§2, §7) | 1 |
| Jeep, small car, sports car: Kenney Toy Car Kit `assets/Kit/vehicles/toy_*.glb` | toy look, flat vertex colour | Kenney Car Kit cars, re-shaped and textured in Blender | 1 |
| Extreme traffic and props: `scripts/extreme/extreme_props.gd` (code boxes) | prototype | Kenney Car Kit traffic + Quaternius rocks/logs | 1 |
| Road: `scripts/world/road_fx.gd` shader, `assets/road/cobblestone/` | dry, flat, no rain look | Poly Haven asphalt PBR + new wet-road shader | 1 |
| Night headlight: one `SpotLight3D` in `extreme_director.gd` | no visible beam | headlight beam mesh + road light pool + lens glow | 1 |
| Water: `assets/Shaders/Water/water_toon_runtime.gdshader` | artificial | new water shader + CC0 normal maps (§4) | 1 |
| Nitro: white additive boxes in `extreme_director.gd` | too white | Kenney Particle Pack flame/spark textures (already in repo), orange-blue ramp | 2 |
| Trees, bushes, grass: Quaternius / Kenney baked to vertex colour (`assets/Kit/nature/`) | flat prototype look | Quaternius Stylized Nature MegaKit (textured, wind-ready) | 1 |
| Hills: `assets/Environment/big hills/*.glb` | simple geometry | Quaternius MegaKit rocks + Poly Haven rock textures, layered far hills | 2 |
| Clouds: Quaternius Cloud Pack `assets/Kit/sky/` | simple blobs | HDRI sky (Poly Haven, Pure Sky) + a few soft cloud cards | 2 |
| Hero: Rig_Medium GLTF (`assets/Characters/Animations_GLTF/`) | adult proportions, plain | Quaternius Universal Base Characters (Teen) re-proportioned to a child + outfit in Blender | 2 |
| UI: candy buttons drawn in code (`scripts/ui/kid_ui.gd`), Extreme launcher panels | settings-panel look | Kenney UI Pack (CC0) 9-slice art + new layouts (`ui-redesign.md`) | 1 |
| Extreme sounds: made in code (`scripts/extreme/extreme_audio.gd`) | synthetic | recorded engine, wind, rain, thunder, whoosh loops (§6) | 2 |

## 2. 3D models

| Need | Source (license) | Files to take | Format | Destination |
|---|---|---|---|---|
| Cars: sedan, van, police, ambulance, fire truck and more + 8 wheels, crash debris | [Kenney Car Kit](https://kenney.nl/assets/car-kit) (CC0, 45+ models) | the glTF/glb models | glTF/glb | `assets/premium/vehicles/cars/` |
| Trees, bushes, grass, flowers, rocks | [Quaternius Stylized Nature MegaKit](https://quaternius.com/packs/stylizednaturemegakit.html) (CC0; 81 models free, full 110 is "Pro" for $9.99, optional) | trees, bushes, grass clumps, rocks, flowers | glTF | `assets/premium/nature/` |
| Child hero base (humanoid rig) | [Quaternius Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html) (CC0, Teen proportions, humanoid rig) | Teen female + male, glTF | glTF | `assets/premium/characters/` |
| Big rocks, boulders | Poly Haven models (CC0), e.g. the boulder already in `assets/Obstacles/GiantRock/` | 1K textures | glb | `assets/premium/environment/rocks/` |
| CNG, rickshaw, nouka (boat), Bangladeshi bike | no CC0 premium model exists. Options: (a) model in Blender from Kenney Car Kit parts and Quaternius props (free, our own); (b) a "Royalty Free" model from CGTrader, e.g. [Bangladeshi Rickshaw (free)](https://www.cgtrader.com/free-3d-models/vehicle/bicycle/bangladeshi-rickshaw): its page says only "Royalty Free License (no AI)", so read the full license on the download page first | — | blend/fbx → glb | `assets/premium/vehicles/bd/` |

## 3. Textures and skies

| Need | Source (CC0) | Files | Destination |
|---|---|---|---|
| Road asphalt (dry + base for wet) | [Asphalt 02](https://polyhaven.com/a/asphalt_02), [Worn Asphalt](https://polyhaven.com/a/worn_asphalt) | 1K: diff, nor_gl, rough (jpg/png) | `assets/premium/textures/road/` |
| Race road (Extreme) | [Asphalt Track](https://polyhaven.com/a/asphalt_track) | 1K diff, nor_gl, rough | `assets/premium/textures/road/` |
| Sand, rocky ground | [Beach & Coastal Sand](https://polyhaven.com/textures/ground-terrain/sand/beach-coastal-sand), [Rocky Terrain 03](https://polyhaven.com/a/rocky_terrain_03) | 1K diff, nor_gl, rough | `assets/premium/textures/ground/` |
| Grass, mud | [ambientCG Grass 001](https://ambientcg.com/view?id=Grass001), [Ground 037](https://ambientcg.com/view?id=Ground037) ([license](https://docs.ambientcg.com/license/)) | 1K-JPG zip | `assets/premium/textures/ground/` |
| Day sky (Learning) | [Kloofendal 48d Partly Cloudy (Pure Sky)](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) | 2K .hdr (or .exr) | `assets/premium/hdri/` |
| Storm / overcast sky (Extreme) | [Kloofendal Overcast (Pure Sky)](https://polyhaven.com/a/kloofendal_overcast_puresky) | 2K .hdr | `assets/premium/hdri/` |
| Dusk / sunset | [Qwantani Sunset (Pure Sky)](https://polyhaven.com/a/qwantani_sunset_puresky) | 2K .hdr | `assets/premium/hdri/` |
| Night | [Qwantani Night (Pure Sky)](https://polyhaven.com/a/qwantani_night_puresky) | 2K .hdr | `assets/premium/hdri/` |

Poly Haven license: <https://polyhaven.com/license> (CC0).

## 4. Shaders (we write them; references only)

| Shader | Reference (license) | Note | Destination |
|---|---|---|---|
| Water | [Stylized Water for Godot 4.x](https://godotshaders.com/shader/stylized-water-for-godot-4-x) (MIT) | uses depth and screen textures: test on the phone (Compatibility renderer) before keeping; fallback = our own version without them | `assets/premium/shaders/water.gdshader` |
| Wet road | our own | puddle mask + darker albedo + low roughness + scrolling rain ripples + sky/headlight reflection streaks (no SSR in Compatibility) | `assets/premium/shaders/road_wet.gdshader` |
| Headlight beam, light pool | our own | additive cone mesh, fades with distance; light pool decal on road | `assets/premium/shaders/headlight_beam.gdshader` |
| Foliage wind | existing (`scripts/world/nature_fx.gd`) | keep, move to the new textured trees | — |

## 5. UI art

| Need | Source (license) | Files | Destination |
|---|---|---|---|
| Buttons, panels, sliders, checkboxes (9-slice) | [Kenney UI Pack](https://kenney.nl/assets/ui-pack) (CC0, 430 files) | PNG (Default + Double size) | `assets/premium/ui/kenney_ui/` |
| Adventure panels (already in repo) | Kenney UI Pack Adventure (CC0) | `assets/UI/kenney_adventure/` | keep |
| Fonts | Baloo Da 2, Noto Sans Bengali, Noto Naskh Arabic (OFL, already in repo) | — | keep |

## 6. Audio

| Need | Source (license) | Files | Destination |
|---|---|---|---|
| Engine loops (car, bike, CNG, boat motor), wind, rain, thunder, tyre, whoosh, crash | Sonniss GameAudioGDC bundles (royalty-free, commercial OK, no credit; [license summary](https://licenseorg.com/guide/music-audio/sonniss)) | 5-10 s seamless loops, 44.1 kHz | `assets/premium/audio/extreme/` |
| UI clicks, rewards | Kenney Interface Sounds (CC0, already in repo) | — | keep |
| Extra one-shots | Freesound.org, only files whose page says CC0 | ogg | `assets/premium/audio/` |

Audio formats: loops as `.ogg` (set Loop on import), short one-shots as `.wav`.

## 7. Budgets (phone: OnePlus 9, Compatibility renderer)

- Player vehicle: 3-6k triangles, one 1024 px texture atlas (albedo + ORM), body paint in its own material slot so the garage can recolour it.
- Traffic / props: under 2k triangles, 512 px atlas, shared materials.
- Trees: 300-1.5k triangles; 2 LODs or a billboard for far rows.
- Textures: 1K for ground and road, 2K only for HDRI; import as VRAM compressed (ETC2/ASTC, already set in `project.godot`).
- Whole-screen draw calls: aim under 300 on the phone.
