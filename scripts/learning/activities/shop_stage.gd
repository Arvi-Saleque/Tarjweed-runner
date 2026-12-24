extends "res://scripts/learning/activities/place_stage.gd"
## ShopStage - the child's own toy stall at the fair, late in the afternoon:
## shelves of country toys, a painted counter, warm lanterns, a string of
## lights, the turning wheel far off. Customers come along the lane.
##
## PLACES, PATHS and YARDS are read by tools/blender/places/plan.py.

const DIR := "res://assets/premium/fair/"
const PLACES := [
	["village", "shop_frame", -1.3, -1.15, 1.0, 0.0, 0.0],
	["village", "shop_counter", -1.3, 0.6, 1.0, 0.0, 0.0],
	["village", "gift_boxes", 3.7, -0.4, 0.8, 0.3, 0.6],
	["village", "balloon_bunch", -6.9, 0.4, 1.15, 0.0, 0.6],
	["village", "toy_rack", 6.0, -2.6, 1.0, -0.35, 1.0],
	["village", "stall_b", 9.6, -5.4, 1.15, -0.55, 1.9],
	["village", "stall_c", 8.8, -10.6, 1.15, -0.30, 1.9],
	["village", "stall", -9.6, -5.0, 1.15, 0.55, 1.9],
	["village", "ferris_stand", 4.4, -21.0, 0.85, -0.12, 2.8],
	["village", "fair_tent", -10.4, -12.6, 1.20, 0.30, 3.0],
	["village", "lantern_post", 5.0, -4.8, 1.15, 0.0, 0.4],
	["nature", "mango", 15.0, -13.0, 1.5, 0.4, 2.7],
	["nature", "krishnachura", -4.4, -16.0, 1.5, 2.4, 2.7],
	["nature", "coconut", 12.6, -8.6, 1.2, 2.6, 1.5],
	["nature", "coconut_b", -13.2, -8.0, 1.2, 0.2, 1.5],
	["nature", "bush_pink", 7.6, -3.6, 0.9, 0.7, 0.9],
	["nature", "bush_hibiscus", -7.8, -2.4, 1.0, 1.2, 1.0],
]
const PATHS := [
	[[[-16.0, 3.4], [0.0, 3.0], [16.0, 2.6]], 2.4],
	[[[5.0, 2.0], [6.6, -5.0], [5.0, -12.0], [4.4, -18.0]], 1.5],
]
const YARDS := [
	[-1.3, -0.6, 5.6],
	[6.8, -3.4, 3.2],
]
const FOLK := [
	["fruit_seller", Vector3(9.4, 0.0, -5.9), "stay", {"face": -30, "size": 1.12, "clips": ["talk", "give", "look"]}, true],
	["visitor_woman", Vector3(7.9, 0.0, -4.6), "stay", {"face": 120, "size": 1.12, "clips": ["look", "talk"]}, false],
	["tea_seller", Vector3(8.4, 0.05, -11.1), "stay", {"face": -10, "size": 1.12, "clips": ["pour", "talk", "look"]}, false],
	["student_boy", Vector3(5.9, 0.0, -9.2), "route", {"size": 1.1, "path": [Vector3(4.6, 0.2, -16.0), Vector3(6.4, 0, -7.4)], "walk": "walk", "pause": [12.0, 20.0]}, false],
]


static func build(into: Control) -> Node3D:
	var shop := new() as Node3D
	shop.name = "ToyShop"
	shop.set("stage", into)
	into.world.add_child(shop)
	shop.call("_fill")
	return shop


func _fill() -> void:
	view = [Vector3(0.0, 4.4, 10.5), Vector3(0.0, 1.6, -2.0), 46.0]
	view_in = [Vector3(5.6, 1.9, 5.4), Vector3(-2.4, 1.7, -2.0), 46.0]
	doel_home = Vector3(-5.75, 1.0, 0.75)
	doel_turn = -0.5
	morning("evening")
	stage.sun.light_color = Color("FFE0B8")   # golden, so that the colours stay true
	stage.env.ambient_light_color = Color(0.80, 0.76, 0.76)
	stage.sun.light_energy *= 1.08
	add_land(DIR + "T_Shop.png")
	add_places(PLACES)
	put("bunting", Vector3(4.4, 0.0, -3.4), 0.95, 1.75)
	put("bunting", Vector3(-13.4, 0.0, -3.0), 0.95, 1.45)
	add_grass(36, Vector2(4.4, 6.0), Vector2(-15.0, -8.0), 10.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 3, 13.0, -48.0)
	stage.call("join_still")
	stage.call("spin", put("ferris_wheel", Vector3(4.4, 6.55 * 0.85 + ground(0.0, -21.0), -21.0), 0.85, -0.12, self), Vector3.FORWARD, 0.22)
	_lights()
	add_folk(FOLK)
	life.call("ready_up")
	add_effects()


## Strings of little warm lamps over the lane; they breathe, no two together. One draw.
func _lights() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = model("drop", "res://assets/premium/fishing/")
	var spots: Array[Vector3] = []
	for line: Array in [[Vector3(-5.9, 3.02, 0.02), Vector3(3.3, 3.02, 0.02), 0.10, 19], [Vector3(3.2, 3.1, -0.9), Vector3(9.4, 3.5, -4.6), 0.5, 13], [Vector3(-5.8, 3.1, -0.9), Vector3(-11.4, 3.5, -4.2), 0.5, 12]]:
		for k in int(line[3]):
			var f := float(k) / float(int(line[3]) - 1)
			spots.append((line[0] as Vector3).lerp(line[1], f) - Vector3(0.0, float(line[2]) * 4.0 * f * (1.0 - f), 0.0))
	mm.instance_count = spots.size()
	for k in spots.size():
		mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(0.062, 0.085, 0.062)), spots[k]))
		mm.set_instance_custom_data(k, Color(fmod(float(k) * 0.37, 1.0), float(k % 4) / 4.0, 0, 0))
	var lamps := MultiMeshInstance3D.new()
	lamps.multimesh = mm
	lamps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamps.material_override = made("""
shader_type spatial;
render_mode unshaded, shadows_disabled;
varying flat vec4 own;
void vertex() { own = INSTANCE_CUSTOM; }
void fragment() {
	vec3 c = own.y < 0.3 ? vec3(1.0, 0.80, 0.38) : (own.y < 0.6 ? vec3(1.0, 0.56, 0.36) : vec3(1.0, 0.92, 0.62));
	ALBEDO = c * (0.86 + 0.14 * sin(TIME * 1.6 + own.x * 6.283));
}
""")
	add_child(lamps)
