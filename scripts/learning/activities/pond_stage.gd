extends Node3D
## PondStage - the village pond of the fishing game: a ragged shore with a brick
## ghat and a bamboo platform, clear water with fish under it, lotus and water
## hyacinth, homes and palms behind, a fisherman throwing his net.
##
## Land, water and fish are made by tools/blender/fishing (PLACES is read there
## too: it paints the soft shadows, so nothing here needs a shadow of its own).
## The water mirrors a picture of the far bank taken beforehand
## (tests/pond_mirror.tscn): the camera of the game stands still, so that is all
## a mirror needs, on every phone.
##
## Only the place and its effects live here; who bites and who is right is
## decided in fishing.gd.

const Animals = preload("res://scripts/world/animals.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const DIR := "res://assets/premium/fishing/"

## The painted map: west and north edge, side in metres (plan.py: BOX).
const BOX := Vector3(-21.0, -24.0, 42.0)
const WATER_Y := -0.10
const FISH: Array[String] = ["rui", "katla", "koi", "tilapia", "shing"]
## How long each is (metres).
const LONG := {"rui": 1.75, "katla": 1.70, "koi": 1.45, "tilapia": 1.40, "shing": 1.85}

## [set, model, x, z, size, turn, how wide its soft shadow is]
const PLACES := [
	["village", "ghat", -3.7, -8.0, 1.0, 0.0, 0.0],
	["village", "fishing_macha", -9.3, 0.6, 1.0, 1.25, 1.5],
	["village", "lift_net", 9.4, -5.6, 1.0, -0.95, 1.2],
	["village", "house_mud_a", -10.4, -13.6, 1.25, 0.45, 3.0],
	["village", "house_tin_b", 5.4, -15.6, 1.25, -0.15, 3.0],
	["village", "haystack", 11.2, -13.6, 1.2, 0.0, 1.5],
	["village", "dock", 4.6, -8.3, 0.85, 0.0, 0.0],
	["village", "perch_post", -5.45, 5.0, 1.0, 0.3, 0.45],
	["village", "fish_trap", 5.5, 5.0, 0.9, 0.4, 0.6],
	["village", "fish_basket", 4.55, 5.45, 0.75, 0.0, 0.4],
	["village", "fish_trap", -8.6, -6.4, 1.0, 1.2, 0.6],
	["nature", "mango", 0.6, -13.4, 1.45, 0.4, 2.7],
	["nature", "mango", -16.4, -9.6, 1.6, 1.9, 2.7],
	["nature", "krishnachura", 16.0, -14.4, 1.4, 2.4, 2.7],
	["nature", "jackfruit", -4.6, -15.8, 1.4, 1.0, 2.4],
	["nature", "banana", -7.2, -10.6, 1.15, 0.3, 1.4],
	["nature", "banana", -12.6, -4.4, 1.15, 2.1, 1.4],
	["nature", "banana", 12.8, -9.8, 1.2, 1.2, 1.4],
	["nature", "coconut", 9.0, -11.2, 1.15, 2.6, 1.5],
	["nature", "coconut_b", -13.8, -7.6, 1.2, 0.2, 1.5],
	["nature", "coconut", 13.6, -1.8, 1.1, 2.9, 1.5],
	["nature", "bamboo", -17.5, -4.6, 1.3, 0.5, 2.0],
	["nature", "bamboo", 17.6, -7.4, 1.35, 1.7, 2.0],
	["nature", "bush", -6.6, -12.6, 1.2, 0.2, 1.1],
	["nature", "bush_hibiscus", 2.6, -11.4, 1.0, 1.2, 1.0],
	["nature", "bush_pink", 8.0, -9.6, 1.0, 0.7, 1.0],
	["nature", "bush", 12.4, -5.6, 1.3, 2.2, 1.1],
	["nature", "bush_hibiscus", -11.4, -1.6, 0.9, 0.0, 1.0],
	["nature", "bush", 12.6, 2.6, 1.2, 1.1, 1.1],
	["nature", "taro", 8.8, 3.7, 1.0, 0.3, 0.6],
	["nature", "taro", -8.9, 4.0, 0.9, 1.3, 0.6],
	["nature", "fern", 8.4, 5.4, 1.1, 2.0, 0.5],
	["nature", "fern", -8.1, 5.7, 1.0, 0.6, 0.5],
	["nature", "kash", 10.8, -7.2, 1.1, 0.0, 0.0],
	["nature", "kash", -10.6, -5.6, 1.1, 1.0, 0.0],
]
## Green things that stand in or on the water: [model, x, z, size, turn].
const AFLOAT := [
	["hyacinth", -7.5, -2.8, 1.0, 0.2], ["hyacinth", -6.7, -3.6, 0.85, 1.4], ["hyacinth", 7.5, -2.9, 1.0, 2.2], ["hyacinth", 6.9, 2.0, 0.8, 0.7],
	["reed", 8.5, -1.4, 0.8, 0.3], ["reed", 8.6, 0.2, 0.7, 1.4], ["reed", 8.2, -3.6, 0.9, 2.0], ["reed", -8.3, -2.0, 0.8, 0.9], ["reed", -5.9, -5.0, 0.8, 0.1], ["reed", 6.6, -4.9, 0.8, 2.6],
]
## They rock when the boat passes: [model, x, z, size, turn].
const LILIES := [
	["lily", -6.0, -4.1, 1.0, 0.0], ["lily", 6.3, -4.0, 1.0, 1.1], ["lily", 7.2, 0.9, 0.95, 2.4], ["lily", -7.0, -1.2, 0.9, 3.0], ["lily", 0.9, -5.2, 0.9, 0.6],
	["lotus", 6.9, -3.2, 1.0, 0.4], ["lotus", -6.6, -3.0, 0.9, 1.2], ["lotus", 5.6, 2.6, 0.85, 2.0], ["lily", -2.4, 3.0, 0.8, 4.0],
]
const FOLK := [
	["fisherman", Vector3(6.3, 0.18, -7.0), "stay", {"face": -20, "size": 1.15, "clips": ["cast", "cast", "look"]}, true],
	["elder", Vector3(-5.0, 0.42, -7.3), "stay", {"face": 25, "size": 1.12, "clips": ["sit", "sit_talk", "sit"]}, true],
	["visitor_child", Vector3(-2.4, 0.42, -7.2), "stay", {"face": -10, "size": 1.12, "clips": ["look", "wave", "look"]}, true],
	["mother", Vector3(-8.0, 0.55, -11.4), "stay", {"face": 25, "size": 1.15, "clips": ["fold", "fold", "look"]}, false],
	["egret", Vector3(8.0, -0.05, -4.6), "perch", {"size": 1.25, "spots": [Vector3(8.0, -0.05, -4.6), Vector3(-7.9, -0.05, -3.9), Vector3(2.4, 0.15, -7.4)], "rest": [9.0, 18.0], "glides": 0.6, "beat": 0.6, "pace": 2.6, "clips": ["eat", "idle", "eat"]}, true],
	["egret", Vector3(-10.0, 0.2, -5.0), "stay", {"face": 60, "size": 1.2, "clips": ["idle", "eat", "idle"]}, false],
	["goat", Vector3(10.4, 0.3, -9.6), "roam", {"round": 0.8, "hungry": 0.9}, false],
]
const POST_TOP := Vector3(-5.45, 1.42, 5.0)
const VIEW := [Vector3(0.0, 5.4, 12.4), Vector3(0.0, 0.95, -1.6), 45.0]
const VIEW_IN := [Vector3(-1.4, 1.5, 7.4), Vector3(-4.0, 0.7, 0.8), 42.0]

const WATER_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D map : filter_linear_mipmap, repeat_disable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform sampler2D mirror : filter_linear, repeat_disable;
uniform vec3 box;
uniform float rich = 1.0;
uniform float still = 1.0;   // 1 while the camera stands where the mirrored picture was taken
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = (wp.xz - box.xy) / box.z;
	float a = texture(detail, wp.xz * vec2(0.085, 0.13) + TIME * vec2(0.012, 0.018)).b;
	float b = texture(detail, wp.zx * vec2(0.17, 0.21) - TIME * vec2(0.020, 0.011)).b;
	float wave = a + b - 1.0;
	float dep = texture(map, uv + vec2(wave) * 0.002).a;
	// By the shore it is glass, further out turquoise, then green.
	vec3 c = mix(vec3(0.66, 0.94, 0.84), vec3(0.30, 0.82, 0.78), smoothstep(0.02, 0.45, dep));
	c = mix(c, vec3(0.14, 0.64, 0.66), smoothstep(0.45, 1.0, dep));
	c *= 0.90 + 0.34 * texture(detail, wp.xz * 0.028 + TIME * 0.002).b;   // lighter and darker places
	float cover = mix(0.08, 0.27, smoothstep(0.0, 0.55, dep));
	// The far bank and the sky, broken by the ripples.
	float away = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec2 look = SCREEN_UV + vec2(wave * 0.020, wave * 0.035);
	vec3 far_bank = mix(vec3(0.74, 0.88, 0.94), texture(mirror, clamp(look, vec2(0.0), vec2(1.0))).rgb, still);
	float shine = clamp((0.10 + 0.80 * away * away * away) * smoothstep(0.0, 0.25, dep), 0.0, 0.55);
	c = mix(c, far_bank, shine);
	cover = max(cover, shine);
	// A net of light on the ripples, glints, and a breathing line of foam.
	float net = smoothstep(0.085, 0.0, abs(wave - 0.04)) * smoothstep(0.06, 0.30, dep);
	c += vec3(0.10, 0.12, 0.10) * net;
	cover += 0.05 * net;
	float glint = rich * smoothstep(0.92, 1.0, sin(wp.x * 5.0 + wave * 9.0) * sin(wp.z * 6.5 - TIME * 0.9)) * smoothstep(0.08, 0.32, wave);
	c += vec3(0.7) * glint;
	cover += 0.8 * glint;
	float line = dep - 0.030 - 0.014 * sin(TIME * 0.8 + wp.x * 1.1 + wp.z * 0.7 + a * 7.0);
	float foam = smoothstep(0.024, 0.004, abs(line)) * smoothstep(0.42, 0.72, b) * 0.8;
	ALBEDO = mix(c, vec3(0.96, 0.99, 0.98), clamp(foam, 0.0, 0.8));
	ALPHA = clamp(max(cover, foam * 0.8), 0.0, 1.0) * smoothstep(0.0, 0.012, dep);
}
"""
## A fish without bones: a wave runs down the body, stronger to the tail; fins (vertex alpha) flutter.
const FISH_SHADER := """
shader_type spatial;
render_mode diffuse_lambert_wrap, blend_mix, depth_draw_always;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform float beat = 0.0;
uniform float sway = 1.0;
uniform float bend = 0.0;
uniform float surface = -0.10;
uniform float scales = 1.0;
varying vec3 wp;
varying vec3 own;
void vertex() {
	float t = clamp(0.5 - VERTEX.z, 0.0, 1.0);
	own = VERTEX;
	float loose = 1.0 - COLOR.a;
	float side = sin(beat - t * 3.4) * sway * (0.012 + 0.105 * t * t) - 0.012 * sin(beat) * sway;
	side += bend * (t - 0.30) * (t - 0.30) * (t < 0.30 ? 0.5 : 1.0);
	VERTEX.x += side + loose * 0.030 * sin(beat * 1.2 + VERTEX.y * 9.0) * (0.5 + 0.5 * sway);
	VERTEX.y += loose * 0.016 * sin(beat * 0.9 + VERTEX.z * 10.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 c = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	// Rows of scales, only a shimmer.
	vec2 g = vec2(own.z * 26.0, own.y * 30.0);
	g.x += 0.5 * floor(mod(g.y, 2.0));
	float s = length(fract(g) - vec2(0.35, 0.5));
	c *= 1.0 - scales * 0.13 * smoothstep(0.42, 0.62, s) * step(0.98, COLOR.a) * step(own.z, 0.30);
	// Drawn after the water, so that it stays clear: what lies under the surface takes its colour and its light nets here.
	float deep = clamp((surface - wp.y) * 1.5, 0.0, 1.0);
	float wave = texture(detail, wp.xz * vec2(0.085, 0.13) + TIME * vec2(0.012, 0.018)).b + texture(detail, wp.zx * vec2(0.17, 0.21) - TIME * vec2(0.020, 0.011)).b - 1.0;
	c = mix(c, OUTPUT_IS_SRGB ? vec3(0.18, 0.66, 0.66) : vec3(0.03, 0.39, 0.39), clamp(step(0.001, deep) * 0.14 + deep * 0.34, 0.0, 0.6));
	c += vec3(0.12) * step(0.001, deep) * smoothstep(0.085, 0.0, abs(wave - 0.04));
	ALBEDO = c;
	ALPHA = 1.0;
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = c * 0.34 + vec3(0.20, 0.22, 0.22) * rim * rim * (1.0 - deep);
	ROUGHNESS = 0.38;
	SPECULAR = 0.45;
}
"""
const WING_SHADER := """
shader_type spatial;
render_mode cull_disabled;
void vertex() {
	float wing = 1.0 - COLOR.a;
	VERTEX.y += wing * abs(VERTEX.x) * 0.28 * sin(TIME * 46.0 + VERTEX.z * 20.0);
}
void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 0.4;
}
"""

static var _cache: Dictionary = {}

var stage: Control
var life: Node3D
var doel: Node3D
var lilies: Array[Node3D] = []
var _voice: Control             # the helper that speaks for Doel
var _water: ShaderMaterial
var _rings: MultiMeshInstance3D
var _ring_list: Array = []      # [place, age, life, size]
var _drops: MultiMeshInstance3D
var _drop_list: Array = []      # [place, speed, age, life, size, colour]
var _flies: Array = []          # [node, from, to, f, trip, wait]
var _way_in: Tween
var _dance: Tween
var _low: bool = false
var _t: float = 0.0


static func build(into: Control) -> Node3D:
	var pond := new() as Node3D
	pond.name = "Pond"
	pond.set("stage", into)
	into.world.add_child(pond)
	pond.call("_fill")
	return pond


static func mesh(part: String) -> ArrayMesh:
	var file := part
	if GraphicsSettings.get_level() == "low" and ResourceLoader.exists(DIR + part + "_low.glb"):
		file += "_low"
	if not _cache.has(file):
		var root := (load(DIR + file + ".glb") as PackedScene).instantiate()
		_cache[file] = (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh
		root.free()
	return _cache[file]


static func _made(code: String) -> ShaderMaterial:
	if not _cache.has(code):
		var shader := Shader.new()
		shader.code = code
		_cache[code] = shader
	var material := ShaderMaterial.new()
	material.shader = _cache[code]
	return material


## The land under the painted map; its bed goes green with the depth.
static func land_material() -> ShaderMaterial:
	var code := NatureMeshes.GROUND_SHADER.replace("	ALBEDO = c * mix(", "	c = mix(c, vec3(0.12, 0.60, 0.58), smoothstep(0.02, 0.75, m.a));\n	ALBEDO = c * mix(")
	var material := _made(code)
	material.set_shader_parameter("map", load(DIR + "T_PondMap.png"))
	material.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	material.set_shader_parameter("box", BOX)
	return material


func _part(part: String, material: Material, at: Vector3 = Vector3.ZERO, parent: Node3D = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh(part)
	node.material_override = material
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("look", VIEW[0], VIEW[1], VIEW[2])
	stage.call("set_mood", "clear")
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR   # clear morning colours
	stage.env.fog_density = 0.0010
	stage.sun.light_energy *= 0.92
	stage.sun.shadow_enabled = false   # the soft shadows are painted on the land
	stage.sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	var land := _part("pond_land", land_material())
	land.name = "Land"
	_water = _made(WATER_SHADER)
	_water.set_shader_parameter("map", load(DIR + "T_PondMap.png"))
	_water.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	if ResourceLoader.exists(DIR + "T_PondMirror.png"):
		_water.set_shader_parameter("mirror", load(DIR + "T_PondMirror.png"))
	_water.set_shader_parameter("box", BOX)
	_water.set_shader_parameter("rich", 0.0 if _low else 1.0)
	_part("pond_water", _water, Vector3(0.0, WATER_Y, 0.0)).name = "Water"
	for one: Array in PLACES:
		var at := Vector3(one[2], _ground(one[2], one[3]), one[3])
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], at, one[4], one[5]) as Node3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for one: Array in AFLOAT:
		(stage.call("add_nature", one[0], Vector3(one[1], WATER_Y - (0.25 if one[0] == "reed" else 0.0), one[2]), one[3], one[4]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grass()
	stage.call("_add_woods")
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	for one: Array in LILIES:
		var pad: Node3D
		if one[0] == "lotus":
			pad = _part("lotus", _plain(), Vector3(one[1], WATER_Y + 0.01, one[2]))
			pad.rotation.y = one[4]
			pad.scale = Vector3.ONE * float(one[3])
		else:
			pad = stage.call("add_nature", one[0], Vector3(one[1], WATER_Y + 0.01, one[2]), one[3], one[4], self)
		pad.set_meta("home", pad.position)
		lilies.append(pad)
	_folk()
	_effects()


## How high the land lies (as plan.py: height).
static func _ground(x: float, z: float) -> float:
	var back := smoothstep(-7.5, -13.0, z)
	return 0.12 + 0.55 * back + 0.25 * smoothstep(9.0, 14.0, absf(x))


func _grass() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var kinds := ["grass_a", "grass_b", "grass_a", "flower_yellow", "grass_a", "flower_red", "grass_b", "flower_pink", "grass_a", "flower_purple"]
	for k in (46 if _low else 90):
		var front := k % 3 != 0
		var p := Vector3(rng.randf_range(-9.0, 9.0), 0.0, rng.randf_range(5.0, 6.9)) if front else Vector3(rng.randf_range(-15.0, 15.0), 0.0, rng.randf_range(-11.5, -7.4))
		p.y = _ground(p.x, p.z) - 0.04
		(stage.call("add_nature", kinds[k % kinds.size()], p, rng.randf_range(0.7, 1.15), rng.randf() * TAU) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _plain() -> StandardMaterial3D:
	if not _cache.has("plain"):
		var material := StandardMaterial3D.new()
		material.vertex_color_use_as_albedo = true
		material.vertex_color_is_srgb = true
		material.roughness = 0.6
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		_cache["plain"] = material
	return _cache["plain"]


func _folk() -> void:
	life = Animals.new()
	life.name = "Life"
	life.set("painted_shadows", true)
	add_child(life)
	for one: Array in FOLK:
		if not _low or one[4]:
			StageLife.add(life, one)
	StageLife.ducks(life, Vector3(3.4, WATER_Y + 0.02, -5.3), 1.7, 0.45, 1 if _low else 3, 1.25)
	for k in (1 if _low else 2):
		life.call("add", "butterfly", Vector3(-7.4, 1.0, 4.6), "flit", {"size": 0.95, "tint": [Color("FFD25A"), Color("8FD0FF")][k],
			"flowers": [Vector3(-7.6, 0.9, 4.4), Vector3(7.8, 0.9, 4.3), Vector3(6.4, 0.75, 5.0), Vector3(-8.6, 0.8, 5.0)]})
	life.call("ready_up")
	# Dragonflies stand in the air, then dart to another stalk.
	for k in (1 if _low else 3):
		var fly := _part("dragonfly", _made(WING_SHADER), _fly_spot(k))
		fly.scale = Vector3.ONE * 0.46
		_flies.append([fly, fly.position, fly.position, 1.0, 1.0, 1.0 + 1.7 * float(k)])


func _fly_spot(k: int) -> Vector3:
	var spots: Array[Vector3] = [Vector3(-7.4, 1.25, -2.4), Vector3(7.6, 1.35, -2.0), Vector3(7.0, 0.75, 1.6), Vector3(-2.6, 0.55, 3.2), Vector3(6.4, 0.80, 2.7), Vector3(-6.4, 0.95, -3.4)]
	return spots[k % spots.size()]


# =============================================================================
# Fish
# =============================================================================

## A fish that looks along +z. Its material (get_meta "look") takes beat, sway and bend.
func add_fish(kind: String, parent: Node3D, size: float = 1.0) -> MeshInstance3D:
	var look := _made(FISH_SHADER)
	look.set_shader_parameter("surface", WATER_Y)
	look.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	look.render_priority = 1
	look.set_shader_parameter("scales", 0.0 if _low or kind == "shing" else 1.0)
	var fish := _part(kind, look, Vector3.ZERO, parent)
	fish.scale = Vector3.ONE * float(LONG[kind]) * size
	fish.set_meta("look", look)
	return fish


# =============================================================================
# Water effects: all rings in one draw, all drops in another
# =============================================================================

const MOST_RINGS := 24
const MOST_DROPS := 110


func _effects() -> void:
	_rings = NatureMeshes.ripples(MOST_RINGS)
	_rings.material_override = _made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying vec2 p;
varying flat float age;
void vertex() { p = VERTEX.xz * 2.0; age = INSTANCE_CUSTOM.x; }
void fragment() {
	float r = length(p);
	float ring = smoothstep(0.13, 0.0, abs(r - 0.86)) + 0.55 * smoothstep(0.10, 0.0, abs(r - 0.56)) + 0.3 * smoothstep(0.08, 0.0, abs(r - 0.30));
	ALBEDO = vec3(0.96, 1.0, 1.0);
	ALPHA = clamp(ring * (1.0 - age) * (1.0 - age) * 0.85, 0.0, 1.0);
}
""")
	_rings.material_override.render_priority = 2
	_rings.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 10, 40))
	_rings.multimesh.visible_instance_count = 0
	add_child(_rings)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh("drop")
	mm.instance_count = MOST_DROPS
	mm.visible_instance_count = 0
	_drops = MultiMeshInstance3D.new()
	_drops.multimesh = mm
	_drops.custom_aabb = _rings.custom_aabb
	_drops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var look := StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_drops.material_override = look
	add_child(_drops)


func ring(at: Vector3, size: float = 1.0, seconds: float = 1.3) -> void:
	if _ring_list.size() >= MOST_RINGS:
		_ring_list.pop_front()
	_ring_list.append([Vector3(at.x, WATER_Y + 0.015, at.z), 0.0, seconds, size])


## Water thrown up: rings and drops. s 0.3 a dip .. 1.5 a big fish.
func splash(at: Vector3, s: float = 1.0) -> void:
	ring(at, 0.9 * s)
	if s > 0.6:
		ring(at, 1.7 * s, 1.8)
	var count := int((9.0 if _low else 17.0) * s)
	for k in count:
		var a := TAU * float(k) / float(count) + randf() * 0.5
		var out := randf_range(0.5, 1.5) * (0.5 + 0.5 * s)
		_drop(Vector3(at.x, WATER_Y, at.z) + Vector3(cos(a), 0.0, sin(a)) * 0.12 * s, Vector3(cos(a) * out, randf_range(1.8, 4.2) * (0.45 + 0.55 * s), sin(a) * out), 1.2, randf_range(0.045, 0.10) * (0.6 + 0.4 * s), Color(0.90, 0.98, 1.0))


## Little golden lights (a catch).
func sparkle(at: Vector3, count: int = 22) -> void:
	var colors := [Color("FFD54A"), Color("FFF3B0"), Color("FF9F6B"), Color("8FE3C2")]
	for k in (count / 2 if _low else count):
		var a := TAU * float(k) / float(count) * 2.0 + randf()
		_drop(at, Vector3(cos(a) * randf_range(0.8, 2.2), randf_range(1.6, 3.6), sin(a) * 1.2), 1.1, randf_range(0.05, 0.10), colors[k % 4])


func _drop(at: Vector3, speed: Vector3, seconds: float, size: float, color: Color) -> void:
	if _drop_list.size() >= MOST_DROPS:
		_drop_list.pop_front()
	_drop_list.append([at, speed, 0.0, seconds, size, color])


func _tick_effects(delta: float) -> void:
	for i in range(_ring_list.size() - 1, -1, -1):
		_ring_list[i][1] += delta
		if _ring_list[i][1] >= _ring_list[i][2]:
			_ring_list.remove_at(i)
	var mm := _rings.multimesh
	mm.visible_instance_count = _ring_list.size()
	for i in _ring_list.size():
		var one: Array = _ring_list[i]
		var f: float = one[1] / one[2]
		var wide: float = float(one[3]) * (0.35 + 1.9 * sqrt(f))
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(wide, 1.0, wide)), one[0] + Vector3(0.0, 0.001 * float(i), 0.0)))
		mm.set_instance_custom_data(i, Color(f, 0, 0, 0))
	for i in range(_drop_list.size() - 1, -1, -1):
		var one: Array = _drop_list[i]
		one[2] += delta
		one[1].y -= 8.5 * delta
		one[0] += (one[1] as Vector3) * delta
		if one[2] >= one[3] or one[0].y < WATER_Y - 0.02 and one[1].y < 0.0:
			_drop_list.remove_at(i)
	mm = _drops.multimesh
	mm.visible_instance_count = _drop_list.size()
	for i in _drop_list.size():
		var one: Array = _drop_list[i]
		var speed: Vector3 = one[1]
		var size: float = float(one[4]) * (1.0 - 0.5 * float(one[2]) / float(one[3]))
		# Drawn out along their way.
		var up := speed.normalized() if speed.length() > 0.2 else Vector3.UP
		var side := up.cross(Vector3.BACK).normalized() if absf(up.z) < 0.95 else Vector3.RIGHT
		mm.set_instance_transform(i, Transform3D(Basis(side * size, up * size * (1.0 + 0.14 * speed.length()), side.cross(up) * size), one[0]))
		mm.set_instance_color(i, one[5])


# =============================================================================
# Doel, the way in, every frame
# =============================================================================

## Doel sits on the bamboo post and flies up for joy. voice: the helper that
## speaks for her; while that one flies out to point at an answer, she is it.
func seat_doel(voice: Control) -> void:
	_voice = voice
	doel = stage.call("add_doel", POST_TOP, 3.4, -0.75)


## Once round the child with beating wings, and back to her post.
func rejoice(around: Vector3) -> void:
	if doel == null or _dance and _dance.is_running():
		return
	var from := doel.position
	var place := func(f: float) -> Vector3: return around + Vector3(cos(PI * 0.8 + TAU * 1.25 * f) * 1.35, 1.75 + 0.35 * sin(TAU * f), sin(PI * 0.8 + TAU * 1.25 * f) * 0.95)
	var fly := func(to: Vector3) -> void:
		var way := to - doel.position
		if Vector2(way.x, way.z).length() > 0.002:
			doel.rotation.y = lerp_angle(doel.rotation.y, atan2(-way.z, way.x), 0.35)
		doel.position = to
	_dance = create_tween()
	_dance.tween_method(func(f: float) -> void: fly.call(from.lerp(place.call(0.0), f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	_dance.tween_method(func(f: float) -> void: fly.call(place.call(f)), 0.0, 1.0, 1.5)
	_dance.tween_method(func(f: float) -> void: fly.call((place.call(1.0) as Vector3).lerp(POST_TOP, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)), 0.0, 1.0, 0.8).set_trans(Tween.TRANS_SINE)
	_dance.tween_property(doel, "rotation:y", -0.75, 0.25)
	_dance.tween_callback(func() -> void: stage.call("act", doel, "WingCelebrate", 1.0))


## The camera comes up from the water beside the boat. then: at its end, or when it is skipped.
func enter(seconds: float, then: Callable) -> void:
	_glide(0.0)
	_way_in = create_tween()
	_way_in.tween_method(_glide, 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_way_in.finished.connect(then)


func skip_enter() -> void:
	if _way_in and _way_in.is_running():
		_way_in.custom_step(100.0)


func _glide(k: float) -> void:
	stage.call("look", (VIEW_IN[0] as Vector3).lerp(VIEW[0], k), (VIEW_IN[1] as Vector3).lerp(VIEW[1], k), lerpf(VIEW_IN[2], VIEW[2], k))
	_water.set_shader_parameter("still", smoothstep(0.90, 1.0, k))


## The camera leans in a little to see a catch (0 the game's view .. 1).
func lean_in(k: float, at: Vector3) -> void:
	stage.call("look", (VIEW[0] as Vector3).lerp(at + Vector3(0.5, 2.3, 6.2), 0.74 * k), (VIEW[1] as Vector3).lerp(at + Vector3(0.0, 1.25, 0.0), 0.86 * k), float(VIEW[2]))
	_water.set_shader_parameter("still", 1.0 - smoothstep(0.0, 0.20, k))


func _process(delta: float) -> void:
	_t += delta
	_tick_effects(delta)
	for one: Array in _flies:
		var fly: Node3D = one[0]
		if one[3] < 1.0:
			one[3] = minf(1.0, one[3] + delta / float(one[4]))
			var k := smoothstep(0.0, 1.0, one[3])
			fly.position = (one[1] as Vector3).lerp(one[2], k)
		else:
			one[5] -= delta
			if one[5] <= 0.0:
				one[5] = randf_range(1.5, 4.5)
				one[1] = one[2]
				one[2] = _fly_spot(randi() % 6) + Vector3(randf_range(-0.4, 0.4), randf_range(-0.1, 0.3), randf_range(-0.3, 0.3))
				one[3] = 0.0
				one[4] = clampf((one[1] as Vector3).distance_to(one[2]) / 5.5, 0.35, 2.4)
				var way: Vector3 = one[2] - one[1]
				create_tween().tween_property(fly, "rotation:y", atan2(way.x, way.z), 0.2)
		fly.position.y += 0.006 * sin(_t * 3.1 + fly.position.x)
	if doel:
		var out: bool = _voice != null and is_instance_valid(_voice) and (bool(_voice.get("_pointing")) or not _voice.visible)
		doel.visible = not out
		if _voice != null and is_instance_valid(_voice):
			_voice.set("show_bird", out)
		if not (_dance and _dance.is_running()):
			doel.call("set_talking", VoiceLines.is_playing())
