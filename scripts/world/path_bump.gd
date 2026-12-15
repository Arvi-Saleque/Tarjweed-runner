extends Node3D
## PathBump - a soft bump in one lane between two letter gates (only on
## মাঝারি and কঠিন). Which one fits the weather: a খড়ের গাদা (hay bale)
## in the sun, a কাদা-পানি (muddy puddle) in the rain, a fallen ডাল
## (branch with leaves) in a storm. All are low (under 0.6 m), so a jump
## clears them. Running into one makes the runner wobble and slow for a
## moment: no life, no star, no "wrong" is ever lost to a bump.
##
## Sunny days also bring মাটির কলসি (two clay pots) and a বাঁশের ঝুড়ি
## (an upturned bamboo basket); rain can bring the basket too. Every bump
## answers the runner: hay throws up straw, a puddle splashes, pots wobble
## and roll aside, leaves fly off a branch. Jumping cleanly over one gives a
## little sparkle and tells the HUD (group "bump_listeners").

const HAY := "hay"
const PUDDLE := "puddle"
const BRANCH := "branch"
const POTS := "pots"
const BASKET := "basket"
## On the water (the boat's places): a floating log and an empty basket
## bobbing on the ripples. The boat can't jump, so these are steered round;
## bumping one only splashes and slows the boat a moment.
const LOG := "log"
const FLOAT_BASKET := "float_basket"
const WATER_KINDS: Array[String] = [LOG, FLOAT_BASKET]
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HALF_WIDTH: float = 0.85
const HALF_DEPTH: float = 0.55
## A jump this high (runner's feet) clears the bump.
const CLEAR_HEIGHT: float = 0.45

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

var kind: String = HAY
var _done: bool = false
var _was_over: bool = false   # the runner was right above it in the air


func _ready() -> void:
	add_to_group("listen_bumps")
	match kind:
		PUDDLE:
			_build_puddle()
		BRANCH:
			_build_branch()
		POTS:
			_build_pots()
		BASKET:
			_build_basket()
		LOG:
			_build_log()
		FLOAT_BASKET:
			_build_float_basket()
		_:
			_build_hay()
	if WATER_KINDS.has(kind):
		_float_bob()


func _build_hay() -> void:
	var bale := MeshInstance3D.new()
	bale.mesh = _box("bale", Vector3(1.3, 0.5, 0.75))
	bale.position.y = 0.25
	bale.material_override = _mat("hay", Color("E2B94E"))
	add_child(bale)
	# Two twine bands and loose straw on top.
	for x in [-0.33, 0.33]:
		var band := MeshInstance3D.new()
		band.mesh = _box("band", Vector3(0.06, 0.52, 0.77))
		band.position = Vector3(x, 0.25, 0)
		band.material_override = _mat("twine", Color("9C6B2E"))
		add_child(band)
	for i in 5:
		var straw := MeshInstance3D.new()
		straw.mesh = _box("straw", Vector3(0.5, 0.03, 0.05))
		straw.position = Vector3(randf_range(-0.45, 0.45), 0.52, randf_range(-0.25, 0.25))
		straw.rotation.y = randf_range(-1.2, 1.2)
		straw.material_override = _mat("straw", Color("F2D27A"))
		add_child(straw)


func _build_puddle() -> void:
	var mud := MeshInstance3D.new()
	mud.mesh = _cylinder("mud", 0.82, 0.06)
	mud.scale = Vector3(1.0, 1.0, 0.75)
	mud.position.y = 0.03
	mud.material_override = _mat("mud", Color("6E4B2A"))
	add_child(mud)
	var water := MeshInstance3D.new()
	water.mesh = _cylinder("water", 0.66, 0.02)
	water.scale = Vector3(1.0, 1.0, 0.7)
	water.position.y = 0.07
	var mat := _mat("water", Color(0.42, 0.55, 0.62))
	mat.metallic = 0.3
	mat.roughness = 0.08
	water.material_override = mat
	add_child(water)
	# A little mud lip, so it reads as something to jump over.
	for i in 6:
		var lump := MeshInstance3D.new()
		lump.mesh = _sphere("lump", 0.16)
		var angle := TAU * float(i) / 6.0
		lump.position = Vector3(cos(angle) * 0.8, 0.05, sin(angle) * 0.58)
		lump.scale = Vector3(1.2, 0.55, 1.0)
		lump.material_override = _mat("mud", Color("6E4B2A"))
		add_child(lump)


## Two মাটির কলসি (clay pots) side by side, with a painted white band.
func _build_pots() -> void:
	for i in 2:
		var x := -0.36 + 0.72 * float(i)
		var body := MeshInstance3D.new()
		body.mesh = _sphere("pot_body", 0.25)
		body.position = Vector3(x, 0.23, randf_range(-0.08, 0.08))
		body.scale = Vector3(1.0, 0.92, 1.0)
		body.material_override = _mat("clay", Color("B8673C"))
		add_child(body)
		var band := MeshInstance3D.new()
		band.mesh = _cylinder("pot_band", 0.252, 0.045)
		band.position = Vector3(x, 0.28, body.position.z)
		band.material_override = _mat("pot_white", Color("F2E6CF"))
		add_child(band)
		var neck := MeshInstance3D.new()
		neck.mesh = _cylinder("pot_neck", 0.09, 0.1)
		neck.position = Vector3(x, 0.47, body.position.z)
		neck.material_override = _mat("clay", Color("B8673C"))
		add_child(neck)
		var lip := MeshInstance3D.new()
		lip.mesh = _cylinder("pot_lip", 0.12, 0.035)
		lip.position = Vector3(x, 0.53, body.position.z)
		lip.material_override = _mat("clay_dark", Color("9A5230"))
		add_child(lip)


## An upturned বাঁশের ঝুড়ি (bamboo basket) with woven rings.
func _build_basket() -> void:
	var dome := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.42
	mesh.bottom_radius = 0.6
	mesh.height = 0.44
	mesh.radial_segments = 14
	mesh.rings = 1
	dome.mesh = mesh
	dome.position.y = 0.22
	dome.material_override = _mat("bamboo_weave", Color("C9A35C"))
	add_child(dome)
	for i in 3:
		var ring := MeshInstance3D.new()
		var r: float = lerpf(0.6, 0.44, float(i) / 2.0) + 0.012
		ring.mesh = _cylinder("weave_ring_%d" % i, r, 0.04)
		ring.position.y = 0.05 + 0.16 * float(i)
		ring.material_override = _mat("bamboo_dark", Color("9C7A3C"))
		add_child(ring)


## A floating log: a bark-brown trunk lying across the lane, half under
## water, with a broken stub and a little moss.
func _build_log() -> void:
	var trunk := MeshInstance3D.new()
	trunk.mesh = _cylinder("float_log", 0.2, 1.6)
	trunk.rotation.z = PI * 0.5
	trunk.position.y = 0.04
	trunk.material_override = _mat("bark", Color("6B4428"))
	add_child(trunk)
	for x: float in [-0.8, 0.8]:
		var end := MeshInstance3D.new()
		end.mesh = _cylinder("log_end", 0.17, 0.02)
		end.rotation.z = PI * 0.5
		end.position = Vector3(x, 0.04, 0.0)
		end.material_override = _mat("log_end", Color("C9A06A"))
		add_child(end)
	var stub := MeshInstance3D.new()
	stub.mesh = _cylinder("log_stub", 0.07, 0.4)
	stub.rotation = Vector3(0.0, 0.0, -0.6)
	stub.position = Vector3(0.35, 0.25, 0.0)
	stub.material_override = _mat("bark", Color("6B4428"))
	add_child(stub)
	for i in 3:
		var moss := MeshInstance3D.new()
		moss.mesh = _sphere("moss", 0.1)
		moss.position = Vector3(-0.4 + 0.35 * float(i), 0.2, randf_range(-0.06, 0.06))
		moss.scale = Vector3(1.6, 0.5, 1.2)
		moss.material_override = _mat("moss", Color("5E8C3A"))
		add_child(moss)
	_add_ripple(0.95)


## An empty bamboo basket floating mouth up, tipped a little.
func _build_float_basket() -> void:
	var bowl := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.55
	mesh.bottom_radius = 0.36
	mesh.height = 0.36
	mesh.radial_segments = 14
	mesh.rings = 1
	bowl.mesh = mesh
	bowl.position.y = 0.1
	bowl.rotation.x = 0.18
	bowl.material_override = _mat("bamboo_weave", Color("C9A35C"))
	add_child(bowl)
	for i in 2:
		var ring := MeshInstance3D.new()
		ring.mesh = _cylinder("float_ring_%d" % i, lerpf(0.42, 0.56, float(i)) + 0.012, 0.04)
		ring.material_override = _mat("bamboo_dark", Color("9C7A3C"))
		ring.position = Vector3(0.0, -0.12 + 0.24 * float(i), 0.0)
		bowl.add_child(ring)
	_add_ripple(0.75)


## A pale ring of ripples round something floating.
func _add_ripple(radius: float) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = radius
	torus.outer_radius = radius + 0.07
	torus.rings = 20
	torus.ring_segments = 4
	ring.mesh = torus
	ring.scale = Vector3(1.0, 0.1, 0.8)
	ring.position.y = 0.0
	var mat := _mat("ripple", Color(0.92, 0.97, 1.0, 0.45))
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)


## Floating things rise and fall a little on the ripples and turn slowly.
func _float_bob() -> void:
	var period := randf_range(1.3, 1.8)
	var lift := create_tween().set_loops()
	lift.tween_property(self, "position:y", 0.05, period).set_trans(Tween.TRANS_SINE)
	lift.tween_property(self, "position:y", -0.03, period).set_trans(Tween.TRANS_SINE)
	var rock := create_tween().set_loops()
	rock.tween_property(self, "rotation:z", 0.06, period * 1.4).set_trans(Tween.TRANS_SINE)
	rock.tween_property(self, "rotation:z", -0.06, period * 1.4).set_trans(Tween.TRANS_SINE)


func _build_branch() -> void:
	var log_mesh := MeshInstance3D.new()
	log_mesh.mesh = _cylinder("log", 0.14, 1.5)
	log_mesh.rotation.z = PI * 0.5
	log_mesh.rotation.y = 0.2
	log_mesh.position.y = 0.15
	log_mesh.material_override = _mat("bark", Color("6B4428"))
	add_child(log_mesh)
	for i in 7:
		var leaf := MeshInstance3D.new()
		leaf.mesh = _sphere("leaf", 0.2)
		leaf.position = Vector3(randf_range(-0.7, 0.7), randf_range(0.2, 0.42), randf_range(-0.2, 0.2))
		leaf.scale = Vector3(1.3, 0.7, 1.0)
		leaf.material_override = _mat("leaf_%d" % (i % 2), Color("4E8F33") if i % 2 == 0 else Color("6FB24A"))
		add_child(leaf)


func _physics_process(_delta: float) -> void:
	if _done or not GameManager.is_playing():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var here := global_position
	var target := player.global_position
	var dz := here.z - target.z
	if dz > HALF_DEPTH:
		_done = true   # passed
		if _was_over:
			_cleared()
		return
	if dz < -HALF_DEPTH or absf(here.x - target.x) > HALF_WIDTH:
		return
	if target.y - here.y > CLEAR_HEIGHT:
		_was_over = true
		return   # jumped over
	_done = true
	if player.has_method("soft_bump"):
		player.call("soft_bump", self)
	_squash()
	_react(target)


## A clean jump over it: a small golden sparkle, and the HUD may cheer.
func _cleared() -> void:
	_burst(Color(1.0, 0.86, 0.35, 0.9), 10, 2.4, Vector3(0, 0.6, 0))
	get_tree().call_group("bump_listeners", "on_bump_cleared", kind)


## What each bump does when run into (on top of the squash).
func _react(runner_pos: Vector3) -> void:
	match kind:
		HAY:
			_burst(Color("F2D27A"), 14, 3.0, Vector3(0, 0.5, 0))
		PUDDLE:
			_burst(Color(0.78, 0.88, 1.0, 0.8), 16, 3.4, Vector3(0, 0.1, 0))
		BRANCH:
			_burst(Color("6FB24A"), 12, 2.6, Vector3(0, 0.35, 0))
		BASKET:
			_burst(Color("C9A35C"), 8, 2.2, Vector3(0, 0.4, 0))
		LOG, FLOAT_BASKET:
			# A splash, and the floating thing drifts out of the way.
			_burst(Color(0.82, 0.92, 1.0, 0.85), 18, 3.2, Vector3(0, 0.1, 0))
			var drift: float = signf(global_position.x - runner_pos.x)
			if is_zero_approx(drift):
				drift = 1.0
			var away := create_tween()
			away.tween_property(self, "position:x", position.x + drift * 1.6, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
		POTS:
			# The pots wobble and roll to the side of the path, away from the runner.
			var side: float = signf(global_position.x - runner_pos.x)
			if is_zero_approx(side):
				side = 1.0
			var tween := create_tween().set_parallel(true)
			tween.tween_property(self, "position:x", position.x + side * 1.4, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(self, "rotation:z", -side * 1.2, 0.5).set_ease(Tween.EASE_OUT)


## A one-shot puff of little bits (skipped on the low graphics level).
func _burst(color: Color, amount: int, speed: float, at: Vector3) -> void:
	if GraphicsSettings.get_level() == "low":
		return
	var burst := CPUParticles3D.new()
	burst.one_shot = true
	burst.explosiveness = 0.92
	burst.amount = amount
	burst.lifetime = 0.6
	burst.direction = Vector3(0, 1, 0.3)
	burst.spread = 70.0
	burst.initial_velocity_min = speed * 0.55
	burst.initial_velocity_max = speed
	burst.gravity = Vector3(0, -7.0, 0)
	burst.scale_amount_min = 0.6
	burst.scale_amount_max = 1.2
	var bit := QuadMesh.new()
	bit.size = Vector2(0.12, 0.12)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	bit.material = mat
	burst.mesh = bit
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	burst.position = at
	add_child(burst)
	burst.emitting = true


## The bump squashes a little when it is run into.
func _squash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(1.15, 0.6, 1.15), 0.08)
	tween.tween_property(self, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)


static func _box(key: String, box_size: Vector3) -> BoxMesh:
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = box_size
		_meshes[key] = mesh
	return _meshes[key]


static func _cylinder(key: String, radius: float, height: float) -> CylinderMesh:
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 14
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


static func _sphere(key: String, radius: float) -> SphereMesh:
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 8
		mesh.rings = 4
		_meshes[key] = mesh
	return _meshes[key]


static func _mat(key: String, color: Color) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.85
		_materials[key] = mat
	return _materials[key]
