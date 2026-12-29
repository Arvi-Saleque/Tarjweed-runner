extends RefCounted
## GearsIsle - the fourth island of stage 3, as a quarter of TownArea ("gears"): the town of machines, where everything has stopped. What the child gives back: the gate opens (3.13), the
## giant wheel turns and the small tram runs (3.15), the great clock goes and with it the whole town (3.16). Models: tools/blender/village/gears.py. The town is made up.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DEEP := Color("0F7FA0")
const SHALLOW := Color("4FC8CC")
const EYE := [Vector3(0.6, 16.4, 27.6), Vector3(0.8, 3.5, -2.6), 45.0]
const GATE := Vector3(-11.6, 0.0, 3.0)
const SHOP := Vector3(-5.0, 0.0, -6.2)
const WALL := Vector3(14.6, 0.0, -4.2)
## The two axles in the wall of the giant wheel, and the third wheel that drives the tram.
const AXLE_BIG := Vector3(13.0, 3.1, -4.15)
const AXLE_MID := Vector3(16.95, 3.1, -4.15)
const BOX := Vector3(9.4, 0.0, -1.6)
const TOWER := Vector3(11.4, 1.2, -11.8)
const FACE := Vector3(11.4, 9.5, -10.15)
## The way of the tram (as in gears.py): from the giant wheel round over the canal, past the workshop, over the canal again to the tower.
const TRACK: Array[Vector2] = [Vector2(12.6, 2.2), Vector2(15.6, 3.6), Vector2(15.2, 6.8), Vector2(10.0, 8.0), Vector2(2.6, 8.0), Vector2(-3.0, 7.8), Vector2(-5.8, 5.4), Vector2(-4.2, 1.8), Vector2(-0.6, 0.2), Vector2(2.6, -0.6), Vector2(6.2, -2.6), Vector2(8.0, -5.4)]
## Where the tram stands while nothing moves it: at the turn, beside the giant wheel.
const REST := 0.115
const JETS: Array[Vector3] = [Vector3(7.4, 0.5, 1.6), Vector3(-10.4, 0.5, -2.6)]
## Small wheels on the edge of the workshop's roof: [place, size, turn].
const SMALL := [[Vector3(-3.66, 4.56, -3.5), 0.80, 0.0], [Vector3(-2.72, 4.56, -3.5), 0.80, 0.314], [Vector3(-1.78, 4.56, -3.5), 0.80, 0.0]]
const LAMPS: Array[Vector3] = [Vector3(-16.8, 0.0, 7.8), Vector3(-6.9, 0.0, 6.4), Vector3(-0.4, 0.0, -7.0), Vector3(5.4, 0.0, -4.6), Vector3(18.6, 0.0, 6.6), Vector3(8.4, 1.2, -8.0), Vector3(14.6, 1.2, -8.0)]
const WAY: Array = [Vector3(-11.6, 0.03, 8.6), Vector3(-11.6, 0.03, 4.0), Vector3(-10.6, 0.03, 0.0), Vector3(-7.0, 0.03, -1.8), Vector3(-3.0, 0.03, -2.2), Vector3(0.2, 0.03, -1.2), Vector3(2.6, 0.06, -0.6), Vector3(5.4, 0.03, 0.4), Vector3(9.0, 0.03, 0.6), Vector3(9.2, 0.03, -3.4), Vector3(10.0, 0.3, -6.2), Vector3(11.0, 1.24, -8.0)]
const THINGS := [
	["village", "gear_land", 0.0, 0.0, 1.0, 0.0],
	["village", "gear_gate", -11.6, 3.0, 1.0, 0.0],
	["village", "gear_shop", -5.0, -6.2, 1.0, 0.0],
	["village", "gear_wall", 14.6, -4.2, 1.0, 0.0],
	["village", "gear_box", 9.4, -1.6, 1.0, 0.0],
	["village", "gear_tower", 11.4, -11.8, 1.0, 0.0, 1.2],
	["village", "gear_arch", 2.6, 8.0, 1.0, 0.0], ["village", "gear_arch", 2.6, -0.9, 1.0, 0.36],
	["village", "town_fountain", 7.4, 1.6, 0.46, 0.0], ["village", "town_fountain", -10.4, -2.6, 0.46, 0.0],
	["village", "town_house_b", -14.6, -8.6, 0.92, 0.5], ["village", "town_house_a", -10.8, -12.0, 0.95, 0.2], ["village", "town_house_c", -2.4, -12.6, 0.95, -0.1], ["village", "town_house_b", 19.0, -12.4, 0.9, -0.5, 1.2],
	["village", "town_hills", 0.0, -66.0, 1.4, 0.0, -1.0], ["village", "wood_falls", -34.0, -30.0, 2.0, 0.5, -0.6], ["village", "wood_falls", -48.0, -22.0, 1.8, 0.8, -0.6],
	["village", "town_lamp", -16.8, 7.8, 1.0, 0.0], ["village", "town_lamp", -6.9, 6.4, 1.0, 0.0], ["village", "town_lamp", -0.4, -7.0, 1.0, 0.0], ["village", "town_lamp", 5.4, -4.6, 1.0, 0.0], ["village", "town_lamp", 18.6, 6.6, 1.0, 0.0], ["village", "town_lamp", 8.4, -8.0, 1.0, 0.0, 1.2], ["village", "town_lamp", 14.6, -8.0, 1.0, 0.0, 1.2],
	["village", "town_pot", -7.0, 3.9, 0.9, 0.0], ["village", "town_pot", -9.2, -3.2, 0.9, 1.0], ["village", "town_pot", -0.9, -3.4, 0.9, 2.0], ["village", "town_pot", 5.2, 7.0, 0.9, 0.0],
	["village", "town_cypress", -17.2, -3.4, 1.1, 0.0], ["village", "town_cypress", -16.6, -5.8, 1.3, 0.0], ["village", "town_cypress", -0.4, -9.4, 1.2, 0.0], ["village", "town_cypress", 5.4, -13.6, 1.2, 0.0, 1.2], ["village", "town_cypress", 19.2, -8.6, 1.2, 0.0, 1.2],
	["nature", "lily", 1.6, 5.6, 1.4, 0.0, -0.5], ["nature", "lily", 3.6, 3.2, 1.3, 1.0, -0.5], ["nature", "lily", 1.8, -4.6, 1.3, 2.0, -0.5],
	["nature", "coconut", -17.0, 4.0, 1.1, 0.0], ["nature", "coconut", 18.8, 3.0, 1.1, 2.0],
]
const SPOTS := [[Vector3(-11.4, 0, 6.6), 1.0], [Vector3(-4.6, 0, -1.8), 1.0], [Vector3(9.4, 0, 1.2), 1.0], [Vector3(11.4, 1.2, -8.0), 1.0]]
const FOLK := [
	["butterfly", Vector3(-7.0, 1.4, 7.0), "flit", {"size": 1.7, "flowers": [Vector3(-7.2, 1.0, 8.5), Vector3(-8.0, 1.0, 8.5), Vector3(-6.6, 1.0, 8.5)]}, false],
]
const NO_SHADOW := ["gear_land", "town_hills", "wood_falls"]


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-50.0, -36.0, 0.0)
	stage.sun.light_color = Color("FFF1CF")
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(230.0, 150.0), false, DEEP, SHALLOW, false) as MeshInstance3D).material_override
	place.own["lamps"] = []
	for one: Array in [[0.0, 0.0], [1.0, PI]]:      # the leaves of the gate, a small wheel on each
		var door := Node3D.new()
		door.position = GATE + Vector3(-1.88 if one[0] == 0.0 else 1.88, 0.0, 0.0)
		place.add_child(door)
		var leaf := place.put("gear_leaf", Vector3.ZERO, 1.0, 0.0, door) as Node3D
		if one[0] == 1.0:
			leaf.scale.x *= -1.0
		var cog := place.put("gear_small", Vector3(0.94 if one[0] == 0.0 else -0.94, 1.95, 0.2), 1.2, 0.0, door) as Node3D
		place.own["door%d" % int(one[0])] = door
		place.own["cog%d" % int(one[0])] = cog
	doors(place, 1.0 if _done(place, "gate", "s3_l13") else 0.0)
	for k in 4 if _done(place, "gate", "s3_l13") else 0:
		light(place, k)
	place.own["small"] = []
	for one: Array in SMALL:
		var cog := place.put("gear_small", one[0], one[1]) as Node3D
		cog.rotation.z = one[2]
		place.own["small"].append(cog)
	place.own["shop"] = _done(place, "shop", "s3_l14")
	place.own["open"] = _done(place, "gate", "s3_l13")
	place.own["big"] = place.put("gear_big", AXLE_BIG, 1.0)
	place.own["mid"] = place.put("gear_mid", AXLE_MID, 1.0)
	place.own["lever"] = place.put("gear_lever", BOX + Vector3(0.0, 0.95, 0.0), 1.0)
	(place.own["lever"] as Node3D).rotation.z = 0.6
	var runs := _done(place, "giant", "s3_l15")
	(place.own["mid"] as Node3D).visible = runs
	place.own["runs"] = runs
	var curve := Curve3D.new()
	for k in TRACK.size():
		var slope := (TRACK[mini(k + 1, TRACK.size() - 1)] - TRACK[maxi(k - 1, 0)]) * 0.18
		curve.add_point(Vector3(TRACK[k].x, 0.0, TRACK[k].y), -Vector3(slope.x, 0.0, slope.y), Vector3(slope.x, 0.0, slope.y))
	place.own["curve"] = curve
	place.own["tram"] = place.put("gear_tram", Vector3.ZERO, 1.0)
	tram(place, REST)
	for name_: String in ["gear_hand_h", "gear_hand_m"]:
		place.own[name_] = place.put(name_, FACE + Vector3(0.0, 0.0, 0.10 if name_ == "gear_hand_h" else 0.15), 1.0)
	clock(place, 1.12)
	place.own["glow"] = place.put("gear_glow", FACE + Vector3(0.0, 0.0, 0.03), 1.0)
	place.own["jets"] = []
	for at: Vector3 in JETS:
		place.own["jets"].append(place.put("gear_jet", at, 0.62))
	town(place, 5.0 if _done(place, "tower", "s3_l16") else 0.0)
	if place.state.has("dusk"):
		stage.call("set_mood", "evening")


## The two leaves of the gate: 0 shut .. 1 open; their wheels turn as they go.
static func doors(place: Node3D, f: float) -> void:
	(place.own["door0"] as Node3D).rotation.y = 1.45 * smoothstep(0.35, 1.0, f)
	(place.own["door1"] as Node3D).rotation.y = -1.45 * smoothstep(0.35, 1.0, f)
	(place.own["cog0"] as Node3D).rotation.z = TAU * f
	(place.own["cog1"] as Node3D).rotation.z = -TAU * f


## One of the four lights over the gate.
static func light(place: Node3D, k: int) -> void:
	place.own["lamps"].append(place.add_glow(GATE + Vector3([0.93, 0.31, -0.31, -0.93][k], 4.05, 0.62), Vector2(1.0, 1.0), Color("FFD24A"), false, null, 1.0))


static func unlight(place: Node3D) -> void:
	for one: Node in place.own["lamps"]:
		one.queue_free()
	place.own["lamps"].clear()


## The giant wheel turned by `a`; the one beside it has half as many teeth and goes the other way, twice as fast.
static func turn(place: Node3D, a: float) -> void:
	(place.own["big"] as Node3D).rotation.z = a
	(place.own["mid"] as Node3D).rotation.z = -a * 2.0 + PI / 10.0


## The tram (and who sits in it) on its rails, 0 by the giant wheel .. 1 at the tower.
static func tram(place: Node3D, f: float) -> void:
	var curve: Curve3D = place.own["curve"]
	var long := curve.get_baked_length()
	var way := curve.sample_baked(minf(long, long * f + 0.9)) - curve.sample_baked(maxf(0.0, long * f - 0.9))
	var car: Node3D = place.own["tram"]
	car.position = curve.sample_baked(long * f)
	car.rotation.y = atan2(-way.z, way.x)


## The hands of the clock, in hours.
static func clock(place: Node3D, hours: float) -> void:
	(place.own["gear_hand_h"] as Node3D).rotation.z = -TAU * hours / 12.0
	(place.own["gear_hand_m"] as Node3D).rotation.z = -TAU * hours


## How far the town has woken up: to 1 the hands go, to 2 the face glows, 3 the fountains, 4 the wheel and the tram, 5 the lamps of the streets.
static func town(place: Node3D, f: float) -> void:
	place.own["town"] = f
	var glow := place.own["glow"] as Node3D
	glow.visible = f > 1.0
	for jet: Node3D in place.own["jets"]:
		jet.visible = f > 2.0
		jet.scale = Vector3.ONE * 0.62 * maxf(0.05, clampf(f - 2.0, 0.0, 1.0))
	if f >= 4.0 and not place.own.has("streets"):
		place.own["streets"] = true
		for at in LAMPS:
			place.add_glow(at + Vector3(0.0, 2.7, 0.3), Vector2(2.6, 2.6), Color("FFC65A"), false, null, 0.9)


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("town"):
		return
	if bool(place.own["shop"]):               # (each drives the next: they go against each other)
		for k in 3:
			(place.own["small"][k] as Node3D).rotation.z = float(SMALL[k][2]) + t * 0.6 * (1.0 if k % 2 == 0 else -1.0)
	if bool(place.own["open"]) and not place.own.has("held"):
		for k in 2:
			(place.own["cog%d" % k] as Node3D).rotation.z = t * (0.4 if k == 0 else -0.4)
	if float(place.own["town"]) >= 1.0:
		clock(place, 1.12 + t * 0.02)
	if (bool(place.own["runs"]) or float(place.own["town"]) >= 4.0) and not place.own.has("held"):
		turn(place, t * 0.5)
		tram(place, lerpf(REST, 1.0, 0.5 - 0.5 * cos(t * 0.11)))


const GONE := [0.10, 0.36, 0.72, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
