# BATCH 05 - parents' corner, daily time, save safety, the way through all stages (progress)

Begins by itself when Batch 04 is finished. LOCAL ONLY: no push, no publishing, no paid voices, no Stage 4, no new levels, no change of stories, maps, endings or Arabic.
Never test a reset on the owner's real save: only profiles of its own. Never change the clock of the computer.

## What was asked (short)
- **5A** baseline; find double, unused, inconsistent systems (PlayTime, PlayClock, PlayLog, Journey, Curriculum, ProgressStore, access flags, Home "Play", family practice, parents' gate); a written list of faults.
- **5B** parents' corner, clear in 10 seconds, five parts: 1 today (stage and level, learning minutes, all minutes, allowance, left, new items, alone right, with help, first-try mistakes, corrective practice, revision done and waiting); 2 the way of learning in the three stages
  (1: 29 letters, introduced, known alone, dots, ear, eye, writing, to revise; 2: alone/start/middle/end, letters that hold no hand, mixed-up shapes; 3: 162 murakkab, positions, not practised yet, hard inner letters, building, due); 3 what needs attention (few, never from one mistake, real Arabic examples);
  4 the week (seven days, the seven before, minutes a day, right alone, revision, what got better); 5 how a parent can help. Six steps introduced .. steady, needs revision, from the real rules. Stars of the game apart from learning. Empty states. Never made-up values.
- **5C** "সন্তানের সাথে অনুশীলন করি": 3 to 5 minutes from weaknesses and due things, all three stages, child as teacher; the grown-up marks ঠিক / আরও অনুশীলন / পরে; kept apart from the game's own evidence; no story reward; does not get round the time limit unless a parent allows it.
- **5D** looks: emerald, cream, a little gold, big Arabic; several screen shapes, Bangla wrap, RTL, zero data, 0/part/full, touch targets, gate kept.
- **5E** ONE clock for the daily time: 10/15/20/30/no limit; keeps saved choice; counts stories, games, runs, checks, revision, family practice, free play, maps; not: background, pause, sleep, parents' pages, long idleness, loading; long listening is not idle; monotonic time + local date; kept over restart, scenes, midnight, clock changes; no write every frame.
- **5F** gentle word near the last 2 minutes; at the end: finish the small thing, no new long one, never cut a recording, save all, nothing wrong or unearned, an upper bound; warm break screen (hero, Doel, small true summary): finish / extra time by a parent (5, 10, 15; that day and child only) / parents' settings behind the gate.
- **5G** ordinary way 1 -> 2 -> 3 without command-line flags, locks kept, Home "Play" goes on at the right place, old harakat world not after stage 2, after stage 3 the living book, replay and practice; preview flags only for development.
- **5H** list of ALL keys and owners; reset of learning / of the whole adventure, global settings kept; keys that were left over: stage3_memories, stage3_revision, my_six_keys, my_book, my_plates, my_library, my_pot, my_seal (and others); clear confirmation behind the gate; profiles apart; recoverable writes; a broken field never wipes all.
- **5I** tests: fresh, old save, stage 1/2 done, part and full stage 3 (96 stars, 32 levels, 8 islands, 8 parts, 162), certificates, broken-off finales, restart in revision/check, limit in lesson/cutscene/finale, extension, midnight, offline, clock, profiles, reset, broken write, migration; 7/30/90/180 days: size of the save, speed of the page, disk writes, memory.
- **5J** all regressions, 78 levels.
- **ZIP**: 01-BATCH05-EXECUTIVE-SUMMARY, 02-PARENT-DASHBOARD, 03-FAMILY-PRACTICE, 04-DAILY-TIMER, 05-STAGE-PROGRESSION, 06-SAVE-AND-RESET-SAFETY, 07-MIGRATION-REPORT, 08-PERFORMANCE, 09-REGRESSION-RESULTS, 10-REMAINING-ISSUES, 11-CHANGED-FILES (.md), 12-VOICE-INVENTORY.csv, BATCH05-PROGRESS.md; before/after, raw logs, scripts, save key CSV, timer CSV, isolation results, record examples.
  Pictures (15): overview, stage 1, stage 2, stage 3 report, weak positions, week, recommendations, family practice, time settings, warning, break, extension, Home, stage 3 done and replay, reset question.
  Films (9): whole dashboard, guided practice, warning and break, extension, 1->2, 2->3, stage 3 goes on after restart, all done, reset of one profile. Quickened time must be labelled. Reports in clear Bangla. Desktop speed is never called phone speed.

| Phase | State |
|---|---|
| 5A | done: found one clock instead of three, days counted twice after a restart, keys left over by the wipe, older Worlds in the way |
| 5B, 5C, 5D | done: `parent_facts.gd`, `path_page`, `care_page`, `history_page`, `together_page`; tests `parents_check`, `parents_p3` (four screen shapes) |
| 5E, 5F | done: `play_time.gd`, `play_log.gd`, `play_clock.gd`, `goodbye_card.gd`, `time_note.gd`; tests `time_check`, `rest_check` |
| 5G | done: no flags needed; test `way_check` |
| 5H | done: `progress_store.gd` (67 keys in three lists), `wipe_popup.gd`; test `save_check` |
| 5I | done: `long_use` (180 days: 188 KB, page 59 ms on this computer) |
| 5J | 59 of 59 parts clean; one play of all 78 levels in a row is left to Batch 06 |
| ZIP | done: `art_source/tajweed-runner-batch05_2026-12-30.zip` |

Found on the way: the little adventure (Batch 04) opened an empty class from the maps of the town and the islands. Corrected, tested from all four places.
