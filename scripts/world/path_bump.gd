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
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const HALF_WIDTH: float = 0.85
const HALF_DEPTH: float = 0.55
## A jump this high (runner's feet) clears the bump.
const CLEAR_HEIGHT: float = 0.45

static var _materials: Dictionary = {}

var kind: String = HAY
var _done: bool = false
var _was_over: bool = false   # the runner was right above it in the air


## The models (tools/blender/village/props.py), one draw call each.
const MODELS := {HAY: "bump_hay", PUDDLE: "bump_puddle", BRANCH: "bump_branch", POTS: "bump_pots", BASKET: "bump_basket", LOG: "bump_log", FLOAT_BASKET: "bump_float"}


func _ready() -> void:
	add_to_group("listen_bumps")
	var body := MeshInstance3D.new()
	body.mesh = PremiumMeshes.get_mesh(MODELS.get(kind, MODELS[HAY]))
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if GraphicsSettings.get_level() == "high" and kind != PUDDLE else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(body)
	if WATER_KINDS.has(kind):
		_add_ripple(0.95 if kind == LOG else 0.75)
		_float_bob()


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


static func _mat(key: String, color: Color) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.85
		_materials[key] = mat
	return _materials[key]
