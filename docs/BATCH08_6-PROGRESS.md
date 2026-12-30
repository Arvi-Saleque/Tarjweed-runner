# BATCH 08.6 - final technical corrections (progress)

Begun 2026-12-30, 17:28. Branch `stage3/daily-25`, tag `batch08_6-start` (745f6ead). Local, no push of the code. The owner's prompt word for word: `art_source/plans/batches/BATCH08_6-prompt.md`. ZIP: `art_source/tajweed-runner-batch08_6_2026-12-30.zip`.
Hard limits: no redesign, no change of what is taught, no Arabic audio, no story or film, no Stage 4, nothing new. No error is hidden to make a log clean.

- [x] 1. MultiMesh error: cause proven, mended
- [x] 2. What is left over at the end: causes, mended, in and out again and again
- [x] 3. Ages: old names 4-5, 6-7, 8-10; the 21 games at their first question
- [ ] 4. (59 of 59 parts and the newer tests clean; 78 levels, speed and old logs running: `after086.log` in Temp) Regression with the raw logs read, 78 levels, speed before and after
- [ ] 5. ZIP, HANDOFF, SESSION-GUIDE, PLAYBOOK, PROGRESS

## Diary

- MultiMesh: `mm.duplicate()` in `place_stage.gd` copies the property `buffer` too. Without a window Godot's dummy renderer keeps no buffer (size 0), the copy already has room for 110, so it complains. Shown in a project of 20 lines, headless and in a window: only headless. Harmless for a player, but in a window the same line fetched the list back from the graphics chip. Now the second one is made like the first (`_many`).
- Left over at the end, three different things: (a) a sound that plays while the game ends (2 resources each; seen headless by every way out, also "leave the game"), (b) a coroutine that waits for the next frame (1 instance, nothing of ours), (c) the real one: the four scripts `mini_game`, `scene`, `story_book`, `ant_path` with four pictures. `AntWorld.walk` kept "what follows" in the ant, and what follows holds the ant: a ring that is never let go, every time 1.4 or 1.21 is played. Mended at its root (`ant_world.gd`, `_led`), and for whoever leaves half-way.
- (Taken back: a guard in `tests/whole_way` that looked whether scripts stay loaded. Godot keeps every script it has loaded once, even one of three lines: it proves nothing.) Instead a mark is put into the book of every animal and person, and after the level all marks must be gone: old code 18 ants held in 1.4, new code none. Two rings of preload taken apart (`revision` - `mk_game`, `certificate_card` - `town_certificate`).
- Two animals that greet each other stand in each other's book (`friend`): left at that moment neither was ever let go. Mended in `animals.gd`.
- "process_frame on null" (2 SCRIPT ERRORs each time a run is left early): the old scene was taken out of the tree one frame before it was freed. Mended once for all in `SceneManager._before_the_change`.
- The four pictures (349,524 bytes each) at the end of old logs: Godot 4.6.3 leaves the two light pictures of a sky for ever when the sky is freed before it was drawn once. Every writing step does that (builds the maktab, throws it away, builds its own place). Shown in 20 lines: 20 times = 12.7 MB. `Stage3D` now holds a new sky until one picture was drawn.
- My own fault, found by the exit codes: the first version of that used a lambda on a signal of the engine, and the game crashed at its end (139) when nothing was drawn any more. Now a static function; `env.sh` and `win2.sh` print every exit code above 1.
- My own fault: the new test was first written over the old `exit_check`; the old one is back unchanged, the new one is `ends_check`.
- Plants with a wrong name on the roads of stages 2 and 3 (bush_pink, flower_pink, flower_purple, flower_yellow) were never drawn and only warned. Right names, same sizes.
- Ages: all 21 games opened with six names of ages (126 times). 16 ask: help after 6, 9, 14 s, old names just like the new ones. 5 have no question at all (`meet_only`: 1.6 water_leaves, 1.12, 1.13, 1.14, 1.15 flag_letters). Batch 08.5 said the other 13 "run through the same line": for these five that was wrong.
- 18:1x regression started on the frozen copy (59 parts, then the newer tests).
