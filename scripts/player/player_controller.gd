extends CharacterBody3D
## Player Controller — Handles lane switching, jumping, sliding, and collision.
## The player stays at Z=0; the world moves toward them.

const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const ControlsManager = preload("res://scripts/input/controls_manager.gd")
const PlayerRunnerAssets = preload("res://scripts/player/player_runner_assets.gd")
const PlayerOutfitsScript = preload("res://scripts/player/player_outfits.gd")
const PlayerTuning = preload("res://scripts/player/player_tuning.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const DustVFXScript = preload("res://scripts/vfx/dust_vfx.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleRigScript = preload("res://scripts/adventure/vehicle_rig.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const PlaneRigScript = preload("res://scripts/extreme/plane_rig.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
## The plane climbs or dives between its three heights this fast (m/s).
const PLANE_CLIMB_SPEED: float = 15.0

# --- Signals ---
signal hit_obstacle
signal landed
signal started_slide
signal ended_slide
signal lane_changed(new_lane: int)
## Letters mode: the runner tripped on a soft bump (no life lost).
signal bumped

# --- Constants ---
const GRAVITY: float = 35.0
## Game-feel jump: lighter going up, a softer float at the top, quicker
## coming down, so a jump feels snappy but easy to aim (same air time and
## nearly the same height as before).
const GRAVITY_UP: float = 30.0
const GRAVITY_DOWN: float = 46.0
const APEX_SPEED: float = 1.8          # |vertical speed| below this = the float at the top
const APEX_GRAVITY_SCALE: float = 0.55
const JUMP_FORCE: float = 12.2
const LANE_SWITCH_SPEED: float = 10.0
## Lane change sharpness (time-based easing); rain and storm feel a little
## slippery, the sun is crisp.
const LANE_SHARPNESS: float = 15.0
const LANE_SHARPNESS_WEATHER := {"sun": 1.0, "rain": 0.82, "storm": 0.74}
## A jump or slide pressed just before landing still counts.
const INPUT_BUFFER_TIME: float = 0.2
const SLIDE_DURATION: float = 0.8
const STUMBLE_DURATION: float = 0.60
const HIT_INVINCIBILITY_DURATION: float = 1.35

# Collision shape sizes
const STAND_HEIGHT: float = 1.8
const STAND_RADIUS: float = 0.35
const SLIDE_HEIGHT: float = 0.6
const SLIDE_RADIUS: float = 0.45
const HIT_AREA_FORWARD_BIAS: float = -0.18
const PLAYER_VISUAL_SCALE: float = 0.58
const PLAYER_BASE_SCENE_PATH: String = PlayerRunnerAssets.BASE_SCENE_PATH
const PLAYER_EXTRA_ANIM_SCENE_PATHS: Array[String] = PlayerRunnerAssets.EXTRA_ANIM_SCENE_PATHS
const PLAYER_IDLE_ANIM_OPTIONS: Array[String] = PlayerRunnerAssets.IDLE_ANIM_OPTIONS
const PLAYER_RUN_ANIM_OPTIONS: Array[String] = PlayerRunnerAssets.RUN_ANIM_OPTIONS
const PLAYER_JUMP_ANIM_OPTIONS: Array[String] = PlayerRunnerAssets.JUMP_ANIM_OPTIONS

# --- State ---
enum PlayerState { RUNNING, JUMPING, SLIDING, STUMBLE, DEAD }

var current_state: PlayerState = PlayerState.RUNNING
var current_lane: int = 1  # 0=left, 1=center, 2=right
var target_x: float = 0.0
var vertical_velocity: float = 0.0
var is_grounded: bool = true
var _was_grounded: bool = true
## The first moments of a level: the path pieces are still being laid, so
## the hero waits on the start line instead of falling through.
var _settle_time: float = 0.35
var _slide_timer: float = 0.0
var _stumble_timer: float = 0.0
var _is_invincible: bool = false
var _invincible_timer: float = 0.0
var _input_buffer_jump: bool = false
var _input_buffer_slide: bool = false
var _buffer_timer: float = 0.0

# --- Touch / Swipe ---
const SWIPE_MIN_DISTANCE: float = PlayerTuning.SWIPE_MIN_DISTANCE  # minimum pixels to register a swipe
var _touch_start: Vector2 = Vector2.ZERO
var _touch_active: bool = false
var _touch_start_time: float = 0.0        # When touch began (for hold detection)
var _touch_hold_building: bool = false     # True while touch-holding to build bridge
var _touch_swipe_consumed: bool = false    # True after a drag-triggered swipe is processed
var _last_release_was_tap: bool = false   # the touch that just ended was a short tap
const TOUCH_HOLD_THRESHOLD: float = PlayerTuning.TOUCH_HOLD_THRESHOLD   # Seconds before touch counts as hold

# --- Node References ---
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var player_model: Node3D = $PlayerModel
@onready var hit_area: Area3D = $HitArea
@onready var hit_shape: CollisionShape3D = $HitArea/HitShape
@onready var footstep_timer: Timer = $FootstepTimer
@onready var coyote_timer: Timer = $CoyoteTimer

# Collision shape resource (shared between main body and hit area)
var _stand_shape: CapsuleShape3D
var _slide_shape: CapsuleShape3D
var _lane_lean_impulse: float = 0.0
var _jump_anticipation_timer: float = 0.0
var _land_impact_timer: float = 0.0
var _runner_shadow: MeshInstance3D = null
## Adventure modes: the car, bike or boat the hero rides (VehicleRig).
var vehicle_rig: Node3D = null
## Extreme's plane (PlaneRig) and the height it flies at (0 low, 1, 2 high).
var plane_rig: Node3D = null
var alt_level: int = 1
var _runner_shadow_material: StandardMaterial3D = null
var _movement_dust: CPUParticles3D = null
var _cyber_trail: CPUParticles3D = null
## A happy hop after a right letter (visual only, see celebrate()).
var _cheer_timer: float = 0.0
const CHEER_DURATION: float = 0.5


func _ready() -> void:
	ControlsManager.ensure_controls_ready()
	add_to_group("player")

	# Create collision shapes
	_stand_shape = CapsuleShape3D.new()
	_stand_shape.radius = STAND_RADIUS
	_stand_shape.height = STAND_HEIGHT

	_slide_shape = CapsuleShape3D.new()
	_slide_shape.radius = SLIDE_RADIUS
	_slide_shape.height = SLIDE_HEIGHT

	# Apply standing shape
	collision_shape.shape = _stand_shape
	collision_shape.position.y = STAND_HEIGHT / 2.0
	hit_shape.shape = _stand_shape.duplicate()
	hit_shape.position = Vector3(0.0, STAND_HEIGHT / 2.0, HIT_AREA_FORWARD_BIAS)

	# Set initial lane position
	target_x = GameManager.LANE_POSITIONS[current_lane]
	position.x = target_x
	position.y = 0.0
	position.z = 0.0

	# Create visible player mesh if PlayerModel is empty
	_ensure_player_visible()
	_setup_runner_fx()
	if AdventureMode.is_plane():
		plane_rig = PlaneRigScript.new()
		plane_rig.call("setup", self, player_model)
		position.y = ExtremeMaps.PLANE_ALTS[alt_level]
		is_grounded = false
	elif AdventureMode.is_vehicle():
		vehicle_rig = VehicleRigScript.new()
		vehicle_rig.call("setup", self, player_model)
		landed.connect(func() -> void: vehicle_rig.call("on_landed"))

	# Connect signals
	hit_area.body_entered.connect(_on_hit_area_body_entered)
	hit_area.area_entered.connect(_on_hit_area_area_entered)
	footstep_timer.timeout.connect(_on_footstep_timer_timeout)
	footstep_timer.start()

	GameManager.game_over_triggered.connect(_on_game_over)


func _physics_process(delta: float) -> void:
	if current_state == PlayerState.DEAD:
		return

	if not GameManager.is_playing():
		return

	if plane_rig != null:
		_plane_physics(delta)
		return

	if _settle_time > 0.0:
		_settle_time -= delta
		position.y = maxf(position.y, 0.0)
		vertical_velocity = maxf(vertical_velocity, 0.0)
	_handle_input()
	_process_input_buffer(delta)
	_apply_gravity(delta)
	_update_lane_position(delta)
	_update_slide(delta)
	_update_stumble(delta)
	_update_invincibility(delta)

	# Move via Godot physics
	velocity = Vector3(0, vertical_velocity, 0)
	move_and_slide()

	# Ground check — use the physics result
	_was_grounded = is_grounded
	is_grounded = is_on_floor()

	# Landing detection
	if is_grounded and not _was_grounded:
		_on_land()

	# Leaving ground without jumping (walked off edge) — start coyote time
	if not is_grounded and _was_grounded and current_state == PlayerState.RUNNING:
		coyote_timer.start()

	# Keep player at Z=0 (world moves, not player)
	position.z = 0.0

	_update_runner_presentation(delta)


# --- Input ---

func _input(event: InputEvent) -> void:
	if current_state == PlayerState.DEAD or not GameManager.is_playing():
		return

	# Touch input — detect swipe gestures, taps, and holds
	if event is InputEventScreenTouch:
		if event.pressed:
			_touch_start = event.position
			_touch_start_time = Time.get_ticks_msec() / 1000.0
			_touch_active = true
			_touch_hold_building = false
			_touch_swipe_consumed = false
		else:
			if _touch_active:
				var delta_v: Vector2 = event.position - _touch_start
				var hold_duration: float = (Time.get_ticks_msec() / 1000.0) - _touch_start_time
				_last_release_was_tap = not _touch_hold_building and not _touch_swipe_consumed \
						and delta_v.length() < SWIPE_MIN_DISTANCE and hold_duration < TOUCH_HOLD_THRESHOLD
				if _touch_hold_building:
					# Was holding to build bridge — already handled in _process
					pass
				elif _touch_swipe_consumed:
					# Swipe already processed during drag — nothing more to do
					pass
				elif delta_v.length() >= SWIPE_MIN_DISTANCE:
					# Swipe gesture finished — process direction
					_process_swipe(event.position)
				_touch_active = false
				_touch_hold_building = false
				_touch_swipe_consumed = false
	elif event is InputEventScreenDrag:
		# Process swipe early as soon as the threshold is crossed for snappier feel
		if _touch_active and not _touch_hold_building and not _touch_swipe_consumed:
			var drag_delta: Vector2 = event.position - _touch_start
			if drag_delta.length() >= SWIPE_MIN_DISTANCE:
				_process_swipe(event.position)
				_touch_swipe_consumed = true


func _process_swipe(end_pos: Vector2) -> void:
	var delta_v: Vector2 = end_pos - _touch_start
	if delta_v.length() < SWIPE_MIN_DISTANCE:
		return

	# Determine primary direction
	if absf(delta_v.x) > absf(delta_v.y):
		# Horizontal swipe — lane change (works in both modes)
		if delta_v.x < 0:
			_switch_lane(-1)
		else:
			_switch_lane(1)
	else:
		# Vertical swipe: jump / slide, or a plane's height.
		if delta_v.y < 0:
			extreme_jump()
		else:
			extreme_slide()


func _handle_input() -> void:
	if current_state == PlayerState.DEAD or current_state == PlayerState.STUMBLE:
		return

	# Keyboard lane switching (PC)
	if Input.is_action_just_pressed("move_left"):
		_switch_lane(-1)
	elif Input.is_action_just_pressed("move_right"):
		_switch_lane(1)

	# Jump / slide where the ride can (runner both, bike a hop).
	if Input.is_action_just_pressed("jump"):
		extreme_jump()
	if Input.is_action_just_pressed("slide"):
		extreme_slide()


func _process_input_buffer(delta: float) -> void:
	if _buffer_timer > 0.0:
		_buffer_timer -= delta
		if _buffer_timer <= 0.0:
			_input_buffer_jump = false
			_input_buffer_slide = false
			return

	if is_grounded:
		if _input_buffer_jump:
			_input_buffer_jump = false
			_input_buffer_slide = false
			_jump()
		elif _input_buffer_slide:
			_input_buffer_slide = false
			_input_buffer_jump = false
			_start_slide()


# --- Movement Actions ---

func _switch_lane(direction: int) -> void:
	var new_lane: int = clampi(current_lane + direction, 0, GameManager.LANE_COUNT - 1)
	if new_lane == current_lane:
		return
	current_lane = new_lane
	target_x = GameManager.LANE_POSITIONS[current_lane]
	_lane_lean_impulse = clampf(_lane_lean_impulse + float(direction) * -0.26, -0.32, 0.32)
	lane_changed.emit(current_lane)
	AudioManager.play_sfx(AudioManager.sfx_lane_swoosh, 0.0 if GameManager.is_cyberprank_theme() else 0.15)
	if is_grounded and not GameManager.is_cyberprank_theme() and not AdventureMode.is_boat():
		_spawn_step_puff(direction)


# --- Extreme Adventure ---

## The plane: steer between lanes and heights; no gravity, no ground.
func _plane_physics(delta: float) -> void:
	_handle_input()
	_update_lane_position(delta)
	_update_invincibility(delta)
	position.y = move_toward(position.y, plane_target_y(), PLANE_CLIMB_SPEED * delta)
	position.z = 0.0
	velocity = Vector3.ZERO


func plane_target_y() -> float:
	return ExtremeMaps.PLANE_ALTS[alt_level]


## The plane: one height up (+1) or down (-1).
func plane_climb(dir: int) -> void:
	var next: int = clampi(alt_level + dir, 0, ExtremeMaps.PLANE_ALTS.size() - 1)
	if next == alt_level:
		return
	alt_level = next
	AudioManager.play_sfx(AudioManager.sfx_jump, 0.05)
	if ExtremeMode.get_haptics():
		Input.vibrate_handheld(10)


func _extreme_can(ability: String) -> bool:
	var ride: String = AdventureMode.get_mode()
	if ride == "plane":
		return true
	if ability == "jump":
		return ride == "runner" or ride == "bike"
	return ride == "runner"


## Extreme: a jump from the key, a swipe up or the HUD (runner, bike).
func extreme_jump() -> void:
	if current_state == PlayerState.DEAD or not GameManager.is_playing() or not _extreme_can("jump"):
		return
	if plane_rig != null:
		plane_climb(1)
		return
	if is_grounded or not coyote_timer.is_stopped():
		_jump()
		if ExtremeMode.get_haptics():
			Input.vibrate_handheld(12)
	else:
		_input_buffer_jump = true
		_buffer_timer = INPUT_BUFFER_TIME


## Extreme: a slide (runner only); in the air it slams down first.
func extreme_slide() -> void:
	if current_state == PlayerState.DEAD or not GameManager.is_playing() or not _extreme_can("slide"):
		return
	if plane_rig != null:
		plane_climb(-1)
		return
	if is_grounded or current_state == PlayerState.JUMPING:
		_start_slide()
	else:
		_input_buffer_slide = true
		_buffer_timer = INPUT_BUFFER_TIME


func is_sliding() -> bool:
	return current_state == PlayerState.SLIDING


## Extreme: a ramp throws the ride into the air.
func extreme_launch(force: float) -> void:
	if current_state == PlayerState.DEAD:
		return
	if current_state == PlayerState.SLIDING:
		_end_slide()
	current_state = PlayerState.JUMPING
	vertical_velocity = force
	is_grounded = false
	_settle_time = 0.0
	coyote_timer.stop()
	AudioManager.play_sfx(AudioManager.sfx_jump, 0.05)


## Extreme: a crash ends the run.
func extreme_crash(hit_node: Node3D = null) -> void:
	if current_state == PlayerState.DEAD:
		return
	hit_obstacle.emit()
	AudioManager.play_impact()
	if plane_rig != null:
		current_state = PlayerState.DEAD
		footstep_timer.stop()
		plane_rig.call("crash")
		return
	_die(hit_node)


## Extreme: dropped into a gap (or the water): down and out of sight.
func extreme_fall() -> void:
	if current_state == PlayerState.DEAD:
		return
	hit_obstacle.emit()
	current_state = PlayerState.DEAD
	vertical_velocity = 0.0
	footstep_timer.stop()
	coyote_timer.stop()
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "position:y", -4.5, 0.55)


## Extreme: the Shield took the hit: a wobble and a moment to get clear.
func extreme_shield_hit(hit_node: Node3D = null) -> void:
	soft_bump(hit_node)
	_invincible_timer = 1.0


## Letters mode: a soft bump (hay, a puddle, a fallen branch). The runner
## wobbles and slows for a moment; no life and no star is lost.
func soft_bump(hit_node: Node3D = null) -> void:
	if current_state == PlayerState.DEAD or _is_invincible:
		return
	_is_invincible = true
	_invincible_timer = 0.9
	_lane_lean_impulse = 0.0
	GameManager.current_speed = maxf(GameManager.current_speed - 1.8, 4.0)
	GameManager.speed_changed.emit(GameManager.current_speed)
	AudioManager.play_sfx(AudioManager.sfx_landing, 0.15)
	bumped.emit()
	var side: float = 1.0
	if hit_node:
		side = signf(global_position.x - hit_node.global_position.x)
		if is_zero_approx(side):
			side = 1.0 if current_lane != 2 else -1.0
	if player_model:
		var tween := create_tween().set_trans(Tween.TRANS_SINE)
		tween.tween_property(player_model, "rotation:z", deg_to_rad(-10.0 * side), 0.09)
		tween.parallel().tween_property(player_model, "position:y", 0.12, 0.09)
		tween.tween_property(player_model, "rotation:z", deg_to_rad(6.0 * side), 0.12)
		tween.tween_property(player_model, "rotation:z", 0.0, 0.16)
		tween.parallel().tween_property(player_model, "position:y", 0.0, 0.16)


## A right letter: a small happy hop with a golden ring at the feet. Visual
## only, so it never changes where the runner is or what it can do.
func celebrate() -> void:
	if current_state == PlayerState.DEAD:
		return
	_cheer_timer = CHEER_DURATION
	_spawn_landing_pulse(Color(1.0, 0.82, 0.30, 0.55))


## Letters mode: a short tap on the left or right side of the screen moves
## one lane that way (young children tap more easily than they swipe).
## Taps on buttons and cards never reach here: the GUI takes them first.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch) or event.pressed:
		return
	if current_state == PlayerState.DEAD or not GameManager.is_playing():
		return
	if not _last_release_was_tap:
		return
	_last_release_was_tap = false
	var width: float = get_viewport().get_visible_rect().size.x
	if event.position.x < width * 0.3:
		_switch_lane(-1)
	elif event.position.x > width * 0.7:
		_switch_lane(1)


## A small puff of dust (or a splash in the rain) at the feet on a lane change.
func _spawn_step_puff(direction: int) -> void:
	if GraphicsSettings.get_level() == "low":
		return
	var puff := CPUParticles3D.new()
	puff.one_shot = true
	puff.explosiveness = 0.9
	puff.amount = 8
	puff.lifetime = 0.45
	puff.local_coords = false
	var dot := QuadMesh.new()
	dot.size = Vector2(0.22, 0.22)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	var wet: bool = GameManager.run_weather != "sun"
	mat.albedo_color = Color(0.82, 0.90, 1.0, 0.55) if wet else Color(0.80, 0.68, 0.50, 0.45)
	dot.material = mat
	puff.mesh = dot
	puff.direction = Vector3(-float(direction), 0.6, 0.6)
	puff.spread = 35.0
	puff.initial_velocity_min = 1.2
	puff.initial_velocity_max = 2.4
	puff.gravity = Vector3(0.0, -3.0, 0.0)
	var fade := Curve.new()
	fade.add_point(Vector2(0.0, 0.6))
	fade.add_point(Vector2(0.3, 1.0))
	fade.add_point(Vector2(1.0, 0.0))
	puff.scale_amount_curve = fade
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(puff)
	puff.global_position = global_position + Vector3(0.0, 0.08, 0.15)
	puff.emitting = true
	get_tree().create_timer(1.0).timeout.connect(puff.queue_free)


## Jump straight to a lane (0..2). Used by the listen mode's letter cards.
func move_to_lane(lane: int) -> void:
	if current_state == PlayerState.DEAD:
		return
	_switch_lane(clampi(lane, 0, GameManager.LANE_COUNT - 1) - current_lane)


func _jump() -> void:
	if current_state == PlayerState.SLIDING:
		_end_slide()
	current_state = PlayerState.JUMPING
	vertical_velocity = JUMP_FORCE
	is_grounded = false
	_jump_anticipation_timer = 0.12
	coyote_timer.stop()
	AudioManager.play_sfx(AudioManager.sfx_jump)


func _find_nearest_ahead(group_name: String, max_range: float) -> Node:
	## Find the nearest node in a group that is AHEAD of the player (negative global Z).
	var nodes := get_tree().get_nodes_in_group(group_name)
	var best: Node = null
	var best_z: float = -99999.0
	for node in nodes:
		var z: float = node.global_position.z
		if z > 2.0:
			continue  # Already passed
		if absf(z) > max_range:
			continue  # Too far
		if z > best_z:
			best_z = z
			best = node
	return best


func _start_slide() -> void:
	if current_state == PlayerState.JUMPING:
		# Fast fall — slam down instantly when sliding mid-air
		vertical_velocity = -JUMP_FORCE * 1.5
		return

	current_state = PlayerState.SLIDING
	_slide_timer = SLIDE_DURATION
	if GameManager.is_cyberprank_theme():
		AudioManager.play_sfx(AudioManager.sfx_jump)
	else:
		AudioManager.play_sfx(AudioManager.sfx_slide, 0.1)

	# Shrink collision
	collision_shape.shape = _slide_shape
	collision_shape.position.y = SLIDE_HEIGHT / 2.0
	hit_shape.shape = _slide_shape.duplicate()
	hit_shape.position = Vector3(0.0, SLIDE_HEIGHT / 2.0, HIT_AREA_FORWARD_BIAS)

	# Tilt model forward
	player_model.rotation.x = deg_to_rad(-60)

	started_slide.emit()


func _end_slide() -> void:
	if current_state != PlayerState.SLIDING:
		return
	current_state = PlayerState.RUNNING
	_slide_timer = 0.0

	# Restore standing collision
	collision_shape.shape = _stand_shape
	collision_shape.position.y = STAND_HEIGHT / 2.0
	hit_shape.shape = _stand_shape.duplicate()
	hit_shape.position = Vector3(0.0, STAND_HEIGHT / 2.0, HIT_AREA_FORWARD_BIAS)

	# Reset model tilt
	player_model.rotation.x = 0.0

	ended_slide.emit()


func _on_land() -> void:
	if current_state == PlayerState.JUMPING:
		current_state = PlayerState.RUNNING
	vertical_velocity = 0.0
	_land_impact_timer = 0.18
	landed.emit()
	AudioManager.play_sfx(AudioManager.sfx_landing, 0.1)
	_spawn_landing_pulse()

	# Check buffered input
	if _input_buffer_slide:
		_input_buffer_slide = false
		_start_slide()


# --- Physics ---

func _apply_gravity(delta: float) -> void:
	if not is_grounded:
		var g: float = GRAVITY_UP if vertical_velocity > 0.0 else GRAVITY_DOWN
		if absf(vertical_velocity) < APEX_SPEED:
			g *= APEX_GRAVITY_SCALE
		vertical_velocity -= g * delta
		# Terminal velocity
		vertical_velocity = maxf(vertical_velocity, -50.0)
	else:
		if vertical_velocity < 0.0:
			vertical_velocity = 0.0


func _update_lane_position(delta: float) -> void:
	# Ease X to the target lane: time-based, so it feels the same at any fps.
	var weather: String = GameManager.run_weather
	var sharpness: float = LANE_SHARPNESS * float(LANE_SHARPNESS_WEATHER.get(weather, 1.0))
	position.x = lerpf(position.x, target_x, 1.0 - exp(-sharpness * delta))

	# Snap when very close
	if absf(position.x - target_x) < 0.01:
		position.x = target_x


func _update_slide(delta: float) -> void:
	if current_state != PlayerState.SLIDING:
		return
	_slide_timer -= delta
	if _slide_timer <= 0.0:
		_end_slide()


func _update_stumble(delta: float) -> void:
	if current_state != PlayerState.STUMBLE:
		return
	_stumble_timer -= delta
	if _stumble_timer <= 0.0:
		current_state = PlayerState.RUNNING


func _update_invincibility(delta: float) -> void:
	if not _is_invincible:
		return
	_invincible_timer -= delta

	# Flash effect: toggle model visibility
	if player_model:
		player_model.visible = int(_invincible_timer * 10.0) % 2 == 0

	if _invincible_timer <= 0.0:
		_is_invincible = false
		if player_model:
			player_model.visible = true


func _update_runner_presentation(delta: float) -> void:
	if player_model == null:
		return

	if _jump_anticipation_timer > 0.0:
		_jump_anticipation_timer = maxf(0.0, _jump_anticipation_timer - delta)
	if _land_impact_timer > 0.0:
		_land_impact_timer = maxf(0.0, _land_impact_timer - delta)
	if _cheer_timer > 0.0:
		_cheer_timer = maxf(0.0, _cheer_timer - delta)

	_lane_lean_impulse = lerpf(_lane_lean_impulse, 0.0, delta * 8.5)
	var lane_diff: float = target_x - position.x
	var target_roll: float = clampf(-lane_diff * 0.18, -0.24, 0.24) + _lane_lean_impulse
	var target_pitch: float = deg_to_rad(-4.0) if current_state == PlayerState.RUNNING else 0.0
	if vehicle_rig != null:
		# The vehicle leans and pitches itself (VehicleRig): keep the whole
		# model nearly level.
		target_roll *= 0.25
		target_pitch = 0.0
	var target_visual_pos := Vector3.ZERO

	if current_state == PlayerState.SLIDING:
		target_pitch = deg_to_rad(-60.0)
	elif current_state == PlayerState.JUMPING:
		target_pitch = deg_to_rad(-12.0 if vertical_velocity > 0.0 else 10.0)
	elif _land_impact_timer > 0.0:
		target_pitch = deg_to_rad(6.0 * (_land_impact_timer / 0.18))

	if _cheer_timer > 0.0 and current_state == PlayerState.RUNNING:
		var cheer: float = sin((1.0 - _cheer_timer / CHEER_DURATION) * PI)
		target_visual_pos.y += 0.32 * cheer
		target_pitch -= deg_to_rad(8.0) * cheer

	player_model.rotation.x = lerpf(player_model.rotation.x, target_pitch, delta * 10.0)
	player_model.rotation.z = lerpf(player_model.rotation.z, target_roll, delta * 10.0)
	player_model.position = player_model.position.lerp(target_visual_pos, 1.0 - exp(-12.0 * delta))

	var target_scale := Vector3.ONE
	if _jump_anticipation_timer > 0.0:
		target_scale = Vector3(1.08, 0.90, 1.08)
	elif _land_impact_timer > 0.0:
		var land_ratio: float = _land_impact_timer / 0.18
		target_scale = Vector3(1.06 + 0.05 * land_ratio, 0.86 + 0.08 * (1.0 - land_ratio), 1.06 + 0.05 * land_ratio)
	player_model.scale = player_model.scale.lerp(target_scale, delta * 12.0)

	_update_runner_shadow()
	_update_runner_fx()


# --- Collision ---

func _on_hit_area_body_entered(body: Node3D) -> void:
	_handle_collision(body)


func _on_hit_area_area_entered(area: Area3D) -> void:
	# Collectibles use Area3D with coin.gd script
	if area.is_in_group("coins"):
		if area.has_method("collect"):
			area.collect()
		else:
			# Fallback for coins without script
			var coin_type: String = area.get_meta("coin_type", "gold")
			GameManager.collect_coin(coin_type)
			area.queue_free()
		return

	_handle_collision(area)


func _handle_collision(node: Node) -> void:
	if _is_invincible or current_state == PlayerState.DEAD:
		return

	if node.is_in_group("obstacles"):
		_handle_damage_collision(node)


func _handle_damage_collision(hit_node: Node) -> void:
	hit_obstacle.emit()
	AudioManager.play_impact()
	if GameManager.consume_life():
		_take_damage(hit_node)
	else:
		_die(hit_node)


func _take_damage(hit_node: Node = null) -> void:
	if current_state == PlayerState.SLIDING:
		_end_slide()

	current_state = PlayerState.STUMBLE
	_stumble_timer = STUMBLE_DURATION
	_is_invincible = true
	_invincible_timer = HIT_INVINCIBILITY_DURATION
	vertical_velocity = 0.0
	velocity = Vector3.ZERO
	_input_buffer_jump = false
	_input_buffer_slide = false
	_buffer_timer = 0.0
	_jump_anticipation_timer = 0.0
	_land_impact_timer = 0.10
	_lane_lean_impulse = 0.0

	var hit_side: float = 0.0
	if hit_node is Node3D:
		hit_side = signf(global_position.x - (hit_node as Node3D).global_position.x)
	if is_zero_approx(hit_side):
		hit_side = 1.0 if current_lane != 2 else -1.0
	_lane_lean_impulse = 0.28 * hit_side

	if player_model:
		var tween := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(player_model, "rotation:z", deg_to_rad(-12.0 * hit_side), 0.10)
		tween.parallel().tween_property(player_model, "position:y", 0.08, 0.10)
		tween.tween_property(player_model, "rotation:z", 0.0, 0.24)
		tween.parallel().tween_property(player_model, "position:y", 0.0, 0.24)


func _die(hit_node: Node = null) -> void:
	current_state = PlayerState.DEAD
	vertical_velocity = 0.0
	velocity = Vector3.ZERO
	footstep_timer.stop()
	coyote_timer.stop()
	_slide_timer = 0.0
	_stumble_timer = 0.0
	_jump_anticipation_timer = 0.0
	_land_impact_timer = 0.0
	_lane_lean_impulse = 0.0

	# Restore the standing collider so the collapsed body reads cleanly on the road.
	collision_shape.shape = _stand_shape
	collision_shape.position.y = STAND_HEIGHT / 2.0
	hit_shape.shape = _stand_shape.duplicate()
	hit_shape.position = Vector3(0.0, STAND_HEIGHT / 2.0, HIT_AREA_FORWARD_BIAS)

	# Collapse sideways onto the road instead of flipping out of frame.
	var side_dir: float = 0.65
	if current_lane == 0:
		side_dir = 1.0
	elif current_lane == 2:
		side_dir = -1.0
	var fallen_position := player_model.position + Vector3(0.16 * side_dir, 0.08, 0.18)
	var fallen_rotation := Vector3(deg_to_rad(6.0), 0.0, deg_to_rad(86.0 * side_dir))
	var tween: Tween = create_tween()
	tween.tween_property(player_model, "rotation", fallen_rotation, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(player_model, "position", fallen_position, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(player_model, "scale", Vector3.ONE, 0.2)


func _on_game_over() -> void:
	if current_state != PlayerState.DEAD:
		if plane_rig != null:
			current_state = PlayerState.DEAD
			plane_rig.call("crash")
			return
		_die()


func _on_footstep_timer_timeout() -> void:
	if current_state == PlayerState.RUNNING and is_grounded and GameManager.is_playing() and vehicle_rig == null:
		AudioManager.play_footstep()
		# Adjust footstep speed based on game speed
		var speed_ratio: float = GameManager.get_speed_ratio()
		footstep_timer.wait_time = lerpf(0.35, 0.2, speed_ratio)


# --- Giant Rock / Double-Tap Blast ---

func _ensure_player_visible() -> void:
	# If PlayerModel already has children (e.g. GLB model dragged in), skip
	if player_model.get_child_count() > 0:
		return

	var visual_scale: float = _get_player_visual_scale()
	var runner_visual := _build_runner_visual()
	if runner_visual:
		player_model.add_child(runner_visual)
		runner_visual.rotation.y = PI
		runner_visual.scale = Vector3.ONE * visual_scale
		return

	# Last fallback: simple capsule
	var body_mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.3
	capsule.height = 1.0
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.25, 0.55, 0.85)
	body_mat.roughness = 0.6
	capsule.material = body_mat
	body_mesh.mesh = capsule
	body_mesh.position.y = 0.6
	player_model.add_child(body_mesh)

	var head_mesh := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.92, 0.78, 0.65)
	head_mat.roughness = 0.5
	sphere.material = head_mat
	head_mesh.mesh = sphere
	head_mesh.position.y = 1.25
	player_model.add_child(head_mesh)


func _setup_runner_fx() -> void:
	if _runner_shadow == null:
		_runner_shadow = MeshInstance3D.new()
		_runner_shadow.name = "RunnerShadow"
		var shadow_mesh := CylinderMesh.new()
		shadow_mesh.top_radius = 0.34
		shadow_mesh.bottom_radius = 0.44
		shadow_mesh.height = 0.03
		_runner_shadow_material = StandardMaterial3D.new()
		_runner_shadow_material.albedo_color = Color(0.01, 0.03, 0.05, 0.28) if GameManager.is_cyberprank_theme() else Color(0.0, 0.0, 0.0, 0.22)
		_runner_shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_runner_shadow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_runner_shadow_material.no_depth_test = false
		shadow_mesh.material = _runner_shadow_material
		_runner_shadow.mesh = shadow_mesh
		_runner_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_runner_shadow)

	if _movement_dust == null and ResourceLoader.exists("res://scripts/vfx/dust_vfx.gd"):
		var dust := CPUParticles3D.new()
		dust.name = "MovementDust"
		dust.set_script(DustVFXScript)
		add_child(dust)
		_movement_dust = dust
		call_deferred("_tune_runner_dust")

	if GameManager.is_cyberprank_theme() and _cyber_trail == null:
		_cyber_trail = _create_cyber_trail_fx()
		player_model.add_child(_cyber_trail)


func _tune_runner_dust() -> void:
	if _movement_dust == null or not is_instance_valid(_movement_dust):
		return
	if GameManager.is_cyberprank_theme():
		_movement_dust.color = Color(0.18, 0.92, 1.0, 0.28)
		if _movement_dust.color_ramp:
			_movement_dust.color_ramp = _make_runner_gradient_texture(Color(0.88, 0.26, 1.0, 0.55), Color(0.12, 0.90, 1.0, 0.0)).gradient
	else:
		_movement_dust.color = Color(0.65, 0.55, 0.40, 0.35)


func _create_cyber_trail_fx() -> CPUParticles3D:
	var trail := CPUParticles3D.new()
	trail.name = "CyberTrail"
	trail.amount = 10
	trail.lifetime = 0.34
	trail.one_shot = false
	trail.explosiveness = 0.0
	trail.randomness = 0.24
	trail.fixed_fps = 30
	trail.position = Vector3(0.0, 0.48, 0.42)
	trail.emitting = false

	trail.direction = Vector3(0.0, 0.04, 1.0)
	trail.spread = 16.0
	trail.initial_velocity_min = 0.35
	trail.initial_velocity_max = 0.95
	trail.gravity = Vector3(0.0, 0.0, 0.0)
	trail.damping_min = 3.0
	trail.damping_max = 4.5
	trail.scale_amount_min = 0.35
	trail.scale_amount_max = 0.72
	trail.color = Color(0.16, 0.92, 1.0, 0.34)
	trail.color_ramp = _make_runner_gradient_texture(Color(0.88, 0.24, 1.0, 0.55), Color(0.14, 0.92, 1.0, 0.0)).gradient

	var quad := QuadMesh.new()
	quad.size = Vector2(0.10, 0.24)
	var draw_material := StandardMaterial3D.new()
	draw_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_material.vertex_color_use_as_albedo = true
	draw_material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	draw_material.no_depth_test = false
	quad.material = draw_material
	trail.mesh = quad

	return trail


func _make_runner_gradient_texture(start_color: Color, end_color: Color) -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.set_color(0, start_color)
	gradient.add_point(0.45, Color(
		lerpf(start_color.r, end_color.r, 0.4),
		lerpf(start_color.g, end_color.g, 0.4),
		lerpf(start_color.b, end_color.b, 0.4),
		lerpf(start_color.a, end_color.a, 0.4)
	))
	gradient.set_color(gradient.get_point_count() - 1, end_color)
	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	return texture


func _update_runner_shadow() -> void:
	if _runner_shadow == null or not is_instance_valid(_runner_shadow):
		return
	var height_ratio: float = clampf(global_position.y / 2.4, 0.0, 1.0)
	_runner_shadow.position = Vector3(0.0, -global_position.y + 0.025, 0.12)
	var shadow_scale: float = lerpf(1.0, 0.62, height_ratio)
	_runner_shadow.scale = Vector3(shadow_scale, 1.0, shadow_scale)
	if _runner_shadow_material:
		var base_alpha: float = 0.34 if GameManager.is_cyberprank_theme() else 0.22
		_runner_shadow_material.albedo_color.a = lerpf(base_alpha, 0.07, height_ratio)


func _update_runner_fx() -> void:
	if _movement_dust and is_instance_valid(_movement_dust):
		_movement_dust.visible = current_state != PlayerState.DEAD

	if _cyber_trail and is_instance_valid(_cyber_trail):
		var should_emit: bool = GameManager.is_playing() and current_state in [PlayerState.RUNNING, PlayerState.JUMPING, PlayerState.SLIDING]
		_cyber_trail.emitting = should_emit
		_cyber_trail.speed_scale = lerpf(0.85, 1.4, GameManager.get_speed_ratio())
		_cyber_trail.visible = current_state != PlayerState.DEAD


func _spawn_landing_pulse(tint: Color = Color(0, 0, 0, 0)) -> void:
	var pulse := MeshInstance3D.new()
	var ring := CylinderMesh.new()
	ring.top_radius = 0.18
	ring.bottom_radius = 0.22
	ring.height = 0.018
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(0.18, 0.92, 1.0, 0.42) if GameManager.is_cyberprank_theme() else Color(0.78, 0.64, 0.42, 0.30)
	if tint.a > 0.0:
		material.albedo_color = tint
	material.emission_enabled = GameManager.is_cyberprank_theme()
	material.emission = Color(0.86, 0.26, 1.0, 1.0)
	material.emission_energy_multiplier = 1.4
	ring.material = material
	pulse.mesh = ring
	pulse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pulse.position = Vector3(0.0, -global_position.y + 0.03, 0.04)
	add_child(pulse)

	var tween := create_tween()
	tween.tween_property(pulse, "scale", Vector3(4.4, 1.0, 4.4), 0.26).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(pulse, "position:y", pulse.position.y + 0.04, 0.26)
	var pulse_alpha := material.albedo_color.a
	tween.parallel().tween_method(func(alpha: float):
		material.albedo_color.a = alpha
	, pulse_alpha, 0.0, 0.26)
	tween.tween_callback(pulse.queue_free)


func _build_runner_visual() -> Node3D:
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	var scene_paths: Array[String] = [player_profile.get("base_scene_path", PLAYER_BASE_SCENE_PATH)]
	for fallback_path in _to_string_array(player_profile.get("fallback_scene_paths", [])):
		scene_paths.append(fallback_path)

	for scene_path in scene_paths:
		if not ResourceLoader.exists(scene_path):
			continue

		var base_scene := load(scene_path) as PackedScene
		if base_scene == null:
			continue

		var visual_root := base_scene.instantiate() as Node3D
		if visual_root == null:
			continue
		visual_root.name = "VisualRig"

		var extra_paths: Array[String] = _to_string_array(player_profile.get("extra_anim_scene_paths", PLAYER_EXTRA_ANIM_SCENE_PATHS))
		if scene_path == PLAYER_BASE_SCENE_PATH and extra_paths.is_empty():
			extra_paths = PLAYER_EXTRA_ANIM_SCENE_PATHS
		_merge_extra_animations(visual_root, extra_paths)

		if not _candidate_supports_gameplay_animation(visual_root):
			visual_root.queue_free()
			continue

		var style: String = player_profile.get("style", "nature_gradient")
		if style == "bd_outfit":
			# Bangladeshi outfits only fit their own model, not the fallback rig.
			if scene_path == str(player_profile.get("base_scene_path", "")):
				PlayerOutfitsScript.apply(visual_root, str(player_profile.get("outfit", "")))
		else:
			_apply_runner_palette(visual_root, style)
		return visual_root

	return null


func _merge_extra_animations(model: Node3D, extra_paths: Array = PLAYER_EXTRA_ANIM_SCENE_PATHS) -> void:
	var dest_player := _find_anim_player(model)
	if dest_player == null:
		return

	if not dest_player.has_animation_library(""):
		dest_player.add_animation_library("", AnimationLibrary.new())
	var dest_lib := dest_player.get_animation_library("")

	for path in extra_paths:
		if not ResourceLoader.exists(path):
			continue
		var anim_scene := load(path) as PackedScene
		if anim_scene == null:
			continue
		var anim_root := anim_scene.instantiate()
		var src_player := _find_anim_player(anim_root)
		if src_player:
			for lib_name in src_player.get_animation_library_list():
				var src_lib := src_player.get_animation_library(lib_name)
				if src_lib == null:
					continue
				for anim_name in src_lib.get_animation_list():
					if not dest_lib.has_animation(anim_name):
						dest_lib.add_animation(anim_name, src_lib.get_animation(anim_name))
		anim_root.queue_free()


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var result := _find_anim_player(child)
		if result:
			return result
	return null


func _candidate_supports_gameplay_animation(node: Node3D) -> bool:
	var anim_player := _find_anim_player(node)
	if anim_player == null:
		return false
	if anim_player.get_animation_list().is_empty():
		return false

	return (
		_animation_list_has_any(anim_player, PLAYER_IDLE_ANIM_OPTIONS)
		and _animation_list_has_any(anim_player, PLAYER_RUN_ANIM_OPTIONS)
		and _animation_list_has_any(anim_player, PLAYER_JUMP_ANIM_OPTIONS)
	)


func _animation_list_has_any(anim_player: AnimationPlayer, anim_names: Array[String]) -> bool:
	for anim_name in anim_names:
		if anim_player.has_animation(anim_name):
			return true
	return false


func _to_string_array(value: Variant) -> Array[String]:
	var result: Array[String] = []
	if value is Array:
		for item in value:
			result.append(str(item))
	return result


func _find_node_recursive(node: Node, node_name: String) -> Node:
	if node.name == node_name:
		return node
	for child in node.get_children():
		var found := _find_node_recursive(child, node_name)
		if found:
			return found
	return null


func _apply_runner_palette(node: Node, style: String = "nature_gradient") -> void:
	if style == "nature_passthrough":
		return
	var cyber_palette: Dictionary = {}
	if style == "cyber_mech":
		cyber_palette = _get_cyber_runner_palette()
	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh:
			var mesh_name := mesh_instance.name.to_lower()
			for surface_idx in mesh_instance.mesh.get_surface_count():
				var active_material := mesh_instance.get_active_material(surface_idx)
				var tinted_material: StandardMaterial3D = null
				if active_material is StandardMaterial3D:
					tinted_material = (active_material as StandardMaterial3D).duplicate()
				else:
					tinted_material = StandardMaterial3D.new()

				match style:
					"cyber_mech":
						if mesh_name.contains("mannequin"):
							mesh_instance.set_surface_override_material(surface_idx, _create_cyber_gradient_material(tinted_material, cyber_palette))
							continue
						_apply_cyber_material_tint(tinted_material, mesh_name, cyber_palette)
					_:
						if mesh_name.contains("hair") or mesh_name.contains("eyebrow"):
							tinted_material.albedo_color = Color(0.22, 0.15, 0.10, 1.0)
							tinted_material.roughness = 0.95
						elif mesh_name.contains("eyes"):
							tinted_material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
						elif mesh_name.contains("mannequin"):
							mesh_instance.set_surface_override_material(surface_idx, _create_nature_gradient_material(tinted_material))
							continue
						else:
							tinted_material.albedo_color = Color(0.86, 0.89, 0.82, 1.0)
							tinted_material.roughness = maxf(tinted_material.roughness, 0.9)

				mesh_instance.set_surface_override_material(surface_idx, tinted_material)
	for child in node.get_children():
		_apply_runner_palette(child, style)


func _apply_cyber_material_tint(material: StandardMaterial3D, mesh_name: String, cyber_palette: Dictionary = {}) -> void:
	var accent: Color = cyber_palette.get("accent", Color(0.72, 0.26, 1.0, 1.0))
	var glow: Color = cyber_palette.get("glow", Color(0.16, 0.96, 1.0, 1.0))
	var metal_light: Color = cyber_palette.get("metal_light", Color(0.82, 0.95, 1.0, 1.0))
	var metal_mid: Color = cyber_palette.get("metal_mid", Color(0.34, 0.54, 0.68, 1.0))
	var metal_dark: Color = cyber_palette.get("metal_dark", Color(0.08, 0.12, 0.18, 1.0))
	var has_albedo_texture: bool = material.albedo_texture != null

	material.roughness = minf(material.roughness if material.roughness > 0.0 else 0.42, 0.34)
	material.metallic = maxf(material.metallic, 0.62)

	if mesh_name.contains("eye") or mesh_name.contains("visor") or mesh_name.contains("glass"):
		material.albedo_color = accent.lightened(0.15)
		material.emission_enabled = true
		material.emission = glow
		material.emission_energy_multiplier = 3.6
		return

	if mesh_name.contains("weapon") or mesh_name.contains("blade") or mesh_name.contains("gun"):
		material.albedo_color = accent.darkened(0.15)
		material.emission_enabled = true
		material.emission = glow
		material.emission_energy_multiplier = 0.95
		return

	if mesh_name.contains("joint") or mesh_name.contains("wheel") or mesh_name.contains("hinge") or mesh_name.contains("engine"):
		material.albedo_color = metal_dark.lightened(0.10)
		material.emission_enabled = true
		material.emission = glow.darkened(0.35)
		material.emission_energy_multiplier = 0.18
		return

	if has_albedo_texture:
		material.albedo_color = Color(1.0, 1.0, 1.0, 1.0)
	else:
		var body_color := metal_light
		if mesh_name.contains("arm") or mesh_name.contains("leg") or mesh_name.contains("body") or mesh_name.contains("torso") or mesh_name.contains("shoulder") or mesh_name.contains("chest"):
			body_color = metal_mid.lerp(metal_light, 0.45)
		material.albedo_color = body_color

	material.emission_enabled = true
	material.emission = glow.lerp(accent, 0.25)
	material.emission_energy_multiplier = 0.34 if has_albedo_texture else 0.56


func _create_nature_gradient_material(source_material: StandardMaterial3D) -> Material:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 bottom_color : source_color = vec4(0.26, 0.33, 0.18, 1.0);
uniform vec4 mid_color : source_color = vec4(0.42, 0.56, 0.28, 1.0);
uniform vec4 top_color : source_color = vec4(0.74, 0.82, 0.52, 1.0);
uniform float gradient_height = 1.8;
uniform float roughness_value = 0.9;

void fragment() {
	float h = clamp((VERTEX.y + 0.35) / gradient_height, 0.0, 1.0);
	vec3 low_mid = mix(bottom_color.rgb, mid_color.rgb, smoothstep(0.0, 0.55, h));
	vec3 final_color = mix(low_mid, top_color.rgb, smoothstep(0.45, 1.0, h));
	ALBEDO = final_color;
	ROUGHNESS = roughness_value;
}
"""

	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("roughness_value", maxf(source_material.roughness, 0.88))
	return material


func _create_cyber_gradient_material(source_material: StandardMaterial3D, cyber_palette: Dictionary = {}) -> Material:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 bottom_color : source_color = vec4(0.05, 0.10, 0.18, 1.0);
uniform vec4 mid_color : source_color = vec4(0.10, 0.55, 0.72, 1.0);
uniform vec4 top_color : source_color = vec4(0.78, 0.24, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.18, 0.94, 1.0, 1.0);
uniform float gradient_height = 1.8;
uniform float roughness_value = 0.24;
uniform float metallic_value = 0.65;
uniform float glow_energy = 1.7;

void fragment() {
	float h = clamp((VERTEX.y + 0.35) / gradient_height, 0.0, 1.0);
	vec3 low_mid = mix(bottom_color.rgb, mid_color.rgb, smoothstep(0.0, 0.55, h));
	vec3 final_color = mix(low_mid, top_color.rgb, smoothstep(0.45, 1.0, h));
	ALBEDO = final_color;
	ROUGHNESS = roughness_value;
	METALLIC = metallic_value;
	EMISSION = mix(mid_color.rgb, glow_color.rgb, smoothstep(0.35, 1.0, h)) * glow_energy;
}
"""

	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("bottom_color", cyber_palette.get("metal_dark", Color(0.05, 0.10, 0.18, 1.0)))
	material.set_shader_parameter("mid_color", cyber_palette.get("metal_mid", Color(0.10, 0.55, 0.72, 1.0)))
	material.set_shader_parameter("top_color", cyber_palette.get("accent", Color(0.78, 0.24, 1.0, 1.0)))
	material.set_shader_parameter("glow_color", cyber_palette.get("glow", Color(0.18, 0.94, 1.0, 1.0)))
	material.set_shader_parameter("roughness_value", minf(source_material.roughness, 0.28))
	return material


func _get_cyber_runner_palette() -> Dictionary:
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	var accent: Color = player_profile.get("color", Color(0.72, 0.26, 1.0, 1.0))
	var glow: Color = accent.lerp(Color(0.12, 0.96, 1.0, 1.0), 0.58)
	return {
		"accent": accent,
		"glow": glow,
		"metal_light": Color(0.86, 0.94, 1.0, 1.0),
		"metal_mid": Color(0.20, 0.34, 0.46, 1.0).lerp(accent, 0.18),
		"metal_dark": Color(0.04, 0.08, 0.12, 1.0).lerp(accent, 0.06),
	}


func _get_player_visual_scale() -> float:
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	return player_profile.get("visual_scale", PLAYER_VISUAL_SCALE)
