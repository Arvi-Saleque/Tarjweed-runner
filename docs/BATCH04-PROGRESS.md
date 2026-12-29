# BATCH 04 - personalised learning, adaptive help, spaced revision (progress)

Branch `stage3/daily-25`, checkpoint tag `batch04-start` (3999c84e). LOCAL ONLY: no push, no pull request.
Order: 4A baseline, 4B age bands, 4C adaptive help, 4D spaced revision, 4E daily adventure, 4F murakkab positions, 4G feel, 4H simulations, 4I regression, ZIP. Then Batch 05 (docs/BATCH05-PROGRESS.md).

| Phase | State |
|---|---|
| 4A | baseline of the frozen copy (scratchpad b04/old) running; both questions answered (below) |
| 4B, 4C | WRITTEN, not tested: `scripts/learning/age_preset.gd` (bands), `scripts/learning/support.gd` (new), fed by `Mastery.record`; used in mini_game, shape_build, shape_blot, shape_boxes, mk_game (`offered`), mk_check, mk_lamps, mk_pick, mk_open, mk_groups, mk_make. `just` = what the daily adventure asks |
| 4D | WRITTEN, not tested: `Mastery.come` (clock), `MkPositions.due/waited` (days of single letters) |
| 4E, 4F | `scripts/learning/daily.gd` written (choice, build, resume). STILL TO DO: `just` in glow_find (no meeting), lantern_find, three_fish, dot_fix, dot_board, shape_seal (must not overwrite `my_seal`), mission_screen (daily: no level card, no Journey.keep_place, no question when leaving, own end page, Daily.keep/finish), GameFrame.daily, IslePlan.polished for daily, PlayLog.add, ProgressStore.KEYS + learning_daily + learning_support, buttons on Home and the three maps, home_hub._go_on for daily, voice line daily_find and others |
| 4G - 4I | open |

## 4A: the two questions about the reports of Batch 03
- **3.31 "12 graded" against "16 graded + 4 read by oneself"**: the level has five parts of four: `mk_exam_1..3` (questions, 12), `mk_exam_4` (four murakkab put together, graded: 16) and `mk_exam_5` (four read by oneself, not graded).
  The test child of Batch 03 (`tests/learner_play.gd`) skipped `mk_exam_4`, so its film showed 12. A fault of the test tool, not of the game. Corrected in the tool.
- **`s1_l17` for level 1.21**: right. Levels 1.16 to 1.21 carry other numbers in their ids: 1.16=s1_l19, 1.17=s1_l18, 1.18=s1_l20, 1.19=s1_l21, 1.20=s1_l16, 1.21=s1_l17. Only the reports should say both.
