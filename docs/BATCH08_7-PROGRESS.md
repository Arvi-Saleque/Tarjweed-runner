# BATCH 08.7 - world map, the black screen of 3.05, real player audit (progress)

Begun 2026-12-30, 18:5x. Branch `stage3/daily-25`, tag `batch08_7-start`. Local, no push. Prompt word for word: `art_source/plans/batches/BATCH08_7-prompt.md`, the owner's two pictures beside it. ZIP to make: `art_source/tajweed-runner-batch08_7_2026-12-30.zip` (15 files, see the prompt).

- [x] 1. Level 3.05, activity 2 (black screen): cause proven, mended (commit 82d20445). Still to do: the same in a browser with a fresh web build; old save, languages, graphics levels
- [x] 2. All 37 runs (3 + 23 + 11, counted: right) played from the first gate to the next step, and left by the button after too many bumps: 518 checks, 0 failed (`tests/run_way`, `RW_WAYS=play,bumps_home`). `level_perf` can measure them now (`LP7_RUNS=1`)
- [x] 3. World map: stage 2 as the town of books, stage 3 as the invention isles (`StageDef.isle`, `world_isles.gd`, `world_select.gd`)
- [x] 4. Later stages: clouds and a small lock; nothing of them is named, shown or loaded; no fixed seven (`tests/worlds_check`, 68/0; pictures `tests/worlds_look`)
- [x] 5. All 78 levels as a player sees them (651 activities and tales looked at, P1s mended, see Diary); the coverage table goes into the ZIP
- [ ] 6. Mouse and touch alike
- [x] 7. Guidance where one cannot know what to do (the hand of the first time, stages 2 and 3)
- [ ] 8. A player who is stuck
- [ ] 9. A fresh web build in a real browser (not published without the owner's yes)
- [ ] 10. Regression, ZIP, documents

## Diary

- 3.05: too many bumps in the run > the page "দারুণ চেষ্টা!" > its button "বাড়ি". The mission was not cleared there, so Home went back into the level, the level started its run at once (stage 3 has no card before a run), but the curtain was still going up and `SceneManager.change_scene` threw the wish away without a word. Title, Doel, dark, for ever. Same for all 11 runs of stage 3. Shown with the real button on the old code (`tests/run_way`, `bumps_home`), gone on the new code.
- Mended: a wish made behind the curtain is done right after it; that button means Home and the level waits at its run; a run that does not open within 5 s is offered again on a card. Not the cause: beginning at 3.05 without the levels before (tried in a browser).
- Also mended: whoever leaves 3.01 the first time comes back to the islands, not to the map of stage 1.
- Seen, open: with nothing done yet, stage 3 begins 3.01 by itself every time the page is loaded anew.
- Tools: `$W/new3` (`sync3.sh`) is the copy for this batch; `pw/act.sh` plays the web build by mouse or touch without a window.
- Paused 19:1x: the owner is sending stage 4 (pictures and texts), all kept in `art_source/plans/stage4/`.
- 37 runs by the real screens: `tests/run_way`. The older Worlds that some saves know (harakat ...) are no islands any more, they would tell what comes; what was learned there stays in the save.
- `art_source` cleaned at the owner's word: 1,716 finished films, pictures, old ZIPs and APKs (16 GB), list in `art_source/MUCHE_FELA_TALIKA_2026-12-30.txt`. Recordings, plans, models, notes untouched. Not touched and still to be asked: `share/` (2.7 GB), `backups/` (1.3 GB), `promo/` (1.6 GB), `D:/3 - 2/_film_copy` (2.3 GB).
- The owner wants the web link brought up to date once all is right (said 2026-12-30): built and played in a browser (map, clouds, back from 3.01 to the islands, 3.05's run), put online after the last checks.
- Longer checks before that: way 294, adventure 99, game feel 14, stage 1 part 334, save 397, all 0 failed; stage validator 0/0.
- Web link brought up to date 2026-12-30 (web repo commit 19810c0, build f07a6ed82a): the files online are the files of the build. Same two links.
- Next: `tests/first_look` over all parts (`FL_PART=0/10`), look at the pictures, table of findings.
- Stage 4 to 6 texts and pictures so far (01 to 08, Phase 05 too, in `art_source/plans/stage4/INDEX.md`), with `NOTES.md` (what does not agree with the Quran in the children's book, open questions) and `QAIDA_19-25.md`.
- First look, all 651 activities and tales (`tests/first_look`, 1,302 pictures, every one of the later ones looked at). Found:
  - P1, stages 2 and 3: the hand of the first time showed the speaker and then nothing, though Doel says "watch the hand" (the games did not tell which things can be touched). Mended in one place, `ShapeGame._first_places`: it goes to every tile in turn, never to the right one alone.
  - P1, 1.04, 1.07, 1.18, 1.20: two hands at once, pointing at two things. One hand now.
  - P1: "দেখিয়ে দাও?" lay on letters (1.17 to 1.20, tables of stage 2, 2.21) or half under "এড়িয়ে যাই" (1.19, 1.20), and Doel's words under it (`shape_gap`, `shape_locks`, `shape_find`, `mk_hide`, `mk_crate`). `DoelHelper` now looks for a free place for both, and the button stays where it is.
  - P2, 1.22: the last picture still asked for seven islands (script error, not to be seen). Mine, from the new map; it is in the web build that is online, harmless there.
  - Not faults: the writing games show the way of the finger first; the dark picture after `isle_open` in 3.02, 3.09, 3.17 is the run that the test does not open; empty book pages are waiting for Doel's words.
- Second look at all 651 with the mended code: no script error, help and words lie on nothing (one bubble touches a tile by 3 %, 1.09 families). Then the games where one rubs or pulls (2.04, 2.08, 2.15, 2.18): the hand shows the stroke; 3.08 the posts; 2.13 its own hand only.
- The hand goes for good at the first touch of a thing or the first stroke (before, in stages 2 and 3 it would have stayed for all rounds). `tests/first_hand_check` (real touches, every game that has the hand): 347 passed, 0 failed.
