extends "res://scripts/learning/activities/place_stage.gd"
## TownRiver - the river of the town, seen from the landing: boats pass between the child and the town on the other bank.

## The harbour on both banks: [model, x, z, size, turn, (height)].
const HARBOUR := [
	["town_house_c", -18.4, -6.0, 1.15, 1.35], ["town_house_a", -18.8, -14.4, 1.2, 1.3], ["town_house_c", -20.0, -23.0, 1.2, 1.2], ["town_house_b", -21.6, -31.6, 1.3, 1.1], ["town_arcade", -25.0, -44.0, 1.3, 1.0],
	["town_stall", -13.4, -9.4, 1.0, 1.35], ["town_vases", -12.6, -14.2, 0.9, 1.3], ["town_lamp", -12.0, -4.6, 1.1, 0.0], ["town_lamp", -12.4, -18.0, 1.1, 0.0], ["town_cypress", -15.4, -18.6, 1.2, 0.0], ["town_cypress", -17.0, -36.6, 1.4, 0.0],
	["town_house_a", 18.0, -5.4, 1.2, -1.35], ["town_house_c", 18.4, -14.0, 1.15, -1.3], ["town_house_b", 18.8, -22.0, 1.3, -1.3], ["town_house_c", 19.4, -31.0, 1.2, -1.2], ["town_gate", 17.6, -43.0, 1.0, -0.8],
	["town_ink_stall", 13.0, -10.0, 1.0, -1.35], ["town_blooms", 12.0, -14.6, 1.1, 0.0], ["town_lamp", 11.6, -5.0, 1.1, 0.0], ["town_lamp", 12.0, -19.0, 1.1, 0.0], ["town_cypress", 14.6, -26.0, 1.3, 0.0],
	["town_bridge", -2.6, -48.0, 1.9, 0.0, -3.2], ["lighthouse", -15.4, -30.0, 0.9, 0.6],
]
const PEOPLE := [
	["craftsman", Vector3(-11.9, 0, -8.0), "stay", {"face": 60, "size": 1.42, "clips": ["wave", "look", "idle"]}, true],
	["student_boy", Vector3(11.2, 0, -8.4), "stay", {"face": -50, "size": 1.42, "clips": ["look", "wave", "idle"]}, true],
	["visitor_woman", Vector3(-12.2, 0, -16.4), "stay", {"face": 40, "size": 1.42, "clips": ["look", "idle"]}, false],
	["visitor_man", Vector3(11.4, 0, -12.0), "route", {"path": [Vector3(11.4, 0, -12.0), Vector3(11.8, 0, -24.0)], "walk": "walk", "pause": [2.0, 5.0], "size": 1.42}, false],
]

var hero: Node3D
## Out on the water: no landing in front.
var open_water: bool = false


static func build(into: Control, on_water: bool = false) -> Node3D:
	var here := new() as Node3D
	here.set("open_water", on_water)
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	surface = -0.5
	stage.call("set_mood", "clear")
	stage.sun.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	stage.sun.light_color = Color("FFE9C2")
	stage.call("add_water", Vector3(0.0, -0.5, -12.0), Vector2(170.0, 70.0), false, Color("0E7F96"), Color("49C4C0"), false)
	for one: Array in [["village", "town_far", 2.0, -112.0, 1.25, 0.0], ["village", "town_hills", 0.0, -170.0, 2.0, 0.0], ["village", "town_banks", 0.0, 0.0, 1.4, 0.0], ["village", "town_quay", 0.0, 11.4, 1.0, 0.0], ["village", "town_pot", -6.8, 7.2, 1.0, 0.0],
			["village", "town_blooms", 7.6, 8.4, 1.0, 0.0], ["village", "town_lamp", 5.6, 8.0, 1.0, 0.0], ["nature", "lily", -4.6, 5.0, 0.6, 0.0], ["nature", "lily", 5.0, 4.8, 0.6, 1.0]]:
		if open_water and one[1] in ["town_quay", "town_pot", "town_blooms", "town_lamp"]:
			continue
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], -0.45 if one[1] == "lily" else (-0.05 if one[1] == "town_banks" else 0.0), one[3]), one[4], one[5], self) as Node3D
		if one[1] == "town_quay":
			node.rotation.y = PI
		if one[1] in ["town_far", "town_hills", "town_quay", "town_banks"]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for one: Array in HARBOUR:
		stage.call("add_village", one[0], Vector3(one[1], one[5] if one.size() > 5 else 0.0, one[2]), one[3], one[4], self)
	for one: Array in [[-7.4, -21.0, 1.1, 1.3], [7.6, -30.0, 1.2, 1.9], [-4.0, -58.0, 1.3, 0.5]]:
		stage.call("bob", stage.call("add_village", "town_boat", Vector3(one[0], -0.45, one[1]), one[2], one[3]), 0.06, 0.8, one[0])
	var crowd := Animals.new()
	crowd.set("painted_shadows", true)
	stage.world.add_child(crowd)
	for one: Array in PEOPLE:
		if one[4] or not _low:
			StageLife.add(crowd, one)
	StageLife.flock(crowd, Vector3(2.0, 17.0, -46.0), 5)
	stage.call("add_clouds", 5, 34.0, -130.0)
	stage.call("look", Vector3(0.0, 5.0, 17.0), Vector3(0.0, 1.9, 0.0), 40.0)
	hero = stage.call("add_hero", Vector3(-5.0, 0.0, 8.2), 0.5, ["Idle"] as Array[String], 1.45)
	doel = stage.call("add_doel", Vector3(5.0, 0.0, 9.0), 2.9, PI)
	add_effects()
	stage.call("join_still", self)
