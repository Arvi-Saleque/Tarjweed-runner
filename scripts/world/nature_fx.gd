extends RefCounted
## NatureFX - The living, hand-painted look of the village (nature theme).
##
## Everything here is built in code: four small shaders, no texture files and
## no new assets, so there is nothing extra to download or license.
##
## - Props shader: the village props and the rice keep their vertex colours,
##   and get wind (trees, palms, bamboo, banana and rice sway, leaves rustle,
##   gusts roll across the paddy) and a hand-painted finish (soft colour
##   patches, plaster strokes on mud walls, ribs and rust on tin, straw
##   strands). Mud walls, tin and straw are marked by the vertex colour alpha
##   in VillageMeshes (WALL_CODE_*).
## - Water shader: ponds, flooded paddy plots and the Sundarbans creek get
##   moving ripples, a warm sky reflection at a low angle and (High) small sun
##   sparkles. It is opaque and reads no screen or depth texture, so it stays
##   cheap on phones.
## - Ground shader: hand-painted grass beside the road (High adds tiny wild
##   flowers), a painted earth road with worn lanes (High adds pebbles) and
##   wet Sundarbans mud with shiny puddles.
## - Flap shader: wing beats for the birds and butterflies (WildlifeMotion).
##
## Which parts are on comes from GraphicsSettings: Low keeps the old simple
## materials (only the golden light and sky colours change there), Medium
## turns on wind, water, painted ground, birds and a few butterflies, and High
## adds sparkles, flowers, pebbles and more butterflies.
##
## Every shader here is drawn once by ShaderWarmup before play, so the phone
## compiles it while the scene fades in, not in the middle of a run.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const KitMeshes = preload("res://scripts/world/kit_meshes.gd")

## Vertex colour alpha codes used by VillageMeshes for painted surfaces.
const WALL_CODE_EARTH: float = 0.9
const WALL_CODE_TIN: float = 0.8
const WALL_CODE_STRAW: float = 0.7


const NOISE_LIB: String = """
float fx_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float fx_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = fx_hash(i);
	float b = fx_hash(i + vec2(1.0, 0.0));
	float c = fx_hash(i + vec2(0.0, 1.0));
	float d = fx_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec3 fx_srgb_to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
}
"""

const PROP_SHADER: String = """
shader_type spatial;
render_mode cull_disabled;
varying vec3 world_pos;

%s

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = fx_srgb_to_linear(COLOR.rgb);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb * mix(0.91, 1.08, fx_noise(world_pos.xz * 0.11 + vec2(world_pos.y * 0.07)));
	ROUGHNESS = 0.95;
	SPECULAR = 0.25;
}
"""

const FLAP_SHADER: String = """
shader_type spatial;
render_mode cull_disabled;

uniform float body_half_width = 0.05;

%s

void vertex() {
	// INSTANCE_CUSTOM: x = beat speed, y = beat size, z = phase.
	float w = max(abs(VERTEX.x) - body_half_width, 0.0);
	float s = sin(TIME * INSTANCE_CUSTOM.x + INSTANCE_CUSTOM.z);
	VERTEX.y += w * s * INSTANCE_CUSTOM.y;
	VERTEX.x -= sign(VERTEX.x) * w * abs(s) * INSTANCE_CUSTOM.y * 0.35;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = fx_srgb_to_linear(COLOR.rgb);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
"""

static var _shaders: Dictionary = {}
static var _materials: Dictionary = {}
static var _materials_level: String = ""


# --- Which parts are on ---

static func is_nature() -> bool:
	return GameManager.is_nature_theme()


static func _flag(key: String) -> bool:
	return bool(GraphicsSettings.get_profile().get(key, false))


static func wind_enabled() -> bool:
	return is_nature() and _flag("wind")


static func fancy_water_enabled() -> bool:
	return is_nature() and _flag("fancy_water")


static func painted_enabled() -> bool:
	return is_nature() and _flag("painted")


static func fine_detail_enabled() -> bool:
	return is_nature() and _flag("fine_detail")


static func birds_enabled() -> bool:
	return is_nature() and _flag("birds")


static func butterfly_count() -> int:
	if not is_nature():
		return 0
	return int(GraphicsSettings.get_profile().get("butterflies", 0))


# --- Materials ---

## Materials are cached per graphics level, so a level change in Settings
## takes effect at the next run.
static func _cache() -> Dictionary:
	var level: String = GraphicsSettings.get_level()
	if level != _materials_level:
		_materials.clear()
		_materials_level = level
	return _materials


static func _get_shader(key: String, code: String) -> Shader:
	if _shaders.has(key):
		return _shaders[key]
	var shader := Shader.new()
	shader.code = code % NOISE_LIB
	_shaders[key] = shader
	return shader


## Material for one village prop kind, or null to keep the mesh's own plain
## material (Low, or the cyber theme).
static func get_prop_material(kind: String) -> Material:
	if PremiumMeshes.has_kind(kind) or NatureMeshes.has_alias(kind):
		return null  # a real model with its own painted material
	if not painted_enabled():
		return null
	var cache: Dictionary = _cache()
	if not cache.has("prop_still"):
		var material := ShaderMaterial.new()
		material.shader = _get_shader("prop", PROP_SHADER)
		cache["prop_still"] = material
	return cache["prop_still"]


## Water of a run ("river", "sea", "canal", "haor", "creek", "pond", "paddy").
static func get_water_material(kind: String) -> Material:
	return NatureMeshes.run_water(kind)


## Wing beat material. Vertices further than body_half_width from the
## centre line are wing and move.
static func get_flap_material(body_half_width: float = 0.05) -> Material:
	var key: String = "flap_%.3f" % body_half_width
	var cache: Dictionary = _cache()
	if cache.has(key):
		return cache[key]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("flap", FLAP_SHADER)
	material.set_shader_parameter("body_half_width", body_half_width)
	cache[key] = material
	return material


# --- Warmup ---

## One small object per new material, for ShaderWarmup to draw once before
## play. Props and the flap shader are drawn as MultiMeshes, like in the game.
static func build_warmup_nodes() -> Array[Node3D]:
	var nodes: Array[Node3D] = []
	if not is_nature():
		return nodes
	var quad := QuadMesh.new()
	quad.size = Vector2(0.6, 0.6)

	var prop_materials: Array[Material] = [NatureMeshes.plant_material(), get_prop_material("lift_net")]
	for material in prop_materials:
		if material != null:
			nodes.append(_warmup_multimesh(quad, material, false))
	for material in [NatureMeshes.make_water("pond"), NatureMeshes.land_material("village", 3.9), PremiumMeshes.get_material()]:
		if material != null:
			var mesh_instance := MeshInstance3D.new()
			mesh_instance.mesh = quad
			mesh_instance.material_override = material
			nodes.append(mesh_instance)
	if birds_enabled() or butterfly_count() > 0:
		nodes.append(_warmup_multimesh(quad, get_flap_material(), true))
	return nodes


static func _warmup_multimesh(mesh: Mesh, material: Material, custom: bool) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = custom
	multimesh.mesh = mesh
	multimesh.instance_count = 1
	multimesh.set_instance_transform(0, Transform3D.IDENTITY)
	multimesh.set_instance_color(0, Color.WHITE)
	if custom:
		multimesh.set_instance_custom_data(0, Color(10.0, 0.5, 0.0, 0.0))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = material
	return instance
