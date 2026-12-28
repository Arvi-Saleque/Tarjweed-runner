---
name: tajweed-runner-verify
description: Run, screenshot and error-check Tajweed Runner with its own test scenes (tests/script_check.tscn, tests/screenshots.tscn) on Godot 4.6.3. Use before and after any change to see the game working, take gameplay pictures or look for script errors.
---

# Tajweed Runner: run, screenshot, check errors

These steps reuse the repo's own test scenes. They change nothing in the game.

## Godot
Godot 4.6.3 stable (project.godot features "4.6", Forward Plus).
Official Linux build, as CI uses it:
`https://github.com/godotengine/godot-builds/releases/download/4.6.3-stable/Godot_v4.6.3-stable_linux.x86_64.zip`

## 1. Import (first run, or after pulling new assets)
`godot --headless --path . --import`

## 2. Script and screen check (no display needed)
`godot --headless --path . res://tests/script_check.tscn`
Pass: the log says `script_check: N scripts loaded, 0 failed` and has no `SCRIPT ERROR`.
Known noise under the headless dummy renderer: `Parameter "material" is null`
(material_get_instance_shader_parameters), leaked ObjectDB / resources at exit.

## 3. Gameplay screenshots (needs a display; in the cloud use xvfb)
`xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-method gl_compatibility --path . res://tests/screenshots.tscn > shots.log`
The scene opens the kid screens and short rain/storm/festival runs and prints each
picture as base64 between `SHOT <name> BEGIN` and `SHOT <name> END`, one chunk per
line, each line starting with `B64 `. Decode: join the chunks without the `B64 `
prefix, then base64-decode to a 960x540 PNG.
Then grep the log for `SCRIPT ERROR` and `ERROR:`.

## Notes
- tests/ is left out of every export (export_presets.cfg exclude_filter).
- godot-qa-release's `scripts/inspect_godot_viewport.py` expects a `--qa` hook in the
  game that this project does not have; use step 3 instead. Its checklists still apply.
- Skills here mention other skills that are not installed (asset generators,
  other engines); ignore those links.
- Real touch feel, sound and phone speed are checked only by the owner on the
  Windows PC and the Android phone.
