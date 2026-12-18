extends Node3D
## VehicleRig - puts the child's hero into a car, a bike or a boat for the
## adventure modes and makes the vehicle feel alive, arcade style (no real
## physics):
##   - wheels turn with the speed, front wheels and handlebars turn a little
##     into a lane change, the body leans (a bike leans most) and bounces a
##     little on its springs, and squashes softly after a hop;
##   - pedals turn and the legs pedal on a bicycle or a rickshaw;
##   - a boat rocks on small waves, dips its bow into a turn, leaves a white
##     wake on the water behind it and the hero dips the paddle left and
##     right; a sail sways in the wind;
##   - the hero sits in the seat (SeatedPose) and keeps the outfit the child
##     chose.
## Lives under the player's PlayerModel, so the player's own lean, hop and
## squash move the vehicle and the hero together. The learning game does
## not know about any of this.

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const SeatedPoseScript = preload("res://scripts/adventure/seated_pose.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const ExtremeGarage = preload("res://scripts/extreme/extreme_garage.gd")

const WHEEL_RADIUS: float = 0.34
const MODE_SCALE: Dictionary = {"car": 1.15, "bike": 1.08, "boat": 1.3}
## How far down the hero's hips are from the hero's origin when standing
## (measured from the rig; used if the skeleton can't be read).
const FALLBACK_HIP_HEIGHT: float = 0.52

var info: Dictionary = {}
## Speed used outside a run (garage and home previews).
var preview_speed: float = 2.5
var vehicle: Node3D
var mode: String = ""
var _player: Node3D
var _hero: Node3D
var _pose: SkeletonModifier3D
var _wheels: Array = []
var _steer: Array = []
var _pedals: Node3D
var _paddle: Node3D
var _sail: Node3D
var _wake: CPUParticles3D
var _bow_splash: CPUParticles3D
var _time: float = 0.0
var _hop: float = 0.0
var _paddle_phase: float = 0.0
var _boost: float = 0.0
var _scroll: float = 0.0


## Builds the vehicle for the run (from the garage) and seats the hero.
func setup(player: Node3D, player_model: Node3D, preview_info: Dictionary = {}) -> void:
	name = "VehicleRig"
	_player = player
	info = preview_info
	if info.is_empty():
		# Extreme has its own garage (every ride open, nobody riding on it).
		if GameManager.is_extreme_mode() and ExtremeGarage.has_garage(AdventureMode.get_mode()):
			info = ExtremeGarage.current(AdventureMode.get_mode())
		if info.is_empty():
			info = VehicleCatalog.current()
	mode = str(info.get("mode", AdventureMode.get_mode()))
	vehicle = ExtremeGarage.build(info) if bool(info.get("extreme_garage", false)) else VehicleBuilder.build(info)
	# Kid-sized vehicles look a little bigger next to the (big-headed) hero.
	vehicle.scale = Vector3.ONE * float(MODE_SCALE.get(mode, 1.0))
	add_child(vehicle)
	_wheels = vehicle.get_meta("wheels", [])
	_steer = vehicle.get_meta("steer", [])
	_pedals = (vehicle.get_meta("pedals") if vehicle.has_meta("pedals") else null)
	_paddle = (vehicle.get_meta("paddle") if vehicle.has_meta("paddle") else null)
	_sail = (vehicle.get_meta("sail") if vehicle.has_meta("sail") else null)
	if player_model:
		player_model.add_child(self)
		_seat_hero(player_model)
	if mode == AdventureMode.BOAT:
		_build_wake()
	if _player:
		var shadow := _player.get_node_or_null("RunnerShadow") as Node3D
		if shadow:
			shadow.visible = mode != AdventureMode.BOAT
			shadow.scale = Vector3(2.4, 1.0, 3.6) if mode == AdventureMode.CAR else Vector3(1.3, 1.0, 2.6)


## Moves the hero's model into the seat and bends it into the riding pose.
func _seat_hero(player_model: Node3D) -> void:
	_hero = player_model.get_node_or_null("VisualRig") as Node3D
	if _hero == null:
		for child in player_model.get_children():
			if child != self and child is Node3D:
				_hero = child
				break
	if _hero == null:
		return
	if bool(vehicle.get_meta("closed", false)):
		# A closed car (Extreme's Car Kit cars): the driver is inside.
		_hero.visible = false
		return
	var seat: Vector3 = vehicle.get_meta("seat", Vector3(0, 0.8, 0)) * vehicle.scale.x
	var hip := _hip_height()
	_hero.position = Vector3(seat.x, seat.y - hip, seat.z)
	var skeleton := _find_skeleton(_hero)
	if skeleton:
		_pose = SeatedPoseScript.new()
		_pose.name = "SeatedPose"
		_pose.set("pose", str(vehicle.get_meta("pose", "drive")))
		skeleton.add_child(_pose)


func _hip_height() -> float:
	var skeleton := _find_skeleton(_hero)
	if skeleton == null:
		return FALLBACK_HIP_HEIGHT
	var idx := skeleton.find_bone("Hips")
	if idx < 0:
		return FALLBACK_HIP_HEIGHT
	var hips_local: Vector3 = skeleton.get_bone_global_rest(idx).origin
	# From the skeleton up to the hero's root, with the hero's own scale.
	var xform := Transform3D.IDENTITY
	var node: Node = skeleton
	while node != null and node != _hero:
		if node is Node3D:
			xform = (node as Node3D).transform * xform
		node = node.get_parent()
	xform = Transform3D(Basis().scaled(_hero.scale), Vector3.ZERO) * xform
	return maxf(0.2, (xform * hips_local).y)


static func _find_skeleton(node: Node) -> Skeleton3D:
	if node == null:
		return null
	if node is Skeleton3D:
		return node
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found:
			return found
	return null


func _build_wake() -> void:
	if GraphicsSettings.get_level() == "low":
		return
	_wake = _foam_particles(36, 1.6, Vector2(0.55, 0.30))
	var half: float = float(vehicle.get_meta("boat_length", 3.0)) * 0.5
	_wake.position = Vector3(0, 0.03, half * float(MODE_SCALE["boat"]))
	_wake.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_wake.emission_box_extents = Vector3(0.35, 0.0, 0.1)
	add_child(_wake)
	_bow_splash = _foam_particles(14, 0.5, Vector2(0.22, 0.22))
	_bow_splash.position = Vector3(0, 0.12, -half * 0.9 * float(MODE_SCALE["boat"]))
	_bow_splash.spread = 60.0
	_bow_splash.gravity = Vector3(0, -6.0, 0)
	add_child(_bow_splash)


func _foam_particles(amount: int, lifetime: float, size: Vector2) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.local_coords = false
	p.direction = Vector3(0, 0, 1)
	p.spread = 22.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 6.0
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.5
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 1.6))
	p.scale_amount_curve = curve
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.75))
	ramp.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = size
	quad.orientation = PlaneMesh.FACE_Y
	# A soft round blob of foam, not a square.
	var soft := Gradient.new()
	soft.set_color(0, Color(1, 1, 1, 1))
	soft.set_color(1, Color(1, 1, 1, 0))
	soft.add_point(0.55, Color(1, 1, 1, 0.7))
	var blob := GradientTexture2D.new()
	blob.gradient = soft
	blob.fill = GradientTexture2D.FILL_RADIAL
	blob.fill_from = Vector2(0.5, 0.5)
	blob.fill_to = Vector2(1.0, 0.5)
	blob.width = 32
	blob.height = 32
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = blob
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(0.95, 0.98, 1.0)
	quad.material = mat
	p.mesh = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## A hop (car and bike over a bump): squash on landing.
func on_landed() -> void:
	_hop = 1.0


## The boat's paddle push (the boost button): faster strokes for a moment.
func paddle_boost() -> void:
	_boost = 1.0
	if _bow_splash:
		_bow_splash.restart()


func _process(delta: float) -> void:
	if vehicle == null:
		return
	var playing := GameManager.is_playing()
	var speed: float = GameManager.current_speed if playing else 0.0
	if not playing and not is_instance_valid(_player):
		speed = preview_speed   # garage and home previews
	_time += delta
	_hop = maxf(0.0, _hop - delta * 3.0)
	_boost = maxf(0.0, _boost - delta * 0.8)

	var lane_diff := 0.0
	if _player and "target_x" in _player:
		lane_diff = float(_player.get("target_x")) - _player.position.x
	var steer_amount := clampf(lane_diff * 0.5, -1.0, 1.0)

	for wheel in _wheels:
		if is_instance_valid(wheel):
			(wheel as Node3D).rotation.x -= speed / WHEEL_RADIUS * delta
	for node in _steer:
		if is_instance_valid(node):
			var n := node as Node3D
			n.rotation.y = lerpf(n.rotation.y, steer_amount * 0.35, 1.0 - exp(-10.0 * delta))
	if _pedals:
		_pedals.rotation.x -= speed * 1.1 * delta
	if _pose:
		_pose.set("steer", steer_amount)
		if _pedals:
			_pose.set("pedal_phase", fposmod(-_pedals.rotation.x / TAU, 1.0))

	match mode:
		AdventureMode.BOAT:
			_animate_boat(delta, speed, steer_amount)
		AdventureMode.BIKE:
			# Bikes lean into the turn; a soft wobble while riding.
			vehicle.rotation.z = lerpf(vehicle.rotation.z, -steer_amount * 0.22, 1.0 - exp(-8.0 * delta))
			vehicle.position.y = 0.012 * sin(_time * 9.0) * clampf(speed / 6.0, 0.0, 1.0) - 0.05 * _hop
		_:
			# Car: springs bob a little, body rolls out of the turn a bit,
			# and squashes after a hop.
			var bob := 0.015 * sin(_time * 11.0) + 0.01 * sin(_time * 17.0 + 1.3)
			vehicle.position.y = bob * clampf(speed / 6.0, 0.0, 1.0) - 0.07 * _hop
			vehicle.rotation.z = lerpf(vehicle.rotation.z, steer_amount * 0.06, 1.0 - exp(-8.0 * delta))
			vehicle.rotation.x = lerpf(vehicle.rotation.x, -0.04 * _hop, 1.0 - exp(-10.0 * delta))
	if _hero and mode != AdventureMode.BOAT:
		_hero.rotation.z = vehicle.rotation.z * 0.6


func _animate_boat(delta: float, speed: float, steer_amount: float) -> void:
	# Small waves: roll, pitch and rise, plus a dip of the bow into a turn.
	var roll := 0.045 * sin(_time * 1.7) + 0.02 * sin(_time * 2.9 + 0.7)
	var pitch := 0.03 * sin(_time * 1.3 + 0.4)
	vehicle.rotation.z = lerpf(vehicle.rotation.z, roll - steer_amount * 0.12, 1.0 - exp(-6.0 * delta))
	vehicle.rotation.x = pitch
	vehicle.position.y = 0.035 * sin(_time * 1.9)
	if _hero:
		_hero.rotation.z = vehicle.rotation.z
		_hero.rotation.x = vehicle.rotation.x
		var seat: Vector3 = vehicle.get_meta("seat", Vector3.ZERO) * vehicle.scale.x
		_hero.position.y = seat.y - _hip_cached() + vehicle.position.y
	# The paddle: a stroke on the left, then on the right; faster with a push.
	if _paddle:
		var rate := 1.2 + clampf(speed / 8.0, 0.0, 1.0) * 0.6 + _boost * 1.6
		_paddle_phase += delta * rate
		var side := sin(_paddle_phase * PI)
		var reach: float = float(vehicle.get_meta("paddle_reach", 0.6))
		_paddle.position.x = side * reach
		_paddle.rotation.z = -side * 0.55
		_paddle.rotation.x = 0.45 * cos(_paddle_phase * TAU) - 0.2
		if _pose:
			_pose.set("paddle_side", side)
	if _sail:
		_sail.rotation.y = deg_to_rad(62) + 0.06 * sin(_time * 0.9)
	_scroll += speed * delta
	NatureFX.set_water_scroll(_scroll)
	if _wake:
		_wake.emitting = speed > 0.5
		_wake.initial_velocity_min = speed * 0.9
		_wake.initial_velocity_max = speed * 1.05
		_wake.spread = 14.0 + 10.0 * absf(steer_amount)
		_bow_splash.emitting = speed > 0.5
		_bow_splash.initial_velocity_min = speed * 0.3
		_bow_splash.initial_velocity_max = speed * 0.5


var _hip_value: float = -1.0
func _hip_cached() -> float:
	if _hip_value < 0.0:
		_hip_value = _hip_height()
	return _hip_value
