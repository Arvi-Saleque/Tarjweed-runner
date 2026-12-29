extends Node
## Batch 05: every number in the corner for grown-ups against a history that is known to the last answer. PC_OUT=<file>: the example records.
## godot --headless --path . res://tests/parents_check.tscn

const Past = preload("res://tests/learn_past.gd")
const Facts = preload("res://scripts/learning/parent_facts.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Corner = preload("res://scripts/ui/grown_up_corner.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
var _passed := 0
var _failed := 0


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _ready() -> void:
	seed(2)
	_today()
	_stages()
	_care()
	_week()
	_family()
	await _on_the_page()
	Past.fresh()
	SaveManager.clear_setting("family_seen")
	print("parents_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _today() -> void:
	Past.fresh()
	SaveManager.clear_setting("play_today")
	PlayTime.set_limit_minutes(20)
	var now := Facts.today()
	check(now["stage"] == 1 and now["level"] == 1 and not now["played"] and now["new"] == 0 and now["alone"] == 0, "a child that has done nothing: noughts, and nothing made up", now)
	# yesterday: three letters. today: two new ones, five right alone, two wrong, three with help, one mistake looked at again
	Mastery.day_offset = -1
	for id in ["02_ba", "03_ta", "04_tha"]:
		Mastery.record(id, "audio", true)
	Mastery.day_offset = 0
	Mastery.record("02_ba", "audio", true)        # (its day has come: a revision)
	Mastery.record("03_ta", "visual", true)       # (this one too)
	Mastery.record("05_jim", "audio", true)
	Mastery.record("05_jim", "visual", true)
	Mastery.record("06_hha", "audio", true)
	Mastery.record("04_tha", "audio", false, false, "03_ta")
	Mastery.record("06_hha", "visual", false, false, "05_jim")
	for k in 3:
		Mastery.record("05_jim", "audio", true, true)
	Mastery.record("04_tha", "audio", true, true, "", true, "mend")
	Mastery.record("02_ba", "audio", true, false, "", true, "x", true)      # (too quick: counts for nothing)
	Mastery.record("02_ba", "practice", true)                               # (memory cards: practice)
	for k in 3:
		Journey.complete(Curriculum.STAGE1[k], 3)
	PlayLog._seconds = 0.0
	PlayLog._learned = 0.0
	for i in 4200:
		PlayLog._frame = -1
		PlayLog._frame_learned = -1
		PlayLog.tick(0.1, i < 3000)
	now = Facts.today()
	for row: Array in [["new", 2], ["alone", 5], ["missed", 2], ["helped", 3], ["mended", 1], ["revised", 2], ["level", 4], ["done", 3]]:
		check(now[row[0]] == row[1], "today: %s is %d" % row, now[row[0]])
	check(absi(now["played_sec"] - 420) <= 2 and absi(now["learned_sec"] - 300) <= 2, "seven minutes of play, five of them learning", [now["played_sec"], now["learned_sec"]])
	check(absf(now["left_sec"] - 780.0) <= 2.0, "of twenty, thirteen are left", now["left_sec"])
	check(Facts.minutes(420) == "৭ মিনিট" and Facts.minutes(30) == "১ মিনিটের কম" and Facts.minutes(0) == "০ মিনিট", "minutes in words")
	if OS.has_environment("PC_OUT"):
		FileAccess.open(OS.get_environment("PC_OUT"), FileAccess.WRITE).store_string(JSON.stringify({"what the page says of today": now, "the record of ba in the book": Mastery.get_record("02_ba"), "the record of tha": Mastery.get_record("04_tha"), "the day in the play log": PlayLog.day(PlayLog.today())}, "  "))


func _stages() -> void:
	Past.fresh()
	Past.give([22, 24, 10], 0.8, [9, 5, 1])
	for world: String in ["letters", "joined", "murakkab"]:
		var items := Report.items_of(world)
		check(items.size() == {"letters": 29, "joined": items.size(), "murakkab": 162}[world], "%s: all of them" % world, items.size())
		var steps := Facts.steps_of(items)
		var sum := 0
		for step: String in steps:
			sum += int(steps[step])
		check(sum == items.size(), "%s: every one stands on one step" % world, sum)
		for id in items:
			var step := Mastery.standing(id)
			if Mastery.get_record(id).is_empty():
				check(step == "", "%s was never met" % id)
			elif step in ["recognised", "steady"]:
				check(int(Mastery.get_record(id).get("ic", 0)) >= 1, "%s is called known: it was found alone" % id)
		check(Facts.ear(items).x + Facts.ear(items).y + Facts.eye(items).x + Facts.eye(items).y == items.reduce(func(n: int, id: String) -> int: return n + Mastery.attempts(id), 0), "%s: ear and eye together are all answers" % world)
	var p := Facts.positions()
	check(p["of"] == 543 and p["alone"] + p["helped"] + p["wrong"] + p["revise"] + p["untouched"] == 543, "543 letters in murakkab, each once", p)
	for one in Facts.hard_positions(20):
		check(Positions.state(one["id"], one["spot"]) == "wrong", "called hard: missed the last time")
	# a whole murakkab chosen rightly says nothing of its letters
	Past.fresh()
	Positions.open()
	for k in 5:
		Mastery.day_offset = k - 5
		Mastery.record("mk_16_1_1", "audio", true, false, "", true, "g%d" % k)
	Mastery.day_offset = 0
	p = Facts.positions()
	check(p["alone"] == 0, "a whole murakkab chosen five times: no single letter is called known", p["alone"])
	Mastery.record("mk_16_1_1", "self", true)
	check(Facts.steps_of(["mk_16_1_1"])["steady"] == 0, "read by itself: no proof either")
	var before := Facts.steps_of(Report.items_of("letters"))
	for entry: Dictionary in Curriculum.STAGE1:
		Journey.complete(entry, 3)
	check(Facts.steps_of(Report.items_of("letters")) == before, "sixty-six stars alone change nothing in what is known")


func _care() -> void:
	Past.fresh()
	check(Facts.attention().is_empty(), "nothing is known: nothing is said")
	Mastery.record("12_sin", "audio", false, false, "13_shin")
	check(Facts.attention().is_empty(), "one mistake: nothing is said")
	Mastery.record("12_sin", "audio", false, false, "13_shin")
	check(not Facts.attention().any(func(one: Dictionary) -> bool: return one["kind"] == "mixed"), "twice: not yet")
	Mastery.record("13_shin", "audio", false, false, "12_sin")
	var those := Facts.attention()
	check(those.size() >= 1 and those[0]["kind"] == "mixed" and (those[0]["items"] as Array).has("12_sin") and (those[0]["items"] as Array).has("13_shin") and str(those[0]["why"]).begins_with("৩"), "three times, either way round: these two", those)
	# the inside of murakkab
	Past.fresh()
	Positions.open()
	var long := Murakkab.all().filter(func(id: String) -> bool: return Murakkab.letters(id).size() >= 3)
	for k in 7:
		Mastery.record(long[k], "place", true)
		Positions.note(long[k], 1, false, true, false)
	check(not Facts.attention().any(func(one: Dictionary) -> bool: return one["kind"] == "middle"), "seven answers: too few to say it")
	Mastery.record(long[8], "place", true)
	Positions.note(long[8], 1, false, true, false)
	those = Facts.attention().filter(func(one: Dictionary) -> bool: return one["kind"] == "middle")
	check(those.size() == 1 and those[0]["spots"][0] == 1, "eight, and none right: the inside wants practice, with the very letters", those)
	for k in range(20, 40):
		Positions.note(long[k], 1, true, true, false)
	check(not Facts.attention().any(func(one: Dictionary) -> bool: return one["kind"] == "middle"), "twenty right ones later it is no trouble any more")
	# four at most, and kind words
	Past.fresh()
	Past.give([22, 24, 32], 0.35, [3, 2, 1])
	those = Facts.attention()
	check(those.size() <= 4 and those.size() >= 2, "never more than four", those.size())
	for one in those:
		for word in ["দুর্বল", "ব্যর্থ", "খারাপ", "পিছিয়ে", "ফেল", "অলস"]:
			check(not (str(one["text"]) + str(one["why"]) + str(one["help"])).contains(word), "kind words (%s)" % word)
		check(not str(one["help"]).is_empty(), "each says what one can do")


func _week() -> void:
	Past.fresh()
	SaveManager.clear_setting("play_log")
	var now := Facts.week()
	check(now["sec"] == 0 and now["trend"] == "" and now["known"] <= 1, "no week yet: nothing is compared", now)
	var last := Mastery.today()
	for k in 14:
		PlayLog.add("all", 600 if k < 7 else 300, last - k)
		PlayLog.add("sec", 400 if k < 7 else 200, last - k)
		PlayLog.add("right", 9 if k < 7 else 6, last - k)
		PlayLog.add("wrong", 1 if k < 7 else 4, last - k)
	now = Facts.week()
	check(now["sec"] == 4200 and now["before_sec"] == 2100 and now["days"] == 7 and now["right"] == 63 and now["all"] == 70 and now["before_right"] == 42, "seven days and the seven before", now)
	check(now["trend"] == "better", "and it goes better", now["trend"])
	SaveManager.clear_setting("play_log")
	PlayLog.add("right", 3, last)
	PlayLog.add("wrong", 1, last - 8)
	check(Facts.week()["trend"] == "", "from four answers no comparison")
	Mastery.record("10_ra", "audio", false)
	for k in 3:
		Mastery.record("10_ra", "audio", true)
	check(Facts.better(5) == (["10_ra"] as Array[String]), "missed before, three times right since: goes better", Facts.better(5))


func _family() -> void:
	Past.fresh()
	Past.give([22, 24, 12], 0.7, [4, 2])
	var things := Facts.together()
	check(things.size() == 6 and things.all(func(id: String) -> bool: return Mastery.attempts(id) > 0), "six things the child has met", things)
	var before := JSON.stringify(Mastery.all_records())
	var stars := Journey.total_stars()
	for id in things:
		Facts.family_mark(id, "more")
	Facts.family_mark(things[0], "ok")
	Facts.family_mark(things[0], "nonsense")
	check(JSON.stringify(Mastery.all_records()) == before and Journey.total_stars() == stars, "what a grown-up marks changes neither the book of the game nor the stars")
	check(Facts.family_of(things[0]) == {"more": 1, "ok": 1, "last": "ok", "day": Mastery.today()}, "it is kept by itself", Facts.family_of(things[0]))


## What stands on the page is what the facts say.
func _on_the_page() -> void:
	Past.fresh()
	SaveManager.clear_setting("play_today")
	Past.give([22, 24, 12], 0.75, [4, 2])
	Mastery.record("02_ba", "audio", true)
	Mastery.record("03_ta", "audio", false)
	PlayLog.add("all", 660, PlayLog.today())
	var corner := Corner.new()
	corner.sum_done = true
	add_child(corner)
	await get_tree().create_timer(1.5).timeout
	var now := Facts.today()
	var keys := ["new", "alone", "helped", "missed", "mended", "revised"]
	for i in 6:
		var label := corner.find_child("Now_%d" % i, true, false) as Label
		check(label != null and label.text == KidUI.bn(int(now[keys[i]])), "the page says %s" % keys[i], label.text if label else "nothing")
	check((corner.find_child("Played", true, false) as Label).text.contains("১১ মিনিট"), "eleven minutes", (corner.find_child("Played", true, false) as Label).text)
	var t := Time.get_ticks_msec()
	corner.call("_open_path")
	var opening := Time.get_ticks_msec() - t
	await get_tree().create_timer(0.8).timeout
	var page := corner.find_child("PathPage", true, false)
	for world: String in ["letters", "joined", "murakkab"]:
		page.call("show_stage", world)
		await get_tree().process_frame
		await get_tree().process_frame
		var steps := Facts.steps_of(Report.items_of(world))
		for step: String in Facts.STEPS:
			var label := page.get("_page").find_child("Step_%s" % step, true, false) as Label
			check(label != null and label.text == KidUI.bn(int(steps[step])), "%s: %s" % [world, step], label.text if label else "nothing")
	print("the page of the stages opens in %d ms (headless, this computer)" % opening)
	corner.queue_free()
	await get_tree().process_frame
