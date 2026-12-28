extends RefCounted
## ClockIsle - inside the clock tower of the town of machines (3.16), as a quarter of TownArea ("clock"): a round hall with turquoise windows, great wheels, a pendulum, the control desk
## with its four golden rings and a lever; and, beside it (x 40), the balcony high over the evening sea with the small golden compartment.

const Journey = preload("res://scripts/learning/journey.gd")
const EYE := [Vector3(0.0, 4.0, 9.4), Vector3(0.0, 3.0, -2.0), 48.0]
const DESK := Vector3(0.0, 0.0, 1.0)
const RINGS: Array[float] = [1.35, 0.45, -0.45, -1.35]        # from the right, as one reads
## The wheels of the works: [model, where, size, how it turns against the first].
const COGS := [["gear_big", Vector3(-1.5, 5.0, -4.4), 0.86, 1.0], ["gear_mid", Vector3(1.75, 5.0, -4.4), 0.86, -2.0], ["gear_big", Vector3(4.4, 3.4, -4.0), 0.62, 1.38], ["gear_mid", Vector3(-4.7, 3.7, -4.2), 0.80, -2.15], ["gear_small", Vector3(-5.4, 5.6, -3.7), 1.2, 4.6]]
const BALCONY := Vector3(40.0, 0.0, 0.0)
const THINGS := [
	["village", "gear_hall", 0.0, 0.0, 1.0, 0.0], ["village", "gear_desk", 0.0, 1.0, 1.0, 0.0],
	["village", "gear_niche", 42.2, -1.6, 1.0, -0.5], ["village", "gear_arch", 40.0, 1.2, 1.6, 0.0], ["village", "gear_arch", 40.0, -1.4, 1.6, 0.0],
]
const SPOTS := [[Vector3(-3.0, 0, 2.6), 1.0]]
const FOLK := []
const NO_SHADOW := ["gear_hall", "gear_arch"]
const GONE := [0.0]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = -14.0
	var env: Environment = stage.env
	stage.call("set_mood", "evening" if place.state.has("dusk") else "day")
	env.ambient_light_color = Color(1.0, 0.92, 0.82)
	env.ambient_light_energy = 1.0
	place.sea = (stage.call("add_water", Vector3(40.0, -14.0, -60.0), Vector2(400.0, 240.0), false, Color("2B5C8A"), Color("C98A8E"), false) as MeshInstance3D).material_override
	place.own["cogs"] = []
	for one: Array in COGS:
		place.own["cogs"].append([place.put(one[0], one[1], one[2]), one[3]])
	place.own["swing"] = place.put("gear_swing", Vector3(0.3, 7.4, -3.2), 1.0)
	place.own["rings"] = []
	for x in RINGS:
		place.own["rings"].append(place.put("gear_ring", DESK + Vector3(x, 1.22, 0.0), 1.2))
	place.own["lever"] = place.put("gear_lever", DESK + Vector3(1.98, 1.12, 0.2), 0.8)
	(place.own["lever"] as Node3D).rotation.z = 0.6
	works(place, 1.0 if Journey.is_passed("s3_l16") and not place.state.has("still") else 0.0)
	for one: Array in [[-3.6, 5.6, -1.4], [3.6, 5.6, -1.4]]:
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(3.0, 3.0), Color("FFC65A"), false, null, 0.8)
	# the balcony: islands far out in the evening sea, the light in the compartment
	var hinge := Node3D.new()
	hinge.position = BALCONY + Vector3(2.2, 0.0, -1.6)
	hinge.rotation.y = -0.5
	place.add_child(hinge)
	var door := Node3D.new()
	door.position = Vector3(-0.55, 1.05, 0.10)
	hinge.add_child(door)
	place.put("gear_door", Vector3.ZERO, 1.0, 0.0, door)
	place.own["door"] = door
	for one: Array in [["isle_misty", Vector3(8.0, -15.0, -90.0), 1.6, 0.1], ["town_hills", Vector3(40.0, -16.0, -150.0), 1.6, 0.0], ["isle_misty", Vector3(78.0, -15.0, -110.0), 1.8, -0.3]]:
		place.put(one[0], one[1], one[2], one[3])


## The works: 0 still .. 1 at full pace (they take time to get going).
static func works(place: Node3D, f: float) -> void:
	place.own["pace"] = f


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("pace"):
		return
	var pace: float = place.own["pace"]
	var last := float(place.own.get("last", t))
	place.own["last"] = t
	place.own["angle"] = float(place.own.get("angle", 0.0)) + (t - last) * pace * 0.6
	for one: Array in place.own["cogs"]:
		(one[0] as Node3D).rotation.z = float(place.own["angle"]) * float(one[1])
	(place.own["swing"] as Node3D).rotation.z = 0.24 * pace * sin(t * 1.9)


static func dots(_place: Node3D, _gone: float) -> void:
	pass
