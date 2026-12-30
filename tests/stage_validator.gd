extends Node
## The checking tool for stages (Batch 08.5, phase 13): looks at every stage in the registry (StageBook), ready or not, and says what is wrong BEFORE a child meets it.
##
##   godot --headless --path . res://tests/stage_validator.tscn                    the game as it is
##   SV_ONLY=<world>       only this stage           SV_OUT=<file .csv>   the findings as a table
##   SV_TRY=<res://path>   a stage script that is not in StageBook.LATER yet (while it is being written)
##   SV_SELF=1             the tool looks at itself: a good made-up stage has to pass, and each of the broken ones has to be caught
##
## ERROR: must be put right (exit code 1). WARNING: look at it, it may be meant so. HUMAN: no tool can decide it.
## A game that asks nothing on purpose is no error: it says so (const TEACHES := "none").

const Book = preload("res://scripts/learning/stage_book.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Past = preload("res://tests/learn_past.gd")

## Steps the screen of a level knows by itself.
const OWN_STEPS := ["run", "check", "celebrate"]
const MAP_SIGNALS := ["closed", "back_requested", "mission_requested"]
## Names no game may take apart, hide or show wrong. If one stands in a thing of a new stage, the stage has to say whether it is protected; whether the list is complete is for an alim.
const HOLY := ["الله", "محمد", "احمد", "أحمد", "ابراهيم", "إبراهيم", "اسمعيل", "إسماعيل", "رحمن", "رحيم", "قرآن", "قرءان"]
const LEVELS := {"letters": 22, "joined": 24, "murakkab": 32}

var found: Array[Dictionary] = []


func _ready() -> void:
	Past.fresh()
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	Lang.use("bn")
	await get_tree().process_frame
	if OS.has_environment("SV_SELF"):
		_self()
		return
	if OS.has_environment("SV_TRY"):
		Book.use_for_test([(load(OS.get_environment("SV_TRY")) as GDScript).new()])
	else:
		_the_game()
	for one: RefCounted in Book.all():
		if not OS.has_environment("SV_ONLY") or one.world() == OS.get_environment("SV_ONLY"):
			look_at(one)
	_say()


func _say() -> void:
	var count := {"ERROR": 0, "WARNING": 0, "HUMAN": 0}
	var rows: Array[String] = ["severity,code,stage,where,what,what_to_do"]
	for kind: String in count:
		for one in found:
			if one["kind"] == kind:
				count[kind] += 1
				print("%s [%s] %s %s: %s -> %s" % [kind, one["code"], one["stage"], one["where"], one["what"], one["do"]])
				rows.append(",".join([kind, one["code"], one["stage"], one["where"], one["what"], one["do"]].map(func(v: Variant) -> String: return "\"%s\"" % str(v).replace("\"", "'"))))
	if OS.has_environment("SV_OUT"):
		FileAccess.open(OS.get_environment("SV_OUT"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")
	Past.fresh()
	print("stage_validator: %d errors, %d warnings, %d for people to decide" % [count["ERROR"], count["WARNING"], count["HUMAN"]])
	get_tree().quit(mini(1, count["ERROR"]))


func _note(kind: String, code: String, stage: String, where: String, what: String, do_: String) -> void:
	found.append({"kind": kind, "code": code, "stage": stage, "where": where, "what": what, "do": do_})


# The game as a whole ----------------------------------------------------------------------------------------------------------

func _the_game() -> void:
	for path in Book.LATER:
		if path.begins_with("res://tests") or (load(path) as GDScript).new().is_test():
			_note("ERROR", "test-in-game", path, "StageBook.LATER", "a stage for tests stands in the game", "take the line out of LATER")
	for id: String in LEVELS:
		if Curriculum.missions_of(id).size() != LEVELS[id]:
			_note("ERROR", "level-count", id, "Curriculum", "%d levels instead of %d" % [Curriculum.missions_of(id).size(), LEVELS[id]], "the approved stages keep their levels")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	if presets.count("exclude_filter=\"") > presets.count("exclude_filter=\"tests/*"):
		_note("ERROR", "tests-exported", "game", "export_presets.cfg", "a preset does not leave out tests/*", "add tests/* to its exclude_filter")


# One stage --------------------------------------------------------------------------------------------------------------------

func look_at(one: RefCounted) -> void:
	var name_: String = one.world()
	var later: bool = not Book.MADE.has((one.get_script() as Script).resource_path)
	var others := Book.all().filter(func(o: RefCounted) -> bool: return o != one)
	_who(one, name_, later, others)
	_levels(one, name_, later, others)
	_things(one, name_, later)
	_words(one, name_, later)
	_save(one, name_, others)
	if later and one.is_ready():
		if not found.any(func(f: Dictionary) -> bool: return f["kind"] == "ERROR" and f["stage"] == name_):      # (only a stage that can be read can be walked through)
			_adventure(one, name_)
			_pages(one, name_)
	if one.is_ready() and not found.any(func(f: Dictionary) -> bool: return f["kind"] == "ERROR" and f["stage"] == name_):
		_walk(one, name_)
	if later:
		_note("HUMAN", "book", name_, "levels()", "are these exactly the pages of the book, nothing more, nothing missing?", "the owner compares with the Qaida")
		_note("HUMAN", "alim", name_, "item()", "are all Arabic texts and the way they are read right?", "an alim reads the list of things")
		_note("HUMAN", "english", name_, "tools/i18n/en.json", "is the English right and simple enough?", "somebody who teaches children in English reads it")
		_note("HUMAN", "children", name_, "all levels", "do children understand it without being told?", "watch 5 to 6 children play")


func _who(one: RefCounted, name_: String, later: bool, others: Array) -> void:
	if name_.is_empty():
		_note("ERROR", "no-name", "?", "world()", "the stage has no lasting name", "give it one; the save will know it for ever")
	for o: RefCounted in others:
		if o.world() == name_:
			_note("ERROR", "stage-twice", name_, "world()", "two stages have this name", "choose another")
		if o.order() == one.order():
			_note("ERROR", "order-twice", name_, "order()", "same place as %s" % o.world(), "give it the next free number")
		if not one.level_prefix().is_empty() and not o.level_prefix().is_empty() and (one.level_prefix().begins_with(o.level_prefix()) or o.level_prefix().begins_with(one.level_prefix())):
			_note("ERROR", "prefix-clash", name_, "level_prefix()", "%s and %s of %s cannot be told apart" % [one.level_prefix(), o.level_prefix(), o.world()], "choose another beginning")
		if later and not one.item_prefix().is_empty() and not o.item_prefix().is_empty() and (one.item_prefix().begins_with(o.item_prefix()) or o.item_prefix().begins_with(one.item_prefix())):
			_note("ERROR", "prefix-clash", name_, "item_prefix()", "clashes with %s" % o.world(), "choose another beginning")
	if later:
		if one.level_prefix().is_empty():
			_note("ERROR", "no-prefix", name_, "level_prefix()", "level ids need a common beginning", "for example \"s9_l\"")
		if not one.item_prefix().is_empty():
			for id: String in ["mk_15_1_1", "02_ba", "02_ba@medial"]:
				if id.begins_with(one.item_prefix()):
					_note("ERROR", "prefix-clash", name_, "item_prefix()", "would take over %s of an older stage" % id, "choose another beginning")
	for key in ["id", "num", "name", "topic", "color"]:
		if not one.info().has(key):
			_note("ERROR", "info", name_, "info()", "\"%s\" is missing" % key, "see Curriculum.WORLDS")
	# the way to it
	var seen: Array[String] = [name_]
	var before: String = one.after()
	while not before.is_empty():
		if seen.has(before):
			_note("ERROR", "circle", name_, "after()", "the stages wait for each other: %s" % " > ".join(seen + [before]), "one of them has to come first")
			break
		seen.append(before)
		var there := Book.of(before)
		if there == null:
			_note("ERROR", "unknown-before", name_, "after()", "there is no stage \"%s\"" % before, "name one that is in StageBook")
			break
		if one.is_ready() and not there.is_ready():
			_note("ERROR", "never-opens", name_, "after()", "%s is not ready, so this one can never open" % before, "make that one ready first")
		before = there.after()
	if not ResourceLoader.exists(one.map_script()):
		_note("ERROR", "no-map", name_, "map_script()", "%s does not exist" % one.map_script(), "give the path of a map, or leave the function out")
	else:
		var map: Script = load(one.map_script())
		for sig in MAP_SIGNALS:
			if not map.get_script_signal_list().any(func(s: Dictionary) -> bool: return s["name"] == sig):
				_note("ERROR", "map-signal", name_, one.map_script().get_file(), "has no signal %s" % sig, "Home waits for it (see journey_map.gd)")


func _path(one: RefCounted, step: String) -> String:
	for those: Dictionary in [one.games(), one.scenes(), MissionScreen.ACTIVITIES, MissionScreen.SCENES]:
		if those.has(step):
			return str(those[step])
	return ""


func _levels(one: RefCounted, name_: String, later: bool, others: Array) -> void:
	var taken := {}
	for o: RefCounted in others:
		for entry: Dictionary in o.levels():
			taken[entry["id"]] = o.world()
	var chapters: Array = one.chapters().map(func(c: Dictionary) -> int: return int(c["num"]))
	var steps := {}
	var many := 0
	if one.levels().is_empty():
		_note("ERROR", "no-levels", name_, "levels()", "it has none", "write them, or leave is_ready() false")
	for entry: Dictionary in one.levels():
		var id := str(entry.get("id", ""))
		many += 1
		if taken.has(id):
			_note("ERROR", "level-twice", name_, id, "this id is there already (%s)" % taken[id], "every level needs its own")
		taken[id] = name_
		if not id.begins_with(one.level_prefix()):
			_note("ERROR", "level-id", name_, id, "does not begin with %s" % one.level_prefix(), "the game finds a level by its beginning")
		if later and str(entry.get("world", "")) != name_:
			_note("ERROR", "level-world", name_, id, "\"world\" is \"%s\"" % entry.get("world", ""), "write \"%s\"" % name_)
		if not chapters.is_empty() and entry.has("chapter") and not chapters.has(int(entry["chapter"])):
			_note("ERROR", "chapter", name_, id, "chapter %s is not in chapters()" % entry["chapter"], "add it there")
		if later and str(one.aims().get(id, "")).is_empty():
			_note("ERROR", "no-aim", name_, id, "nobody knows what this level is for", "one sentence in aims()")
		var those: Array = entry.get("steps", [])
		if not those.has("celebrate"):
			_note("ERROR", "no-end", name_, id, "it has no step \"celebrate\"", "without it the level is never passed")
		var asks := those.has("check") or those.has("run") or those.any(func(s: String) -> bool: return one.checks().has(s) or s.begins_with("last_") or s.contains("check") or s.contains("exam") or s.contains("key"))
		if later and not asks:
			_note("WARNING", "no-check", name_, id, "nothing in it asks for the stars: everybody gets them", "right for a feast; else name the asking step in checks()")
		for step: String in those:
			steps[step] = id
			if OWN_STEPS.has(step):
				continue
			var path := _path(one, step)
			if path.is_empty():
				_note("ERROR", "unknown-step", name_, id, "nobody knows the step \"%s\"" % step, "add it to games() or scenes()")
			elif not ResourceLoader.exists(path):
				_note("ERROR", "no-script", name_, id, "%s of the step \"%s\" does not exist" % [path, step], "write it or mend the path")
		for list in ["new", "review"]:
			for thing: Variant in entry.get(list, []):
				_thing_is(one, name_, id, str(thing), list)
		_deep(one, name_, id, entry.get("set", {}))
	for step: String in one.checks():
		if not steps.has(step):
			_note("WARNING", "check-unused", name_, "checks()", "no level has the step \"%s\"" % step, "take it out or use it")
	for id: String in one.aims():
		if later and not taken.has(id):
			_note("WARNING", "aim-unused", name_, "aims()", "there is no level %s" % id, "take it out")
	if not later:
		return
	for step: String in steps:
		var path := _path(one, step)
		if OWN_STEPS.has(step) or path.is_empty() or not ResourceLoader.exists(path) or not one.games().has(step):
			continue
		if Skills.declared(load(path)).is_empty():
			_note("ERROR", "untracked", name_, path.get_file(), "the game does not say what an answer shows", "const TEACHES := one of %s, or \"none\" when it asks nothing" % [Skills.KINDS])
		elif Skills.declared(load(path)) != Skills.NONE and not Skills.KINDS.has(Skills.kind(Skills.declared(load(path)))) and not Skills.declared(load(path)) in ["practice", "self", "shown"]:
			_note("ERROR", "unknown-skill", name_, path.get_file(), "there is no kind \"%s\"" % Skills.declared(load(path)), "use one of %s" % [Skills.KINDS])
		if one.protected_items().is_empty():
			continue
		var said: Variant = Skills.says(load(path), "BREAKS", null)
		if said == null:
			_note("WARNING", "breaks", name_, path.get_file(), "the stage has protected things, and this game does not say whether it takes things apart or shows them wrong", "const BREAKS := true or false")
		elif said and one.levels().any(func(l: Dictionary) -> bool: return (l["steps"] as Array).has(step) and _names(l.get("set", {}).get(step, {})).any(func(id: String) -> bool: return one.protected_items().has(id))):
			_note("ERROR", "protected-broken", name_, path.get_file(), "a level gives it something protected by name", "take it out of \"set\"")
	for step: String in one.games():
		if not steps.has(step) and not one.daily_games().has(step):
			_note("WARNING", "game-unused", name_, "games()", "no level has the step \"%s\"" % step, "take it out or use it")


## Every id that stands somewhere in the settings of a step.
func _names(what: Variant) -> Array[String]:
	var out: Array[String] = []
	if what is String:
		out.append(what)
	elif what is Array or what is Dictionary:
		for v: Variant in (what if what is Array else (what as Dictionary).values()):
			out.append_array(_names(v))
	return out


func _thing_is(one: RefCounted, name_: String, where: String, id: String, list: String) -> void:
	var thing: Dictionary = one.item(id) if one.owns(id) else ListenManager.get_letter(id)
	if thing.is_empty():
		_note("ERROR", "unknown-thing", name_, where, "\"%s\" in \"%s\" is no thing the game knows" % [id, list], "describe it in item(), or mend the id")


## Ids that stand deep in the settings of a step (answers, boards) have to be known as well.
func _deep(one: RefCounted, name_: String, where: String, what: Variant) -> void:
	if what is Dictionary:
		for key: Variant in what:
			_deep(one, name_, where, what[key])
	elif what is Array:
		for v: Variant in what:
			_deep(one, name_, where, v)
	elif what is String and (one.owns(what) or RegEx.create_from_string("^(mk_\\d+_\\d+_\\d+|\\d\\d_[a-z]+(@[a-z]+)?)$").search(what) != null):
		_thing_is(one, name_, where, what, "set")


func _things(one: RefCounted, name_: String, later: bool) -> void:
	var by_ear := {}
	for entry: Dictionary in one.levels():
		for step: String in entry.get("steps", []):
			var path := _path(one, step)
			if one.games().has(step) and ResourceLoader.exists(path) and Skills.of_script(load(path)) == Skills.AUDIO or step == "check":
				for id: Variant in entry.get("new", []):
					by_ear[str(id)] = entry["id"]
	var silent: Array[String] = []
	if later:
		for id: String in one.items():
			if not one.owns(id):
				continue
			var thing: Dictionary = one.item(id)
			for key in ["letter", "bangla", "kind"]:
				if str(thing.get(key, "")).is_empty() and not thing.is_empty():
					_note("ERROR", "thing", name_, id, "\"%s\" is missing" % key, "fill it in item()")
			if one.sound(id) == null:
				silent.append(id)
				if by_ear.has(id):
					_note("ERROR", "no-sound", name_, id, "%s asks for it by ear, and there is no approved recording" % by_ear[id], "the owner records it; until then ask by the eye only")
			for other: String in one.alike(id):
				if ListenManager.get_letter(other).is_empty() and one.item(other).is_empty():
					_note("ERROR", "unknown-thing", name_, id, "alike() names \"%s\", which is nothing" % other, "mend the id")
			for holy: String in HOLY:
				if str(thing.get("letter", "")).contains(holy) and not one.protected_items().has(id):
					_note("HUMAN", "holy-name", name_, id, "%s holds %s and is not in protected_items()" % [thing["letter"], holy], "ask an alim; if in doubt protect it")
		if not silent.is_empty():
			_note("WARNING", "silent-things", name_, "sound()", "%d things have no recording (%s ...)" % [silent.size(), silent[0]], "they are shown, never asked by ear")
	for id: String in one.protected_items():
		if (one.item(id) if one.owns(id) else ListenManager.get_letter(id)).is_empty():
			_note("ERROR", "unknown-thing", name_, "protected_items()", "\"%s\" is nothing" % id, "mend the id")
	if not one.protected_items().is_empty():
		_note("HUMAN", "protected", name_, "protected_items()", "%d things are kept whole: is the list complete, and is every game with them respectful?" % one.protected_items().size(), "docs/FUTURE-STAGES.md, list for the alim")


func _words(one: RefCounted, name_: String, later: bool) -> void:
	var texts: Array = [one.info().get("name", ""), one.info().get("topic", ""), one.things(), one.known_words()]
	texts.append_array(one.chapters().map(func(c: Dictionary) -> String: return str(c.get("name", ""))))
	texts.append_array(one.levels().map(func(l: Dictionary) -> String: return str(l.get("title", ""))))
	texts.append_array(one.rewards().values().map(func(r: Array) -> String: return str(r[1])))
	texts.append_array(one.lines().map(func(l: Array) -> String: return str(l[1])))
	Lang.use("en")
	var told := {}
	for text: String in texts:
		if text.is_empty() or told.has(text):
			continue
		told[text] = true
		if RegEx.create_from_string("[\\x{0980}-\\x{09FF}]").search(Lang.t(text)) != null:
			_note("ERROR", "no-english", name_, "words", "\"%s\" has no English" % text, "tools/i18n: extract.py, en.json, build.py")
	Lang.use("bn")
	if str(one.things()).is_empty():
		_note("ERROR", "no-word", name_, "things()", "the pages for grown-ups have no word for what it teaches", "a Bangla word")
	if not later:
		return
	var ids := {}
	for row: Array in VoiceLines.all_lines():
		ids[str(row[0])] = int(ids.get(str(row[0]), 0)) + 1
	var mute := 0
	for row: Array in one.lines():
		if row.size() < 3:
			_note("ERROR", "line", name_, str(row[0]), "a line needs id, Bangla text and when it is heard", "see lines()")
			continue
		if int(ids.get(str(row[0]), 0)) > 1:
			_note("ERROR", "line-twice", name_, str(row[0]), "another line has this id", "begin it with the name of the stage")
		mute += int(not VoiceLines.has_audio(str(row[0])))
	if mute > 0:
		_note("WARNING", "no-voice", name_, "lines()", "%d of %d lines have no Bangla recording: the words are shown" % [mute, one.lines().size()], "tests: voice_list; then the recording")


func _save(one: RefCounted, name_: String, others: Array) -> void:
	for key: String in one.save_keys():
		if not one.save_keys()[key] in ["learning", "adventure"]:
			_note("ERROR", "save-kind", name_, key, "\"%s\" is neither learning nor adventure" % one.save_keys()[key], "say with which wipe it goes")
		if (ProgressStore.LEARNING + ProgressStore.ADVENTURE).has(key) or others.any(func(o: RefCounted) -> bool: return o.save_keys().has(key)):
			_note("ERROR", "save-key-twice", name_, key, "somebody else keeps things there", "begin it with the name of the stage")
	for id: String in one.rewards():
		if Rewards.DEFS.has(id) or others.any(func(o: RefCounted) -> bool: return o.rewards().has(id)):
			_note("ERROR", "prize-twice", name_, id, "there is such a prize already", "c_<level id>")
		elif not one.levels().any(func(l: Dictionary) -> bool: return id == "c_" + str(l["id"])):
			_note("WARNING", "prize-lost", name_, id, "no level gives it", "c_<level id>")
	var path: String = (one.get_script() as Script).resource_path
	if FileAccess.get_file_as_string(path).contains("= preload("):
		_note("WARNING", "heavy", name_, path.get_file(), "loads something for being listed", "paths only; load it when it is opened")
	for key: String in one.budget():
		var most: int = {"draw_calls": 220, "triangles": 200000, "texture_mb": 200}.get(key, 0)
		if most > 0 and int(one.budget()[key]) > most:
			_note("WARNING", "budget", name_, key, "%s is more than the heaviest place of today" % one.budget()[key], "a phone with 4 GB has to hold it")


# Tried, not only read ----------------------------------------------------------------------------------------------------------

func _adventure(one: RefCounted, name_: String) -> void:
	for step: String in one.daily_games():
		if _path(one, step).is_empty():
			_note("ERROR", "unknown-step", name_, "daily_games()", "nobody knows \"%s\"" % step, "a game that can ask \"just\" these things")
	if not one.has_daily():
		_note("WARNING", "no-revision", name_, "daily_games()", "its %d things never come back in the little adventure" % one.items().size(), "name a game that can ask them one by one")
		return
	Past.fresh()
	_open_the_way(one)
	Journey.complete(one.levels()[0], 3)
	for id: String in one.items():
		if not one.protected_items().has(id):
			Mastery.record(id, "visual", true, false, "", true, "t")
	Mastery.day_offset = 9
	for k in 12:
		var entry := Daily.build(name_)
		if entry.is_empty() or entry.get("world") != name_:
			_note("ERROR", "revision", name_, "daily()", "no little adventure comes out of it", "fill entry[\"steps\"] and entry[\"set\"]")
			break
		if entry["steps"].any(func(s: String) -> bool: return s != "celebrate" and _path(one, s).is_empty()) or entry["review"].any(func(id: Variant) -> bool: return ListenManager.get_letter(str(id)).is_empty()):
			_note("ERROR", "revision", name_, "daily()", "it names a step or a thing nobody knows: %s" % [entry["steps"]], "only known steps and ids")
			break
	Mastery.day_offset = 0
	Past.fresh()


func _pages(one: RefCounted, name_: String) -> void:
	for row: Variant in one.facts():
		if not row is Array or row.size() < 2 or not row[1] is Vector2i:
			_note("ERROR", "facts", name_, "facts()", "a line is not [text, Vector2i(right, wrong)]", "leave the function out: the usual lines come by themselves")
			break
	if not (preload("res://scripts/ui/kit/kit.gd").R.RECTS as Dictionary).has(one.picture()):
		_note("ERROR", "picture", name_, "picture()", "the kit has no picture \"%s\"" % one.picture(), "one that is there, for example i_book")


func _open_the_way(one: RefCounted) -> void:
	var before: Array[RefCounted] = []
	var at: String = one.after()
	while not at.is_empty() and Book.of(at) != null and before.size() < 20:
		before.push_front(Book.of(at))
		at = Book.of(at).after()
	for there in before:
		for entry: Dictionary in there.levels():
			Journey.complete(entry, 3)


## Passed level by level: each must open the next, and the stage is done with the last one, not before.
func _walk(one: RefCounted, name_: String) -> void:
	Past.fresh()
	_open_the_way(one)
	if not Journey.world_unlocked(name_):
		_note("ERROR", "never-opens", name_, "may_open()", "all before it is done, and it stays shut", "look at after() and may_open()")
		return
	for entry: Dictionary in one.levels():
		if not Journey.is_unlocked(entry["id"]):
			_note("ERROR", "unreachable", name_, entry["id"], "all levels before it are passed, and it stays shut", "look at its place in levels()")
			break
		if Journey.world_done(name_):
			_note("ERROR", "done-too-early", name_, entry["id"], "the stage counts as done before this level is passed", "look at is_done()")
			break
		Journey.complete(entry, 3)
	if not Journey.world_done(name_):
		_note("ERROR", "never-done", name_, "is_done()", "all levels are passed, and it is not done", "look at is_done()")
	Past.fresh()


# The tool itself -----------------------------------------------------------------------------------------------------------------

func _self() -> void:
	var failed := 0
	var Bad: GDScript = load("res://tests/future/stage_bad.gd")
	var good := [load("res://tests/future/stage_a.gd").new(), load("res://tests/future/stage_b.gd").new(), load("res://tests/future/stage_off.gd").new()]
	Book.use_for_test(good)
	for one: RefCounted in good:
		look_at(one)
	var wrong := found.filter(func(f: Dictionary) -> bool: return f["kind"] == "ERROR")
	print("good stages: %d errors, %d warnings, %d for people" % [wrong.size(), found.filter(func(f: Dictionary) -> bool: return f["kind"] == "WARNING").size(), found.filter(func(f: Dictionary) -> bool: return f["kind"] == "HUMAN").size()])
	for f: Dictionary in wrong:
		failed += 1
		print("FAIL a good stage is blamed: %s" % f)
	for what: String in Bad.BROKEN:
		found.clear()
		var one: RefCounted = Bad.new()
		one.bad = what
		var more: Array = [one]
		if what in ["circle", "line-twice", "save-key-twice"]:
			more.append(load("res://tests/future/stage_b.gd").new())
		if what == "protected-broken":
			one = load("res://tests/future/stage_b.gd").new()
			one.bad = true
			more = [one]
		if what == "before-shut":
			more.append(load("res://tests/future/stage_off.gd").new())
		if what == "circle":
			more[1] = Bad.new()
			more[1].bad = "circle-other"
		Book.use_for_test(more)
		look_at(one)
		var codes := found.map(func(f: Dictionary) -> String: return f["kind"] + " " + f["code"])
		var ok := codes.has(Bad.BROKEN[what])
		failed += int(not ok)
		print("%s %s: %s" % ["caught" if ok else "FAIL not caught", what, Bad.BROKEN[what] if ok else "wanted %s, got %s" % [Bad.BROKEN[what], codes]])
	Book.use_for_test([])
	Past.fresh()
	print("stage_validator_self: %d broken stages, %d failed" % [Bad.BROKEN.size(), failed])
	get_tree().quit(mini(1, failed))
