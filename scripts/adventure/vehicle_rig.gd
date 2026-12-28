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
const RiderHold = preload("res://scripts/adventure/rider_hold.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const SeatedPoseScript = preload("res://scripts/adventure/seated_pose.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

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
## A premium model (VehicleModel): the child sits in it, whatever it does.
var _fit: bool = false
var _hold: SkeletonModifier3D
var _seated: Transform3D
var _steering: Node3D
var _level: Array = []
var _steer_now: float = 0.0
## Where a mission's cargo rides, and how long it may be: behind the seat (car and bicycle), in the bow.
const CARGO_AT := {"car": [Vector3(0.0, 0.92, 0.95), 0.95], "bike": [Vector3(0.0, 0.86, 0.52), 0.46], "boat": [Vector3(0.0, 0.42, -1.05), 0.7]}
var _stroke: float = 0.0
var _side: float = 1.0
var _side_now: float = 1.0
var _strokes: int = 0
var _in_water: bool = false
var _ripples: MultiMeshInstance3D
var _rings: Array = []   # [place, age] of the paddle's rings
var _drops: CPUParticles3D
var _wheel_radius: float = WHEEL_RADIUS


## Builds the vehicle for the run (from the garage) and seats the hero.
func setup(player: Node3D, player_model: Node3D, preview_info: Dictionary = {}) -> void:
	name = "VehicleRig"
	_player = player
	info = preview_info
	if info.is_empty():
		info = VehicleCatalog.current()
	mode = str(info.get("mode", AdventureMode.get_mode()))
	vehicle = VehicleBuilder.build(info)
	# Kid-sized vehicles look a little bigger next to the (big-headed) hero.
	_fit = bool(vehicle.get_meta("fit", false))
	if not _fit:
		vehicle.scale = Vector3.ONE * float(MODE_SCALE.get(mode, 1.0))
	_wheel_radius = float(vehicle.get_meta("wheel_radius", WHEEL_RADIUS))
	_steering = vehicle.get_meta("steering") if vehicle.has_meta("steering") else null
	_level = vehicle.get_meta("level", [])
	add_child(vehicle)
	_wheels = vehicle.get_meta("wheels", [])
	_steer = vehicle.get_meta("steer", [])
	_pedals = (vehicle.get_meta("pedals") if vehicle.has_meta("pedals") else null)
	_paddle = (vehicle.get_meta("paddle") if vehicle.has_meta("paddle") else null)
	_sail = (vehicle.get_meta("sail") if vehicle.has_meta("sail") else null)
	if preview_info.is_empty() and CARGO_AT.has(mode) and not AdventureMode.cargo().is_empty():
		var size: float = CARGO_AT[mode][1]
		var load_: Node3D
		if AdventureMode.cargo() == "my_pot":
			load_ = preload("res://scripts/learning/town/own_things.gd").pot_node(size)
		else:
			load_ = MeshInstance3D.new()
			(load_ as MeshInstance3D).mesh = preload("res://scripts/world/premium_meshes.gd").get_mesh(AdventureMode.cargo())
			load_.scale = Vector3.ONE * size / maxf(0.1, (load_ as MeshInstance3D).mesh.get_aabb().get_longest_axis_size())
		load_.name = "Cargo"
		load_.position = CARGO_AT[mode][0]
		add_child(load_)
	if player_model:
		player_model.add_child(self)
		_seat_hero(player_model)
	if mode == AdventureMode.BOAT:
		_build_wake()
	_dust_behind_wheels.call_deferred()
	if _player:
		var shadow := _player.get_node_or_null("RunnerShadow") as Node3D
		if shadow:
			shadow.visible = mode != AdventureMode.BOAT
			shadow.scale = Vector3(2.4, 1.0, 3.6) if mode == AdventureMode.CAR else Vector3(1.3, 1.0, 2.6)


## The runner's dust now rises behind the wheels; none on water or on the paved road.
func _dust_behind_wheels() -> void:
	var dust := _player.get_node_or_null("MovementDust") as CPUParticles3D if _player else null
	if dust == null:
		return
	if mode == AdventureMode.BOAT or AdventureMode.paved_road():
		dust.process_mode = Node.PROCESS_MODE_DISABLED
		dust.emitting = false
		return
	var car := mode == AdventureMode.CAR
	dust.amount = 8 if GraphicsSettings.get_level() == "low" else (18 if car else 10)
	dust.position = Vector3(0.0, 0.08, 1.15 if car else 0.75)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(0.62 if car else 0.06, 0.02, 0.10)
	dust.scale_amount_max = 2.0 if car else 1.4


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
	var seat: Vector3 = vehicle.get_meta("seat", Vector3(0, 0.8, 0)) * vehicle.scale.x
	var hip := _hip_height()
	_hero.position = Vector3(seat.x, seat.y - hip, seat.z)
	var skeleton := _find_skeleton(_hero)
	if _fit:
		_seated = _hero.transform
		_hold = hold_on(skeleton, vehicle)
		return
	if skeleton:
		_pose = SeatedPoseScript.new()
		_pose.name = "SeatedPose"
		_pose.set("pose", str(vehicle.get_meta("pose", "drive")))
		skeleton.add_child(_pose)


## The rider's hands and feet go where the model has its places for them.
static func hold_on(skeleton: Skeleton3D, model: Node3D) -> SkeletonModifier3D:
	if skeleton == null or not model.has_meta("grips"):
		return null
	var hold: SkeletonModifier3D = RiderHold.new()
	hold.name = "RiderHold"
	hold.set("hands", model.get_meta("grips"))
	hold.set("feet", model.get_meta("feet"))
	skeleton.add_child(hold)
	return hold


func _hip_height() -> float:
	var skeleton := _find_skeleton(_hero)
	if skeleton == null:
		return FALLBACK_HIP_HEIGHT
	var idx := skeleton.find_bone("Hips")
	if idx < 0:
		idx = skeleton.find_bone("pelvis")  # the premium kids' rig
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
	if _fit:
		# A wake behind the boat and rings where the paddle dips: one draw, on every level.
		_ripples = NatureMeshes.ripples(3)
		_ripples.custom_aabb = AABB(Vector3(-4, -1, -5), Vector3(8, 2, 14))
		add_child(_ripples)
	if GraphicsSettings.get_level() == "low":
		return
	_wake = _foam_particles(36, 1.6, Vector2(0.55, 0.30))
	var half: float = float(vehicle.get_meta("boat_length", 3.0)) * 0.5
	_wake.position = Vector3(0, 0.03, half * vehicle.scale.x)
	_wake.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_wake.emission_box_extents = Vector3(0.35, 0.0, 0.1)
	add_child(_wake)
	_bow_splash = _foam_particles(14, 0.5, Vector2(0.22, 0.22))
	_bow_splash.position = Vector3(0, 0.12, -half * 0.9 * vehicle.scale.x)
	_bow_splash.spread = 60.0
	_bow_splash.gravity = Vector3(0, -6.0, 0)
	add_child(_bow_splash)
	if _fit:
		_drops = _foam_particles(12, 0.45, Vector2(0.10, 0.10))
		_drops.one_shot = true
		_drops.explosiveness = 0.9
		_drops.emitting = false
		_drops.direction = Vector3.UP
		_drops.spread = 40.0
		_drops.gravity = Vector3(0, -7.0, 0)
		_drops.initial_velocity_min = 1.2
		_drops.initial_velocity_max = 2.2
		add_child(_drops)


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
			(wheel as Node3D).rotation.x -= speed / _wheel_radius * delta
	for node in _steer:
		if is_instance_valid(node):
			var n := node as Node3D
			n.rotation.y = lerpf(n.rotation.y, steer_amount * 0.35, 1.0 - exp(-10.0 * delta))
	if _fit:
		_steer_now = lerpf(_steer_now, steer_amount, 1.0 - exp(-9.0 * delta))
		if _steering:
			_steering.rotation.y = -_steer_now * 1.1
		if _pedals:
			# As fast as a child pedals, coasting a little in a dash.
			_pedals.rotation.x -= minf(speed * 0.85, 9.0) * delta
			for pedal: Node3D in _level:
				pedal.rotation.x = -_pedals.rotation.x
	elif _pedals:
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
	if _fit and _hero:
		_sit(steer_amount, speed)
	elif _hero and mode != AdventureMode.BOAT:
		_hero.rotation.z = vehicle.rotation.z * 0.6


## The child goes where the vehicle goes, and moves with it: into a turn on a
## bicycle, a little against it in a car, forward and back with the paddle.
func _sit(_steer_amount: float, speed: float) -> void:
	_hero.transform = vehicle.transform * _seated
	if _hold == null:
		return
	match mode:
		AdventureMode.BIKE:
			_hold.set("lean", 0.30 + 0.05 * clampf(speed / 10.0, 0.0, 1.0))
			_hold.set("sway", 0.03 * sin(_pedals.rotation.x) if _pedals else 0.0)
			_hold.set("toes", 8.0)
		AdventureMode.BOAT:
			_hold.set("lean", 0.12 + 0.16 * cos(_stroke * TAU))
			_hold.set("sway", 0.10 * _side_now)
		_:
			_hold.set("lean", 0.06)
			_hold.set("sway", _steer_now * 0.10)


func _animate_boat(delta: float, speed: float, steer_amount: float) -> void:
	# Small waves: roll, pitch and rise, plus a dip of the bow into a turn.
	var roll := 0.045 * sin(_time * 1.7) + 0.02 * sin(_time * 2.9 + 0.7)
	var pitch := 0.03 * sin(_time * 1.3 + 0.4)
	vehicle.rotation.z = lerpf(vehicle.rotation.z, roll - steer_amount * 0.12, 1.0 - exp(-6.0 * delta))
	vehicle.rotation.x = pitch
	vehicle.position.y = 0.035 * sin(_time * 1.9)
	if _fit:
		_row(delta, speed)
	elif _hero:
		_hero.rotation.z = vehicle.rotation.z
		_hero.rotation.x = vehicle.rotation.x
		var seat: Vector3 = vehicle.get_meta("seat", Vector3.ZERO) * vehicle.scale.x
		_hero.position.y = seat.y - _hip_cached() + vehicle.position.y
	# The paddle: a stroke on the left, then on the right; faster with a push.
	if _paddle and not _fit:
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
	if _wake:
		_wake.emitting = speed > 0.5
		_wake.initial_velocity_min = speed * 0.9
		_wake.initial_velocity_max = speed * 1.05
		_wake.spread = 14.0 + 10.0 * absf(steer_amount)
		_bow_splash.emitting = speed > 0.5
		_bow_splash.initial_velocity_min = speed * 0.3
		_bow_splash.initial_velocity_max = speed * 0.5


## One stroke: the blade goes in ahead of the child, pulls back through the
## water, comes out and swings forward through the air. After a few strokes
## the paddle changes sides, and the hands change places on it.
func _row(delta: float, speed: float) -> void:
	var rate := 0.55 + 0.30 * clampf(speed / 9.0, 0.0, 1.0) + _boost * 0.7
	_stroke += delta * rate
	if _stroke >= 1.0:
		_stroke -= 1.0
		_strokes += 1
		if _strokes % 4 == 0:
			_side = -_side
	# The change of sides happens while the blade is in the air.
	if _stroke > 0.55 or absf(_side_now - _side) > 0.02:
		_side_now = move_toward(_side_now, _side, delta * rate * 5.0)
	var pull := clampf(_stroke / 0.52, 0.0, 1.0)
	var back := clampf((_stroke - 0.52) / 0.48, 0.0, 1.0)
	pull = pull * pull * (3.0 - 2.0 * pull)
	back = back * back * (3.0 - 2.0 * back)
	var reach := pull - back   # 0 far ahead, 1 beside the hip
	var over := sin(PI * back) + (1.0 - absf(_side_now)) * 1.6
	var seat: Vector3 = vehicle.get_meta("seat")
	var top := seat + Vector3(_side_now * 0.06, 0.60 + 0.05 * over, -0.34 + 0.06 * reach)
	var blade := Vector3(_side_now * (0.70 + 0.05 * over), seat.y - 0.62 + 0.34 * over, seat.z - 0.78 + 0.86 * reach)
	var up := (top - blade).normalized()
	var ahead := (Vector3.BACK - up * up.dot(Vector3.BACK)).normalized()
	_paddle.transform = Transform3D(Basis(up.cross(ahead), up, ahead), top - up * 0.66)
	# Left and right hand: one on the knob, the other down the shaft.
	var low := 0.5 + 0.5 * _side_now   # 1: the right hand is the lower one
	var grips: Array = vehicle.get_meta("grips")
	for i in 2:
		if grips[i] == null:
			grips[i] = Node3D.new()
			_paddle.add_child(grips[i])
		var down := low if i == 1 else 1.0 - low
		(grips[i] as Node3D).position = Vector3(0.0, lerpf(0.66, 0.26, down), 0.0)
	# In and out of the water: drops and a ring.
	var tip := vehicle.transform * (_paddle.transform * Vector3(0.0, -0.60, 0.0))
	var wet := tip.y < 0.02
	if wet and not _in_water:
		_rings.append([Vector3(tip.x, 0.0, tip.z), 0.0])
		if _drops:
			_drops.position = Vector3(tip.x, 0.03, tip.z)
			_drops.restart()
	_in_water = wet
	if _ripples == null:
		return
	var size := 3.4 + 0.5 * clampf(speed / 9.0, 0.0, 1.0)
	_ripples.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(size, 1.0, size)), Vector3(0.0, 0.025, 0.7)))
	_ripples.multimesh.set_instance_custom_data(0, Color(0.0, 1.0 if speed > 0.5 else 0.0, 0.0, 0.0))
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i][0].z += speed * delta
		_rings[i][1] += delta
		if _rings[i][1] > 1.0:
			_rings.remove_at(i)
	for i in 2:
		var place := Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -2, 0))
		if i < _rings.size():
			var wide := 0.35 + 1.1 * float(_rings[i][1])
			place = Transform3D(Basis.from_scale(Vector3(wide, 1.0, wide)), (_rings[i][0] as Vector3) + Vector3(0, 0.03 + 0.002 * float(i), 0))
		_ripples.multimesh.set_instance_transform(i + 1, place)
		_ripples.multimesh.set_instance_custom_data(i + 1, Color(0.3 * float(i), 0.0, 0.0, 0.0))


var _hip_value: float = -1.0
func _hip_cached() -> float:
	if _hip_value < 0.0:
		_hip_value = _hip_height()
	return _hip_value
