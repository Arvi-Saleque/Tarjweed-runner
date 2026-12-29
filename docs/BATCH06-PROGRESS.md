# BATCH 06 - critical audit of the learning, independent checks, last fixes (progress)

Begins by itself when Batch 05 is finished; after it: STOP (07 optimising, 08 English, 09 judge demo are other batches). LOCAL ONLY. No Stage 4, no new curriculum or Arabic, no story or ending changes, no paid or AI voice, no push, never the owner's real save.
"Critical, evidence based, independent of what earlier reports claimed." Findings P0 (blocker), P1 (serious), P2, P3 (only noted). Fix P0 and P1, safe small P2. Never change what a test expects only to pass it.

- **6A** own checklist: for every feature intended / built / seen / tested / not tested / how it can fail / what to do.
- **6B** NEW list of all activities of the 78 levels from the code as it is now (CSV): level, id, shown number, aim, Arabic, seen, heard, done, how question and answers are made, wrong answers, hint, feedback, assessed or practice, mastery, positions, reward, replay, age, adaptation, revision. Can anything be passed without the learning act?
- **6C** Arabic: 29 identities, hamza, dots, names, tracing paths, recordings; four forms, non-joiners, hamza seats, lam-alif, RTL; 162 murakkab, 543 positions, repeated, long, chunks; protected names never broken, scrambled, missing, wrong. Against the scans of the Qaida if they are there. No claim of human validation.
- **6D** at least 5,000 samples for each kind of question and level where it can be done, several seeds, headless: doubles, no right one, two right ones, impossible, order, position, repeated letters, place of the answer, look-alike/first/first two/last/length/colour shortcuts, sound or hint that tells, repeats. Compare with Batches 01 and 02.
- **6E** 22 kinds of learners (beginner, expert, fast, slow, random, shortcut, first two, partial, eye/ear strong, hint dependent, same mistake, recovering, weak middle, weak end, confusing, back after 7 and 30 days, skips revision, does all revision, rapid tapper, closes and reopens). Random ones never use right_move(). First question counted.
- **6F** 1, 3, 7, 14, 30, 60, 90, 180, 365 days.
- **6G** through the eyes of 5-6, 7-8, 9-10: first minute, reading needed, missing spoken words, touch size, getting stuck, Doel telling too early, covering, pointing wrong.
- **6H** strange input: quick taps, double taps, during changes, drags broken off, back, pause in a recording, skip, replay at once, restart in reward / check / revision / farewell / finale. Look closely at 2.13, 2.19, 2.24, 3.07, 3.11, 3.14, 3.15, 3.23, 3.28, 3.29, 3.31, 3.32.
- **6I** parents' page and clock against known histories. **6J** saves of all earlier batches, broken fields, broken writes, profiles.
- **6K** pictures of all 78 levels, contact sheets, 16:9, 18:9, 19.5:9, 20:9, 4:3; fix small faults.
- **6L** four views (judge, designer, child education, product): open rubric, no made-up score or chance; strongest and weakest activities, what should stay.
- **6M** fixes with before, cause, files, after, test. **6N** everything once more, several seeds; passed / failed / fixed / skipped / blocked / needs people.
- **ZIP**: 01-EXECUTIVE-SUMMARY, 02-COMPLETE-78-LEVEL-AUDIT, 03-ARABIC-CONTENT-VALIDATION, 04-QUESTION-QUALITY, 05-LEARNING-AND-MASTERY, 06-AGE-AND-ADAPTATION, 07-SPACED-REVISION, 08-LEARNER-SIMULATIONS, 09-CHILD-UX-REVIEW, 10-GAMEPLAY-EDGE-CASES, 11-PARENT-DASHBOARD-VALIDATION, 12-DAILY-TIMER-VALIDATION, 13-SAVE-AND-MIGRATION, 14-VISUAL-QUALITY-AUDIT, 15-COMPETITION-READINESS, 16-FIXES-IMPLEMENTED, 17-UNRESOLVED-ISSUES, 18-FINAL-REGRESSION, 19-CHANGED-FILES, 20-NEXT-BATCH-RECOMMENDATIONS (.md), BATCH06-PROGRESS.md;
  CSV of activities, 162 murakkab, positions, questions before/after, long simulations, issue tracker, raw logs, tools, contact sheets, films, migration evidence, checklist for people. Short, in Bangla.
  The summary must answer: what was tested, what was found, what was fixed, what is open, can stages 1 to 3 go on to optimising, what needs real children, teachers, scholars or phones.

| Phase | State |
|---|---|
| 6A, 6B | done: `tests/level_list.gd` (766 steps: 327 games, 86 checks, 237 stories, 37 runs) |
| 6C | done: all 162 murakkab read again from the owner's scan (pages 15 to 18): no difference; `tests/audit_arabic.gd` 1,936 checks |
| 6D | done: `tests/audit_questions.gd` (387,000 questions of all 78 levels); fixed 2.10, 2.12, stage 1 with two letters, 2.23 |
| 6E, 6F | done: `tests/learn_sim.gd`, 23 learners, a year; fixed: a stage without a turn, one thing that took all turns |
| 6G | fixed: 56 last lines of Doel were silent; first touch after 9 s |
| 6H | done: `tests/monkey_check.gd`, `tests/edge_check.gd`: no level stands still |
| 6I, 6J | done: `parents_check`, `time_check`, `rest_check`, `save_check`, `old_saves` (real saves of six older versions) |
| 6K | done: pictures of all steps in 16:9, 20:9 and 4:3; fixed: the mango of 1.11 lay below the screen, small buttons of 2.17 and 3.27 |
| 6L, 6M | done: reports 14 to 17 and 20 |
| 6N | done: whole way 312 / 0; 59 parts and ten more clean (two false alarms explained in report 18) |
| ZIP | `art_source/tajweed-runner-batch06_2026-12-30.zip` |
