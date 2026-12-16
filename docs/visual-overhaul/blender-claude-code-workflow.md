# Blender + local Claude Code workflow (Windows PC)

Project folder: `D:\3 - 2\Tarjweed-runner`. Claude Code reads `CLAUDE.md`
in the project root first, so the rules travel with the repo.

## One-time setup (your PC)

1. Blender 4.x from blender.org (free). Note its path, e.g.
   `C:\Program Files\Blender Foundation\Blender 4.5\blender.exe`.
2. Godot 4.6.3 (already installed).
3. Claude Code in a terminal opened in the project folder: `claude`.
4. Make the raw-download folder once: `art_source\` in the project root.
   It is ignored by git and has a `.gdignore`, so Godot never imports it.

## For each asset

1. **Download** the file from the link in `asset-manifest.md` into
   `art_source\<pack name>\`. Read the license on the page; keep the
   pack's license file next to it.
2. **Customise in Blender** (by hand, or ask Claude Code to write and run a
   Blender script):
   - real size in metres; base at y = 0; facing the same way as an existing
     model in `assets/Kit/vehicles/` (open both side by side);
   - vehicles: body, each wheel and glass as separate objects; the body's
     main paint as its own material named `Paint`; lights as emissive
     materials named `HeadLight` and `TailLight`;
   - merge small parts, remove hidden faces, keep within the triangle
     budget (`asset-manifest.md` §7);
   - textures packed to one 1024 px atlas per vehicle.
3. **Export** glTF Binary (`.glb`): +Y up, apply modifiers, include
   materials and textures, **no Draco compression** (Godot cannot read it).
   Save into the `assets/premium/...` folder from the manifest.
   Headless, Claude Code can run:
   `"<blender.exe>" -b <file>.blend --python-expr "import bpy; bpy.ops.export_scene.gltf(filepath='<out>.glb', export_format='GLB', export_apply=True)"`
   Note: `tools/blender/bake_kit.py` flattens textures into vertex colours.
   That was the old flat look; do not use it for premium textured models.
4. **Import in Godot**: open the project, check the model in the import
   dock: Generate LODs on, shadow meshes on; textures VRAM compressed;
   normal maps detected.
5. **Hook it in** (code only places real models, never builds new shapes):
   - cars and rides: `scripts/adventure/vehicle_builder.gd` (`_try_kenney`
     path list, then the code-built function for that ride is retired);
   - nature and props: `scripts/world/kit_meshes.gd`,
     `scripts/world/benchmark_scenery.gd`;
   - Extreme traffic and obstacles: `scripts/extreme/extreme_props.gd`
     (keep each obstacle's collision size);
   - skies, light, post: `scripts/world/environment_effects.gd` presets.
6. **Credit**: one line in `CREDITS.md` (what, path, source link, license).
7. **Test** (PowerShell, from the project folder; `godot` = your Godot exe):
   ```
   godot --headless --path . tests/script_check.tscn
   godot --path . tests/adventure_check.tscn
   godot --path . tests/game_feel_check.tscn
   $env:EXTREME_SEEDS=2; $env:EXTREME_SECONDS=300; godot --path . tests/extreme_check.tscn
   ```
   Then play once on the PC and once on the phone (Remote Deploy) and
   watch the FPS.
8. **Branch + PR**, one PR per batch; you merge.

## A starting prompt for local Claude Code

> Read CLAUDE.md and docs/visual-overhaul/. Feature freeze. Take the
> vehicles row group from asset-manifest.md: I downloaded Kenney Car Kit
> into art_source/kenney_car_kit. Prepare the sedan as the Extreme car with
> Blender (budget in §7), export to assets/premium/vehicles/cars/, hook it
> into vehicle_builder.gd without changing collision or gameplay, add the
> CREDITS line, run the four checks, and open a PR.
