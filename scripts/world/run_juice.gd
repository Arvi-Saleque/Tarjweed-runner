extends Node
## RunJuice - the "wow" moments of a letter run, so the run itself feels
## exciting and not only the letters:
## - every right answer: the hero hops for joy and makes a short dash forward
##   (a little speed, a slightly wider view, speed lines and a soft whoosh),
##   then the run settles back to the same speed as before: right answers
##   never make the run itself harder
## - three right in a row: "সুপার দৌড়!" - for six seconds fireflies fly to
##   the runner by themselves and a sparkle trail follows the runner
## - a firefly swarm ahead: "জোনাকির ঝাঁক!" so the child gets ready
## - the first bumps on the path: "লাফ দাও!" so the child knows to jump
## A wrong answer changes nothing here: no penalty, no sad sound.
## The HUD (listen_hud.gd) listens to the signals and shows the words.

const FireflyPickups = preload("res://scripts/world/firefly_pickups.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const Chime = preload("res://scripts/world/chime.gd")

signal super_run_started(seconds: float)
signal swarm_ahead
signal bump_ahead
## A bump was jumped over cleanly (count = clean jumps this run).
signal bump_cleared(count: int)

const DASH_SPEED: float = 1.4
const SUPER_STREAK: int = 3
const SUPER_SECONDS: float = 6.0
const BUMP_HINTS_PER_RUN: int = 2

var _streak: int = 0
var _swarm_told: bool = false
var _bump_hints: int = 0
var _bump_hint_cooldown: float = 0.0
var _bumps_cleared: int = 0
var _look_timer: float = 0.0
var _trail: CPUParticles3D
var _trail_until_ms: int = 0


func _ready() -> void:
	add_to_group("bump_listeners")
	ListenManager.answer_result.connect(_on_answer_result)
	GameManager.game_started.connect(_on_game_started)


func _on_game_started() -> void:
	_streak = 0
	_swarm_told = false
	_bump_hints = 0
	_bumps_cleared = 0
	FireflyPickups.reset_run()


## Called by a PathBump when the runner jumps cleanly over it: a bright note
## climbing the pickup scale, and the HUD says so the first times.
func on_bump_cleared(_kind: String) -> void:
	_bumps_cleared += 1
	AudioManager.play_sfx_at_pitch(Chime.catch_note(2), AudioManager.next_chain_pitch())
	if _bumps_cleared <= 2 or _bumps_cleared % 3 == 0:
		bump_cleared.emit(_bumps_cleared)


func _on_answer_result(correct: bool, _chosen_lane: int, _correct_lane: int) -> void:
	if not correct:
		_streak = 0
		return
	_streak += 1
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("celebrate"):
		player.call("celebrate")
	_dash()
	if _streak % SUPER_STREAK == 0:
		_super_run()


func _dash() -> void:
	GameManager.current_speed += DASH_SPEED
	GameManager.speed_changed.emit(GameManager.current_speed)
	var rig := get_tree().get_first_node_in_group("camera_rig")
	if rig:
		rig.call("kick_fov", 4.0)
	var lines := get_tree().get_first_node_in_group("speed_lines")
	if lines:
		lines.call("burst", 1.0)
	AudioManager.play_sfx(Chime.whoosh(), 0.08)


func _super_run() -> void:
	FireflyPickups.magnet_until_ms = Time.get_ticks_msec() + int(SUPER_SECONDS * 1000.0)
	AudioManager.play_sfx(Chime.sparkle_run(), 0.0)
	_start_trail()
	super_run_started.emit(SUPER_SECONDS)


func _process(delta: float) -> void:
	if not GameManager.is_playing() or get_tree().paused:
		return
	if _trail != null and Time.get_ticks_msec() > _trail_until_ms:
		_trail.emitting = false
	_bump_hint_cooldown = maxf(0.0, _bump_hint_cooldown - delta)
	_look_timer -= delta
	if _look_timer > 0.0:
		return
	_look_timer = 0.25
	if not _swarm_told:
		for node in get_tree().get_nodes_in_group("firefly_swarm"):
			var z: float = (node as Node3D).global_position.z
			if z < -6.0 and z > -34.0:
				_swarm_told = true
				swarm_ahead.emit()
				break
	if _bump_hints < BUMP_HINTS_PER_RUN and _bump_hint_cooldown <= 0.0 and PlayDifficulty.has_bumps():
		for node in get_tree().get_nodes_in_group("listen_bumps"):
			var z: float = (node as Node3D).global_position.z
			if z < -5.0 and z > -15.0:
				_bump_hints += 1
				_bump_hint_cooldown = 6.0
				bump_ahead.emit()
				break


## A golden sparkle trail behind the runner while the super run lasts.
func _start_trail() -> void:
	_trail_until_ms = Time.get_ticks_msec() + int(SUPER_SECONDS * 1000.0)
	if GraphicsSettings.get_level() == "low":
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	if _trail == null or not is_instance_valid(_trail):
		_trail = CPUParticles3D.new()
		_trail.name = "SuperRunTrail"
		var dot := SphereMesh.new()
		dot.radius = 0.07
		dot.height = 0.14
		dot.radial_segments = 6
		dot.rings = 3
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color("FFD54A")
		mat.emission_enabled = true
		mat.emission = Color("FFC21A")
		mat.emission_energy_multiplier = 2.0
		dot.material = mat
		_trail.mesh = dot
		_trail.amount = 60
		_trail.lifetime = 0.7
		_trail.local_coords = false
		_trail.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		_trail.emission_sphere_radius = 0.35
		_trail.position = Vector3(0.0, 0.9, 0.3)
		_trail.direction = Vector3(0.0, 0.4, 1.0)
		_trail.spread = 25.0
		_trail.gravity = Vector3(0.0, 0.5, 0.0)
		_trail.initial_velocity_min = 2.0
		_trail.initial_velocity_max = 4.0
		var shrink := Curve.new()
		shrink.add_point(Vector2(0.0, 1.0))
		shrink.add_point(Vector2(1.0, 0.0))
		_trail.scale_amount_curve = shrink
		_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		player.add_child(_trail)
	_trail.emitting = true
