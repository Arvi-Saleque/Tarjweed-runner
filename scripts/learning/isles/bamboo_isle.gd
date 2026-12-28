extends RefCounted
## BambooIsle - the second island of stage 3, as a quarter of TownArea ("bamboo"): one comes over the bridge of 3.4 into a wood of bamboo, finds a village in one great
## tree, a stream, a cable station and a hanging bridge. One place for its map, tales and games. Models: tools/blender/village/bamboo.py. The island is made up.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DEEP := Color("0A86A6")
const SHALLOW := Color("52D6CF")
const EYE := [Vector3(-0.4, 15.4, 25.2), Vector3(-0.4, 0.6, -1.8), 42.5]
## The great tree; its winding stair (as in bamboo.py) and its balcony.
const TREE := Vector3(-4.6, 0.0, -4.6)
const FLOOR := 4.7
const STAIR := {"from": -62.0, "turn": 292.0, "far": 2.75}
## The lift: its arm on the balcony, where the rope hangs, where the basket stands below and above.
const ARM := Vector3(-1.62, FLOOR, -3.35)
const ARM_TURN := -0.42
const ROPE_AT := Vector3(-0.02, FLOOR + 2.05, -2.64)
const STATION := Vector3(9.6, 0.0, 0.4)
const HANG := Vector3(13.2, 2.58, -6.6)
const WAY: Array[Vector2] = [Vector2(-13.4, 7.0), Vector2(-10.4, 5.4), Vector2(-7.6, 4.0), Vector2(-3.6, 2.8), Vector2(0.6, 2.0), Vector2(3.2, 1.9), Vector2(6.4, 2.2), Vector2(9.4, 2.6), Vector2(12.4, 0.8)]
const THINGS := [
	["village", "wood_land", 0.0, 0.0, 1.0, 0.0],
	["village", "wood_tree", -4.6, -4.6, 1.0, 0.0],
	["village", "wood_station", 9.6, 0.4, 1.0, 0.35],
	["village", "wood_hang", 13.2, -6.6, 1.0, 0.12, 2.58],
	["village", "wood_falls", 8.4, -13.4, 1.0, 0.0, -0.4], ["village", "wood_falls", 21.0, -17.6, 1.25, -0.35, 0.6], ["village", "wood_falls", -11.0, -18.4, 1.1, 0.3, 0.0],
	["village", "wood_logs", -9.6, 7.4, 1.0, 0.5], ["village", "wood_logs", 1.4, 5.2, 0.9, -0.4],
	["village", "isle_span", -26.0, 11.9, 1.0, 0.36, -0.05],
	["village", "lighthouse", -46.0, -14.0, 0.86, 0.0, 1.0], ["village", "isle_arches", -62.0, -34.0, 1.4, 0.4, -0.6], ["village", "town_hills", 0.0, -70.0, 1.5, 0.0, -1.0],
	["nature", "bamboo", -14.6, 3.4, 1.5, 0.0], ["nature", "bamboo", -15.2, -0.4, 1.7, 1.0], ["nature", "bamboo", -12.6, 0.8, 1.6, 2.0], ["nature", "bamboo", -14.8, -4.6, 1.8, 3.0], ["nature", "bamboo", -11.8, -5.4, 1.7, 4.0], ["nature", "bamboo", -13.0, -9.4, 1.9, 5.0],
	["nature", "bamboo", -9.4, -10.4, 1.9, 0.5], ["nature", "bamboo", -5.4, -12.4, 2.0, 1.5], ["nature", "bamboo", -1.2, -11.6, 1.9, 2.5], ["nature", "bamboo", 2.6, -10.2, 1.8, 3.5], ["nature", "bamboo", 3.0, -14.8, 2.1, 0.2, 1.2],
	["nature", "bamboo", 17.0, 7.4, 1.5, 4.5], ["nature", "bamboo", 19.2, 5.4, 1.6, 5.5], ["nature", "bamboo", 18.4, 2.0, 1.8, 0.8], ["nature", "bamboo", 19.6, -2.6, 1.7, 1.8, 2.0], ["nature", "bamboo", 17.2, -0.6, 1.6, 2.8, 1.0],
	["nature", "bush_pink", -10.8, 3.0, 1.5, 0.0], ["nature", "bush_pink", 4.6, 6.0, 1.4, 1.0], ["nature", "bush_pink", 7.4, 5.2, 1.5, 2.0], ["nature", "bush_pink", 14.4, 2.8, 1.5, 3.0], ["nature", "bush_pink", 1.8, -5.0, 1.6, 4.0], ["nature", "bush_pink", 10.6, -6.0, 1.4, 5.0, 2.4],
	["nature", "bush", -8.6, 1.0, 1.6, 0.0], ["nature", "bush", 1.0, -2.0, 1.4, 1.0], ["nature", "bush", 13.6, -1.2, 1.5, 2.0, 0.4], ["nature", "bush", -6.8, 7.2, 1.3, 3.0], ["nature", "bush", 11.6, 8.0, 1.4, 4.0], ["nature", "bush", -10.4, -2.6, 1.7, 5.0],
	["nature", "fern", -12.0, 5.2, 1.6, 0.0], ["nature", "fern", -5.6, 5.4, 1.5, 1.0], ["nature", "fern", 2.4, 3.8, 1.5, 2.0], ["nature", "fern", 7.6, 1.0, 1.5, 3.0], ["nature", "fern", 7.2, -3.0, 1.6, 4.0], ["nature", "fern", 3.0, -1.0, 1.5, 5.0], ["nature", "fern", -1.0, 0.4, 1.4, 0.5], ["nature", "fern", 14.8, -3.6, 1.5, 1.5, 1.6],
	["nature", "banana", -9.6, -0.6, 1.3, 0.0], ["nature", "banana", 16.2, -3.8, 1.3, 1.0, 2.2],
]
const SPOTS := [[Vector3(-9.2, 0, 4.4), -1.0], [Vector3(-1.6, 0, 2.2), 1.0], [Vector3(8.4, 0, 3.2), -1.0], [Vector3(12.9, 2.3, -4.4), -1.0]]
const FOLK := [
	["butterfly", Vector3(-6.0, 1.4, 4.0), "flit", {"size": 1.8, "flowers": [Vector3(-10.8, 1.2, 3.4), Vector3(4.6, 1.2, 6.2), Vector3(-5.6, 1.0, 5.6)]}, true],
	["butterfly", Vector3(8.0, 1.6, 4.0), "flit", {"size": 1.7, "flowers": [Vector3(7.4, 1.2, 5.6), Vector3(14.4, 1.3, 3.2), Vector3(2.4, 1.0, 4.0)]}, false],
]
const NO_SHADOW := ["wood_land", "wood_falls", "town_hills", "isle_arches", "lighthouse", "isle_span"]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-50.0, -30.0, 0.0)
	stage.sun.light_color = Color("FFF3C8")
	place.sea = (stage.call("add_water", Vector3(-6.0, WATER, -6.0), Vector2(210.0, 150.0), false, DEEP, SHALLOW, false) as MeshInstance3D).material_override
	for k in 6:                              # the bridge of 3.4, whole
		place.put("isle_deck", Vector3(-26.0, -0.05, 11.9) + Vector3(4.45 + 0.95 * (k + 0.5), 1.07, 0.0).rotated(Vector3.UP, 0.36), 1.0, 0.36)
	var turn: float = float(place.lift) if place.lift >= 0 else float(Journey.is_passed("s3_l06"))
	place.lift = int(turn)
	place.put("wood_arm", ARM, 1.0, ARM_TURN)
	place.basket = Node3D.new()
	place.add_child(place.basket)
	place.put("wood_basket", Vector3.ZERO, 1.0, 0.0, place.basket)
	if place.lift == 1:                      # (mended: it goes up and down with fruit)
		place.put("wood_fruit", Vector3(0.0, -1.36, 0.0), 1.15, 0.0, place.basket)
	place.basket.position = ROPE_AT + Vector3(0.0, -1.6, 0.0)
	place.basket_rope = place.CoralIsle.rope(place)
	for one: Array in [[-7.2, 5.35, -4.0], [0.6, 5.6, -5.0], [-3.2, 0.0, 4.4], [6.9, 0.32, -1.6]]:
		var small := place.put("wood_squirrel", Vector3(one[0], one[1], one[2]), 1.25, one[0]) as Node3D
		stage.call("bob", small, 0.03, 2.4, one[0])
	for one: Array in [[-7.0, 3.6, 1.0, 5.0], [2.0, 5.0, -4.0, 6.0], [10.0, 5.4, 1.6, 5.0]]:      # light that falls through the leaves
		var ray := place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(2.6, 9.0), Color("FFF3B8"), false, null, 0.20) as MeshInstance3D
		ray.rotation.z = 0.42
	for one: Array in [[8.4, 1.6, -9.6, 11.0, 5.0], [20.0, 3.6, -12.0, 14.0, 6.5]]:       # spray before the falls
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(one[3], one[4]), Color("E4F6FA"), false, null, 0.5)
	for one: Array in [[-1.6, 6.2, -3.4], [-7.5, 6.3, -3.3], [-0.2, 6.2, -3.0], [-9.2, 6.6, -3.1]]:
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(1.7, 1.7), Color("FFC65A"), false, null, 0.75)


## Where one stands on the winding stair: f 0 on the ground .. 1 on the balcony, on the middle of its steps.
static func stair(f: float) -> Vector3:
	var a := deg_to_rad(float(STAIR["from"]) + float(STAIR["turn"]) * f)
	return TREE + Vector3(cos(a) * float(STAIR["far"]), 0.15 + (FLOOR - 0.10) * f, -sin(a) * float(STAIR["far"]))


static func hang(place: Node3D, y: float, swing: float = 0.0) -> void:
	place.basket.position = Vector3(ROPE_AT.x, y, ROPE_AT.z)
	place.basket.rotation.z = swing
	place.CoralIsle.stretch(place.basket_rope, ROPE_AT, place.basket.position)


static func live(place: Node3D, t: float) -> void:
	if place.basket == null or place.basket_held:
		return
	if place.lift == 1:
		hang(place, lerpf(1.95, ROPE_AT.y - 0.35, 0.5 - 0.5 * cos(t * 0.35)))
	else:                                    # broken: it swings against the trunk, knock, knock
		var k := sin(t * 2.6)
		hang(place, ROPE_AT.y - 1.6, 0.20 * k)


## The way from level to level: gold as far as one has come.
const GONE := [0.18, 0.46, 0.78, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
