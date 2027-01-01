extends Node
## Batch 05: the save. Which keys there are and whose they are, wiping and bringing back, broken files and broken fields, old saves, a child that has done everything. Every run has a user folder of its own;
## a real save is never touched. SAVE_CSV=<file>: the list of the keys.
## godot --headless --path . res://tests/save_check.tscn

const Past = preload("res://tests/learn_past.gd")
const Store = preload("res://scripts/settings/progress_store.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const Support = preload("res://scripts/learning/support.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
var _passed := 0
var _failed := 0


func check(ok: bool, what: String, got: Variant = "") -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what, " got ", got)


func _ready() -> void:
	_keys()
	_wipe()
	_files()
	_broken_fields()
	_everything_done()
	Past.fresh()
	print("save_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _scripts(dir: String = "res://scripts") -> Array[String]:
	var out: Array[String] = []
	for sub in DirAccess.get_directories_at(dir):
		out.append_array(_scripts(dir.path_join(sub)))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".gd"):
			out.append(dir.path_join(file))
	return out


## Every key that any script gives to SaveManager stands in exactly one list.
func _keys() -> void:
	var call_ := RegEx.create_from_string("(?:get|set|clear)_setting\\((?:([A-Za-z]+)\\.)?(\"([^\"]+)\"|([A-Z][A-Z0-9_]*))")
	var found := {}
	for path in _scripts():
		if path.ends_with("save_manager.gd") or path.ends_with("progress_store.gd"):
			continue
		var text := FileAccess.get_file_as_string(path)
		for hit in call_.search_all(text):
			var key := hit.get_string(3)
			if key.is_empty():
				var consts: Dictionary = (load(path) as GDScript).get_script_constant_map()
				var from: Dictionary = consts
				if not hit.get_string(1).is_empty() and consts.get(hit.get_string(1)) is GDScript:
					from = (consts[hit.get_string(1)] as GDScript).get_script_constant_map()
				if not from.has(hit.get_string(4)):
					var base := (load(path) as GDScript).get_base_script()
					while base and not from.has(hit.get_string(4)):
						from = base.get_script_constant_map()
						base = base.get_base_script()
				key = str(from.get(hit.get_string(4), ""))
			if key.is_empty() or hit.get_string().begins_with("get_setting(\"") and path.ends_with("my_qaida.gd"):      # (My Qaida keeps small things of its own inside one key)
				continue
			if path.ends_with("my_qaida.gd") and key != "my_qaida":
				continue
			if not found.has(key):
				found[key] = []
			if not (found[key] as Array).has(path.get_file()):
				(found[key] as Array).append(path.get_file())
	var rows: Array[String] = ["key,belongs to,wiped with learning only,wiped with the whole adventure,used by"]
	for key: String in found:
		var later := preload("res://scripts/learning/stage_book.gd").LATER.filter(func(path: String) -> bool: return (load(path).new().save_keys() as Dictionary).has(key)).size()      # (a stage that is still shut brings its keys along)
		var many := later + int(Store.LEARNING.has(key)) + int(Store.ADVENTURE.has(key)) + int(Store.GLOBAL.has(key) or Store.GLOBAL_BEGINS.any(func(b: String) -> bool: return key.begins_with(b)))
		if key.contains("%s"):
			many = 1
		check(many == 1, "the key %s stands in one list (%s)" % [key, ", ".join(found[key])], many)
	var all: Array = Store.LEARNING + Store.ADVENTURE + Store.GLOBAL
	all.sort()
	for key: String in all:
		var whose := "learning" if Store.LEARNING.has(key) else ("adventure" if Store.ADVENTURE.has(key) else "phone and grown-ups")
		rows.append("%s,%s,%s,%s,%s" % [key, whose, "yes" if Store.LEARNING.has(key) else ("its letter counts only" if key == "letters_progress" else "no"), "no" if Store.GLOBAL.has(key) else "yes", " ".join(found.get(key, ["(by a name put together)"]))])
	check(found.size() > 45, "the scripts were really read", found.size())
	if OS.has_environment("SAVE_CSV"):
		FileAccess.open(OS.get_environment("SAVE_CSV"), FileAccess.WRITE).store_string("\n".join(rows) + "\n")


func _fill_child(name_: String) -> void:
	Past.fresh()
	seed(hash(name_))
	Past.give([22, 24, 32], 0.8, [5, 2])
	for key in Store.keys():
		if SaveManager.get_setting(key, null) == null:
			SaveManager.set_setting(key, {"of": name_})
	for key in Store.GLOBAL:
		if SaveManager.get_setting(key, null) == null:
			SaveManager.set_setting(key, "kept")
	Daily.open("letters")


func _wipe() -> void:
	_fill_child("Amina")
	var stars := Journey.total_stars()
	var globals := {}
	for key in Store.GLOBAL:
		globals[key] = SaveManager.get_setting(key)
	var full := JSON.stringify(SaveManager.get_setting("learning_mastery"))
	# only what was learned
	check(Store.wipe_learning(), "what was learned is wiped")
	for key in Store.LEARNING:
		check(SaveManager.get_setting(key, null) == null or key == "learning_mastery", "%s is gone" % key)
	check(Mastery.all_records().is_empty() and Mastery.attempts("02_ba") == 0 and Daily.met("murakkab").is_empty(), "nothing is known of any letter, and it does not come back from the old counts")
	check(Journey.total_stars() == stars and SaveManager.get_setting("stage3_sail") == {"of": "Amina"} and Journey.is_passed("s3_l32"), "levels, stars and what was made stay")
	Mastery.record("02_ba", "audio", true)
	check(Mastery.attempts("02_ba") == 1, "and the book begins anew")
	check(Store.restore() and JSON.stringify(SaveManager.get_setting("learning_mastery")) == full, "brought back: all as it was")
	# everything
	check(Store.wipe(), "the whole adventure is wiped")
	for key in Store.keys():
		check(SaveManager.get_setting(key, null) == null, "%s is gone" % key, SaveManager.get_setting(key, null))
	for key in Store.GLOBAL:
		check(SaveManager.get_setting(key) == globals[key], "%s stays" % key)
	check(Journey.recommended()["id"] == "s1_l01" and Journey.total_stars() == 0 and not Journey.world_unlocked("joined"), "a new child begins with 1.1")
	var now := JSON.stringify(SaveManager.get("_data")["settings"])
	check(not now.contains("Amina"), "nothing of the child before is in the save")
	# a second child plays; the first one's things never come up
	Past.give([3, 0, 0], 1.0, [0])
	SaveManager.set_setting("my_book", {"of": "Bilal"})
	check(Daily.met("joined").is_empty() and Positions.state("mk_15_1_1", 0) == "new" and IslePlan.parts().is_empty() and Certificates.get_finished_stages().is_empty(), "no shapes, no murakkab, no parts, no certificates of the first child")
	check(Store.restore() and JSON.stringify(SaveManager.get("_data")["settings"]).contains("Amina") and not JSON.stringify(SaveManager.get("_data")["settings"]).contains("Bilal"), "the first child back: only its own things")
	check(Store.restore() and SaveManager.get_setting("my_book") == {"of": "Bilal"} and Journey.done_count() == 3, "and the second one again: nothing was lost")
	Past.fresh()
	for key in Store.keys() + Store.GLOBAL:
		SaveManager.clear_setting(key)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _files() -> void:
	Past.fresh()
	Past.give([4, 0, 0], 1.0, [0])
	SaveManager.save_now()
	Journey.complete(Curriculum.STAGE1[4], 3)
	SaveManager.save_now()
	var good := FileAccess.get_file_as_string("user://save_data.json")
	# the power goes while the file is written: half of it is there
	for part in [0.0, 0.3, 0.97]:
		_write("user://save_data.json", good.left(int(good.length() * part)))
		SaveManager.call("_load_from_disk")
		Mastery.forget()
		check(Journey.done_count() >= 4, "a file cut at %d %%: the last good one is read" % int(part * 100), Journey.done_count())
		SaveManager.call("_mark_dirty")
		SaveManager.save_now()
		check(FileAccess.get_file_as_string("user://save_data.json").length() > good.length() / 2, "and written anew")
	# the new one was written, the old one already put aside
	_write("user://save_data.tmp.json", good)
	DirAccess.remove_absolute("user://save_data.json")
	SaveManager.call("_load_from_disk")
	check(Journey.done_count() >= 4, "only the file beside it is there: it is read", Journey.done_count())
	SaveManager.set_setting("x", 1)
	SaveManager.save_now()
	# all files broken: the game opens, the broken one is kept aside
	for file in ["user://save_data.json", "user://save_data.backup.json", "user://save_data.tmp.json"]:
		_write(file, "{ broken")
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	check(Journey.done_count() == 0 and FileAccess.file_exists("user://save_data.corrupt.json"), "nothing can be read: a new beginning, and the broken file is kept")
	SaveManager.save_now()
	# numbers stay what they were
	Past.fresh()
	Mastery.record("02_ba", "audio", true)
	Mastery.record("02_ba", "audio", false)
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	Mastery.record("02_ba", "visual", true)
	check(Mastery.evidence("02_ba").y == 1, "closed and opened on one day: it is still one day", Mastery.evidence("02_ba").y)
	check((Mastery.get_record("02_ba")["recent"] as Array).has(0), "and what went wrong is still seen")
	SaveManager.set_setting("learning_mastery", {"version": 1, "letters": {"02_ba": {"recent": [1, 1, 1], "days": [20812.0, 20812, 20813.0], "ar": 3}, "03_ta": 5}})
	Mastery.forget()
	check(Mastery.evidence("02_ba").y == 2 and Mastery.attempts("03_ta") == 0, "a book in which a day stands twice is put right")
	Past.fresh()
	# writing together
	var before: int = SaveManager.writes
	for i in 200:
		SaveManager.set_setting("x", i)
	check(SaveManager.writes == before, "two hundred changes are not two hundred writes")
	SaveManager.notification(NOTIFICATION_APPLICATION_PAUSED)
	check(SaveManager.writes == before + 1 and FileAccess.get_file_as_string("user://save_data.json").contains("199"), "the app goes to the background: written at once", SaveManager.writes - before)
	SaveManager.clear_setting("x")


## One field that cannot be read takes nothing else along.
func _broken_fields() -> void:
	Past.fresh()
	Past.give([22, 3, 0], 1.0, [2])
	var whole: Dictionary = (SaveManager.get("_data")["settings"] as Dictionary).duplicate(true)
	for key in Store.keys():
		if key in ["garage_plane", "extreme_plane", "extreme_plane_color"]:
			continue
		for bad: Variant in ["?", 7, [], {"letters": 3, "p": 4, "missions": "x", "days": [], "stages": 1, "v": "q"}, null]:
			SaveManager.get("_data")["settings"] = whole.duplicate(true)
			Mastery.forget()
			var stars := Journey.total_stars()
			var known := Mastery.attempts("02_ba")
			SaveManager.set_setting(key, bad)
			Mastery.forget()
			Journey.recommended()
			Journey.current_world()
			Daily.open()
			Daily.sign_for()
			Support.level("letters", "audio")
			PlayLog.day(PlayLog.today())
			PlayTime.left_seconds()
			Report.overview()
			IslePlan.parts()
			Certificates.get_finished_stages()
			Rewards.has("flower_garden")
			Mastery.record("02_ba", "audio", true)
			check((Journey.total_stars() == stars or key == "learning_journey") and (Mastery.attempts("02_ba") > known or key == "learning_mastery"), "%s broken (%s): stars and letters are still there" % [key, str(bad).left(12)], [Journey.total_stars(), Mastery.attempts("02_ba")])
	Past.fresh()
	for key in Store.keys():
		SaveManager.clear_setting(key)
	SaveManager.get("_data")["settings"] = "broken"
	SaveManager.set("_dirty", true)
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	SaveManager.set_setting("play_limit_minutes", 20)
	check(PlayTime.get_limit_minutes() == 20, "the whole part of the settings unreadable: the game goes on")
	Past.fresh()


func _everything_done() -> void:
	Past.fresh()
	seed(1)
	Certificates.remember_stage(Certificates.STAGE1)
	var dates: Dictionary = (SaveManager.get_setting("certificate_dates") as Dictionary).duplicate()
	dates[str(Certificates.STAGE1)] = "2026-10-05"
	dates[str(Certificates.STAGE2)] = "2026-11-06"
	SaveManager.set_setting("certificate_dates", dates)
	Past.give([22, 24, 32], 0.9, [9, 4])
	for i in range(1, 9):
		IslePlan.win_part(i)
	SaveManager.save_now()
	SaveManager.call("_load_from_disk")
	Mastery.forget()
	var stars := 0
	for entry: Dictionary in Curriculum.STAGE3:
		stars += Journey.stars(str(entry["id"]))
	check(stars == 96 and Journey.done_count("murakkab") == 32 and IslePlan.parts().size() == 8, "stage 3: 96 stars, 32 levels, 8 parts", [stars, Journey.done_count("murakkab"), IslePlan.parts().size()])
	check(Daily.met("murakkab").size() == 162, "162 murakkab were met", Daily.met("murakkab").size())
	Certificates.remember_stage(Certificates.STAGE1)
	check(str((SaveManager.get_setting("certificate_dates") as Dictionary)[str(Certificates.STAGE1)]) == "2026-10-05", "the first day of a certificate stays the first")
	Journey.complete(Curriculum.STAGE3[4], 1)
	check(Journey.stars("s3_l05") == 3 and Journey.total_stars() == 234, "played again with fewer stars: the best stays")
	# broken off in the last scenes
	for place: Array in [["s2_l24", "town_farewell"], ["s3_l32", "isle_open_b"], ["s3_l32", "isle_end"], ["s1_l22", "next_land"]]:
		Journey.keep_place(place[0], place[1], {"check": {"rounds": 3}})
		SaveManager.save_now()
		SaveManager.call("_load_from_disk")
		check(Journey.place(place[0]).get("step", "") == place[1] and Journey.total_stars() == 234, "%s broken off at %s: it goes on there" % place)
	Past.fresh()
