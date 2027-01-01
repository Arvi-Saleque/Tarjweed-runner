extends Control
## Test only: the rules of stage 1 (tests/stage1_play.tscn plays the levels themselves).
##   godot --path . res://tests/stage1_check.tscn -- --stage1
## What a level is made of, the order in which levels open, the place kept inside a level, prizes once
## only, where the dots of every letter go, and help: none after one miss, Doel points after two.

const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Celebration = preload("res://scripts/learning/premium/celebration_page.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")

const SEVEN: Array[String] = ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha"]
## How many dots, above (a) or below / inside (b): from the Qaida.
const DOTS := {"08_dal": [0, ""], "09_dhal": [1, "a"], "10_ra": [0, ""], "11_zay": [1, "a"], "12_sin": [0, ""], "13_shin": [3, "a"], "14_sad": [0, ""], "15_dad": [1, "a"], "16_taa": [0, ""], "17_zaa": [1, "a"], "18_ain": [0, ""], "19_ghain": [1, "a"], "20_fa": [1, "a"], "21_qaf": [2, "a"], "02_ba": [1, "b"], "03_ta": [2, "a"], "04_tha": [3, "a"], "05_jim": [1, "b"], "06_hha": [0, ""], "07_kha": [1, "a"]}

var _passed := 0
var _failed := 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	HeroProfile.save_profile("bd_panjabi", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	# S1_PART=0/4 .. 3/4: only a part of the games (0: the rules too), so that four run side by side.
	var part := OS.get_environment("S1_PART") if OS.has_environment("S1_PART") else "0/1"
	var mine := int(part.get_slice("/", 0))
	if mine == 0:
		_levels()
		await _places_kept()
		_prizes_once()
		await _dots()
		await _dew()
		await _nothing_written()
		await _lanterns()
		await _answerable()
	var games: Array[String] = ["dot_fix", "signs", "three_ghats", "ant_path", "ant_food", "three_fish", "dot_board", "water_leaves", "lost_signs", "boat_ghats", "bamboo_load", "glow_find", "garden_walk", "lamps", "deck_find", "bridge_build", "rope_bind", "families", "map_draw", "mango_tags", "basket_sort", "kite_letters", "coach_letters", "sweet_letters", "flag_letters", "sweet_make", "sweet_shop", "flag_make", "cart_ride", "dot_works", "letter_search", "wind_maze", "wood_puzzle", "library_make", "fair_lamps", "kite_fly", "post_man", "rail_ways"]
	for i in games.size():
		if i % int(part.get_slice("/", 1)) == mine:
			await _misses(games[i])
	print("stage1_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


func check(ok: bool, what: String, more: String = "") -> void:
	print("CHECK %s %s%s" % ["PASS" if ok else "FAIL", what, "" if ok or more.is_empty() else "  (%s)" % more])
	_passed += int(ok)
	_failed += int(not ok)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _levels() -> void:
	check(Curriculum.stage1_on() and Curriculum.missions_of("letters").size() == Curriculum.STAGE1.size(), "the levels stand in World 1's place")
	var met: Array[String] = []
	var known_steps := MissionScreen.ACTIVITIES.keys() + MissionScreen.SCENES.keys() + ["run", "check", "celebrate"]
	for entry: Dictionary in Curriculum.STAGE1:
		var id := str(entry["id"])
		check((entry["steps"] as Array).all(func(s: String) -> bool: return known_steps.has(s)) and entry["steps"][-1] == "celebrate", "%s: every step is there" % id)
		check(not VoiceLines.text(id + "_intro").is_empty() and not VoiceLines.text(id + "_done").is_empty(), "%s: Doel's words" % id)
		check((entry["review"] as Array).all(func(l: String) -> bool: return met.has(l)), "%s: only letters met before come back" % id)
		for l: String in entry["new"]:
			check(not met.has(l), "%s: %s is new" % [id, l])
			met.append(l)
	var book: Array = ListenManager.get_all_letters().map(func(l: Dictionary) -> String: return str(l["id"]))
	book.insert(book.size() - 1, "29_hamza")
	check(met == book.slice(0, met.size()), "%d letters, in the Qaida's order" % met.size())
	for id in met:
		check(ListenManager.has_letter_audio(id), "%s has a voice" % id)
	for entry: Dictionary in Curriculum.STAGE1:   # the celebration names what its medal shows
		var own := Rewards.keepsake(str(entry["id"]))
		if entry.has("gift"):
			check(Celebration.told("x", "unlock", str(entry["gift"]), [own]) == Rewards.name_of(own) + " পেলে!", "%s: the panel names its medal" % entry["id"])
	var said: Dictionary = {}
	var twice: Array = []
	for line: Array in VoiceLines.STAGE1:
		if said.has(line[0]):
			twice.append(line[0])
		said[line[0]] = true
	check(twice.is_empty(), "every spoken line has its own id %s" % [twice])


func _open(id: String) -> Control:
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission(id).duplicate(true))
	add_child(screen)
	return screen


func _places_kept() -> void:
	check(Journey.is_unlocked("s1_l01") and not Journey.is_unlocked("s1_l02"), "at first only level 1.1 is open")
	# Half-way through 1.1 the child goes; another day (nothing in memory) it comes back.
	MissionSession.clear()
	var screen := _open("s1_l01")
	await _wait(0.3)
	check(MissionSession.step == "opening", "a new level begins at its beginning")
	MissionSession.results["signs"] = {"rounds": 5, "mistakes": 1}
	screen.get("_activity").queue_free()
	screen.set("_activity", null)
	screen.call("_show_step", "sand_trace")
	await _wait(0.3)
	screen.free()
	MissionSession.clear()
	screen = _open("s1_l01")
	await _wait(0.3)
	check(MissionSession.step == "sand_trace", "it goes on where it was left", MissionSession.step)
	check(int((MissionSession.results.get("signs", {}) as Dictionary).get("rounds", 0)) == 5, "and what was done before is kept")
	screen.free()
	MissionSession.clear()
	screen = _open("s1_l02")
	await _wait(0.3)
	check(MissionSession.step == "signs", "another level is not begun in the middle", MissionSession.step)
	screen.free()
	MissionSession.clear()


func _prizes_once() -> void:
	var level := Curriculum.mission("s1_l01")
	Journey.keep_place("s1_l01", "check", {})
	check(Journey.complete(level, 1).is_empty() and not Journey.is_unlocked("s1_l02"), "one star: the level is done, the next stays shut, no prize")
	check(Journey.place("s1_l01").is_empty(), "a finished level is played again from its beginning")
	var won := Journey.complete(level, 3)
	check(not won.is_empty() and Journey.is_unlocked("s1_l02"), "three stars: prizes, and the next opens")
	var steps: Array = VillageStory.story_of("letters")
	var things := steps.map(func(step: Array) -> String: return str(step[0]))
	check(steps.size() + Curriculum.STAGE1.filter(func(level: Dictionary) -> bool: return str(level["id"]) in ["s1_l18", "s1_l19", "s1_l20", "s1_l21", "s1_l17"] and level.has("gift")).size() == Curriculum.STAGE1.size() and VillageStory.STORY.all(func(step: Array) -> bool: return things.has(str(step[0]))), "every level brings one thing to the village, none twice")
	check(things.find("m_bridge") == 7 and int(steps[7][1]) == 8, "the bridge stands when level 1.8 has built it")
	_old_saves()
	check(Journey.complete(level, 3).is_empty(), "played once more: no prize twice")
	Journey.complete(level, 1)
	check(Journey.stars("s1_l01") == 3, "a weaker day takes no star away")


func _game(id: String, letters: Array[String]) -> Control:
	var game := Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[id]))
	game.set("pool_override", letters)
	game.set("mission_mode", true)
	game.set("activity_id", id)
	if id in ["lost_signs"]:
		game.set("extra", ["05_jim", "07_kha"])
	var steps: Array[String] = ["signs", "check", "celebrate"]   # (their row pushes the task down)
	game.set("frame_steps", steps)
	game.set("frame_step", "signs")
	Tutorial.mark("game_" + id)
	add_child(game)
	await _wait(0.4)
	return game


func _dots() -> void:
	var letters := SEVEN.slice(1)
	var board := await _game("dot_board", letters)   # (its _pool only says what is asked)
	for id: String in DOTS:   # (alif has no family of dots)
		var want: Array = DOTS[id]
		board.set("_current", {"correct": id})
		var right: Array[String] = []
		for zone: String in ["a", "b"]:
			for n in range(0, 4):
				var gems: Array[Dictionary] = []
				for i in n:
					gems.append({"zone": zone})
				board.set("_gems", gems)
				if str(board.call("_made")) == id:
					right.append("%d%s" % [n, zone if n > 0 else ""])
		var expected: String = "0" if want[0] == 0 else "%d%s" % [want[0], want[1]]
		check(right.all(func(r: String) -> bool: return r == expected) and not right.is_empty(), "dots of %s: %s and nothing else" % [id, expected], str(right))
	board.set("_gems", [] as Array[Dictionary])
	board.free()


## The Qaida's page of dots: each pattern is just one answer, and three below is none of them.
func _dew() -> void:
	var game := await _game("dew_dots", ["02_ba"] as Array[String])
	for want: String in game.get("ORDER"):
		var right: Array[String] = []
		for a in 4:
			for b in 4 - a:
				var gems: Array[Dictionary] = []
				for i in a + b:
					gems.append({"zone": "a" if i < a else "b"})
				game.set("_gems", gems)
				if str(game.call("_made")) == want:
					right.append("%da%db" % [a, b])
		check(right == [("%sa0b" if want.ends_with("a") else "0a%sb") % want.left(1)], "dew %s: just that many, just there" % want, str(right))
	game.set("_gems", [] as Array[Dictionary])
	game.free()


## Counting dots is no proof that a letter is known: nothing of it may stand in the book of letters.
func _nothing_written() -> void:
	var before := JSON.stringify(Mastery._data())
	var game := await _game("sugar_dots", ["01_alif", "02_ba"] as Array[String])
	game.call("_answer", "sugar_9")
	game.call("_answer", str((game.get("_current") as Dictionary)["correct"]))
	check(JSON.stringify(Mastery._data()) == before and int(game.get("_mistakes")) == 1, "grains of sugar are counted, no letter is written down")
	game.free()
	# In the check the questions about dots come last, each once, with one right answer.
	var Store := preload("res://scripts/learning/activities/ant_store.gd")
	check(ListenManager.get_all_letters().all(func(l: Dictionary) -> bool: return str(l["id"]) == "22_kaf" or Store._dotted(str(l["id"])) == not (preload("res://scripts/learning/stages/letters3d.gd").parts(str(l["letter"]))["dots"] as Array).is_empty()) and Store.DOTTED.size() == 15 and not Store._dotted("22_kaf") and not Store._dotted("29_hamza"), "the ants' two houses: with a nukta and without, as the Qaida has them")
	# "Which one is different?": both letters of a pair have been met, and their bodies are not the same.
	var met: Array = []
	for entry: Dictionary in Curriculum.STAGE1:
		met.append_array(entry["new"])
		var pairs: Array = ((entry.get("set", {}) as Dictionary).get("odd_one", {}) as Dictionary).get("pairs", [])
		if (entry["steps"] as Array).has("odd_one"):
			check(not pairs.is_empty() and pairs.all(func(pair: Array) -> bool: return met.has(pair[0]) and met.has(pair[1]) and pair[0] != pair[1]), "%s: what is told apart has been met" % entry["id"])
	for entry: Dictionary in Curriculum.STAGE1:
		var level := str(entry["id"])
		var told: Dictionary = entry.get("set", {})
		if not told.has("check"):
			continue
		var asks: Array = (told["check"] as Dictionary).get("dot_asks", []) + (told.get("three_fish", {}) as Dictionary).get("dot_asks", [])
		for ask: Array in asks:
			var fits := {"check_2b": func(n: int, z: String) -> bool: return n == 2 and z == "b", "check_1a": func(n: int, z: String) -> bool: return n == 1 and z == "a", "check_dots": func(n: int, _z: String) -> bool: return n > 0, "check_bare": func(n: int, _z: String) -> bool: return n == 0, "check_1b": func(n: int, z: String) -> bool: return n == 1 and z == "b",
				"check_2a": func(n: int, z: String) -> bool: return n == 2 and z == "a", "check_3a": func(n: int, z: String) -> bool: return n == 3 and z == "a"}
			var good := ask.slice(1).filter(func(l: String) -> bool:
				var pull := ["check_tan_none", "check_tan_little", "check_tan_long"].find(ask[0])
				if pull >= 0:   # (page 5)
					return preload("res://scripts/learning/activities/qaida_page.gd")._pull_of(l) == pull
				var its: Array = DOTS.merged({"25_nun": [1, "a"], "28_ya": [2, "b"]}).get(l, [0, ""])
				return (fits[ask[0]] as Callable).call(its[0], its[1]))
			check(good == [ask[1]] and not VoiceLines.text(ask[0]).is_empty(), "%s: %s has one answer" % [level, ask[0]], str(good))


## Level 1.21: twelve questions about twelve letters, each with one right answer; closed half-way it goes on at the same
## lantern; what was wrong is seen again, and that is enough to go on, but not for the third star.
func _lanterns() -> void:
	var Final := preload("res://scripts/learning/activities/light_final.gd")
	var Again := preload("res://scripts/learning/activities/look_again.gd")
	var Page := preload("res://scripts/learning/activities/qaida_page.gd")
	var Detective := preload("res://scripts/learning/activities/letter_detective.gd")
	var level := Curriculum.mission("s1_l17")
	var pool := Curriculum.mission_letters(level)
	var wrong: Array[String] = []
	for round_ in 200:
		var plan: Array = Final.plan(pool)
		var asked := {}
		var kinds := {}
		for ask: Array in plan:
			asked[ask[2]] = true
			kinds[ask[0]] = int(kinds.get(ask[0], 0)) + 1
			var fits := func(id: String) -> bool:
				var marks := str(Detective.MARKS.get(id, "none"))
				match str(ask[1]):
					"check_dots": return marks != "none"
					"check_bare": return marks == "none"
					"check_tan_little": return Page._pull_of(id) == 1
					"check_tan_long": return Page._pull_of(id) == 2
				return marks == str(ask[1]).trim_prefix("check_") if ask[1] != "" else id == ask[2]
			if ask.size() != 5 or ask.slice(2).filter(fits) != [ask[2]] or ask.count(ask[2]) != 1 or (ask[1] != "" and VoiceLines.text(ask[1]).is_empty()):
				wrong.append(str(ask))
		if plan.size() != 12 or asked.size() != 12 or kinds != {"hear": 6, "look": 2, "dots": 3, "tan": 1}:
			wrong.append("%d questions, %d letters, %s" % [plan.size(), asked.size(), kinds])
	check(wrong.is_empty(), "the lanterns: 12 questions, 12 letters, one right answer each", str(wrong.slice(0, 3)))
	check(pool.size() == 29, "all 29 letters may be asked there")
	var stars := func(mistakes: int, fixed: int) -> int: return MissionScreen.stars_for({"check": {"rounds": 12, "mistakes": mistakes, "fixed": fixed}})
	check(stars.call(1, 0) == 3 and stars.call(3, 0) == 2 and stars.call(3, 3) == 2 and stars.call(6, 0) == 1 and stars.call(6, 3) == 2, "seen again and right: enough to go on, never the third star")
	check(Again.after(["04_tha", "09_dhal"], ["04_tha", "09_dhal"]).size() == 2 and Again.after(pool, pool).size() == 6, "seen again: what was wrong, six at most")
	# Closed after the first question.
	MissionSession.clear()
	Journey.keep_place("s1_l17", "light_final", {})
	var screen := _open("s1_l17")
	await _wait(0.6)
	var game: Control = screen.get("_activity")
	var plan_was := JSON.stringify(game.get("_plan"))
	var first := str(game.get("_plan")[0][2])
	game.call("_answer", str(game.get("_plan")[0][3]))
	game.call("_answer", first)
	game.call("_good", 0)
	screen.free()
	MissionSession.clear()
	SaveManager.set_setting(Journey.KEY, JSON.parse_string(JSON.stringify(SaveManager.get_setting(Journey.KEY, {}))))   # (as it comes back from the file)
	screen = _open("s1_l17")
	await _wait(0.6)
	game = screen.get("_activity")
	check(MissionSession.step == "light_final" and int(game.get("_round")) == 2 and game.get("missed") == [first] and JSON.stringify(game.get("_plan")) == plan_was, "closed after one lantern: it burns, the second question waits, the mistake is kept", "%s %s" % [MissionSession.step, game.get("_round")])
	screen.free()
	MissionSession.clear()
	# Too many wrong: the next time only the lanterns, not the whole story.
	screen = _open("s1_l17")
	await _wait(0.3)
	MissionSession.results = {"check": {"rounds": 12, "mistakes": 9, "fixed": 1}}
	(screen.get("_activity") as Control).queue_free()
	screen.set("_activity", null)
	screen.call("_show_step", "celebrate")
	await _wait(0.3)
	check(not Journey.is_passed("s1_l17") and str(Journey.place("s1_l17").get("step", "")) == "light_final", "not enough yet: the level goes on at the lanterns")
	screen.free()
	MissionSession.clear()


## Every question of a game can be answered: the right letter is there, and never more letters than places for them.
func _answerable() -> void:
	var all := Curriculum.mission_letters(Curriculum.mission("s1_l20"))
	for id: String in ["wind_maze", "letter_search", "library_make", "ant_ways", "fair_lamps", "wood_puzzle"]:
		var game := await _game(id, all)
		var bad := 0
		for k in 60:
			var count := int(game.call("_choice_count"))
			var question: Dictionary = game.call("_make_question", count)
			var those: Array = question.get("choices", [])
			bad += int(not those.has(question.get("correct")) or those.size() > maxi(count, 1))
		if id == "wind_maze":              # (its first garden has one sign)
			for k in 60:
				bad += int((game.call("_make_question", 1)["choices"] as Array).size() != 1)
		check(bad == 0, "%s: every question has its answer among the letters shown" % id, str(bad))
		game.free()
	# One slip after many right answers on two days: still known well. In one sitting nothing is.
	var kept: Variant = SaveManager.get_setting(Mastery.KEY, {})
	for days in [1, 2]:
		SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
		Mastery.forget()
		for k in 8:
			Mastery.day_offset = k * (days - 1) / 4
			Mastery.record("08_dal", "audio", true, false, "", true, ["a", "b"][k % 2])
		check((Mastery.state("08_dal") == Mastery.STATE_GOOD) == (days == 2), "eight times right in %d day(s): %s" % [days, Mastery.state("08_dal")])
		Mastery.record("08_dal", "audio", false, false, "09_dhal", true, "a")
		check((Mastery.state("08_dal") == Mastery.STATE_GOOD) == (days == 2) and Mastery.due_letters().has("08_dal"), "then one slip: %s, and it comes back today" % Mastery.state("08_dal"))
	Mastery.day_offset = 0
	SaveManager.set_setting(Mastery.KEY, kept)
	Mastery.forget()


func _misses(id: String) -> void:
	var letters: Array[String] = ["05_jim", "06_hha", "07_kha"]
	if id == "signs":
		letters = ["02_ba", "03_ta", "04_tha"]
	elif id in ["water_leaves", "lost_signs", "boat_ghats", "glow_find", "garden_walk", "deck_find", "map_draw", "mango_tags", "kite_letters", "coach_letters", "sweet_letters", "flag_letters"]:
		letters = ["08_dal", "09_dhal"]
	var game := await _game(id, letters)
	var waited := 0.0
	while waited < 60.0 and (game.get("_rolling") == true or game.get("_building") == true or bool(game.get("_round_locked")) or (game.get("_current") as Dictionary).is_empty() or bool(game.call("_waiting_for_sound"))
			or (id == "signs" and game.get("_part") == "meet") or (id == "water_leaves" and game.get("_part") != "pick") or (id in ["glow_find", "deck_find", "map_draw", "mango_tags", "kite_letters", "coach_letters", "sweet_letters", "flag_letters"] and game.get("_part") != "find") or (id == "three_fish" and bool(game.get("_meeting")))):
		if id in ["sweet_make", "flag_make", "signs", "three_fish", "ant_food", "water_leaves", "glow_find", "deck_find", "rope_bind", "map_draw", "mango_tags", "kite_letters", "coach_letters", "sweet_letters", "flag_letters"]:
			_bot.play(id, game)
		await _wait(0.3)
		waited += 0.3
	if game.has_method("medal"):
		await _in_sight(id, game)
	if id == "families":
		letters.assign((game.get("_current") as Dictionary)["choices"])
	var right := str((game.get("_current") as Dictionary).get("correct", ""))
	var wrong := letters[(letters.find(right) + 1) % letters.size()]
	game.call("_answer", wrong)
	await _wait(1.0)
	var none := not bool(game.get("_round_hinted")) and not bool(game.get("_round_locked"))
	game.call("_answer", wrong)
	await _wait(0.6)
	check(none and not bool(game.get("_round_hinted")), "%s: misses give nothing away" % id)
	game.call("_on_help_pressed")
	await _wait(0.6)
	check(bool(game.get("_round_hinted")) and not bool(game.get("_round_locked")), "%s: asked, Doel helps, and the child still answers" % id)
	check(bool(game.call("_answer", right)), "%s: then the right one is right" % id)
	check(int(game.get("_mistakes")) == 1, "%s: a round is one mistake at most" % id)
	game.free()


@onready var _bot: Node = _make_bot()

func _make_bot() -> Node:
	var bot: Node = preload("res://tests/stage1_bot.gd").new()
	bot.alone = false
	add_child(bot)
	return bot


## No letter may stand behind the task: a dot that is hidden makes another letter of it.
func _in_sight(id: String, game: Control) -> void:
	await _wait(1.0)   # (they have come in)
	var pill := game.get("_again") as Control
	var root := game.get("_root") as Control
	var task := Rect2((pill.global_position - root.global_position) / root.scale.x, pill.size + Vector2(0.0, 32.0))   # (with the row of dots under it)
	var stage: Control = game.get("stage")
	var hidden: Array[String] = []
	for one: Dictionary in game.get("_marks"):
		var face: Node3D = one["face"]
		var middle: Vector2 = stage.call("project", (game.get("place") as Node3D).to_local(face.global_position))
		var r := middle.distance_to(stage.call("project", (game.get("place") as Node3D).to_local(face.global_position + stage.get("camera").global_basis.x * 0.42 * float(game.call("_medal_size")))))
		if Rect2(middle - Vector2(r, r), Vector2(r, r) * 2.0).intersects(task):
			hidden.append("%s %.0f < %.0f" % [one["id"], middle.y - r, task.end.y])
	check(hidden.is_empty() and not (game.get("_marks") as Array).is_empty(), "%s: every letter stands clear of the task" % id, str(hidden))


## Children who played before stage 1 came: no star, no letter, no open World may be lost.
func _old_saves() -> void:
	var kept: Variant = SaveManager.get_setting(Journey.KEY, {})
	var got: Variant = SaveManager.get_setting(Rewards.KEY, {})
	var give := func(count: int) -> void:
		var missions := {}
		for entry: Dictionary in Curriculum.MISSIONS.slice(0, count):
			missions[str(entry["id"])] = {"best": 3, "stars": 3, "plays": 1, "day": 1, "v": 2}
		SaveManager.set_setting(Journey.KEY, {"missions": missions})
	give.call(0)
	check(not Journey.is_unlocked("s1_l02") and not Journey.world_unlocked("joined"), "a new child: only level 1 is open")
	give.call(Curriculum.MISSIONS.size())
	check(Journey.world_done("letters") and Journey.world_unlocked("joined") and Journey.current_world() == "joined", "who had finished World 1 goes on in World 2")
	check(Curriculum.STAGE1.all(func(level: Dictionary) -> bool: return Journey.is_unlocked(str(level["id"]))), "and may play every level of stage 1")
	check(Journey.total_stars() == 3 * Curriculum.MISSIONS.size(), "its stars are all there")
	# Who had finished the stage while it had seventeen levels: World 2 stays open, and the new ones are open too.
	var seventeen := {}
	for level: Dictionary in Curriculum.STAGE1:
		if not str(level["id"]) in ["s1_l18", "s1_l19", "s1_l20", "s1_l21", "s1_l22"]:
			seventeen[str(level["id"])] = {"best": 3, "stars": 3, "plays": 1, "day": 1, "v": 2}
	SaveManager.set_setting(Journey.KEY, {"missions": seventeen})
	check(Journey.world_done("letters") and Journey.world_unlocked("joined") and seventeen.keys().all(func(id: String) -> bool: return Journey.is_unlocked(id)) and Journey.is_unlocked("s1_l19") and not Journey.is_unlocked("s1_l18"), "a stage finished with 17 levels stays finished; the new ones open one after the other")
	check(Journey.is_unlocked("s1_l22"), "and the feast of 1.22 is open to it at once")
	_stage2_shut()
	# The Qaida's pages: 20 boxes of dots, twice all 29 letters, none twice.
	var Page := preload("res://scripts/learning/activities/qaida_page.gd")
	for page: Array in Page.MIXED:
		var once := {}
		for l: String in page:
			once[l] = true
		check(page.size() == 29 and once.size() == 29, "a mixed page has all 29 letters, each once")
	_the_book(Page)
	check(Page.DOTS.size() == 20 and Page.DOTS.count("1b") == 5 and Page.DOTS.count("2a") == 5 and Page.DOTS.count("1a") == 3 and Page.DOTS.count("2b") == 3 and Page.DOTS.count("3a") == 4, "the page of dots is the book's")
	give.call(13)
	var open := Curriculum.STAGE1.filter(func(level: Dictionary) -> bool: return Journey.is_unlocked(str(level["id"]))).size()
	check(open > 1 and open < Curriculum.STAGE1.size() and not Journey.world_done("letters"), "half-way through the old World 1: the levels of its letters are open (%d)" % open)
	check(Journey.done_count("letters") == 0 and Journey.done_count() == 13, "the map counts the new levels, the child has still played")
	var things := {}
	for level: Dictionary in Curriculum.STAGE1:
		things[Rewards.keepsake(str(level["id"]))] = true
	check(things.size() == Curriculum.STAGE1.size() and things.keys().all(func(id: String) -> bool: return Rewards.DEFS.has(id)), "every level has a keepsake of its own")
	var numbers := Rewards.collection_ids().slice(0, Curriculum.STAGE1.size()).map(func(id: String) -> int: return Curriculum.mission_index(Rewards.mission_of(id)) + 1)
	check(numbers == range(1, Curriculum.STAGE1.size() + 1), "the collection shows them in the order of the levels, each with its number", str(numbers))
	check(Rewards.collection_ids().size() >= 78 and Rewards.collection_ids().all(func(id: String) -> bool: return Curriculum.mission_index(Rewards.mission_of(id)) >= 0), "and nothing in it comes from a mission that is not there")
	SaveManager.set_setting(Journey.KEY, kept)
	SaveManager.set_setting(Rewards.KEY, got)


## A new child stays in stage 1 to its end; then stage 2 opens by itself (Batch 05), never the older Worlds. Whoever was further keeps what was open.
func _stage2_shut() -> void:
	SaveManager.set_setting(Journey.KEY, {"missions": {}})
	SaveManager.set_setting(Rewards.KEY, {})
	for level: Dictionary in Curriculum.STAGE1.slice(0, -1):
		Journey.complete(level, 3)
	check(Journey.is_unlocked("s1_l22") and not Journey.world_done("letters") and not Journey.world_unlocked("joined") and Journey.next_mission_id("letters") == "s1_l22", "after 1.21 comes 1.22, not stage 2")
	var feast := Curriculum.mission("s1_l22")
	var won := Journey.complete(feast, 3)
	check(won.has("c_s1_l22") and won.has("village_house") and won.has("m_festival") and not won.has("bamboo_bridge"), "the feast brings its own prizes", str(won))
	check(Journey.complete(feast, 3).is_empty(), "played once more: none of them twice")
	check(Journey.world_done("letters") and Journey.current_world() == "joined" and Journey.world_unlocked("joined") and str(Journey.recommended().get("id", "")) == "s2_l01" and not Journey.world_unlocked("murakkab") and not Journey.world_unlocked("harakat"), "stage 1 is done: stage 2 opens, nothing after it")
	check(not Journey.next_mission_id("joined").is_empty() and Journey.recommended().has("id"), "and there is always something to play")
	var Certificates := preload("res://scripts/family/certificates.gd")
	SaveManager.set_setting(Certificates.KEY, {str(Certificates.STAGE1): "2026-01-05"})
	Certificates.remember_stage(Certificates.STAGE1)
	check(Certificates.get_date_bn(Certificates.STAGE1) == "৫ জানুয়ারি ২০২৬" and not Certificates.get_finished_stages().has(Certificates.STAGE1), "the certificate keeps its first day")
	# What stands on it: 20 levels with two stars, one with three; three letters known well, 29 met; the feast's stars are not counted.
	var known: Variant = SaveManager.get_setting(Mastery.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	SaveManager.set_setting(Journey.KEY, {"missions": {}})
	Mastery.forget()
	for i in Curriculum.STAGE1.size():
		Journey.complete(Curriculum.STAGE1[i], 3 if i in [0, 21] else 2)
	for day in [0, 1, 4]:                 # (since Batch 03 two right answers are not enough)
		Mastery.day_offset = day
		for id: String in ["01_alif", "02_ba", "29_hamza"]:
			Mastery.record(id, "audio", true, false, "", true, "a%d" % day)
	var card: Control = preload("res://scripts/ui/certificate_card.gd").new()
	card.set("stage", Certificates.STAGE1)
	add_child(card)
	var numbers: Array = range(4).map(func(k: int) -> String: return (card.find_child("Number_%d" % k, true, false).get_child(0) as Label).text)
	check(numbers == ["২৯/২৯", "৩/২৯", "২২/২২", "৪৩/৬৩"], "the certificate counts what is true", str(numbers))
	card.free()
	Mastery.day_offset = 0
	SaveManager.set_setting(Mastery.KEY, known)
	Mastery.forget()
	SaveManager.set_setting(Certificates.KEY, {})
	# A child with 1.21 done before stage 2 was shut, and one that has played in World 2.
	SaveManager.set_setting(Journey.KEY, {"missions": {"s1_l17": {"best": 2, "stars": 2, "plays": 1, "day": 1, "v": 2}}})
	check(Journey.world_unlocked("joined") and Journey.is_unlocked("s1_l22"), "who had 1.21 done keeps World 2, and may go to the feast")
	Journey.complete(Curriculum.mission("s1_l17"), 3)
	check(Journey.world_unlocked("joined"), "also after playing 1.21 again")
	SaveManager.set_setting(Journey.KEY, {"missions": {"s1_l01": {"best": 3, "stars": 3, "plays": 1, "day": 1, "v": 2}, "w2_m01": {"best": 1, "stars": 1, "plays": 1, "day": 1, "v": 2}}})
	check(Journey.world_unlocked("joined"), "who has played in World 2 goes on there")


## Stage 1 is the printed Qaida, pages 3 to 7, and nothing that comes later in the book. The pages are written
## here once more, from the paper, row after row from the right.
const PAPER := {
	"dots": "1b 2a 1a 2b / 1b 2a 3a 1b / 3a 1a 1b 2a / 2a 2b 1a 3a / 1b 2a 3a 2b",
	"letters": "ا ب ت ث ج / ح خ د ذ ر / ز س ش ص ض / ط ظ ع غ ف / ق ك ل م ن / و ه ء ي",
	"tan": ["ا ء", "ب ت ث ح / خ ر ز ط / ظ ف ه ي", "ج د ذ س / ش ص ض ع / غ ق ك ل / م ن و"],
	"six": ["ب ت ث ج / خ ذ ز ش / ض ظ غ ف / ق ن ي", "ا ح د ر / س ص ط ع / ك ل م و / ه ء"],
	"mixed": ["س ت ظ ك ج ي / ع ل ه ا ش د / ء ح ص ذ م غ / و ف ن ب ض ر / خ ط ز ق ث", "ج ص م ع ت ر / ه ث ظ ش ذ غ / ل ط د ف س ء / ض خ ق ب و ز / ح ك ي ن ا"],
}


func _the_book(Page: Script) -> void:
	var on_paper := func(text: String) -> Array: return Array(text.replace("/ ", "").split(" "))
	var in_game := func(ids: Array) -> Array: return ids.filter(func(id: String) -> bool: return not id.is_empty()).map(func(id: String) -> String: return str(ListenManager.get_letter(id)["letter"]))
	check(Page.DOTS == Array(on_paper.call(PAPER["dots"]), TYPE_STRING, "", null), "page 3: the twenty boxes of dots as printed")
	var met: Array[String] = []
	for level: Dictionary in Curriculum.STAGE1:
		for id: String in level["new"]:
			met.append(id)
	check(in_game.call(met) == on_paper.call(PAPER["letters"]), "page 4: the 29 letters in the printed order", str(in_game.call(met)))
	for page: String in ["tan", "six"]:
		for i in (PAPER[page] as Array).size():
			check(in_game.call(Page.TABLES[page][i][2]) == on_paper.call(PAPER[page][i]), "page %s, table %d as printed" % ["5" if page == "tan" else "6", i + 1], str(in_game.call(Page.TABLES[page][i][2])))
	for i in 2:
		check(in_game.call(Page.MIXED[i]) == on_paper.call(PAPER["mixed"][i]), "page 7, table %d as printed" % (i + 1), str(in_game.call(Page.MIXED[i])))
	var steps := {}
	for level: Dictionary in Curriculum.STAGE1:
		for step: String in level["steps"]:
			steps[step] = true
	check(["page_dots", "page_tan", "page_six", "page_find", "page_fill", "page_read", "letters29"].all(func(step: String) -> bool: return steps.has(step)), "every page of the book has its step")
	# What the book tells under its tables ("জানার কথা") and over them is said somewhere in the stage.
	var told := ""
	for step: String in steps:
		var file := str(MissionScreen.ACTIVITIES.get(step, MissionScreen.SCENES.get(step, "")))
		if not file.is_empty():
			told += FileAccess.get_file_as_string(file)
	for fact: String in ["nukta_is", "all_letters", "tan_none", "tan_little", "tan_long", "six_with", "six_bare"]:
		check(told.contains('"%s"' % fact) and VoiceLines.has_audio(fact), "the book's own words are heard: %s" % fact)
	# Every letter is written with the finger at its own level.
	for level: Dictionary in Curriculum.STAGE1:
		var set_: Dictionary = level.get("set", {})
		for id: String in level["new"]:
			check((level["steps"] as Array).any(func(step: String) -> bool: return step.ends_with("_trace") and ((set_.get(step, {}) as Dictionary).get("only", [id]) as Array).has(id)) and preload("res://scripts/learning/activities/sand_trace.gd").STROKES.has(id), "%s is written in %s" % [id, level["id"]])
	# No sign of a vowel, no joined letters and no word in anything that a level of the stage shows.
	var signs := RegEx.create_from_string("[\\x{064B}-\\x{0652}\\x{0670}]|[\\x{0621}-\\x{064A}]{2,}")
	var later: Array[String] = []
	for step: String in steps:
		var path := str(MissionScreen.ACTIVITIES.get(step, MissionScreen.SCENES.get(step, "")))
		if not path.is_empty():
			for one in signs.search_all(FileAccess.get_file_as_string(path)):
				later.append("%s: %s" % [step, one.get_string()])
	check(later.is_empty() and steps.size() > 60, "single letters only: no word, no joined letters, no vowel sign (%d steps)" % steps.size(), str(later))
	check(Curriculum.STAGE1.all(func(level: Dictionary) -> bool: return not JSON.stringify(level.get("set", {})).contains("words")), "no level tells a word")
