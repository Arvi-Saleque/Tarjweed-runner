extends Node
## GameManager - Global game state singleton.
## Manages score, coins, distance, speed, difficulty, and game state transitions.

const ControlsManager = preload("res://scripts/input/controls_manager.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")

# --- Signals ---
signal game_started
signal game_over_triggered
signal game_paused
signal game_resumed
signal coin_collected(value: int)
signal coin_delta_feedback(delta: int)
signal score_updated(new_score: int)
signal distance_updated(new_distance: float)
signal speed_changed(new_speed: float)
signal lives_changed(current_lives: int, max_lives: int)

# --- Enums ---
enum GameState { MENU, PLAYING, PAUSED, GAME_OVER }

# --- Constants ---
const BASE_SPEED: float = 12.0
## One hit ends the run (a Shield takes one hit instead).
const MAX_LIVES: int = 1
const LANE_WIDTH: float = 2.0
const LANE_COUNT: int = 3
const LANE_POSITIONS: Array[float] = [-2.0, 0.0, 2.0]

const COIN_VALUES: Dictionary = {
	"gold": 1,
}

const DIFFICULTY_PROFILE: Dictionary = {
	"base_speed_scale": 1.25,
	"speed_ramp_scale": 1.55,
	"max_speed_scale": 1.30,
	"difficulty_min": 1.12,
	"difficulty_max": 3.20,
	"obstacle_base": 0.36,
	"obstacle_max": 0.86,
	"obstacle_scale": 1.18,
	"special_chance_scale": 1.22,
	"special_spacing_scale": 0.82,
	"quiz_number_scale": 1.25,
}

# --- State ---
var current_state: GameState = GameState.MENU
var score: int = 0
var score_bonus: int = 0
var coins: int = 0
var current_lives: int = MAX_LIVES
var distance: float = 0.0
var current_speed: float = BASE_SPEED
var difficulty_multiplier: float = 1.0
var play_time: float = 0.0   # Seconds since game_started
## The weather of the run being played ("sun", "rain" or "storm"), set by
## ExtremeDirector.
var run_weather: String = "sun"
## Extreme: Nitro (above 1) or Slow Motion (below 1) scale the run's speed.
var extreme_speed_scale: float = 1.0
var current_visual_theme: String = "nature"
var current_player_variant: String = "nature_default"

# --- Obstacle Difficulty ---
var obstacle_frequency: float = 0.3        # Base chance per chunk slot
var max_obstacle_frequency: float = 0.75


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # Keep processing even when paused
	# Cap framerate on mobile to reduce GPU load and device heat. Most phones
	# default to 90/120 Hz which is wasted for an endless runner.
	if OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios"):
		Engine.max_fps = 60
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	ControlsManager.ensure_controls_ready()
	current_player_variant = SaveManager.get_selected_runner_id()


func _process(delta: float) -> void:
	if current_state != GameState.PLAYING:
		return
	if get_tree().paused:
		return

	play_time += delta
	var profile: Dictionary = get_difficulty_profile()
	var effective_base_speed: float = get_effective_base_speed()
	var effective_max_speed: float = get_effective_max_speed()

	# Distance scoring
	var distance_delta: float = current_speed * delta
	distance += distance_delta
	score = int(distance) + score_bonus
	score_updated.emit(score)
	distance_updated.emit(distance)

	# The speed follows the run's own curve (normal for 30 s, then faster in
	# steps up to the level's top speed), times Nitro / Slow Motion.
	var goal: float = ExtremeMode.speed_for_time(play_time + ExtremeMode.time_offset) * extreme_speed_scale
	var rate: float = 14.0 if goal > current_speed else 9.0
	var new_speed: float = move_toward(current_speed, goal, rate * delta)
	if not is_equal_approx(new_speed, current_speed):
		current_speed = new_speed
		speed_changed.emit(current_speed)

	# Difficulty scaling
	var diff_min: float = float(profile.get("difficulty_min", 1.0))
	var diff_max: float = float(profile.get("difficulty_max", 2.5))
	difficulty_multiplier = remap(current_speed, effective_base_speed, effective_max_speed, diff_min, diff_max)
	var obstacle_base: float = float(profile.get("obstacle_base", 0.3))
	var obstacle_scale: float = float(profile.get("obstacle_scale", 1.0))
	var obstacle_cap: float = minf(float(profile.get("obstacle_max", max_obstacle_frequency)), max_obstacle_frequency + 0.12)
	obstacle_frequency = clampf(
		obstacle_base + (difficulty_multiplier - diff_min) * 0.18 * obstacle_scale,
		obstacle_base,
		obstacle_cap
	)


# --- Public API ---
func start_game() -> void:
	_reset_run()
	# Reset river tracking
	if has_meta("_last_river_dist"):
		remove_meta("_last_river_dist")
	current_state = GameState.PLAYING
	get_tree().paused = false
	game_started.emit()
	lives_changed.emit(current_lives, MAX_LIVES)


func trigger_game_over() -> void:
	if current_state != GameState.PLAYING:
		return
	current_state = GameState.GAME_OVER

	# ExtremeDirector keeps the records.
	game_over_triggered.emit()


func pause_game() -> void:
	if current_state != GameState.PLAYING:
		return
	current_state = GameState.PAUSED
	get_tree().paused = true
	game_paused.emit()


func resume_game() -> void:
	if current_state != GameState.PAUSED:
		return
	current_state = GameState.PLAYING
	get_tree().paused = false
	game_resumed.emit()


func collect_coin(type: String = "gold") -> void:
	var resolved_type: String = "gold"
	var value: int = COIN_VALUES.get(resolved_type, 1)
	_apply_coin_delta(value, value, false)


func go_to_menu() -> void:
	current_state = GameState.MENU
	get_tree().paused = false
	extreme_speed_scale = 1.0


func get_speed_ratio() -> float:
	## Returns 0.0 at base speed, 1.0 at max speed.
	var effective_base_speed: float = get_effective_base_speed()
	var effective_max_speed: float = get_effective_max_speed()
	return clampf((current_speed - effective_base_speed) / maxf(effective_max_speed - effective_base_speed, 0.001), 0.0, 1.0)


func get_difficulty_profile() -> Dictionary:
	return DIFFICULTY_PROFILE


func get_effective_max_speed() -> float:
	return ExtremeMode.top_speed()


func get_effective_base_speed() -> float:
	return ExtremeMode.start_speed()


func is_playing() -> bool:
	return current_state == GameState.PLAYING


func is_nature_theme() -> bool:
	return current_visual_theme == "nature"


func is_cyberprank_theme() -> bool:
	return current_visual_theme == "cyberprank"


# --- Private ---
func _reset_run() -> void:
	var profile: Dictionary = get_difficulty_profile()
	score = 0
	score_bonus = 0
	coins = 0
	current_lives = MAX_LIVES
	extreme_speed_scale = 1.0
	distance = 0.0
	current_speed = get_effective_base_speed()
	difficulty_multiplier = float(profile.get("difficulty_min", 1.0))
	obstacle_frequency = float(profile.get("obstacle_base", 0.3))
	play_time = 0.0


func _apply_coin_delta(score_delta: int, coin_delta: int, emit_feedback: bool) -> void:
	var applied_coin_delta: int = coin_delta
	if applied_coin_delta < 0:
		applied_coin_delta = maxi(applied_coin_delta, -coins)
	coins += applied_coin_delta
	score_bonus += score_delta
	score = int(distance) + score_bonus
	coin_collected.emit(applied_coin_delta)
	score_updated.emit(score)
	if emit_feedback:
		coin_delta_feedback.emit(score_delta)
