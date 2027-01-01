# Audit of stage 1

Written for a reviewer who has never seen this game. More on the branch, the rules and how to get the game to run: `docs/audit/README.md`.

- Repo: https://github.com/Arvi-Saleque/Tarjweed-runner, branch **`audit/stage1-2-fixed`** (made 2027-01-01 from the newest finished code; `main` is older, do not audit `main`).
- Play it in a browser, every level open: https://arvi-saleque.github.io/tajweed-runner-web/open.html (build of 2026-12-31, older than this branch; "open.html" also has a skip bar that children do not get). As a child gets it: https://arvi-saleque.github.io/tajweed-runner-web/

## 1. Your task

Audit **stage 1 only** (22 levels, 181 steps) and write a report. **Report only:** change nothing, commit nothing, push nothing, write no comment, issue or pull request on GitHub.

The game: Godot 4.6.3, for children of about 5 to 7 who learn the Arabic letters after the Noorani Qaida (Nadiyatul Quran). Most of them cannot read yet. It is free. The aim is a quality that stands in an international competition, and it must run smoothly on cheap Android phones with 4 GB RAM. Languages: Bangla (first) and English (text only, there are no English voices yet; that is known).

## 2. What is decided (not a fault)

1. Stage 1 is **exactly pages 3 to 7 of the Qaida**: the 29 single letters (hamza included), counting and placing the dots, the length of the letters' names (tan), letters with and without dots, the mixed pages. No words, no harakat, no joined letters.
2. Arabic is heard only in the owner's own recordings, never from a machine.
3. No picture, shadow or voice of a prophet. The story of Sulayman (peace be upon him) is told in words, with places and ants to look at.
4. The dots of the letters are square (diamonds) as in the Qaida, never round.
5. No red cross, no lost life, no clock against the child. Doel (the magpie robin) never shows an answer that was not asked for: after a while she offers help, and only the help button makes her point. "Read quickly" of page 7 is left out on purpose.
6. Level 1.22 is a feast: nothing new, nothing asked, its stars are not counted.

You may still say that a decision seems wrong to you, but in a list of its own.

## 3. What is known already (do not count it as a discovery)

- The size of the APK (279 MB, wanted under 200), and that speed was never measured on a real phone.
- What was found and mended on 2027-01-01: `docs/audit/WHAT-IS-FIXED.md`.
- 128 lines of other people (Book Uncle and so on) have no voice yet, mostly in later stages.
- The stories have not all been seen by a scholar yet; a list for him is ready.
- `docs/stages/STAGE-01-JACHAI.md` has the last check of 2026-12-28 and, at its end, what was not checked.

## 4. Read these first, in this order

| File | Why |
|---|---|
| `CLAUDE.md` | rules of the project |
| `docs/stages/STAGE-01-JACHAI.md` | the last check: Qaida page against level, what was found |
| `docs/stages/STAGE-01-PLUS.md` | **what stands on Qaida pages 3 to 7, cell by cell**; hold the game against it |
| `docs/stages/STAGE-01.md` | plan and story of the stage (the start, 17 levels then; where it differs from the two above, they count) |
| `docs/SESSION-GUIDE.md` | what is in which file; section 5: the tests |

Files named `art_source/...` are only on the owner's PC. If you need one, say so in the report.

## 5. The 22 levels, step by step

**Mind the ids:** from 1.16 to 1.21 they do not follow the numbers.

| Level | id | Title | New letters | Steps in order (`x` = `scripts/learning/activities/x.gd`, a game; *`x`* = `scripts/learning/stages/x.gd`, a told or shown part; another file in brackets) |
|---|---|---|---|---|
| 1.01 | `s1_l01` | রহস্যময় চিনির দানা | ا ب | *`opening`*, *`story_who`*, `sugar_dots`, `signs`, `sand_trace`, `run`, `check` (activities/learning_check), `celebrate` |
| 1.02 | `s1_l02` | নুকতার রহস্য | ت ث | `signs`, `dew_dots`, `dot_make`, `dot_fix`, `sand_trace`, `run`, `check` (activities/learning_check), *`birds_end`*, `celebrate` |
| 1.03 | `s1_l03` | পুকুরের তিন মাছ | ج ح خ | *`story_birds`*, `three_fish`, `bubble_dots`, `sand_trace`, `three_ghats`, `check` (activities/learning_check), `celebrate` |
| 1.04 | `s1_l04` | পিঁপড়ার সতর্কবার্তা | none, review | *`story_book`*, `ant_path`, `ant_food`, `ant_store`, `ant_letters`, `check` (activities/learning_check), *`ending`*, `celebrate` |
| 1.05 | `s1_l05` | খালের ধারে নতুন পথ | د ذ | *`canal_open`*, `water_leaves`, `dot_make`, `duck_cross`, `water_trace`, `lost_signs`, `check` (activities/learning_check), *`canal_end`*, `celebrate` |
| 1.06 | `s1_l06` | নৌকায় বাঁশ আনতে যাই | ر ز | *`boat_open`*, `water_leaves`, `boat_ghats`, `boat_row`, `bamboo_load`, `odd_one`, `clay_trace`, `check` (activities/learning_check), *`boat_end`*, `celebrate` |
| 1.07 | `s1_l07` | জোনাকির আলোর অভিযান | س ش | *`night_open`*, `glow_find`, `odd_one`, `lantern_find`, `light_trace`, `lamps`, `check` (activities/learning_check), *`night_end`*, `celebrate` |
| 1.08 | `s1_l08` | স্বপ্নের বাঁশের সাঁকো | ص ض | *`bridge_open`*, `deck_find`, `odd_one`, `rope_bind`, `bridge_build`, `wood_trace`, `missing_one`, `check` (activities/learning_check), *`bridge_end`*, `celebrate` |
| 1.09 | `s1_l09` | ছোট্ট পিঁপড়ার বড় শিক্ষা | none, review | *`story_two`*, *`good_deeds`*, `families`, `garden_walk`, `check` (activities/learning_check), `bridge_cross`, *`fifteen`*, `celebrate` |
| 1.10 | `s1_l10` | মেলার রহস্যময় নকশা | ط ظ | *`map_open`*, *`story_hudhud`*, *`know_hudhud`*, `map_draw`, `dot_make`, `ink_trace`, `check` (activities/learning_check), *`map_end`*, `celebrate` |
| 1.11 | `s1_l11` | আমবাগানের দরজা | ع غ | *`gate_open`*, *`story_news`*, `mango_tags`, *`dot_hunt`*, `run`, `basket_sort`, `leaf_trace`, `check` (activities/learning_check), *`kite_found`*, `celebrate` |
| 1.12 | `s1_l12` | আকাশে রঙিন ঘুড়ি | ف ق | *`story_sun`*, `kite_letters`, *`kite_make`*, `kite_fly`, `sky_trace`, `check` (activities/learning_check), *`sky_view`*, `celebrate` |
| 1.13 | `s1_l13` | মেলার রেলগাড়ি | ك ل | *`story_letter`*, `coach_letters`, `post_man`, `rail_ways`, `window_trace`, `check` (activities/learning_check), *`train_end`*, `celebrate` |
| 1.14 | `s1_l14` | মেলার মিষ্টির দোকান | م ن و | *`story_council`*, `sweet_letters`, `sweet_make`, `sweet_shop`, `sugar_trace`, `check` (activities/learning_check), *`sweet_gift`*, `celebrate` |
| 1.15 | `s1_l15` | তিন পথের নিশান | ه ء ي | *`story_gift`*, `flag_letters`, `flag_make`, `wood_trace`, `cart_ride`, `check` (activities/learning_check), *`letters29`*, `celebrate` |
| 1.16 | `s1_l19` | হরফের নামের টান | none, review | *`story_throne`*, `page_tan` (activities/qaida_page), `glow_ways`, `light_boat`, `check` (activities/learning_check), *`water_light`*, `celebrate` |
| 1.17 | `s1_l18` | নুকতার মহা অভিযান | none, review | *`story_glass`*, `page_dots` (activities/qaida_page), `dot_wheel`, `page_six` (activities/qaida_page), `dot_works`, `check` (activities/learning_check), *`cards_blown`*, `celebrate` |
| 1.18 | `s1_l20` | এলোমেলো হরফ | none, review | *`story_wind`*, `letter_search`, `page_find` (activities/qaida_page), `wind_maze`, `page_read` (activities/qaida_page), `check` (activities/learning_check), *`library_old`*, `celebrate` |
| 1.19 | `s1_l21` | নিজে পড়ি পুরো পাতা | none, review | *`story_works`*, `wood_puzzle`, `page_fill` (activities/qaida_page), `page_read` (activities/qaida_page), `library_make`, `check` (activities/learning_check), *`picture_book`*, `celebrate` |
| 1.20 | `s1_l16` | মেলার আগের দিন | none, review | *`story_aqsa`*, `letter_detective`, `page_hard` (activities/qaida_page), `be_teacher`, `check` (activities/learning_check), *`fair_eve`*, `celebrate` |
| 1.21 | `s1_l17` | ছোট্ট পায়ের পথ | none, review | *`story_farewell`*, `ant_ways`, *`way_choose`* (stages/way_cart), *`cart_cross`* (stages/way_cart), `light_final`, `look_again`, *`invite`*, `celebrate` |
| 1.22 | `s1_l22` | হরফের মহোৎসব | none, review | *`feast_fair`*, *`feast_letters`*, *`feast_story`*, *`feast_certificate`*, *`next_land`*, `celebrate` |

`check` ("by oneself": no help, one try) is `learning_check.gd`, opened by `scripts/learning/mission_screen.gd`. `run` is the running game between two parts (`scripts/adventure/`, `scripts/player/`). `celebrate` is the end with the stars.

What a step is told (which letters, how many) stands in `STAGE1` in `scripts/learning/curriculum.gd`.

| Also of stage 1 | Where |
|---|---|
| Base of all games / of all told scenes | `scripts/ui/mini_games/mini_game.gd` / `scripts/learning/stages/scene.gd` |
| Which skill a game measures; how well a letter is known | `scripts/learning/skills.gd`, `mastery.gd` |
| How much help; what comes back another day | `scripts/learning/support.gd`, `daily.gd` |
| Order in which levels open, stars, saves | `scripts/learning/journey.gd`, `scripts/settings/progress_store.gd` |
| Every spoken Bangla line | `scripts/learning/voice_lines.gd`, `docs/voice-lines-bn.md`; sounds `assets/Audio/voice_bn/` |
| Letter recordings | `assets/Audio/letters/`, `assets/Audio/qaida/`; list `docs/qaida/recording-manifest.tsv` |
| English text | `docs/localization/catalog.csv`, `tools/i18n/en.json` |

## 6. How to run it

First the part "Getting it to run" of `docs/audit/README.md`. Then:

```
godot --headless --path . res://tests/script_check.tscn                   # do all scripts load?
godot --headless --path . res://tests/stage1_check.tscn -- --stage1       # rules of stage 1
godot --headless --path . res://tests/audit_arabic.tscn                   # the Arabic against a table typed anew
AQ_PART=0/8 godot --headless --path . res://tests/audit_questions.tscn    # is every question fair? (parts 0/8 to 7/8; one step: AQ_ONLY=s1_l05:check)
VC_ONLY=s1_l05 VC_WHO=errs VC_SPEED=4 godot --path . --resolution 960x540 res://tests/voice_check.tscn     # needs a screen; does a voice lie on another, is one cut off, is an answered letter said again? (who: quick normal slow errs curious idle)
MI_ONLY=s1_l05:duck_cross godot --headless --path . res://tests/mix_check.tscn         # after a miss the answers change places
MI_ONLY=s1_l05:duck_cross godot --headless --path . res://tests/help_check.tscn        # no answer is shown unasked; the help button shows something
FH_PART=0/5 godot --headless --path . --resolution 1600x900 res://tests/first_hand_check.tscn
MC_ONLY=s1_l05:check godot --headless --path . res://tests/monkey_check.tscn          # a child that touches everything
```

To look at it (needs a screen, or `xvfb-run` with `--rendering-method gl_compatibility`):

```
S1_OPEN=1 godot --path . res://tests/stage1_play.tscn -- --stage1                                    # play yourself, all levels open
S1_BOT=1 S1_FROM=s1_l05 S1_ONLY=1 S1_OUT=/tmp/pics S1_EVERY=3 godot --path . res://tests/stage1_play.tscn -- --stage1      # a bot plays 1.05, a picture every 3 s
FL_ONLY=s1_l05:duck_cross FL_OUT=/tmp/pics godot --path . --resolution 1280x720 res://tests/first_look.tscn                # what a child sees that does nothing
```

False alarms that are not faults of the game: "Cannot set a buffer on a Multimesh" without a screen; `monkey_check` stands still in the writing games (`..._trace`) without a screen; script errors inside `tests/stage1_bot.gd`; `script_check` or `save_check` breaking a save on purpose.

If you cannot run Godot: play the web version, read the code, and say clearly what you only read and did not see.

## 7. What to look at, in every level and every step

1. **Teaching.** Is a letter shown, heard and written before it is asked? Is every question answerable, with exactly one right answer? Can it be guessed by place, colour, size, order or the first sound? Is anything of Qaida pages 3 to 7 missing, or practised too little or too much? Does the check measure knowing, or luck?
2. **Arabic.** Right letter, right shape, right number and place of dots, right sound file, right order (from right to left), right way of writing.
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
3. **All 22 levels**, one line each, also when all is well.
4. **Decisions I would question** (see part 2).
5. **What I did not check**, and why.
6. **What only a person can judge:** the reciter's pronunciation (a teacher), the stories from the Quran (a scholar), whether real children learn from it.

Never make up a finding; no finding is better than a guess sold as a fact. Say where you only read the code. Say what is good, too.
