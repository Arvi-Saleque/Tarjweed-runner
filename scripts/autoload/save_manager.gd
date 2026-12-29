extends Node
## SaveManager - Persistent storage singleton.
## Saves/loads high scores, total coins, and settings to a JSON file.

const SAVE_PATH: String = "user://save_data.json"
const TMP_PATH: String = "user://save_data.tmp.json"
const BACKUP_PATH: String = "user://save_data.backup.json"
const CORRUPT_PATH: String = "user://save_data.corrupt.json"
const MenuFlowCatalog = preload("res://scripts/ui/menu_flow_catalog.gd")

var _data: Dictionary = {}
var _dirty: bool = false
var _main_is_good: bool = false   # true when save_data.json is known to read fine


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_from_disk()
	Lang.start.call_deferred()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_WM_GO_BACK_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_EXIT_TREE]:
		_save_to_disk()


# --- High Score ---

func get_high_score() -> int:
	return int(_data.get("high_score", 0))


func set_high_score(value: int) -> void:
	_data["high_score"] = value
	_mark_dirty()


# --- Total Coins (lifetime) ---

func get_total_coins() -> int:
	return int(_data.get("total_coins", 0))


func get_wallet_coins() -> int:
	return int(_data.get("wallet_coins", 0))


func add_coins(amount: int) -> void:
	_data["total_coins"] = get_total_coins() + amount
	_data["wallet_coins"] = get_wallet_coins() + amount
	_mark_dirty()


func spend_wallet_coins(amount: int) -> bool:
	if amount <= 0:
		return true
	if get_wallet_coins() < amount:
		return false
	_data["wallet_coins"] = get_wallet_coins() - amount
	_mark_dirty()
	return true


# --- Menu Flow Data ---

func get_player_name() -> String:
	return str(_data.get("player_name", MenuFlowCatalog.DEFAULT_PLAYER_NAME))


func set_player_name(value: String) -> void:
	_data["player_name"] = value.strip_edges()
	_mark_dirty()


func get_selected_difficulty() -> String:
	return str(_data.get("selected_difficulty", MenuFlowCatalog.DEFAULT_DIFFICULTY))


func set_selected_difficulty(value: String) -> void:
	_data["selected_difficulty"] = value
	_mark_dirty()


func get_selected_runner_id() -> String:
	return str(_data.get("selected_runner_id", "elf"))


func set_selected_runner_id(value: String) -> void:
	_data["selected_runner_id"] = value
	_mark_dirty()


func get_unlocked_runners() -> Array[String]:
	var stored: Variant = _data.get("unlocked_runners", MenuFlowCatalog.DEFAULT_UNLOCKED_RUNNERS.duplicate())
	var unlocked: Array[String] = []
	if stored is Array:
		for runner_id in stored:
			unlocked.append(str(runner_id))
	return unlocked


func is_runner_unlocked(runner_id: String) -> bool:
	return get_unlocked_runners().has(runner_id)


func unlock_runner(runner_id: String) -> void:
	var unlocked := get_unlocked_runners()
	if unlocked.has(runner_id):
		return
	unlocked.append(runner_id)
	_data["unlocked_runners"] = unlocked
	_mark_dirty()


# --- Settings ---

func get_setting(key: String, default_value: Variant = null) -> Variant:
	var settings: Dictionary = _data.get("settings", {})
	return settings.get(key, default_value)


func set_setting(key: String, value: Variant) -> void:
	if not _data.has("settings"):
		_data["settings"] = {}
	_data["settings"][key] = value
	_mark_dirty()


func clear_setting(key: String) -> void:
	(_data.get("settings", {}) as Dictionary).erase(key)
	_mark_dirty()


func get_pronun_server_ip() -> String:
	return str(get_setting("pronun_server_ip", ""))


func set_pronun_server_ip(ip: String) -> void:
	set_setting("pronun_server_ip", ip.strip_edges())


# --- Disk I/O ---

func save_now() -> void:
	_save_to_disk()


## What changes is written together, two seconds after the first change (an answer changes five things, and the whole file is written each time: a cheap phone feels it). Whoever has something that must not
## wait calls save_now(); and nothing waits when the app goes to the background or closes.
const WRITE_AFTER := 2.0
var writes: int = 0                      # (for the tests)


func _mark_dirty() -> void:
	if _dirty:
		return
	_dirty = true
	if is_inside_tree():
		get_tree().create_timer(WRITE_AFTER, true, false, true).timeout.connect(_save_to_disk)
	else:
		_save_to_disk.call_deferred()


func _save_to_disk() -> void:
	if not _dirty:
		return
	_dirty = false
	writes += 1

	# Safe write: write a temp file, check it reads back, keep the last good
	# save as a backup, then swap the temp file in. A crash or power cut in
	# the middle leaves either the old file, the temp file or the backup,
	# never only a half-written save.
	var json_string: String = JSON.stringify(_data, "\t")
	if not _write_text(TMP_PATH, json_string):
		return
	if _read_save_file(TMP_PATH) == null:
		push_error("SaveManager: temp save did not read back; keeping the old save.")
		DirAccess.remove_absolute(TMP_PATH)
		return

	if _main_is_good and FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(BACKUP_PATH)
		DirAccess.rename_absolute(SAVE_PATH, BACKUP_PATH)
	elif FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)

	var err := DirAccess.rename_absolute(TMP_PATH, SAVE_PATH)
	if err != OK:
		# Rename failed (rare): write the main file directly instead.
		push_warning("SaveManager: rename failed (%s), writing directly." % error_string(err))
		if not _write_text(SAVE_PATH, json_string):
			return
		DirAccess.remove_absolute(TMP_PATH)
	_main_is_good = true


func _write_text(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		push_error("SaveManager: Failed to open %s for writing: %s" % [path, error_string(FileAccess.get_open_error())])
		return false
	file.store_string(text)
	file.close()
	return true


## Returns the save Dictionary in `path`, or null when the file is missing,
## empty or broken.
func _read_save_file(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		return null
	var json_string: String = file.get_as_text()
	file.close()
	if json_string.strip_edges().is_empty():
		return null
	var json := JSON.new()
	if json.parse(json_string) != OK:
		push_warning("SaveManager: %s is broken (line %d: %s)." % [path, json.get_error_line(), json.get_error_message()])
		return null
	if not (json.data is Dictionary):
		return null
	return whole_numbers(json.data)


## A file knows no difference between 3 and 3.0 and gives back 3.0 for every number; in a list of whole numbers has(3) then finds nothing. (Until 2026-12-30 the same day was so written down twice for a letter
## when the game had been closed in between.) What was whole becomes whole again.
static func whole_numbers(value: Variant) -> Variant:
	if value is float and is_equal_approx(value, roundf(value)) and absf(value) < 1.0e15:
		return int(roundf(value))
	if value is Array:
		for i in (value as Array).size():
			value[i] = whole_numbers(value[i])
	elif value is Dictionary:
		for key: Variant in value:
			value[key] = whole_numbers(value[key])
	return value


func _default_data() -> Dictionary:
	return {
		"high_score": 0,
		"total_coins": 0,
		"wallet_coins": 0,
		"player_name": MenuFlowCatalog.DEFAULT_PLAYER_NAME,
		"selected_difficulty": MenuFlowCatalog.DEFAULT_DIFFICULTY,
		"selected_runner_id": "elf",
		"leaderboard": [],
		"unlocked_runners": MenuFlowCatalog.DEFAULT_UNLOCKED_RUNNERS.duplicate(),
		"settings": {
			"music_enabled": true,
			"sfx_enabled": true,
			"music_volume": 0.8,
			"sfx_volume": 1.0,
		}
	}


func _load_from_disk() -> void:
	_main_is_good = false
	var any_file := FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(TMP_PATH) \
			or FileAccess.file_exists(BACKUP_PATH)
	if not any_file:
		_data = _default_data()
		return

	# Main file first, then a temp file left by an interrupted save, then the
	# backup of the last good save.
	for path in [SAVE_PATH, TMP_PATH, BACKUP_PATH]:
		var loaded = _read_save_file(path)
		if loaded == null:
			continue
		_data = loaded
		if path == SAVE_PATH:
			_main_is_good = true
		else:
			push_warning("SaveManager: main save missing or broken, loaded %s instead." % path)
			_keep_broken_main()
			_mark_dirty()   # write a fresh main file from what was saved
		_ensure_defaults()
		return

	# Every file is broken: keep a copy for later and start clean, so the
	# game still opens.
	push_error("SaveManager: no readable save found; starting fresh.")
	_keep_broken_main()
	_data = _default_data()
	_ensure_defaults()


## Moves a broken main save aside as save_data.corrupt.json (never deleted).
func _keep_broken_main() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	if FileAccess.file_exists(CORRUPT_PATH):
		DirAccess.remove_absolute(CORRUPT_PATH)
	DirAccess.rename_absolute(SAVE_PATH, CORRUPT_PATH)


func _ensure_defaults() -> void:
	if not _data.has("high_score"):
		_data["high_score"] = 0
	if not _data.has("total_coins"):
		_data["total_coins"] = 0
	if not _data.has("wallet_coins"):
		_data["wallet_coins"] = get_total_coins()
	if not _data.has("player_name"):
		_data["player_name"] = MenuFlowCatalog.DEFAULT_PLAYER_NAME
	if not _data.has("selected_difficulty"):
		_data["selected_difficulty"] = MenuFlowCatalog.DEFAULT_DIFFICULTY
	if not _data.has("selected_runner_id"):
		_data["selected_runner_id"] = "elf"
	if not _data.has("leaderboard"):
		_data["leaderboard"] = []
	if not _data.has("unlocked_runners"):
		_data["unlocked_runners"] = MenuFlowCatalog.DEFAULT_UNLOCKED_RUNNERS.duplicate()
	if not _data.get("settings") is Dictionary:
		_data["settings"] = {
			"music_enabled": true,
			"sfx_enabled": true,
			"music_volume": 0.8,
			"sfx_volume": 1.0,
		}
