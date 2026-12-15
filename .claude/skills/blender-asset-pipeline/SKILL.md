---
name: blender-asset-pipeline
description: Use when adding or changing 3D models from free kits (Kenney, Quaternius) for Tajweed Runner. Bakes them with Blender (as a Python module) into small vertex-coloured glb files the game can use on phones.
---

# Blender asset pipeline

Kit models come with textures or many materials. The game wants one small
glb per prop with vertex colours, sized in metres and graded to the game's
palette. `tools/blender/bake_kit.py` does that; `tools/blender/bake_all.sh`
bakes every model the game uses, so the result can be made again.

## Set up (once)

- Blender as a Python module (`pip install bpy` in a venv; Blender 4.x/5.x).
- Get the kits from their own sites or a CC0 mirror on GitHub (kenney.nl and
  quaternius.com may block cloud machines). Note the mirror in `CREDITS.md`.

## Run

```bash
QUAT=".../FreeModels by Quaternius" KNAT=".../kenney_natureKit_2.1" \
KTOY=".../Toy Car Kit/Models/GLB format" PY=<venv>/bin/python \
  tools/blender/bake_all.sh
```

## bake_kit.py options

- `--mode prop|vehicle|keep`: props get vertex colours from their materials
  or textures; `vehicle` also puts the main body colour in a "Paint"
  material (the garage repaints it); `keep` keeps animations (fish).
- `--height` or `--scale`: size in metres.
- `--foliage HEX`, `--leaf-hues-only`, `--canopy FRACTION`, `--bark HEX`:
  push leaves to one green, keep petals, colour only the top part, colour
  trunks.
- `--hue-shift`, `--saturate`, `--bevel`, `--smooth`, `--drop names`.

Then register the file in `scripts/world/kit_meshes.gd` (`KINDS`, and
`WIND`, `FAR_KINDS`, `NO_SHADOW_KINDS` if it applies), run
`godot --headless --import`, and check it in `tests/kit_gallery.tscn`
(`KINDS=kit_a,kit_b OUT=dir`).

Blender's "Draco/MeshOptimizer ERROR" lines are harmless.
