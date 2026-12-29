extends RefCounted
## ProgressStore - "অগ্রগতি মুছুন" and "অগ্রগতি ফেরান" of the parent corner.
## Wiping takes away what was learned, the stars, the rewards and what they
## opened. The child's name, hero, dress and every setting stay. What is
## wiped is first written to a file on this device; bringing it back swaps
## the two, so nothing is ever lost by one tap.

const BACKUP := "user://progress_backup.json"
const TMP := "user://progress_backup.tmp.json"
## Every setting that is progress. (A new one that a child earns goes here.)
const KEYS: Array[String] = ["letters_progress", "listen_stage_progress", "letters_tutorial_done",
	"learning_journey", "learning_mastery", "play_log", "learning_rewards", "tutorials_seen", "my_qaida",
	"certificate_dates", "certificates_shown", "teacher_mode_stats", "home_hunts_found", "doel_nest", "album_seen", "garden_seen", "path_seen",
	"story_seen", "my_village", "garage_car", "garage_bike", "garage_boat", "stage3_positions", "learning_support", "learning_daily"]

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
	for key in KEYS:
		var value: Variant = SaveManager.get_setting(key, null)
		if value != null:
			out[key] = value
	return out


static func _put(data: Dictionary) -> void:
	for key in KEYS:
		if data.has(key):
			SaveManager.set_setting(key, data[key])
		else:
			SaveManager.clear_setting(key)
	MissionSession.clear()
	Mastery.reload()
	SaveManager.save_now()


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
				return data["progress"]
	return {}
