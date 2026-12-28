extends "res://scripts/learning/activities/place_stage.gd"
## TownRiver - the river of the town, seen from the landing: boats pass between the child and the town on the other bank.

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
	for one: Array in [["village", "town_far", 4.0, -62.0, 0.80, 0.0], ["village", "town_hills", 0.0, -96.0, 1.2, 0.0], ["village", "town_quay", 0.0, 11.4, 1.0, 0.0], ["village", "town_pot", -6.8, 7.2, 1.0, 0.0],
			["village", "town_blooms", 7.6, 8.4, 1.0, 0.0], ["village", "town_lamp", 5.6, 8.0, 1.0, 0.0], ["nature", "lily", -4.6, 5.0, 0.6, 0.0], ["nature", "lily", 5.0, 4.8, 0.6, 1.0]]:
		if open_water and one[1] in ["town_quay", "town_pot", "town_blooms", "town_lamp"]:
			continue
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], -0.45 if one[1] == "lily" else 0.0, one[3]), one[4], one[5], self) as Node3D
		if one[1] == "town_quay":
			node.rotation.y = PI
		if one[1] in ["town_far", "town_hills", "town_quay"]:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_clouds", 5, 26.0, -84.0)
	stage.call("look", Vector3(0.0, 5.0, 17.0), Vector3(0.0, 1.9, 0.0), 40.0)
	hero = stage.call("add_hero", Vector3(-5.0, 0.0, 8.2), 0.5, ["Idle"] as Array[String], 1.45)
	doel = stage.call("add_doel", Vector3(5.0, 0.0, 9.0), 2.9, PI)
	add_effects()
	stage.call("join_still", self)
