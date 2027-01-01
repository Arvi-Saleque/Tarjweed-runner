# Murakkab inventory: every step of stages 2 and 3 that shows joined letters

Written 2027-01-01 (Phase 4 of the night's plan). Nothing was built or changed. One row per step: `MURAKKAB-ACTIVITY-MATRIX.csv`. What to do about it: `MURAKKAB-REDESIGN-PLAN.md`.

Code as of commit `1ffb1a7a`. The shared voice and help code (`mini_game.gd`, `listen_manager.gd`, `doel_helper.gd`) was being changed by other work at the same time; line numbers in those files may move, and "wrong things do not change places after a miss" ends when the shuffle comes (HANDOFF, part খ).

## How it was counted

- **Read:** `curriculum.gd` (STAGE2, STAGE3: 24 + 32 levels, 290 + 295 steps), `mission_screen.gd` (step to script), the game scripts of `town/` and `isles/`, the run in `listen_manager.gd`.
- **Left out: 223 steps that ask or show no joined letters as learning:** tales, the walks and finales of the islands, `word_meet`, `town_quiz`, `shed_play`, `mk_install`, `shape_chest`, `shape_prize`, `shape_tinker`, `shape_potter`, `shape_mybook`, album, certificate, `celebrate` ... The short look back after a check (`mk_mend`, `shape_mend_again`) is no step of a level; it uses the same kinds of questions as the check.
- **Left in: 362 steps** (192 in stage 2, 170 in stage 3).
- **Computed** (a small Python copy of the rules, outside the repo): the wrong answers of `MkQuestions.words()` and `rows()`, 400 plays of each "hear and pick" step, 600 questions for each ear question of the checks; the three gates of the runs (exact); the three answers of `ShapeBuild`. Assumed: a new child with the middle amount of help. After "names needed" the number says how many spoken names must be heard until only one answer is left.
- **Only read, not computed:** everything whose `basis` in the matrix is `read`. The game was not started for this; nothing here was judged by looking at a running level.
- `measured_2026_12_30` repeats the older measurement of Batch 06 where there is one.

GREEN = keep. YELLOW = the game stays, its question changes. RED = the question itself is the problem and is replaced (place, story and pictures stay).

## Totals

| | GREEN | YELLOW | RED | all |
|---|---|---|---|---|
| Stage 2 | 188 | 4 | 0 | 192 |
| Stage 3 | 21 | 114 | 35 | 170 |
| **Both** | **209** | **118** | **35** | **362** |

Of the 170 steps of stage 3: levels 3.01 to 3.15 have 12 / 56 / 21, levels 3.16 to 3.32 have 9 / 58 / 14 (green / yellow / red).

| Stage 3, by script (with the games built on it) | steps | class | why |
|---|---|---|---|
| `mk_pick.gd` (24 games: planks, rafts, baskets ...) | 24 | RED | hear all names, take the thing that bears them |
| the run, with joined letters on the gates | 10 | RED | the same, while running |
| `mk_check.gd` as `mk_exam_2` | 1 | RED | four times "hear and pick" |
| `mk_make.gd` (20 steps: gears, bridge, lock, clock ...) | 20 | YELLOW | dictation: the joined form is not read |
| `mk_discs`, `mk_ropes`, `mk_wagons` | 3 | YELLOW | dictation too |
| `mk_check.gd` and the practice games on it | 44 | YELLOW | `whole`, `order`, `missing` are asked by ear |
| `mk_open.gd` | 32 | YELLOW | the names are heard just before the question |
| `mk_lamps.gd` | 10 | YELLOW | the voice says the first answer |
| `mk_fault.gd` | 2 | YELLOW | the voice helps to find the fault |
| `mk_groups` 2, `mk_memories` 1 | 3 | YELLOW | see the matrix |
| `mk_meet` 12, `mk_lens` 2, `mk_check` with eye questions only 2, run of 3.01, `mk_hands`, `mk_differ`, `mk_alone`, `mk_teach` | 21 | GREEN | teaching, or asked by eye |

In the 47 steps that ask by kinds (`mk_check` and its sisters) there are 258 questions: 105 by ear (55 `whole`, 39 `missing`, 11 `order`), 129 by eye, 24 "read it alone".

## Main findings

1. **Two names are enough.** In the 24 "hear and pick" steps (101 questions) one spoken name leaves only one answer in 44 % of all questions. From three letters on (16 steps, 62 questions) two names are enough in 92 %, however long the murakkab is: in 3.25 the child hears 6 names and needs 1.7 on the average. With two letters the first name alone is enough in 67 %; in 3.01 and 3.03 always. Where: `mk_pick.gd:27-45`, `mk_game.gd:431-433`, `mk_questions.gd:146` (`words`). `words()` already chooses the nearest murakkab; the book has no nearer ones (finding 7), so better wrong answers cannot repair an ear question.
2. **In all 10 runs with joined letters the first name decides every time.** The level names three murakkab, only these three ever stand on the gates, and each begins with another letter (`mission_screen.gd:1259-1262`, `listen_manager.gd:1261-1267`). Even the longest one, للمتقين, is known by its first letter.
3. **The voice gives away questions meant for the eye.**
   - `mk_lamps` (10 steps): "which is the first letter?", and at once the voice says it (`mk_lamps.gd:235-238`, called at the start of every round by `shape_game.gd:412-415`). The other letters are not told.
   - `mk_fault` (2 steps, and one game of 3.29): all right names are heard while the row with the wrong letter lies there (`mk_fault.gd:120-122`).
   - `missing` in the checks (39 questions): the names, the hidden one too, are heard (`mk_check.gd:411-412`). Without the voice it could not be answered at all, because nothing else shows what is missing. So it needs another picture, not only silence.
4. **Making is dictation.** In 20 steps the names are told in their order and the child looks for the single letters. In 14 of them the joined writing is not seen before it is finished (`show_model = 0`), in 5 it is seen in the first round only, in `mk_hide` always. As a rule two wrong letters lie there (`mk_make.gd:83-87`).
5. **`mk_open` asks what was heard a moment ago** (`mk_open.gd:78`, `:126`; the code itself counts it as help). As teaching it is good; as a question it tests the memory.
6. **Lengths differ.** For murakkab of four letters and more no wrong answer is as long as the right one in 37 % of the "hear and pick" questions, 75 % in 3.15 (`mk_tram`), 67 % in both games of 3.25. In the checks 3.14, 3.25 and in `mk_dial` (3.28) it is always so: there are not enough murakkab of that length yet.
7. **The book has few near ones.** Of the 39 murakkab with three letters that may be used freely, none has two others (met by then) that differ in one place only or have the same letters in another order; 9 have one. The same holds for all with four letters or more. So "separated letters above, three murakkab below" is a real reading question with two letters, but with three and more one letter is enough to answer it by eye as well. Two forms stay fair with the book's own murakkab: **rows of separated letters** under one murakkab (`MkQuestions.rows` makes them already), and **"which one has this letter at the start / in the middle / at the end?"**: possible for every item of the 16 longer "hear and pick" steps (computed: at least two others have the letter at another place).
8. **Guessing.** At the counted commit a wrong thing only shakes and stays where it is; practice games can be passed by touching one after the other. Two answers only: `mk_tunnel`, `mk_lake`, one round of `mk_way`, `shape_dots` (2.19).
9. **Stage 2 is sound.** One letter has one name, so the ear is not the problem. One weakness in 45 green steps: with three answers the right one is always the one that shares its letter with one neighbour and its place with the other (`shape_build.gd:130-141`, also `shape_sails`, `shape_buyers`, `shape_covers`, `shape_lens`, `shape_sum`, `shape_gap`). Our own rule of Batch 01 forbids that. A child will hardly find it; one shared change ends it. In the games on `shape_build` the kind of question decides: 100 % of the "which face" questions, none of "whose" and "where".
10. **2.01, the run:** only faces of ب are new, all other gates bear plain letters. In about 65 % of the questions the right gate is the only one with a joined face.
11. **Fixed colours of the six friends** (`shape_hide.gd:50-56`; 2.19 twice, 2.24): the colour tells who it is.

**Not found:** an answer that lights up before it is given (what glows is the place or the thing to touch next, or it is teaching: `shape_rooms`, first part); two right answers in one ear question (`words()` leaves out equal names, and no two murakkab of the book have the same names).

## Is the writing right?

- **Letters and order:** all 162 are taken apart by `Murakkab.letters_of()` just as the list of Batch 06 has them, no sign is dropped, the order is from the right to the left. The first letter lies at the right in every row and tile that was read.
- **Joining:** `Murakkab.forms()` was compared with a second, separately written rule for all 162: no difference. Gaps: 40 murakkab. (Not compared again with the printed page.)
- **Lam-alif:** لا (3.01) and ظلام (3.18) only. The font (Noto Naskh Arabic) writes lam and alif as two glyphs of their own, not as one, so `MkWord` can cut between them. Read from the font file; it should be looked at once on the screen, because both strokes lie close together.
- **Round ta (ة):** نعمة, محبة, فجوة, زينة, تذكرة. Shown as ة when alone, named "তা".
- **Ya without dots (ى):** موتى only.
- **Hamza:** on the tooth of ya in ئد, ئه, فئتان, يومئذ, قائلون, يسئلون; on alif in ظمأ; alone in فقراء (it holds no hand, and counts as a gap on both sides). أ over waw and under alif do not occur. All are named "হামযা"; what is shown is the hamza with its seat. A question from separated letters to the joined writing must show the seat, or it cannot be solved by eye.
- **The same letter twice:** 24 murakkab. "Find this letter" must then accept both, or ask for the place.

## Protected names

- **Names of Allah** (الله, لله, سميع, لطيف, حميد, عليم, عزيز, مهيمن; `MkWord.WHOLE`): never come apart, no letter is hidden, mixed or shown wrong. This was checked for `mk_open`, `mk_clock`, `mk_lamps`, `mk_check` (`NEVER_CLEAN`), `mk_fault`, `mk_groups`, `mk_memories`: right.
- **محمد, رسول, اسمعيل, ابراهيم** are in `Murakkab.CLEAN` ("never taken apart, put together, hidden or shown wrong", `murakkab.gd:25-26`) but not in `WHOLE`. So against that sentence:
  - `mk_open` opens رسول (3.13), اسمعيل (3.25), ابراهيم (3.27);
  - `mk_lock` (3.13) puts رسول and محمد together out of single letters.
  Whether this is allowed is a question for the owner and the alim (محمد in 3.13 is on the alim's list already).
- As answers the names stand on clean leaves, but a leaf that is touched wrongly shakes, also when a name stands on it (`mk_pick.gd:77`). A gentler way for these leaves would be fitting.
- 30 steps of stage 3 have such a name among their items, 8 more may get one from the child's own list (column `protected_items`).
