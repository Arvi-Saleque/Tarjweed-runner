extends "res://scripts/learning/activities/place_stage.gd"
## TownSpan - high in the great library, where a bridge of light is missing (2.20): the hall around, a landing to start from and one to reach.

var hero: Node3D


static func build(into: Control) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "morning")
	stage.env.ambient_light_color = Color(0.74, 0.74, 0.90)
	stage.env.ambient_light_energy = 0.75
	stage.sun.light_energy = 0.7
	put("town_hall_in", Vector3(0.0, -8.4, -6.0), 2.1)
	for x: float in [-2.9, 0.0, 2.9]:
		for z: float in [4.4, 1.8, -23.4, -26.0]:
			put("town_lightstep", Vector3(x, 0.0, z), 1.0)
	put("town_star_globe", Vector3(-3.0, 0.0, -26.4), 1.0)
	put("town_cupboard", Vector3(3.0, 0.0, -26.8), 1.0, -0.2)
	add_glow(Vector3(0.0, 1.8, -26.6), Vector2(9.0, 7.0), Color("FFE2A0"), false, null, 0.55)
	add_effects()
	stage.call("join_still", self)
	hero = stage.call("add_hero", Vector3(0.0, 0.0, 2.2), PI, ["Idle"] as Array[String], 1.5)
	doel = stage.call("add_doel", Vector3(1.5, 0.9, 1.6), 2.4, PI * 0.5)
	stage.call("play_anim", doel, ["Fly"] as Array[String])
