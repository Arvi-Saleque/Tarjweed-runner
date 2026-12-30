# নতুন session-এর গাইড: Batch 01 থেকে 08.5-এর সব খুঁটিনাটি

লেখা: ৩০ ডিসেম্বর ২০২৬। `docs/HANDOFF.md` বলে এখন কোথায় আছি; এই ফাইল বলে কোনটা কোথায়, কেন এমন, আর কীভাবে কাজ করতে হয়। সংখ্যাগুলো এই PC-র, কোনো ফোনের নয়।

## 1. অবস্থা এক নজরে

| | |
|---|---|
| শাখা | `stage3/daily-25`, `stage3/feedback-24` (PR #179)-এর উপরে। **GitHub-এ নেই, শুধু এই PC-তে** |
| কেন push হয়নি | Batch 04 থেকে 08-এর prompt-এ লেখা "Do not push". মালিক বললে তবেই |
| Tag (শুধু local) | `batch04-start`, `batch04-code`, `batch05-code`, `batch06-code`, `batch08-code` (07 আর 08 একসাথে) |
| খোলা PR | #160 থেকে #179, সব draft, একটার উপর একটা। #162 আলাদা (`fix/locked-lessons` -> `main`) |
| শিশুর জন্য খোলা | স্টেজ ১, ২, ৩ তিনটাই (`STAGE2_READY`, `STAGE3_READY` = true); আগেরটা শেষ হলে পরেরটা খোলে, কোনো flag লাগে না |
| লেভেল | ২২ + ২৪ + ৩২ = ৭৮ |
| শুরু হয়নি | Batch 09, স্টেজ ৪। মালিক না বললে শুরু নয় |

মালিকের আসল prompt, হুবহু: `art_source/plans/batches/BATCH01-prompt.md` থেকে `BATCH08-prompt.md` (শুধু PC-তে)। ছোট করে আর অবস্থা: `docs/BATCH04-PROGRESS.md` থেকে `docs/BATCH08-PROGRESS.md`। মালিককে দেওয়া রিপোর্ট: `art_source/batch0N_.../` আর একই নামের ZIP।

## 2. মালিকের নিয়ম (ভাঙা যাবে না)

- উত্তর সহজ ছোট বাংলায়। মালিক হাফেজ, কায়দার ব্যাপারে তাঁর কথাই শেষ।
- এক স্টেজ মানে কায়দার ঠিক সেই পাতাগুলো, বেশিও না কমও না। মুরাক্কাব পড়া হয় শুধু হরফের নাম ধরে, শব্দ হিসেবে নয়; হরকত আর অর্থ নেই।
- আল্লাহর নাম কখনো ভাঙা, লুকানো, ভুল দেখানো বা টুকরা থেকে বানানো নয় (`Murakkab.CLEAN`, `MkWord.WHOLE`)। নবীদের বা আল-জাযারির ছবি নয়।
- আরবি শুধু মালিকের নিজের রেকর্ড। AI আরবি কখনো নয়।
- গেম অলাভজনক, তাই Cartesia-র free plan-এর কণ্ঠ চলে। বিজ্ঞাপন বা বিক্রি এলে `docs/voices-to-remake.txt`-এর লাইনগুলো আবার বানাতে হবে।
- মালিকের না-তোলা ফাইল commit নয়: `project.godot`, `export_presets.cfg`, `default_bus_layout.tres`, `android/`, `assets/Audio/Gameplay/wind_puff.ogg`, তিনটা License ফাইল। তাই `git add -A` একা নয়, folder ধরে।
- `git stash` নয়। PR merge বা comment মালিকের account থেকে নয়। Extreme আলাদা, ছোঁয়া নয়।
- Repo সবার জন্য খোলা: key, email, password, ব্যক্তিগত তথ্য কোথাও লেখা নয়।
- একসাথে ৫ থেকে ৬টার বেশি Godot নয়। মালিকের আসল save কখনো ছোঁয়া নয় (আলাদা `APPDATA`)।

## 3. কোন Batch-এ কী হলো, কোন ফাইলে

### 01 থেকে 03: প্রশ্নের মান, প্রতিটা হরফ, ভুল থেকে শেখা
- `scripts/learning/isles/mk_questions.gd`: স্টেজ ৩-এর ভুল উত্তর কীভাবে বাছা হয়, যাতে কোনো এক ইশারায় ঠিকটা ধরা না যায়।
- `isles/mk_positions.gd`: মুরাক্কাবের ভেতরের ৫৪৩টা হরফের আলাদা হিসাব (setting `stage3_positions`)।
- `scripts/learning/mastery.gd`: প্রতিটা হরফ, চেহারা, মুরাক্কাব কতটা জানা। শেষ উত্তরগুলো দেখে। `Mastery.forget()` cache ফেলে (আগে নাম ছিল `reload`, Godot-এর `Script.reload`-এর সাথে মিলে যেত)।
- `scripts/learning/skills.gd`: কোন খেলা কী মাপে, তার এক তালিকা। নতুন খেলা বানালে এখানে না লিখলে `skill_list` ফেল করবে।

### 04: যার যেমন সাহায্য, আর আজকের ছোট্ট অভিযান
- `scripts/learning/age_preset.gd`: বয়স ৫-৬, ৭-৮, ৯-১০।
- `scripts/learning/support.gd`: সাহায্যের পাঁচ ধাপ (০ বেশি সাহায্য, ৪ কম)। বয়স শুরুর জায়গা, শিশুর নিজের কাজ এক ধাপ পর্যন্ত সরায়।
- `scripts/learning/daily.gd`: কী ফিরে আসবে, সাতটা কারণ, সবচেয়ে জরুরিটা আগে। তারা বা লেভেল বদলায় না।
- বোতাম: `scripts/learning/premium/daily_button.gd` (Home আর তিন মানচিত্রে)। পর্দা: `mission_screen.gd`-এ `_daily()`।

### 05: অভিভাবকের পাতা, সময়, সেভ
- `scripts/learning/parent_facts.gd`: পাতার সব সংখ্যা এখান থেকে, আন্দাজ নেই।
- পাতা: `scripts/ui/parents/` (`path_page`, `care_page`, `history_page`, `together_page`, `all_lessons`, `trouble_page`, `item_page`, `parent_tools`, `wipe_popup`)।
- সময়: `scripts/learning/play_clock.gd` (একমাত্র ঘড়ি) -> `play_log.gd` (৬০ দিনের বই) -> `scripts/story/play_time.gd` (সীমা ১০, ১৫, ২০, ৩০ মিনিট বা নেই)। শেষের ২ মিনিট আগে `time_note.gd`, শেষে `goodbye_card.gd`।
- সেভ: `scripts/settings/progress_store.gd`-এ সব key তিন তালিকায় (LEARNING, ADVENTURE, GLOBAL)। **নতুন setting key বানালে এখানে লিখতেই হবে, নইলে `save_check` ফেল।**

### 06: কড়া যাচাই
- নতুন যন্ত্র সব `tests/`-এ (নিচে)। ঠিক হয়েছে: ২.১০ আর ২.১২ আন্দাজে ধরা যেত, দুই হরফের খেলায় উত্তর পালা করে আসত, ১.১১-র আম পর্দার নিচে, স্টেজ ১-এর হরফ রিভিশনে আর আসত না, ৫৬টা লেভেলের শেষে দোয়েল চুপ।

### 07: গতি আর মেমোরি
- `scripts/ui/kit/small_shapes.gd` (`SmallShapes.circle`, `.star`): ছোট গোল আর তারা এক ছবি থেকে। **নতুন খেলায় loop-এর ভেতরে `draw_circle` নয়।**
- `UITheme.forget_letters()` (`scripts/ui/ui_theme.gd`): font-এর জমে থাকা মাপ ফেলে; ডাকা হয় `mission_screen._show_step` আর `home_hub._ready`-এ।
- `scripts/ui/home_hub.gd`: অন্য পাতা `preload` নয়, শুধু path; `SOON` তালিকা Home-এর পেছনে লোড হয়। নতুন পাতা এভাবেই যোগ করতে হবে।
- `scripts/settings/graphics_settings.gd`: `auto`। `watch()` প্রতি ছবিতে `PlayClock` থেকে, `settle()` শুধু Home খুললে। কেবল নামে, ওঠে না। PC-তে auto = high, ফোনেই কাজ করে।
- `assets/premium/ant/*_low.glb`: "কম" ধাপের হালকা মডেল, বানায় `tools/blender/lighter.py`। বানানোর পর ছবি মেলানো বাধ্যতামূলক।
- ঠিক হয়েছে: ৩.২৫ আর ৩.২৮-এর "আবার শোনো" (`mk_groups._ask_again`); ১.১৩-র পাঁচ লাইনের আওয়াজ (`VoiceLines._path`)।

### 08: ইংরেজি
- `scripts/i18n/lang.gd`: `Lang.t`, `Lang.f`, `Lang.num`, `Lang.fit` (লেখা ঘরে আঁটায়, শুধু ইংরেজিতে), `Lang.room_of` (আঁকার আগে মাপ চাইলে `get_combined_minimum_size`-এর বদলে এটা)।
- ভাষা বাছা: `scripts/ui/language_popup.gd`; প্রথম শুরু `home_hub._first_start`; সেটিংসে গোল বোতাম "অ A"। Setting key `language`। পুরোনো খেলোয়াড় বাংলাতেই থাকে।
- লেখা: `tools/i18n/en.json` (এখানেই বদলাও) -> `build.py` -> `assets/lang/en.po`। Key `tools/i18n/keys.json`, তালিকা `docs/localization/catalog.csv`, নাম `docs/localization/GLOSSARY.md`।
- ইংরেজি কণ্ঠ একটাও নেই। `assets/Audio/voice_en/<id>.ogg` রাখলেই বাজবে। কণ্ঠের তালিকা `tools/voice/inventory.py <folder>`, যাচাই `tools/voice/check_recordings.py en`।
- বই চাচা = Book Uncle ("Bookkeeper" মানে হিসাবরক্ষক)। মালিক এখনো হ্যাঁ বলেননি।

### 08.5: নতুন স্টেজ নেওয়ার ভিত্তি

- **স্টেজের খাতা:** `scripts/learning/stage_book.gd` (`MADE` তিনটা, `LATER` খালি), প্রতিটা স্টেজ নিজেকে জানায় একটা `StageDef`-এ (`stage_def.gd`, `stage_defs/`)। পথ, পর্দা, শেখার হিসাব, সাহায্য, ঝালাই, অভিভাবকের পাতা, সেভ, ভাষা, কণ্ঠ সবাই খাতাকে জিজ্ঞেস করে। **নতুন স্টেজ: `docs/FUTURE-STAGES.md`।** পরীক্ষার স্টেজ `tests/future/`-এ, গেমে কখনো নয়।
- **খেলা নিজে বলে:** `const TEACHES := "..."` (কী জিজ্ঞেস করে, `"none"` মানে কিছু না), `const BREAKS := true` (ভাঙে, লুকায় বা ভুল দেখায়; তখন অক্ষত রাখার জিনিস ঢোকে না, `StageBook.is_protected`)।
- **ঝালাই (`daily.gd`):** সবচেয়ে বেশি দিন অপেক্ষায় থাকা জিনিসের জায়গা এখন সব কারণের জন্য, আর অনেক জমলে দুটো। মুরাক্কাবের ভেতরে নিজে খুঁজে পাওয়া হরফ "দেখা হয়েছে" ধরে (`Mastery.found_inside`, সেভে `in`); "চেনে" ধরে না।
- **গল্পের দৃশ্য (`stages/scene.gd`):** "আবার শোনাও" বোতাম (`say_again`), » প্রথম ০.৭ সেকেন্ড কাজ করে না, আওয়াজ না থাকলে পড়া শেষ হওয়া পর্যন্ত লেখা থাকে। প্রতিটা স্টেজের শেষ লেভেলে এগুলো নেই (অনুমোদিত)।
- **মেমোরি:** গোল হয়ে একে অন্যকে `preload` করা script ৬.৬ MB আটকে রাখে। `scene.gd` আর `mini_game.gd`-তে `curriculum.gd` বা `stage_book.gd` preload নয়, `load()`।

## 4. নতুন কিছু যোগ করলে যা যা করতে হয়

**নতুন লেখা:** বাংলায় লেখো। মাঝে কিছু বসালে `Lang.f("লেভেল %s", x)`, জোড়া লাগালে বা মাপলে `Lang.t`, সংখ্যায় `Lang.num` বা `KidUI.bn`। কোনো বাংলা শব্দ দিয়ে তুলনা বা কাটা নয় (`begins_with("মহা...")` ইংরেজিতে মেলে না)। তারপর:
```
py -3 -X utf8 tools/i18n/extract.py      # art_source/i18n/catalog.json
# ইংরেজিটা tools/i18n/en.json-এ লেখো
py -3 -X utf8 tools/i18n/build.py
py -3 -X utf8 tools/i18n/audit.py        # 0 wrong হতে হবে
```
শব্দের ক্রম বদলাতে ইংরেজিতে `"%2$s of %1$s"` চলে।

**দোয়েলের নতুন কথা:** `scripts/learning/voice_lines.gd`-এ এক লাইন -> `tools/godot/voice_list.tscn` (headless) -> `py -3 -X utf8 art_source/session_tools/tsv.py` -> উপরের i18n। না করলে `learning_world_check` ফেল করে। id যেন `letter_NN_` দিয়ে শুরু না হয়।

**নতুন `class_name` বা `.po`:** একবার `--import` লাগে, নইলে "Identifier not declared"।

## 5. পরীক্ষা

Script-গুলো `art_source/session_tools/batch/`-এ (শুধু PC-তে, git-এ নেই)। Session-এর শুরুতে একবার:
```
bash art_source/session_tools/batch/setup.sh      # Temp/tajweed_b, দুটো কপি new আর new2
W=C:/Users/Arvi_Salek/AppData/Local/Temp/tajweed_b
```
| কাজ | কমান্ড |
|---|---|
| সব script ঠিক কি না (৫ সে.) | `bash $W/chk.sh` |
| একটা headless পরীক্ষা | `. $W/env.sh; REPO=$W/new t "নাম\|ENV=১\|res://tests/x.tscn"`, ফল `$W/tests/নাম.txt` |
| জানালা লাগে এমন | `REPO=$W/new2 bash $W/win2.sh "নাম\|ENV\|res://..."`, ফল `$W/win/` |
| সব পুরোনো পরীক্ষা, ৫৯ অংশ (৩৫ মি.) | `bash $W/reg08.sh` (আগে `sync.sh` নিজে চালায়; সাথে নতুনগুলোও) |
| ভিডিও | `bash $W/film.sh "নাম\|SF_PLAYS=s3_l28:mk_groups:30 TAJWEED_LANG=en\|res://tests/show_film.tscn"` |
| গতি, আগে আর পরে | `p7.sh`, `p7t.sh`, তারপর `tools/perf_compare.py` |
| পরীক্ষার APK | `bash $W/apk.sh` |
| ওয়েব বানানো (২ মি.), তারপর তোলা | `bash $W/web.sh`, মালিকের হ্যাঁ পেলে `bash $W/web_up.sh` |
| ZIP | `py -3 $W/zipit.py <folder> <out.zip> <ভেতরের নাম>` (গোপন কিছু থাকলে থামে) |

কোড বদলানোর পর কপিতে নিতে `sync.sh` (new) বা `sync2.sh` (new2)। কপিতে চালালে কাজ করতে করতেও পরীক্ষা চলে।

| পরীক্ষা (`tests/`) | কী দেখে |
|---|---|
| `script_check`, `stage1_check`, `stage2_check -- --stage2`, `stage3_check -- --stage3` | মূল |
| `adventure_check`, `game_feel_check`, `learning_world_check`, `qaida_check`, `qaida567_check` | পুরোনো, সাথে `-- --old-world1` |
| `daily_check`, `skill_list`, `position_check`, `daily_cover`, `daily_play` | 04 |
| `parents_check`, `parents_p3`, `time_check`, `rest_check`, `way_check`, `save_check`, `long_use` | 05 |
| `audit_arabic`, `audit_questions`, `question_bots`, `monkey_check`, `edge_check`, `whole_way`, `look_check`, `old_saves`, `learn_sim`, `level_list` | 06 |
| `level_perf`, `batch07_check` | 07 |
| `lang_check` (`LN_WHAT=levels`, `pages`, `switch`) | 08 |
| `future_stage_check` (নকল স্টেজ আসল গেমে), `stage_validator` (`SV_SELF=1`, `SV_TRY=`), `clock_check` (নিজের ঘড়ি), `slow_walk_check` (১.১৮, ধীর ফোন) | 08.5 |
| `anew_check` (`-- --stage2 --stage3 --open`, আর এগুলো ছাড়া একবার) | "নতুন করে" বোতাম (`Journey.start_anew`), শুধু পরীক্ষার পাতায় |

গেম ছাড়া চলে: `py -3 -X utf8 tools/check_language.py` (লেখা, কণ্ঠ, আরবির সিল; ৪৫ সেকেন্ড), `py -3 -X utf8 tools/asset_report.py <folder> [apk]`। সব পরীক্ষা একসাথে: `reg085.sh`। এক বছরের নকল শিশু: `simall.sh`, তুলনা `cmp.py`।

প্রতিটার উপরে লেখা আছে কী কী ENV নেয়।

**ভুল সংকেত, গেমের দোষ নয়:** headless-এ "Cannot set a buffer on a Multimesh"; `monkey_check`-এ হাতে লেখার ১৯টা ধাপ headless-এ আটকায়, জানালায় চলে; `stage1_bot.gd`-এর script error; `save_check`-এর "main save missing" সতর্কতা (ইচ্ছা করে ভাঙা হয়)। জানালা minimise হলে ভিডিও থেমে যায়।

শেষ ফল (৩০ ডিসেম্বর, 08.5-এর শেষে): ৫৯-এ ৫৯, আর উপরের নতুনগুলো সব ০ ফেল। একটানা ৭৮ লেভেল (`whole_way`) বাংলায় ৩১২/০; ইংরেজিতে একটানা চালানো হয়নি, প্রতি ধাপ আলাদা করে হয়েছে।

## 6. লেভেলের নম্বর আর id

বেশিরভাগ একই (২.৫ = `s2_l05`)। **স্টেজ ১-এর ছয়টা আলাদা:** ১.১৬ = `s1_l19`, ১.১৭ = `s1_l18`, ১.১৮ = `s1_l20`, ১.১৯ = `s1_l21`, ১.২০ = `s1_l16`, ১.২১ = `s1_l17`। id কখনো বদলাবে না, save ওটা দিয়ে।

## 7. কণ্ঠের অবস্থা

| | আছে | নেই |
|---|---|---|
| আরবি (মালিকের গলা) | ৩৭৮ ফাইল | স্টেজ ২-এর সাতটা আরবি শব্দ (`assets/Audio/words/`) |
| বাংলা, দোয়েল | সব | |
| বাংলা, ইমাম | ৩৭ | ২ (`council_1`, `throne_1`) |
| বাংলা, অন্যরা | ০ | ১২৮ (বই চাচা ৫৩, হাকিম চাচা ১৬, রায়হান ১১, তারা চাচা ১১, আবিষ্কারক ১১, বাকিরা) |
| ইংরেজি, সবাই | ০ | ১,৫৬৬ |

- তালিকা চরিত্র ধরে: `art_source/batch08_voice/` (`voice_recording/bn`, `/en`)। পুরোনো তালিকা `art_source/stage2/awaj/ONNO.tsv`।
- দোয়েল বানানোর script `art_source/stage1/awaj/make.py` (Cartesia, কণ্ঠ "Pooja", ৩ semitone উঁচু)। Key শুধু environment-এ (`CARTESIA_API_KEY`), কোথাও লেখা বা দেখানো নয়।
- মালিকের কণ্ঠ বাছা আর হ্যাঁ ছাড়া নতুন কণ্ঠ নয়। দোয়েলের নতুন লাইনগুলো মালিক এখনো শোনেননি।

## 8. যা বাকি

**মালিক বা মানুষের কাজ**
1. APK সস্তা ফোনে (৩ থেকে ৪ GB): `art_source/TajweedTest_batch08_5_2026-12-30.apk`, কীভাবে `art_source/batch07_2026-12-30/20-PHYSICAL-DEVICE-TEST-GUIDE.md`।
2. শিশু ৫ জন, কায়দার শিক্ষক, দুজন অভিভাবক: `art_source/batch06_2026-12-30/HUMAN-CHECKLIST.md`।
3. আলিম: ১২৭টা লেখা (`art_source/batch08_2026-12-30/RELIGIOUS-REVIEW-CHECKLIST.csv`), ৩.১৩-তে শিশু محمد-এর হরফ সাজায়, আল-খাওয়ারিজমির দশ টুকরা।
4. অন্য চরিত্রদের কণ্ঠ বাছা। "Book Uncle" নামটা ঠিক কি না।
5. ZIP দেখে বলা: push, PR আর merge করা যাবে কি না।

**আমার কাজ, মালিকের হ্যাঁ পেলে**
1. **APK ২৭৯ MB থেকে ২০০-র নিচে।** হিসাব `art_source/batch07_2026-12-30/15-APK-SIZE-ANALYSIS.md`: ছবি ১০৩, আওয়াজ ৭২.৫, মডেল ৬৬.৬, Godot ২৪ MB। বাংলা কথা ৯৬ থেকে ৫৬ kbps (২৫ থেকে ৩০ MB; আগে নমুনা শোনানো, মূল ফাইলের কপি রেখে), অব্যবহৃত ছবি (`assets/Environment/animals`-এর Lion, Elephant, Zebra, `main_menu_bg.png`; ৮ MB), তারপর পুরোনো দৌড়ের মডেল বাছাই। মালিককে নমুনা বানানোর কথা জিজ্ঞেস করা আছে, উত্তর আসেনি।
2. push, তারপর `stage3/feedback-24`-এর উপর draft PR।
3. কণ্ঠ বাছা হলে ১৩০ লাইন বানানো।
4. আসল app থেকে INTERNET অনুমতি বাদ (গেম ব্যবহার করে না, "গেম সম্পর্কে" পাতায় লেখা কিছু পাঠানো হয় না)। `export_presets.cfg` মালিকের, আগে জিজ্ঞেস।

**জানা ছোট জিনিস, এখন রেখে দেওয়া**
- দিনে একটা ছোট্ট অভিযানে (প্রায় ৫ প্রশ্ন) ২৬৬টা জিনিস পুরো ঘোরে না: একটা মুরাক্কাব সবচেয়ে বেশি অপেক্ষা করে গড়ে ১৪১ দিন (আগে ২৫৭)। দিনে তিনটায় সব ঘোরে।
- ৩.৯-এ ২১৮ draw call, আরও ১৫ জায়গায় ১৫০-এর বেশি।
- এক ফোনে একজন শিশু, আলাদা profile নেই।
- ফোনের তারিখ এগোলে নতুন দিন ধরে।
- হাতের লেখা সুন্দর হলো কি না গেম বিচার করে না।
- ইংরেজি ২০:৯ আর ৪:৩ পর্দায় আলাদা করে দেখা হয়নি।
