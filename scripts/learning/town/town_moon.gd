extends "res://scripts/learning/activities/place_stage.gd"
## TownMoon - the learned man's model of the moon on his terrace (2.15): grey ground with craters in a round frame, and the little toy car that runs on it, Doel at the wheel.

const CRATERS := [[-4.6, -1.2, 1.5, 0.50], [3.9, 1.5, 1.2, 0.38], [5.4, -3.8, 1.7, 0.55], [-0.9, -5.4, 1.3, 0.42], [-6.8, 3.2, 1.1, 0.32], [7.8, 3.0, 0.9, 0.26], [-3.0, 5.6, 0.8, 0.22], [1.0, -1.6, 0.7, 0.20]]

var car: Node3D


static func build(into: Control) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


## The same as moon_ground in tools/blender/village/town_things.py.
func ground(x: float, z: float) -> float:
	var h := 0.16 * sin(0.62 * x + 1.0) * cos(0.5 * z) + 0.08 * sin(1.3 * x + 0.7 * z)
	for one: Array in CRATERS:
		var q := Vector2(x - float(one[0]), z - float(one[1])).length() / float(one[2])
		h += (float(one[3]) * (q * q - 1.0) if q < 1.0 else 0.0) + float(one[3]) * 0.5 * exp(-pow((q - 1.0) / 0.20, 2.0))
	return h


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.62, 0.66, 0.90)
	stage.env.ambient_light_energy = 1.1
	stage.sun.light_energy = 0.8
	put("town_moonfield", Vector3.ZERO)
	put("town_terrace", Vector3(0.0, -0.75, -4.0), 1.3)
	put("town_dome", Vector3(10.4, -0.75, -14.0), 1.2, -0.4)
	put("town_star_globe", Vector3(-10.2, -0.75, -12.4), 1.4, 0.2)
	put("town_astrolabe", Vector3(-3.6, -0.75, -14.0), 1.3)
	for at: Vector3 in [Vector3(-9.0, 0.42, -6.6), Vector3(9.0, 0.42, -6.6), Vector3(0.0, 0.42, -11.2)]:
		put("town_starlamp", at, 0.9)
		add_glow(at + Vector3(0.0, 0.7, 0.2), Vector2(3.4, 3.4), Color("FFC65A"), false, null, 0.7)
	add_stars(self)
	bright(put("crescent", Vector3(15.0, 11.0, -46.0), 3.4), 1.0)
	add_effects()
	stage.call("join_still", self)
	car = Node3D.new()
	add_child(car)
	put("town_rover", Vector3.ZERO, 1.05, PI, car)       # (its front looks to -z here)
	doel = stage.call("add_doel", Vector3(0.0, 0.88, 0.05), 1.5, PI * 0.5, car)
	stage.call("look", Vector3(0.0, 8.6, 14.6), Vector3(0.0, 0.0, -3.2), 40.0)
