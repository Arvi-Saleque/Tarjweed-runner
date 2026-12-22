# Visual overhaul: start here

Checked on 2026-12-16: every merged PR (#9 to #37) is on `main`. On main:
script_check 164/0, adventure_check 76/0, game_feel_check 14/0,
extreme_check 76/0 (car, 2 seeds x 5 min, live run included).
Open and unmerged: #18 (lighter web rendering, optional) and #27
(agent skills, already partly in `.claude/skills/`).

Files:
- `asset-manifest.md`: what to replace, exact downloads, licenses, folders.
- `art-direction.md`: Learning vs Extreme look, and the build order.
- `ui-redesign.md`: home, garage, Extreme launcher.
- `blender-claude-code-workflow.md`: Blender and local Claude Code steps.
- `characters/`: the P0 batch (premium boy, girl and Doel): how they are
  built, animation list, counts, before/after pictures, performance.

## Technical blockers

1. **Renderer.** Phone and web use Compatibility (`project.godot` sets it
   for mobile; the desktop default is Forward+, so the PC can look better
   than the phone). No screen-space reflections or volumetric fog there:
   wet roads and headlight beams must be shader tricks. Decide whether the
   PC should also run Compatibility so what you test is what kids see.
2. **Phone speed not measured.** OnePlus 9 FPS has never been checked;
   measure it before and after the first premium batch.
3. **Bangladeshi rides.** No CC0 premium CNG, rickshaw or nouka exists;
   they need Blender work (or a royalty-free model after reading its full
   license).
4. **Water shader** with depth/screen textures needs a phone test; keep a
   fallback.
5. **Downloads.** kenney.nl and quaternius.com block cloud machines, so
   packs are downloaded on the PC.
