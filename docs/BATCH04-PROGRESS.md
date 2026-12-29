# BATCH 04 - personalised learning, adaptive help, spaced revision (progress)

Branch `stage3/daily-25`, checkpoint tag `batch04-start` (3999c84e). LOCAL ONLY: no push, no pull request.
Order: 4A baseline, 4B age bands, 4C adaptive help, 4D spaced revision, 4E daily adventure, 4F murakkab positions, 4G feel, 4H simulations, 4I regression, ZIP. Then Batch 05 (docs/BATCH05-PROGRESS.md).

| Phase | State |
|---|---|
| 4A | done: baseline 59 of 59 parts, 74,520 position checks, age tables; both questions answered (below) |
| 4B, 4C | done: `age_preset.gd` (three bands, old choices kept), `support.gd` (five levels of help, one step by what is done alone) |
| 4D | done: `Mastery.come`, `long_ago`, `MkPositions.due/waited` |
| 4E, 4F | done: `daily.gd`, button on Home and the three maps, end page, goes on after a restart |
| 4G | done: lines daily_find, daily_lamps, daily_lamps_done without a recording yet |
| 4H | `tests/learn_sim.gd`; second round of 15 learners running (scratchpad b04/sim_b) |
| 4I | 59 of 59 clean on tag `batch04-code`; all games with most and least help running (b04/ages_young.log, ages_old.log) |
| ZIP | open: ten films (tests/daily_play.tscn with DP_CAPTION), documents, tables |

## 4A: the two questions about the reports of Batch 03
- **3.31 "12 graded" against "16 graded + 4 read by oneself"**: the level has five parts of four: `mk_exam_1..3` (questions, 12), `mk_exam_4` (four murakkab put together, graded: 16) and `mk_exam_5` (four read by oneself, not graded).
  The test child of Batch 03 (`tests/learner_play.gd`) skipped `mk_exam_4`, so its film showed 12. A fault of the test tool, not of the game. Corrected in the tool.
- **`s1_l17` for level 1.21**: right. Levels 1.16 to 1.21 carry other numbers in their ids: 1.16=s1_l19, 1.17=s1_l18, 1.18=s1_l20, 1.19=s1_l21, 1.20=s1_l16, 1.21=s1_l17. Only the reports should say both.
