extends RefCounted
## NatureMeshes - plants, rocks, ground and water (assets/premium/nature, made
## by tools/blender/nature): mango, jackfruit, coconut, banana, bamboo, rice,
## shapla, reeds ... Every plant is one mesh and all share one material: the
## leaf atlas times the vertex colour, whose alpha says how far the wind
## moves that point. So any number can be joined (StaticBatch) or instanced.
## Low graphics take the "_low" version.

const DIR := "res://assets/premium/nature/"
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const KINDS: Array[String] = [
	"mango", "jackfruit", "krishnachura", "tree_round", "tree_tall", "coconut", "coconut_b", "taal", "banana", "bamboo",
	"bush", "bush_hibiscus", "bush_pink", "taro", "fern", "grass_a", "grass_b", "flower_red", "flower_yellow",
	"flower_purple", "flower_pink", "reed", "kash", "lily", "rice_a", "rice_b", "treeline", "rock_a", "rock_b", "rock_c",
	"home_land", "home_water",
]

const PLANT_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(TIME * 1.2 + wp.x * 0.4 + wp.z * 0.3) + 0.45 * sin(TIME * 2.7 + wp.x * 1.7 + wp.y * 1.3);
	VERTEX += vec3(w, -0.25 * abs(w), w * 0.6) * COLOR.a * 0.10;
}
void fragment() {
	vec4 leaf = texture(atlas, UV);
	if (leaf.a < 0.42) {
		discard;
	}
	vec3 paint = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	ALBEDO = min(leaf.rgb * paint * 1.25, vec3(1.0));
	// A leaf has one soft light on both sides.
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ROUGHNESS = 1.0;
	SPECULAR = 0.05;
}
"""
## The painted map (R earth, G wet sand, B light, A depth) lies over a square of
## the world; beyond it there is only grass.
const GROUND_SHADER := """
shader_type spatial;
uniform sampler2D map : filter_linear_mipmap, repeat_disable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec3 box;
uniform vec4 grass_dark : source_color = vec4(0.30, 0.52, 0.17, 1.0);
uniform vec4 grass_light : source_color = vec4(0.58, 0.76, 0.29, 1.0);
uniform vec4 grass_dry : source_color = vec4(0.70, 0.76, 0.36, 1.0);
uniform vec4 earth_dark : source_color = vec4(0.52, 0.37, 0.24, 1.0);
uniform vec4 earth_light : source_color = vec4(0.83, 0.67, 0.47, 1.0);
uniform vec4 sand : source_color = vec4(0.86, 0.73, 0.49, 1.0);
uniform vec4 mud : source_color = vec4(0.42, 0.36, 0.26, 1.0);
varying vec3 wp;
varying float up;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = NORMAL.y;
}
void fragment() {
	vec2 uv = (wp.xz - box.xy) / box.z;
	vec2 rim = smoothstep(vec2(0.0), vec2(0.03), uv) * smoothstep(vec2(0.0), vec2(0.03), 1.0 - uv);
	float inside = rim.x * rim.y;
	vec4 m = mix(vec4(0.0, 0.0, 1.0, 0.0), texture(map, uv), inside);
	vec3 d = texture(detail, wp.xz * 0.30).rgb;
	float big = texture(detail, wp.xz * 0.037).b;
	float mid = texture(detail, wp.zx * 0.13).b;
	vec3 grass = mix(grass_dark.rgb, grass_light.rgb, clamp(big * 0.7 + mid * 0.45 + COLOR.g * 0.2 - 0.15, 0.0, 1.0));
	grass = mix(grass, grass_dry.rgb, smoothstep(0.58, 0.85, mid * 0.6 + (1.0 - big) * 0.5) * 0.55);
	grass *= 0.72 + 0.56 * d.r;
	vec3 earth = mix(earth_dark.rgb, earth_light.rgb, clamp(d.g * 0.75 + mid * 0.45 - 0.05, 0.0, 1.0));
	vec3 shore = mix(sand.rgb, mud.rgb, smoothstep(0.0, 0.10, m.a + (0.5 - d.g) * 0.06)) * (0.80 + 0.40 * d.g);
	float ragged = (d.g - 0.5) * 0.45 + (d.r - 0.5) * 0.25;
	vec3 c = mix(grass, earth, smoothstep(0.34, 0.62, m.r + ragged * step(0.02, m.r)));
	c = mix(c, earth * 0.92, smoothstep(0.90, 0.72, up + ragged * 0.2));
	c = mix(c, shore, smoothstep(0.36, 0.66, m.g + ragged * step(0.02, m.g)));
	c = mix(c, vec3(0.34, 0.53, 0.34), COLOR.r * 0.65);
	ALBEDO = c * mix(vec3(0.62, 0.66, 0.78), vec3(1.0), m.b) * mix(0.75, 1.0, m.b);
	ROUGHNESS = 1.0;
	SPECULAR = 0.03;
}
"""
const WATER_SHADER := """
shader_type spatial;
uniform sampler2D map : filter_linear_mipmap, repeat_disable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec3 box;
uniform float rich = 1.0;
uniform vec4 bed : source_color = vec4(0.66, 0.74, 0.55, 1.0);
uniform vec4 shallow : source_color = vec4(0.32, 0.74, 0.72, 1.0);
uniform vec4 middle : source_color = vec4(0.10, 0.52, 0.64, 1.0);
uniform vec4 deep : source_color = vec4(0.05, 0.36, 0.55, 1.0);
uniform vec4 sky : source_color = vec4(0.70, 0.87, 0.96, 1.0);
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = (wp.xz - box.xy) / box.z;
	vec2 rim = smoothstep(vec2(0.0), vec2(0.03), uv) * smoothstep(vec2(0.0), vec2(0.03), 1.0 - uv);
	float a = texture(detail, wp.xz * vec2(0.085, 0.13) + TIME * vec2(0.011, 0.017)).b;
	float b = a;
	if (rich > 0.5) {
		b = texture(detail, wp.zx * vec2(0.17, 0.21) - TIME * vec2(0.019, 0.010)).b;
	}
	float wave = a + b - 1.0;
	float dep = mix(COLOR.r, texture(map, uv + vec2(wave) * 0.0016).a, rim.x * rim.y);
	float q = clamp(dep + wave * 0.10, 0.0, 1.0);
	vec3 c = mix(bed.rgb, shallow.rgb, smoothstep(0.0, 0.16, q));
	c = mix(c, middle.rgb, smoothstep(0.12, 0.55, q));
	c = mix(c, deep.rgb, smoothstep(0.50, 1.0, q));
	float away = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	c = mix(c, sky.rgb, clamp(0.62 * away * away * away + 0.10 * wave, 0.0, 0.6));
	// Light nets on the ripples, a few glints, a breathing line of foam.
	c += vec3(0.10, 0.12, 0.11) * smoothstep(0.050, 0.0, abs(wave - 0.04)) * smoothstep(0.05, 0.30, dep);
	c += vec3(0.6) * rich * smoothstep(0.93, 1.0, sin(wp.x * 5.0 + wave * 9.0) * sin(wp.z * 6.5 - TIME * 0.9)) * smoothstep(0.10, 0.35, wave);
	float line = dep - 0.040 - 0.018 * sin(TIME * 0.8 + wp.x * 1.1 + wp.z * 0.7 + a * 7.0);
	float foam = smoothstep(0.034, 0.008, abs(line)) * (0.55 + 0.9 * b);
	ALBEDO = mix(c, vec3(0.95, 0.98, 0.97), clamp(foam, 0.0, 0.85));
	ROUGHNESS = 0.35;
	SPECULAR = 0.35;
}
"""
## Rings that a duck or a boat leaves on the water. Instance custom: x = phase,
## y = 0 rings, 1 a wake behind (local -x).
const RIPPLE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying vec2 p;
varying flat vec4 kind;
void vertex() { p = VERTEX.xz * 2.0; kind = INSTANCE_CUSTOM; }
void fragment() {
	float r = length(p);
	float rings = smoothstep(0.55, 1.0, sin((r * 2.6 - TIME * 0.55 + kind.x) * 6.2832));
	float around = rings * smoothstep(1.0, 0.45, r) * smoothstep(0.10, 0.25, r);
	float back = 0.75 - p.x;
	float arm = abs(p.y) - 0.14 - back * 0.26;
	float wake = smoothstep(0.075, 0.0, abs(arm)) + 0.6 * smoothstep(0.06, 0.0, abs(arm + 0.14)) * (0.5 + 0.5 * sin(back * 14.0 - TIME * 3.0));
	wake *= smoothstep(0.0, 0.15, back) * smoothstep(1.7, 0.5, back);
	ALBEDO = vec3(0.93, 0.98, 1.0);
	ALPHA = clamp(mix(around * 0.55, wake * 0.85, kind.y), 0.0, 1.0);
}
"""

static var _cache: Dictionary = {}


static func has_kind(kind: String) -> bool:
	return KINDS.has(kind)


static func get_mesh(kind: String) -> ArrayMesh:
	var path := DIR + kind + ".glb"
	if GraphicsSettings.get_level() == "low" and ResourceLoader.exists(DIR + kind + "_low.glb"):
		path = DIR + kind + "_low.glb"
	if _cache.has(path):
		return _cache[path]
	var mesh: ArrayMesh = null
	var packed := load(path) as PackedScene
	var root := packed.instantiate() if packed else null
	if root:
		for node: Node in root.find_children("*", "MeshInstance3D", true, false):
			mesh = (node as MeshInstance3D).mesh as ArrayMesh
		root.free()
	if mesh:
		mesh.surface_set_material(0, plant_material())
	else:
		push_warning("NatureMeshes: no model for '%s'" % kind)
	_cache[path] = mesh
	return mesh


static func plant_material() -> ShaderMaterial:
	if not _cache.has("plant"):
		var material := _shader_material(PLANT_SHADER)
		material.set_shader_parameter("atlas", load(DIR + "T_Nature.png"))
		_cache["plant"] = material
	return _cache["plant"]


## The ground under a painted map; `box` = west edge, north edge, side (metres).
static func ground_material(map: Texture2D, box: Vector3) -> ShaderMaterial:
	return _mapped(GROUND_SHADER, map, box)


## A river over the same map. `sky`: the colour it mirrors far away.
static func water_material(map: Texture2D, box: Vector3, sky: Color) -> ShaderMaterial:
	var material := _mapped(WATER_SHADER, map, box)
	material.set_shader_parameter("sky", sky)
	material.set_shader_parameter("rich", 0.0 if GraphicsSettings.get_level() == "low" else 1.0)
	return material


## Rings and wakes, all in one draw: place them with set_ripple.
static func ripples(count: int) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	mm.mesh = plane
	mm.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	if not _cache.has("ripple"):
		_cache["ripple"] = _shader_material(RIPPLE_SHADER)
	node.material_override = _cache["ripple"]
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Four soft painted clouds on cards.
static func cloud_mesh(which: int) -> ArrayMesh:
	var key := "cloud%d" % (which % 4)
	if not _cache.has(key):
		var o := Vector2(0.5 * float(which % 2), 0.5 * float(which % 4 / 2))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(o + c * 0.5)
			st.add_vertex(Vector3(c.x - 0.5, 0.5 - c.y, 0.0))
		var mesh := st.commit()
		if not _cache.has("cloud"):
			var material := StandardMaterial3D.new()
			material.albedo_texture = load(DIR + "T_Clouds.png")
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.disable_fog = true
			_cache["cloud"] = material
		mesh.surface_set_material(0, _cache["cloud"])
		_cache[key] = mesh
	return _cache[key]


static func _mapped(code: String, map: Texture2D, box: Vector3) -> ShaderMaterial:
	var material := _shader_material(code)
	material.set_shader_parameter("map", map)
	material.set_shader_parameter("detail", load(DIR + "T_Ground.png"))
	material.set_shader_parameter("box", box)
	return material


static func _shader_material(code: String) -> ShaderMaterial:
	if not _cache.has(code):
		var shader := Shader.new()
		shader.code = code
		_cache[code] = shader
	var material := ShaderMaterial.new()
	material.shader = _cache[code]
	return material
