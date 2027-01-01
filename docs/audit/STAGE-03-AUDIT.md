# Audit of stage 3

Written for a reviewer who has never seen this game. Repo, branch and web links: `docs/audit/README.md`.

## 1. Your task

Audit **stage 3 only** (32 levels, 295 steps) and write a report. **Report only:** change nothing, commit nothing, push nothing, write no comment, issue or pull request on GitHub.

Stage 3, "the lost islands": the child takes joined letters (murakkab) apart, names their letters from right to left, and puts them together.

The game: Godot 4.6.3, for children of about 5 to 7 who learn to read Arabic after the Noorani Qaida (Nadiyatul Quran). Most of them cannot read yet. It is free. The aim is a quality that stands in an international competition, and it must run smoothly on cheap Android phones with 4 GB RAM. Languages: Bangla (first) and English (text only).

## 2. What is decided (not a fault)

1. Stage 3 is **exactly pages 15 to 18 of the Qaida**: 162 murakkab, each once, in the order of the book, and the notes of the book (what a murakkab is, lam-alif, the six letters that do not join to the left, hamza joins on no side, the round ta, 22 letters join on both sides).
2. **A murakkab is read by the names of its letters only** (بصل = ba, sad, lam). It is never read as a word, there are no harakat, no meaning is asked. Twelve pictures with a meaning are an extra without a test.
3. **Names of Allah and of prophets, and the word for the Messenger, are never taken apart, thrown, hidden, trodden on or shown wrong**; their letters light up where they stand (`CLEAN` in `scripts/learning/isles/murakkab.gd`). A place where a game breaks this rule is a serious finding.
4. Al-Jazari is told about, but never shown as a person.
5. Arabic is heard only in the owner's own recordings, never from a machine. No picture, shadow or voice of a prophet.
6. The dots are square (diamonds) as in the Qaida. No red cross, no lost life, no clock against the child.
7. The owner has approved 3.01 to 3.15 and the grand finale of 3.32 as they are. Say what is wrong there all the same, but a change of taste is no finding.

You may still say that a decision seems wrong to you, but in a list of its own.

## 3. What is known already (do not count it as a discovery)

- The size of the APK (279 MB, wanted under 200), and that speed was never measured on a real phone.
- Hakim Chacha, Rayhan and the other people have no Bangla voice yet, only text; Doel has hers. There are no English voices.
- The big table in `docs/stages/STAGE-03.md` is an old plan: which row belongs to which level (from 3.03 on), many titles and the islands from the fourth on have changed since. **The table below is made from the game.**
- A scholar still has to look at how the letters of محمد are set in 3.13.

## 4. Read these first, in this order

| File | Why |
|---|---|
| `CLAUDE.md` | rules of the project |
| `docs/stages/STAGE-03.md` | **what stands on Qaida pages 15 to 18**, the rules, what each island has and what was polished |
| `scripts/learning/isles/murakkab.gd` | all 162 as the game has them (`PAGES`) |
| `docs/SESSION-GUIDE.md` | what is in which file; section 3 (batches 01 to 03: how wrong answers are chosen, the 543 letters inside) and section 5: the tests |

Files named `art_source/...` are only on the owner's PC. If you need one, say so in the report.

## 5. The 32 levels, step by step

Made from the game itself. A step has the file of its own name, else the file in brackets; look for it under `scripts/learning/` (`isles/`, `activities/`, `stages/`). `run` is the running game between two parts (`scripts/adventure/`, `scripts/player/`), `celebrate` the end with the stars.

| Level | id | Title | New | Steps in order, and the file of each |
|---|---|---|---|---|
| 3.01 | `s3_l01` | রহস্যময় দ্বীপে প্রথম পদার্পণ | با جا سا صا طا لا | `isle_arrival`, `run`, `isle_open` (isle_finale), `mk_meet`, `mk_make`, `mk_planks`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.02 | `s3_l02` | বৃদ্ধ কারিগর ও নীল বই | لب فب كب مب هب يب | `isle_open` (isle_finale), `run`, `shed_play`, `isle_mid` (isle_tale), `mk_meet`, `mk_open`, `mk_lens`, `mk_gears`, `isle_blueprint`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.03 | `s3_l03` | হারানো কাঠের সন্ধানে | تج حج شج ضج ظج غج | `isle_open` (isle_finale), `run`, `mk_meet`, `mk_deep`, `mk_open`, `mk_crane`, `mk_store`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.04 | `s3_l04` | প্রথম সেতু নির্মাণ | قد كد مد ند هد ئد | `run`, `isle_open` (isle_finale), `mk_meet`, `mk_open`, `mk_bridge`, `mk_check`, `isle_mid` (isle_tale), `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.05 | `s3_l05` | বাঁশবনের গোপন পথ | ثر خر سر صر طر عر | `isle_open` (isle_finale), `run`, `mk_meet`, `mk_leaves`, `mk_open`, `mk_discs`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.06 | `s3_l06` | গাছের ওপর ছোট্ট গ্রাম | فس كس لس مس هس يس | `mk_climb`, `isle_open` (isle_finale), `mk_meet`, `mk_baskets`, `mk_open`, `mk_lift`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.07 | `s3_l07` | হারানো দড়ির চাকা | بص جص سص صص طص عص فغ كغ لغ مغ هغ يغ | `isle_open` (isle_finale), `mk_lens`, `mk_open`, `mk_rafts`, `isle_mid` (isle_tale), `mk_open_b` (mk_open), `mk_cable`, `mk_ride`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.08 | `s3_l08` | ঝুলন্ত সেতু উদ্ধার | تق حق شق ضك ظك غك قم كم مم نه هه ئه | `isle_open` (isle_finale), `mk_open`, `mk_ropes`, `mk_plan`, `mk_open_b` (mk_open), `mk_winch`, `mk_check`, `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.09 | `s3_l09` | শুকিয়ে যাওয়া বাগান | بصل برق تين تمر ثمر جبل جسر حشر حطب خلق | `isle_open` (isle_finale), `run`, `mk_meet`, `mk_hands`, `mk_open`, `mk_canal`, `mk_open_b` (mk_open), `mk_wagons`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.10 | `s3_l10` | থেমে যাওয়া পানির চাকা | سكن سمك شفع شمس صلح صبر ضحك ضيف طلب طفل | `isle_open` (isle_finale), `isle_lifter`, `mk_open`, `mk_scoops`, `mk_open_b` (mk_open), `mk_whirl`, `mk_make`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.11 | `s3_l11` | ঝরনার পেছনে কী আছে? | ظلم ظمأ علق عمل غسل غرق فتح فضل قلم قول | `isle_open` (isle_finale), `mk_open`, `mk_stones`, `isle_mid` (isle_tale), `mk_tunnel`, `mk_open_b` (mk_open), `mk_echo`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.12 | `s3_l12` | উপত্যকায় প্রাণের ফিরে আসা | كسب لله لعن مطر مكر نفس نظر هلك يوم يسر | `isle_open` (isle_finale), `mk_open`, `mk_spokes`, `mk_maze`, `mk_open_b` (mk_open), `mk_gate`, `mk_check`, `isle_finale`, `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.13 | `s3_l13` | বন্ধ যন্ত্রনগরীর দরজা | الله محمد رسول مقيم | `isle_open_c` (isle_tale), `run`, `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_lock`, `mk_quiz` (mk_check), `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.14 | `s3_l14` | আল-জাজারির নকশা | سميع لطيف حميد عليم | `isle_open` (isle_finale), `mk_open`, `mk_plan`, `mk_clock`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.15 | `s3_l15` | বিশাল গিয়ারের রহস্য | ثقلت يتلو لعلك جعلن | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_fit`, `mk_tram`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.16 | `s3_l16` | যন্ত্রনগরী আবার সচল | قميص معين مبرر نجوم | `isle_open` (isle_finale), `mk_open`, `mk_rings`, `mk_fault`, `mk_check`, `isle_finale`, `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.17 | `s3_l17` | বাতাসের সংকেত | نعمة محبة فجوة زينة | `isle_open` (isle_finale), `run`, `mk_meet`, `mk_open`, `mk_lamps`, `mk_ribbon`, `mk_wind`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.18 | `s3_l18` | পালের কারিগর | عقاب ظلام صاحب محيط | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_sew`, `mk_hoist`, `mk_sailing`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.19 | `s3_l19` | দুলতে থাকা সেতু | شديد عزيز قدمت سيرت | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_tight`, `mk_cross`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.20 | `s3_l20` | পাহাড়ের হাওয়াকল | وجوه وعدك موتى معزل | `isle_open` (isle_finale), `mk_meet`, `mk_open`, `mk_pull`, `mk_fault`, `mk_check`, `isle_finale`, `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.21 | `s3_l21` | জোনাকির রহস্য | احجار سلطان اشجار اموال | `isle_open` (isle_finale), `run`, `mk_meet`, `mk_open`, `mk_lamps`, `mk_hide`, `mk_path`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.22 | `s3_l22` | শাপলার হ্রদ | قطمير فقراء صلوات سبحان | `isle_open` (isle_finale), `mk_meet`, `mk_open`, `mk_lamps`, `mk_petals`, `mk_lake`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.23 | `s3_l23` | স্ফটিকের গুহা | فئتان تذكرة مهيمن فعدلك | `isle_open` (isle_finale), `mk_meet`, `mk_open`, `mk_mirrors`, `mk_crystals`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.24 | `s3_l24` | মহালণ্ঠন | فتحنا تضليل عليكم يومئذ | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_mirrors`, `mk_check`, `isle_finale`, `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.25 | `s3_l25` | মেঘে ঢাকা পাহাড় | قائلون ينفعكم اسمعيل مستقيم | `isle_open` (isle_finale), `run`, `mk_groups`, `mk_open`, `mk_mist`, `mk_way`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.26 | `s3_l26` | পাহাড়ি লিফট | يسئلون يفعلون تجعلون تسبقون | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_crate`, `mk_differ`, `mk_ascend`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.27 | `s3_l27` | মেঘের গাড়ি | ابراهيم نجعلهما للمتقين للعلمين | `isle_open` (isle_finale), `mk_open`, `mk_lamps`, `mk_quiz` (mk_check), `mk_sky`, `mk_check`, `isle_end` (isle_tale), `celebrate` |
| 3.28 | `s3_l28` | দিকনির্দেশক কম্পাস | فتستجيبون ليستخلفنكم | `isle_open` (isle_finale), `mk_groups`, `mk_dial`, `mk_check`, `isle_finale`, `isle_part`, `isle_reveal`, `isle_end` (isle_tale), `celebrate` |
| 3.29 | `s3_l29` | স্মৃতির প্রবেশদ্বার | none, review | `isle_open` (isle_finale), `run`, `mk_memories`, `isle_end` (isle_tale), `celebrate` |
| 3.30 | `s3_l30` | ছোট্ট আবিষ্কারক | none, review | `isle_open` (isle_finale), `mk_key_plan` (mk_keymaker), `mk_key_frame` (mk_keymaker), `mk_key_gems` (mk_keymaker), `mk_key_shaft` (mk_keymaker), `isle_part`, `isle_end` (isle_tale), `celebrate` |
| 3.31 | `s3_l31` | শেষ পাঠাগার | none, review | `isle_open` (isle_finale), `mk_exam_1` (mk_check), `mk_exam_2` (mk_check), `mk_exam_3` (mk_check), `mk_exam_4` (mk_make), `mk_exam_5` (mk_alone), `isle_end` (isle_tale), `celebrate` |
| 3.32 | `s3_l32` | জীবন্ত বইয়ের মহাযন্ত্র | none, review | `isle_open` (isle_finale), `mk_install`, `isle_open_b` (isle_finale), `isle_living`, `isle_open_c` (isle_tale), `mk_teach`, `isle_open_d` (isle_tale), `celebrate`, `isle_done`, `isle_end` (isle_tale) |

What a step is told (which letters, how many) stands in `STAGE3` in `scripts/learning/curriculum.gd`.

| Also of stage 3 | Where |
|---|---|
| Base of the games of the islands / of what is told | `scripts/learning/isles/mk_game.gd` / `isle_tale.gd`, `isle_tales.gd` |
| How a murakkab is drawn; how wrong answers are chosen; what is known of every letter in it | `scripts/learning/isles/mk_word.gd`, `mk_questions.gd`, `mk_positions.gd` |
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
S3_PART=0/3 godot --headless --path . res://tests/stage3_check.tscn -- --stage3     # data against the Qaida, then every game played by a clumsy child (parts 0/3 to 2/3)
S3_LEVEL=s3_l05 godot --headless --path . res://tests/stage3_check.tscn -- --stage3      # one level
godot --headless --path . res://tests/question_bots.tscn -- --stage3                # are the questions honest? four made-up children answer thousands
godot --headless --path . res://tests/position_check.tscn -- --stage3
AQ_ONLY=s3_l05:mk_leaves godot --headless --path . res://tests/audit_questions.tscn       # is every question fair? (all steps of all stages: AQ_PART=0/8 to 7/8 instead)
godot --headless --path . res://tests/audit_arabic.tscn                   # the Arabic against a table typed anew
VC_ONLY=s3_l05 VC_WHO=errs VC_SPEED=4 godot --path . --resolution 960x540 res://tests/voice_check.tscn     # needs a screen; does a voice lie on another, is one cut off, is an answered letter said again? (who: quick normal slow errs curious idle)
MI_ONLY=s3_l05:mk_leaves godot --headless --path . res://tests/mix_check.tscn         # after a miss the answers change places
MI_ONLY=s3_l05:mk_leaves godot --headless --path . res://tests/help_check.tscn        # no answer is shown unasked; the help button shows something
MC_ONLY=s3_l05:mk_leaves godot --headless --path . res://tests/monkey_check.tscn          # a child that touches everything
FL_ONLY=s3_l05:mk_leaves FL_OUT=/tmp/pics godot --path . --resolution 1280x720 res://tests/first_look.tscn      # pictures: what a child sees that does nothing (needs a screen)
WW_ONLY=s3_l05 godot --path . --resolution 1280x720 res://tests/whole_way.tscn           # a whole level from its first step to its stars (needs a screen)
```

## 7. What to look at, in every level and every step

1. **Teaching.** Is every murakkab met, taken apart and put together before it is asked? Is every one of its letters asked somewhere, not only the first two? Is there exactly one right answer? Can it be guessed by length, by the first name heard, by the row that looks most like the others? Are the rules of the book (the six, hamza, round ta) taught and used? Is anything of Qaida pages 15 to 18 missing, or practised too little or too much? Does the check measure knowing, or luck?
2. **Arabic.** Right letters in the right order from right to left, right joining and right gaps, right dots, lam-alif, round ta, hamza on its seat; names heard in the same order as written; the rule of the names that stay whole.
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
3. **All 32 levels**, one line each, also when all is well.
4. **Decisions I would question** (see part 2).
5. **What I did not check**, and why.
6. **What only a person can judge:** the reciter's pronunciation (a teacher), the names of Allah and what is told of the Quran and of scholars (a scholar), whether real children learn from it.

Never make up a finding; no finding is better than a guess sold as a fact. Say where you only read the code. Say what is good, too.
