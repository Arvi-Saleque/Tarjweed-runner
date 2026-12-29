extends Node
## Batch 06: saves that were really written by the older versions of the game (tests/old_saves: before Batch 01, after Batch 01 .. 05; how: make_save.gd.txt, run in a copy of that version) are read by the game of
## today. No star, no answer, no certificate may be lost, and everything new has to work on them. Then a field of each is spoiled in turn: the others stay.
## godot --headless --path . res://tests/old_saves.tscn

const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Facts = preload("res://scripts/learning/parent_facts.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
var _passed := 0
var _failed := 0


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _tries() -> Vector2i:
	var out := Vector2i.ZERO
	for id: String in Mastery.all_records():
		var r: Dictionary = Mastery.all_records()[id]
		out += Vector2i(int(r.get("ar", 0)) + int(r.get("aw", 0)) + int(r.get("vr", 0)) + int(r.get("vw", 0)), int(r.get("aw", 0)) + int(r.get("vw", 0)))
	return out


func _read(text: String) -> void:
	FileAccess.open("user://save_data.json", FileAccess.WRITE).store_string(text)
	SaveManager.call("_load_from_disk")
	Mastery.day_offset = 0
	Mastery.reload()


func _ready() -> void:
	var files := Array(DirAccess.get_files_at("res://tests/old_saves")).filter(func(f: String) -> bool: return f.ends_with(".json") and not f.ends_with(".facts.json"))
	check(files.size() == 6, "six old saves", files)
	for file: String in files:
		var text := FileAccess.get_file_as_string("res://tests/old_saves/" + file)
		var want: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/old_saves/" + file.replace(".json", ".facts.json")))
		_read(text)
		check(Journey.total_stars() == int(want["stars"]) and Journey.done_count() == int(want["done"]), "%s: every star is there" % file, [Journey.total_stars(), Journey.done_count()])
		check(_tries() == Vector2i(int(want["tries"]), int(want["wrong"])), "%s: every answer is there" % file, _tries())
		check(Journey.current_world() == "murakkab" and Journey.recommended()["id"] == "s3_l13" and Journey.place("s3_l13").get("step", "") == "mk_lock", "%s: the child goes on in 3.13, where it was" % file, Journey.recommended()["id"])
		check(HeroProfile.get_hero_name() == "আয়েশা" and PlayTime.get_limit_minutes() == 20, "%s: name and minutes are kept" % file)
		check(not Certificates.get_date_bn(Certificates.STAGE1).is_empty(), "%s: the certificate keeps its day" % file)
		check(AgePreset.AGES.has(AgePreset.shown_age()), "%s: the age chosen then has a place among the three of today" % file, AgePreset.shown_age())
		# today's pages and games work on it
		var facts := Facts.today()
		check(facts["stage"] == 3 and facts["level"] == 13, "%s: the page of the grown-ups knows where it is" % file, [facts["stage"], facts["level"]])
		var steps := Facts.steps_of(Report.items_of("murakkab"))
		check(int(steps[""]) < 162 and steps.values().reduce(func(a: int, b: int) -> int: return a + b, 0) == 162, "%s: the murakkab stand on their steps" % file, steps)
		check(Facts.attention().size() <= 4 and Facts.together().size() >= 3 and Facts.week()["rows"].size() == 7, "%s: care, together, week" % file)
		var entry := Daily.open()
		check(not entry.is_empty() and (entry["steps"] as Array).size() >= 2, "%s: a little adventure comes of it" % file)
		# played on, saved, read again: nothing twice, nothing lost
		var before := _tries().x
		Mastery.record("02_ba", "audio", true)
		Journey.complete(Curriculum.mission("s3_l13"), 3)
		SaveManager.save_now()
		SaveManager.call("_load_from_disk")
		Mastery.reload()
		check(_tries().x == before + 1 and Journey.total_stars() == int(want["stars"]) + 3, "%s: played on and opened again" % file, [_tries().x - before, Journey.total_stars()])
		check((Mastery.get_record("02_ba")["days"] as Array).count(Mastery.today()) <= 1, "%s: today counts once" % file, Mastery.get_record("02_ba")["days"])
		# one field after the other spoiled
		var data: Dictionary = JSON.parse_string(text)
		for key: String in (data["settings"] as Dictionary).keys():
			for rubbish: Variant in ["rubbish", 7, [1, 2], null, {"x": "y"}]:
				var bad: Dictionary = data.duplicate(true)
				bad["settings"][key] = rubbish
				_read(JSON.stringify(bad))
				Facts.today()
				Facts.attention()
				Daily.build()
				var stars_ok := key == "learning_journey" or Journey.total_stars() == int(want["stars"])
				var tries_ok := key == "learning_mastery" or _tries().x == int(want["tries"])
				check(stars_ok and tries_ok, "%s: %s is spoiled (%s), the others stay" % [file, key, rubbish], [Journey.total_stars(), _tries()])
	Past.fresh()
	print("old_saves: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))
