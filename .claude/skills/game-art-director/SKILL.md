---
name: game-art-director
description: Use before changing how Tajweed Runner looks (scenery, models, colours, light, UI art, letter tiles, home or garage). Gives the art direction and the rules for a new visual so it matches the benchmarks.
---

# Game art director (Tajweed Runner)

The game is for 5-7 year old children in Bangladesh learning Arabic letters.
The look is a **bright, soft, toy-like diorama of Bangladesh**: rounded
low-poly shapes, clear colours, soft shadows, gentle movement. Reference
games are used only for their level of polish, never for their characters,
art or levels.

## Benchmarks (match these before going wider)

- Car: Cox's Bazar Marine Drive (`scripts/world/benchmark_scenery.gd`,
  `plan_marine_drive`; road and kerbs in `scripts/world/road_fx.gd`).
- Boat: Tanguar Haor (`plan_haor`, water in `scripts/world/nature_fx.gd`).
- Home: `scripts/ui/showcase_world.gd`. Garage: `scripts/ui/showroom_world.gd`.
- Letter tiles: `scripts/world/listen_gate.gd` (`_get_tile_mesh`).

New places copy a benchmark's recipe; don't spread a half-finished look to
every place at once.

## Rules

1. **Bangladeshi first**: palms, krishnachura (red), radhachura (yellow),
   shapla (pink water lily), bamboo, rickshaw and CNG colours, paddy green.
   Place names are real (Cox's Bazar, Sylhet tea garden, Barishal guava,
   Tanguar Haor).
2. **Readable letters beat everything**: the Arabic glyph is dark (#1E3A2A)
   on cream, large, never covered by effects, never stretched. Ambient sound
   must never cover a letter's sound.
3. **Colour**: saturated but not neon. Grass 4E9A3A-7BBF4E, sand C7A875,
   water deep 0D4D66 to shallow 2A8C8C with white crests, sky 2F7DCC to
   A8D2EC. One accent colour per lane (blue 2F80ED, orange F2994A, purple
   9B51E0).
4. **Light**: ACES tonemap, white 6, ambient colour 0.5-0.7, one warm sun
   with soft shadows. No glow or bloom on the whole frame (it washes the
   picture out in Compatibility); glow only on small things (rings, gems).
5. **Shapes**: rounded, chunky, bevelled edges catch a line of light.
   Thin bevelled tiles, not pillows. No sharp spikes near the child.
6. **Movement**: everything alive moves a little (wind sway, bobbing boat,
   leaping fish, drifting clouds), slowly. No flashing, no shaking camera.
7. **Assets**: free and commercially usable only (CC0 best: Kenney,
   Quaternius, Poly Pizza CC0). Note every file in `CREDITS.md`. Bake through
   `tools/blender/bake_all.sh` (see the blender-asset-pipeline skill).
   Never call a placeholder premium: say what is code-built.
8. **Phones**: gl_compatibility. MultiMesh for repeated props, no shadows on
   flowers, grass and lilies, Low graphics turns off shadows, glow and
   sparkles.
