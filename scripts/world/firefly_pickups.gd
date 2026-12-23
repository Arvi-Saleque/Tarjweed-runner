extends Node3D
## FireflyPickups - the little things to catch between the letter gates.
##
## One node is one bug floating over a lane: a জোনাকি (a beetle with a
## glowing, blinking tail), a rare সোনালি জোনাকি (golden, bigger glow) or a
## প্রজাপতি (butterfly with coloured wings). Running through it catches it:
## a pop of light, a "ting" that climbs a note with each catch in a row, and
## the jar on the HUD fills. Some float high over a bump, so they need a
## jump (মাঝারি / কঠিন). Catching never changes the stars; it is just fun.
## Built from tiny shared meshes and materials, so many stay cheap.
## The counters below are for the run playing now (reset each run).

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const Chime = preload("res://scripts/world/chime.gd")
const AdventureModeScript = preload("res://scripts/adventure/adventure_mode.gd")

const FIREFLY := "firefly"
const GOLDEN := "golden"
const BUTTERFLY := "butterfly"
const StaticBatch = preload("res://scripts/world/static_batch.gd")
const CATCH_HALF_WIDTH: float = 1.05   # a little generous: near enough counts
const CATCH_HALF_DEPTH: float = 0.9
const BUTTERFLY_COLORS: Array[Color] = [Color("FF8A3D"), Color("F28DB2"), Color("5DB7F0"), Color("FFD166")]

## This run's catches.
static var caught_this_run: int = 0
static var golden_this_run: int = 0
static var butterflies_this_run: int = 0
## "সুপার দৌড়": until this time (msec) bugs fly to the runner by themselves.
static var magnet_until_ms: int = 0

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}
static var _combo: int = 0
static var _last_catch_ms: int = 0

var kind: String = FIREFLY
var high: bool = false
var swarm: bool = false
var color_index: int = 0

var _t: float = 0.0
var _phase: float = 0.0
var _base_y: float = 1.1
var _body: Node3D
var _wing_l: Node3D
var _wing_r: Node3D
var _tail: MeshInstance3D
var _halo: Sprite3D
var _caught: bool = false
var _pulled: bool = false


static func reset_run() -> void:
	caught_this_run = 0
	golden_this_run = 0
	butterflies_this_run = 0
	magnet_until_ms = 0
	_combo = 0


static func is_magnet_on() -> bool:
	return Time.get_ticks_msec() < magnet_until_ms


func _ready() -> void:
	_phase = randf() * TAU
	_base_y = 2.45 if high else 1.15
	if AdventureModeScript.is_plane():
		_base_y = 1.75   # the Learning plane flies at 1.5 m
	position.y = _base_y
	if swarm:
		add_to_group("firefly_swarm")
	add_to_group("firefly_pickups")
	_body = Node3D.new()
	add_child(_body)
	var size_scale := 3.4 if kind != BUTTERFLY else 3.0
	if kind == GOLDEN:
		size_scale = 4.0
	_body.scale = Vector3.ONE * size_scale
	if kind == BUTTERFLY:
		_build_butterfly()
	else:
		_build_firefly()


func _build_firefly() -> void:
	var golden := kind == GOLDEN
	# Soft glow round the tail (a camera-facing sprite).
	_halo = Sprite3D.new()
	_halo.texture = _glow_texture()
	_halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_halo.shaded = false
	_halo.no_depth_test = false
	_halo.pixel_size = 0.0042 if golden else 0.0032
	_halo.modulate = Color(1.0, 0.86, 0.25, 0.85) if golden else Color(0.85, 1.0, 0.35, 0.8)
	_halo.position = Vector3(0, 0, 0.13)
	_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(_halo)

	# Body: a little beetle facing the runner (its tail away from them).
	# Back, head, collar and feelers are one mesh.
	var beetle := MeshInstance3D.new()
	beetle.mesh = _beetle_mesh(golden)
	beetle.material_override = _painted_mat()
	beetle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(beetle)
	_tail = MeshInstance3D.new()
	_tail.mesh = _sphere("tail", 0.07)
	_tail.position = Vector3(0, -0.01, 0.13)
	_tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tail.material_override = _mat("tail_gold" if golden else "tail", Color("FFD23F") if golden else Color("D8FF5A"), true)
	_body.add_child(_tail)
	# See-through wings that flap.
	_wing_l = _make_wing("wing", Vector2(0.15, 0.07), Color(0.92, 0.96, 1.0, 0.55), -1.0)
	_wing_r = _make_wing("wing", Vector2(0.15, 0.07), Color(0.92, 0.96, 1.0, 0.55), 1.0)
	_add_glow_trail(golden)


static func _beetle_mesh(golden: bool) -> ArrayMesh:
	var key := "beetle_gold" if golden else "beetle"
	if not _meshes.has(key):
		var dark := Color("231812")
		var parts: Array = [
			[_capsule("body", 0.055, 0.24), Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO), Color("8A5A1E") if golden else Color("5B2A1E")],
			[_sphere("head", 0.045), Transform3D(Basis.IDENTITY, Vector3(0, 0.005, -0.12)), dark],
			[_sphere("collar", 0.05), Transform3D(Basis.from_scale(Vector3(1.1, 0.6, 0.7)), Vector3(0, 0.01, -0.075)), Color("E5534B")],
		]
		for side: float in [-1.0, 1.0]:
			parts.append([_box("feeler", Vector3(0.008, 0.008, 0.09)),
				Transform3D(Basis.from_euler(Vector3(0.5, 0.35 * side, 0)), Vector3(0.025 * side, 0.03, -0.18)), dark])
		_meshes[key] = StaticBatch.join_parts(parts)
	return _meshes[key]


static func _painted_mat() -> StandardMaterial3D:
	if not _materials.has("painted"):
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.6
		_materials["painted"] = mat
	return _materials["painted"]


## A short trail of tiny lights the firefly leaves as it drifts (not on Low).
func _add_glow_trail(golden: bool) -> void:
	if GraphicsSettings.get_level() == "low":
		return
	var trail := CPUParticles3D.new()
	trail.name = "GlowTrail"
	trail.amount = 10 if golden else 6
	trail.lifetime = 0.9
	trail.local_coords = false
	trail.direction = Vector3.UP
	trail.spread = 180.0
	trail.initial_velocity_min = 0.05
	trail.initial_velocity_max = 0.25
	trail.gravity = Vector3(0, 0.15, 0)
	trail.scale_amount_min = 0.5
	trail.scale_amount_max = 1.0
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, 0.0))
	trail.scale_amount_curve = curve
	trail.mesh = _quad("trail_spark", Vector2(0.16, 0.16))
	trail.material_override = _trail_mat(golden)
	trail.position = Vector3(0, 0, 0.13)
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	trail.visibility_range_end = 45.0
	_body.add_child(trail)


static func _trail_mat(golden: bool) -> StandardMaterial3D:
	var key := "trail_gold" if golden else "trail"
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_texture = _glow_texture()
		mat.albedo_color = Color(1.0, 0.85, 0.3, 0.9) if golden else Color(0.8, 1.0, 0.4, 0.8)
		_materials[key] = mat
	return _materials[key]


func _build_butterfly() -> void:
	var color: Color = BUTTERFLY_COLORS[color_index % BUTTERFLY_COLORS.size()]
	var body := MeshInstance3D.new()
	body.mesh = _capsule("bfly_body", 0.02, 0.18)
	body.rotation.x = PI * 0.5
	body.material_override = _mat("head", Color("231812"), false)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(body)
	_wing_l = _make_wing("bwing_%d" % (color_index % BUTTERFLY_COLORS.size()), Vector2(0.2, 0.16), color, -1.0)
	_wing_r = _make_wing("bwing_%d" % (color_index % BUTTERFLY_COLORS.size()), Vector2(0.2, 0.16), color, 1.0)


## A wing on a hinge along the body, so turning the hinge flaps it.
func _make_wing(key: String, wing_size: Vector2, color: Color, side: float) -> Node3D:
	var hinge := Node3D.new()
	hinge.position = Vector3(0.02 * side, 0.03, -0.01)
	_body.add_child(hinge)
	var wing := MeshInstance3D.new()
	var quad := _quad(key + "_q", wing_size)
	wing.mesh = quad
	wing.rotation.x = -PI * 0.5
	wing.position = Vector3(wing_size.x * 0.5 * side, 0, 0.02)
	wing.material_override = _wing_mat(key, color)
	wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hinge.add_child(wing)
	return hinge


func _process(delta: float) -> void:
	if _caught:
		return
	_t += delta
	# Gentle floating and flapping.
	var flap_speed := 30.0 if kind != BUTTERFLY else 11.0
	var flap := sin(_t * flap_speed + _phase)
	var open := 0.35 + 0.45 * flap if kind != BUTTERFLY else 0.15 + 0.9 * (flap * 0.5 + 0.5)
	if _wing_l:
		_wing_l.rotation.z = open
		_wing_r.rotation.z = -open
	if _tail:
		var blink := 0.85 + 0.25 * sin(_t * 5.0 + _phase)
		_tail.scale = Vector3.ONE * blink
		if _halo:
			_halo.modulate.a = 0.55 + 0.35 * sin(_t * 5.0 + _phase)
	if not _pulled:
		position.y = _base_y + sin(_t * 2.6 + _phase) * 0.16
		# In a storm the wind makes them sway wider (they still stay in their lane).
		var sway := 0.42 if ListenManager.run_weather == "storm" else 0.12
		position.x += sin(_t * 1.3 + _phase) * sway * delta

	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null or not GameManager.is_playing():
		return
	var here := global_position
	var target := player.global_position
	var dz := here.z - target.z
	# "সুপার দৌড়": bugs just ahead fly to the runner.
	if is_magnet_on() and dz < 0.0 and dz > -16.0:
		_pulled = true
		var goal := target + Vector3(0, 1.85, 0)
		global_position = here.lerp(goal, minf(1.0, delta * 7.0))
		here = global_position
		dz = here.z - target.z
	if absf(dz) > CATCH_HALF_DEPTH or absf(here.x - target.x) > CATCH_HALF_WIDTH:
		return
	# Height: the runner's body is about 0..1.8 m above their feet.
	var rel_y := here.y - target.y
	if rel_y < -0.3 or rel_y > 2.0:
		return
	_catch()


func _catch() -> void:
	_caught = true
	var now := Time.get_ticks_msec()
	_combo = _combo + 1 if now - _last_catch_ms < 1600 else 0
	_last_catch_ms = now
	caught_this_run += 1
	match kind:
		GOLDEN:
			golden_this_run += 1
			AudioManager.play_sfx(Chime.sparkle_run())
		BUTTERFLY:
			butterflies_this_run += 1
			AudioManager.play_sfx(Chime.catch_note(_combo + 2))
		_:
			AudioManager.play_sfx(Chime.catch_note(_combo))
	ListenManager.firefly_caught.emit(kind)
	_pop()


## A little burst of light where the bug was, then it is gone.
func _pop() -> void:
	var level := GraphicsSettings.get_level()
	if level != "low":
		var burst := CPUParticles3D.new()
		burst.one_shot = true
		burst.explosiveness = 0.95
		burst.amount = 18 if kind == GOLDEN else 10
		burst.lifetime = 0.55
		burst.direction = Vector3.UP
		burst.spread = 180.0
		burst.initial_velocity_min = 1.6
		burst.initial_velocity_max = 3.2
		burst.gravity = Vector3(0, -2.0, 0)
		burst.scale_amount_min = 0.6
		burst.scale_amount_max = 1.1
		var spark := QuadMesh.new()
		spark.size = Vector2(0.12, 0.12)
		burst.mesh = spark
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture = _glow_texture()
		mat.albedo_color = Color("FFE680") if kind != BUTTERFLY else BUTTERFLY_COLORS[color_index % BUTTERFLY_COLORS.size()]
		burst.material_override = mat
		add_child(burst)
		burst.emitting = true
	# The bug pops bigger, then zips up to the hero's shoulder as it fades.
	var tween := create_tween()
	tween.tween_property(_body, "scale", _body.scale * 1.8, 0.08)
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player:
		# (The path moves toward the camera meanwhile, so aim a little ahead.)
		var goal := player.global_position + Vector3(0.25, 1.7, 0.2 - GameManager.current_speed * 0.16) - global_position
		tween.tween_property(_body, "position", _body.position + goal, 0.16).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(_body, "scale", Vector3.ZERO, 0.16).set_ease(Tween.EASE_IN)
	else:
		tween.tween_property(_body, "scale", Vector3.ZERO, 0.12)
	tween.tween_interval(0.5)
	tween.tween_callback(queue_free)


# =============================================================================
# Shared meshes and materials
# =============================================================================

static func _sphere(key: String, radius: float) -> SphereMesh:
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 8
		mesh.rings = 5
		_meshes[key] = mesh
	return _meshes[key]


static func _capsule(key: String, radius: float, height: float) -> CapsuleMesh:
	if not _meshes.has(key):
		var mesh := CapsuleMesh.new()
		mesh.radius = radius
		mesh.height = height
		mesh.radial_segments = 8
		mesh.rings = 3
		_meshes[key] = mesh
	return _meshes[key]


static func _box(key: String, box_size: Vector3) -> BoxMesh:
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = box_size
		_meshes[key] = mesh
	return _meshes[key]


static func _quad(key: String, quad_size: Vector2) -> QuadMesh:
	if not _meshes.has(key):
		var mesh := QuadMesh.new()
		mesh.size = quad_size
		_meshes[key] = mesh
	return _meshes[key]


static func _mat(key: String, color: Color, glow: bool) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.6
		if glow:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 2.4
		_materials[key] = mat
	return _materials[key]


static func _wing_mat(key: String, color: Color) -> StandardMaterial3D:
	var mat_key := "w_" + key
	if not _materials.has(mat_key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if color.a < 1.0 else BaseMaterial3D.TRANSPARENCY_DISABLED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.roughness = 0.5
		if color.a >= 1.0:
			# Butterfly wings: a little brighter so they read from far away.
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 0.35
		_materials[mat_key] = mat
	return _materials[mat_key]


## A soft round light spot, made once.
static func _glow_texture() -> Texture2D:
	if _materials.has("glow_tex"):
		return _materials["glow_tex"]
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	gradient.add_point(0.35, Color(1, 1, 1, 0.55))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 64
	tex.height = 64
	_materials["glow_tex"] = tex
	return tex
