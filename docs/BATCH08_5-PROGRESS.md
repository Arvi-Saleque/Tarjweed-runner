# BATCH 08.5 - ready for later stages, without building one (progress)

Begun 2026-12-30, 09:44. Branch `stage3/daily-25`, tag `batch08_5-start` (1b2d6771). LOCAL ONLY: no push. The owner's prompt word for word: `art_source/plans/batches/BATCH08_5-prompt.md` (16 phases, 20 reports, ZIP `tajweed-runner-batch08_5_2026-12-30.zip`).
Hard limits: no Stage 4 (no story, map, lessons, names), Stage 3's ending as it is, no Arabic or voice changed or made, no downloads or accounts, no multiple profiles, no test weakened, no test stage in production. Reports for the owner in simple Bangla, technical ones may be English.

| Phase | State |
|---|---|
| 0 baseline | done: 59/59 regression parts clean on the untouched code; 26 learner-years with the revision as it was |
| 1 audit | list of stage-specific places made; matrix still to be written |
| 2 registry | done, committed (StageDef, StageBook, hooks) |
| 3 educational | with 2: `const TEACHES` in a game, `Skills.declared`; to be written down |
| 4 revision | running |
| 5 ages | the 21 are explained, table to be measured anew |
| 6 child | say-again button, guard, keys: built, to be tested |
| 7 | open |
| 8 parents, clock | clock done; pages for small screens open |
| 9 - 11 | open |
| 12 proof | done: `tests/future_stage_check.tscn` 115 checks, 0 failed |
| 13 validator | done: 37 of 37 broken examples caught |
| 14, 15 | open |

## Diary (every piece of work, the newest last)

- 09:44 begun; tag, prompt saved, baseline regression and simulations started on a copy of the untouched code.
- 10:00 registry: `stage_def.gd`, `stage_book.gd`, `stage_defs/` and about 20 places of the game that ask it now. 645 scripts load.
- 10:20 `tests/future/` (two made-up stages, one switched off) and `tests/future_stage_check`: all 16 integrations, 115/0. `daily_check` 3390/0. Commits 3982270d, 71b10202, cee8a880, 915c50e3.
- Baseline regression: 59/59 parts clean. Baseline of 26 learner-years: once a day the 266 things due pile up; after a year about 106 things were not touched for 60 days, one murakkab waited about 310 days.
- Revision, first idea: a letter found alone inside a murakkab (or behind a shape) is noted as seen (`Mastery.found_inside`), nothing is counted, its turn only waits (`Daily.reason`). Alone it helps little.
- Second idea: when more waits than a week can ask, a second place for what waited longest. Six learner-years (before > after): known in the model 77 > 86, untouched for 60 days 88 > 69, letters missed inside a murakkab 114 > 57, longest wait of a shape 119 > 80 days, of a letter 63 > 40. Not better: the longest wait of a murakkab (250), and what grown-ups see as known (48 > 33).
- The 21 activities with the same hint time (Batch 04 table): a fault of the measuring tool, not of the game. `tests/age_table.gd` read the number while the letters were still being shown; before the first question the help level has its first value (9 s). All 21 are stage 1 games that show letters first. Tool mended; to be measured anew.
- Third and fourth idea for the revision: the place for what waited longest is open to every reason, also to what went wrong long ago (it drowned before). Taken: the fourth (both places). Six learner-years, before > now, after a year: known in the model 77 > 86; longest wait of a murakkab 250 > 123 days, of a shape 119 > 87, of a letter 63 > 46; untouched for 60 days 88 > 75; what grown-ups see as known 48 > 62, wrongly so 2.0 > 1.2. Slightly worse: letters missed inside a murakkab 114 > 124. To be confirmed with all 26 learner-years.
- Phase 6: told parts have a "say it again" button while a line stands there (`scene.gd`, not in the last level of a stage, which is approved as it is); without a recording the words stay as long again. » does nothing in the first 0.7 s (a finger still tapping). The keys of 2.21 take the finger 36 px further on both sides (84 > 156 wide), they look the same.
- Phase 13: `tests/stage_validator` runs; being mended.
- Validator done: the game as it is 0 errors, 0 warnings, 1 thing for people (the list of protected names); 37 deliberately broken stages are all caught. StageBook now refuses a later stage with the name of one that is there (it asked itself for its levels for ever).
- CORRECTION on the 21 activities: the first explanation was only half right, the tool still read 9 s after the change, because these games put their "meet the letters" part into `_next_round`. The level they ask for does differ by age (0 / 2 / 4). Now the robot of stage 1 plays them for the youngest and the oldest and notes the help at the real first question (S1_AGE in `tests/stage1_bot.gd`).
- Phase 8, the clock: `tests/clock_check` (new, a stopwatch of its own, 42/0). The 590 for 600 of Batch 05 is no fault of counting: ten times the app was killed, and each time what is under one whole second is lost (at most 1 s a visit, always in the child's favour; only the background: 600.0 of 600.0). A crash without warning loses at most 15 s. Nothing changed in the game.
