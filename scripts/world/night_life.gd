extends Node3D
## NightLife - fireflies (jonaki) at evening and night, and stars and a moon
## at night, for the Letters stages that are played after sunset.
##
## Everything follows the camera along the road, like SkyClouds: stars and
## the moon sit still in the sky, the fireflies drift around the runner.
## Cost: one MultiMesh for the stars (one draw), one moon mesh and one small
## CPUParticles3D for the fireflies. All unshaded, no shadows.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const STAR_COUNTS: Dictionary = {"low": 50, "medium": 90, "high": 140}
const FIREFLY_COUNTS: Dictionary = {"low": 14, "medium": 26, "high": 40}
const STAR_DISTANCE: float = 165.0

var fireflies: bool = true
var stars: bool = false

var _fireflies_node: CPUParticles3D = null


func _ready() -> void:
	top_level = true
	var level: String = GraphicsSettings.get_level()
	if stars:
		_add_stars(int(STAR_COUNTS.get(level, 90)))
		_add_moon()
	if fireflies:
		_add_fireflies(int(FIREFLY_COUNTS.get(level, 26)))


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		global_position = Vector3(0.0, 0.0, camera.global_position.z)


static func _unshaded(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.disable_fog = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return material


func _add_stars(count: int) -> void:
	var star := SphereMesh.new()
	star.radius = 0.45
	star.height = 0.9
	star.radial_segments = 4
	star.rings = 2
	star.material = _unshaded(Color(1.0, 0.97, 0.85))
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = star
	multimesh.instance_count = count
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	for i in count:
		# Upper sky in front of and beside the runner.
		var yaw: float = rng.randf_range(-1.35, 1.35)
		var pitch: float = rng.randf_range(0.10, 1.2)
		var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))
		var s: float = rng.randf_range(0.6, 1.5)
		multimesh.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(s, s, s)), dir * STAR_DISTANCE))
	var instance := MultiMeshInstance3D.new()
	instance.name = "Stars"
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.custom_aabb = AABB(Vector3(-200.0, -10.0, -200.0), Vector3(400.0, 220.0, 400.0))
	add_child(instance)


## A big pale moon ahead and to the left, with two soft grey patches.
func _add_moon() -> void:
	var moon := MeshInstance3D.new()
	moon.name = "Moon"
	var disc := SphereMesh.new()
	disc.radius = 6.0
	disc.height = 12.0
	disc.radial_segments = 16
	disc.rings = 8
	disc.material = _unshaded(Color(1.0, 0.96, 0.80))
	moon.mesh = disc
	moon.position = Vector3(-55.0, 72.0, -140.0)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)
	for patch: Array in [[Vector3(-1.8, 1.4, 5.0), 1.6], [Vector3(2.0, -1.2, 5.2), 1.2]]:
		var spot := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = float(patch[1])
		sphere.height = float(patch[1]) * 0.6
		sphere.radial_segments = 10
		sphere.rings = 4
		sphere.material = _unshaded(Color(0.86, 0.84, 0.74))
		spot.mesh = sphere
		spot.position = patch[0]
		spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		moon.add_child(spot)


## Fireflies: small glowing dots that drift slowly beside the road and
## blink on and off.
func _add_fireflies(count: int) -> void:
	var particles := CPUParticles3D.new()
	particles.name = "Fireflies"
	particles.amount = count
	particles.lifetime = 4.0
	particles.randomness = 0.6
	particles.fixed_fps = 30
	particles.local_coords = false
	particles.position = Vector3(0.0, 1.4, -16.0)
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(12.0, 1.1, 16.0)
	particles.direction = Vector3(0.0, 0.3, 0.0)
	particles.spread = 180.0
	particles.initial_velocity_min = 0.1
	particles.initial_velocity_max = 0.45
	particles.gravity = Vector3.ZERO
	particles.scale_amount_min = 0.7
	particles.scale_amount_max = 1.2
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 0.45, 0.6, 0.8, 1.0])
	ramp.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0), Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.15),
		Color(1.0, 1.0, 1.0, 1.0), Color(1.0, 1.0, 1.0, 0.9), Color(1.0, 1.0, 1.0, 0.0),
	])
	particles.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2(0.11, 0.11)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.vertex_color_use_as_albedo = true
	material.albedo_color = Color(0.80, 1.0, 0.30)
	material.albedo_texture = preload("res://scripts/world/firefly_pickups.gd")._glow_texture()   # soft and round
	quad.material = material
	particles.mesh = quad
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(particles)
	_fireflies_node = particles
