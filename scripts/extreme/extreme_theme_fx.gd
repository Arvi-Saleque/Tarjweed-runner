extends Node3D
## ExtremeThemeFX - what a season or festival theme adds to an Extreme run
## (Phase 4), on top of its sky, light, fog and weather (ExtremeMaps):
##   spring   pink and red shimul petals drifting down
##   autumn   white kash fluff blowing past
##   winter   (fog and the low winter sun only)
##   monsoon  (the rain and storms only)
##   ramadan  a thin crescent moon over the iftar sky, warm lanterns rising
##   eid      the crescent moon and fireworks bursting far ahead
## The world moves past the rider (the rider stays near z = 0), so this node
## stays put at the origin: its particles are thrown towards the camera.
## No religious symbols beyond the cultural crescent moon and lanterns.

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const FIREWORK_COLORS: Array[Color] = [
	Color("FFD24A"), Color("FF5A6E"), Color("6FE3FF"), Color("B98CFF"), Color("7CFF8A"), Color("FFFFFF"),
]

var theme: String = ""
var _rich: float = 1.0
var _bursts: Array[CPUParticles3D] = []
var _burst_timer: float = 0.4
var _next_burst: int = 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	name = "ExtremeThemeFX"
	add_to_group("extreme_theme_fx")
	var level: String = GraphicsSettings.get_level()
	_rich = 1.0 if level == "high" else (0.7 if level == "medium" else 0.45)
	_rng.randomize()
	if theme.is_empty():
		theme = ExtremeMaps.current_theme()
	match theme:
		"spring":
			_petals([Color("FF6F7D"), Color("E8413C"), Color("FF9AA8")], 0.16, int(70 * _rich), Vector3(0.0, -2.2, 14.0))
		"autumn":
			_petals([Color(0.98, 0.97, 0.93), Color(0.92, 0.9, 0.86)], 0.12, int(60 * _rich), Vector3(2.0, -0.6, 16.0))
		"ramadan":
			_moon(Color(1.0, 0.92, 0.7))
			_lanterns()
		"eid":
			_moon(Color(1.0, 0.95, 0.78))
			for i in 4:
				_bursts.append(_make_burst())


func _process(delta: float) -> void:
	if _bursts.is_empty():
		return
	_burst_timer -= delta
	if _burst_timer > 0.0:
		return
	_burst_timer = _rng.randf_range(0.5, 1.3)
	var b := _bursts[_next_burst % _bursts.size()]
	_next_burst += 1
	b.position = Vector3(_rng.randf_range(-34.0, 34.0), _rng.randf_range(14.0, 24.0), _rng.randf_range(-115.0, -70.0))
	var c: Color = FIREWORK_COLORS[_rng.randi() % FIREWORK_COLORS.size()]
	(b.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = c
	(b.mesh.surface_get_material(0) as StandardMaterial3D).emission = c
	b.restart()
	b.emitting = true


## Small flat flakes (petals, fluff) drifting down and streaming past.
func _petals(colors: Array, size: float, amount: int, velocity: Vector3) -> void:
	for i in colors.size():
		var p := CPUParticles3D.new()
		p.name = "Petals_%d" % i
		p.amount = maxi(amount / colors.size(), 8)
		p.lifetime = 4.0
		p.preprocess = 4.0
		p.local_coords = false
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(16.0, 5.0, 40.0)
		p.position = Vector3(0.0, 7.0, -45.0)
		p.direction = velocity.normalized()
		p.spread = 18.0
		p.initial_velocity_min = velocity.length() * 0.7
		p.initial_velocity_max = velocity.length() * 1.1
		p.gravity = Vector3(0.0, -1.2, 0.0)
		p.angular_velocity_min = -200.0
		p.angular_velocity_max = 200.0
		p.angle_min = 0.0
		p.angle_max = 360.0
		var quad := QuadMesh.new()
		quad.size = Vector2(size, size * 0.7)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = colors[i]
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		quad.material = mat
		p.mesh = quad
		add_child(p)


## A thin crescent moon low in the sky (a shader on one quad).
func _moon(color: Color) -> void:
	var moon := MeshInstance3D.new()
	moon.name = "Moon"
	var quad := QuadMesh.new()
	quad.size = Vector2(26.0, 26.0)
	moon.mesh = quad
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec4 moon_color : source_color = vec4(1.0, 0.92, 0.7, 1.0);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float disc = 1.0 - smoothstep(0.46, 0.5, r);
	float bite = 1.0 - smoothstep(0.4, 0.44, length(p - vec2(0.2, -0.1)));
	float body = clamp(disc - bite, 0.0, 1.0);
	float halo = (1.0 - smoothstep(0.3, 1.0, r)) * 0.18;
	ALBEDO = moon_color.rgb * (1.0 + body * 0.4);
	ALPHA = clamp(body + halo, 0.0, 1.0);
}
"""
	mat.shader = sh
	mat.set_shader_parameter("moon_color", color)
	moon.material_override = mat
	# Up and to the left, inside the camera's 200 m and above the clouds'
	# usual height.
	moon.position = Vector3(-42.0, 36.0, -155.0)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)


## Warm paper lanterns rising slowly far ahead (the iftar evening).
func _lanterns() -> void:
	var p := CPUParticles3D.new()
	p.name = "Lanterns"
	p.amount = int(26 * _rich) + 6
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(60.0, 4.0, 40.0)
	p.position = Vector3(0.0, 6.0, -120.0)
	p.direction = Vector3(0.0, 1.0, 0.25)
	p.spread = 12.0
	p.initial_velocity_min = 1.2
	p.initial_velocity_max = 2.2
	p.gravity = Vector3.ZERO
	var box := BoxMesh.new()
	box.size = Vector3(0.5, 0.7, 0.5)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.64, 0.28)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.6, 0.24)
	mat.emission_energy_multiplier = 3.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	box.material = mat
	p.mesh = box
	add_child(p)


func _make_burst() -> CPUParticles3D:
	var b := CPUParticles3D.new()
	b.name = "Firework"
	b.emitting = false
	b.one_shot = true
	b.amount = int(64 * _rich) + 20
	b.lifetime = 1.6
	b.explosiveness = 1.0
	b.local_coords = true
	b.direction = Vector3.UP
	b.spread = 180.0
	b.initial_velocity_min = 12.0
	b.initial_velocity_max = 16.0
	b.gravity = Vector3(0.0, -4.0, 0.0)
	b.damping_min = 2.0
	b.damping_max = 3.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	b.color_ramp = fade
	var ball := SphereMesh.new()
	ball.radius = 0.42
	ball.height = 0.84
	ball.radial_segments = 6
	ball.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.emission_enabled = true
	mat.emission_energy_multiplier = 3.0
	ball.material = mat
	b.mesh = ball
	add_child(b)
	return b
