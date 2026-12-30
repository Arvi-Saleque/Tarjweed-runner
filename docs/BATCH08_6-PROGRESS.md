# BATCH 08.6 - final technical corrections (progress)

Begun 2026-12-30, 17:28. Branch `stage3/daily-25`, tag `batch08_6-start` (745f6ead). Local, no push of the code. The owner's prompt word for word: `art_source/plans/batches/BATCH08_6-prompt.md`. ZIP: `art_source/tajweed-runner-batch08_6_2026-12-30.zip`.
Hard limits: no redesign, no change of what is taught, no Arabic audio, no story or film, no Stage 4, nothing new. No error is hidden to make a log clean.

- [x] 1. MultiMesh error: cause proven, mended
- [ ] 2. What is left over at the end: causes, mended, in and out again and again
- [ ] 3. Ages: old names 4-5, 6-7, 8-10; the 21 games at their first question
- [ ] 4. Regression with the raw logs read, 78 levels, speed before and after
- [ ] 5. ZIP, HANDOFF, SESSION-GUIDE, PLAYBOOK, PROGRESS

## Diary

- MultiMesh: `mm.duplicate()` in `place_stage.gd` copies the property `buffer` too. Without a window Godot's dummy renderer keeps no buffer (size 0), the copy already has room for 110, so it complains. Shown in a project of 20 lines, headless and in a window: only headless. Harmless for a player, but in a window the same line fetched the list back from the graphics chip. Now the second one is made like the first (`_many`).
- Left over at the end, three different things: (a) a sound that plays while the game ends (2 resources each; seen headless by every way out, also "leave the game"), (b) a coroutine that waits for the next frame (1 instance, nothing of ours), (c) the real one: the four scripts `mini_game`, `scene`, `story_book`, `ant_path` with four pictures. `AntWorld.walk` kept "what follows" in the ant, and what follows holds the ant: a ring that is never let go, every time 1.4 or 1.21 is played. Mended at its root (`ant_world.gd`, `_led`), and for whoever leaves half-way.
- `tests/whole_way` now also looks after every level whether a script of its games is still held. Two rings of preload taken apart (`revision` - `mk_game`, `certificate_card` - `town_certificate`).
