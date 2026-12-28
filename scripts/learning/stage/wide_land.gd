extends "res://scripts/learning/activities/place_stage.gd"
## WideLand - the wide earth the wind goes over (level 1.18): palms, stony hills, sand, a green valley with a stream and
## the sea, each in its own corner, so that the eye can go from one to the next. Nobody is in it, nothing flies on the
## wind but leaves and sand: no way that was really gone is claimed.

const PALMS := Vector3(0.0, 0.0, 0.0)
const HILLS := Vector3(-60.0, 0.0, 50.0)     # (looked at the other way: the far woods stand at -z)
const SEA := Vector3(70.0, 0.0, -10.0)
const VALLEY := Vector3(20.0, 0.0, -90.0)

var wind: float = 1.0
var _blow: float = 0.0


static func build(into: Control) -> Node3D:
	var land := new() as Node3D
	land.set("stage", into)
	into.world.add_child(land)
	land.call("_fill")
	return land


func ground(_x: float, _z: float) -> float:
	return 0.0


func _far(kind: String, at: Vector3, size: float, turn: float = 0.0) -> void:
	(stage.call("add_nature", kind, at, size, turn, self) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _fill() -> void:
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("D9BE86"), Vector2(400, 400))
	# Palms close by.
	for one: Array in [["coconut", -3.4, -2.0, 1.2], ["coconut_b", -1.2, -5.0, 1.3], ["taal", 3.8, -4.4, 1.2], ["coconut", 5.6, -1.2, 1.1], ["bush", -4.6, -0.6, 0.9], ["bush_hibiscus", 2.2, -1.2, 0.8], ["grass_a", 0.6, 0.6, 1.0], ["grass_b", -1.8, 0.9, 1.0], ["rock_b", 1.4, -2.6, 0.8]]:
		stage.call("add_nature", one[0], PALMS + Vector3(one[1], 0.0, one[2]), one[3], one[1] * 1.7, self)
	# Stony hills to fly over.
	for k in (12 if _low else 20):
		var side := 1.0 if k % 2 == 0 else -1.0
		_far(["rock_a", "rock_c", "rock_b"][k % 3], HILLS + Vector3(side * (8.0 + 9.0 * absf(sin(k * 1.3))), -1.6, 5.0 * k), 9.0 + 5.0 * absf(sin(k * 2.1)), k * 1.9)
	for k in 7:
		_far("blue_hill", HILLS + Vector3(-66.0 + 22.0 * k, -2.0, 128.0 + 8.0 * (k % 2)), 0.9 + 0.2 * (k % 3), PI * 0.5)
	for k in 6:
		_far("blue_hill", Vector3(-90.0 + 34.0 * k, -2.0, -150.0 + 9.0 * (k % 2)), 1.0 + 0.2 * (k % 3), -PI * 0.5)
	# The sea and its shore.
	stage.call("add_water", SEA + Vector3(24.0, 0.05, 0.0), Vector2(60, 90), false, Color("0F6C93"), Color("6FD0D6"), true)
	for one: Array in [[-7.4, 6.0, 1.2], [-8.6, -3.0, 1.0], [-7.8, -12.0, 1.3]]:
		_far("coconut", SEA + Vector3(one[0], 0.0, one[1]), one[2], one[1])
	for one: Array in [[-4.6, 9.0, 1.6], [-4.2, -7.6, 1.3], [-4.9, 1.4, 1.0]]:
		_far("rock_a", SEA + Vector3(one[0], -0.1, one[1]), one[2], one[1])
	# The green valley at the end of the day.
	stage.call("add_ground", Color("7FB04A"), Vector2(90, 60), 0.02).position = VALLEY + Vector3(0.0, 0.03, 0.0)
	stage.call("add_water", VALLEY + Vector3(3.0, 0.08, 4.0), Vector2(7.0, 22.0), true)
	for k in (18 if _low else 30):
		var p := VALLEY + Vector3(24.0 * sin(k * 1.7), 0.0, 14.0 * cos(k * 2.9) - 6.0)
		if absf(p.x - VALLEY.x - 3.0) < 6.0 and p.z > VALLEY.z - 9.0:
			continue
		_far(["coconut", "tree_round", "taal", "bush", "coconut_b"][k % 5], p, 1.1 + 0.3 * (k % 3), k)
	for k in 5:
		_far("forest_hill", VALLEY + Vector3(-40.0 + 20.0 * k, -2.0, -30.0 - 5.0 * (k % 2)), 0.6 + 0.1 * (k % 3))
	stage.call("add_clouds", 7, 14.0, -70.0)
	add_effects()


## The low, warm sun of the evening.
func evening() -> void:
	stage.sun.light_color = Color("FFC27A")
	stage.sun.light_energy = 1.5
	stage.get("_sky_material").sky_horizon_color = Color("FFC58A")
	stage.get("_sky_material").sky_top_color = Color("7A8FC8")
	stage.env.fog_light_color = Color(0.98, 0.80, 0.62)


func _process(delta: float) -> void:
	super._process(delta)
	_blow -= delta
	if _blow > 0.0 or wind <= 0.0 or not stage.visible:
		return
	_blow = 0.07
	var eye: Camera3D = stage.camera
	var ahead := -eye.global_basis.z
	var side := eye.global_basis.x
	var at := eye.global_position + ahead * randf_range(5.0, 12.0) - side * randf_range(1.0, 7.0)
	at.y = randf_range(0.2, maxf(0.8, eye.global_position.y))
	puff(at, side * randf_range(5.0, 8.0) + Vector3(0.0, 0.2, 0.0), 0.35, 1.3, Color(0.93, 0.84, 0.66, 0.34) if at.y < 1.4 else Color(1.0, 1.0, 1.0, 0.24))
