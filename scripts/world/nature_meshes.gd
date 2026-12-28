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
	"tea_terrace_a", "tea_terrace_b", "tea_hill", "shade_tree", "guava_tree", "guava_bed", "hyacinth", "hijol", "kanda",
	"blue_hill", "sundari", "keora", "golpata", "garan", "roots", "jhau", "pandan", "forest_hill", "lily_pad", "mustard", "vine", "hedge",
	"home_land", "home_water",
]
## The names the runs and stages use -> [model, size against the old shape].
const ALIAS := {
	"coconut": ["coconut", 1.16], "taal": ["taal", 1.45], "banana": ["banana", 0.90], "mango": ["mango", 1.30],
	"jackfruit": ["jackfruit", 1.30], "bamboo": ["bamboo", 1.35], "krishnachura": ["krishnachura", 1.18], "shapla": ["lily", 0.75],
	"sundari": ["sundari", 1.0], "keora": ["keora", 1.15], "golpata": ["golpata", 1.05], "garan": ["garan", 1.1], "roots": ["roots", 0.95],
	"kash": ["kash", 1.08], "hyacinth": ["hyacinth", 1.05], "tea_terrace_a": ["tea_terrace_a", 1.0], "tea_terrace_b": ["tea_terrace_b", 1.0],
	"shade_tree": ["shade_tree", 1.0], "tea_hill": ["tea_hill", 1.0], "jhau": ["jhau", 1.0], "forest_hill": ["forest_hill", 1.0], "pandan": ["pandan", 1.0],
	"guava_tree": ["guava_tree", 1.05], "guava_bed": ["guava_bed", 1.0], "hijol": ["hijol", 1.15], "kanda": ["kanda", 1.0], "reeds": ["reed", 1.5],
	"blue_hill": ["blue_hill", 1.0], "mustard": ["mustard", 1.0], "rice_a": ["rice_a", 1.0], "rice_b": ["rice_b", 1.0], "taro": ["taro", 1.0], "fern": ["fern", 1.1],
	"kit_tree_a": ["tree_tall", 1.15], "kit_tree_b": ["mango", 1.50], "kit_tree_c": ["tree_round", 1.22], "kit_tree_small": ["tree_round", 0.74],
	"kit_round_tree_a": ["tree_tall", 1.0], "kit_round_tree_b": ["tree_round", 1.12], "kit_krishnachura": ["krishnachura", 1.15], "kit_radhachura": ["tree_round", 1.35],
	"kit_bush_a": ["bush_pink", 1.0], "kit_bush_b": ["bush", 1.25], "kit_bush_c": ["bush", 0.75], "kit_bush_leafy": ["bush_hibiscus", 0.85],
	"kit_flower_a": ["flower_pink", 1.5], "kit_flower_b": ["flower_yellow", 1.5], "kit_flower_c": ["lily", 2.0], "kit_shapla": ["lily", 2.0],
	"kit_flower_red": ["flower_red", 1.25], "kit_flower_yellow": ["flower_yellow", 1.25], "kit_flower_purple": ["flower_purple", 1.3], "kit_flower_pink": ["flower_pink", 1.25], "kit_grass": ["grass_a", 1.45],
	"kit_palm_tall": ["coconut", 1.38], "kit_palm_bend": ["coconut_b", 1.45], "kit_palm_short": ["coconut_b", 1.15], "kit_bamboo": ["bamboo", 0.74],
	"kit_lily_large": ["lily_pad", 0.92], "kit_lily_small": ["lily_pad", 0.68],
	"kit_rock_large_a": ["rock_a", 2.5], "kit_rock_large_c": ["rock_b", 3.4], "kit_rock_small": ["rock_c", 1.5], "kit_rock_1": ["rock_a", 5.6], "kit_rock_3": ["rock_b", 7.6],
	"kit_rock_5": ["rock_b", 2.6], "kit_rock_7": ["rock_a", 2.4],
	"yard": ["patch", 1.0], "pond": ["patch", 1.18],
	"kit_cloud_a": ["cloud0", 1.0], "kit_cloud_b": ["cloud1", 1.0], "kit_cloud_c": ["cloud2", 1.0], "kit_cloud_d": ["cloud3", 1.0],
}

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
uniform vec4 shallow : source_color = vec4(0.42, 0.74, 0.66, 1.0);
uniform vec4 middle : source_color = vec4(0.16, 0.54, 0.58, 1.0);
uniform vec4 deep : source_color = vec4(0.08, 0.39, 0.49, 1.0);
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


## A soft round shadow on a card, 1 m wide.
static func shadow_mesh() -> ArrayMesh:
	if not _cache.has("shadow"):
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plane.get_mesh_arrays())
		mesh.surface_set_material(0, _shader_material("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	ALBEDO = vec3(0.05, 0.08, 0.10);
	ALPHA = 0.46 * smoothstep(1.0, 0.15, length(UV * 2.0 - 1.0));
}
"""))
		_cache["shadow"] = mesh
	return _cache["shadow"]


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


static func has_alias(kind: String) -> bool:
	return ALIAS.has(kind)


## The model behind an old name, already in the old shape's size.
static func get_alias(kind: String) -> ArrayMesh:
	var entry: Array = ALIAS[kind]
	if str(entry[0]).begins_with("cloud"):
		return cloud_mesh(int(str(entry[0]).right(1)))
	if entry[0] == "patch":
		return patch_mesh(Vector2(9.2, 7.0) if kind == "yard" else Vector2(9.4, 11.4), kind == "pond")
	return scaled(entry[0], entry[1])


static func scaled(model: String, size: float) -> ArrayMesh:
	var key := "%s*%.2f*%s" % [model, size, GraphicsSettings.get_level() == "low"]
	if not _cache.has(key):
		var arrays := get_mesh(model).surface_get_arrays(0)
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.from_scale(Vector3.ONE * size), Vector3.ZERO) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(0, plant_material())
		_cache[key] = mesh
	return _cache[key]


## A trodden yard (or a muddy shore) with a ragged edge, flat on the grass.
static func patch_mesh(size: Vector2, mud: bool = false) -> ArrayMesh:
	var key := "patch%s%s" % [size, mud]
	if not _cache.has(key):
		var plane := PlaneMesh.new()
		plane.size = size
		var mesh := ArrayMesh.new()
		var arrays := plane.get_mesh_arrays()
		arrays[Mesh.ARRAY_VERTEX] = Transform3D(Basis.IDENTITY, Vector3(0, 0.022, 0)) * (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var material := _shader_material(PATCH_SHADER)
		material.set_shader_parameter("detail", load(DIR + "T_Ground.png"))
		material.set_shader_parameter("size", size)
		if mud:
			material.set_shader_parameter("earth_dark", Color(0.42, 0.32, 0.20))
			material.set_shader_parameter("earth_light", Color(0.70, 0.56, 0.36))
		mesh.surface_set_material(0, material)
		_cache[key] = mesh
	return _cache[key]


static func alias_material(kind: String) -> Material:
	if kind.begins_with("kit_cloud"):
		return cloud_material()
	return get_alias(kind).surface_get_material(0)


## Four painted clouds on cards, 7 x 4 m, standing on y = 0 and facing +z.
static func cloud_mesh(which: int) -> ArrayMesh:
	var key := "cloud%d" % (which % 4)
	if not _cache.has(key):
		var o := Vector2(0.5 * float(which % 2), 0.5 * float(which % 4 / 2))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for c: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			st.set_uv(o + c * 0.5)
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.BACK)
			st.add_vertex(Vector3((c.x - 0.5) * 8.4, 4.2 * (1.0 - c.y) - 0.8, 0.0))
		var mesh := st.commit()
		mesh.surface_set_material(0, cloud_material())
		_cache[key] = mesh
	return _cache[key]


static func cloud_material() -> StandardMaterial3D:
	if not _cache.has("cloud"):
		var material := StandardMaterial3D.new()
		material.albedo_texture = load(DIR + "T_Clouds.png")
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.disable_fog = true
		material.vertex_color_use_as_albedo = true
		_cache["cloud"] = material
	return _cache["cloud"]


# =============================================================================
# Runs and stages: ground and water without a painted map
# =============================================================================

## Each place has its own earth: [grass dark, light, dry, road dark, light,
## grain (0 grass blades .. 1 sand and soil)].
const LANDS := {
	"village": [Color(0.27, 0.50, 0.15), Color(0.55, 0.75, 0.27), Color(0.72, 0.72, 0.33), Color(0.52, 0.37, 0.24), Color(0.82, 0.65, 0.45), 0.0],
	"ghat": [Color(0.25, 0.50, 0.20), Color(0.50, 0.73, 0.32), Color(0.74, 0.70, 0.42), Color(0.56, 0.42, 0.27), Color(0.80, 0.65, 0.44), 0.0],
	"tea": [Color(0.14, 0.38, 0.12), Color(0.32, 0.58, 0.19), Color(0.46, 0.52, 0.22), Color(0.44, 0.25, 0.17), Color(0.70, 0.45, 0.32), 0.0],
	"beach": [Color(0.74, 0.61, 0.41), Color(0.88, 0.77, 0.55), Color(0.72, 0.60, 0.42), Color(0.68, 0.55, 0.38), Color(0.86, 0.74, 0.54), 1.0],
	"sundarbans": [Color(0.18, 0.32, 0.13), Color(0.36, 0.48, 0.20), Color(0.42, 0.38, 0.24), Color(0.34, 0.28, 0.21), Color(0.58, 0.49, 0.37), 0.3],
	"fair": [Color(0.50, 0.42, 0.25), Color(0.62, 0.62, 0.30), Color(0.76, 0.60, 0.40), Color(0.60, 0.40, 0.27), Color(0.88, 0.68, 0.47), 0.55],
	"town": [Color(0.80, 0.64, 0.44), Color(0.95, 0.82, 0.62), Color(0.88, 0.70, 0.50), Color(0.80, 0.64, 0.44), Color(0.95, 0.82, 0.62), 1.0],
	"town_green": [Color(0.30, 0.54, 0.18), Color(0.54, 0.76, 0.30), Color(0.70, 0.74, 0.36), Color(0.80, 0.64, 0.44), Color(0.95, 0.82, 0.62), 0.0],
	"guava": [Color(0.18, 0.42, 0.13), Color(0.40, 0.65, 0.21), Color(0.46, 0.42, 0.24), Color(0.40, 0.30, 0.20), Color(0.62, 0.50, 0.34), 0.0],
}
const LAND_SHADER := """
shader_type spatial;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec4 grass_dark : source_color;
uniform vec4 grass_light : source_color;
uniform vec4 grass_dry : source_color;
uniform vec4 earth_dark : source_color;
uniform vec4 earth_light : source_color;
uniform float grain = 0.0;
uniform float rich = 1.0;
// The road runs along z between -edge and edge (0 = no road).
uniform float edge = 0.0;
uniform vec3 lanes = vec3(-2.0, 0.0, 2.0);
// Yards, lanes and shores of a stage: centre x, z, half width, half depth;
// spot_kind: x 0 oval, 1 box, 2 oval pond, 3 box pond.
uniform int spots = 0;
uniform vec4 spot[8];
uniform float spot_kind[8];
// How far the run's world has slid, so the ground travels with it.
uniform float scroll = 0.0;
uniform float rain_wet = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz - vec2(0.0, scroll);
	vec3 d = texture(detail, p * 0.30).rgb;
	float big = texture(detail, p * 0.037).b;
	float mid = rich > 0.5 ? texture(detail, p.yx * 0.13).b : big;
	vec3 land = mix(grass_dark.rgb, grass_light.rgb, clamp(big * 0.8 + mid * 0.5 - 0.15, 0.0, 1.0));
	land = mix(land, grass_dry.rgb, smoothstep(0.56, 0.84, mid * 0.6 + (1.0 - big) * 0.5) * 0.6);
	land *= 0.72 + 0.56 * mix(d.r, d.g, grain);
	vec3 earth = mix(earth_dark.rgb, earth_light.rgb, clamp(d.g * 0.75 + mid * 0.45 - 0.05, 0.0, 1.0));
	float ragged = (d.g - 0.5) * 0.45 + (d.r - 0.5) * 0.25;
	float w = 0.0;
	if (edge > 0.0) {
		float x = abs(wp.x);
		w = smoothstep(edge + 0.55, edge - 0.35, x + ragged * 1.5 + (mid - 0.5) * 0.9);
		// Feet and wheels keep the three lanes light and bare.
		float lane = min(min(abs(wp.x - lanes.x), abs(wp.x - lanes.y)), abs(wp.x - lanes.z));
		earth *= mix(1.10, 0.88, smoothstep(0.35, 0.95, lane + ragged * 0.5));
	}
	float shore = 0.0;
	for (int i = 0; i < spots; i++) {
		vec2 q = (p - spot[i].xy) / spot[i].zw;
		float box = step(0.5, mod(spot_kind[i], 2.0));
		float r = mix(length(q), max(abs(q.x), abs(q.y)), box);
		float feather = 0.9 / min(spot[i].z, spot[i].w);
		float inside = smoothstep(1.0 + feather * 0.5, 1.0 - feather * 0.5, r + ragged * feather * 1.6);
		if (spot_kind[i] > 1.5) {
			shore = max(shore, inside);
		} else {
			w = max(w, inside);
		}
	}
	vec3 c = mix(land, earth, w);
	c = mix(c, vec3(0.62, 0.48, 0.28) * (0.75 + 0.5 * d.g), shore);
	float rough = 1.0;
	if (rain_wet > 0.001) {
		float puddle = smoothstep(0.56, 0.66, mid) * w * smoothstep(0.3, 0.9, rain_wet);
		c *= mix(1.0, 0.70, rain_wet) * (1.0 - 0.35 * puddle);
		rough = mix(mix(1.0, 0.55, rain_wet), 0.06, puddle);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = 0.03 + 0.5 * rain_wet;
}
"""

## Each water has its own colour: [by the bank, middle, deep, how much sky it
## mirrors, how strong the crests are, how fast it flows along z].
const WATERS := {
	"river": [Color(0.55, 0.70, 0.55), Color(0.20, 0.52, 0.54), Color(0.10, 0.37, 0.44), 0.40, 0.25, 0.03],
	"sea": [Color(0.55, 0.86, 0.80), Color(0.12, 0.60, 0.70), Color(0.04, 0.36, 0.60), 0.45, 0.9, 0.0],
	"canal": [Color(0.46, 0.56, 0.32), Color(0.20, 0.42, 0.27), Color(0.10, 0.30, 0.22), 0.40, 0.0, 0.012],
	"town": [Color(0.50, 0.80, 0.74), Color(0.16, 0.58, 0.64), Color(0.06, 0.42, 0.56), 0.55, 0.20, 0.012],
	"haor": [Color(0.50, 0.74, 0.72), Color(0.16, 0.50, 0.60), Color(0.07, 0.35, 0.50), 0.75, 0.45, 0.0],
	"creek": [Color(0.44, 0.44, 0.30), Color(0.28, 0.38, 0.27), Color(0.16, 0.27, 0.21), 0.45, 0.0, 0.03],
	"pond": [Color(0.46, 0.62, 0.40), Color(0.20, 0.50, 0.44), Color(0.10, 0.36, 0.36), 0.45, 0.0, 0.0],
	"paddy": [Color(0.50, 0.60, 0.50), Color(0.44, 0.58, 0.52), Color(0.38, 0.52, 0.50), 0.70, 0.0, 0.0],
	"stage": [Color(0.55, 0.76, 0.62), Color(0.18, 0.56, 0.60), Color(0.08, 0.40, 0.50), 0.45, 0.0, 0.0],
}
const POOL_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec4 shallow : source_color;
uniform vec4 middle : source_color;
uniform vec4 deep : source_color;
uniform vec4 sky : source_color = vec4(0.72, 0.87, 0.96, 1.0);
uniform float mirror = 0.5;
uniform float crest = 0.0;
uniform float flow = 0.0;
uniform float rich = 1.0;
// 0 open water, 1 a bank at |x| = bank going deeper over `slope` metres
// (negative: toward the middle), 2 an oval, 3 a box (both by UV).
uniform int shape = 0;
uniform float bank = 0.0;
uniform float slope = 6.0;
uniform vec2 size = vec2(6.0);
uniform float surf = 0.0;
uniform float scroll = 0.0;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz - vec2(0.0, scroll);
	float a = texture(detail, p * vec2(0.085, 0.13) + TIME * vec2(0.011, 0.017 - flow)).b;
	float b = rich > 0.5 ? texture(detail, p.yx * vec2(0.17, 0.21) - TIME * vec2(0.019 + flow, 0.010)).b : a;
	float wave = a + b - 1.0;
	float dep = 0.72;
	if (shape == 1) {
		dep = clamp((abs(wp.x) - bank + (a - 0.5) * 1.6) / slope, 0.0, 1.0);
	} else if (shape == 2) {
		float r = length(UV * 2.0 - 1.0) + (texture(detail, wp.xz * 0.11).b - 0.5) * 0.22;
		if (r > 1.0) {
			discard;
		}
		dep = clamp((1.0 - r) * min(size.x, size.y) * 0.30, 0.0, 1.0);
	} else if (shape == 3) {
		vec2 e = min(UV, 1.0 - UV) * size;
		float r = min(e.x, e.y) - 0.30 * texture(detail, wp.xz * 0.11).b;
		if (r < 0.0) {
			discard;
		}
		dep = clamp(r / 1.9, 0.0, 1.0);
	}
	float q = clamp(dep + wave * 0.12, 0.0, 1.0);
	vec3 c = mix(shallow.rgb, middle.rgb, smoothstep(0.02, 0.40, q));
	c = mix(c, deep.rgb, smoothstep(0.38, 1.0, q));
	float away = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	c = mix(c, sky.rgb, clamp(mirror * away * away * away + 0.06 * wave, 0.0, 0.65));
	c += vec3(0.07, 0.09, 0.08) * smoothstep(0.050, 0.0, abs(wave - 0.04)) * smoothstep(0.05, 0.30, dep);
	c += vec3(0.5) * rich * smoothstep(0.93, 1.0, sin(p.x * 5.0 + wave * 9.0) * sin(p.y * 6.5 - TIME * 0.9)) * smoothstep(0.10, 0.35, wave);
	float stroke = smoothstep(0.80, 1.0, sin(p.y * 1.9 + a * 11.0) * sin(p.x * 0.8 + b * 9.0));
	c = mix(c, vec3(0.93, 0.98, 1.0), crest * 0.7 * stroke * smoothstep(0.02, 0.22, wave));
	float foam = 0.0;
	if (shape > 0) {
		float line = dep - 0.045 - 0.02 * sin(TIME * 0.8 + p.y * 0.9 + a * 7.0);
		foam = smoothstep(0.036, 0.008, abs(line)) * (0.35 + 0.8 * b);
		if (surf > 0.0) {
			foam = max(foam, surf * smoothstep(0.86, 1.0, sin(dep * 70.0 + TIME * 0.9 + a * 6.0)) * smoothstep(0.42, 0.02, dep) * (0.4 + b));
		}
	}
	ALBEDO = mix(c, vec3(0.95, 0.98, 0.97), clamp(foam, 0.0, 0.9));
	ROUGHNESS = 0.35;
	SPECULAR = 0.35;
}
"""
const PATCH_SHADER := """
shader_type spatial;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform vec2 size = vec2(6.0);
uniform vec4 earth_dark : source_color = vec4(0.56, 0.41, 0.27, 1.0);
uniform vec4 earth_light : source_color = vec4(0.86, 0.70, 0.50, 1.0);
void fragment() {
	vec2 p = UV * size;
	vec3 d = texture(detail, p * 0.30).rgb;
	float mid = texture(detail, p * 0.09 + 0.3).b;
	float r = length(UV * 2.0 - 1.0) + (mid - 0.5) * 0.30 + (d.g - 0.5) * 0.16;
	if (r > 0.93) {
		discard;
	}
	ALBEDO = mix(earth_dark.rgb, earth_light.rgb, clamp(d.g * 0.75 + mid * 0.45 - 0.05, 0.0, 1.0));
	ROUGHNESS = 1.0;
	SPECULAR = 0.03;
}
"""
static var _sky := Color(0.72, 0.87, 0.96)
static var _run: Dictionary = {}   # the runs' materials: one place at a time
static var _run_level := ""


## Ground and road of a run's place (LANDS), one material for both, so the
## road melts into the land. `edge` 0 leaves the road out.
static func land_material(place: String, edge: float = 0.0) -> ShaderMaterial:
	var key := "land_%s_%.1f" % [place, edge]
	var cache := _run_cache()
	if not cache.has(key):
		cache[key] = make_land(LANDS.get(place, LANDS["village"]), edge)
	return cache[key]


static func make_land(look: Array, edge: float = 0.0) -> ShaderMaterial:
	var material := _shader_material(LAND_SHADER)
	material.set_shader_parameter("detail", load(DIR + "T_Ground.png"))
	for i in 5:
		material.set_shader_parameter(["grass_dark", "grass_light", "grass_dry", "earth_dark", "earth_light"][i], look[i])
	material.set_shader_parameter("grain", look[5])
	material.set_shader_parameter("edge", edge)
	material.set_shader_parameter("rich", 0.0 if GraphicsSettings.get_level() == "low" else 1.0)
	return material


## A run's water (WATERS).
static func run_water(kind: String) -> ShaderMaterial:
	var cache := _run_cache()
	var key := "water_" + kind
	if not cache.has(key):
		var material := make_water(kind)
		match kind:
			"river":
				_bank(material, 10.2, 9.0)
			"sea":
				_bank(material, 21.0, 34.0)
				material.set_shader_parameter("surf", 1.0)
			"canal":
				_bank(material, 6.4, -4.2)
			"creek":
				_bank(material, 10.0, 7.0)
			"pond":
				material.set_shader_parameter("shape", 2)
				material.set_shader_parameter("size", Vector2(6.6, 8.6))
		cache[key] = material
	return cache[key]


static func make_water(kind: String) -> ShaderMaterial:
	var look: Array = WATERS.get(kind, WATERS["stage"])
	var material := _shader_material(POOL_SHADER)
	material.set_shader_parameter("detail", load(DIR + "T_Ground.png"))
	for i in 6:
		material.set_shader_parameter(["shallow", "middle", "deep", "mirror", "crest", "flow"][i], look[i])
	material.set_shader_parameter("sky", _sky)
	material.set_shader_parameter("rich", 0.0 if GraphicsSettings.get_level() == "low" else 1.0)
	return material


static func _bank(material: ShaderMaterial, at: float, slope: float) -> void:
	material.set_shader_parameter("shape", 1)
	material.set_shader_parameter("bank", at)
	material.set_shader_parameter("slope", slope)


## A change of graphics level makes them new at the next run.
static func _run_cache() -> Dictionary:
	if _run_level != GraphicsSettings.get_level():
		_run_level = GraphicsSettings.get_level()
		_run.clear()
	return _run


## The run's world slides toward the camera: its patterns slide along.
static func set_scroll(value: float) -> void:
	for material: ShaderMaterial in _run.values():
		material.set_shader_parameter("scroll", value)


static func set_wet(value: float) -> void:
	for key: String in _run:
		if key.begins_with("land_"):
			(_run[key] as ShaderMaterial).set_shader_parameter("rain_wet", value)


## The sky that every water mirrors, now and later.
static func set_sky(color: Color) -> void:
	_sky = color
	for key: String in _run:
		if key.begins_with("water_"):
			(_run[key] as ShaderMaterial).set_shader_parameter("sky", color)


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
