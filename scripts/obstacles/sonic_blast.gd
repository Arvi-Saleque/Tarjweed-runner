extends Node3D
## SonicBlast — Visual effect for the rock-destroying shockwave.
## Creates expanding ring + sparks + smoke.
##
## Uses CPUParticles3D (no GPU particle shader to compile on the first blast)
## and shares meshes and materials between blasts, so a blast builds almost
## nothing new mid-run. The flash light is skipped where
## GraphicsSettings.dynamic_effect_lights_enabled() says so (phones).
## warmup_mode is used once while the game scene loads, to draw the effect
## for a few frames behind the fade so its shaders are ready before play.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

var warmup_mode: bool = false

var _ring: MeshInstance3D = null
var _ring_material: StandardMaterial3D = null
var _sparks: CPUParticles3D = null
var _smoke: CPUParticles3D = null
var _flash: OmniLight3D = null
var _timer: float = 0.0
var _active: bool = false

# Shared between every blast, keyed by theme ("cyber" / "nature").
static var _shared: Dictionary = {}


func start() -> void:
	_active = true
	_timer = 0.0
	var res: Dictionary = _get_shared(GameManager.is_cyberprank_theme())
	if GameManager.is_cyberprank_theme():
		_create_shockwave_ring(res)
	_create_sparks(res)
	_create_smoke(res)
	if not warmup_mode and GraphicsSettings.dynamic_effect_lights_enabled():
		_create_flash()


func _process(delta: float) -> void:
	if not _active:
		return

	_timer += delta

	# Expand the shockwave ring
	if _ring:
		var scale_val: float = 1.0 + _timer * 12.0
		_ring.scale = Vector3(scale_val, scale_val, scale_val)
		if _ring_material:
			_ring_material.albedo_color.a = clampf(1.0 - _timer * 1.5, 0.0, 1.0)

	# Fade flash
	if _flash:
		_flash.light_energy = maxf(0.0, 8.0 - _timer * 16.0)

	# Clean up after effect finishes
	if _timer > 2.0:
		queue_free()


static func _get_shared(is_cyber: bool) -> Dictionary:
	var key: String = "cyber" if is_cyber else "nature"
	if _shared.has(key):
		return _shared[key]

	var res: Dictionary = {}

	# Shockwave ring (cyber only). Each blast fades its own copy of the material.
	var torus := TorusMesh.new()
	torus.inner_radius = 0.8
	torus.outer_radius = 1.2
	torus.rings = 16
	torus.ring_segments = 24
	res["ring_mesh"] = torus
	var ring_mat := StandardMaterial3D.new()
	var ring_color := Color(0.88, 0.78, 0.48, 0.82)
	var emission_color := Color(0.44, 0.86, 0.34)
	if is_cyber:
		ring_color = Color(1.0, 0.64, 0.18, 0.78)
		emission_color = Color(1.0, 0.22, 0.05)
	ring_mat.albedo_color = ring_color
	ring_mat.emission_enabled = true
	ring_mat.emission = emission_color
	ring_mat.emission_energy_multiplier = 5.2 if is_cyber else 3.1
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.no_depth_test = true
	ring_mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	res["ring_material"] = ring_mat

	# Sparks
	var spark_mesh := QuadMesh.new()
	spark_mesh.size = Vector2(0.2, 0.2)
	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = Color(0.96, 0.86, 0.46) if not is_cyber else Color(1.0, 0.74, 0.24)
	spark_mat.emission_enabled = true
	spark_mat.emission = Color(0.56, 0.86, 0.30) if not is_cyber else Color(1.0, 0.24, 0.04)
	spark_mat.emission_energy_multiplier = 2.4 if not is_cyber else 3.0
	spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	spark_mesh.material = spark_mat
	res["spark_mesh"] = spark_mesh

	# Smoke
	var smoke_mesh := QuadMesh.new()
	smoke_mesh.size = Vector2(1.0, 1.0)
	var smoke_mat := StandardMaterial3D.new()
	smoke_mat.albedo_color = Color(0.58, 0.52, 0.34, 0.58) if not is_cyber else Color(0.34, 0.16, 0.08, 0.42)
	smoke_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smoke_mesh.material = smoke_mat
	res["smoke_mesh"] = smoke_mesh

	_shared[key] = res
	return res


func _create_shockwave_ring(res: Dictionary) -> void:
	## Expanding torus/ring for the sonic blast wave
	_ring = MeshInstance3D.new()
	_ring.mesh = res["ring_mesh"]
	_ring_material = (res["ring_material"] as StandardMaterial3D).duplicate() as StandardMaterial3D
	_ring.set_surface_override_material(0, _ring_material)
	_ring.rotation.x = deg_to_rad(90)  # Ring expands outward horizontally
	add_child(_ring)


func _create_sparks(res: Dictionary) -> void:
	var is_cyber: bool = GameManager.is_cyberprank_theme()
	_sparks = CPUParticles3D.new()
	_sparks.amount = 44 if is_cyber else 30
	_sparks.lifetime = 0.8
	_sparks.one_shot = true
	_sparks.explosiveness = 1.0
	_sparks.direction = Vector3(0, 1, 0)
	_sparks.spread = 180.0
	_sparks.initial_velocity_min = 8.0 if is_cyber else 5.0
	_sparks.initial_velocity_max = 16.0 if is_cyber else 11.5
	_sparks.gravity = Vector3(0, -8, 0)
	_sparks.scale_amount_min = 0.05
	_sparks.scale_amount_max = 0.15
	_sparks.mesh = res["spark_mesh"]
	_sparks.emitting = true
	add_child(_sparks)


func _create_smoke(res: Dictionary) -> void:
	var is_cyber: bool = GameManager.is_cyberprank_theme()
	_smoke = CPUParticles3D.new()
	_smoke.amount = 28 if is_cyber else 20
	_smoke.lifetime = 1.5
	_smoke.one_shot = true
	_smoke.explosiveness = 0.9
	_smoke.direction = Vector3(0, 1, 0)
	_smoke.spread = 120.0
	_smoke.initial_velocity_min = 2.0
	_smoke.initial_velocity_max = 5.0
	_smoke.gravity = Vector3(0, 1, 0)  # Smoke rises
	_smoke.scale_amount_min = 0.5
	_smoke.scale_amount_max = 1.5
	_smoke.damping_min = 2.0
	_smoke.damping_max = 4.0
	_smoke.mesh = res["smoke_mesh"]
	_smoke.emitting = true
	add_child(_smoke)


func _create_flash() -> void:
	## Bright flash of light on impact
	_flash = OmniLight3D.new()
	_flash.light_color = Color(0.84, 0.78, 0.46) if not GameManager.is_cyberprank_theme() else Color(1.0, 0.46, 0.10)
	_flash.light_energy = 10.0 if GameManager.is_cyberprank_theme() else 6.0
	_flash.omni_range = 18.0 if GameManager.is_cyberprank_theme() else 13.0
	_flash.omni_attenuation = 2.0
	add_child(_flash)
