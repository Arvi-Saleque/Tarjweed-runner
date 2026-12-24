extends Node3D
## CameraRig - a calm, smooth 3rd-person follow camera for the runner.
## Placed as a child of Player but set to top_level=true so it moves independently.
##
## Built for young children: every movement is eased with a time-based
## curve (the same feel at 30 or 60 fps), the camera follows only part of a
## lane change and part of a jump (so the hero visibly moves inside the
## picture), a landing gives a tiny dip, and a shake is a soft wobble,
## never a jitter. The field of view widens only a little with speed.

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

# --- Camera Offset ---
@export var offset: Vector3 = Vector3(0.0, 3.0, 5.5)
@export var look_ahead: Vector3 = Vector3(0.0, 1.0, -5.0)  # Point the camera looks at (relative to player)

# --- Smoothing (sharpness: higher = quicker, time-based) ---
@export var follow_sharpness_x: float = 6.0
@export var follow_sharpness_y: float = 5.0
@export var look_sharpness: float = 9.0
## How much of a lane change the camera follows (0..1).
@export var lane_follow: float = 0.55
## How much of a jump the camera follows (0..1): less, so the jump reads.
@export var jump_follow: float = 0.35
@export var lane_tilt_amount: float = 1.2  # Degrees of roll per metre still to travel
@export var lane_tilt_sharpness: float = 6.0

# --- FOV ---
@export var base_fov: float = 65.0
@export var max_fov: float = 73.0
@export var fov_sharpness: float = 3.0

# --- Shake (a soft wobble) ---
var _shake_intensity: float = 0.0
var _shake_decay: float = 5.0
var _shake_time: float = 0.0
var _shake_offset: Vector3 = Vector3.ZERO

# --- Landing dip (a small spring) ---
var _dip: float = 0.0
var _dip_velocity: float = 0.0

# --- References ---
var _camera: Camera3D
var _player: CharacterBody3D
var _target_position: Vector3
var _target_fov: float
## A short widening of the view (the letters game's dash after a right answer).
var _fov_kick: float = 0.0
## Extreme: how strong camera shakes are (0 off .. 1 full, a player setting)
## and a lean into the bends of the road (radians).
var shake_scale: float = 1.0
var extreme_roll: float = 0.0
var _roll: float = 0.0
## Extreme: where the road goes ahead (sideways, up), to look into turns.
var extreme_look: Vector2 = Vector2.ZERO
## How much of the player's height the view follows (the plane: most of it).
var look_follow: float = 0.5
var _look: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("camera_rig")
	# Adventure modes: a vehicle wants the camera a little higher and back.
	if GameManager.is_adventure_world():
		offset = AdventureMode.camera_offset()
		look_ahead = AdventureMode.camera_look()
	if GameManager.is_listen_mode():
		# The letters hang over the road: the view goes up with a jump, so that the
		# hero's head never comes before them.
		jump_follow = 0.9
		look_follow = 0.9
		follow_sharpness_y = 9.0
	if AdventureMode.is_plane():
		jump_follow = 0.85
		look_follow = 0.85
		lane_follow = 0.62
	_player = get_parent() as CharacterBody3D
	_camera = $Camera3D as Camera3D

	if not _camera:
		push_error("CameraRig: No Camera3D child found!")
		return

	# Initialize position immediately (no easing on the first frame)
	if _player:
		var player_pos: Vector3 = _player.global_position
		global_position = Vector3(player_pos.x * lane_follow, player_pos.y * jump_follow + offset.y, player_pos.z + offset.z)
		_target_position = global_position

	_target_fov = base_fov
	_camera.fov = base_fov

	# Connect game signals
	GameManager.game_over_triggered.connect(_on_game_over)
	if _player.has_signal("hit_obstacle"):
		_player.hit_obstacle.connect(_on_player_hit)
	if _player.has_signal("landed"):
		_player.landed.connect(_on_player_landed)
	if _player.has_signal("bumped"):
		_player.bumped.connect(_on_player_bumped)


func _process(delta: float) -> void:
	if not _player or not _camera:
		return
	delta = minf(delta, 0.1)

	_update_follow(delta)
	_update_dip(delta)
	_update_fov(delta)
	_update_shake(delta)
	_apply_camera_transform(delta)


## 1 - e^(-k*dt): the share of the way to move this frame, the same at any fps.
static func _ease(sharpness: float, delta: float) -> float:
	return 1.0 - exp(-sharpness * delta)


func _update_follow(delta: float) -> void:
	var player_pos: Vector3 = _player.global_position

	_target_position = Vector3(
		player_pos.x * lane_follow,
		player_pos.y * jump_follow + offset.y,
		player_pos.z + offset.z
	)

	global_position.x = lerpf(global_position.x, _target_position.x, _ease(follow_sharpness_x, delta))
	global_position.y = lerpf(global_position.y, _target_position.y, _ease(follow_sharpness_y, delta))
	global_position.z = _target_position.z


func _update_dip(delta: float) -> void:
	var stiffness := 90.0
	var damping := 13.0
	_dip_velocity += (-stiffness * _dip - damping * _dip_velocity) * delta
	_dip += _dip_velocity * delta


func _update_fov(delta: float) -> void:
	# FOV widens a little with speed for a sense of pace (kept small for comfort)
	var speed_ratio: float = GameManager.get_speed_ratio()
	_target_fov = lerpf(base_fov, max_fov, speed_ratio)
	_fov_kick = move_toward(_fov_kick, 0.0, 7.0 * delta)
	_camera.fov = lerpf(_camera.fov, _target_fov + _fov_kick, _ease(fov_sharpness, delta))


## Widen the view for a moment (eases back by itself).
func kick_fov(amount: float = 5.0) -> void:
	_fov_kick = maxf(_fov_kick, minf(amount, 6.0))


func _update_shake(delta: float) -> void:
	if _shake_intensity > 0.005:
		_shake_time += delta
		# A smooth wobble from a few sines, never random per-frame jitter.
		_shake_offset = Vector3(
			sin(_shake_time * 31.0) * 0.6 + sin(_shake_time * 17.0) * 0.4,
			sin(_shake_time * 27.0 + 1.3) * 0.6 + sin(_shake_time * 13.0) * 0.4,
			0.0
		) * _shake_intensity
		_shake_intensity *= exp(-_shake_decay * delta)
	else:
		_shake_offset = Vector3.ZERO
		_shake_intensity = 0.0


func _apply_camera_transform(delta: float) -> void:
	# Look ahead along the path; only half of a jump tips the view up.
	var player_pos: Vector3 = _player.global_position
	var look_target: Vector3 = Vector3(player_pos.x * 0.8, player_pos.y * look_follow, player_pos.z) + look_ahead
	_look = _look.lerp(extreme_look, _ease(2.0, delta))
	look_target += Vector3(_look.x, _look.y, 0.0)

	_camera.global_position = global_position + _shake_offset + Vector3(0.0, _dip, 0.0)

	# Smooth look
	var current_basis: Basis = _camera.global_transform.basis
	_camera.look_at(look_target, Vector3.UP)
	var target_basis: Basis = _camera.global_transform.basis
	_camera.global_transform.basis = current_basis.slerp(target_basis, _ease(look_sharpness, delta)).orthonormalized()

	# Lane tilt: a slight roll while the player is still moving across
	var lane_offset: float = _player.position.x - _player.target_x
	var tilt_angle: float = deg_to_rad(clampf(lane_offset * lane_tilt_amount, -2.5, 2.5))
	_roll = lerpf(_roll, extreme_roll, _ease(2.5, delta))
	_camera.rotation.z = lerpf(_camera.rotation.z, tilt_angle + _roll, _ease(lane_tilt_sharpness, delta))


# --- Public API ---

func shake(intensity: float = 0.3, decay: float = 5.0) -> void:
	if shake_scale <= 0.0:
		return
	_shake_intensity = maxf(_shake_intensity, intensity * shake_scale)
	_shake_decay = decay
	_shake_time = randf() * 10.0


## A tiny downward nudge, e.g. a landing (springs back by itself).
func dip(amount: float = 0.12) -> void:
	_dip_velocity -= amount * 9.0


func set_offset(new_offset: Vector3, _lerp_speed: float = 3.0) -> void:
	offset = new_offset


# --- Signal Callbacks ---

func _on_player_hit() -> void:
	shake(0.25, 4.0)


func _on_player_landed() -> void:
	dip(0.10)


func _on_player_bumped() -> void:
	shake(0.08, 6.0)
	dip(0.06)


func _on_game_over() -> void:
	shake(0.2, 3.0)
	# Gentle zoom in at the end
	var tween: Tween = create_tween()
	tween.tween_property(self, "offset", Vector3(0.0, 2.4, 4.2), 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
