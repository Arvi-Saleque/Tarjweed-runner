# Audit of stage 2

Written for a reviewer who has never seen this game. Repo, branch and web links: `docs/audit/README.md`.

## 1. Your task

Audit **stage 2 only** (24 levels, 290 steps) and write a report. **Report only:** change nothing, commit nothing, push nothing, write no comment, issue or pull request on GitHub.

Stage 2, "the town of books": the child learns how each letter looks at the start, in the middle and at the end of a word.

The game: Godot 4.6.3, for children of about 5 to 7 who learn to read Arabic after the Noorani Qaida (Nadiyatul Quran). Most of them cannot read yet. It is free. The aim is a quality that stands in an international competition, and it must run smoothly on cheap Android phones with 4 GB RAM. Languages: Bangla (first) and English (text only).

## 2. What is decided (not a fault)

1. Stage 2 is **exactly pages 8 to 14 of the Qaida**: every letter alone, at the start, in the middle and at the end; hamza on its seats; the exercise tables of pages 9, 11, 13 (24 cells, twice each) and the 70 cells of page 14; the notes of the book ("things to know"), such as the six letters that hold nobody's hand on the left.
2. All forms of one letter have one name, so a question must never be answerable by ear alone: it asks for the letter **and** its place. The dots are never hidden in a riddle. Joined words are not written out (that is stage 3).
3. Eight Arabic words with their meaning (book, pen, notebook, bag, chair, table, door, board) are an extra. They are not tested for stars.
4. Al-Khwarizmi is told about, but never shown as a person. What is told of him has a source (`docs/stages/STAGE-02.md`).
5. Arabic is heard only in the owner's own recordings, never from a machine. No picture, shadow or voice of a prophet.
6. The dots are square (diamonds) as in the Qaida. No red cross, no lost life, no clock against the child.
7. The great farewell at the end of 2.24 is approved by the owner (`docs/stages/STAGE-02-GRAND-FAREWELL.md`).

You may still say that a decision seems wrong to you, but in a list of its own.

## 3. What is known already (do not count it as a discovery)

- The size of the APK (279 MB, wanted under 200), and that speed was never measured on a real phone.
- Seven of the eight Arabic words have no recording of the owner yet (`assets/Audio/words/`).
- Book Uncle and the other people of the town have no Bangla voice yet, only text; Doel has hers. There are no English voices.
- The status lines at the top of `docs/stages/STAGE-02.md` are old: all 24 levels are built and open to children.

## 4. Read these first, in this order

| File | Why |
|---|---|
| `CLAUDE.md` | rules of the project |
| `docs/stages/STAGE-02.md` | plan of the 24 levels; **what stands on Qaida pages 8 to 14**, and at the end the exercise tables word for word: hold the game against them |
| `docs/stages/STAGE-02-GRAND-FAREWELL.md` | the end of 2.24 |
| `docs/SESSION-GUIDE.md` | what is in which file; section 5: the tests |

Files named `art_source/...` are only on the owner's PC. If you need one, say so in the report.

## 5. The 24 levels, step by step

Made from the game itself. A step has the file of its own name, else the file in brackets; look for it under `scripts/learning/` (`town/`, `activities/`, `stages/`). `run` is the running game between two parts (`scripts/adventure/`, `scripts/player/`), `celebrate` the end with the stars.

| Level | id | Title | New | Steps in order, and the file of each |
|---|---|---|---|---|
| 2.01 | `s2_l01` | রহস্যময় বই | ب (start, middle, end) | `town_arrival`, `book_gift`, `shape_hands`, `shape_rooms`, `shape_leaves`, `shape_fix`, `shape_pairs`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.02 | `s2_l02` | তিন ভাইয়ের বাক্স | ت ث (start, middle, end) | `town_quiz`, `box_open`, `shape_rooms`, `shape_count`, `shape_boxes`, `shape_locks`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.03 | `s2_l03` | হারানো পাল | ج ح خ (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_sails`, `shape_sew`, `sage_story`, `shape_count`, `shape_fish`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.04 | `s2_l04` | কালির রহস্য | س ش (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_blot`, `shape_count`, `six_meet`, `shape_slip` (shape_fix), `shape_gap`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.05 | `s2_l05` | এলোমেলো দোকান | ب ت ث ج ح خ س ش (start, middle, end) | `tale_open` (town_tale), `shape_table`, `shape_shelve`, `sage_story`, `shape_trolley`, `shape_buyers`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.06 | `s2_l06` | হারানো বইয়ের মলাট | ب ت ث ج ح خ س ش (start, middle, end) | `tale_open` (town_tale), `shape_covers`, `shape_table`, `word_meet`, `shape_press`, `shape_mosaic`, `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.07 | `s2_l07` | কাঠের নকশা | ص ض (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_carve`, `shape_maze`, `sage_story`, `shape_odd`, `shape_find`, `shape_door`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.08 | `s2_l08` | মাটির কারিগর | ط ظ (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_mend`, `shape_count`, `word_meet`, `shape_potter`, `shape_paint`, `shape_gap`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.09 | `s2_l09` | গোপন সিলমোহর | ع غ (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_lens`, `shape_seal`, `sage_story`, `shape_stamp`, `shape_count`, `shape_letter`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.10 | `s2_l10` | পানির চাকা | ف ق (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_canal`, `shape_count`, `shape_paddles`, `word_meet`, `shape_gates`, `shape_gap`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.11 | `s2_l11` | ফোয়ারার রহস্য | ص ض ط ظ ع غ ف ق (start, middle, end) | `tale_open` (town_tale), `shape_table`, `shape_deep`, `sage_story`, `shape_bubbles`, `shape_fountain`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.12 | `s2_l12` | আবিষ্কারকের যন্ত্র | ص ض ط ظ ع غ ف ق (start, middle, end) | `tale_open` (town_tale), `shape_table`, `shape_gears`, `word_meet`, `shape_tubes`, `shape_lamp`, `shape_tinker`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `town_half`, `celebrate` |
| 2.13 | `s2_l13` | আকাশের মানচিত্র | ك ل (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_scope`, `sage_story`, `shape_stars`, `shape_skymap`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.14 | `s2_l14` | তারার সংকেত | م ن (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_orbs`, `shape_count`, `word_meet`, `shape_glide`, `shape_sky`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.15 | `s2_l15` | চাঁদের রহস্য | ه ي (start, middle, end) | `tale_open` (town_tale), `shape_rooms`, `shape_rover`, `face_meet`, `shape_dust`, `sage_story`, `shape_beam`, `shape_ink`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.16 | `s2_l16` | রহস্যময় আকাশ | ء (start, middle, end) | `tale_open` (town_tale), `face_meet`, `shape_rooms`, `shape_seat`, `shape_rings`, `shape_dome`, `run`, `shape_check`, `book_page`, `tale_mid` (town_tale), `tale_end` (town_tale), `celebrate` |
| 2.17 | `s2_l17` | বন্ধ আলমারি | ك ل م ن ه ي ء (start, middle, end) | `tale_open` (town_tale), `shape_table`, `shape_keys`, `sage_story`, `shape_lift`, `shape_dials`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.18 | `s2_l18` | গোপন পাঠকক্ষ | ك ل م ن ه ي ء (start, middle, end) | `tale_open` (town_tale), `shape_search`, `shape_table`, `word_meet`, `shape_pull`, `shape_blue`, `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.19 | `s2_l19` | হারানো ছয় বন্ধু | ا د ذ ر ز و (end) | `tale_open` (town_tale), `six_meet`, `shape_hide`, `shape_dots`, `sage_story`, `shape_shake`, `shape_train`, `run`, `shape_check`, `book_page`, `tale_end` (town_tale), `celebrate` |
| 2.20 | `s2_l20` | অসম্পূর্ণ বই | all forms, review | `tale_open` (town_tale), `shape_table`, `shape_clock`, `shape_table_2` (shape_table), `shape_span`, `shape_table_3` (shape_table), `shape_slip` (shape_fix), `shape_mybook`, `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.21 | `s2_l21` | হরফের মহাধাঁধা | all forms, review | `tale_open` (town_tale), `shape_table`, `town_keys`, `shape_table_2` (shape_table), `shape_chest`, `shape_table_3` (shape_table), `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.22 | `s2_l22` | ছোট্ট গবেষক | all forms, review | `tale_open` (town_tale), `shape_slip` (shape_fix), `shape_sum`, `shape_family`, `sage_story`, `shape_thinker`, `shape_gap`, `shape_secret`, `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.23 | `s2_l23` | আজ আমি শিক্ষক | all forms, review | `tale_open` (town_tale), `shape_class`, `shape_judge`, `shape_desks`, `word_meet`, `shape_asker`, `shape_together`, `run`, `shape_check`, `tale_end` (town_tale), `celebrate` |
| 2.24 | `s2_l24` | জ্ঞানের মহোৎসব | all forms, review | `tale_open` (town_tale), `last_river`, `last_wheel`, `last_six`, `last_door`, `town_end`, `town_album`, `town_certificate`, `shape_prize`, `town_farewell`, `celebrate` |

What a step is told (which letters, how many) stands in `STAGE2` in `scripts/learning/curriculum.gd`.

| Also of stage 2 | Where |
|---|---|
| Base of the games of the town / of what is told | `scripts/learning/town/shape_game.gd` / `scripts/learning/town/book_scene.gd`, `town_tale.gd`, `town_tales.gd` |
| Letters and their forms | `scripts/autoload/` (ListenManager, `get_letter_forms`), and `scripts/learning/town/` |
| Every game's look and rules | `scripts/ui/mini_games/mini_game.gd`, `scripts/learning/stages/scene.gd` |
| Which skill a game measures; how well something is known | `scripts/learning/skills.gd`, `mastery.gd` |
| How much help; what comes back another day | `scripts/learning/support.gd`, `daily.gd` |
| Order in which levels open, stars, saves | `scripts/learning/journey.gd`, `scripts/settings/progress_store.gd` |
| Every spoken Bangla line | `scripts/learning/voice_lines.gd`; sounds `assets/Audio/voice_bn/` |
| Letter recordings | `assets/Audio/letters/`, `assets/Audio/qaida/`; list `docs/qaida/recording-manifest.tsv` |
| English text | `docs/localization/catalog.csv`, `tools/i18n/en.json` |

## 6. How to run it

First the part "Getting it to run" of `docs/audit/README.md`. Then:

```
godot --headless --path . res://tests/script_check.tscn                   # do all scripts load?
godot --headless --path . res://tests/stage2_check.tscn -- --stage2                 # tables, words, order, every game played by a clumsy child
S2_LEVEL=s2_l05 godot --headless --path . res://tests/stage2_check.tscn -- --stage2      # one level
AQ_ONLY=s2_l05:shape_check godot --headless --path . res://tests/audit_questions.tscn       # is every question fair? (all steps of all stages: AQ_PART=0/8 to 7/8 instead)
godot --headless --path . res://tests/audit_arabic.tscn                   # the Arabic against a table typed anew
VC_ONLY=s2_l05 VC_WHO=errs VC_SPEED=4 godot --path . --resolution 960x540 res://tests/voice_check.tscn     # needs a screen; does a voice lie on another, is one cut off, is an answered letter said again? (who: quick normal slow errs curious idle)
MI_ONLY=s2_l05:shape_buyers godot --headless --path . res://tests/mix_check.tscn         # after a miss the answers change places
MI_ONLY=s2_l05:shape_buyers godot --headless --path . res://tests/help_check.tscn        # no answer is shown unasked; the help button shows something
MC_ONLY=s2_l05:shape_check godot --headless --path . res://tests/monkey_check.tscn          # a child that touches everything
FL_ONLY=s2_l05:shape_check FL_OUT=/tmp/pics godot --path . --resolution 1280x720 res://tests/first_look.tscn      # pictures: what a child sees that does nothing (needs a screen)
WW_ONLY=s2_l05 godot --path . --resolution 1280x720 res://tests/whole_way.tscn           # a whole level from its first step to its stars (needs a screen)
```

## 7. What to look at, in every level and every step

1. **Teaching.** Is every form shown, heard and written before it is asked? Can a form be found out from its place, its colour or the drawing around it instead of from the letter? Are the near ones asked against each other (ب ت ث ن ي at the start and in the middle, ف ق, ط ظ, ع غ in the middle)? Is every cell of the tables there once, in the order of the book? Is anything of Qaida pages 8 to 14 missing, or practised too little or too much? Does the check measure knowing, or luck?
2. **Arabic.** Right form for the place, clear joining stroke (ط and ظ differ only by it), hamza on the right seat, ي with and without dots as the note of the book says, right number and place of dots, right sound file.
3. **A child of 5 that cannot read.** Is it clear without reading what to do? What happens after one, two, three misses? Can one get stuck, or press through without learning?
4. **Faults.** Crashes, dead ends, lost progress, wrong stars, leaving and coming back in the middle of a step, tapping wildly, the app put away and taken out again.
5. **Screen.** Text cut off or on top of something, too small to touch, hidden behind Doel's bubble; 16:9, 20:9 and tablet 4:3.
6. **Language.** Spelling, plain words for small children, Bangla and English saying the same, text and voice saying the same.
7. **Weak phones.** Heavy scenes, memory that grows, long loading.
8. **Story and pleasure.** Where does it drag, where is it too much alike, where would a child stop? What would a jury of an international competition praise, and what would it object to?

## 8. The report

Language: simple Bangla (English technical words are fine). In this order:

1. **Verdict** in five lines, and a mark out of 10 for each of the eight points above, with the reason.
2. **Findings**, worst first: number | level and step | what is wrong | proof (file and line, or a picture) | how to see it again | what to do | how sure (sure / likely / guess) | how bad (blocks / serious / small).
3. **All 24 levels**, one line each, also when all is well.
4. **Decisions I would question** (see part 2).
5. **What I did not check**, and why.
6. **What only a person can judge:** the reciter's pronunciation (a teacher), the stories about scholars and from the Quran (a scholar), whether real children learn from it.

Never make up a finding; no finding is better than a guess sold as a fact. Say where you only read the code. Say what is good, too.
