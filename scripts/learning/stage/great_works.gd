extends "res://scripts/learning/activities/place_stage.gd"
## GreatWorks - a wide place of long ago where great things stand (level 1.19): halls of stone, some of them not finished, a
## basin like a pool with a small bowl beside it, copper cauldrons on their stones. Nobody is there. It is a picture of
## how large things can be, not of any real place.

const BASIN := Vector3(26.0, 0.0, 0.0)
const POTS := Vector3(48.0, 0.0, 0.0)


static func build(into: Control) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	stage.call("set_mood", "morning")
	stage.sun.rotation_degrees = Vector3(-38.0, -34.0, 0.0)
	stage.call("add_ground", Color("D9BE86"), Vector2(260, 160))
	# Halls: two rows one behind the other, the far one higher; beside them pillars that wait for theirs.
	for one: Array in [[-6.0, -7.0, 1.2, 0.0], [7.4, -7.0, 1.2, 0.0], [-1.0, -16.0, 1.9, 0.0], [20.0, -14.0, 1.6, 0.0], [38.0, -12.0, 1.5, 0.0], [54.0, -11.0, 1.4, 0.0]]:
		put("hall_arcade", Vector3(one[0], 0.0, one[1]), one[2], one[3], self)
	for one: Array in [[-7.0, 1.0, 1.5], [-4.2, -1.6, 1.2], [5.6, 0.4, 1.4], [8.6, -2.0, 1.7], [2.4, -3.2, 1.0], [16.4, -5.0, 1.5], [36.6, -5.6, 1.6], [59.0, -3.0, 1.6]]:
		var pillar := put("ruin_pillar", Vector3(one[0], 0.0, one[1]), one[2], one[0], self)
		tint(pillar, Color(1.10, 1.08, 1.02))
		shade(pillar, 2.0)
	for one: Array in [["bamboo_stack", -8.6, 3.0, 1.0], ["wood_stick", 3.6, 1.6, 0.7], ["wood_stick", 4.2, 2.3, 0.7], ["big_jar", 7.4, 2.8, 1.0], ["gift_jar", 8.8, 3.4, 1.3]]:
		put(one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1], self)
	# The basin, and a bowl as one has it at home.
	shade(put("great_basin", BASIN, 1.0, 0.0, self), 9.4)
	stage.call("add_water", BASIN + Vector3(0.0, 1.28, 0.0), Vector2(5.9, 5.9), true, Color("1B7F93"), Color("8FDCD6"), false)
	put("low_table", BASIN + Vector3(-3.9, 0.0, 4.0), 0.72, 0.1, self)
	put("tea_bowl", BASIN + Vector3(-3.9, 0.58, 4.0), 0.34, 0.5, self)
	# The cauldrons.
	for one: Array in [[0.0, 0.0, 1.0], [5.6, -2.6, 0.92], [-5.4, -3.0, 0.86]]:
		shade(put("great_cauldron", POTS + Vector3(one[0], 0.0, one[1]), one[2], one[0], self), 6.0)
	put("clay_pots", POTS + Vector3(-3.0, 0.0, 2.6), 0.8, 0.3, self)
	for one: Array in [["coconut", -11.0, -3.0, 1.2], ["taal", 13.4, -4.0, 1.2], ["coconut_b", 33.0, -4.4, 1.2], ["bush", -9.8, 0.6, 0.9], ["coconut", 63.0, -4.0, 1.2], ["grass_a", 22.0, 5.2, 1.0], ["grass_b", 44.6, 3.8, 1.0], ["bush", 30.8, 1.6, 0.9]]:
		stage.call("add_nature", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1] * 1.7, self)
	for k in 7:
		(stage.call("add_nature", "blue_hill", Vector3(-50.0 + 24.0 * k, -1.0, -84.0 - 6.0 * (k % 2)), 0.9 + 0.2 * (k % 3), -PI * 0.5, self) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_clouds", 6, 14.0, -56.0)
	add_effects()
