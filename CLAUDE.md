# Tajweed Runner: notes for Claude Code

Godot 4.6.3 game: a 3D runner for 5-7 year olds learning Arabic letters
and reading (Learning Adventure, child mode only), following the Noorani
Qaida book. Owner talks in Bangla (English tech words are fine).

Extreme Adventure (teens/adults) is a separate game now: it lives on the git
branch `extreme/full-game` and is not part of this game. Keep it out of
`main`. Target: smooth on low-end Android phones, AAB under 200 MB.

Start here: `docs/HANDOFF.md` says where the work stands and what comes next.
Update it at the end of every task.

## Current phase: visual overhaul (feature freeze)

- No new gameplay features. Keep all gameplay, controls, learning systems,
  difficulty settings and saved progress exactly as they are.
- Do not make new primitive or code-built models. Code only places,
  colours and animates real models from `assets/premium/`.
- Plan and asset list: `docs/visual-overhaul/` (asset-manifest.md,
  art-direction.md, ui-redesign.md, blender-claude-code-workflow.md).
- Raw downloads go in `art_source/` (not in git, not imported by Godot).
- Every outside file gets a line in `CREDITS.md` (source link + license).
  Only CC0, MIT/OFL or a royalty-free license that allows commercial games.

## Rules

- Work on a new branch and open a pull request; the owner merges.
- Phones and the web use the Compatibility renderer: no SSR, no
  volumetric fog. Fake reflections and beams in shaders.
- Keep collision sizes and lane width (2 m) when swapping a model.
- Before a PR run: `tests/script_check.tscn` (headless),
  `tests/adventure_check.tscn`, `tests/game_feel_check.tscn`,
  `tests/learning_world_check.tscn`, `tests/qaida_check.tscn`,
  `tests/qaida567_check.tscn`.
- Do not change `project.godot` unless the change is needed and explained.
- Keep `docs/PROGRESS.md` (Bangla, what is done, what is open) up to date in
  every PR.
