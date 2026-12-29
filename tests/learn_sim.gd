extends Node
## A statistical simulation, not a test with children: made-up learners live with the game for weeks, and the game's own books decide what comes (Journey, Mastery, MkPositions, Support, Daily). No scene is opened;
## that the games ask what is chosen here is shown by tests/daily_play.gd.
##
## What a learner knows is a number s (0..1) for every letter, shape and letter of a murakkab. It grows when the thing is met, more when it is found alone, and fades with the days (slower after every time it was
## found again). These are ASSUMPTIONS, made to try the machine, not to foretell what a child learns:
##   met: s += (1-s)*0.35    found alone: s += (1-s)*0.5, and it lasts 1.7 times longer    fades with exp(-days/lasts), lasts begins with 6 days
##   chance of a right answer = s*sense + (1 - s*sense) * 1/answers
## godot --headless --path . res://tests/learn_sim.tscn -- --stage2 --stage3   SIM_WHO=beginner,strong  SIM_AGE=7-8  SIM_SEED=1  SIM_DAYS=90  SIM_FROM=0|46 (levels done before)  SIM_OUT=<csv>  SIM_LOG=<csv>

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Support = preload("res://scripts/learning/support.gd")
const Skills = preload("res://scripts/learning/skills.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Past = preload("res://tests/learn_past.gd")

## learn: how fast; ear, eye: the sense; inner, last: letters in the middle, at the end of a murakkab; hint: how often it waits for help; plays: [little adventures a day, chance that it plays at all on a day];
## guess: "random" (always), "first" (only the first letter is looked at), "two" (the first two)
const WHO := {
	"beginner": {"learn": 0.6}, "strong": {"learn": 1.5}, "random": {"learn": 0.0, "guess": "random"}, "shortcut": {"learn": 1.0, "guess": "first"}, "first_two": {"learn": 1.0, "guess": "two"},
	"hint_dependent": {"learn": 0.5, "hint": 0.8}, "ear_strong": {"ear": 1.0, "eye": 0.45}, "eye_strong": {"ear": 0.45, "eye": 1.0}, "weak_inside": {"inner": 0.35, "last": 0.6}, "recovering": {"sick": 21},
	"long_away": {"away": [20, 50]}, "once_a_day": {}, "three_a_day": {"plays": 3}, "skips": {"plays": 0}, "ten_minutes": {"budget": 45},
	# (Batch 06)
	"same_mistake": {"stuck": true}, "weak_last": {"last": 0.3}, "mixes_alike": {"alike": 0.4}, "away_7": {"away": [20, 27]}, "partial": {"part": 0.7}, "every_other_day": {"skip_day": 0.5},
	"rapid_tapper": {"guess": "random", "quick": 0.7}, "slow": {"learn": 0.35}, "reopens": {"reopens": true}}
const MARKS := [1, 3, 7, 14, 30, 60, 90, 180, 365]
const SECONDS := 13.0                    # (a question with its joy, as measured in the films)

var s := {}                              # what is known: key -> [s, lasts, day it was touched]
var who := {}
var day := 0
var out: Array[String] = []
var log_: Array[String] = []
var answers := 0
var alone := 0
var helped := 0
var today_ := 0
var steps_changed := 0
var _step_was := {}
var _served := {}                        # id -> day the little adventure asked it last
var repeats := 0
var _last_asked: Array = []
var _worst_ms := 0.0
var _sum_ms := 0.0
var _opens := 0
var sessions := 0


func _ready() -> void:
	var days := int(OS.get_environment("SIM_DAYS")) if OS.has_environment("SIM_DAYS") else 90
	for name_: String in OS.get_environment("SIM_WHO").split(","):
		for age: String in (OS.get_environment("SIM_AGE") if OS.has_environment("SIM_AGE") else "5-6,7-8,9-10").split(","):
			for seed_: String in (OS.get_environment("SIM_SEED") if OS.has_environment("SIM_SEED") else "1").split(","):
				_live(name_, age, int(seed_), days, int(OS.get_environment("SIM_FROM")) if OS.has_environment("SIM_FROM") else 0)
	var file := FileAccess.open(OS.get_environment("SIM_OUT"), FileAccess.WRITE)
	file.store_string("\n".join(out) + "\n")
	if OS.has_environment("SIM_LOG"):
		FileAccess.open(OS.get_environment("SIM_LOG"), FileAccess.WRITE).store_string("\n".join(log_) + "\n")
	Past.fresh()
	print("learn_sim: %d rows" % out.size())
	get_tree().quit()


func _live(name_: String, age: String, seed_: int, days: int, from: int) -> void:
	Past.fresh()
	seed(seed_ * 1000 + hash(name_ + age) % 997)
	AgePreset.set_age(age)
	who = {"learn": 1.0, "ear": 1.0, "eye": 1.0, "inner": 1.0, "last": 1.0, "hint": 0.05, "plays": 1, "budget": 9999}
	who.merge(WHO[name_], true)
	s.clear()
	_step_was.clear()
	_served.clear()
	_last_asked.clear()
	answers = 0
	alone = 0
	helped = 0
	steps_changed = 0
	repeats = 0
	sessions = 0
	_worst_ms = 0.0
	_sum_ms = 0.0
	_opens = 0
	var levels: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	for entry: Dictionary in levels.slice(0, from):
		Journey.complete(entry, 3)
	if from > 0:
		day = -4
		Mastery.day_offset = day
		for entry: Dictionary in levels.slice(0, from):
			for id: String in entry["new"]:
				for k in 3:
					_ask(id, -1, ["see", "hear"][k % 2], 3)
	var next := from
	for d in range(1, days + 1):
		day = d
		Mastery.day_offset = d
		today_ = 0
		var away: Array = who.get("away", [])
		if not (away.size() == 2 and d > away[0] and d <= away[1]) and randf() >= float(who.get("skip_day", 0.0)):
			if next < levels.size():
				if _level(levels[next]):
					next += 1
			for k in int(who["plays"]):
				if today_ < int(who["budget"]):
					_adventure(name_, age, seed_)
		if MARKS.has(d):
			_measure(name_, age, seed_, from, d, next)


# The learner ------------------------------------------------------------------------------------------------------------

func _key(id: String, spot: int) -> String:
	return id if spot < 0 else "%s#%d" % [id, spot]


func _knows(id: String, spot: int) -> float:
	var k: Array = s.get(_key(id, spot), [0.0, 6.0, day])
	return float(k[0]) * exp(-float(maxi(0, day - int(k[2]))) / float(k[1]))


func _touch(id: String, spot: int, found: bool) -> void:
	var now := _knows(id, spot)
	var k: Array = s.get(_key(id, spot), [0.0, 6.0, day])
	var speed: float = float(who["learn"]) * (0.3 if day <= int(who.get("sick", 0)) else 1.0)
	if who.get("stuck", false) and hash(id) % 4 == 0:      # (a quarter of all things never gets in)
		speed = 0.0
	if who.has("part") and (hash(id) % 100) / 100.0 > float(who["part"]):
		speed = 0.0
	var lasts := float(k[1])
	if found and day > int(k[2]):
		lasts = minf(120.0, lasts * 1.7)
	s[_key(id, spot)] = [clampf(now + (1.0 - now) * minf(0.9, (0.5 if found else 0.35) * speed), 0.0, 1.0), lasts, day]


## One question. `way`: see, hear. Gives back whether it was right at the first touch, alone. (spot -1: the thing as a whole.)
func _ask(id: String, spot: int, way: String, lie: int, kind: String = "", exam: bool = false) -> bool:
	answers += 1
	today_ += 1
	var mk := Murakkab.is_item(id)
	var world := Mastery.world_of(id)
	if kind.is_empty():
		kind = ("place" if spot >= 0 else Skills.AUDIO) if mk else (("context" if way == "see" else "place") if id.contains("@") else (Skills.AUDIO if way == "hear" else Skills.VISUAL))
	var know := _knows(id, spot)
	var many := Murakkab.letters(id).size() if mk else 1
	if mk and spot < 0:                        # (a whole one: as much as is known of its letters on the average)
		know = 0.0
		for i in many:
			know += _knows(id, i) / many
	know *= float(who["ear"] if way == "hear" else who["eye"])
	if mk and spot > 0:
		know *= float(who["last"] if spot == many - 1 else who["inner"])
	if who.has("alike") and spot < 0 and not mk and not Mastery.confusable(id).is_empty():
		know *= float(who["alike"])
	match str(who.get("guess", "")):
		"random": know = 0.0
		"first": know = know if spot == 0 else (0.35 if spot < 0 and mk else (0.0 if mk else know))
		"two": know = know if spot in [0, 1] else (0.6 if spot < 0 and mk else (0.0 if mk else know))
	var help := randf() < float(who["hint"]) + (0.25 * (1.0 - know) if str(who.get("guess", "")) == "" else 0.0)
	help = help and not exam                   # (in a check nobody helps)
	var right := randf() < know + (1.0 - know) / lie or help
	var few := lie < 3 and world != "letters"
	Mastery.record(id, kind + (":ear" if way == "hear" and kind != Skills.AUDIO else ""), right, help, "", true, "sim%d" % (answers % 4), randf() < float(who.get("quick", 0.0)), few)
	if mk and spot >= 0:
		Positions.note(id, spot, right, not help and not few, way == "hear")
	alone += int(right and not help and not few)
	helped += int(right and (help or few))
	var step := Support.step(world, Skills.kind(kind))
	var key := world + kind
	if _step_was.has(key) and _step_was[key] != step:
		steps_changed += 1
	_step_was[key] = step
	_touch(id, spot, right and not help)
	if mk and spot < 0:
		for i in many:
			_touch(id, i, false)
	return right and not help


## A level: what is new is met, practised and asked for the stars. Not enough stars: it comes again the next day.
func _level(entry: Dictionary) -> bool:
	var good := 0
	var all := 0
	var world := Curriculum.world_of(entry)
	for id: String in entry["new"]:
		if ListenManager.get_letter(id).is_empty():
			continue
		if Murakkab.is_item(id):
			Positions.open()
			Positions.show_all(id)
			for i in Murakkab.letters(id).size():
				_touch(id, i, false)
			_ask(id, randi() % Murakkab.letters(id).size(), "hear", Support.choices(Support.level("murakkab", "place"), false, 4))
		else:
			_touch(id, -1, false)
			_ask(id, -1, "hear", 3)
			_ask(id, -1, "see", 3)
	for k in 6:
		var id: String = (entry["new"] if not (entry["new"] as Array).is_empty() else ["02_ba"]).pick_random()
		if ListenManager.get_letter(id).is_empty():
			continue
		all += 1
		good += int(_ask(id, Positions.pick(id, range(Murakkab.letters(id).size())) if Murakkab.is_item(id) else -1, ["see", "hear"][k % 2], 3, "", true))
	var old: Array = Array(Curriculum.mission_letters(entry)).filter(func(id: String) -> bool: return not (entry["new"] as Array).has(id) and not ListenManager.get_letter(id).is_empty())
	old.shuffle()
	for id: String in old.slice(0, 8):         # (in the games of a level those from before stand among the new ones)
		_ask(id, Positions.pick(id, range(Murakkab.letters(id).size())) if Murakkab.is_item(id) else -1, ["see", "hear"][randi() % 2], 3)
	var stars := 3 if all == 0 or good >= all * 0.85 else (2 if good >= all * 0.6 else 1)
	Journey.complete(entry, stars)
	return stars >= 2 or world.is_empty()


func _adventure(name_: String, age: String, seed_: int) -> void:
	if who.has("reopens"):                 # (the game was closed: everything is read from the file again; the adventure was begun and left)
		Daily.open()
		SaveManager.save_now()
		SaveManager.call("_load_from_disk")
		Mastery.forget()
	var t := Time.get_ticks_usec()
	var entry := Daily.open()
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	_worst_ms = maxf(_worst_ms, ms)
	_sum_ms += ms
	_opens += 1
	if entry.is_empty():
		return
	sessions += 1
	var asked: Array = []
	for step: String in entry["steps"].slice(0, -1):
		var told: Dictionary = entry["set"][step]
		if told.has("items"):
			for id: String in told["items"]:
				asked.append(id)
				for i in Murakkab.letters(id).size():
					_ask(id, i, "hear" if step == "mk_make" else "see", Support.choices(Support.level("murakkab", "place"), false, 4), "place")
			continue
		var n := 0
		for one: Variant in told["just"]:
			n += 1
			var later: bool = n * 2 > (told["just"] as Array).size()
			if one is Array and Murakkab.is_item(one[1]):
				asked.append(one[1])
				var spot := int(one[2]) if not one[0] in ["whole", "parts", "order"] else -1
				_ask(one[1], spot, "hear" if one[0] in ["whole", "order", "missing"] else "see", Support.choices(Support.level("murakkab", Skills.kind(Skills.OF_KIND[one[0]])), later, 4), Skills.kind(Skills.OF_KIND[one[0]]))
			else:
				var id: String = one[1] if one is Array else one
				asked.append(id)
				_ask(id, -1, "hear" if step in ["glow_find", "lantern_find", "three_fish", "shape_seal"] else "see", Support.choices(Support.level(entry["world"], "context"), later, 4))
	for id: String in asked:
		repeats += int(_last_asked.has(id))
		_served[id] = day
	_last_asked = asked
	if OS.has_environment("SIM_LOG"):
		for one: Dictionary in entry["asked"]:
			log_.append("%s,%s,%d,%d,%s,%s,%d,%s,%d" % [name_, age, seed_, day, entry["world"], one["id"], one["spot"], Daily.WHY[int(one["why"])], one["waited"]])
	Daily.finish(entry)


# What came of it ------------------------------------------------------------------------------------------------------------

func _measure(name_: String, age: String, seed_: int, from: int, d: int, next: int) -> void:
	var met := 0
	var due := 0
	var late := 0
	var most := 0
	var never := 0
	var good := 0
	var false_good := 0
	var false_top := 0
	var top := 0
	var truly := 0
	for id: String in Mastery.all_records():
		var rec: Dictionary = Mastery.all_records()[id]
		met += 1
		var know := _knows(id, -1)
		if Murakkab.is_item(id):
			know = 0.0
			for i in Murakkab.letters(id).size():
				know += _knows(id, i) / Murakkab.letters(id).size()
		truly += int(know >= 0.5)
		if Mastery.come(rec, Mastery.today()):
			due += 1
			var wait := Mastery.today() - int(rec["due"])
			late += int(wait > 14)
			most = maxi(most, wait)
		var state := Mastery.standing(id)
		if state in ["recognised", "steady"]:
			good += 1
			false_good += int(know < 0.35)
		if state == "steady":
			top += 1
			false_top += int(know < 0.35)
	var spots := 0
	var alone_spots := 0
	var steady := 0
	var false_steady := 0
	var weak_open := 0
	for id in Daily.met("murakkab"):
		for i in Murakkab.letters(id).size():
			spots += 1
			var st := Positions.state(id, i)
			alone_spots += int(st in ["right", "wrong"])
			weak_open += int(st == "wrong")
			if Positions.standing(id, i) == "steady":
				steady += 1
				false_steady += int(_knows(id, i) < 0.35)
	var size := 0
	for key in ["learning_mastery", "stage3_positions", "learning_support", "learning_daily", "learning_journey", "play_log"]:
		size += JSON.stringify(SaveManager.get_setting(key, {})).length()
	out.append(",".join([name_, age, seed_, from, d, next, met, due, late, most, good, top, false_good, false_top, truly, spots, alone_spots, steady, false_steady, weak_open, answers, alone, helped, sessions, repeats, steps_changed,
		"%.1f" % (answers * SECONDS / 60.0 / d), size, "%.1f" % (_sum_ms / maxi(1, _opens)), "%.1f" % _worst_ms].map(func(v: Variant) -> String: return str(v))))
