extends "res://scripts/learning/activities/place_stage.gd"
## QuietHall - three arches, slender columns, a rug, a low carved table, an oil lamp: a place of long ago for what is told
## of the queen of Saba (levels 1.14 and 1.15). It is nobody's portrait of her palace: no throne, and nobody is in it.
## Through the arches stands the same wide land as in the other true stories.

const TABLE := Vector3(0.0, 0.0, 0.9)
const TOP := 0.54


static func build(into: Control, gifts: bool = false) -> Node3D:
	var hall := new() as Node3D
	hall.set("stage", into)
	into.world.add_child(hall)
	hall.call("_fill", gifts)
	return hall


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill(gifts: bool) -> void:
	stage.call("set_mood", "morning")
	stage.sun.rotation_degrees = Vector3(-34.0, 152.0, 0.0)
	stage.sun.light_color = Color("FFE6B8")
	stage.call("add_ground", Color("D9BE86"))
	for x: float in [-11.0, 0.0, 11.0]:
		put("hall_arcade", Vector3(x, 0.0, -2.6), 1.0, 0.0, self)
	put("hall_rug", Vector3(0.0, 0.01, 0.9), 1.0, 0.0, self)
	put("book_rest", TABLE, 0.95, 0.0, self)
	for one: Array in [["hall_lamp", -2.5, -0.2, 1.05, 0.4], ["hall_lamp", 2.5, -0.2, 1.05, 2.7], ["gift_jar", -4.0, -1.7, 1.1, 0.0], ["gift_jar", 4.0, -1.7, 1.0, 1.0]]:
		put(one[0], Vector3(one[1], 0.0, one[2]), one[3], one[4], self)
		shade(get_child(get_child_count() - 1), 0.9)
	if gifts:
		for one: Array in [["gift_chest", -1.75, 1.7, 1.0, 0.35], ["gift_chest", 1.7, 1.2, 0.85, -0.45], ["gift_bundle", -0.75, 2.1, 0.95, 0.0], ["gift_bundle", 2.55, 1.9, 0.8, 1.0], ["gift_jar", 0.95, 2.1, 0.85, 0.4]]:
			put(one[0], Vector3(one[1], 0.0, one[2]), one[3], one[4], self)
			shade(get_child(get_child_count() - 1), 1.1)
	else:
		put("letter_roll", TABLE + Vector3(0.0, TOP, 0.05), 1.0, 0.2, self)
	for one: Array in [["blue_hill", -26.0, -80.0, 1.0], ["blue_hill", 8.0, -88.0, 1.2], ["blue_hill", 38.0, -78.0, 0.9]]:
		(stage.call("add_nature", one[0], Vector3(one[1], -1.0, one[2]), one[3], -PI * 0.5) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for one: Array in [["coconut", -3.9, -9.0, 1.2], ["coconut_b", 3.0, -11.0, 1.3], ["taal", 0.4, -15.0, 1.1], ["bush", -0.9, -7.6, 0.9], ["bush_hibiscus", 4.4, -7.2, 0.9], ["coconut", 8.4, -12.0, 1.1]]:
		stage.call("add_nature", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1] * 1.7)
	stage.call("add_clouds", 4, 13.0, -48.0)
	add_effects()
