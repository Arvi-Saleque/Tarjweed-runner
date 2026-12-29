extends RefCounted
## SailsIsle - the fifth island of stage 3, as a quarter of TownArea ("sails"): a coast full of wind. Everything that hangs in the air answers the same wind (WIND). What the child gives
## back: the brass dial on the dock (3.17), its own small boat with the sail it chose (3.18), the hanging bridge made tight (3.19), the wind mill, whose cloth bears the pattern of that
## sail (3.20). Models: tools/blender/village/sails.py. The island is made up; the mill is nobody's invention here.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DEEP := Color("1488B4")
const SHALLOW := Color("5FD8D2")
const EYE := [Vector3(1.4, 16.2, 27.0), Vector3(1.4, 3.3, -3.0), 45.0]
const DOCK := Vector3(-12.4, 0.0, 5.4)
const DIAL := Vector3(-9.9, 0.0, 5.3)
const SHOP := Vector3(-4.6, 0.0, -0.9)
const BRIDGE := Vector3(0.8, 3.5, -7.6)
const FRAME := Vector3(-0.7, 3.42, -7.6)
const MILL := Vector3(15.2, 3.42, -9.8)
const HUB := Vector3(15.2, 10.72, -7.68)
## Which way the wind blows (0: to the right).
const WIND := 0.0
const FLAGS := [[Vector3(-14.8, 4.4, 5.6), Color("8E5BD0")], [Vector3(-8.6, 7.0, -11.0), Color("F2B32E")], [Vector3(-2.6, 7.9, -8.8), Color("E2483F")], [Vector3(11.4, 7.0, -5.8), Color("2F9FD8")], [Vector3(12.8, 4.0, 5.2), Color("3FA66A")]]
const DESIGNS: Array[String] = ["sun", "waves", "stripes"]
const DESIGN_KEY := "stage3_sail"
## The way of the small boat of 3.18: from the shore by the shop into the inlet, to the foot of the bridge.
const COURSE: Array[Vector3] = [Vector3(1.0, -0.5, 7.4), Vector3(4.0, -0.5, 8.2), Vector3(6.2, -0.5, 6.0), Vector3(5.6, -0.5, 2.0), Vector3(5.6, -0.5, -2.0), Vector3(3.9, -0.5, -4.4)]
const WAY: Array = [Vector3(-12.4, 0.40, 10.4), Vector3(-12.4, 0.03, 5.4), Vector3(-8.6, 0.03, 4.4), Vector3(-4.6, 0.03, 4.0), Vector3(-1.4, 0.03, 3.4), Vector3(-0.4, 0.03, 0.8), Vector3(-0.4, 0.2, -0.8), Vector3(-0.5, 3.5, -5.0), Vector3(-0.6, 3.5, -7.6), Vector3(2.6, 2.95, -7.6), Vector3(5.8, 2.65, -7.6), Vector3(9.0, 3.0, -7.6), Vector3(10.8, 3.5, -7.6), Vector3(13.4, 3.5, -7.2)]
const THINGS := [
	["village", "sail_land", 0.0, 0.0, 1.0, 0.0],
	["village", "isle_jetty", -12.4, 5.4, 1.0, 0.0],
	["village", "sail_dial", -9.9, 5.3, 1.0, 0.0],
	["village", "sail_shop", -4.6, -0.9, 1.0, 0.0], ["village", "sail_bench", -4.9, -1.2, 1.0, 0.0, 0.25],
	["village", "sail_steps", -0.4, -0.9, 1.0, 0.0],
	["village", "sail_frame", -0.7, -7.6, 1.0, 1.57, 3.42],
	["village", "sail_mill", 15.2, -9.8, 1.0, 0.0, 3.42],
	["village", "wood_hang", 0.8, -7.6, 1.0, 0.0, 3.5],
	["village", "gear_tower", -58.0, -52.0, 1.3, 0.5, 0.0], ["village", "gear_shop", -70.0, -46.0, 1.8, 0.5, 0.0], ["village", "gear_gate", -49.0, -48.0, 1.7, 0.4, 0.0],
	["village", "wood_falls", 13.0, -20.0, 1.0, -0.2, 0.0], ["village", "town_hills", 30.0, -72.0, 1.5, -0.2, -1.0],
	["nature", "coconut", -16.4, 3.6, 1.35, 0.0], ["nature", "coconut", -10.8, 1.0, 1.4, 1.0], ["nature", "coconut_b", -9.6, -6.6, 1.35, 2.0, 3.4], ["nature", "coconut", -7.4, -12.2, 1.4, 3.0, 3.4], ["nature", "coconut_b", 19.0, 2.4, 1.4, 4.0], ["nature", "coconut", 12.6, 3.4, 1.35, 5.0], ["nature", "coconut", 19.4, -7.0, 1.3, 0.5, 3.4], ["nature", "coconut_b", 10.6, -12.4, 1.3, 1.5, 3.4], ["nature", "coconut", -13.4, -10.0, 1.4, 2.5, 3.4],
	["nature", "bush_hibiscus", -14.6, 2.0, 1.4, 0.0], ["nature", "bush_hibiscus", -7.0, 3.0, 0.9, 1.0], ["nature", "bush_hibiscus", -3.6, -6.4, 1.2, 2.0, 3.4], ["nature", "bush_hibiscus", 17.0, -5.8, 1.2, 3.0, 3.4], ["nature", "bush_hibiscus", 12.2, -5.6, 1.1, 4.0, 3.4], ["nature", "bush_hibiscus", 15.0, 4.6, 1.3, 5.0], ["nature", "bush_hibiscus", -8.6, -9.4, 1.3, 0.5, 3.4], ["nature", "bush_hibiscus", 11.0, 1.0, 1.2, 1.5],
	["nature", "bush", -16.6, -1.0, 1.6, 0.0], ["nature", "bush", 17.6, -1.6, 1.6, 1.0], ["nature", "bush", -11.6, -7.0, 1.4, 2.0, 3.4], ["nature", "bush", 19.8, -11.0, 1.4, 3.0, 3.4], ["nature", "bush", -1.6, -11.8, 1.5, 4.0, 3.4],
	["nature", "fern", -9.0, 2.0, 1.4, 0.0], ["nature", "fern", 1.0, 3.0, 1.2, 1.0], ["nature", "fern", 10.4, -3.0, 1.5, 2.0], ["nature", "fern", 14.0, 0.6, 1.5, 3.0], ["nature", "fern", -6.4, -5.8, 1.3, 4.0, 3.4], ["nature", "fern", 13.0, -13.0, 1.4, 5.0, 3.4],
]
const SPOTS := [[Vector3(-11.2, 0, 4.4), 1.0], [Vector3(-4.6, 0, 3.4), 1.0], [Vector3(-0.8, 3.45, -5.6), 1.0], [Vector3(12.6, 3.45, -6.6), 1.0]]
const FOLK := [
	["butterfly", Vector3(-7.0, 1.2, 3.0), "flit", {"size": 1.6, "flowers": [Vector3(-7.0, 0.9, 3.0), Vector3(-14.6, 1.2, 2.0), Vector3(-3.6, 4.4, -6.4)]}, false],
	["egret", Vector3(18, 13.0, -12), "soar", {"path": [Vector3(18.0, 13.0, -12.0), Vector3(13.3, 13.0, -6.3), Vector3(2.0, 13.0, -4.0), Vector3(-9.3, 13.0, -6.3), Vector3(-14.0, 13.0, -12.0), Vector3(-9.3, 13.0, -17.7), Vector3(2.0, 13.0, -20.0), Vector3(13.3, 13.0, -17.7)], "along": 20.0, "pace": 3.4, "size": 1.5, "aside": Vector3(0.0, 0.2, -0.0)}, false],
	["egret", Vector3(18, 13.0, -12), "soar", {"path": [Vector3(18.0, 13.0, -12.0), Vector3(13.3, 13.0, -6.3), Vector3(2.0, 13.0, -4.0), Vector3(-9.3, 13.0, -6.3), Vector3(-14.0, 13.0, -12.0), Vector3(-9.3, 13.0, -17.7), Vector3(2.0, 13.0, -20.0), Vector3(13.3, 13.0, -17.7)], "along": 22.0, "pace": 3.4, "size": 1.5, "aside": Vector3(1.6, 0.2, -1.2)}, false],
]
const NO_SHADOW := ["sail_shop", "sail_land", "town_hills", "gear_tower", "gear_shop", "gear_gate", "wood_falls"]


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


## The pattern the child has chosen for its sail (the sun, until it has chosen).
static func design() -> String:
	var kept := str(SaveManager.get_setting(DESIGN_KEY, DESIGNS[0]))
	return kept if DESIGNS.has(kept) else DESIGNS[0]


static func choose(kind: String) -> void:
	SaveManager.set_setting(DESIGN_KEY, kind)
	SaveManager.save_now()


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
	stage.sun.light_color = Color("FFF2D0")
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(240.0, 160.0), false, DEEP, SHALLOW, false) as MeshInstance3D).material_override
	for k in 6:
		place.put("isle_plank", DOCK + Vector3(0.0, 0.225, 2.76 + 0.766 * k), 1.0)
	if not place.state.has("arrive"):
		stage.call("bob", place.put("town_rowboat", Vector3(-9.6, -0.42, 11.6), 0.95, 1.4), 0.05, 0.9)
	# what the wind moves
	place.own["flags"] = []
	for one: Array in FLAGS:
		pole(place, (one[0] as Vector3) - Vector3(0.0, 1.5, 0.0), 3.6)
		var flag := place.put("sail_flag", one[0], 1.0) as MeshInstance3D
		flag.material_override = stage.call("plain", one[1])
		place.own["flags"].append(flag)
	place.own["sock"] = place.put("sail_sock", DIAL + Vector3(0.0, 3.45, -0.06), 1.0)
	place.own["flags"].append(place.own["sock"])
	place.own["arrow"] = place.put("sail_arrow", DIAL + Vector3(0.0, 1.7, 0.16), 1.15)
	place.own["dial"] = _done(place, "dial", "s3_l17")
	(place.own["arrow"] as Node3D).rotation.z = 0.0 if place.own["dial"] else 2.36
	# the ribbons from the dock to the shop (3.17)
	place.own["ribbons"] = []
	for k in 6 if place.own["dial"] else 0:
		ribbon(place, k)
	# the child's own boat (3.18): on the bench without a sail, or afloat by the bridge
	place.own["toy"] = toy(place, _done(place, "toy", "s3_l18"), Vector3(-4.7, 1.29, -1.15) if not _done(place, "toy", "s3_l18") else COURSE[-1])
	# the bridge: its middle, and how much it swings (3.19)
	place.own["deck"] = place.put("wood_deck", BRIDGE, 1.0)
	place.own["tight"] = 1.0 if _done(place, "tight", "s3_l19") else 0.0
	place.own["drum"] = place.put("isle_crank", FRAME + Vector3(-0.1, 0.95, -2.25), 0.66, 1.57)
	place.own["lamps"] = []
	for k in 4:
		place.put("sail_lamp", FRAME + Vector3(0.0, 3.05, [1.05, 0.35, -0.35, -1.05][k]), 0.8)
		if place.own["tight"] == 1.0:
			lantern(place, k)
	# the mill (3.20)
	arms(place, HUB, 1.0 if _done(place, "mill", "s3_l20") else 0.0)
	for k in int(place.state.get("arms", 0)):
		spread(place, k, 1.0)
	place.own["pace"] = 1.0 if _done(place, "mill", "s3_l20") else 0.0
	for one: Array in [[-24.0, -16.0, 0.9], [34.0, -26.0, 1.2]]:
		stage.call("bob", place.put("town_boat", Vector3(one[0], -0.5, one[1]), one[2], 0.3), 0.06, 0.8, one[0])


## The child's own small boat, with the sail it chose or none; it is moved as one.
static func toy(place: Node3D, sail: bool, at: Vector3, size: float = 1.0, parent: Node3D = null) -> Node3D:
	var boat := Node3D.new()
	boat.position = at
	boat.scale = Vector3.ONE * size
	(parent if parent else place).add_child(boat)
	place.put("sail_toy", Vector3.ZERO, 1.0, 0.0, boat)
	if sail:
		place.put("sail_jib_" + design(), Vector3.ZERO, 1.0, 0.0, boat)
	return boat


static func pole(place: Node3D, middle: Vector3, tall: float) -> void:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.05
	mesh.bottom_radius = 0.065
	mesh.height = tall
	mesh.radial_segments = 7
	mesh.rings = 0
	node.mesh = mesh
	node.material_override = place.stage.call("plain", Color("9A6A3E"))
	node.position = middle
	place.add_child(node)


## Ribbon k on the way from the dock to the shop.
static func ribbon(place: Node3D, k: int) -> void:
	var at := Vector3(-8.7 + 0.85 * k, 0.0, 5.7 - 0.16 * k)
	pole(place, at + Vector3(0.0, 0.7, 0.0), 1.5)
	var flag := place.put("sail_flag", at + Vector3(0.0, 1.35, 0.0), 0.62) as MeshInstance3D
	flag.material_override = place.stage.call("plain", [Color("E2483F"), Color("F2B32E"), Color("3FA66A"), Color("2F9FD8"), Color("8E5BD0"), Color("F07FB0")][k % 6])
	place.own["flags"].append(flag)
	place.own["ribbons"].append(flag)


## Pale streaks that fly where the wind blows, round `middle`: one draw. The same wind turns the flags, the arrow of the dial and the small boat.
const STREAKS := 12


static func breeze(place: Node3D, middle: Vector3, strong: float = 0.5) -> void:
	if not place.own.has("streaks"):
		var row := MultiMeshInstance3D.new()
		row.multimesh = MultiMesh.new()
		row.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		var card := QuadMesh.new()
		card.size = Vector2(1.5, 0.045)
		row.multimesh.mesh = card
		row.multimesh.instance_count = STREAKS
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.cull_mode = BaseMaterial3D.CULL_DISABLED
		row.material_override = paint
		row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		row.custom_aabb = AABB(Vector3(-40, -4, -40), Vector3(80, 24, 80))
		place.add_child(row)
		place.own["streaks"] = row
	place.own["breeze_at"] = middle
	((place.own["streaks"] as MultiMeshInstance3D).material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1, strong)


static func _blow_streaks(place: Node3D, t: float) -> void:
	if not place.own.has("streaks"):
		return
	var middle: Vector3 = place.own["breeze_at"]
	var way := 1.0 if cos(float(place.own.get("wind", WIND))) >= 0.0 else -1.0
	for k in STREAKS:
		var f := fposmod(t * (0.20 + 0.03 * (k % 3)) + k * 0.37, 1.0)
		var at := middle + Vector3((f - 0.5) * 15.0 * way, -1.4 + 4.2 * fposmod(k * 0.618, 1.0) + 0.18 * sin(f * 9.0 + k), -2.2 + 3.6 * fposmod(k * 0.414, 1.0))
		(place.own["streaks"] as MultiMeshInstance3D).multimesh.set_instance_transform(k, Transform3D(Basis(Vector3.BACK, 0.10 * sin(f * 9.0 + k)).scaled(Vector3(sin(PI * f) + 0.01, 1.0, 1.0)), at))


static func lantern(place: Node3D, k: int) -> void:
	place.own["lamps"].append(place.add_glow(FRAME + Vector3(0.25, 2.62, [1.05, 0.35, -0.35, -1.05][k]), Vector2(1.5, 1.5), Color("FFC65A"), false, null, 0.95))


static func unlight(place: Node3D) -> void:
	for one: Node in place.own["lamps"]:
		one.queue_free()
	place.own["lamps"].clear()


## The four arms of the mill on their hub, their cloth rolled up (0) or spread (1).
static func arms(place: Node3D, at: Vector3, f: float) -> void:
	var hub := Node3D.new()
	hub.position = at
	place.add_child(hub)
	place.own["hub"] = hub
	place.own["cloth"] = []
	for k in 4:
		var arm := Node3D.new()
		arm.rotation.z = TAU * k / 4.0 + 0.4
		hub.add_child(arm)
		place.put("sail_arm", Vector3.ZERO, 1.0, 0.0, arm)
		var folded := place.put("sail_folded", Vector3.ZERO, 1.0, 0.0, arm) as Node3D
		var cloth := place.put("sail_cloth_" + design(), Vector3.ZERO, 1.0, 0.0, arm) as Node3D
		place.own["cloth"].append([folded, cloth])
		spread(place, k, f)


## The cloth of arm k: 0 rolled up .. 1 spread.
static func spread(place: Node3D, k: int, f: float) -> void:
	var one: Array = place.own["cloth"][k]
	(one[0] as Node3D).visible = f < 0.5
	(one[1] as Node3D).visible = f > 0.02
	(one[1] as Node3D).scale.x = maxf(0.02, f)


## Where one stands on the bridge: f 0 at its beginning .. 1 at its end.
static func on_bridge(place: Node3D, f: float) -> Vector3:
	return BRIDGE + Vector3(10.0 * f, -0.9 * sin(PI * f) + 0.05 + float(place.own.get("sway", 0.0)) * sin(PI * f), 0.0)


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("flags"):
		return
	for k in (place.own["flags"] as Array).size():
		var flag: Node3D = place.own["flags"][k]
		flag.rotation = Vector3(0.10 * sin(t * 3.1 + k), float(place.own.get("wind", WIND)) + 0.13 * sin(t * 1.3 + k * 1.7), 0.06 * sin(t * 2.3 + k * 0.9))
	if place.own["dial"]:
		(place.own["arrow"] as Node3D).rotation.z = 0.05 * sin(t * 1.3)
	var sway := (1.0 - float(place.own["tight"])) * 0.16 * sin(t * 1.5)
	place.own["sway"] = sway
	(place.own["deck"] as Node3D).position = BRIDGE + Vector3(0.0, sway, 0.10 * (1.0 - float(place.own["tight"])) * sin(t * 1.1))
	_blow_streaks(place, t)
	var last := float(place.own.get("last", t))      # (by the clock, not by the picture: a slow phone turns it as fast)
	place.own["last"] = t
	place.own["turned"] = float(place.own.get("turned", 0.0)) + float(place.own["pace"]) * 0.6 * (t - last)
	(place.own["hub"] as Node3D).rotation.z = -float(place.own["turned"])
	if _done(place, "toy", "s3_l18") and not place.own.has("held"):
		(place.own["toy"] as Node3D).position = COURSE[-1] + Vector3(0.0, 0.03 * sin(t * 1.6), 0.0)


const GONE := [0.14, 0.34, 0.60, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
