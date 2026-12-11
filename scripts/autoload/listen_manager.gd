extends Node
## ListenManager — "Listen & Pick" letter stage for young kids.
##
## A gate row with three Arabic letters (one per lane) comes toward the runner.
## When it gets close, the sound of one letter plays. The child moves into the
## lane whose gate shows that letter. 5 levels make one stage.
##
## Letter audio lives in AUDIO_DIR, one file per letter, named by LETTERS[i].id
## (for example res://assets/Audio/letters/02_ba.ogg). .ogg, .wav and .mp3 work.
## When a letter's file is missing, the HUD shows the letter's Bangla name
## instead, so the mode stays playable while audio is being recorded.

signal question_changed(question: Dictionary)   # {} when no gate is active
signal answer_result(correct: bool, chosen_lane: int, correct_lane: int)
signal progress_changed(correct_count: int, target: int)
signal level_completed(level: int, stars: int, is_stage_complete: bool)

const AUDIO_DIR := "res://assets/Audio/letters/"
const AUDIO_EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]
const PROGRESS_KEY := "listen_stage_progress"
const LEVEL_COUNT: int = 5

# Gate timing (seconds before the gate reaches the runner).
const ANNOUNCE_SECONDS: float = 4.6      # first time the letter sound plays
const REPLAY_AFTER_SECONDS: float = 2.0  # automatic second play
const REPLAY_MIN_SECONDS_LEFT: float = 1.1
const RESOLVE_Z: float = 0.0             # gate reaches the runner here
const FIRST_GATE_DISTANCE: float = 62.0  # metres from the start line
const NEXT_TRACK_Z_KEY := "_listen_next_track_z"
const MUSIC_DUCK_DB: float = 9.0

# Standard order of the 28 letters. "id" is also the audio file name.
const LETTERS: Array[Dictionary] = [
	{"id": "01_alif", "letter": "ا", "bangla": "আলিফ"},
	{"id": "02_ba", "letter": "ب", "bangla": "বা"},
	{"id": "03_ta", "letter": "ت", "bangla": "তা"},
	{"id": "04_tha", "letter": "ث", "bangla": "ছা"},
	{"id": "05_jim", "letter": "ج", "bangla": "জিম"},
	{"id": "06_hha", "letter": "ح", "bangla": "হা (ح)"},
	{"id": "07_kha", "letter": "خ", "bangla": "খা"},
	{"id": "08_dal", "letter": "د", "bangla": "দাল"},
	{"id": "09_dhal", "letter": "ذ", "bangla": "জাল"},
	{"id": "10_ra", "letter": "ر", "bangla": "রা"},
	{"id": "11_zay", "letter": "ز", "bangla": "যা"},
	{"id": "12_sin", "letter": "س", "bangla": "সিন"},
	{"id": "13_shin", "letter": "ش", "bangla": "শিন"},
	{"id": "14_sad", "letter": "ص", "bangla": "সোয়াদ"},
	{"id": "15_dad", "letter": "ض", "bangla": "দোয়াদ"},
	{"id": "16_taa", "letter": "ط", "bangla": "তোয়া"},
	{"id": "17_zaa", "letter": "ظ", "bangla": "জোয়া"},
	{"id": "18_ain", "letter": "ع", "bangla": "আইন"},
	{"id": "19_ghain", "letter": "غ", "bangla": "গাইন"},
	{"id": "20_fa", "letter": "ف", "bangla": "ফা"},
	{"id": "21_qaf", "letter": "ق", "bangla": "ক্বাফ"},
	{"id": "22_kaf", "letter": "ك", "bangla": "কাফ"},
	{"id": "23_lam", "letter": "ل", "bangla": "লাম"},
	{"id": "24_mim", "letter": "م", "bangla": "মিম"},
	{"id": "25_nun", "letter": "ن", "bangla": "নুন"},
	{"id": "26_waw", "letter": "و", "bangla": "ওয়াও"},
	{"id": "27_ha", "letter": "ه", "bangla": "হা (ه)"},
	{"id": "28_ya", "letter": "ي", "bangla": "ইয়া"},
]

# Each level adds new letters to the ones before it, needs a few more right
# answers, runs a little faster and, from level 3, sometimes puts letters that
# sound or look alike side by side.
const LEVELS: Array[Dictionary] = [
	{
		"new_letters": ["01_alif", "02_ba", "24_mim", "23_lam"],
		"correct_needed": 5, "speed": 9.0, "gate_gap": 62.0, "similar_chance": 0.0,
	},
	{
		"new_letters": ["03_ta", "25_nun", "10_ra", "12_sin"],
		"correct_needed": 6, "speed": 9.5, "gate_gap": 60.0, "similar_chance": 0.0,
	},
	{
		"new_letters": ["08_dal", "20_fa", "22_kaf", "26_waw", "28_ya", "05_jim"],
		"correct_needed": 7, "speed": 10.0, "gate_gap": 58.0, "similar_chance": 0.25,
	},
	{
		"new_letters": ["04_tha", "07_kha", "09_dhal", "11_zay", "13_shin", "19_ghain", "21_qaf", "27_ha"],
		"correct_needed": 8, "speed": 10.5, "gate_gap": 56.0, "similar_chance": 0.45,
	},
	{
		"new_letters": ["06_hha", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain"],
		"correct_needed": 10, "speed": 11.0, "gate_gap": 54.0, "similar_chance": 0.65,
	},
]

# Letters that sound or look alike. Used for the harder levels.
const SIMILAR_GROUPS: Array = [
	["03_ta", "16_taa"],
	["12_sin", "14_sad", "04_tha"],
	["09_dhal", "11_zay", "17_zaa"],
	["08_dal", "15_dad"],
	["06_hha", "27_ha", "07_kha"],
	["01_alif", "18_ain"],
	["22_kaf", "21_qaf"],
	["19_ghain", "07_kha", "18_ain"],
	["02_ba", "03_ta", "04_tha", "25_nun"],
	["05_jim", "06_hha", "07_kha"],
]

var _letter_by_id: Dictionary = {}
var _audio_cache: Dictionary = {}   # id -> AudioStream or null

var _active: bool = false
var _level: int = 1
var _pool: Array[String] = []
var _recent: Array[String] = []
var _correct_count: int = 0
var _mistakes: int = 0
var _resolved_rows: Dictionary = {}   # row instance id -> true
var _next_row_id: int = 1

var _current_row: Node3D = null
var _current_question: Dictionary = {}
var _announced_at_ms: int = -1
var _replayed: bool = false

var _voice_player: AudioStreamPlayer
var _jingle_player: AudioStreamPlayer
var _music_duck_active: bool = false
var _music_db_before_duck: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for entry in LETTERS:
		_letter_by_id[entry["id"]] = entry

	_voice_player = AudioStreamPlayer.new()
	_voice_player.name = "LetterVoice"
	_voice_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_voice_player.finished.connect(_on_voice_finished)
	add_child(_voice_player)

	_jingle_player = AudioStreamPlayer.new()
	_jingle_player.name = "LevelJingle"
	_jingle_player.bus = &"SFX"
	_jingle_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_jingle_player)

	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over_triggered.connect(_on_game_over)


# =============================================================================
# Public API
# =============================================================================

func get_level() -> int:
	return _level


func get_level_count() -> int:
	return LEVEL_COUNT


func get_level_config(level: int) -> Dictionary:
	return LEVELS[clampi(level, 1, LEVEL_COUNT) - 1]


func get_level_speed() -> float:
	return float(get_level_config(GameManager.current_listen_level).get("speed", 10.0))


func get_gate_gap() -> float:
	return float(get_level_config(GameManager.current_listen_level).get("gate_gap", 60.0))


func get_correct_needed() -> int:
	return int(get_level_config(_level).get("correct_needed", 5))


func get_correct_needed_for(level: int) -> int:
	return int(get_level_config(level).get("correct_needed", 5))


func get_correct_count() -> int:
	return _correct_count


func get_letter(letter_id: String) -> Dictionary:
	return _letter_by_id.get(letter_id, {})


func has_letter_audio(letter_id: String) -> bool:
	return _get_letter_stream(letter_id) != null


func get_missing_audio_ids() -> Array[String]:
	var missing: Array[String] = []
	for entry in LETTERS:
		if not has_letter_audio(entry["id"]):
			missing.append(entry["id"])
	return missing


## Highest level the child may start (1..5).
func get_unlocked_level() -> int:
	var progress: Dictionary = _get_progress()
	return clampi(int(progress.get("unlocked", 1)), 1, LEVEL_COUNT)


## Stars earned on a level (0 = not finished yet).
func get_level_stars(level: int) -> int:
	var progress: Dictionary = _get_progress()
	var stars: Dictionary = progress.get("stars", {})
	return int(stars.get(str(level), 0))


## Plays the current gate's letter again (the HUD speaker button).
func replay_current_letter() -> void:
	if _current_question.is_empty():
		return
	_play_letter(str(_current_question.get("correct_id", "")))


## Moves the runner to a lane (the HUD letter cards).
func request_lane(lane: int) -> void:
	if not _active or not GameManager.is_playing():
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("move_to_lane"):
		player.call("move_to_lane", lane)


## Called by the gate spawner when it builds a gate row. The spawner stores the
## result on the row as meta "listen_question". Shape: {"row_id", "letters": [3 dicts], "correct_lane", "correct_id"}.
func create_row_question() -> Dictionary:
	if _pool.is_empty():
		_build_pool(GameManager.current_listen_level)

	var correct_id: String = _pick_correct_id()
	var choice_ids: Array[String] = [correct_id]
	var similar_chance: float = float(get_level_config(_level).get("similar_chance", 0.0))
	if randf() < similar_chance:
		var similar: Array[String] = _get_similar_ids(correct_id)
		similar.shuffle()
		for candidate in similar:
			if choice_ids.size() >= 2:
				break
			if _can_add_choice(candidate, choice_ids):
				choice_ids.append(candidate)

	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for candidate in others:
		if choice_ids.size() >= 3:
			break
		if _can_add_choice(candidate, choice_ids):
			choice_ids.append(candidate)
	# Tiny pools (never at level 1+, but keep it safe).
	for entry in LETTERS:
		if choice_ids.size() >= 3:
			break
		if _can_add_choice(entry["id"], choice_ids):
			choice_ids.append(entry["id"])

	choice_ids.shuffle()
	var letters: Array = []
	for letter_id in choice_ids:
		letters.append(get_letter(letter_id))

	var row_id: int = _next_row_id
	_next_row_id += 1
	var question := {
		"row_id": row_id,
		"letters": letters,
		"correct_lane": choice_ids.find(correct_id),
		"correct_id": correct_id,
	}
	return question


# =============================================================================
# Game flow
# =============================================================================

func _on_game_started() -> void:
	stop_jingle()
	_stop_voice()
	_reset_runtime()
	if not GameManager.is_listen_mode():
		_active = false
		return
	_active = true
	_level = clampi(GameManager.current_listen_level, 1, LEVEL_COUNT)
	_build_pool(_level)
	progress_changed.emit(_correct_count, get_correct_needed())


func _on_game_over() -> void:
	_active = false
	_stop_voice()


func _reset_runtime() -> void:
	_pool.clear()
	_recent.clear()
	_correct_count = 0
	_mistakes = 0
	_resolved_rows.clear()
	_next_row_id = 1
	_current_row = null
	_current_question = {}
	_announced_at_ms = -1
	_replayed = false


func _process(_delta: float) -> void:
	if not _active or not GameManager.is_listen_mode() or not GameManager.is_playing():
		return

	if _current_row == null or not is_instance_valid(_current_row):
		_current_row = _find_next_row()
		_current_question = {}
		_announced_at_ms = -1
		_replayed = false
		if _current_row == null:
			return

	var row_z: float = _current_row.global_position.z
	var speed: float = maxf(GameManager.current_speed, 0.1)
	var seconds_left: float = -row_z / speed

	if _announced_at_ms < 0 and seconds_left <= ANNOUNCE_SECONDS:
		_announce_current_row()

	if _announced_at_ms >= 0 and not _replayed:
		var since_announce: float = float(Time.get_ticks_msec() - _announced_at_ms) / 1000.0
		if since_announce >= REPLAY_AFTER_SECONDS and seconds_left >= REPLAY_MIN_SECONDS_LEFT:
			_replayed = true
			replay_current_letter()

	if row_z >= RESOLVE_Z:
		_resolve_current_row()


func _find_next_row() -> Node3D:
	var best: Node3D = null
	var best_z: float = -INF
	for node in get_tree().get_nodes_in_group("listen_gate_rows"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		var row := node as Node3D
		if _resolved_rows.has(row.get_instance_id()):
			continue
		var z: float = row.global_position.z
		if z >= RESOLVE_Z:
			continue
		if z > best_z:
			best_z = z
			best = row
	return best


func _announce_current_row() -> void:
	_announced_at_ms = Time.get_ticks_msec()
	_current_question = _current_row.get_meta("listen_question", {})
	if _current_question.is_empty():
		return
	var correct_id: String = str(_current_question.get("correct_id", ""))
	var payload := _current_question.duplicate()
	payload["has_audio"] = has_letter_audio(correct_id)
	payload["correct_letter"] = get_letter(correct_id)
	payload["level"] = _level
	question_changed.emit(payload)
	_play_letter(correct_id)


func _resolve_current_row() -> void:
	var row := _current_row
	_resolved_rows[row.get_instance_id()] = true
	_current_row = null

	var question: Dictionary = row.get_meta("listen_question", {})
	_current_question = {}
	_announced_at_ms = -1
	_replayed = false
	if question.is_empty():
		question_changed.emit({})
		return

	var correct_lane: int = int(question.get("correct_lane", 1))
	var chosen_lane: int = _get_player_lane()
	var is_correct: bool = chosen_lane == correct_lane

	if row.has_method("show_result"):
		row.call("show_result", correct_lane, chosen_lane)

	if is_correct:
		_correct_count += 1
		GameManager.apply_quiz_answer_coin_delta(true)
		AudioManager.play_coin_sound()
	else:
		_mistakes += 1
		# Let the child hear the right letter once more while its gate glows.
		_play_letter(str(question.get("correct_id", "")))

	answer_result.emit(is_correct, chosen_lane, correct_lane)
	progress_changed.emit(_correct_count, get_correct_needed())
	question_changed.emit({})

	if _correct_count >= get_correct_needed():
		_active = false
		_complete_level_after_delay()


func _complete_level_after_delay() -> void:
	await get_tree().create_timer(1.1).timeout
	if not GameManager.is_listen_mode():
		return
	var stars: int = 3
	if _mistakes > 2:
		stars = 1
	elif _mistakes > 0:
		stars = 2
	_save_level_result(_level, stars)
	SaveManager.add_coins(GameManager.coins)
	SaveManager.save_now()
	GameManager.finish_listen_level()
	_play_jingle()
	level_completed.emit(_level, stars, _level >= LEVEL_COUNT)


func _get_player_lane() -> int:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var lane = player.get("current_lane")
		if lane != null:
			return int(lane)
	return 1


# =============================================================================
# Question helpers
# =============================================================================

func _build_pool(level: int) -> void:
	_level = clampi(level, 1, LEVEL_COUNT)
	_pool.clear()
	for i in _level:
		for letter_id in LEVELS[i].get("new_letters", []):
			if not _pool.has(letter_id):
				_pool.append(letter_id)


func _pick_correct_id() -> String:
	# Prefer letters with recorded audio when only some are recorded, so a
	# half-finished audio folder still plays as a listening game.
	var with_audio: Array[String] = []
	for letter_id in _pool:
		if has_letter_audio(letter_id):
			with_audio.append(letter_id)
	var source: Array[String] = with_audio if with_audio.size() >= 3 else _pool

	var candidates: Array[String] = []
	for letter_id in source:
		if not _recent.has(letter_id):
			candidates.append(letter_id)
	if candidates.is_empty():
		candidates = source.duplicate()
	var picked: String = candidates[randi() % candidates.size()]
	_recent.append(picked)
	while _recent.size() > mini(2, source.size() - 1):
		_recent.pop_front()
	return picked


func _get_similar_ids(letter_id: String) -> Array[String]:
	var result: Array[String] = []
	for group in SIMILAR_GROUPS:
		if not (letter_id in group):
			continue
		for other in group:
			var other_id := str(other)
			if other_id != letter_id and _pool.has(other_id) and not result.has(other_id):
				result.append(other_id)
	return result


func _can_add_choice(candidate: String, chosen: Array[String]) -> bool:
	if chosen.has(candidate):
		return false
	# Without audio the HUD shows the Bangla name, so never put two letters
	# with the same sound name (ح and ه) in one row.
	var name_a: String = _bangla_key(candidate)
	for existing in chosen:
		if _bangla_key(existing) == name_a:
			return false
	return true


func _bangla_key(letter_id: String) -> String:
	var bangla: String = str(get_letter(letter_id).get("bangla", letter_id))
	return bangla.split(" ")[0]


# =============================================================================
# Audio
# =============================================================================

func _get_letter_stream(letter_id: String) -> AudioStream:
	if letter_id.is_empty():
		return null
	if _audio_cache.has(letter_id):
		return _audio_cache[letter_id]
	var stream: AudioStream = null
	for ext in AUDIO_EXTENSIONS:
		var path := "%s%s.%s" % [AUDIO_DIR, letter_id, ext]
		if ResourceLoader.exists(path):
			stream = load(path) as AudioStream
			if stream:
				break
	_audio_cache[letter_id] = stream
	return stream


func _play_letter(letter_id: String) -> void:
	var stream := _get_letter_stream(letter_id)
	if stream == null:
		return
	_duck_music(true)
	_voice_player.stop()
	_voice_player.stream = stream
	_voice_player.play()


func _stop_voice() -> void:
	if _voice_player:
		_voice_player.stop()
	_duck_music(false)


func _on_voice_finished() -> void:
	_duck_music(false)


func _play_jingle() -> void:
	AudioManager.duck_for_level_complete()
	if not AudioManager.is_sfx_enabled():
		return
	var stream: AudioStream = AudioManager.sfx_level_complete
	if stream == null:
		return
	_jingle_player.volume_db = 0.0
	_jingle_player.stream = stream
	_jingle_player.play()


## Stops the level-complete sound with a short fade. Called when the child
## picks next level, play again or menu, and whenever a new run starts.
func stop_jingle(fade_seconds: float = 0.25) -> void:
	if _jingle_player == null or not _jingle_player.playing:
		return
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_jingle_player, "volume_db", -40.0, fade_seconds)
	tween.tween_callback(_jingle_player.stop)


func _duck_music(enable: bool) -> void:
	var music_player := AudioManager.get("_music_player") as AudioStreamPlayer
	if music_player == null:
		return
	if enable and not _music_duck_active:
		_music_db_before_duck = music_player.volume_db
		music_player.volume_db = _music_db_before_duck - MUSIC_DUCK_DB
		_music_duck_active = true
	elif not enable and _music_duck_active:
		music_player.volume_db = _music_db_before_duck
		_music_duck_active = false


# =============================================================================
# Progress (saved in SaveManager settings)
# =============================================================================

func _get_progress() -> Dictionary:
	var value: Variant = SaveManager.get_setting(PROGRESS_KEY, {})
	if value is Dictionary:
		return value
	return {}


func _save_level_result(level: int, stars: int) -> void:
	var progress: Dictionary = _get_progress().duplicate(true)
	var all_stars: Dictionary = progress.get("stars", {})
	var key := str(level)
	all_stars[key] = maxi(int(all_stars.get(key, 0)), stars)
	progress["stars"] = all_stars
	progress["unlocked"] = clampi(maxi(int(progress.get("unlocked", 1)), level + 1), 1, LEVEL_COUNT)
	SaveManager.set_setting(PROGRESS_KEY, progress)
