extends RefCounted
## CaveIsle - inside the hill of the valley (3.11, 3.12), as a quarter of TownArea ("cave"): a high passage over still water with lanterns, walls with two arched ways each, and,
## beside it (x 40), the landing under the earth with the control wheel and the steps up to the daylight. It is quiet and warm there, never frightening.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const EYE := [Vector3(0.0, 2.7, 7.4), Vector3(0.0, 1.7, -4.0), 50.0]
## Where the walls with the two ways stand; and the landing.
const WALLS: Array[float] = [-3.6, -17.6, -31.6]
const LAND := Vector3(40.0, 0.0, 0.0)
const WHEEL_AT := Vector3(39.4, 0.05, -4.6)
const THINGS := [
	["village", "vale_tunnel", 0.0, 0.0, 1.0, 0.0], ["village", "vale_tunnel", 0.0, -31.6, 1.0, 0.0],
	["village", "vale_arches", 0.0, -3.6, 1.0, 0.0], ["village", "vale_arches", 0.0, -17.6, 1.0, 0.0], ["village", "vale_arches", 0.0, -31.6, 1.0, 0.0],
	["village", "vale_landing", 40.0, 0.0, 1.0, 0.0], ["village", "town_rowboat", 35.6, 1.9, 0.9, 0.5, -0.5],
]
const SPOTS := [[Vector3(-3.6, 0.05, 2.0), 1.0]]
const FOLK := []
const NO_SHADOW := ["vale_tunnel", "vale_landing", "vale_arches"]
const GONE := [0.0]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.call("set_mood", "evening")
	var env: Environment = stage.env
	env.ambient_light_color = Color(0.72, 0.78, 1.0)
	env.ambient_light_energy = 1.25
	stage.sun.light_color = Color("FFE2B0")
	stage.sun.light_energy = 0.55
	stage.sun.shadow_enabled = false
	place.sea = (stage.call("add_water", Vector3(10.0, WATER, -16.0), Vector2(90.0, 60.0), false, Color("0B4A74"), Color("2C8FB4"), false) as MeshInstance3D).material_override
	for k in 14:
		var side := 1.0 if k % 2 else -1.0
		var z := -2.0 - 7.0 * (k / 2)
		place.add_glow(Vector3(side * 4.4, 3.5, z + 0.3), Vector2(3.0, 3.0), Color("FFB84A"), false, null, 0.85)
		place.add_glow(Vector3(side * 4.2, WATER + 0.06, z + 0.8), Vector2(2.0, 0.8), Color("FFB84A"), false, null, 0.35)      # (it lies on the water)
	for wall in WALLS:
		place.add_glow(Vector3(0.0, 2.7, wall + 0.9), Vector2(2.4, 2.4), Color("FFC65A"), false, null, 0.8)
	for one: Vector3 in [Vector3(-3.6, 3.3, -5.9), Vector3(1.2, 3.3, -7.1)]:
		place.add_glow(LAND + one, Vector2(3.2, 3.2), Color("FFB84A"), false, null, 0.9)
	place.add_glow(LAND + Vector3(3.9, 4.6, -8.2), Vector2(6.4, 6.0), Color("DDF3FF"), false, null, 0.7)
	place.own["control"] = FallsIsle.control(place, WHEEL_AT, 3 if Journey.is_passed("s3_l12") and not place.state.has("spoke") else int(place.state.get("spoke", 0)))


static func live(_place: Node3D, _t: float) -> void:
	pass


static func dots(_place: Node3D, _gone: float) -> void:
	pass
