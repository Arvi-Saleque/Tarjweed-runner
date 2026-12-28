extends "res://scripts/learning/activities/place_stage.gd"
## DeepStage - under the water of the village pond (level 1.3): sand and pebbles, plants that sway, the
## stems of the lilies going up to their leaves, beams of light from above, fish that pass by and small
## bubbles. All of it real models of the village and the pond; the water is only its colour and its light.

const Pond = preload("res://scripts/learning/activities/pond_stage.gd")
const FISH: Array[String] = ["koi", "rui", "tilapia", "lal", "katla"]
const PLANTS := [
	["pandan", -4.9, -1.6, 0.9, 0.3], ["pandan", 5.1, -1.2, 1.0, 1.7], ["reed", -5.6, -3.4, 1.0, 0.4], ["reed", 5.8, -3.8, 1.1, 2.0], ["fern", -3.9, 1.3, 1.1, 0.8], ["fern", 4.2, 1.5, 1.0, 2.2],
	["taro", -6.4, 0.2, 0.8, 1.0], ["taro", 6.6, 0.3, 0.8, 0.2], ["grass_a", -3.0, -2.2, 1.2, 0.0], ["grass_b", 3.1, -2.6, 1.2, 1.0], ["grass_a", 1.2, -4.0, 1.3, 2.0], ["grass_b", -1.4, -4.6, 1.3, 0.6],
	["rock_a", -4.1, 0.4, 0.8, 0.5], ["rock_b", 4.4, 0.2, 0.8, 1.6], ["rock_c", -2.6, -3.2, 1.0, 2.0], ["rock_a", 2.7, -4.4, 1.2, 0.1], ["rock_b", 6.0, 2.2, 0.6, 0.9],
]
const BEAM := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float lag = 0.0;
void fragment() {
	float side = smoothstep(0.0, 0.5, UV.x) * smoothstep(1.0, 0.5, UV.x);
	float down = smoothstep(1.0, 0.1, UV.y) * smoothstep(0.0, 0.12, UV.y);
	ALBEDO = vec3(0.62, 0.95, 0.86) * (0.7 + 0.3 * sin(TIME * 0.5 + lag));
	ALPHA = side * down * 0.16;
}
"""
const FAR := """
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
void fragment() {
	float up = 1.0 - UV.y;
	ALBEDO = mix(vec3(0.16, 0.62, 0.64), vec3(0.62, 0.93, 0.88), smoothstep(0.30, 0.85, up));
}
"""
## The land of the pond's bed: sand, with the net of light the waves throw on it.
const BED := """
shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float g = texture(detail, wp.xz * 0.30).g;
	vec3 c = mix(vec3(0.50, 0.62, 0.46), vec3(0.78, 0.82, 0.60), g);
	float wave = texture(detail, wp.xz * vec2(0.085, 0.13) + TIME * vec2(0.012, 0.018)).b + texture(detail, wp.zx * vec2(0.17, 0.21) - TIME * vec2(0.020, 0.011)).b - 1.0;
	c += vec3(0.20, 0.24, 0.16) * smoothstep(0.10, 0.0, abs(wave - 0.04));
	ALBEDO = mix(c, vec3(0.16, 0.62, 0.64), smoothstep(9.0, 23.0, -VERTEX.z));
}
"""

var _swimmers: Array = []        # [node, how far along, pace, height, depth, way]
var _bubbles: MultiMeshInstance3D


static func build(into: Control) -> Node3D:
	var deep := new() as Node3D
	deep.name = "Deep"
	deep.set("stage", into)
	into.world.add_child(deep)
	deep.call("_fill")
	return deep


func _fill() -> void:
	view = [Vector3(0.0, 2.35, 9.2), Vector3(0.0, 1.85, 0.0), 39.0]
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	var env: Environment = stage.env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("2FA3A6")
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_light_color = Color("2FA3A6")
	env.fog_light_energy = 1.0
	env.fog_density = 0.012
	env.ambient_light_color = Color("BFF0E4")
	env.ambient_light_energy = 0.75
	stage.sun.light_color = Color("D8FFF0")
	stage.sun.rotation_degrees = Vector3(-68.0, 20.0, 0.0)
	stage.sun.shadow_enabled = false
	var far := MeshInstance3D.new()   # the water itself, light above and dark below
	var wall := QuadMesh.new()
	wall.size = Vector2(70, 26)
	far.mesh = wall
	far.position = Vector3(0.0, 6.0, -17.0)
	far.material_override = made(FAR)
	far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(far)
	var bed := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 40)
	bed.mesh = plane
	bed.position.z = -8.0
	var look := made(BED)
	look.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	bed.material_override = look
	add_child(bed)
	for one: Array in PLANTS:
		var node := stage.call("add_nature", one[0], Vector3(one[1], -0.02, one[2]), one[3], one[4], self) as MeshInstance3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Lilies seen from below: a leaf up there, its stem down to the sand.
	for one: Array in [[-3.4, -1.0, 1.3], [3.8, -1.8, 1.5], [-1.7, -5.0, 1.6], [6.0, -5.0, 1.4]]:
		var leaf := put("lotus_leaf", Vector3(one[0], 4.65, one[1]), one[2], one[0], self)
		leaf.rotation.x = PI
		var stem := MeshInstance3D.new()
		var tube := CylinderMesh.new()
		tube.top_radius = 0.035
		tube.bottom_radius = 0.05
		tube.height = 4.7
		tube.radial_segments = 6
		stem.mesh = tube
		stem.material_override = stage.call("plain", Color("4F9A58"))
		stem.position = Vector3(one[0], 2.3, one[1])
		stem.rotation.z = 0.04 * sin(one[0] * 3.0)
		add_child(stem)
	for k in (3 if _low else 6):
		var beam := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(1.5 + 0.5 * (k % 3), 9.0)
		beam.mesh = quad
		beam.material_override = made(BEAM).duplicate()
		(beam.material_override as ShaderMaterial).set_shader_parameter("lag", 1.7 * k)
		beam.position = Vector3(-6.0 + 2.5 * k, 3.4, -2.5 - 0.7 * (k % 3))
		beam.rotation.z = -0.28
		add_child(beam)
	for k in (3 if _low else 6):
		var fish := Pond.new()
		fish.set("stage", stage)
		var one: MeshInstance3D = fish.call("add_fish", FISH[k % FISH.size()], self, 0.62 + 0.10 * (k % 3))
		fish.free()
		(one.get_meta("look") as ShaderMaterial).set_shader_parameter("surface", -50.0)
		_swimmers.append([one, -9.0 + 3.2 * k, 0.55 + 0.12 * (k % 4), 1.0 + 0.62 * ((k * 2) % 5), -2.4 - 0.9 * (k % 3), 1.0 if k % 2 == 0 else -1.0])
	_make_bubbles()
	add_effects()


func _make_bubbles() -> void:
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 12
	ball.rings = 6
	_bubbles = MultiMeshInstance3D.new()
	_bubbles.multimesh = MultiMesh.new()
	_bubbles.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_bubbles.multimesh.mesh = ball
	_bubbles.multimesh.instance_count = 14 if _low else 28
	_bubbles.material_override = made(BUBBLE)
	_bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bubbles.custom_aabb = AABB(Vector3(-12, -1, -8), Vector3(24, 9, 14))
	add_child(_bubbles)


## A bubble: nearly nothing in its middle, bright at the rim, one spark.
const BUBBLE := """
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = pow(1.0 - max(0.0, n.z), 2.2);
	float spark = smoothstep(0.93, 0.98, dot(n, normalize(vec3(-0.5, 0.6, 0.65))));
	ALBEDO = mix(vec3(0.80, 1.0, 0.98), vec3(1.0), spark);
	ALPHA = clamp(0.10 + 0.75 * edge + spark, 0.0, 1.0);
}
"""


func _process(delta: float) -> void:
	super._process(delta)
	for one: Array in _swimmers:
		one[1] = float(one[1]) + delta * float(one[2])
		var fish: MeshInstance3D = one[0]
		var x := fposmod(float(one[1]) + 11.0, 22.0) - 11.0
		fish.position = Vector3(x * float(one[5]), float(one[3]) + 0.12 * sin(_t * 0.7 + float(one[4])), float(one[4]))
		fish.rotation.y = PI * 0.5 * float(one[5])
		(fish.get_meta("look") as ShaderMaterial).set_shader_parameter("beat", _t * 7.0 + float(one[4]) * 3.0)
	for i in _bubbles.multimesh.instance_count:
		var k := float(i)
		var up := fposmod(k * 1.31 + _t * (0.55 + 0.12 * sin(k * 5.0)), 5.6)
		var column := float(i % 5)
		_bubbles.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.03 + 0.035 * absf(sin(k * 2.7)))),
			Vector3([-4.3, 4.6, -2.2, 2.6, 6.2][i % 5] + 0.14 * sin(_t * 2.0 + k), up, [-0.4, -0.9, -3.2, -3.6, 1.2][i % 5])))
