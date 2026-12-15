---
name: visual-quality-reviewer
description: Use after a visual change to Tajweed Runner to take screenshots, judge them against the art direction and fix what fails, before calling the work done.
---

# Visual quality reviewer

Godot can't open a window in the cloud, so render with xvfb and the
screenshot scene, then look at every picture.

## Take the pictures

```bash
cd <repo>
# Runs in a place with a vehicle: mode:place:vehicle, comma separated.
SHOTS_ONLY=adventure SHOTS_MODES="car:marine_drive:jeep,boat:haor:sail" \
  timeout 400 xvfb-run -a -s "-screen 0 1600x900x24" godot \
  --rendering-method gl_compatibility --path . res://tests/screenshots.tscn > shots.log
# Home in every mode and the garage tabs.
SHOTS_ONLY=garage ... res://tests/screenshots.tscn > shots.log
```

The log carries base64 PNGs between `SHOT name BEGIN` and `SHOT name END`;
decode them to files. A short video: `--write-movie out.avi --fixed-fps 30`.

## Check each picture (fail = fix, then shoot again)

1. Can a child read the three letters at once? Dark glyph, nothing over it.
2. Is the hero and vehicle clearly visible and not behind a button?
3. Washed out or too dark? Sand should look beige, not white; sky blue at the
   top. If white, look for glow, ambient energy or specular on flat ground.
4. Does it look like Bangladesh (palms, shapla, krishnachura, real place)?
5. Anything floating, cut, z-fighting, stretched or pillow-like?
6. Clutter: is the main action (▶ খেলো, the letters) the clearest thing?
7. `grep -E "SCRIPT ERROR|Parse Error"` in the log is empty.
8. Run `tests/script_check.tscn`, `tests/adventure_check.tscn` and
   `tests/game_feel_check.tscn` before a PR.

Report honestly: list what is still code-built or missing, with file names.
