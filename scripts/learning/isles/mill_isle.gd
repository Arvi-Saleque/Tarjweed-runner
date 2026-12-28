extends RefCounted
## MillIsle - inside the wind mill of the island of sails (3.20), as a quarter of TownArea ("mill"): a round room with windows on the sea, great wooden wheels, a panel with four coloured
## ropes, and on the bench the child's own small boat.

const Journey = preload("res://scripts/learning/journey.gd")
const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const EYE := [Vector3(0.0, 3.4, 8.4), Vector3(0.0, 2.2, -1.6), 48.0]
const PANEL := Vector3(0.0, 0.0, -1.0)
const ROPES: Array[float] = [1.05, 0.35, -0.35, -1.05]      # from the right, as one reads
const HUES: Array[Color] = [Color("9A5BD6"), Color("F4C231"), Color("EC4F7D"), Color("22A9C9")]
const COGS := [["gear_big", Vector3(-3.4, 4.0, -2.2), 0.62, 1.0], ["gear_mid", Vector3(-1.2, 4.6, -2.6), 0.70, -2.0], ["gear_big", Vector3(3.2, 4.4, -3.0), 0.46, -1.4]]
## The mill from outside stands here, far from the room, for a short look at its arms.
const OUT := Vector3(80.0, 0.0, -10.0)
const THINGS := [["village", "sail_mill", 80.0, -10.0, 1.0, 0.0], ["nature", "coconut", 75.0, -11.0, 1.3, 0.0], ["nature", "coconut_b", 85.6, -9.0, 1.3, 1.0], ["nature", "bush_hibiscus", 77.2, -7.0, 1.2, 2.0], ["nature", "bush_hibiscus", 83.4, -7.4, 1.2, 3.0], ["village", "town_hills", 80.0, -90.0, 1.4, 0.0, -14.0], ["village", "sail_room", 0.0, 0.0, 1.0, 0.0], ["village", "sail_panel", 0.0, -1.0, 1.0, 0.0]]
const SPOTS := [[Vector3(-2.8, 0, 2.0), 1.0]]
const FOLK := []
const NO_SHADOW := ["sail_room"]
const GONE := [0.0]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = -14.0
	place.sea = (stage.call("add_water", Vector3(80.0, -2.0, -40.0), Vector2(300.0, 200.0), false, Color("1488B4"), Color("5FD8D2"), false) as MeshInstance3D).material_override
	var env: Environment = stage.env
	env.ambient_light_color = Color(1.0, 0.93, 0.82)
	env.ambient_light_energy = 1.05
	place.own["cogs"] = []
	for one: Array in COGS:
		place.own["cogs"].append([place.put(one[0], one[1], one[2]), one[3]])
	place.own["ropes"] = []
	for k in 4:
		var rope := place.put("sail_pull", PANEL + Vector3(ROPES[k], 1.02, 0.42), 1.0) as MeshInstance3D
		rope.material_override = stage.call("plain", HUES[k])
		place.own["ropes"].append(rope)
	place.own["toy"] = SailsIsle.toy(place, true, Vector3(3.3, 0.98, -1.5), 0.85)
	(place.own["toy"] as Node3D).rotation.y = -0.4
	SailsIsle.arms(place, OUT + Vector3(0.0, 7.3, 2.12), 0.0)
	for one: Array in [[-2.0, 4.7, 0.2], [2.4, 4.7, 0.2]]:
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(2.6, 2.6), Color("FFC65A"), false, null, 0.8)
	works(place, 1.0 if Journey.is_passed("s3_l20") and not place.state.has("still") else 0.0)


static func works(place: Node3D, f: float) -> void:
	place.own["pace"] = f


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("pace"):
		return
	var last := float(place.own.get("last", t))
	place.own["last"] = t
	place.own["angle"] = float(place.own.get("angle", 0.0)) + (t - last) * float(place.own["pace"]) * 0.7
	for one: Array in place.own["cogs"]:
		(one[0] as Node3D).rotation.z = float(place.own["angle"]) * float(one[1])


static func dots(_place: Node3D, _gone: float) -> void:
	pass
