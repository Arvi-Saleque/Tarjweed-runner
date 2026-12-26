extends "res://scripts/learning/activities/place_stage.gd"
## YardStage - the yard of stage 1 on the morning before the fair: tin and mud
## houses under old trees, hibiscus, a path that runs between two posts towards
## the fair with its cart full of hay. The story begins here (Opening), the
## fallen letter signs are put up here (Signs) and the board of dots stands here.
##
## PLACES, PATHS, YARDS and DAPPLE are read by tools/blender/places/plan.py.

const DIR := "res://assets/premium/yard/"
const PLACES := [
	["village", "house_tin_b", -8.6, -4.6, 1.25, 0.62, 2.9],
	["village", "house_mud_a", -4.6, -14.6, 1.15, 0.30, 2.6],
	["village", "house_tin_c", 9.6, -5.6, 1.25, -0.60, 2.9],
	["village", "fair_tent", 6.4, -21.0, 1.25, -0.25, 3.0],
	["village", "stall_b", 11.2, -17.4, 1.10, -0.45, 1.9],
	["village", "stall_c", 1.6, -23.6, 1.10, 0.10, 1.9],
	["village", "big_jar", 5.7, -1.0, 1.0, 0.4, 0.7],
	["village", "clay_pots", -5.6, -0.9, 0.95, 0.5, 0.8],
	["village", "haystack", -13.2, -9.0, 1.15, 0.0, 1.5],
	["nature", "mango", -7.7, 3.2, 1.45, 0.4, 2.4],
	["nature", "mango", 8.3, 4.0, 1.45, 2.2, 2.4],
	["nature", "mango", 1.9, -17.6, 1.35, 1.4, 2.6],
	["nature", "krishnachura", -10.6, -17.0, 1.5, 2.4, 2.7],
	["nature", "jackfruit", 14.6, -10.4, 1.5, 0.9, 2.6],
	["nature", "banana", -5.9, -5.9, 1.35, 0.3, 1.2],
	["nature", "banana", 7.2, -7.8, 1.25, 1.7, 1.2],
	["nature", "coconut", 5.6, -13.4, 1.25, 2.6, 1.5],
	["nature", "coconut_b", -13.8, -5.4, 1.25, 0.2, 1.5],
	["nature", "bush_hibiscus", -6.9, 1.3, 1.25, 1.2, 1.1],
	["nature", "bush_hibiscus", 6.9, 1.5, 1.30, 2.9, 1.1],
	["nature", "bush_hibiscus", 5.2, -4.4, 1.05, 0.4, 1.0],
	["nature", "bush", -4.3, -8.6, 1.05, 0.7, 0.9],
	["nature", "bush_pink", 3.9, -9.6, 1.05, 1.9, 0.9],
	["nature", "fern", 7.9, 2.9, 1.1, 0.2, 0.5],
	["nature", "fern", -8.1, 3.0, 1.1, 1.2, 0.5],
]
const PATHS := [
	[[[0.9, 9.0], [0.3, 4.6], [0.2, 1.0], [0.9, -3.4], [2.6, -8.0], [5.6, -13.0], [7.8, -19.0]], 1.25],
	[[[0.7, -3.0], [-1.6, -7.0], [-3.4, -12.0]], 0.75],
]
const YARDS := [
	[-0.4, 4.4, 4.6],
	[-6.4, -3.0, 2.6],
]
const DAPPLE := [
	[-5.6, 2.6, 6.4],
	[6.0, 2.4, 6.6],
	[0.0, 6.4, 5.0],
]
const FOLK := [
	["farmer", Vector3(5.2, 0.0, -13.6), "stay", {"face": 200, "size": 1.12, "clips": ["idle", "look"]}, true],
	["visitor_man", Vector3(8.4, 0.3, -17.8), "stay", {"face": -20, "size": 1.12, "clips": ["talk", "look"]}, false],
	["mother", Vector3(-6.7, 0.0, -2.7), "stay", {"face": 40, "size": 1.12, "clips": ["idle", "look"]}, false],
	["student_boy", Vector3(5.0, 0.0, -12.0), "route", {"size": 1.08, "path": [Vector3(-3.0, 0, -11.4), Vector3(1.6, 0, -7.4), Vector3(4.8, 0.2, -12.6), Vector3(7.4, 0.8, -18.6)], "walk": "walk", "pause": [9.0, 16.0]}, false],
	["hen", Vector3(-3.7, 0.0, -2.4), "roam", {"round": 1.0, "size": 1.1}, true],
	["chick", Vector3(-3.3, 0.0, -2.0), "roam", {"round": 0.8, "size": 1.1}, false],
	["butterfly", Vector3(-6.2, 1.2, 1.9), "flit", {"flowers": [Vector3(-6.4, 1.1, 1.9), Vector3(-7.2, 1.35, 1.6), Vector3(6.4, 1.2, 2.0), Vector3(7.2, 1.4, 1.8)], "size": 1.2}, true],
]

var cart: Node3D


static func build(into: Control) -> Node3D:
	var yard := new() as Node3D
	yard.name = "Yard"
	yard.set("stage", into)
	into.world.add_child(yard)
	yard.call("_fill")
	return yard


func _fill() -> void:
	view = [Vector3(0.0, 2.35, 9.6), Vector3(0.0, 1.55, 0.0), 40.0]
	view_in = [Vector3(-2.2, 2.0, 7.2), Vector3(-1.2, 1.4, 0.0), 40.0]
	doel_home = Vector3(4.55, 0.0, 3.7)
	doel_turn = -2.6
	morning("morning")
	stage.sun.light_color = Color("FFEAC4")
	stage.env.ambient_light_energy *= 1.12
	add_land(DIR + "T_Land.png")
	add_places(PLACES)
	for x: float in [-2.4, 0.0, 2.4]:
		put("fence", Vector3(-8.2 + x, 0.0, 0.2 - x * 0.1), 1.0, 0.04)
		put("fence", Vector3(8.4 + x, 0.0, 0.0 + x * 0.1), 1.0, -0.04)
	put("bunting", Vector3(3.4, 0.4, -15.6), 1.25, 1.62)
	put("bunting", Vector3(-7.6, 0.0, -11.0), 1.1, 1.40)
	add_grass(110, Vector2(1.4, 6.4), Vector2(-16.0, -1.5), 10.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	cart = add_cart(Vector3(5.6, 0.15, -10.2), 0.42)
	add_folk(FOLK)
	life.call("ready_up")
	add_effects()


## The cart of the fair with its two wheels (they turn when it rolls).
func add_cart(at: Vector3, turn: float, size: float = 1.25) -> Node3D:
	var node := Node3D.new()
	node.position = at
	node.rotation.y = turn
	node.scale = Vector3.ONE * size
	add_child(node)
	put("fair_cart", Vector3.ZERO, 1.0, 0.0, node)
	for side: float in [-1.0, 1.0]:
		var wheel := put("cart_wheel", Vector3(0.0, 0.68, 0.92 * side), 1.0, PI * 0.5, node)
		wheel.name = "Wheel%d" % (0 if side < 0.0 else 1)
	shade(node, 4.2)
	return node


## Tufts and flowers grow beside the trodden earth, not on it.
func add_grass(count: int, front: Vector2, back: Vector2, wide: float = 9.0) -> void:
	var map := (load(DIR + "T_Land.png") as Texture2D).get_image()
	if map.is_compressed():
		map.decompress()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var kinds := ["grass_a", "grass_b", "grass_a", "flower_yellow", "grass_a", "flower_red", "grass_b", "flower_pink", "grass_a", "flower_purple"]
	var k := 0
	for i in 900:
		var near := i % 3 != 0
		var p := Vector3(rng.randf_range(-wide, wide), 0.0, rng.randf_range(front.x, front.y)) if near else Vector3(rng.randf_range(-15.0, 15.0), 0.0, rng.randf_range(back.x, back.y))
		var at := Vector2((p.x - LAND_BOX.x) / LAND_BOX.z, (p.z - LAND_BOX.y) / LAND_BOX.z)
		if map.get_pixel(int(at.x * map.get_width()), int(at.y * map.get_height())).r > 0.12:
			continue
		p.y = ground(p.x, p.z) - 0.04
		(stage.call("add_nature", kinds[k % kinds.size()], p, rng.randf_range(0.7, 1.15), rng.randf() * TAU) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k += 1
		if k >= (count / 2 if _low else count):
			return


## Trampled soil and grass lie flat here; the land rises only far behind.
func ground(_x: float, z: float) -> float:
	return 0.9 * smoothstep(-9.0, -17.0, z)
