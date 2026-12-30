# How to add a stage

For whoever builds the next stage of Tajweed Runner. Everything here was tried with made-up stages (`tests/future/`); the examples are abstract on purpose ("sign A1", "row B1 B2") and say nothing about what Stage 4 will be. **What a stage teaches comes from the owner and the book, never from this file.**

Short: a stage is one script that describes itself (a `StageDef`), one line in `StageBook.LATER`, its games, pictures and texts. The map of the child's way, the save, what is known, help, revision, the pages for grown-ups, the clock and both languages find it from there.

## Which systems come by themselves

| | A. Comes by itself | B. Say it in the StageDef | C. Has to be built | D. People decide |
|---|---|---|---|---|
| Way | order, locks, "next level", stars, place kept, played again | `after()`, `may_open()`, `is_done()` | a map of its own (else the general one) | names, story, order of lessons |
| Lessons | screen of a level, steps, check, celebration | `levels()`, `chapters()`, `aims()` | games that ask in a new way; told parts | the pages of the book |
| What is known | alone / with help, mix-ups, days, "wants to be seen again" | `item_prefix()`, `item()`, `alike()`; in a game `const TEACHES` | nothing | when something counts as known |
| Help | age groups, more or less help, same conditions for the stars | nothing | a game that shows help in a way of its own | nothing |
| Revision | reasons, days, turns of the stages, longest wait first | `daily_games()` | `daily()` when no game can ask single things | how much a child should do a day |
| Grown-ups | tab, numbers, bars, advice, week, minutes | `things()`, `picture()`, `known_words()` | a page of its own in place of "one by one" | wording |
| Clock | minutes, goodbye, pause, background | nothing | a screen outside MissionScreen needs a `PlayClock` | minutes a day |
| Save | stars, place, what is known, wipe, a version that does not know the stage | `save_keys()` | moving old data, if ids ever change (do not) | nothing |
| Words | labels, numbers, reading time without a voice | `lines()`, `words_file()` | English texts | the English; what speaks of religion |
| Voice | plays when the file is there, words when not | ids in `lines()` | recordings | who speaks; every Arabic recording |
| What must stay whole | kept out of games that take things apart | `protected_items()`; in a game `const BREAKS` | nothing | which things, and which games are respectful: an alim |
| Phone | loaded when opened, let go when left | `budget()` | light scenes | a look on a real phone |

## Files

Must be there:
```
scripts/learning/stage_defs/<name>.gd      the description (extends stage_def.gd)
scripts/learning/stage_book.gd             one line in LATER
tools/i18n/en.json                         English of every new Bangla text (tools write the rest)
CREDITS.md                                 a line for every outside file
docs/stages/STAGE-0N.md                    the plan the owner has approved
```
When needed: `scripts/learning/<place>/*.gd` (games, told parts, map), `assets/premium/<place>/`, `assets/Audio/voice_bn/<id>.ogg`, `assets/Audio/<arabic folder>/` (the owner's recordings; then `tools/language_counts.json`).

## Names that can never change

The save knows them. Choose them once: `world()` (`"test_a"`), `level_prefix()` (`"zza_l"`, two digits follow), `item_prefix()` (`"zza:"`). None may begin like another stage's; `mk_` and `02_ba` are taken. What a player sees (number, title) is free: numbers are counted anew.

## Step by step

**1. Describe it.** The smallest stage that works (`tests/future/stage_a.gd` is the whole of it):
```gdscript
extends "res://scripts/learning/stage_def.gd"
func world() -> String: return "test_a"
func order() -> int: return 91
func level_prefix() -> String: return "zza_l"
func item_prefix() -> String: return "zza:"
func after() -> String: return "murakkab"
func is_ready() -> bool: return false        # stays unseen until the owner says yes
func info() -> Dictionary: return {"id": "test_a", "num": 91, "name": "...", "topic": "...", "type": "sign", "status": "playable", "color": Color("4C9A3F")}
func things() -> String: return "..."
func levels() -> Array[Dictionary]:
	return [{"id": "zza_l01", "world": "test_a", "chapter": 910, "title": "...", "kind": "treasure", "new": ["zza:1", "zza:2"], "review": [], "steps": ["firefly", "check", "celebrate"], "check": 4, "ride": "runner", "scene": "river"}]
func aims() -> Dictionary: return {"zza_l01": "tell two signs apart"}
func item(id: String) -> Dictionary: return {"id": id, "letter": "A1", "bangla": "A1", "kind": "sign"}   # {} for what does not exist
```
**2. Put it in.** `const LATER: Array[String] = ["res://scripts/learning/stage_defs/<name>.gd"]`. As long as `is_ready()` is false no child sees it.

**3. Look at it with the checking tool**, from the first day on:
```
godot --headless --path . res://tests/stage_validator.tscn
SV_TRY=res://scripts/learning/stage_defs/<name>.gd   (before it stands in LATER)
```

**4. A game of its own.** Extend `scripts/ui/mini_games/mini_game.gd`; `tests/future/test_order.gd` is the smallest one (40 lines).
- `_start_round(question)`: lay the things there. A touch: `if _answer(id): ...` and at the end `_round_done()`. `_choice_control(id)`: what Doel points at.
- `const TEACHES := "sequence"` (one of `Skills.KINDS`), or `"none"` when it asks nothing. Without it the checking tool stops you: what is not declared would be counted as seeing.
- `const BREAKS := true` when it takes things apart, hides, mixes, throws or shows them wrong.
- Name it in `games()`: `{"zzb_order": "res://..."}`. Asks for the stars: name the step in `checks()` too. Several checks are added up.
- After the stars a miss is looked at once more only if the stage has a game for it: `"mend"` in `games()` (it gets `errors`: [{"item", "taken"}]). Without it the level simply ends.
- Never build the help yourself: `help_after()`, `support_level()` and `_choice_count()` follow the age. In a check nobody helps, and the conditions are the same for all of one age.

**5. A told part**: extend `scripts/learning/stages/scene.gd` (`_play()` with `_say`, `_tell`, `_caption`). "Say it again", », and the wait for reading come with it. In the last level of a stage there is no "say it again" button.

**6. Bring the old things back.** Put things of the earlier levels and stages into `"review"` of every level. The little adventure cannot carry it alone: it asks about 5 things a day, and three stages have 266 already. Measured: with 100 more things and one adventure a day 151 lie untouched for more than 60 days; with three a day none.

**7. Words.** Bangla stands in the script (`Lang.t`, `Lang.f`, `Lang.num` where a text is put together). Then `tools/i18n/extract.py`, English into `tools/i18n/en.json`, `build.py`, and `tools/check_language.py`.

**8. Voices.** Lines go into `lines()`: `["zzb_hello", "Bangla text", "when it is heard"]`. Run `tests/voice_list.tscn`; the list in `docs/voice-lines-bn.md` is what gets recorded. File name = id. English later: `assets/Audio/voice_en/<id>.ogg`, no code. No voice: the words stand there as long as one reads them. One recording for many: `letter_this` ("এটা হলো" / "This is") is said once, then the Arabic recording of the letter; never record "This is Ba".

**9. Arabic.** Only recordings the owner made or approved, through `sound(id)`. Never made by a machine, cut or pressed anew. `tools/check_language.py --arabic` holds a seal over all of them. No recording yet: `sound()` gives null, and the things are asked by the eye only.

**10. Open it.** The owner says yes, `is_ready()` becomes true, all tests run.

## Save

- Never rename or reuse an id. A level that is taken out leaves its stars in the save; that is fine.
- Own keys begin with the name of the stage and stand in `save_keys()` ("learning": goes with "wipe what was learned", "adventure": goes with the whole wipe).
- Every value is read as if it could be broken: ask `is Dictionary`, `is Array` first.
- An older game that meets a newer save shows what it knows and throws nothing away (tested both ways).

## Phones

Aim for less than 150 draw calls and 120,000 triangles on Low, never more than 220 (the heaviest place of today). No `preload` in a StageDef. Models baked with `tools/blender/bake_all.sh`; many of one thing: MultiMesh; small round things: `SmallShapes`. `tests/level_perf.tscn` measures every step. A stage weighs about 20 to 30 MB in the APK by today's stages, and 25 to 30 MB of Bangla voice for every 1,000 lines.

## Commands before a pull request

```
tests/script_check.tscn           every script loads
tests/stage_validator.tscn        the stage hangs together      (SV_SELF=1: the tool itself)
tests/future_stage_check.tscn     the registry still takes in unknown stages
tests/daily_check.tscn  tests/time_check.tscn  tests/clock_check.tscn  tests/save_check.tscn  tests/old_saves.tscn  tests/parents_check.tscn
tests/lang_check.tscn             nothing Bangla in English, everything fits
py -3 -X utf8 tools/check_language.py
py -3 -X utf8 tools/asset_report.py <folder>
```
and all of `docs/SESSION-GUIDE.md`, "Tests".

## Before children get it

- [ ] The owner has compared every level with the book: these pages, nothing more, nothing missing.
- [ ] An alim has read all Arabic, every text that speaks of religion, the list `protected_items()` and what the games do with each.
- [ ] Every Arabic recording is the owner's or approved by the owner.
- [ ] Checking tool: 0 errors; each warning has a reason written down.
- [ ] Somebody who teaches children has read the English.
- [ ] A cheap phone (4 GB) has played it from the first to the last level.
- [ ] Five or six children have played it, and somebody has only watched.
- [ ] A save from the version before was opened with it; nothing was lost.
- [ ] `CREDITS.md`, `docs/HANDOFF.md`, `docs/PROGRESS.md`.

## What the registry does not do (by hand, if the stage wants it)

These still name the three stages. A new stage works without them; it only does not have that thing:
- a certificate of its own (`scripts/family/certificates.gd`, `certificate_card.gd`, `shelf_page.gd`);
- a place of its own behind the stars and in the run (`celebration_page.gd`, `mission_screen.gd`: `s2_`, `s3_`);
- keepsakes and milestones of the shelf (`rewards.gd`);
- lands on the old world map and its names (`map_lands.gd`, `world_popup.gd`, `game_journey_screen.gd`);
- after the last level of a stage a farewell and the way into the next one (`home_hub.gd` `_go_on` knows only 2 to 3; else the child is back Home, where "Play" leads to the new stage);
- `Curriculum.STAGE1` to `STAGE3` and the old worlds w3 to w7, which are not used.
