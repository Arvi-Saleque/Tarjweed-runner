# BATCH 04 - personalised learning, adaptive help, spaced revision (progress)

Branch `stage3/daily-25`, checkpoint tag `batch04-start` (3999c84e). LOCAL ONLY: no push, no pull request.
Order: 4A baseline, 4B age bands, 4C adaptive help, 4D spaced revision, 4E daily adventure, 4F murakkab positions, 4G feel, 4H simulations, 4I regression, ZIP. Then Batch 05 (docs/BATCH05-PROGRESS.md).

| Phase | State |
|---|---|
| 4A | baseline running on a frozen copy; both questions answered (below) |
| 4B - 4I | open |

## 4A: the two questions about the reports of Batch 03
- **3.31 "12 graded" against "16 graded + 4 read by oneself"**: the level has five parts of four: `mk_exam_1..3` (questions, 12), `mk_exam_4` (four murakkab put together, graded: 16) and `mk_exam_5` (four read by oneself, not graded).
  The test child of Batch 03 (`tests/learner_play.gd`) skipped `mk_exam_4`, so its film showed 12. A fault of the test tool, not of the game. Corrected in the tool.
- **`s1_l17` for level 1.21**: right. Levels 1.16 to 1.21 carry other numbers in their ids: 1.16=s1_l19, 1.17=s1_l18, 1.18=s1_l20, 1.19=s1_l21, 1.20=s1_l16, 1.21=s1_l17. Only the reports should say both.
