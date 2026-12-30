extends RefCounted
## ProgressStore - "মুছুন" and "অগ্রগতি ফেরান" of the parent corner. Two ways to begin again:
##   only what was learned  (LEARNING)  the book of what the child knows, its revision and its days. Levels, stars, the village and all that was made stay.
##   the whole adventure    (LEARNING and ADVENTURE)  a new child: stars, levels, prizes, certificates, the own books, sails, keys and rooms.
## The child's name and hero and every setting of the phone and the grown-ups (GLOBAL) stay, and so does how long was played today. What is wiped is first written whole to a file on this device; bringing
## it back swaps the two, so nothing is ever lost by one tap.
##
## Every key of the save stands in one of the three lists: tests/save_check.gd looks through all scripts for one that does not. (A new one that a child earns goes to ADVENTURE.)

const BACKUP := "user://progress_backup.json"
const TMP := "user://progress_backup.tmp.json"
## ("letters_progress" holds both: its "letter_stats" are learning, its stages and stars the adventure.)
const LEARNING: Array[String] = ["learning_mastery", "learning_support", "learning_daily", "stage3_positions", "stage3_revision", "play_log", "teacher_mode_stats", "family_seen"]
const ADVENTURE: Array[String] = ["letters_progress", "listen_stage_progress", "letters_tutorial_done", "learning_journey", "learning_rewards", "tutorials_seen", "my_qaida",
	"certificate_dates", "certificates_shown", "home_hunts_found", "doel_nest", "album_seen", "garden_seen", "path_seen", "story_seen", "my_village",
	"garage_car", "garage_bike", "garage_boat", "garage_plane", "extreme_plane", "extreme_plane_color",
	"my_kite", "my_library", "my_plates", "my_shapes", "my_sky", "my_pot", "my_book", "my_seal", "my_six_keys", "stage2_farewell_seen",
	"stage3_parts", "stage3_memories", "stage3_memories_sum", "stage3_gem", "stage3_sail", "festival_seen", "festival_gifts"]
const GLOBAL: Array[String] = ["hero_profile", "language", "learning_age", "learning_arabic_level", "play_limit_minutes", "play_today", "play_difficulty", "graphics_quality", "graphics_auto", "control_bindings", "weather_choice", "scene_place",
	"adventure_mode", "festival_override", "music_enabled", "sfx_enabled", "music_volume", "sfx_volume", "voice_volume", "doel_volume", "background_sound", "pronun_server_ip"]
## Keys with a name of their own at the end ("adventure_place_boat").
const GLOBAL_BEGINS: Array[String] = ["adventure_place_"]


## All that is the child's.
static func keys() -> Array[String]:
	return LEARNING + ADVENTURE + StageBook.save_keys("learning") + StageBook.save_keys("adventure")


const StageBook = preload("res://scripts/learning/stage_book.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")


static func has_backup() -> bool:
	return not _read().is_empty()


## True when the child has done nothing yet that a wipe could take.
static func is_fresh() -> bool:
	if VehicleCatalog.total_stars() > 0 or Journey.done_count() > 0:
		return false
	return not ListenManager.get_all_letters().any(func(letter: Dictionary) -> bool: return Mastery.attempts(str(letter["id"])) > 0)


static func wipe() -> bool:
	# Wiping twice must not write "nothing" over the good copy.
	if not (is_fresh() and has_backup()) and not (_write(_now()) and _keep()):
		return false
	_put({})
	return true


## Only what was learned; levels, stars and all that was won or made stay.
static func wipe_learning() -> bool:
	if not (_write(_now()) and _keep()):
		return false
	var left := _now()
	for key in LEARNING + StageBook.save_keys("learning"):
		left.erase(key)
	left["learning_mastery"] = {"version": 1, "letters": {}}      # (else it would be filled again from the old counts, see Mastery._seed)
	if left.get("letters_progress") is Dictionary:
		left["letters_progress"] = (left["letters_progress"] as Dictionary).duplicate(true)
		(left["letters_progress"] as Dictionary)["letter_stats"] = {}
	_put(left)
	return true


static func restore() -> bool:
	var old := _read()
	if old.is_empty():
		return false
	# At every moment both are in a file: should the game stop half-way,
	# neither is lost.
	var swap := not is_fresh()
	if swap and not _write(_now()):
		return false
	_put(old)
	return _keep() if swap else true


static func _now() -> Dictionary:
	var out := {}
	for key in keys():
		var value: Variant = SaveManager.get_setting(key, null)
		if value != null:
			out[key] = value
	return out


static func _put(data: Dictionary) -> void:
	for key in keys():
		if data.has(key):
			SaveManager.set_setting(key, data[key])
		else:
			SaveManager.clear_setting(key)
	_forget()
	SaveManager.save_now()


## What lies in the memory about the child of a moment ago.
static func _forget() -> void:
	MissionSession.clear()
	MissionSession.results = {}
	Mastery.forget()
	(load("res://scripts/learning/isles/mk_positions.gd") as GDScript).get("_read").clear()
	var maps: GDScript = load("res://scripts/learning/journey_map.gd")
	(maps.get("_seen") as Dictionary).clear()
	maps.set("return_to", "")
	(load("res://scripts/learning/town/town_page.gd").get("_shown") as Dictionary).clear()
	for home: String in ["res://scripts/learning/town/town_home.gd", "res://scripts/learning/isles/isle_home.gd"]:
		load(home).set("last_area", "")
		load(home).set("shown", false)
	(load("res://scripts/story/letter_pictures.gd").get("_kept") as Dictionary).clear()
	(load("res://scripts/family/family_play.gd") as GDScript).call("set_mode", "solo")


## Writes beside the kept copy; _keep() then puts it in its place.
static func _write(data: Dictionary) -> bool:
	var file := FileAccess.open(TMP, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"progress": data}))
	var ok := file.get_error() == OK
	file.close()
	return ok


static func _keep() -> bool:
	if FileAccess.file_exists(BACKUP):
		DirAccess.remove_absolute(BACKUP)
	return DirAccess.rename_absolute(TMP, BACKUP) == OK


static func _read() -> Dictionary:
	for path in [BACKUP, TMP]:
		if FileAccess.file_exists(path):
			var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary and (data as Dictionary).get("progress") is Dictionary:
				return SaveManager.whole_numbers(data["progress"])
	return {}
