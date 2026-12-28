extends "res://tests/stage2_check.gd"
## Stage 3, the lost islands: the data against the Qaida (printed page 15, read from the scan), the joining, the sound, the gate, the saves; and every game of every
## level played to its end by a clumsy child.
## godot --headless --path . res://tests/stage3_check.tscn -- --stage3      S3_PART=0/3 plays a third of the games, S3_LEVEL=s3_l02 one level

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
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
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	_data()
	_levels()
	_names_stay_whole()
	_choices()
	_saves()
	Engine.time_scale = 8.0
	await _games_of_all()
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
		check(entry["steps"][-1] == "celebrate" and (entry["steps"].has("mk_check") or n >= 28), "%s has its check and its end" % entry["id"])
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


func _games_of_all() -> void:
	var just := OS.get_environment("S3_LEVEL")
	var part := OS.get_environment("S3_PART").split("/") if OS.has_environment("S3_PART") else PackedStringArray(["0", "1"])
	var k := 0
	for entry in Curriculum.STAGE3:
		if not just.is_empty() and entry["id"] != just:
			continue
		for step: String in entry["steps"]:
			if MissionScreen.ACTIVITIES.has(step):
				k += 1
				if k % int(part[1]) == int(part[0]):
					preload("res://scripts/learning/mission_session.gd").active = entry
					_patience = 2400 if step == "mk_memories" else 900      # (seven games in one)
					await _clumsy(entry, step)
	print("the clumsy child made %d mistakes in %d games" % [_wrong, _games])
