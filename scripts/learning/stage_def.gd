extends RefCounted
## StageDef - what one stage tells the rest of the game about itself. The three stages have theirs in stage_defs/; a later one writes its own script on this one, says what is its own and leaves the rest
## as it is here. It holds no pictures, no models and no sounds: only paths, so that knowing a stage costs nothing (StageBook). How to add one: docs/FUTURE-STAGES.md. The checking tool: tests/stage_validator.tscn.
##
## Three things may never change once children have played it: world(), level_prefix() and the ids of levels and items. The save knows them.

# Who it is ---------------------------------------------------------------------------------------------------------------

## The lasting name of the stage in the save and in every level ("world" of its levels).
func world() -> String:
	return ""


## Its place among the stages (1, 2, 3 ...), only for the order: what is shown is counted anew.
func order() -> int:
	return 0


## Every level id begins with it ("s2_l"), and no other stage's does.
func level_prefix() -> String:
	return ""


## {"id", "num", "name", "topic", "type", "status", "color"} as in Curriculum.WORLDS. The names are Bangla texts; their English comes from tools/i18n.
func info() -> Dictionary:
	return {}


## Is it given to children? Not ready: it is nowhere to be seen, and what the save knows of it stays untouched.
func is_ready() -> bool:
	return false


## Only for tests: such a stage never comes into the game that is given away (StageBook.LATER, the checking tool).
func is_test() -> bool:
	return false


# Its levels ----------------------------------------------------------------------------------------------------------------

## Dictionaries like those of Curriculum.STAGE3: {"id", "world", "chapter", "title", "kind", "new", "review", "steps", "set", ...}. Any number of them.
func levels() -> Array[Dictionary]:
	return []


func chapters() -> Array[Dictionary]:
	return []


## What a level is for, in one sentence (level id -> text). For the grown-ups' lists and the checking tool.
func aims() -> Dictionary:
	return {}


## The game of a step: step -> path of the script. Known steps (MissionScreen.ACTIVITIES, SCENES, "run", "check", "celebrate") need not stand here.
func games() -> Dictionary:
	return {}


## Told parts: step -> path of the script.
func scenes() -> Dictionary:
	return {}


## The picture of each step in the row over the games: step -> keepsake (assets/premium/ui/rewards/R_<name>.png).
func pictures() -> Dictionary:
	return {}


## Which of its steps ask for the stars. Several: their answers are added up. (The general "check" always does.)
func checks() -> Array[String]:
	return []


# The way to it, and out of it ------------------------------------------------------------------------------------------------

## The stage that has to be done first ("": none).
func after() -> String:
	return ""


## Something more that has to be so before it opens.
func may_open() -> bool:
	return true


## Is it done? By itself: when every level is passed.
func is_done() -> bool:
	return _journey().call("next_mission_id", world()).is_empty()


## The script of its map (extends Control; the signals of journey_map.gd; gets "world_id").
func map_script() -> String:
	return "res://scripts/learning/journey_map.gd"


## Its island on the map of all stages ("শেখার জগৎ", WorldIsles): {"lands": [[model of the land, its rim, x, z, size], ...], "num": where its number is, "things": [[model, x, z, size, turn, height over the
## grass], ...], "tufts": grass along the edge}. A "~" before a name: a plant, a "+": not on Low. {}: green land with some trees. Names only: nothing is loaded before the map is opened, and of a stage that is
## not ready nothing is asked at all (it lies in the clouds).
func isle() -> Dictionary:
	return {}


# What it teaches -------------------------------------------------------------------------------------------------------------

## Every id of a thing it teaches that no other stage has begins with it ("zz1:"). "": it teaches only things that are known already.
func item_prefix() -> String:
	return ""


## Is this thing one of its own?
func owns(id: String) -> bool:
	return not item_prefix().is_empty() and id.begins_with(item_prefix())


## {"id", "letter": what is written, "bangla": its name, "kind"}, {}: there is no such thing. Whatever a stage teaches (a word, a sign, a rule, a row) is described like this.
func item(_id: String) -> Dictionary:
	return {}


## How it sounds (only approved recordings), null: it has no sound.
func sound(_id: String) -> AudioStream:
	return null


## Two things that sound the same have the same one here (they may not lie beside each other when the ear is asked).
func sound_id(id: String) -> String:
	return id


## What may be taken for it, the likeliest first.
func alike(_id: String) -> Array[String]:
	return []


## All it teaches, each once: by itself what is "new" in its levels.
func items() -> Array[String]:
	var out: Array[String] = []
	for entry in levels():
		for id: Variant in entry.get("new", []):
			if not out.has(str(id)):
				out.append(str(id))
	return out


## Things that must never be hidden, taken apart, put together, shown wrong, thrown or broken (names of Allah, of prophets). The games ask StageBook.is_protected.
func protected_items() -> Array[String]:
	return []


# The little adventure of the day ---------------------------------------------------------------------------------------------

## Fills entry["steps"], entry["set"] and entry["review"] with a game that asks just these (see Daily). By itself: one of daily_games(), if there is one. Nothing filled in: this stage has no little adventure.
func daily(entry: Dictionary, rows: Array, last_games: Array) -> void:
	var games_ := daily_games()
	if games_.is_empty():
		return
	var fresh := games_.filter(func(one: String) -> bool: return not last_games.has(one))
	var game: String = (fresh if not fresh.is_empty() else Array(games_)).pick_random()
	var ids: Array = rows.map(func(row: Dictionary) -> String: return row["id"])
	var pool := ids.duplicate()
	var known: Array = (load("res://scripts/learning/daily.gd") as GDScript).call("met", world())
	for id: String in ids:
		for other in alike(id):
			if known.has(other) and not pool.has(other):
				pool.append(other)
	known.shuffle()
	for id: String in known:
		if pool.size() < ids.size() + 4 and not pool.has(id):
			pool.append(id)
	entry["review"] = pool
	entry["steps"].append(game)
	entry["set"][game] = {"just": ids, "many": ids.size(), "rounds_total": ids.size()}


## Is there a little adventure from it at all? (Whoever writes daily() anew and has no daily_games() says so here.)
func has_daily() -> bool:
	return not daily_games().is_empty()


## Steps that can ask any thing of this stage one by one ("just" of MiniGame).
func daily_games() -> Array[String]:
	return []


# For the grown-ups -------------------------------------------------------------------------------------------------------------

## The word for what it teaches ("হরফ"), a picture of the kit, and the short word under its number.
func things() -> String:
	return ""


func picture() -> String:
	return "i_book"


func known_words() -> String:
	return things()


## Lines for the page of its learning: [[text, Vector2i(right alone, wrong alone)], ...]. By itself: heard, seen, and every kind of question that was asked.
func facts() -> Array:
	var Facts: GDScript = load("res://scripts/learning/parent_facts.gd")
	var Skills: GDScript = load("res://scripts/learning/skills.gd")
	var all := items()
	var out := [["শুনে", Facts.call("ear", all)], ["দেখে", Facts.call("eye", all)]]
	for kind: String in Skills.get_script_constant_map()["KINDS"]:
		var n: Vector2i = Facts.call("alone_in", all, [kind])
		if not kind in ["audio", "visual"] and n != Vector2i.ZERO and out.size() < 5:
			out.append([Skills.get_script_constant_map()["NAMES"][kind], n])
	return out


# What else -----------------------------------------------------------------------------------------------------------------------

## The things its levels leave in the child's bag: {"c_<level id>": ["collect", name, "", picture]} (Rewards.DEFS).
func rewards() -> Dictionary:
	return {}


## Do its levels let the village grow, as those of stage 1?
func grows_village() -> bool:
	return false


## Doel's and the others' lines: [[id, Bangla text, when it is heard], ...]. The id begins with level_prefix() or the name of the stage.
func lines() -> Array:
	return []


## Keys of its own in the save -> "learning" (goes when only what was learned is wiped) or "adventure".
func save_keys() -> Dictionary:
	return {}


## A book of words of its own, "res://.../%s.po" (%s: the language), "": its words stand with all others in assets/lang.
func words_file() -> String:
	return ""


## What it may cost on a cheap phone (tests/level_perf.gd is held against it).
func budget() -> Dictionary:
	return {"draw_calls": 150, "triangles": 120000, "texture_mb": 180}


static func _journey() -> GDScript:
	return load("res://scripts/learning/journey.gd")
