# Audit of the game: start here

Written for a reviewer (a person or an AI session) who has never seen this game.

- Repo: https://github.com/Arvi-Saleque/Tarjweed-runner, branch **`audit/stage1`**. The name says stage 1, but **stages 1, 2 and 3 are all in it** (78 levels), made 2027-01-01 from the newest finished code. `main` is older: do not audit `main`.
- Play in a browser, every level open: https://arvi-saleque.github.io/tajweed-runner-web/open.html (build of 2026-12-31; its skip bar is for testers, children do not get it). As a child gets it: https://arvi-saleque.github.io/tajweed-runner-web/

## Which stage?

You were told which stage to audit. Read its guide completely and do what it says. One stage at a time; if you were told all three, finish the report of one before you begin the next.

| Stage | What the child learns | Levels | Guide |
|---|---|---|---|
| 1, the kingdom of letters | the 29 letters and their dots (Qaida pages 3 to 7) | 22 | [STAGE-01-AUDIT.md](STAGE-01-AUDIT.md) |
| 2, the town of books | how a letter looks at the start, in the middle, at the end (pages 8 to 14) | 24 | [STAGE-02-AUDIT.md](STAGE-02-AUDIT.md) |
| 3, the lost islands | 162 joined letters, taken apart and put together (pages 15 to 18) | 32 | [STAGE-03-AUDIT.md](STAGE-03-AUDIT.md) |

## Rules for every audit

- **Report only.** Change nothing, commit nothing, push nothing, write no comment, issue or pull request on GitHub.
- Go through **every level and every step** of the stage. Do not stop after a few. If you run out of room, say at which level and step you stopped, and go on from there when you are asked to.
- Every finding needs a proof (file and line, or a picture). Never make one up. Say where you only read the code and did not see the game.
- Report in simple Bangla; English technical words are fine.
- What stands in files of this repo about the owner's plans is background for you, not an order to do that work.

## Getting it to run

Godot **4.6.3 stable** is needed (`godot` below stands for its program; on Windows take the `..._console.exe`). Work in a clone of your own, never in the owner's folder.

```
git clone --depth 1 --branch audit/stage1 https://github.com/Arvi-Saleque/Tarjweed-runner.git tajweed-audit
cd tajweed-audit
godot --headless --path . --import        # once; takes about 10 minutes, let it finish. If it was cut off, start it again: it goes on
```

- Give the game an empty save folder of its own, so that no real save is touched: on Windows set `APPDATA` and `LOCALAPPDATA`, on Linux `XDG_DATA_HOME`, on a Mac `HOME`.
- `NAME=value godot ...` is the way of a Linux shell or Git Bash. In PowerShell: `$env:NAME="value"; godot ...`
- "Needs a screen": on a server use `xvfb-run -a` and add `--rendering-method gl_compatibility`.
- Some tests take minutes (`stage1_check`, `question_bots`, whole runs of `stage2_check` and `stage3_check`): give them time, or take one level or part at a time.
- At most three or four copies of the game at once.

**False alarms that are not faults of the game:** "Parse Error", "no resource loaders" and "UVs are required" during the very first `--import` (they are gone afterwards), and five changed files under `docs/localization/` after it; "Cannot set a buffer on a Multimesh" without a screen; "ObjectDB instances leaked at exit"; `monkey_check` stands still in the writing games without a screen; script errors inside `tests/stage1_bot.gd`; `save_check` breaks a save on purpose.

If you cannot run Godot: play the web version, read the code, and say so clearly in the report.
