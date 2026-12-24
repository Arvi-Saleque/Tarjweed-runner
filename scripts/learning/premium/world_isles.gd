extends Node
## WorldIsles - the river with the seven islands of "শেখার জগৎ" (WorldSelect
## lays the page over it). One 3D picture for all seven; every island is
## joined into two or three meshes, so the whole river costs a few dozen draws.
##
##   select(i)      island i grows a little, glows, and Doel flies to it
##   set_state(...) what the page knows: locked islands lose some colour, the
##                  current one wears a moving golden rim
##   anchor(i), middle(i), perch(i)   where the page puts its buttons (screen)

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const StaticBatch = preload("res://scripts/world/static_batch.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const Animals = preload("res://scripts/world/animals.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const EYE := Vector3(0.0, 11.0, 31.0)
const LOOK := Vector3(0.0, 3.8, 1.0)
const FOV := 36.0
const GRASS := 1.1            # the islands' top (tools/blender/village/places.py)
const SELECTED := 1.07

## Every island: where it lies, its size, its turn, where its number is
## (x, y, z on the island), and what stands on it:
## [model, x, z, size, turn, height over the grass]. "~name" is a plant,
## "+name" only on Medium and High.
const ISLES: Array[Dictionary] = [
	{"at": Vector3(-13.7, 0, -1.0), "size": 0.535, "turn": 0.0, "num": Vector3(-1.5, 0.5, 6.2), "things": [
		["mosque", 1.2, -1.6, 1.0, 0.0], ["maktab", -5.2, -1.4, 0.62, 0.25], ["jetty", 4.6, 3.3, 1.0, 0.12, -0.55],
		["~coconut", -6.6, 1.0, 1.05, 0.4], ["~coconut_b", -3.4, -4.0, 1.25, 2.0], ["~coconut", 6.3, -1.6, 1.1, 3.6], ["~banana", 7.0, 0.8, 0.8, 1.0], ["~bush", 5.4, -3.2, 1.2, 0.0], ["~bush_hibiscus", -7.0, 2.4, 0.85, 1.0],
		["~bush_pink", -5.2, 3.4, 0.8, 0.0], ["~bush", -7.4, -1.6, 1.0, 2.0], ["~bush", -1.0, -5.0, 1.3, 0.5], ["~bush_hibiscus", 3.2, 2.0, 0.6, 2.0], ["~fern", -3.9, 4.4, 0.9, 0.0], ["~fern", 6.6, 2.6, 1.0, 1.0], ["~flower_pink", -6.2, 3.0, 2.0, 0.0], ["~flower_red", 2.6, 4.7, 2.0, 0.0], ["~flower_yellow", 1.5, 5.0, 2.0, 1.0]]},
	{"at": Vector3(-4.5, 0, -0.6), "size": 0.535, "turn": 0.0, "num": Vector3(-1.9, 0.5, 5.9), "things": [
		["house_mud_a", -4.8, -1.3, 0.80, 0.20], ["house_mud_b", 5.2, -1.4, 0.84, -0.18], ["bridge_bamboo", 0.4, 1.35, 0.72, 0.0, 0.55],
		["~banana", 0.2, -3.4, 1.35, 0.4], ["~coconut_b", 7.6, -2.6, 0.95, 1.0], ["~mango", -7.0, -3.2, 0.72, 0.0], ["~bush", -7.6, 0.4, 1.1, 0.0], ["~bush_pink", -7.2, 2.2, 0.85, 1.0], ["~bush_hibiscus", 7.7, 1.0, 0.85, 0.0],
		["~bush", 2.6, -3.0, 1.1, 1.0], ["~bush", -2.0, -3.6, 1.1, 2.0], ["~taro", 6.6, 3.0, 1.1, 0.0], ["~fern", -6.0, 3.6, 1.1, 0.0], ["~fern", 4.0, 3.4, 1.0, 0.0], ["~flower_pink", -5.6, 4.1, 2.1, 0.0], ["~flower_yellow", 5.6, 3.6, 2.1, 0.0], ["~flower_pink", 7.4, 2.4, 2.0, 0.0]]},
	{"at": Vector3(4.7, 0, -0.8), "size": 0.535, "turn": 0.0, "num": Vector3(-0.2, 0.5, 6.3), "things": [
		["library", 0.0, -0.9, 0.98, 0.0], ["flower_bed", -5.0, 3.3, 0.9, 0.3], ["flower_bed", 5.0, 3.3, 0.9, -0.3], ["+tall_flowers", -3.2, 4.4, 1.0, 0.0], ["+tall_flowers", 3.4, 4.4, 1.0, 0.0],
		["~krishnachura", -4.9, -1.8, 1.12, 0.0], ["~tree_round", 5.2, -1.8, 1.25, 0.0], ["~bush_pink", -6.6, 1.4, 1.15, 0.0], ["~bush_hibiscus", 6.8, 1.4, 1.1, 1.0], ["~bush", -7.2, -0.6, 1.1, 0.0], ["~bush", 7.3, -0.8, 1.1, 2.0],
		["~bush_pink", 3.9, 1.9, 0.6, 1.0], ["~bush_hibiscus", -3.9, 1.9, 0.6, 1.0], ["~bush", 0.0, -5.0, 1.4, 0.0], ["~flower_red", -6.6, 3.0, 2.1, 0.0], ["~flower_purple", 6.6, 3.0, 2.1, 0.0], ["~flower_yellow", -1.9, 4.9, 2.1, 0.0], ["~flower_pink", 1.9, 4.9, 2.1, 0.0], ["~flower_red", 3.4, 5.0, 2.0, 0.0], ["~flower_purple", -3.4, 5.0, 2.0, 0.0], ["~bush_pink", -5.6, 4.0, 0.7, 0.0], ["~bush_pink", 5.6, 4.0, 0.7, 2.0]]},
	{"at": Vector3(13.9, 0, -1.0), "size": 0.535, "turn": 0.0, "num": Vector3(-0.6, 0.5, 5.7), "things": [
		["lighthouse", 2.0, -0.9, 1.08, 0.0],
		["~coconut", -5.6, -1.8, 0.95, 0.4], ["~coconut_b", -1.2, -3.6, 1.35, 2.4], ["~coconut_b", 5.6, -2.4, 1.05, 4.0], ["~pandan", 5.2, 0.6, 1.1, 0.0], ["~bush", -5.8, 1.0, 1.0, 0.0], ["~bush", 0.6, -3.6, 1.2, 0.0],
		["~bush_hibiscus", -4.6, 2.6, 0.75, 0.0], ["~fern", 1.6, 2.4, 1.0, 0.0], ["~grass_b", 2.6, 2.8, 1.6, 0.0], ["~grass_b", -3.0, 3.6, 1.6, 0.0], ["~flower_yellow", -2.2, 3.4, 2.1, 0.0]]},
	{"at": Vector3(28.0, 0, -52.0), "size": 1.44, "turn": 0.0, "num": Vector3(-0.6, 0.5, 6.4), "things": [
		["tea_mound", -0.4, -0.7, 1.0, 0.0, -0.05],
		["~shade_tree", -4.9, -2.9, 0.40, 0.0, 2.2], ["~shade_tree", -1.0, -2.2, 0.38, 1.0, 4.4], ["~shade_tree", 1.9, -2.4, 0.42, 2.0, 3.6], ["~shade_tree", -7.4, 0.6, 0.48, 0.0], ["~tree_round", 7.2, -1.0, 0.72, 0.0], ["~bush", 7.4, 1.2, 1.0, 0.0],
		["~bush", 1.9, 3.6, 1.0, 0.0], ["~bush", -6.6, 3.2, 0.9, 1.0], ["~bush_hibiscus", -4.0, 4.5, 0.8, 0.0], ["~bush", -2.4, 5.0, 0.8, 0.0], ["~fern", 1.4, 5.0, 1.1, 0.0], ["~fern", 5.8, 4.4, 1.0, 0.0]]},
	{"at": Vector3(1.4, 0, -52.0), "size": 1.44, "turn": 0.0, "num": Vector3(-0.4, 0.5, 6.4), "things": [
		["station", -1.6, -2.6, 0.92, 0.0], ["car_coach_blue", 3.3, -0.1, 1.42, 0.0, 0.18], ["car_coach_red", 5.6, -0.1, 1.42, 0.0, 0.18], ["signal_post", 2.0, 1.1, 1.25, 0.0], ["signal_arm", 2.0, 1.1, 1.25, 0.0, 3.55],
		["~mango", -7.4, -2.4, 0.72, 0.0], ["~mango", -3.6, -5.0, 1.05, 1.0], ["~mango", 1.6, -5.2, 1.1, 2.0], ["~mango", 5.6, -3.6, 0.95, 3.0], ["~tree_round", 8.0, -1.8, 0.75, 0.0], ["~bush", -8.2, 0.2, 0.9, 0.0], ["~bush", 8.4, 0.6, 0.8, 0.0], ["~fern", -4.6, 5.0, 1.0, 0.0], ["~fern", 4.4, 5.1, 1.0, 0.0]]},
	{"at": Vector3(-26.6, 0, -52.0), "size": 1.44, "turn": 0.0, "num": Vector3(-0.6, 0.5, 6.3), "things": [
		["windmill", -2.1, -0.9, 1.0, 0.18], ["stall", 3.6, -0.7, 0.95, -0.12],
		["fence", -3.4, 3.6, 0.95, 0.28], ["fence", -5.8, 2.6, 0.95, 0.55], ["fence", 2.4, 3.8, 0.95, -0.1], ["fence", 4.9, 3.2, 0.95, -0.42],
		["~mango", -6.4, -1.9, 0.86, 0.0], ["~tree_round", 6.6, -1.9, 0.86, 0.0], ["~mango", 1.2, -4.6, 0.70, 1.0], ["~bush_pink", -6.9, 1.4, 1.15, 0.0], ["~bush_hibiscus", -5.0, 4.0, 1.0, 0.0], ["~bush_pink", 6.9, 1.6, 1.15, 0.0],
		["~bush", 5.4, 4.2, 0.8, 0.0], ["~bush_hibiscus", 0.6, 0.7, 0.55, 0.0], ["~flower_pink", -4.0, 2.4, 2.7, 0.0], ["~flower_red", -2.9, 2.7, 2.7, 0.0], ["~flower_yellow", 3.0, 2.6, 2.7, 0.0], ["~flower_purple", 4.2, 2.2, 2.7, 0.0], ["~flower_pink", 2.0, 5.0, 2.7, 0.0]]},
]
## The golden way from number to number (a, b, how it bends: x, z).
const WAY := [Vector2(0.0, 1.3), Vector2(0.0, 1.0), Vector2(0.0, 1.3), Vector2(5.0, 3.0), Vector2(0.0, 3.0), Vector2(0.0, 3.0)]
## Far villages on their low green land: [x, z, size, turn].
const SHORES := [
	[-46.0, -34.0, 1.5, 0.3], [-58.0, -62.0, 2.0, 0.0], [-47.0, -96.0, 2.0, 0.6], [-20.0, -112.0, 1.7, 0.2], [10.0, -124.0, 1.9, 0.0], [32.0, -108.0, 1.6, 0.4], [58.0, -92.0, 2.1, 0.0], [56.0, -52.0, 1.7, 0.5],
	[-80.0, -120.0, 2.6, 0.0], [84.0, -128.0, 2.6, 0.2], [-44.0, -148.0, 2.4, 0.1], [46.0, -156.0, 2.4, 0.0], [0.0, -166.0, 2.4, 0.3],
]

const RIM_HEAD := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, %s;
varying vec3 wp;
"""
## Foam where the water meets the island.
const FOAM_SHADER := """
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX *= 1.0 - step(0.5, COLOR.b);
}
void fragment() {
	float r = COLOR.r * 1.6;
	float wash = 0.036 * sin(TIME * 0.9 + wp.x * 1.3 + wp.z * 0.9) + 0.02 * sin(TIME * 1.7 + wp.x * 3.1 - wp.z * 2.3);
	float line = smoothstep(0.07, 0.015, abs(r - 0.28 - wash)) * 0.75 + smoothstep(0.05, 0.0, abs(r - 0.46 + wash * 1.4)) * 0.30;
	float foam = clamp(line + smoothstep(0.30, 0.10, r) * 0.35, 0.0, 0.85);
	// Shallow water round the island: turquoise, melting into the river's blue.
	float shallow = 0.80 * smoothstep(1.55, 0.15, r + wash * 1.5);
	ALPHA = foam + shallow * (1.0 - foam);
	ALBEDO = mix(vec3(0.16, 0.74, 0.62), vec3(0.93, 0.99, 0.98), foam / max(ALPHA, 0.001));
}
"""
## Golden light: `glow` for the chosen island, `run` for sparks along the
## rim of the one the child is at.
const GLOW_SHADER := """
uniform float glow = 1.0;
uniform float run = 0.0;
varying float way;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	way = atan(VERTEX.z * 1.35, VERTEX.x);
}
void fragment() {
	float wall = step(0.5, COLOR.b);
	float r = COLOR.r * 1.6;
	float water = pow(max(0.0, 1.0 - abs(r - 0.16) / 0.84), 1.7);
	float up = COLOR.g;
	// (Seen from the side the wall fades: no hard ends left and right.)
	float front = mix(1.0, smoothstep(0.05, 0.75, abs(dot(NORMAL, VIEW))), wall);
	float light = mix(water, pow(1.0 - up, 1.4) * 0.95, wall);
	float line = mix(smoothstep(0.09, 0.0, abs(r - 0.18)), smoothstep(0.20, 0.0, up), wall);
	float spark = pow(0.5 + 0.5 * sin(way * 3.0 - TIME * 1.6), 4.0);
	float a = glow * (light * (0.86 + 0.14 * sin(TIME * 2.2)) + line * 0.8) + run * line * (0.42 + 0.9 * spark);
	ALBEDO = mix(vec3(1.0, 0.56, 0.03), vec3(1.0, 0.90, 0.42), clamp(line, 0.0, 1.0)) * 1.8;
	ALPHA = clamp(a * front, 0.0, 1.0);
}
"""
## The waterfall and its stream (R across, G along / 16 m, B where it falls).
const FALL_SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform sampler2D detail : filter_linear_mipmap, repeat_enable;
void fragment() {
	float along = COLOR.g * 16.0;
	float fast = COLOR.b;
	float a = texture(detail, vec2(COLOR.r * 0.55, along * 0.10 - TIME * 0.42)).b;
	float b = texture(detail, vec2(COLOR.r * 1.10 + 0.3, along * 0.16 - TIME * 0.60)).g;
	float side = smoothstep(0.0, 0.16, COLOR.r) * smoothstep(1.0, 0.84, COLOR.r);
	if (side + a * 0.6 < 0.42) {
		discard;
	}
	float white = clamp(fast * 0.35 + smoothstep(0.42, 0.72, a * 0.6 + b * 0.55 + fast * 0.12) * 0.75 + (1.0 - side) * 0.45, 0.0, 1.0);
	ALBEDO = mix(vec3(0.12, 0.48, 0.60), vec3(0.90, 0.98, 1.0), white);
	ROUGHNESS = 0.4;
}
"""
const BEAD_SHADER := """
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
void fragment() {
	float up = NORMAL.y * 0.8 - NORMAL.x * 0.35 + NORMAL.z * 0.3;
	vec3 c = mix(vec3(0.80, 0.47, 0.06), vec3(1.0, 0.80, 0.22), smoothstep(-0.5, 0.25, up));
	c = mix(c, vec3(1.0, 0.95, 0.66), smoothstep(0.45, 0.95, up));
	ALBEDO = pow(c, vec3(2.2)) * 1.7;
}
"""
## A locked island: its own colours, a little faded into the river's haze.
const FADE := "\n\tfloat grey = dot(ALBEDO, vec3(0.30, 0.59, 0.11));\n\tALBEDO = mix(mix(vec3(grey), ALBEDO, 0.80) * 0.95, vec3(0.42, 0.58, 0.62), 0.07);\n"

var stage: Control
var doel: Node3D
var _roots: Array[Node3D] = []
var _glows: Array[ShaderMaterial] = []
var _sails: MeshInstance3D
var _kites: Array[Node3D] = []
var _boat: Node3D
var _way: MultiMeshInstance3D
var _corners: Array[Node3D] = []
static var _gold_rice: ArrayMesh
var _low: bool = false
var _chosen: int = -1
var _flight: Array = []       # [from, to, seconds so far, seconds]
var _faded: Dictionary = {}   # material -> its faded twin
var _t: float = 0.0


func setup(new_stage: Control) -> void:
	stage = new_stage
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	stage.env.fog_density = 0.0010
	stage.env.fog_light_color = Color("BFE3EC")
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("1E86E8")
	sky.sky_horizon_color = Color("B4E4FA")
	sky.ground_horizon_color = Color("B4E4FA")
	stage.env.background_energy_multiplier = 1.2
	stage.env.ambient_light_energy *= 1.06 if _low else 0.86
	stage.sun.light_energy *= 1.28 if _low else 1.16
	stage.sun.rotation_degrees = Vector3(-46.0, -38.0, 0.0)
	stage.sun.directional_shadow_max_distance = 105.0
	_water()
	_shores()
	for i in ISLES.size():
		_island(i)
	_beads()
	_life()
	doel = stage.call("add_doel", Vector3.ZERO, 3.4, 0.0)
	doel.add_to_group("live")


## On a squarer screen the eye opens wider, so all seven stay in the picture.
func frame(box: Vector2) -> void:
	var fov := rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * box.y / box.x)))
	# ... and looks up a little, or all seven would sit in the upper half.
	var taller := maxf(0.0, 16.0 / 9.0 * box.y / box.x - 1.0)
	stage.call("look", EYE, LOOK + Vector3(0.0, 5.0 * taller, 0.0), fov)
	# Two bananas and some shapla frame the corners nearest to the child.
	var half := tan(deg_to_rad(fov * 0.5)) * box.x / box.y
	for side in 2:
		_corners[side].position.x = (half * 21.0 - 1.1) * (-1.0 if side == 0 else 1.0)


# =============================================================================
# Building
# =============================================================================

func _water() -> void:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(700, 460)
	node.mesh = plane
	node.position = Vector3(0, 0, -180)
	var water := NatureMeshes.make_water("stage")
	# Low has no light nets on its water: a little paler instead.
	var plain := 0.10 if _low else 0.0
	water.set_shader_parameter("shallow", Color("35B5AE").lightened(plain))
	water.set_shader_parameter("middle", Color("117FA0").lightened(plain))
	water.set_shader_parameter("deep", Color("075A90").lightened(plain))
	water.set_shader_parameter("sky", Color("6FB2E6"))
	water.set_shader_parameter("mirror", 0.45)
	node.material_override = water
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)


func _still(node: MeshInstance3D) -> MeshInstance3D:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## Low green land with fields and palms on both sides, woods where the sky begins.
func _shores() -> void:
	var land := Node3D.new()
	stage.world.add_child(land)
	for i in SHORES.size():
		var at := Vector3(SHORES[i][0], -0.25, SHORES[i][1])
		var s := float(SHORES[i][2])
		_still(stage.call("add_nature", "kanda", at, s, SHORES[i][3], land))
		for k in (2 if _low else 4):
			var beside := Vector3(cos(k * 2.1 + i) * 4.2, 0.9, sin(k * 2.1 + i) * 2.6) * s
			_still(stage.call("add_nature", ["coconut", "taal", "coconut_b", "mango"][(k + i) % 4], at + beside, s * 0.50, k + i * 1.3, land))
		for k in 3:
			_still(stage.call("add_nature", "rice_b" if k == i % 3 else "rice_a", at + Vector3(-3.0 + 3.0 * k, 0.95, 3.2) * s, s * 1.3, 0.0, land))
	for k in 34:
		_still(stage.call("add_nature", "treeline", Vector3(-198.0 + 12.0 * k, -0.4, -205.0 - 14.0 * (k % 2)), 1.9 + 0.5 * (k % 3), 0.0, land))
	# Shapla near the child.
	for spot: Array in [[-4.2, -13.0, 1.3], [17.0, -14.0, 1.4]]:
		_still(stage.call("add_nature", "lily", Vector3(spot[0], 0.05, spot[1]), spot[2], spot[0], land))
		_still(stage.call("add_nature", "lily_pad", Vector3(float(spot[0]) + 1.7, 0.05, float(spot[1]) + 0.5), 1.1, 0.0, land))
	StaticBatch.bake(land)
	for side in [-1.0, 1.0]:
		var corner := Node3D.new()
		corner.position = Vector3(12.0 * side, 0.0, 12.6)
		stage.world.add_child(corner)
		_still(stage.call("add_nature", "banana", Vector3(0.3 * side, -1.5, 0.6), 1.0, side, corner))
		_still(stage.call("add_nature", "bush_pink", Vector3(-1.0 * side, -0.55, 1.4), 0.55, side, corner))
		_still(stage.call("add_nature", "lily", Vector3(-3.0 * side, 0.05, -0.4), 1.0, side, corner))
		_still(stage.call("add_nature", "lily_pad", Vector3(-4.1 * side, 0.05, 0.6), 1.1, 0.0, corner))
		StaticBatch.bake(corner)
		_corners.append(corner)


func _island(i: int) -> void:
	var isle := ISLES[i]
	var root := Node3D.new()
	root.name = "Isle_%d" % (i + 1)
	root.position = isle["at"]
	root.scale = Vector3.ONE * float(isle["size"])
	stage.world.add_child(root)
	_roots.append(root)
	stage.call("add_village", "isle_%d" % (i + 1), Vector3.ZERO, 1.0, 0.0, root)
	for thing: Array in isle["things"]:
		var kind := str(thing[0])
		if kind.begins_with("+"):
			if _low:
				continue
			kind = kind.substr(1)
		var at := Vector3(thing[1], GRASS + (float(thing[5]) if thing.size() > 5 else 0.0), thing[2])
		if kind.begins_with("~"):
			stage.call("add_nature", kind.substr(1), at, thing[3], thing[4], root)
		else:
			stage.call("add_village", kind, at, thing[3], thing[4], root)
	if i == 5:
		for k in 5:
			stage.call("add_village", "track", Vector3(-7.4 + 2.0 * 1.42 * k + 1.0, GRASS, -0.1), 1.42, 0.0, root).scale.z = 0.95
		# The golden field.
		for row in 4:
			for k in 6 - row / 2:
				var rice := stage.call("add_nature", "rice_b", Vector3(-6.6 + 2.35 * k + 0.7 * (row % 2) + 0.5 * row, GRASS - 0.06 * row, 2.3 + 0.95 * row), 1.35, 0.1 * (k % 3), root) as MeshInstance3D
				rice.mesh = ripe_rice()
	if not _low:
		# Tufts along the edge, so the grass does not end like a plate.
		var rnd := RandomNumberGenerator.new()
		rnd.seed = i + 3
		for k in 26:
			var a := TAU * k / 26.0
			stage.call("add_nature", "grass_a" if k % 3 else "grass_b", Vector3(cos(a) * 7.3, GRASS - 0.12, sin(a) * 5.3) * Vector3(1, 1, 1) * Vector3(rnd.randf_range(0.86, 0.98), 1, rnd.randf_range(0.86, 0.98)), rnd.randf_range(1.2, 1.9), a, root) if i != 1 else null
	StaticBatch.bake(root)
	if i == 4:
		var fall := stage.call("add_village", "tea_fall", Vector3(-0.4, GRASS - 0.05, -0.7), 1.0, 0.0, root) as MeshInstance3D
		_still(fall).material_override = fall_material()
	if i == 6:
		var hub := Vector3(-2.1, GRASS + 4.75, -0.9) + Vector3(0, 0, 1.62).rotated(Vector3.UP, 0.18)
		_sails = stage.call("add_village", "windmill_sails", hub, 1.0, 0.18, root)
		stage.call("spin", _sails, Vector3.BACK, 0.55)
		for k in (1 if _low else 2):
			var kite := stage.call("add_village", ["kite_gold", "kite_red"][k], Vector3(3.4 + 2.0 * k, 8.0 - 1.6 * k, -0.5), 2.1 - 0.7 * k, -0.2, root) as Node3D
			_kites.append(kite)
	var foam := stage.call("add_village", "isle_rim_%d" % (i + 1), Vector3.ZERO, 1.0, 0.0, root) as MeshInstance3D
	_still(foam).material_override = PlaceStage.made(RIM_HEAD % "blend_mix" + FOAM_SHADER)
	var rim := stage.call("add_village", "isle_rim_%d" % (i + 1), Vector3(0, 0.02, 0), 1.0, 0.0, root) as MeshInstance3D
	var glow := PlaceStage.made(RIM_HEAD % "blend_mix" + GLOW_SHADER) as ShaderMaterial
	glow.set_shader_parameter("glow", 0.0)
	_still(rim).material_override = glow
	rim.visible = false
	rim.name = "Rim"
	_glows.append(glow)


static func fall_material() -> ShaderMaterial:
	var material := PlaceStage.made(FALL_SHADER) as ShaderMaterial
	material.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	return material


## Rice ready to be cut: the same clump in gold.
static func ripe_rice() -> ArrayMesh:
	if _gold_rice == null:
		var arrays := NatureMeshes.get_mesh("rice_b").surface_get_arrays(0)
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
		for i in colors.size():
			colors[i] = Color(minf(1.0, colors[i].r * 1.22), colors[i].g * 0.90, colors[i].b * 0.42, colors[i].a)
		arrays[Mesh.ARRAY_COLOR] = colors
		_gold_rice = ArrayMesh.new()
		_gold_rice.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return _gold_rice


func _num_at(i: int) -> Vector3:
	return (ISLES[i]["at"] as Vector3) + (ISLES[i]["num"] as Vector3) * float(ISLES[i]["size"])


## Golden beads on the water from number to number.
func _beads() -> void:
	var spots: Array[Transform3D] = []
	for i in WAY.size():
		var a := _num_at(i)
		var b := _num_at(i + 1)
		var bend := Vector3(WAY[i].x, 0.0, WAY[i].y)
		var c := (a + b) * 0.5 + bend * 2.0
		var curve := Curve3D.new()
		for k in 25:
			var u := k / 24.0
			curve.add_point(a.lerp(c, u).lerp(c.lerp(b, u), u))
		# As far from each other for the eye, near and far.
		var last := Vector3.ZERO
		var walked := 0.0
		while walked < curve.get_baked_length():
			var p := curve.sample_baked(walked)
			var r := 0.0052 * p.distance_to(EYE)
			p.y = 0.10 + r * 0.6
			var way := (p - EYE).normalized()
			if way.distance_to(last) > 0.0052 * 3.5:
				last = way
				spots.append(Transform3D(Basis.from_scale(Vector3.ONE * r), p))
			walked += 0.05
	var ball := SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 10
	ball.rings = 5
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = ball
	mm.instance_count = spots.size()
	for k in spots.size():
		mm.set_instance_transform(k, spots[k])
	_way = MultiMeshInstance3D.new()
	_way.multimesh = mm
	_way.material_override = PlaceStage.made(BEAD_SHADER)
	_way.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(_way)


func _life() -> void:
	_boat = stage.call("add_village", "sail_boat", Vector3(-5.0, 0.1, -17.0), 0.80, 0.0)
	stage.call("bob", _boat, 0.07, 1.1)
	if not _low:
		# Three egrets go round far behind the islands.
		var birds := Animals.new()
		stage.world.add_child(birds)
		StageLife.flock(birds, Vector3(6.0, 13.5, -66.0), 3)
	stage.call("add_clouds", 4 if _low else 6, 15.0, -52.0)


# =============================================================================
# What the page asks
# =============================================================================

## state: "locked", "open", "current" or "done".
func set_state(i: int, state: String) -> void:
	if state == "locked":
		for node: Node in _roots[i].get_children():
			var mesh := node as MeshInstance3D
			if mesh and mesh.material_override and mesh.name != &"Rim":
				mesh.material_override = _fade(mesh.material_override)
	_glows[i].set_shader_parameter("run", 1.0 if state == "current" else 0.0)
	_glows[i].set_meta("current", state == "current")
	(_roots[i].get_node("Rim") as Node3D).visible = state == "current" or i == _chosen


func _fade(material: Material) -> Material:
	if _faded.has(material):
		return _faded[material]
	var twin := ShaderMaterial.new()
	var code := ""
	var from := material as ShaderMaterial
	if from:
		if from.shader.code.contains("blend_mix"):   # the foam stays white
			_faded[material] = material
			return material
		code = from.shader.code
	else:
		code = "shader_type spatial;\nuniform sampler2D atlas : source_color, filter_linear_mipmap;\n" + PremiumMeshes.WHEEL_SHADER.substr(PremiumMeshes.WHEEL_SHADER.find("void fragment"))
	var shader := Shader.new()
	var end := code.rfind("}")
	shader.code = code.substr(0, end) + FADE + "}\n"
	twin.shader = shader
	if from:
		for uniform: Dictionary in from.shader.get_shader_uniform_list():
			twin.set_shader_parameter(uniform["name"], from.get_shader_parameter(uniform["name"]))
	else:
		twin.set_shader_parameter("atlas", (material as StandardMaterial3D).albedo_texture)
	_faded[material] = twin
	return twin


func select(i: int, at_once: bool = false) -> void:
	var before := _chosen
	_chosen = i
	for k in [before, i]:
		if k < 0 or (k == before and before == i):
			continue
		var on: bool = k == i
		var rim := _roots[k].get_node("Rim") as Node3D
		var glow := _glows[k]
		var size := float(ISLES[k]["size"]) * (SELECTED if on else 1.0)
		rim.visible = true
		if at_once:
			_roots[k].scale = Vector3.ONE * size
			glow.set_shader_parameter("glow", 1.0 if on else 0.0)
			continue
		var tween := create_tween().set_parallel()
		tween.tween_property(_roots[k], "scale", Vector3.ONE * size, 0.45).set_trans(Tween.TRANS_BACK if on else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_method(func(v: float) -> void: glow.set_shader_parameter("glow", v), 0.0 if on else 1.0, 1.0 if on else 0.0, 0.35)
		if not on:
			tween.chain().tween_callback(func() -> void: rim.visible = k == _chosen or bool(glow.get_meta("current", false)))
	var to := perch(i)
	if at_once:
		doel.position = to
		doel.scale = Vector3.ONE * _doel_size(i)
		_flight.clear()
	elif before != i:
		_flight = [doel.position, to, 0.0, clampf(doel.position.distance_to(to) / 26.0, 0.7, 1.7), doel.scale.x]


func _doel_size(i: int) -> float:
	return 2.8 * _num_at(i).distance_to(EYE) / 26.0


## Doel's feet: on the upper edge of the number.
func perch(i: int) -> Vector3:
	var at := _num_at(i)
	return at + Vector3(0.0, 0.030 * at.distance_to(EYE), 0.0)


func anchor(i: int) -> Vector2:
	return stage.call("project", _num_at(i))


## The middle of the island, and how far a finger may be from it.
func middle(i: int) -> Vector2:
	return stage.call("project", _roots[i].position + Vector3(0, 2.4, 0) * float(ISLES[i]["size"]))


## The eye flies down to island i.
func fly_in(i: int, seconds: float) -> Tween:
	var size := float(ISLES[i]["size"])
	var to := (ISLES[i]["at"] as Vector3) + Vector3(0.0, 6.2, 15.0) * size
	var tween := create_tween().set_parallel()
	tween.tween_property(stage.camera, "position", to, seconds).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(stage.camera, "rotation:x", -0.24, seconds)
	return tween


func _process(delta: float) -> void:
	_t += delta
	if not _flight.is_empty():
		_flight[2] = float(_flight[2]) + delta
		var u := clampf(float(_flight[2]) / float(_flight[3]), 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var from: Vector3 = _flight[0]
		var to: Vector3 = _flight[1]
		var p := from.lerp(to, e) + Vector3(0, sin(PI * e) * (2.5 + from.distance_to(to) * 0.12), 0)
		var way := to - from
		doel.position = p
		doel.rotation.y = lerp_angle(atan2(-way.z, way.x), 0.35, smoothstep(0.8, 1.0, u))
		doel.scale = Vector3.ONE * lerpf(_flight[4], _doel_size(_chosen), e)
		if u >= 1.0:
			_flight.clear()
	_boat.position.x = wrapf(_boat.position.x + delta * 0.55, -30.0, 30.0)
	for k in _kites.size():
		_kites[k].rotation.z = 0.35 + 0.16 * sin(_t * 0.9 + k * 2.0)
		_kites[k].position.x = 3.4 + 2.0 * k + 0.35 * sin(_t * 0.6 + k)
