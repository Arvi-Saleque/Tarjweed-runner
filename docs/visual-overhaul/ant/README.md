# Stage 1, step 1: the ant and its world

![The ant's world](ant_world.jpg)

Made on 27 December 2026 after the owner's visual target (kept on the owner's
PC, `art_source/plans/gpt_7_stage_01_visual_target.png`). Taken from it: the
wheel's rut that runs into the distance, the cart of the fair out of focus at
its end, sugar like a rough crystal, dew on blades that hang over the eye.

Used by the opening, the story of level 1.4 (its second land, `valley`) and the
two ant games. By itself: `tests/ant_world.tscn`.

- `tools/blender/ant/world.py`: the earth, grass, clover, mushrooms, flowers,
  ants' house and the far picture. Cycles works out the light and keeps it in
  `T_Land.jpg` and in the corner colours of `ant_green.glb`.
- `tools/blender/animals/build_animals.py -- ant export blend`: the ant, our
  own model. Clips: idle, look, walk, carry, hold, cheer.
- `scripts/learning/stage/ant_world.gd`: puts it together in a Stage3D. Wind,
  dew, sugar and the row of ants move on the graphics chip.
- Editable files: `art_source/ant/work/ant_world.blend`, `art_source/animals/work/ant.blend`.

Cost: 8 draw calls on High and Low, about 180,000 triangles, no real-time
shadow. **No phone measured yet.**

![Low and High](low_vs_high.jpg)
