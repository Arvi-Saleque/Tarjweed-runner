# BATCH 08.5 - ready for later stages, without building one (progress)

Begun 2026-12-30, 09:44. Branch `stage3/daily-25`, tag `batch08_5-start` (1b2d6771). LOCAL ONLY: no push. The owner's prompt word for word: `art_source/plans/batches/BATCH08_5-prompt.md` (16 phases, 20 reports, ZIP `tajweed-runner-batch08_5_2026-12-30.zip`).
Hard limits: no Stage 4 (no story, map, lessons, names), Stage 3's ending as it is, no Arabic or voice changed or made, no downloads or accounts, no multiple profiles, no test weakened, no test stage in production. Reports for the owner in simple Bangla, technical ones may be English.

| Phase | State |
|---|---|
| 0 baseline, 1 audit, 2 registry, 3 educational | done |
| 4 revision, 5 ages, 6 child, 7 holy names | done |
| 8 parents and clock, 9 saves, 10 words and voices | done |
| 11 performance | counts and memory done; frame times to be measured alone |
| 12 proof, 13 validator, 15 handbook | done |
| 14 regression | 59/59 clean, 15 newer tests clean; languages, random touches, questions still running |
| ZIP | open |

## If the work stops here: what is left, in this order

1. `cat C:/Users/Arvi_Salek/AppData/Local/Temp/tajweed_b/reg085_more.log`: each line must say 0 failed. If that folder is gone: `bash art_source/session_tools/batch/setup.sh`, then `reg085.sh` (about an hour).
2. Alone, nothing else running: `p7t.sh <copy> p85 low`; compare with `art_source/batch07_2026-12-30/data/heavy_places_low_before_after.csv`.
3. Write the reports 13, 16, 18, 19, 01 into `art_source/batch08_5_2026-12-30/` (all others are there), add the diary, the validation scripts (`tools/`), a patch of the code (`git diff batch08_5-start -- scripts tests tools`).
4. ZIP with `zipit.py` as `art_source/tajweed-runner-batch08_5_2026-12-30.zip`; tag `batch08_5-code`.
5. Delete the Temp folder `tajweed_b`. No push.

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
- Revision confirmed with all 26 learner-years (same seeds, before > now, after a year, mean of all kinds of learners): longest wait of a murakkab 257 > 141 days, of a shape 148 > 117, of a letter 94 > 82; seen within 90 days: murakkab 85 > 97, shapes 57 > 60; known in the model 50 > 55; what grown-ups see as known 31 > 39, wrongly so 1.7 > 1.0. Worse: letters missed inside a murakkab 99 > 114. No longer: a little adventure is as short as before (0.9 min). Whoever never opens it (skips) gets nothing back: 266 of 266 wait. Three a day: nothing is left untouched for 60 days.
- The 21, settled: at their real first question the youngest get help after 6 s where the table said 9 s (1.1 and 1.2 signs, 1.3 three_fish, 1.5 water_leaves). The game was right, the table was wrong. (Where the robot has answered well before, 9 s: that is the adaptive help.)
- Phase 10: `py -3 -X utf8 tools/check_language.py`, one command for texts, voices and the seal over the 378 Arabic recordings (45 s, 0 errors). Numbers against Batch 08: all the same, only 4,384 texts now (one new: the short tab name "Stage %s"), so 4,389 entries. A changed Arabic file is caught (tried with a copy, put back).
- Phase 7: one rule for what must stay whole, for all later stages: a game that takes things apart, hides or shows them wrong says `const BREAKS := true`, and then nothing protected gets into it, whatever its level says (MiniGame, StageBook.is_protected). The checking tool blames a level that names a protected thing for such a game. The three stages keep their own lists as they were. 3.13: the letters of محمد (mk_17_1_2) are set in their order on a clean leaf ("গিয়ারের তালা", mk_lock), after it was seen whole; the eight murakkab that are names of Allah are never set, they stay whole and their letters light up. Not changed: whether محمد may be set letter by letter is for an alim.
- The 21, at the real first question: `signs` 6 s for the youngest, 14 s for the oldest; `three_fish` 6 / 14; `water_leaves` 6 / 14; the later ones 9 / 16 (the adaptive help had moved one step, for both). The robot stops where one writes with the finger (needs a window), so not every one of the 21 was reached; all 21 set their help in the same line (MiniGame._next_round).
- Phase 8, pages: five stages (two made up) fit on the path page and the first page, 960x540, both languages, looked at. Five English texts made shorter (they were tiny on a small phone).
- Phase 4, growth: a made-up stage of 100 or 300 things behind the three. One adventure a day (about 5 questions) cannot carry it, whatever the choosing: with 100 more, 151 of 366 things are untouched for 60 days (before the change 149), but the longest wait of a murakkab is 155 days instead of 310. With 300 more: 345 of 566. Three a day carry 100 more: 0 untouched (before 17). So a later stage has to bring the older things back in its own levels ("review"), the little adventure alone is not enough.
- Handbook written: `docs/FUTURE-STAGES.md`. A later stage shows a miss again in a game of its own ("mend") or not at all.
- Phase 11: all 651 steps on Low again: draw calls the same (mean 76.7, most 218), triangles the same. Found on the way: my own new `preload` in `scene.gd` made a ring of scripts and kept 6.6 MB for ever; taken out, memory after loading the level screen is again what it was (106.7 against 106.8 MB). A test watches it now. Mean texture memory looked 21 MB higher; from a fresh start five places give the very same numbers before and after, so it is the way the levels were shared out among the windows; being measured with the old code.
- `tools/asset_report.py`: 243 MB of the APK by kind and folder; only 3.7 MB have no user anybody can find, 1.2 MB lie there twice. Voices 67 MB, pictures 103 MB, models 67 MB. Deleting would not bring the APK under 200 MB.
- Frame times of the heavy places thrown away: other tests ran beside them. To be measured once more, alone, after the regression. Regression started 12:4x on the frozen copy (59 parts, then the newer tests, two seeds for the questions).
- Phase 6: 95 lines of the tales have no Bangla voice yet; 33 of them went away before a slow reader is through (1.9 s at most). `scene.gd` now lets a line without a recording stand as long as reading takes; lines with a voice and the last level of each stage keep their time. Reports 02 to 06 written.
- Reports 02 to 12, 14, 15, 17, 20 written; HANDOFF, SESSION-GUIDE, PLAYBOOK, PROGRESS brought up to date. Still to come: 13 (memory with the same division), 16 (regression), 18, 19, 01, films, ZIP, Temp cleaned.
- Film of what is new (100 s, `tests/batch085_film`), pictures of the say-again button and the keys. Regression: 57 of the 59 parts clean so far.
- Memory settled: with the same division of the levels the texture memory of old and new code is the same to the tenth (114.8 and 139.0 MB in two of the five parts), draw calls too. Nothing of Batch 07 was lost.
- Regression: 59 of 59 parts clean. Newer tests so far: parents 269, time 61, rest 26, save 397, Arabic 1,936, old saves 473, daily 3,390, clock 42, batch07 15, future stage 121, skills 669, way 294, positions 74,520: all 0 failed.
- Film taken again (54 s): the first one showed that the test's finger missed; in the new one the keys of 2.21 go in when touched beside them, and the made-up level is played to its three stars.
- Queued one after the other: every step in English (`enl2.sh`), the whole way of 78 levels (`ww2.sh`, windows), then the frame times alone (`p7t.sh ... p85b`). Reports 18, 19 and the lists for phone, children, alim written.
- Report 13 written (times still to be filled in at @@TIMES@@).
- Reports 01 written (the line of the tests at @@TESTS@@ still to be filled in). Own changes read once more: nothing found. A test APK is being built out of the copy `new` to see that no test stage gets into it.
- New test APK `art_source/TajweedTest_batch08_5_2026-12-30.apk` (277 MB, own package name, for the phone test): 8,828 files, none from `tests/`, no made-up stage. HANDOFF and guide point to it now.
- Random touches (monkey), parts 0 to 5 and 7: only games where one writes with the finger stand still, as in Batch 08 (they need a window); to be played in a window afterwards.
- Random touches complete: 10 parts; the 19 writing games that cannot be played without a window were played in one: 38 passed, 0 failed. Now running: questions in both languages with two seeds (12 parts).
- Questions: 94,283 from two seeds, Bangla and English the same to the byte, nothing wrong. Report 16 written; the rows for every English step and the whole way (@@REST@@) follow.
- Every step in English: 9 of 10 parts done, 0 failed. Next: the whole way in windows.
- The say-again button looked at in nine told parts on a wide screen: covers nothing; not there in 3.32, as wanted.
- Every step in English: 10 parts, pages, switching: 0 failed. The whole way of 78 levels runs now (26 parts, 4 windows), then the frame times alone.
- Whole way: 308 passed, 4 failed, all four in 1.18 (`s1_l20`, `letter_search` stood still, part 17 of 26). Being looked into: a chance of the robot, or a fault?
- 1.18, found by the whole way: a real fault, older than this batch. When a frame takes 0.1 s or longer (a very slow phone, or the quick time of a test) the hero stepped past the card and to and fro for ever. `letter_search.gd`: never past the goal. New test `slow_walk_check`: old code 10 of 45 ways fail, new code 45 / 0. The other walkers (cart, village, boats) already stop at their goal.
