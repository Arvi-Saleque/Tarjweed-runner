# BATCH 07 - speed on cheap Android phones without losing the looks (progress)

Begins by itself when Batch 06 is finished; then STOP. LOCAL ONLY: no push, no store, no signing keys changed, no new software, no new assets, originals (Blender, recordings) never overwritten.
Real work, measured before and after; what looks worse or brings nothing is taken back. Characters, Doel, faces, hijab, Arabic, dots, colours, stories, maps, camera stay. No headless numbers as speed. Desktop is never called Android.

- **7A** benchmark first: renderer, fps average, median, P95, P99, worst stalls, 1 % low, draw calls, objects, primitives, texture/mesh/static/peak memory, nodes, processing nodes, lights, particles, loading, start; hardware, resolution, preset, length written down.
- **7B** quick sweep over all 78 levels; deep look: Home, ants, pond, fireflies, bridge, mango garden, kite, train, fair, library, My Village, finale 1; harbour, market, makers, water wheel, fountain, workshop, tower, moon, secret room, library, farewell; maps of the isles, coral, bamboo, falls, gears, sails, glow, crystal, lantern, cloud, lift, compass, last library, living book, night of the eight isles; also hero page, parents' page, daily, long murakkab, transitions, save.
- **7C** one graphics setting: Auto, Low (30 fps on 3-4 GB), Medium, High; auto by hardware and what is measured, stable, cooldown, changes only at transitions, manual choice wins; UI and Arabic always sharp; changing it resets nothing.
- **7D** draw calls (reference 150 on low, not at any price). **7E** meshes (separate derived files; faces, eyes, hands, hijab kept; both heroes tested in all animations). **7F** textures, materials. **7G** light, shadows, shaders. **7H** particles, weather, water (feedback stays). **7I** CPU, _process, physics. **7J** memory: 30 rounds of Home-stage-level-Home, living book, parents' page. **7K** start about 5 s, change of level about 3 s, no trap in loading. **7L** sound; 3.28: "again" plays the one letter, not all nine. **7M** Android: test APK if the tools are there, own package name. **7N** size of the APK, no development files in it. **7O** before/after pictures alike in all. **7P** all regressions, stress.
- For every bigger change: bottleneck, before, what, files, after, picture, regression, kept or taken back.
- **ZIP**: 01-BATCH07-EXECUTIVE-SUMMARY, 02-BASELINE-PERFORMANCE, 03-BOTTLENECK-ANALYSIS, 04-GRAPHICS-QUALITY-PRESETS, 05-DRAW-CALL-OPTIMIZATION, 06-BLENDER-AND-MESH-OPTIMIZATION, 07-TEXTURE-AND-MATERIALS, 08-LIGHTING-AND-SHADERS, 09-WEATHER-AND-PARTICLES, 10-CPU-AND-PHYSICS, 11-MEMORY-AND-RESOURCE-LIFECYCLE, 12-LOADING-PERFORMANCE, 13-AUDIO-PERFORMANCE, 14-ANDROID-EXPORT-READINESS, 15-APK-SIZE-ANALYSIS, 16-VISUAL-COMPARISON, 17-REGRESSION-RESULTS, 18-REMAINING-BOTTLENECKS, 19-CHANGED-FILES, 20-PHYSICAL-DEVICE-TEST-GUIDE (.md), BATCH07-PROGRESS.md; CSV per level and before/after, tools, logs, sheets low/medium/high.
  Films (12): village low, medium, high; stage 2 city, farewell; stage 3 falls, machines, fireflies, mountain, living book, last night; a long murakkab. Clean ones without numbers, benchmark ones apart. APK apart from the ZIP. Table: Metric | Before | After | Improvement | Where measured | Remaining. Say clearly whether a phone was used.

| Phase | State |
|---|---|
| 7A, 7B | done: `tests/level_perf.gd`, all 651 steps on low, 40 heavy places with times on low and high, before and after |
| 7C | done: Auto, Low, Medium, High (`graphics_settings.gd`, `play_clock.gd`), 15 checks |
| 7D | done: `SmallShapes`, 855 -> 182 in 2.13; over 150 drawings: 53 -> 16 steps |
| 7E | done: lighter copies of the ants' land for low (`tools/blender/lighter.py`) |
| 7F - 7H | measured, nothing else needed; fonts see 7J |
| 7I | done: 3.74 -> 1.77 ms for the slowest place (PC) |
| 7J | done: fonts forget old sizes (387 -> 224 MB after all levels); 30 rounds: no growth |
| 7K | done: Home 2.9 -> 1.2 s (PC), pages fetched behind it |
| 7L | done: 3.28 and 3.25 say one letter again; the five lines of the letter story (1.13) have their own voice back |
| 7M | done: test APK `art_source/TajweedTest_batch07_2026-12-30.apk`, own package, test key; NOT run on a phone |
| 7N | 279 MB, over the 200 MB we want; ways to get there in report 15, need the owner's yes |
| 7O, 7P | done: pictures side by side, 59 of 59 parts and all newer tests clean |
| ZIP | `art_source/tajweed-runner-batch07_2026-12-30.zip` |
