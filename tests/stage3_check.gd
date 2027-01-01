extends "res://tests/stage2_check.gd"
## Stage 3, the lost islands: the data against the Qaida (printed page 15, read from the scan), the joining, the sound, the gate, the saves; and every game of every
## level played to its end by a clumsy child.
## godot --headless --path . res://tests/stage3_check.tscn -- --stage3      S3_PART=0/3 plays a third of the games, S3_LEVEL=s3_l02 one level

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const MkCheck = preload("res://scripts/learning/isles/mk_check.gd")
const MkOpen = preload("res://scripts/learning/isles/mk_open.gd")
const MkPick = preload("res://scripts/learning/isles/mk_pick.gd")
const MkLamps = preload("res://scripts/learning/isles/mk_lamps.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const IsleTales = preload("res://scripts/learning/isles/isle_tales.gd")
## The four rows as the names of their letters, written down apart from the game's own text.
const SCAN := {
	15: ["02 01, 05 01, 12 01, 14 01, 16 01, 23 01", "23 02, 20 02, 22 02, 24 02, 27 02, 28 02", "03 05, 06 05, 13 05, 15 05, 17 05, 19 05", "21 08, 22 08, 24 08, 25 08, 27 08, 29 08",
		"04 10, 07 10, 12 10, 14 10, 16 10, 18 10", "20 12, 22 12, 23 12, 24 12, 27 12, 28 12", "02 14, 05 14, 12 14, 14 14, 16 14, 18 14", "20 19, 22 19, 23 19, 24 19, 27 19, 28 19",
		"03 21, 06 21, 13 21, 15 22, 17 22, 19 22", "21 24, 22 24, 24 24, 25 27, 27 27, 29 27"],
	16: ["02 14 23, 02 10 21, 03 28 25, 03 24 10, 04 24 10", "05 02 23, 05 12 10, 06 13 10, 06 16 02, 07 23 21", "12 22 25, 12 24 22, 13 20 18, 13 24 12, 14 23 06", "14 02 10, 15 06 22, 15 28 20, 16 23 02, 16 20 23",
		"17 23 24, 17 24 29, 18 23 21, 18 24 23, 19 12 23", "19 10 21, 20 03 06, 20 15 23, 21 23 24, 21 26 23", "22 12 02, 23 23 27, 23 18 25, 24 16 10, 24 22 10", "25 20 12, 25 17 10, 27 23 22, 28 26 24, 28 12 10"],
	17: ["01 23 23 27, 24 06 24 08, 10 12 26 23, 24 21 28 24", "12 24 28 18, 23 16 28 20, 06 24 28 08, 18 23 28 24", "04 21 23 03, 28 03 23 26, 23 18 23 22, 05 18 23 25", "21 24 28 14, 24 18 28 25, 24 02 10 10, 25 05 26 24",
		"25 18 24 03, 24 06 02 03, 20 05 26 03, 11 28 25 03", "18 21 01 02, 17 23 01 24, 14 01 06 02, 24 06 28 16", "13 08 28 08, 18 11 28 11, 21 08 24 03, 12 28 10 03", "26 05 26 27, 26 18 08 22, 24 26 03 28, 24 18 11 23"],
	18: ["01 06 05 01 10, 12 23 16 01 25, 01 13 05 01 10, 01 24 26 01 23", "21 16 24 28 10, 20 21 10 01 29, 14 23 26 01 03, 12 02 06 01 25", "20 29 03 01 25, 03 09 22 10 03, 24 27 28 24 25, 20 18 08 23 22", "20 03 06 25 01, 03 15 23 28 23, 18 23 28 22 24, 28 26 24 29 09",
		"21 01 29 23 26 25, 28 25 20 18 22 24, 01 12 24 18 28 23, 24 12 03 21 28 24", "28 12 29 23 26 25, 28 20 18 23 26 25, 03 05 18 23 26 25, 03 12 02 21 26 25", "01 02 10 01 27 28 24, 25 05 18 23 27 24 01, 23 23 24 03 21 28 25, 23 23 18 23 24 28 25", "20 03 12 03 05 28 02 26 25, 23 28 12 03 07 23 20 25 22 24"],
}


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	_data()
	_levels()
	_names_stay_whole()
	_all_on_the_leaf()
	_choices()
	_saves()
	Engine.time_scale = 8.0
	await _games_of_all()
	if not OS.has_environment("S3_PART") or OS.get_environment("S3_PART").begins_with("0/"):      # (last: it does the whole stage at once)
		await _the_end()
	print("stage3_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


func _data() -> void:
	for page: int in Murakkab.PAGES:
		for r in (Murakkab.PAGES[page] as Array).size():
			_row(page, r)
	check(ListenManager.get_letter("mk_15_11_1").is_empty() and ListenManager.get_letter("mk_99_1_1").is_empty(), "what is not in the book is nothing")


func _row(page: int, r: int) -> void:
	var ids := Murakkab.row(page, r + 1)
	var scan: PackedStringArray = str(SCAN[page][r]).split(", ")
	check(ids.size() == scan.size(), "page %d, row %d has %d" % [page, r + 1, scan.size()])
	for i in ids.size():
		var letters := Murakkab.letters(ids[i])
		var short := " ".join(letters.map(func(l: String) -> String: return l.left(2)))
		check(short == scan[i], "%s is %s in the book, not %s" % [ids[i], scan[i], short])
		var entry: Dictionary = ListenManager.get_letter(ids[i])
		check(str(entry.get("letter", "")) == Murakkab.text(ids[i]) and not str(entry.get("bangla", "")).is_empty(), "%s is known as an item" % ids[i])
		var shapes: Array[String] = []         # (after one of the six that do not join to the left a letter begins anew; a hamza alone holds nobody)
		var written := Murakkab.text(ids[i])
		for k in written.length():
			var from_right := k > 0 and not "ادذرزوءأؤىة".contains(written[k - 1]) and written[k] != "ء"
			var to_left := k < written.length() - 1 and not "ادذرزوءأؤىة".contains(written[k]) and written[k + 1] != "ء"
			shapes.append("medial" if from_right and to_left else "final" if from_right else "initial" if to_left else "isolated")
		for k in letters.size():
			check(Murakkab.sign_of(letters[k]) == written[k], "%s: letter %d is seen as it is written" % [ids[i], k])
		check(Murakkab.forms(ids[i]) == shapes, "%s has the shapes %s, not %s" % [ids[i], shapes, Murakkab.forms(ids[i])])
		var sound := ListenManager.letter_stream(ids[i])
		var long := 0.0
		for l in letters:
			long += ListenManager.letter_stream(l).get_length()
		check(sound != null and absf(sound.get_length() - long) < 0.05, "%s sounds as its letters' names one after the other" % ids[i])
		check(Mastery.world_of(ids[i]) == Curriculum.WORLD_MURAKKAB, "%s belongs to stage 3" % ids[i])
		var word: Control = MkWord.new().setup(ids[i], Vector2(500, 300))
		add_child(word)
		var spans: Array = word.get("_spans")
		check(spans.size() == letters.size(), "%s: every letter has its piece" % ids[i])
		for k in spans.size():
			check(spans[k].y > spans[k].x + 1.0 and (k == 0 or spans[k - 1].x >= spans[k].y - 1.6), "%s: letter %d has room, left of the one before" % [ids[i], k])
		for apart: float in [0.0, 1.0]:
			word.call("set_apart", apart)
			for k in letters.size():
				check(word.call("letter_at", word.call("middle_of", k)) == k, "%s, %s: a finger on letter %d finds it" % [ids[i], apart, k])
		word.free()


## The rows of the book a level teaches (the numbers of the plan).
static func rows_of(level: int) -> Array:
	if level <= 6:
		return [[15, level]]
	if level <= 8:
		return [[15, 2 * level - 7], [15, 2 * level - 6]]
	if level <= 12:
		return [[16, 2 * level - 17], [16, 2 * level - 16]]
	if level > 28:                          # (the last island: nothing new)
		return []
	return [[17, level - 12]] if level <= 20 else [[18, level - 20]]


func _levels() -> void:
	check(Curriculum.stage3_on(), "run with -- --stage3")
	check(Curriculum.MISSION_WORLDS.find(Curriculum.WORLD_MURAKKAB) < 0, "children do not see it yet")
	var said := {}
	for row: Array in VoiceLines.all_lines():
		said[row[0]] = true
	for n in Curriculum.STAGE3.size():
		var entry: Dictionary = Curriculum.STAGE3[n]
		check(entry["id"] == IslePlan.level_id(n + 1), "level %d stands at its place" % (n + 1))
		var taught: Array = []
		for one: Array in rows_of(n + 1):
			taught.append_array(Murakkab.row(one[0], one[1]))
		check(entry["new"] == taught, "%s teaches its rows, all of them, in their order" % entry["id"])
		check((entry["steps"][-1] == "celebrate" or n == 31 and entry["steps"].slice(-3) == ["celebrate", "isle_done", "isle_end"]) and (entry["steps"].has("mk_check") or n >= 28), "%s has its check and its end" % entry["id"])
		check(said.has("%s_intro" % entry["id"]) and said.has("%s_done" % entry["id"]), "%s has its words" % entry["id"])
		for step: String in entry["steps"]:
			var path := str(MissionScreen.ACTIVITIES.get(step, MissionScreen.SCENES.get(step, "")))
			check(step in ["run", "celebrate"] or not path.is_empty() and (load(path) as GDScript).can_instantiate(), "%s: %s can be made" % [entry["id"], step])
			var told: Dictionary = (entry["set"] as Dictionary).get(step, {})
			if told.has("tale"):
				check(IsleTales.TALES.has(told["tale"]), "the tale %s is written" % told["tale"])
	for tale: String in IsleTales.TALES:
		for beat: Dictionary in IsleTales.TALES[tale]["beats"]:
			for key: String in ["doel", "says"]:
				check(not beat.has(key) or said.has(beat[key]), "%s: the line %s is written" % [tale, beat.get(key, "")])


## A name of Allah is never taken apart, whatever a game asks of it.
func _names_stay_whole() -> void:
	var MkWord: GDScript = load("res://scripts/learning/isles/mk_word.gd")
	for id: String in MkWord.get_script_constant_map()["WHOLE"]:
		var node: Control = MkWord.new().setup(id, Vector2(600, 260), 200.0)
		node.call("set_apart", 1.0)
		check(float(node.get("k")) == 0.0, "%s stays whole" % id)
		node.free()
	var other: Control = MkWord.new().setup("mk_15_2_1", Vector2(600, 260), 200.0)
	other.call("set_apart", 1.0)
	check(float(other.get("k")) == 1.0, "another one comes apart")
	other.free()
	var game := Control.new()              # (nor are they put together out of single letters)
	game.set_script(load("res://scripts/learning/isles/mk_make.gd"))
	game.set("items", ["mk_17_2_1", "mk_17_1_4"])
	game.set("mission_mode", true)
	add_child(game)
	for one: Array in [["mk_17_2_1", 0], ["mk_17_1_4", 4]]:
		game.set("_current", {"correct": one[0]})
		game.set("_round", 1)
		game.call("_start_round", {"correct": one[0]})
		check((game.get("_slots") as Array).size() == one[1], "%s is made in %d places" % one)
	game.queue_free()


## Nothing shines before it is answered: neither in the writing one is asked about nor on the leaves to choose from.
var _looked := 0
var _told := {}


func _before_answer(game: Control, what: String) -> void:
	if game.get("_round_locked"):          # (answered: now one turns the tap or lets the water run)
		return
	var words: Array = []
	var known := 0                         # (the lamps: letters already found may shine)
	if game is MkCheck:
		words = (game.get("board") as Control).find_children("*", "Control", true, false).filter(func(one: Node) -> bool: return one is MkWord)
	elif game is MkOpen and not (game.get("_tiles") as Array).is_empty() or game is MkLamps:
		words = [game.get("_word")]
		known = int(game.get("_next")) if game is MkLamps else 0
	elif game is MkPick:
		words = (game.get("_things") as Array).filter(func(one: Variant) -> bool: return is_instance_valid(one) and (one as Node).has_node("Word")).map(func(one: Node) -> Node: return one.get_node("Word"))
	for word: Variant in words:
		if not is_instance_valid(word) or (word as Node).is_queued_for_deletion():
			continue
		_looked += 1
		for i in range(known, (word.get("_hue") as Array).size()):
			if word.get("_hue")[i] == MkWord.SHINE and not _told.has(what):
				_told[what] = true
				check(false, "%s: letter %d of %s shines before the answer" % [what, i, word.get("item")])


## Every murakkab of the stage lies whole on its leaf, joined and apart, and its letters keep off each other.
func _all_on_the_leaf() -> void:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	for entry: Dictionary in Curriculum.STAGE3:
		for id: String in entry["new"]:
			var n := Murakkab.letters(id).size()
			var word: Control = MkWord.new().setup(id, Vector2(480, 250), 260.0)      # (as MkOpen shows it: on a leaf of 900 x 400)
			word.set("gap", minf(330.0, (780.0 if n < 6 else 920.0) / n))
			var ink := LessonCard.ink_of(font, Murakkab.text(id), int(word.get("big")))
			check(ink.size.x <= 482.0 and ink.size.y <= 252.0, "%s fits on its leaf (%s)" % [id, ink.size])
			word.call("set_apart", 1.0)
			if float(word.get("k")) == 1.0:
				var last := INF
				for i in n:
					var alone := (word.get("_alone") as Array)[i] as Label
					var own := LessonCard.ink_of(font, alone.text, int(word.get("big")))
					var box := Rect2(alone.position + own.position * alone.scale.x, own.size * alone.scale.x)
					check(box.position.x > (-210.0 if n < 6 else -260.0) and box.end.x < (690.0 if n < 6 else 740.0) and box.position.y > -75.0 and box.end.y < 325.0, "%s, letter %d stays on the leaf (%s)" % [id, i, box])
					check(box.end.x < last, "%s, letter %d stands left of the one before" % [id, i])
					last = box.position.x
			word.free()


## What the last island chooses (Revision), and the light of the mirrors.
func _choices() -> void:
	var Revision: GDScript = load("res://scripts/learning/isles/revision.gd")
	var got: Array = Revision.call("pick", 14)
	var once := {}
	for id: String in got:
		once[id] = true
	check(got.size() == 14 and once.size() == 14, "fourteen for the key, none of them twice")
	for _i in 60:                          # (it is drawn by lot: it must never come out short)
		if (Revision.call("exam") as Array).size() != 20:
			check(false, "the last library always finds its twenty")
			break
	var twenty: Array = Revision.call("exam")
	once.clear()
	for id: String in twenty:
		once[id] = true
	var long: Array = twenty.map(func(id: String) -> int: return Murakkab.letters(id).size())
	check(twenty.size() == 20 and once.size() == 20, "twenty for the last library, none of them twice")
	check(long.has(2) and long.has(3) and long.has(4) and long.has(5) and long.max() >= 9, "short ones and long ones are among them")
	check(twenty.has("mk_15_1_6") and twenty.any(func(id: String) -> bool: return Murakkab.letters(id).has("03_ta@round")), "lam-alif and the round ta too")
	var Mirrors: GDScript = load("res://scripts/learning/isles/mk_mirrors.gd")
	var right: float = Mirrors.call("turn_for", Vector2(0, 0), Vector2(4, 0), Vector2(4, -4))
	check((Mirrors.call("path_of", Vector2(0, 0), Vector2(1, 0), [[Vector2(4, 0), right]], Vector2(4, -4)) as Array)[-1] == Vector2(4, -4), "a mirror that stands right throws the light on the crystal")
	check((Mirrors.call("path_of", Vector2(0, 0), Vector2(1, 0), [[Vector2(4, 0), right + PI * 0.25]], Vector2(4, -4)) as Array)[-1] != Vector2(4, -4), "one that stands askew does not")


func _saves() -> void:
	var first: Dictionary = Curriculum.STAGE3[0]
	check(Journey.is_unlocked("s3_l01") and not Journey.is_unlocked("s3_l02"), "only the first level is open at the start")
	Journey.complete(first, 1)
	check(not Journey.is_unlocked("s3_l02"), "one star does not open the next")
	var won := Journey.complete(first, 3)
	check(Journey.is_unlocked("s3_l02") and won.has("c_s3_l01"), "passed: the next one opens, the badge comes")
	check(not Journey.complete(first, 3).has("c_s3_l01"), "played again: no second badge")
	check(IslePlan.win_part(1) and not IslePlan.win_part(1) and IslePlan.parts() == [1], "a part of the bridge is won once")
	SaveManager.set_setting(IslePlan.PARTS_KEY, [])


## The end of the stage: what is won, what is counted, what is kept when somebody is called away (the owner's list of 2026-12-29: 7/8 parts were shown at the end).
func _the_end() -> void:
	var Session: GDScript = preload("res://scripts/learning/mission_session.gd")
	var Done: GDScript = load("res://scripts/learning/isles/isle_done.gd")
	var all := {}
	for entry: Dictionary in Curriculum.STAGE3:
		for id: String in entry["new"]:
			check(not all.has(id), "%s is new only once" % id)
			all[id] = true
	check(all.size() == 162 and Murakkab.all().size() == 162 and Murakkab.all().all(func(id: String) -> bool: return all.has(id)), "all 162 murakkab are taught, each in one level")
	for island: int in IslePlan.PART_LEVELS:
		var level: Dictionary = Curriculum.STAGE3[int(IslePlan.PART_LEVELS[island]) - 1]
		check(level["steps"].has("isle_part") and int(level["set"]["isle_part"]["island"]) == island, "the part of island %d comes at the end of %s" % [island, level["id"]])
	# nothing done yet: nothing is counted
	Session.active = {}
	SaveManager.set_setting(IslePlan.PARTS_KEY, [])
	var before: Array = Done.call("progress")
	check(int(before[3]) == 0 and int(before[1]) < 32, "at the start no part is counted (%s)" % [before])
	# 3.30 is played: whoever goes on with the arrow at once has the star key all the same
	var key_level: Dictionary = Curriculum.STAGE3[29]
	Session.call("start", key_level, [] as Array[String])
	var scene := Control.new()
	scene.set_script(load("res://scripts/learning/isles/isle_part.gd"))
	scene.set("island", 8)
	add_child(scene)
	await get_tree().process_frame
	check(IslePlan.parts() == [8], "the key is kept as soon as its scene begins (%s)" % [IslePlan.parts()])
	scene.queue_free()
	await get_tree().process_frame
	# an older save has lost it: the level that is passed gives it back, but not while that level is being played
	SaveManager.set_setting(IslePlan.PARTS_KEY, [])
	Journey.complete(key_level, 3)
	check(IslePlan.parts() == [], "while 3.30 is played its part is not yet there")
	Session.active = {}
	check(IslePlan.parts() == [8], "a passed level has given its part")
	# all of it, then once more
	for entry: Dictionary in Curriculum.STAGE3:
		Journey.complete(entry, 3)
		for id: String in entry["new"]:
			Mastery.record(id, "audio", true)
	var full: Array = Done.call("progress")
	check(full == [96, 32, 8, 8, 162], "everything done: 96 stars, 32 levels, 8 islands, 8 parts, 162 murakkab (%s)" % [full])
	Journey.complete(Curriculum.STAGE3[31], 1)
	check(Done.call("progress") == full, "done once more, and worse: nothing gets less")
	# 3.32 is saved before its first film begins, and who is called away goes on there
	check(MissionScreen.SAVE_FIRST.has("isle_open_b") and MissionScreen.SAVE_FIRST.has("isle_finale"), "saved before the films of the end")
	var steps: Array = Curriculum.STAGE3[31]["steps"]
	check(steps.find("isle_open_b") == steps.find("mk_install") + 1, "right after the child's last work")
	Journey.keep_place("s3_l32", "isle_living", {"saved": {"stars": 3}})
	check(str(Journey.place("s3_l32").get("step", "")) == "isle_living" and (Journey.place("s3_l32")["results"] as Dictionary).has("saved"), "the place in the film is kept")
	Journey.forget_place("s3_l32")
	# the stars come before the last pages: whoever leaves at the stars finds the last pages next time, and after them the level is over
	for from: Array in [["celebrate", {"saved": {"stars": 3, "before": {"was_passed": false, "best_before": 0}, "won": []}}], ["celebrate", {"check": {"rounds": 5, "mistakes": 0}}]]:
		var level: Dictionary = Curriculum.STAGE3[31].duplicate(true)
		Session.call("clear")
		Journey.keep_place("s3_l32", from[0], from[1])
		var told := [0]
		var screen := Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", level)
		screen.connect("next_requested", func() -> void: told[0] += 1)
		add_child(screen)
		await get_tree().create_timer(0.6).timeout
		check(str(Journey.place("s3_l32").get("step", "")) == "isle_done", "left at the stars, 3.32 goes on with the last pages (%s)" % [Journey.place("s3_l32").get("step", "")])
		(screen.find_child("Next", true, false) as Button).pressed.emit()
		await get_tree().process_frame
		check(Session.step == "isle_done", "after the stars comes the page of what was done (%s)" % Session.step)
		ListenManager.speech.set("_finger_at", ListenManager.speech.now())      # (a finger pressed it: nobody waits for the last word)
		(screen.get("_activity") as Control).call("_go_on")
		await get_tree().process_frame
		check(Session.step == "isle_end" and told[0] == 0, "then the page nobody has seen (%s)" % Session.step)
		(screen.get("_activity") as Control).emit_signal("finished")
		await get_tree().process_frame
		check(told[0] == 1 and Journey.place("s3_l32").is_empty(), "then the level is over, and played again it begins at its beginning")
		screen.queue_free()
		await get_tree().process_frame
	Session.call("clear")
	# what the end tells: every word is there to be recorded, and the films stay short
	var Tales: Dictionary = load("res://scripts/learning/isles/isle_tales.gd").TALES
	var Lines: GDScript = load("res://scripts/learning/voice_lines.gd")
	var seconds := 14.0                      # (the islands rising out of the book)
	for id: String in ["c32_all", "c32_key", "c32_jazari", "c32_friends", "c32_next"]:
		for beat: Dictionary in (Tales[id].get("first", []) as Array) + (Tales[id]["beats"] as Array):
			seconds += float(beat["t"])
			for key: String in ["doel", "says"]:
				if beat.has(key):
					check(not str(Lines.call("text", beat[key])).is_empty() and Lines.call("text", beat[key]) != beat[key], "%s: the words %s stand in the list" % [id, beat[key]])
	check(seconds <= 135.0, "all films of 3.32 together stay short (%.0f s)" % seconds)
	for k in range(1, 8):
		check(not str(Lines.call("text", "c32_isle%d" % k)).is_empty() and Lines.call("text", "c32_isle%d" % k) != "c32_isle%d" % k, "island %d of the living book has its words" % k)
	# the finger turns the star key itself, a quarter with every touch, and then the book opens
	var turning := Control.new()
	turning.set_script(load("res://scripts/learning/isles/isle_finale.gd"))
	turning.set("tale", "c32_key")
	add_child(turning)
	var waited := 0.0
	while not is_instance_valid(turning.get("_handle")) and waited < 40.0:
		await get_tree().create_timer(0.25).timeout
		waited += 0.25 * int(not Lines.call("is_playing"))      # (a recording is heard in real time, however fast the clock of the test runs)
	check(is_instance_valid(turning.get("_handle")), "the key waits for the finger (%.1f s)" % waited)
	for k in 4:
		var on: Vector2 = (turning.get("_root") as Control).get_global_transform() * (turning.call("touch_here") as Vector2)
		_press(on, true)
		_press(on, false)
		await get_tree().process_frame
	check(int(turning.get("_turned")) == 4, "four touches on the key turn it round (%s)" % turning.get("_turned"))
	turning.queue_free()
	await get_tree().process_frame
	# the sail of 3.18 goes along: the boat of 3.19, the mill of 3.20
	var Sails: GDScript = load("res://scripts/learning/isles/sails_isle.gd")
	for kind: String in ["waves", "stripes", "sun"]:
		Sails.call("choose", kind)
		SaveManager.save_now()
		check(str(SaveManager.get_setting("stage3_sail", "")) == kind and Sails.call("design") == kind, "the sail with %s is kept" % kind)
	SaveManager.set_setting("stage3_sail", "nothing")
	check(Sails.call("design") == "sun", "a spoiled save still has a sail")
	# the seven memories of 3.29
	var Memories: GDScript = load("res://scripts/learning/isles/mk_memories.gd")
	SaveManager.set_setting("stage3_memories", [3, 1.0, 5])
	check(Memories.call("kept") == [3, 1, 5], "memories that shine are kept")
	check((Memories.get_script_constant_map()["GAMES"] as Array).size() == 7, "seven memories, each with its game")
	# a medallion that shines, touched on the wall, must not come to lie over the middle of one that waits
	for waits: int in [5, 6]:
		SaveManager.set_setting("stage3_memories", range(1, 8).filter(func(n: int) -> bool: return n != waits))
		var wall := Control.new()
		wall.set_script(Memories)
		wall.set("pool_override", [] as Array[String])
		wall.set("mission_mode", true)
		add_child(wall)
		await get_tree().create_timer(1.2).timeout
		var medals: Array = wall.get("_medals")
		for medal: Control in medals.duplicate():
			if int(medal.get_meta("k")) + 1 != waits:
				_act(wall, ["tap", medal.call("middle"), Vector2.ZERO])
				await get_tree().process_frame
		_act(wall, wall.call("right_move"))
		check(int(wall.get("_at")) == waits - 1, "after touches on all that shine, memory %d is still opened by its middle (%s)" % [waits, wall.get("_at")])
		wall.queue_free()
		await get_tree().process_frame
	SaveManager.set_setting("stage3_memories", [])
	SaveManager.set_setting(IslePlan.PARTS_KEY, [])


func _games_of_all() -> void:
	var just := OS.get_environment("S3_LEVEL")
	var part := OS.get_environment("S3_PART").split("/") if OS.has_environment("S3_PART") else PackedStringArray(["0", "1"])
	var k := 0
	for entry in Curriculum.STAGE3:
		if not just.is_empty() and entry["id"] != just or OS.has_environment("S3_TO") and int(str(entry["id"]).right(2)) > int(OS.get_environment("S3_TO")) or OS.has_environment("S3_FROM") and int(str(entry["id"]).right(2)) < int(OS.get_environment("S3_FROM")):
			continue
		for step: String in entry["steps"]:
			if MissionScreen.ACTIVITIES.has(step) and OS.get_environment("S3_STEP") in ["", step]:
				k += 1
				if k % int(part[1]) == int(part[0]):
					preload("res://scripts/learning/mission_session.gd").active = entry
					_patience = 2400 if step == "mk_memories" else 900      # (seven games in one)
					await _clumsy(entry, step)
	check(_looked > 0 or _games < 12, "questions were looked at before they were answered")
	print("%d writings looked at before the answer" % _looked)
	print("the clumsy child made %d mistakes in %d games" % [_wrong, _games])
