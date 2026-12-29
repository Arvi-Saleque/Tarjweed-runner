extends Control
## Can every letter of every murakkab be asked, and is what is kept of it true? No level is played here (that is position_play.gd): the rules themselves, for all 162.
## godot --headless --path . res://tests/position_check.tscn -- --stage3      PC_PART=0/3 (parts of the long simulations) PC_SEED=1 PC_OUT=<file .csv>

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Questions = preload("res://scripts/learning/isles/mk_questions.gd")
const MkGame = preload("res://scripts/learning/isles/mk_game.gd")
const MkCheck = preload("res://scripts/learning/isles/mk_check.gd")
const MkOpen = preload("res://scripts/learning/isles/mk_open.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const ONE_LETTER := ["first", "last", "middle", "missing", "wrong"]

var _passed := 0
var _failed := 0
var _table: Array[String] = ["learner,level,sessions,letters,found_alone_last_time,firm,firm_middle_and_end,middle_and_end"]


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _fresh_save() -> void:
	SaveManager.clear_setting(Positions.KEY)
	SaveManager.clear_setting(Mastery.KEY)
	Mastery.forget()


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	var root_seed := int(OS.get_environment("PC_SEED")) if OS.has_environment("PC_SEED") else 1
	var part := OS.get_environment("PC_PART").split("/") if OS.has_environment("PC_PART") else PackedStringArray(["0", "1"])
	seed(root_seed)
	if part[0] == "0":
		_data()
		_reach()
		_records()
		_help()
		_saves()
		_recovery()
		_first_way()
		_kinds()
		_stars()
		_rotation()
		_writing()
		_cost()
	for n in 28:
		if n % int(part[1]) == int(part[0]):
			seed(root_seed * 1000 + n)
			_sessions(n + 1)
	_fresh_save()
	if OS.has_environment("PC_OUT"):
		var f := FileAccess.open(OS.get_environment("PC_OUT"), FileAccess.WRITE)
		f.store_string("\n".join(_table) + "\n")
	print("position_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


# The 162 -------------------------------------------------------------------------------------------------------------

func _data() -> void:
	check(Murakkab.all().size() == 162, "162 murakkab")
	var letters := 0
	for id in Murakkab.all():
		letters += Murakkab.letters(id).size()
		check(Murakkab.letters(id).size() == Murakkab.text(id).length(), "%s: every written letter has its place" % id)
	check(letters == 543, "all of them have 543 places (%d)" % letters)


## The first letter stands at the right, every next one further left, also where a hand is not taken; and the writing stays one line, whatever is dark or pale in it.
func _writing() -> void:
	for id in Murakkab.all():
		var node: Control = MkWord.new().setup(id, Vector2(860, 260), 260.0)
		var x := INF
		var fine := true
		for i in Murakkab.letters(id).size():
			var at: float = (node.call("middle_of", i) as Vector2).x
			fine = fine and at < x
			x = at
			node.call("paint", i, MkCheck.PALE if i % 2 else MkWord.INK)
		check(fine, "%s: its letters go from right to left" % id)
		check((node.get("_pieces") as Array).all(func(p: Control) -> bool: return p.get("line") == node.get("_line")), "%s: one line of writing, shaped as a whole" % id)
		node.free()


func _reach() -> void:
	_fresh_save()
	for id in Murakkab.all():
		var many := Murakkab.letters(id).size()
		var hit := {}
		for _k in 60 * many:
			var s := Positions.pick(id, range(many))
			hit[s] = int(hit.get(s, 0)) + 1
		check(hit.size() == many, "%s: every place comes when nothing is known" % id)
		check(hit.values().min() > 60 * 0.4 and hit.values().max() < 60 * 2.0, "%s: and about equally often %s" % [id, hit])
	# a letter that sits firmly comes less often, but it still comes; one that went wrong comes first of all
	var long := "mk_18_8_2"
	for spot in 10:
		if spot != 6:
			for _k in 2:
				Positions.note(long, spot, true, true, false)
	Positions.note(long, 6, false, true, false)
	var seen := {}
	for _k in 6000:
		var s := Positions.pick(long, range(10))
		seen[s] = int(seen.get(s, 0)) + 1
	check(seen.size() == 10, "known letters still come")
	check(seen[6] > 6000 * 0.5, "the one that was missed comes most often (%d of 6000)" % seen[6])
	check(Positions.pick(long, [3], [3]) == 3, "the only one left is taken")
	check(range(200).all(func(_k: int) -> bool: return Positions.pick(long, range(10), [6]) != 6), "one that was just asked is left out")
	# the game that opens a word: every place, in every level that has it
	_fresh_save()
	var opened := {}
	for entry: Dictionary in Curriculum.STAGE3:
		for step: String in ["mk_open", "mk_open_b"]:
			for id: String in (entry["set"].get(step, {}) as Dictionary).get("items", []):
				var g: Control = MkOpen.new()
				g.set("side", entry["set"][step].get("side", "first"))
				var hits := {}
				for _k in 80 * Murakkab.letters(id).size():
					g.call("_choose_spot", id)
					hits[g.get("_spot")] = true
				check(hits.size() == Murakkab.letters(id).size(), "%s %s: every letter can be asked" % [entry["id"], id])
				opened[id] = true
				g.free()
	print("mk_open: %d murakkab, every letter of them can be asked" % opened.size())


# What is kept ----------------------------------------------------------------------------------------------------------

func _records() -> void:
	_fresh_save()
	var id := "mk_18_6_2"                      # يفعلون
	Positions.open()
	check(Positions.state(id, 2) == "new", "nothing done: new")
	Positions.show_all(id)
	check(range(6).all(func(s: int) -> bool: return Positions.state(id, s) == "shown"), "named and shining: only shown")
	Positions.note(id, 2, true, false, true)
	check(Positions.state(id, 2) == "helped" and Positions.state(id, 3) == "shown", "with help: helped, and only that letter")
	Positions.note(id, 2, false, true, false)
	check(Positions.state(id, 2) == "wrong", "missed alone")
	Positions.note(id, 2, true, true, false)
	check(Positions.state(id, 2) == "right" and not Positions.firm(id, 2), "found alone once: right, but not firm")
	Positions.note(id, 2, true, true, true)
	check(not Positions.firm(id, 2), "twice after a miss: not yet")
	Positions.note(id, 2, true, true, true)
	check(Positions.firm(id, 2) and Positions.of(id, 2)[Positions.WAY] == 3, "three times, by eye and by ear: firm")
	Positions.note(id, 2, false, true, false)
	check(Positions.state(id, 2) == "wrong" and not Positions.firm(id, 2), "missed again: not firm any more")
	check([0, 1, 3, 4, 5].all(func(s: int) -> bool: return Positions.state(id, s) == "shown"), "no other letter was touched by it")
	for _k in 30:
		Positions.note(id, 5, true, true, false)
	check(Positions.of(id, 5)[Positions.RIGHT] == 9 and Positions.of(id, 4)[Positions.RIGHT] == 0, "a count stops at nine and never runs over into its neighbour")
	Positions.note(id, 6, true, true, false)
	Positions.note(id, -1, true, true, false)
	check(str(SaveManager.get_setting(Positions.KEY)["p"][id]).length() == 6 * Positions.FIELDS, "a place that is not there is not written")
	# the same letter twice in one murakkab
	for double in Murakkab.all().filter(func(one: String) -> bool: return not MkCheck.twins(one).is_empty()):
		_fresh_save()
		var ids := Murakkab.letters(double)
		var twin: String = MkCheck.twins(double)[0]
		Positions.note(double, ids.find(twin), true, true, false)
		check(Positions.state(double, ids.find(twin)) == "right" and Positions.state(double, ids.rfind(twin)) == "new", "%s: the first %s is found, the second is not" % [double, twin])
	# hamza on its seats, round ta, bare ya: each is asked at its own place, and beside it no letter of the same name
	for id_ in Murakkab.all():
		var ids := Murakkab.letters(id_)
		for s in ids.size():
			if ids[s].contains("@") or ids[s] == "29_hamza":
				for _k in 12:
					var bag := Questions.letters_for(ids, s, true)
					check(bag[0] == ids[s] and bag.size() == 3 and bag.slice(1).all(func(o: String) -> bool: return Questions.base(o) != Questions.base(ids[s])), "%s: %s has one right answer" % [id_, ids[s]])


## Which touch counts as found alone (mk_game.answered, the one way all games go).
func _help() -> void:
	_fresh_save()
	var g: Control = MkGame.new()
	g.set("_round", 1)
	g.call("answered", "mk_18_6_2", 5, true)
	check(Positions.state("mk_18_6_2", 5) == "new", "touched before one can have looked: nothing is written down")
	g.set("_clock", 9.0)
	g.set("_touched", {})
	g.call("answered", "mk_18_6_2", 0, true)
	check(Positions.state("mk_18_6_2", 0) == "right", "first touch, no help: alone")
	g.call("answered", "mk_18_6_2", 1, false)
	g.call("answered", "mk_18_6_2", 1, false)
	g.call("answered", "mk_18_6_2", 1, true)
	check(Positions.of("mk_18_6_2", 1).slice(0, 6) == [0, 1, 0, 0, 1, 0] and Positions.recent("mk_18_6_2", 1) == ([false] as Array[bool]), "missed, missed again, then found: one miss, and found with help %s" % [Positions.of("mk_18_6_2", 1)])
	g.set("_pointed", true)
	g.call("answered", "mk_18_6_2", 2, true)
	check(Positions.state("mk_18_6_2", 2) == "helped", "Doel pointed: with help")
	g.call("answered", "mk_18_6_2", 3, true)
	check(Positions.state("mk_18_6_2", 3) == "right", "and the next one is alone again")
	g.call("answered", "mk_18_6_2", 4, true, true, true)
	check(Positions.state("mk_18_6_2", 4) == "helped", "the answer was named or can be copied: with help")
	g.free()
	# rows and whole murakkab are no proof of a letter
	for kind: String in ["whole", "gap", "parts", "order", "chunk", "twice"]:
		_fresh_save()
		var item := "mk_18_7_4"
		var c := _maker(27)
		c.set("_round", 1)
		c.set("_asked", [[kind, item, 2]])
		var offered: Array = c.call("offers", kind, item, 2)
		var tiles: Array = []
		for one: Variant in offered:
			var tile := preload("res://scripts/learning/town/shape_game.gd").Tile.new()
			tile.set_meta("answer", ",".join(one) if one is Array else str(one))
			tiles.append(tile)
			(c.get("_tiles") as Array).append(tile)
		c.call("_note", str(tiles[0].get_meta("answer")), true)
		check(range(7).all(func(s: int) -> bool: return Positions.state(item, s) in ["new", "helped"]), "%s chosen rightly: no letter counts as found alone" % kind)
		if kind in ["whole", "gap"]:
			check(range(7).all(func(s: int) -> bool: return Positions.state(item, s) == "new"), "%s says nothing about single letters" % kind)
		for tile: Node in tiles:
			tile.free()
		c.free()


func _saves() -> void:
	# a save from before: what was learned stays, and of single letters nothing is made up
	_fresh_save()
	for id in ["mk_15_1_1", "mk_16_1_1"]:
		for _k in 3:
			Mastery.record(id, "visual", true, false, "", true, "mk_check")
	var mastery := JSON.stringify(SaveManager.get_setting(Mastery.KEY))
	var journey := JSON.stringify(SaveManager.get_setting("learning_journey"))
	Positions.open()
	check(Positions.state("mk_16_1_1", 1) == "unknown" and Positions.state("mk_16_1_2", 1) == "new", "met before: unknown; never met: new")
	check(JSON.stringify(SaveManager.get_setting(Mastery.KEY)) == mastery and JSON.stringify(SaveManager.get_setting("learning_journey")) == journey, "stars, levels and mastery are as they were")
	Positions.note("mk_16_1_1", 1, true, true, false)
	Positions.open()
	check(Positions.state("mk_16_1_1", 1) == "right" and Positions.state("mk_16_1_1", 2) == "unknown", "one answer makes one letter known")
	check(JSON.stringify(SaveManager.get_setting(Mastery.KEY)) == mastery, "and mastery is not touched by it")
	# leave and come back
	SaveManager.save_now()
	var before := JSON.stringify(SaveManager.get_setting(Positions.KEY))
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	check(JSON.stringify(JSON.parse_string(JSON.stringify(SaveManager.get_setting(Positions.KEY)))) == JSON.stringify(JSON.parse_string(before)), "after closing and opening the game all is there")
	check(Positions.state("mk_16_1_1", 1) == "right" and Positions.of("mk_16_1_1", 1)[Positions.RIGHT] == 1, "and reads the same")
	Positions.note("mk_16_1_1", 1, true, true, false)
	check(Positions.firm("mk_16_1_1", 1), "and goes on from there")
	# wiped, and brought back
	check(ProgressStore.wipe(), "progress is wiped")
	check(SaveManager.get_setting(Positions.KEY) == null and Positions.state("mk_16_1_1", 1) == "new", "the letters are wiped with it")
	check(ProgressStore.restore() and Positions.firm("mk_16_1_1", 1), "and come back with it")
	# what cannot be read does no harm
	for bad: Variant in [[], "x", {"v": 1}, {"p": []}, {"v": 1, "p": {"mk_16_1_1": "12", "mk_16_1_2": 5, "mk_16_1_3": "abcdefghijklmnopqrstu"}}]:
		SaveManager.set_setting(Positions.KEY, bad)
		Positions.open()
		check(Positions.of("mk_16_1_1", 1) == ([0, 0, 0, 0, 0, 0, 0, 1, 0, 0] as Array[int]) and Positions.of("mk_16_1_3", 1)[0] == 0, "a broken entry counts as nothing: %s" % [bad])
		Positions.note("mk_16_1_1", 1, true, true, false)
		check(Positions.state("mk_16_1_1", 1) == "right", "and can be written anew")


## A row of answers given alone: "WWWR".
func _give(id: String, spot: int, row: String) -> void:
	for c in row:
		Positions.note(id, spot, c == "R", true, false)


## Old mistakes hold nobody back, old successes carry nobody.
func _recovery() -> void:
	var id := "mk_18_6_2"
	var rows := {
		"WWWWWWWWW" + "R".repeat(25): [true, "nine wrong, then twenty-five right"], "WWWWWWWWWRRR": [true, "nine wrong, then three right"], "WWWWWWWWWRR": [false, "nine wrong, then two right: not yet"],
		"WWRWWRRR": [true, "mistakes again and again, then three right"], "RRRRRRRRRR": [true, "always right"], "RRRRRRRRRW": [false, "always right, then wrong: to be looked at again"],
		"RRRRRRRRRWWW": [false, "it was strong and is not any more"], "RRRRRRRRRWWWRR": [false, "and two right do not bring it back at once"], "RRRRRRRRRWWWRRR": [true, "three do"],
		"RWRWRWRWRW": [false, "right and wrong in turn"], "RWRWRWRWR": [false, "right and wrong in turn, right the last time"], "R": [false, "right once is no proof"], "WR": [false, "wrong, then right once"], "WRR": [false, "wrong, then right twice: not yet"], "WRRR": [true, "wrong, then right three times"], "RR": [true, "right twice"]}
	for row: String in rows:
		_fresh_save()
		_give(id, 3, row)
		check(Positions.firm(id, 3) == rows[row][0], "%s: %s (%s, last %s)" % [rows[row][1], "firm" if rows[row][0] else "not firm", row, Positions.recent(id, 3)])
		check(Positions.recent(id, 3).size() == mini(5, row.length()) and range(mini(5, row.length())).all(func(k: int) -> bool: return Positions.recent(id, 3)[-1 - k] == (row[-1 - k] == "R")), "%s: the last answers are kept in their order" % row)
		check(Positions.state(id, 3) == ("right" if row.ends_with("R") else "wrong"), "%s: how it went the last time" % row)
		check(Positions.standing(id, 3) == ("revise" if row.ends_with("W") else ("recognised" if rows[row][0] else "developing")), "%s: %s" % [row, Positions.standing(id, 3)])
		check([0, 1, 2, 4, 5].all(func(s: int) -> bool: return Positions.state(id, s) == "new"), "%s: its neighbours are untouched" % row)
	# steady: on two days
	_fresh_save()
	_give(id, 0, "RR")
	check(not Positions.steady(id, 0), "found twice on one day: firm, not steady")
	Mastery.day_offset = 1
	_give(id, 0, "R")
	check(Positions.steady(id, 0) and Positions.standing(id, 0) == "steady", "and on another day: steady")
	_give(id, 0, "W")
	check(Positions.standing(id, 0) == "revise" and Positions.of(id, 0)[Positions.DAYS] == 0, "missed: to be looked at again")
	_give(id, 0, "RRR")
	check(Positions.firm(id, 0) and not Positions.steady(id, 0), "found again: firm, and steady only after another day")
	Mastery.day_offset = 0
	# help is no proof, however often
	_fresh_save()
	for _k in 12:
		Positions.note(id, 1, true, false, true)
	check(Positions.standing(id, 1) == "practising" and Positions.recent(id, 1).is_empty() and Positions.of(id, 1)[Positions.HELPED] == 9, "twelve times with help: still practising")
	# what was taken for what
	_fresh_save()
	for _k in 3:
		Positions.note(id, 1, false, true, false, "21_qaf")
	Positions.note(id, 1, false, true, false, "20_fa")
	check(Positions.mixes_of("20_fa") == {"21_qaf": 3}, "fa was taken for qaf three times, never for itself")


## Saves of Batch 02 (seven digits a letter).
func _first_way() -> void:
	var id := "mk_16_1_1"
	# [right, wrong, last] as they were kept -> [known answers in their order, firm]
	var cases := [[9, 9, 1, [true], false], [9, 9, 0, [false], false], [0, 9, 0, [false, false, false, false, false], false], [9, 0, 1, [true, true, true, true, true], true], [2, 0, 1, [true, true], true],
		[5, 1, 1, [true], false], [0, 0, 0, [], false], [1, 0, 1, [true], false]]
	for one: Array in cases:
		_fresh_save()
		var was := "120%d%d%d1" % [one[0], one[1], one[2]]
		SaveManager.set_setting(Positions.KEY, {"v": 1, "old": ["mk_15_1_1"], "p": {id: was + "0000000" + was, "mk_16_1_2": "12"}})
		SaveManager.save_now()
		SaveManager.call("_load_from_disk")
		check(Positions.recent(id, 0) == Array(one[3], TYPE_BOOL, "", null), "an old save, read before it is changed: %s -> %s" % [one, Positions.recent(id, 0)])
		Positions.open()
		check(int(SaveManager.get_setting(Positions.KEY)["v"]) == 2 and Positions.recent(id, 0) == Array(one[3], TYPE_BOOL, "", null) and Positions.recent(id, 2) == Positions.recent(id, 0), "brought over: only what is known for sure %s" % [one])
		check(Positions.of(id, 0).slice(0, 7) == ([1, 2, 0, one[0], one[1], one[2], 1] as Array[int]), "its counts stay as they were")
		check(Positions.firm(id, 0) == one[4], "%s: firm %s" % [one, one[4]])
		check(Positions.state(id, 1) == "new" and Positions.state("mk_15_1_1", 0) == "unknown" and Positions.state("mk_16_1_2", 0) == "new", "what was not known stays unknown")
		_give(id, 0, "RRR")
		check(Positions.firm(id, 0), "%s: after three right answers it is firm" % [one])
		check(not Positions.steady(id, 0), "%s: the day of an old answer is not known, so it is no second day" % [one])
		Positions.open()
		check(Positions.firm(id, 0), "opening it once more changes nothing")


## Stars and what is known are two things.
func _stars() -> void:
	var Screen: GDScript = load("res://scripts/learning/mission_screen.gd")
	var Session: GDScript = load("res://scripts/learning/mission_session.gd")
	var of := func(rounds: int, mistakes: int, helped: int, fixed: int = 0) -> int: return Screen.stars_for({"check": {"rounds": rounds, "mistakes": mistakes, "helped": helped, "fixed": fixed}})
	check(of.call(14, 0, 0) == 3 and of.call(14, 2, 0) == 3 and of.call(14, 5, 0) == 2 and of.call(14, 6, 0) == 1 and of.call(5, 1, 0) == 2 and of.call(5, 3, 0) == 1, "without help the stars are as they always were")
	check(of.call(14, 0, 14) == 2 and of.call(14, 0, 2) == 3 and of.call(14, 0, 3) == 2, "with help one passes; the third star is for what one finds alone")
	check(of.call(12, 6, 0, 3) == 2 and of.call(12, 6, 0, 0) == 1, "1.21: what was put right helps to pass, as before")
	# 3.32: three stars for being there, saved before the last pages too; nothing is written down as known
	_fresh_save()
	Session.start(Curriculum.mission("s3_l32"), [] as Array[String])
	Session.results = {"mk_install": {"rounds": 1, "mistakes": 0}}
	var screen: Control = Screen.new()
	screen.set("mission", Curriculum.mission("s3_l32"))
	check(screen.call("_stars_won") == 3, "the finale: three stars")
	screen.call("_save_early")
	check(int(Session.results["saved"]["stars"]) == 3 and Journey.stars("s3_l32") == 3 and Journey.is_passed("s3_l32"), "saved early with three stars too, so that the last pages come")
	check(Mastery.all_records().is_empty(), "and nothing is known by it")
	screen.free()
	Session.clear()


## What each question shows, and what is no proof.
func _kinds() -> void:
	var id := "mk_16_1_1"
	_fresh_save()
	Mastery.record(id, "audio", true, false, "", true, "a")
	Mastery.record(id, "place", true, false, "", true, "a")
	Mastery.record(id, "place:ear", false, false, "", true, "a")
	var rec := Mastery.get_record(id)
	check([rec["ar"], rec["aw"], rec["vr"], rec["vw"]] == [1, 1, 1, 0], "the ear's answers under the ear, the eye's under the eye")
	check(Mastery.by_kind(id, "audio") == Vector2i(1, 0) and Mastery.by_kind(id, "place") == Vector2i(1, 1), "and each once by its kind")
	check(Mastery.attempts(id) == 3 and (rec["recent"] as Array).size() == 3, "three answers are three answers")
	var before := JSON.stringify(rec["recent"])
	for how: String in ["self", "shown"]:
		for _k in 5:
			Mastery.record(id, how, true, false, "", true, "a")
	rec = Mastery.get_record(id)
	check(JSON.stringify(rec["recent"]) == before and Mastery.attempts(id) == 3 and Mastery.alone_and_helped(id) == Vector2i(2, 0) and int(rec["sr"]) == 5 and int(rec["sn"]) == 5, "what the child says of itself, and what it only touched to hear, proves nothing")
	Mastery.record(id, "audio", true, true, "", true, "a")
	Mastery.record(id, "audio", false, true, "", true, "a")
	rec = Mastery.get_record(id)
	check(Mastery.attempts(id) == 3 and JSON.stringify(rec["recent"]) == before and Mastery.alone_and_helped(id) == Vector2i(2, 1), "with Doel's help: practice, neither right nor wrong alone")
	Mastery.note_rule("08_dal", "joining", true)
	check(Mastery.by_kind("08_dal", "joining") == Vector2i(1, 0) and Mastery.attempts("08_dal") == 0 and Mastery.state("08_dal") == "new", "the rule of the hands says nothing about knowing the letter")
	# a murakkab is mastered only with all its letters
	_fresh_save()
	for day in 12:
		Mastery.day_offset = [0, 1, 4, 11, 25, 60, 61, 62, 63, 64, 65, 66][day]
		Mastery.record(id, "audio", true, false, "", true, "game%d" % (day % 3))
	check(Mastery.state(id) == "mastered", "found again and again, no letter ever asked by itself: as before")
	Positions.note(id, 0, true, true, false)
	check(Mastery.state(id) == "good", "one letter asked, the others not: not mastered yet")
	Positions.note(id, 1, true, true, false)
	Positions.note(id, 2, true, true, false)
	check(Mastery.state(id) == "mastered" and Mastery.standing(id) == "steady", "all its letters found alone: mastered")
	Mastery.record(id, "audio", false, false, "", true, "game1")
	check(Mastery.standing(id) == "revise", "missed: to be looked at again")
	Mastery.day_offset = 0
	# two lucky touches are no proof
	_fresh_save()
	for day in 2:
		Mastery.day_offset = [0, 1][day]
		Mastery.record("02_ba", "audio", true, false, "", true, "game%d" % day)
	check(Mastery.state("02_ba") == "learning", "right twice, in two games, on two days: still learning")
	var was: Dictionary = Mastery.get_record("02_ba").duplicate(true)
	was.erase("sk")
	SaveManager.set_setting(Mastery.KEY, {"version": 1, "letters": {"02_ba": was}})
	Mastery.forget()
	check(Mastery.state("02_ba") == "good", "in an older save the same two answers were good, and stay so")
	Mastery.day_offset = 4
	Mastery.record("02_ba", "audio", true, false, "", true, "game1")
	check(Mastery.state("02_ba") == "good", "three times: good")
	Mastery.day_offset = 0
	# ten wrong, then right
	_fresh_save()
	for _k in 10:
		Mastery.record("02_ba", "audio", false, false, "03_ta", true, "a")
	check(Mastery.state("02_ba") == "weak" and Mastery.standing("02_ba") == "revise", "ten wrong: weak")
	for _k in 3:
		Mastery.record("02_ba", "audio", true, false, "", true, "a")
	check(Mastery.state("02_ba") == "learning" and Mastery.standing("02_ba") == "developing", "then three right in a row: it is coming back")
	for k in 9:
		Mastery.day_offset = 1 + k
		Mastery.record("02_ba", "audio" if k % 2 else "visual", true, false, "", true, "game%d" % (k % 3))
	check(Mastery.state("02_ba") in ["good", "mastered"], "and with more, in other games and on other days, it is good again (%s)" % Mastery.state("02_ba"))
	Mastery.day_offset = 0


func _rotation() -> void:
	_fresh_save()
	var told := ["mk_18_4_1", "mk_18_4_4"]
	var all := ["mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4"]
	check(Positions.rotate(told, all) == told, "the first time a level is as it was made")
	for id: String in told:
		for s in 5:
			Positions.note(id, s, true, true, false)
	var next := Positions.rotate(told, all)
	next.sort()
	check(next == ["mk_18_4_2", "mk_18_4_3"], "the next time the other two come %s" % [next])
	for id: String in ["mk_18_4_2", "mk_18_4_3"]:
		for s in 5:
			Positions.note(id, s, true, true, false)
	check(Positions.rotate(told, all) == told, "when all are known it is as it was made")
	_fresh_save()
	check(Positions.rotate(told, all, true) == told, "opening: the first time as it was made")
	for id: String in told:
		Positions.note(id, 2, true, false, true)
	next = Positions.rotate(told, all, true)
	next.sort()
	check(next == ["mk_18_4_2", "mk_18_4_3"], "opening: the next time the others %s" % [next])


# Many sessions of the questions of a level -----------------------------------------------------------------------------

func _maker(level: int) -> Control:
	GameFrame.level = level
	var entry: Dictionary = Curriculum.STAGE3[level - 1]
	var g: Control = MkCheck.new()
	var fresh: Array[String] = []
	var known: Array[String] = []
	for id in Curriculum.mission_letters(entry):
		if Murakkab.is_item(id):
			(fresh if (entry["new"] as Array).has(id) else known).append(id)
	g.set("fresh", fresh)
	g.set("known", known)
	g.set("clean_board", true)
	return g


## Three children take the test of a level again and again. What they answer to a question about one letter is kept as the game keeps it.
func _sessions(level: int) -> void:
	var entry: Dictionary = Curriculum.STAGE3[level - 1]
	var told: Dictionary = entry["set"]["mk_check"]
	for learner: String in ["expert", "first_two", "front"]:
		_fresh_save()
		var g := _maker(level)
		for key: String in ["kinds", "sure", "span"]:
			if told.has(key):
				g.set(key, told[key])
		var news := 0
		var sessions := 60
		var done_after := 0
		for k in sessions:
			g.call("choose_questions")
			var asked: Array = g.get("_asked")
			check(asked.size() == (told["kinds"] as Array).size(), "3.%02d: as many questions as before" % level)
			var here := {}
			for one: Array in asked:
				var ids := Murakkab.letters(one[1])
				if one[0] == "read":
					continue
				news += int((entry["new"] as Array).has(one[1]))
				check(not (MkGame.CLEAN.has(one[1]) and MkCheck.NEVER_CLEAN.has(one[0])), "3.%02d: %s is never asked as %s" % [level, one[1], one[0]])
				var offered: Array = g.call("offers", one[0], one[1], one[2])
				var spot := int(g.get("_hole"))
				if one[0] == "chunk":
					check(ids.size() >= 5 and spot >= 0 and spot + 3 <= ids.size() and offered.size() == 3 and offered[0] == ids.slice(spot, spot + 3) and Questions.names(offered[1]) != Questions.names(offered[2]) and Questions.names(offered[0]) not in [Questions.names(offered[1]), Questions.names(offered[2])], "3.%02d chunk %s %d %s" % [level, one[1], spot, offered])
				if one[0] not in ONE_LETTER:
					continue
				check(spot == int(one[2]) and spot >= 0 and spot < ids.size() and (one[0] == "wrong" or offered[0] == ids[spot]), "3.%02d %s %s: the letter that is asked is the one that counts" % [level, one[0], one[1]])
				check(one[0] == "wrong" or offered.size() == 3 and Questions.base(offered[1]) != Questions.base(offered[2]) and Questions.base(offered[0]) not in [Questions.base(offered[1]), Questions.base(offered[2])], "3.%02d %s: three different answers, one right" % [level, one])
				var place := "%s %d" % [one[1], spot]
				check(not here.has(place) or ids.size() < 4, "3.%02d: %s is not asked twice in one test" % [level, place])
				here[place] = true
				var right := learner == "expert" or learner == "front" and spot == 0
				if learner == "first_two":
					right = spot < 2 or offered.filter(func(o: String) -> bool: return not range(2).any(func(i: int) -> bool: return Questions.base(ids[i]) == Questions.base(o))).pick_random() == ids[spot]
				Positions.note(one[1], spot, right, true, one[0] == "missing")
			if done_after == 0 and (entry["new"] as Array).all(func(id: String) -> bool: return MkGame.CLEAN.has(id) or range(Murakkab.letters(id).size()).all(func(s: int) -> bool: return Positions.of(id, s)[Positions.RIGHT] + Positions.of(id, s)[Positions.WRONG] > 0)):
				done_after = k + 1
		g.free()
		var sum := [0, 0, 0, 0, 0]
		for id: String in entry["new"]:
			var many := Murakkab.letters(id).size()
			for s in many:
				sum[0] += 1
				sum[1] += int(Positions.state(id, s) == "right")
				sum[2] += int(Positions.firm(id, s))
				if s >= 2:
					sum[3] += int(Positions.firm(id, s))
					sum[4] += 1
				if learner == "expert":
					check(Positions.state(id, s) == "right", "3.%02d %s: letter %d is asked for itself some time" % [level, id, s + 1])
				if learner == "front" and s > 0:
					check(Positions.state(id, s) != "right", "3.%02d %s: letter %d is not known to a child that misses it" % [level, id, s + 1])
		if learner == "first_two" and sum[4] > 0:
			check(sum[3] < sum[4], "3.%02d: whoever knows but two letters is not said to know all (%d of %d firm)" % [level, sum[3], sum[4]])
		_table.append("%s,3.%02d,%d,%d,%d,%d,%d,%d" % [learner, level, sessions, sum[0], sum[1], sum[2], sum[3], sum[4]])
		if learner == "expert":
			var counted: int = (told["kinds"] as Array).filter(func(x: String) -> bool: return x != "read").size()
			print("NEW|3.%02d|%.1f of %d counted questions are about what is new|all its letters asked by themselves after %s tests" % [level, float(news) / sessions, counted, done_after if done_after > 0 else "more than 60"])


# What it costs -----------------------------------------------------------------------------------------------------------

func _cost() -> void:
	_fresh_save()
	for id in Murakkab.all():
		for s in Murakkab.letters(id).size():
			Positions.note(id, s, true, true, false)
	var kept: Dictionary = SaveManager.get_setting(Positions.KEY)
	print("COST|all 543 letters kept: %d bytes in the save" % JSON.stringify(kept, "\t").length())
	var worst := 0
	var sum := 0
	for level in range(1, 29):
		var g := _maker(level)
		var told: Dictionary = Curriculum.STAGE3[level - 1]["set"]["mk_check"]
		for key: String in ["kinds", "sure", "span"]:
			if told.has(key):
				g.set(key, told[key])
		for _k in 10:
			var t := Time.get_ticks_usec()
			g.call("choose_questions")
			t = Time.get_ticks_usec() - t
			worst = maxi(worst, t)
			sum += t
		g.free()
	print("COST|choosing all questions of a test: mean %.2f ms, worst %.2f ms" % [sum / 280.0 / 1000.0, worst / 1000.0])
	var t := Time.get_ticks_usec()
	for _k in 500:
		Positions.note("mk_18_8_2", 7, true, true, false)
	print("COST|keeping one answer: %.3f ms" % ((Time.get_ticks_usec() - t) / 500.0 / 1000.0))
	t = Time.get_ticks_usec()
	SaveManager.save_now()
	print("COST|writing the whole save: %.2f ms" % ((Time.get_ticks_usec() - t) / 1000.0))
