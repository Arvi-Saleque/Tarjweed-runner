extends "res://scripts/learning/activities/place_stage.gd"
## TreasureStage - the forgotten garden of the treasure hunt: an old brick gate
## and walls with creepers, a little cave with a lantern, a path of planks,
## clay pots, bamboo fences, flowers, palms. Always a friendly morning.
##
## PLACES, PATHS and YARDS are read by tools/blender/places/plan.py, which
## paints the land. Only looks live here; the hunt is treasure_hunt.gd.

const DIR := "res://assets/premium/treasure/"

## [set, model, x, z, size, turn, how wide its soft shadow is]
const PLACES := [
	["village", "ruin_gate", -5.9, -7.2, 1.12, 0.22, 2.6],
	["village", "ruin_wall", -11.2, -5.9, 1.25, 0.45, 1.8],
	["village", "ruin_wall", -1.0, -8.4, 1.15, -0.12, 1.7],
	["village", "ruin_pillar", -9.0, -3.9, 1.0, 0.3, 0.9],
	["village", "ruin_pillar", 2.5, -7.0, 1.15, 1.9, 0.9],
	["village", "cave_hill", 8.4, -9.4, 1.30, -0.35, 3.6],
	["village", "clay_pots", -9.9, -1.7, 1.0, 0.5, 0.8],
	["village", "clay_pots", 5.2, -6.3, 0.95, 2.4, 0.8],
	["village", "lantern_post", -2.7, -5.6, 1.15, 0.0, 0.5],
	["village", "lantern_post", 11.2, -4.6, 1.15, 3.0, 0.5],
	["village", "boardwalk", -0.2, -3.9, 1.0, -0.72, 0.0],
	["village", "boardwalk", 1.7, -5.4, 1.0, -1.05, 0.0],
	["village", "boardwalk", 3.9, -6.3, 1.0, -1.30, 0.0],
	["village", "boardwalk", -2.3, -3.7, 1.0, 0.80, 0.0],
	["village", "boardwalk", -4.2, -5.0, 1.0, 0.95, 0.0],
	["village", "fence", -9.3, -0.2, 1.0, 1.25, 0.8],
	["village", "fence", -8.5, 2.2, 1.0, 1.25, 0.8],
	["village", "fence", 9.4, -0.6, 1.0, -1.25, 0.8],
	["village", "fence", 8.6, 1.8, 1.0, -1.25, 0.8],
	["village", "perch_post", 6.3, 4.3, 1.0, 0.3, 0.45],
	["village", "well", -14.6, -9.6, 1.1, 0.2, 1.8],
	["nature", "mango", -9.8, -12.2, 1.5, 0.4, 2.7],
	["nature", "krishnachura", 1.4, -13.6, 1.45, 2.4, 2.7],
	["nature", "mango", 15.6, -7.0, 1.5, 1.9, 2.7],
	["nature", "jackfruit", -15.6, -5.0, 1.4, 1.0, 2.4],
	["nature", "guava_tree", -4.8, -11.2, 1.25, 0.4, 1.6],
	["nature", "coconut", 5.0, -12.4, 1.2, 2.6, 1.5],
	["nature", "coconut_b", -13.0, -8.4, 1.2, 0.2, 1.5],
	["nature", "coconut", 13.4, -10.6, 1.25, 0.9, 1.5],
	["nature", "banana", 12.4, -7.0, 1.2, 1.2, 1.4],
	["nature", "banana", -12.8, -2.4, 1.15, 0.3, 1.4],
	["nature", "bamboo", -17.6, -9.4, 1.35, 0.5, 2.0],
	["nature", "bamboo", 18.0, -12.4, 1.35, 1.7, 2.0],
	["nature", "bush_hibiscus", -7.8, -9.4, 1.0, 1.2, 1.0],
	["nature", "bush_pink", -3.7, -9.4, 1.0, 0.7, 1.0],
	["nature", "bush_pink", 11.6, -2.6, 1.0, 0.7, 1.0],
	["nature", "bush_hibiscus", 3.9, -8.6, 0.9, 0.0, 1.0],
	["nature", "bush", 6.0, -11.8, 1.2, 0.2, 1.1],
	["nature", "bush", -12.4, 1.6, 1.2, 2.2, 1.1],
	["nature", "bush", 12.6, 2.6, 1.2, 1.1, 1.1],
	["nature", "taro", 5.3, -7.7, 1.0, 0.3, 0.6],
	["nature", "taro", -9.0, 4.4, 0.9, 1.3, 0.6],
	["nature", "fern", -8.0, -4.6, 1.1, 2.0, 0.5],
	["nature", "fern", 1.3, -7.6, 1.0, 0.6, 0.5],
	["nature", "fern", 9.2, 4.6, 1.1, 2.0, 0.5],
	["nature", "fern", 11.4, -6.0, 1.1, 0.4, 0.5],
	["nature", "rock_a", -7.7, -5.4, 0.8, 0.4, 0.5],
	["nature", "rock_b", 10.0, -5.6, 0.9, 1.4, 0.6],
]
## Trodden earth: [[x, z] ..., half width] and round yards [x, z, radius].
const PATHS := [
	[[[-1.2, 7.0], [-0.8, 2.0], [-1.2, -2.8], [-3.2, -4.4], [-5.7, -6.8], [-6.2, -10.4]], 0.75],
	[[[-1.0, -2.8], [1.8, -5.4], [4.6, -6.6], [7.4, -7.4]], 0.70],
	[[[-5.4, 0.8], [0.0, 0.6], [5.6, 1.0]], 0.75],
]
const YARDS := [
	[0.0, 1.2, 3.0],
	[-4.8, 0.5, 2.0],
	[4.9, 0.7, 2.0],
	[7.2, -6.8, 1.7],
]
## Creepers over the old bricks: [x, y, z, size, turn].
const VINES := [
	[-8.1, 4.45, -6.25, 1.05, 0.22], [-3.9, 2.95, -7.18, 0.9, 0.22], [-11.4, 2.55, -5.5, 1.0, 0.45], [-1.55, 2.35, -8.0, 0.95, -0.12],
]
const FOLK := [
	["visitor_child", Vector3(4.0, 0, -5.0), "stay", {"face": -25, "size": 1.15, "clips": ["look", "wave", "look", "talk"]}, true],
	["student_girl", Vector3(4.9, 0, -5.2), "stay", {"face": -45, "size": 1.15, "clips": ["talk", "look", "idle"]}, false],
	["farmer", Vector3(-6.4, 0.15, -10.6), "stay", {"face": 20, "size": 1.15, "clips": ["pluck", "look", "pluck"]}, true],
	["kid", Vector3(9.4, 0, -3.2), "roam", {"round": 0.7, "size": 1.2, "clips": ["jump", "eat"]}, true],
	["sparrow", Vector3(-10.9, 2.55, -5.9), "perch", {"size": 1.5, "spots": [Vector3(-10.9, 2.55, -5.9), Vector3(2.5, 2.15, -7.0), Vector3(-0.9, 2.35, -8.4)], "rest": [9.0, 18.0], "beat": 1.7, "pace": 4.5}, false],
]


static func build(into: Control) -> Node3D:
	var garden := new() as Node3D
	garden.name = "TreasureGarden"
	garden.set("stage", into)
	into.world.add_child(garden)
	garden.call("_fill")
	return garden


func _fill() -> void:
	view = [Vector3(0.0, 5.9, 12.7), Vector3(0.0, 0.95, -1.8), 45.0]
	view_in = [Vector3(-5.2, 1.7, -1.6), Vector3(-6.0, 1.9, -8.0), 46.0]
	doel_home = Vector3(6.3, 1.42, 4.3)
	doel_turn = -2.3
	fly_spots = [Vector3(-7.4, 1.4, -2.4), Vector3(8.6, 1.4, -2.0), Vector3(9.0, 1.0, 2.6), Vector3(-8.6, 1.0, 3.2)]
	morning()
	add_land(DIR + "T_Land.png")
	add_places(PLACES)
	for one: Array in VINES:
		(stage.call("add_nature", "vine", Vector3(one[0], one[1], one[2]), one[3], one[4]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_grass(96, Vector2(3.6, 6.6), Vector2(-11.5, -3.0), 10.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	add_folk(FOLK)
	for k in (1 if _low else 3):
		life.call("add", "butterfly", Vector3(-8.0, 1.0, 1.6), "flit", {"size": 0.95, "tint": [Color("FFD25A"), Color("8FD0FF"), Color("FF9FC4")][k],
			"flowers": [Vector3(-7.8, 0.9, -9.0), Vector3(-6.9, 0.8, 3.6), Vector3(7.0, 0.9, 3.0), Vector3(11.0, 1.1, -2.3), Vector3(3.8, 1.0, -8.2)]})
	life.call("ready_up")
	add_dragonflies(1 if _low else 2)
	add_effects()
