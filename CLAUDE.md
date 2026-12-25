# Tajweed Extreme: notes for Claude Code

Godot 4.6.3 game for teens and adults: an endless survival run through 33
real places of Bangladesh, on foot or by car, bike, boat and plane. No
letters, no lessons. Owner talks in Bangla (English tech words are fine).

The children's game (Tajweed Runner, letters and the Noorani Qaida) is a
different game: it lives on `main`. Nothing of it belongs here, and nothing
of this game goes to `main`. `tests/script_check.tscn` fails if its folders
come back. An asset both games need is copied, never shared.

## Where things are

- `scenes/main_menu.tscn`: the start screen (`scripts/extreme/extreme_launch.gd`).
- `scenes/game.tscn`: a run; `scripts/extreme/extreme_stack.gd` adds the
  director, bending world, sound, HUD and end screen.
- `scripts/extreme/`: rules, maps, hazards, garage, sky, sound.
- `scripts/world/`, `scripts/player/`, `scripts/adventure/`: the scenery,
  the player and the rides.

## Rules

- This game's base branch is `extreme/own-app`, not `main`. Work on a new
  branch and open a pull request into it; the owner merges.
- Phones use the Compatibility renderer: no SSR, no volumetric fog. Fake
  reflections and beams in shaders.
- Keep collision sizes and lane width (2 m) when swapping a model.
- No code-built models: place and animate real models from `assets/`.
- Every outside file gets a line in `CREDITS.md` (source link + license).
  Only CC0, MIT/OFL or a royalty-free license that allows commercial games.
- Before a PR run `tests/script_check.tscn` (headless) and
  `tests/extreme_check.tscn` for each of EXTREME_RIDES=runner, car, bike, boat
  (the plane is checked in all of them).
- Package `com.effytech.tajweedextreme`. Own saves (`Tajweed Extreme`).
- Keep `docs/PROGRESS.md` (Bangla) up to date in every PR.
