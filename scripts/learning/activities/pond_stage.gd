extends "res://scripts/learning/activities/place_stage.gd"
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

const DIR := "res://assets/premium/fishing/"

## The painted map: west and north edge, side in metres (plan.py: BOX).
const BOX := Vector3(-21.0, -24.0, 42.0)
const WATER_Y := -0.10
## The mirrored picture is wider than any phone.
const MIRROR_SHAPE := 2.4
const FISH: Array[String] = ["koi", "katla", "rui", "tilapia", "lal"]
## How long they are (metres).
const LONG := 1.9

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
	["lotus", 6.9, -3.2, 1.0, 0.4], ["lotus", -6.6, -3.0, 0.9, 1.2], ["lotus", 5.6, 2.6, 0.85, 2.0], ["lily", -2.4, 3.0, 0.8, 4.0], ["lotus", 0.9, 3.35, 0.9, 0.7], ["lily", 1.7, 3.5, 0.8, 1.9],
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
## Doel sits on the front corner of the bamboo deck, beside the child.
const DOEL_AT := Vector3(-3.95, WATER_Y + 0.66, 2.55)
const VIEW := [Vector3(0.0, 3.55, 8.4), Vector3(0.0, 0.86, -2.2), 43.0]
const VIEW_IN := [Vector3(-1.6, 1.9, 5.6), Vector3(-3.4, 1.0, 0.4), 42.0]

const WATER_SHADER := """
shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;
uniform sampler2D map : filter_linear_mipmap, repeat_disable;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
uniform sampler2D mirror : filter_linear, repeat_disable;
uniform vec3 box;
uniform float rich = 1.0;
uniform vec2 seen = vec2(0.7407, 1.0);   // how much of the (2.4 : 1) mirrored picture this screen shows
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
	vec2 look = (SCREEN_UV - 0.5) * seen + 0.5 + vec2(wave * 0.015, wave * 0.035);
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
var lilies: Array[Node3D] = []
var _water: ShaderMaterial


static func build(into: Control) -> Node3D:
	var pond := new() as Node3D
	pond.name = "Pond"
	pond.set("stage", into)
	into.world.add_child(pond)
	pond.call("_fill")
	return pond


## The land under the painted map; its bed goes green with the depth.
static func land_material() -> ShaderMaterial:
	var code := NatureMeshes.GROUND_SHADER.replace("	ALBEDO = c * mix(", "	c = mix(c, vec3(0.12, 0.60, 0.58), smoothstep(0.02, 0.75, m.a));\n	ALBEDO = c * mix(")
	var material := made(code)
	material.set_shader_parameter("map", load(DIR + "T_PondMap.png"))
	material.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	material.set_shader_parameter("box", BOX)
	return material


func _fill() -> void:
	view = VIEW
	view_in = VIEW_IN
	surface = WATER_Y
	doel_home = DOEL_AT
	doel_size = 3.0
	fly_spots = [Vector3(-7.4, 1.25, -2.4), Vector3(7.6, 1.35, -2.0), Vector3(7.0, 0.75, 1.6), Vector3(-2.6, 0.55, 3.2), Vector3(6.4, 0.80, 2.7), Vector3(-6.4, 0.95, -3.4)]
	morning()
	var land := part("pond_land", land_material(), Vector3.ZERO, self, DIR)
	land.name = "Land"
	_water = made(WATER_SHADER)
	_water.set_shader_parameter("map", load(DIR + "T_PondMap.png"))
	_water.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	if ResourceLoader.exists(DIR + "T_PondMirror.png"):
		_water.set_shader_parameter("mirror", load(DIR + "T_PondMirror.png"))
	_water.set_shader_parameter("box", BOX)
	_water.set_shader_parameter("rich", 0.0 if _low else 1.0)
	_see()
	stage.resized.connect(_see)
	part("pond_water", _water, Vector3(0.0, WATER_Y, 0.0), self, DIR).name = "Water"
	add_places(PLACES)
	for one: Array in AFLOAT:
		(stage.call("add_nature", one[0], Vector3(one[1], WATER_Y - (0.25 if one[0] == "reed" else 0.0), one[2]), one[3], one[4]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_grass(90, Vector2(5.0, 6.9), Vector2(-11.5, -7.4))
	stage.call("_add_woods")
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	for one: Array in LILIES:
		var pad: Node3D
		if one[0] == "lotus":
			pad = part("lotus", plain(), Vector3(one[1], WATER_Y + 0.01, one[2]), self, DIR)
			pad.rotation.y = one[4]
			pad.scale = Vector3.ONE * float(one[3])
		else:
			pad = stage.call("add_nature", one[0], Vector3(one[1], WATER_Y + 0.01, one[2]), one[3], one[4], self)
		pad.set_meta("home", pad.position)
		lilies.append(pad)
	_folk()
	add_effects()


## How high the land lies (as plan.py: height).
func ground(x: float, z: float) -> float:
	return 0.12 + 0.55 * smoothstep(-7.5, -13.0, z) + 0.25 * smoothstep(9.0, 14.0, absf(x))


## Wide and tall screens show more or less of the mirrored picture (see Stage3D: fill_board).
func _see() -> void:
	var shape: float = stage.size.x / maxf(1.0, stage.size.y)
	_water.set_shader_parameter("seen", Vector2(maxf(shape, 16.0 / 9.0) / MIRROR_SHAPE, maxf(1.0, 16.0 / 9.0 / shape)))


func _still(k: float) -> void:
	_water.set_shader_parameter("still", k)


func _folk() -> void:
	add_folk(FOLK)
	StageLife.ducks(life, Vector3(3.4, WATER_Y + 0.02, -5.3), 1.7, 0.45, 1 if _low else 3, 1.25)
	for k in (1 if _low else 2):
		life.call("add", "butterfly", Vector3(-7.4, 1.0, 4.6), "flit", {"size": 0.95, "tint": [Color("FFD25A"), Color("8FD0FF")][k],
			"flowers": [Vector3(-7.6, 0.9, 4.4), Vector3(7.8, 0.9, 4.3), Vector3(6.4, 0.75, 5.0), Vector3(-8.6, 0.8, 5.0)]})
	life.call("ready_up")
	add_dragonflies(1 if _low else 3)


# =============================================================================
# Fish
# =============================================================================

## A fish that looks along +z. Its material (get_meta "look") takes beat, sway and bend.
func add_fish(kind: String, parent: Node3D, size: float = 1.0) -> MeshInstance3D:
	var look := made(FISH_SHADER)
	look.set_shader_parameter("surface", WATER_Y)
	look.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	look.render_priority = 1
	look.set_shader_parameter("scales", 0.0 if _low else 1.0)
	var fish := part(kind, look, Vector3.ZERO, parent, DIR)
	fish.scale = Vector3.ONE * LONG * size
	fish.set_meta("look", look)
	return fish
