# Two reviewers at once

Each works in a clone of its own, with a save folder of its own, and writes a report of its own. Neither reads the report of the other before its own is finished. Neither changes, commits or pushes anything.

| | Reviewer A | Reviewer B |
|---|---|---|
| Stage | 1 (22 levels) | 2 (24 levels) |
| Guide | `STAGE-01-AUDIT.md` | `STAGE-02-AUDIT.md` |
| First | `WHAT-IS-FIXED.md`: is each line of it true in stage 1? | the same for stage 2 |
| Then | every level, every step, by parts 7 and 8 of the guide | the same |
| At the end | reads B's findings and tries to see the five worst of them for itself | the same with A's |

## Once, in each clone (Git Bash or Linux)

```
git clone --depth 1 --branch audit/stage1-2-fixed https://github.com/Arvi-Saleque/Tarjweed-runner.git audit-a     # B: audit-b
cd audit-a && git rev-parse HEAD                       # write this number into the report
export APPDATA="$PWD/../save-a" LOCALAPPDATA="$PWD/../save-a" XDG_DATA_HOME="$PWD/../save-a"; mkdir -p "$APPDATA"
godot --headless --path . --import                     # Godot 4.6.3; about 10 minutes, errors during this first run are no faults
godot --headless --path . res://tests/script_check.tscn        # has to end with "0 failed"
```

`voice_check` needs a screen (on a server: `xvfb-run -a`, with `--rendering-method gl_compatibility`).

## Reviewer A

```
S1_PART=0/2 godot --headless --path . res://tests/stage1_check.tscn            # and 1/2
VC_ONLY=s1_l01,s1_l02,s1_l03 VC_WHO=errs VC_SPEED=4 godot --path . --resolution 960x540 res://tests/voice_check.tscn      # then the other levels, and the other children (normal, quick, idle)
MI_STAGE=1 MI_PART=0/4 godot --headless --path . res://tests/mix_check.tscn         # 1/4, 2/4, 3/4
MI_STAGE=1 MI_PART=0/4 godot --headless --path . res://tests/help_check.tscn
S1_OPEN=1 godot --path . res://tests/stage1_play.tscn -- --stage1                # play by hand, all levels open (needs a screen)
```

## Reviewer B

```
S2_PART=0/5 godot --headless --path . res://tests/stage2_check.tscn -- --stage2       # to 4/5
VC_ONLY=s2_l01,s2_l02,s2_l03 VC_WHO=errs VC_SPEED=4 godot --path . --resolution 960x540 res://tests/voice_check.tscn
MI_STAGE=2 MI_PART=0/4 godot --headless --path . res://tests/mix_check.tscn
MI_STAGE=2 MI_PART=0/4 godot --headless --path . res://tests/help_check.tscn
WW_ONLY=s2_l05 godot --path . --resolution 1280x720 res://tests/whole_way.tscn         # a whole level in the real screen (needs a screen)
```

At most three or four copies of the game at once on one computer, both reviewers counted together.
