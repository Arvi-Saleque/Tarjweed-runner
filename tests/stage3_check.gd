extends "res://tests/stage2_check.gd"
## Stage 3, the lost islands: the data against the Qaida (printed page 15, read from the scan), the joining, the sound, the gate, the saves; and every game of every
## level played to its end by a clumsy child.
## godot --headless --path . res://tests/stage3_check.tscn -- --stage3      S3_PART=0/3 plays a third of the games, S3_LEVEL=s3_l02 one level

const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const MkWord = preload("res://scripts/learning/isles/mk_word.gd")
const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const IsleTales = preload("res://scripts/learning/isles/isle_tales.gd")
## The four rows as the names of their letters, written down apart from the game's own text.
const SCAN := [["02 01", "05 01", "12 01", "14 01", "16 01", "23 01"], ["23 02", "20 02", "22 02", "24 02", "27 02", "28 02"], ["03 05", "06 05", "13 05", "15 05", "17 05", "19 05"], ["21 08", "22 08", "24 08", "25 08", "27 08", "29 08"]]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	_data()
	_levels()
	_saves()
	Engine.time_scale = 8.0
	await _games_of_all()
	print("stage3_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


func _data() -> void:
	for r in SCAN.size():
		var ids := Murakkab.row(15, r + 1)
		check(ids.size() == 6, "row %d has six" % (r + 1))
		for i in ids.size():
			var letters := Murakkab.letters(ids[i])
			var short := " ".join(letters.map(func(l: String) -> String: return l.left(2)))
			check(short == SCAN[r][i], "%s is %s in the book, not %s" % [ids[i], SCAN[r][i], short])
			var entry: Dictionary = ListenManager.get_letter(ids[i])
			check(str(entry.get("letter", "")) == Murakkab.text(ids[i]) and not str(entry.get("bangla", "")).is_empty(), "%s is known as an item" % ids[i])
			check(Murakkab.forms(ids[i]) == (["initial", "final"] as Array[String]), "%s joins: start and end" % ids[i])
			var sound := ListenManager.letter_stream(ids[i])
			var long := 0.0
			for l in letters:
				long += ListenManager.letter_stream(l).get_length()
			check(sound != null and absf(sound.get_length() - long) < 0.05, "%s sounds as its letters' names one after the other" % ids[i])
			check(Mastery.world_of(ids[i]) == Curriculum.WORLD_MURAKKAB, "%s belongs to stage 3" % ids[i])
			var word: Control = MkWord.new().setup(ids[i], Vector2(500, 300))
			add_child(word)
			var spans: Array = word.get("_spans")
			check(spans[0].x >= spans[1].y - 0.6 and spans[0].y > spans[0].x and spans[1].y > spans[1].x, "%s: the first letter lies at the right, both have room" % ids[i])
			for k in 2:
				check(word.call("letter_at", word.call("middle_of", k)) == k, "%s: a finger on letter %d finds it" % [ids[i], k])
			word.call("set_apart", 1.0)
			for k in 2:
				check(word.call("letter_at", word.call("middle_of", k)) == k, "%s, apart: a finger on letter %d finds it" % [ids[i], k])
			word.free()
	check(ListenManager.get_letter("mk_15_9_1").is_empty() and ListenManager.get_letter("mk_99_1_1").is_empty(), "what is not in the book is nothing")


func _levels() -> void:
	check(Curriculum.stage3_on(), "run with -- --stage3")
	check(Curriculum.MISSION_WORLDS.find(Curriculum.WORLD_MURAKKAB) < 0, "children do not see it yet")
	var said := {}
	for row: Array in VoiceLines.all_lines():
		said[row[0]] = true
	for n in Curriculum.STAGE3.size():
		var entry: Dictionary = Curriculum.STAGE3[n]
		check(entry["id"] == IslePlan.level_id(n + 1), "level %d stands at its place" % (n + 1))
		check(entry["new"] == Murakkab.row(15, n + 1), "%s teaches row %d, all of it, in its order" % [entry["id"], n + 1])
		check(entry["steps"][-1] == "celebrate" and entry["steps"].has("mk_check"), "%s has its check and its end" % entry["id"])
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
					await _clumsy(entry, step)
	print("the clumsy child made %d mistakes in %d games" % [_wrong, _games])
