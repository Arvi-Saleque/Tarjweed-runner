extends RefCounted
## FallsIsle - the third island of stage 3, as a quarter of TownArea ("falls"): the valley of a thousand falls. Water everywhere, but the garden is dry, for the gate high up is
## shut and the great wheel stands still. What the child gives back: the channel (3.9), the wheel (3.10), the water (3.12). Models: tools/blender/village/valley.py. Made up.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DEEP := Color("1193B4")
const SHALLOW := Color("6BE0DA")
const EYE := [Vector3(-0.6, 16.4, 25.4), Vector3(-0.6, 1.2, -2.4), 43.0]
## The mill, the middle of its great wheel, the flume (its end over the wheel) and the gate of the lake.
const MILL := Vector3(-9.6, 0.32, -4.4)
const MILL_TURN := -0.87
const HUB := Vector3(-7.5, 2.32, -1.9)
const HUB_TURN := 0.70
const RIM := 2.52
const FLUME := Vector3(-7.0, 0.0, -2.5)
const FLUME_TURN := 0.36
const FLUME_LONG := 1.17
const GATE := Vector3(8.6, 5.0, -9.0)
const CAVE := Vector3(9.6, 0.0, -1.8)
## Stepping stones over the pool to the cave.
const STONES: Array[Vector3] = [Vector3(4.6, -0.12, 2.4), Vector3(6.2, -0.10, 2.0), Vector3(7.6, -0.12, 1.2), Vector3(8.8, -0.10, 0.3), Vector3(9.5, -0.08, -0.9)]
const WAY: Array = [Vector3(-15.2, 0.5, 9.0), Vector3(-11.4, 0.03, 8.2), Vector3(-8.6, 0.03, 6.2), Vector3(-7.8, 0.03, 3.4), Vector3(-5.2, 0.03, 1.6), Vector3(-1.2, 0.03, 0.6), Vector3(2.2, 0.03, 1.2), Vector3(3.8, 0.03, 0.2), Vector3(4.2, 0.1, -2.4), Vector3(5.0, 2.6, -5.0), Vector3(5.8, 5.08, -7.6), Vector3(7.0, 5.08, -7.8)]
const THINGS := [
	["village", "vale_land", 0.0, 0.0, 1.0, 0.0],
	["village", "vale_mill", -9.6, -4.4, 1.0, -0.87, 0.32],
	["village", "vale_cave", 9.6, -1.8, 1.0, 0.0],
	["village", "vale_curtain", 9.6, -1.8, 1.0, 0.0],
	["village", "vale_gate", 8.6, -9.0, 1.0, 0.0, 5.0],
	["village", "vale_steps", 4.2, -2.3, 1.0, -0.30],
	["village", "wood_falls", -14.6, -12.4, 1.1, 0.35, 0.6], ["village", "wood_falls", -3.0, -14.8, 1.2, 0.0, 2.4], ["village", "wood_falls", 19.4, -9.6, 1.2, -0.7, -0.6], ["village", "wood_falls", -26.0, -10.0, 1.4, 0.7, -0.6], ["village", "wood_falls", 13.0, -21.0, 1.5, -0.1, 3.0], ["village", "wood_falls", 31.0, -18.0, 1.6, -0.6, -0.6],
	["village", "wood_hang", -25.0, 10.6, 1.0, 0.16, 0.62], ["village", "wood_deck", -25.0, 10.6, 1.0, 0.16, 0.62],
	["village", "town_hills", 6.0, -64.0, 1.5, 0.0, -1.0],
	["nature", "bush_pink", -12.6, 5.6, 1.5, 0.0], ["nature", "bush_pink", -4.2, -0.6, 1.4, 1.0], ["nature", "bush_pink", 3.4, -3.4, 1.4, 2.0], ["nature", "bush_pink", 13.4, 1.4, 1.5, 3.0], ["nature", "bush_pink", 0.8, -4.4, 1.6, 4.0], ["nature", "bush_pink", 13.2, -7.6, 1.5, 5.0, 4.9], ["nature", "bush_pink", -13.8, -1.8, 1.6, 0.5], ["nature", "bush_pink", 6.6, -4.6, 1.2, 2.5, 3.4],
	["nature", "bush", -14.6, 2.0, 1.6, 0.0], ["nature", "bush", 0.8, -1.4, 1.3, 1.0], ["nature", "bush", 15.8, -1.4, 1.6, 2.0], ["nature", "bush", 4.0, 8.4, 1.3, 3.0], ["nature", "bush", -9.4, 10.2, 1.3, 4.0], ["nature", "bush", -4.6, -5.4, 1.7, 5.0], ["nature", "bush", 14.8, -11.0, 1.7, 0.5, 5.0],
	["nature", "fern", -10.2, 7.8, 1.5, 0.0], ["nature", "fern", -5.6, 3.4, 1.4, 1.0], ["nature", "fern", 2.6, 2.4, 1.4, 2.0], ["nature", "fern", 5.4, -1.2, 1.5, 3.0], ["nature", "fern", 14.2, -2.6, 1.6, 4.0], ["nature", "fern", -2.4, -3.0, 1.6, 5.0], ["nature", "fern", 11.6, -7.2, 1.5, 0.5, 5.0],
	["nature", "banana", -13.6, -5.6, 1.4, 0.0], ["nature", "banana", 16.6, -5.4, 1.4, 1.0], ["nature", "banana", 1.8, -6.6, 1.3, 2.0],
	["nature", "tree_round", -5.0, -9.4, 1.5, 0.0, 2.6], ["nature", "tree_round", 1.4, -10.6, 1.6, 1.0, 3.2], ["nature", "tree_round", 15.4, -14.0, 1.7, 2.0, 4.9], ["nature", "tree_round", -17.0, -7.0, 1.6, 3.0],
]
## In the garden when its water is there, [model, x, z, size]: small bushes and flowers beside the plants of vale_green.
const MORE := [["bush_pink", -5.1, 5.7, 0.62], ["bush_pink", 1.9, 5.2, 0.60], ["bush_pink", -2.9, 7.7, 0.55], ["bush_hibiscus", -3.1, 3.9, 0.50], ["flower_yellow", -4.4, 5.1, 2.4], ["flower_pink", -1.5, 4.2, 2.4], ["flower_red", 1.1, 4.4, 2.4], ["flower_purple", 0.4, 5.6, 2.2],
	["flower_yellow", 1.0, 8.0, 2.2], ["flower_red", -4.2, 6.9, 2.4], ["flower_purple", -2.2, 5.9, 2.2], ["flower_pink", -0.9, 8.1, 2.2], ["grass_a", -3.9, 6.0, 1.2], ["grass_a", 0.2, 4.8, 1.1], ["flower_yellow", -7.4, 4.6, 2.0], ["flower_pink", 4.4, 7.4, 2.0]]
const SPOTS := [[Vector3(-8.2, 0, 5.4), 1.0], [Vector3(-3.6, 0, 1.0), 1.0], [Vector3(3.4, 0, 1.4), 1.0], [Vector3(6.6, 5.05, -7.4), 1.0]]
const FOLK := [
	["butterfly", Vector3(2.0, 1.4, 2.0), "flit", {"size": 1.7, "flowers": [Vector3(3.4, 1.2, -3.0), Vector3(0.8, 1.2, -4.0), Vector3(-4.2, 1.2, -0.2)]}, false],
]
const NO_SHADOW := ["vale_land", "wood_falls", "town_hills", "vale_curtain"]


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-52.0, -34.0, 0.0)
	stage.sun.light_color = Color("FFF6D6")
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(220.0, 150.0), false, DEEP, SHALLOW, false) as MeshInstance3D).material_override
	place.put("vale_bed" if _done(place, "bed", "s3_l09") else "vale_bed0", Vector3.ZERO, 1.0)
	_wheel(place, 12 if _done(place, "wheel", "s3_l10") else int(place.state.get("scoops", 6)))
	var flume := place.put("vale_flume", FLUME, 1.0, FLUME_TURN) as Node3D
	flume.scale.x *= FLUME_LONG
	for one: Array in [[0.0, 0.0], [1.0, PI]]:      # the doors, each on its post
		var door := Node3D.new()
		door.position = GATE + Vector3(-1.86 if one[0] == 0.0 else 1.86, 0.05, 0.0)
		place.add_child(door)
		place.put("vale_door", Vector3.ZERO, 1.0, one[1], door)
		place.own["door%d" % int(one[0])] = door
	place.own["control"] = control(place, GATE + Vector3(-3.6, 0.0, 1.5), 3 if _done(place, "spokes", "s3_l12") else int(place.state.get("spoke", 0)))
	for name_: String in ["vale_run", "vale_dry", "vale_green"]:
		place.own[name_] = place.put(name_, Vector3.ZERO, 1.0)
	var more := Node3D.new()                  # flowers and grass that come up with the water
	place.add_child(more)
	place.own["more"] = more
	for one: Array in MORE:
		(stage.call("add_nature", one[0], Vector3(one[1], 0.10, one[2]), one[3], one[1] * 1.7, more) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rill := place.put("vale_rill", FLUME, 1.0, FLUME_TURN) as Node3D
	rill.scale.x *= FLUME_LONG
	place.own["vale_rill"] = rill
	var flows := _done(place, "water", "s3_l12")
	water(place, 5.0 if flows else 0.0)
	_rainbow(place, 1.0 if flows else 0.45)
	for one: Array in [[-13.0, 2.0, -8.0, 14.0, 6.0], [-2.0, 4.4, -10.6, 16.0, 6.0], [17.0, 2.0, -5.0, 12.0, 6.0], [9.6, 0.4, -0.4, 7.0, 2.6]]:
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(one[3], one[4]), Color("E8F8FA"), false, null, 0.42)
	for x: float in [-2.5, 2.5]:
		place.add_glow(CAVE + Vector3(x, 2.2, 1.0), Vector2(1.9, 1.9), Color("FFC65A"), false, null, 0.85)
	for k in 5 if _done(place, "stones", "s3_l11") else 0:
		place.put("vale_stone", STONES[k], 1.0, k * 1.3)
	if place.state.has("clock"):
		_city(place)


static func _wheel(place: Node3D, scoops: int) -> void:
	var stand := Node3D.new()
	stand.position = HUB
	stand.rotation.y = HUB_TURN
	place.add_child(stand)
	var hub := Node3D.new()
	stand.add_child(hub)
	place.put("vale_rim", Vector3.ZERO, 1.0, 0.0, hub)
	place.own["hub"] = hub
	place.own["scoops"] = 0
	for k in scoops:
		add_scoop(place)


## One more vessel on the wheel (twelve make it whole), at the place that is free next.
static func add_scoop(place: Node3D) -> Node3D:
	var k: int = place.own["scoops"]
	place.own["scoops"] = k + 1
	var a := TAU * ((k * 5) % 12) / 12.0
	var arm := Node3D.new()
	arm.position = Vector3(cos(a), sin(a), 0.0) * RIM
	arm.rotation.z = a
	(place.own["hub"] as Node3D).add_child(arm)
	place.put("vale_scoop", Vector3.ZERO, 1.0, 0.0, arm)
	return arm


## The control wheel with so many of its three spokes; what turns is its "turn".
static func control(place: Node3D, at: Vector3, spokes: int, size: float = 1.0) -> Node3D:
	var foot := Node3D.new()
	foot.position = at
	foot.scale = Vector3.ONE * size
	place.add_child(foot)
	place.put("vale_ctrl", Vector3.ZERO, 1.0, 0.0, foot)
	var turn := Node3D.new()
	turn.name = "Turn"
	turn.position = Vector3(0.0, 1.5, 0.12)
	foot.add_child(turn)
	for k in spokes:
		add_spoke(place, foot)
	return foot


static func add_spoke(place: Node3D, foot: Node3D) -> Node3D:
	var turn := foot.get_node("Turn") as Node3D
	var arm := Node3D.new()
	arm.rotation.z = TAU * turn.get_child_count() / 3.0
	turn.add_child(arm)
	place.put("vale_spoke", Vector3.ZERO, 1.0, 0.0, arm)
	return arm


## How far the water has come: 0 nothing, to 1 the doors open and the flume fills, 2 the wheel turns, to 3 the channel, to 4 the garden is green, 5 all of it.
static func water(place: Node3D, f: float) -> void:
	place.own["water"] = f
	var open := clampf(f, 0.0, 1.0)
	(place.own["door0"] as Node3D).rotation.y = 1.25 * open
	(place.own["door1"] as Node3D).rotation.y = -1.25 * open
	((place.own["control"] as Node3D).get_node("Turn") as Node3D).rotation.z = -TAU * 1.5 * open
	var rill := place.own["vale_rill"] as Node3D
	var fill := clampf(f * 1.6 - 0.6, 0.0, 1.0)       # it comes from the gate: the far end stays where it is
	rill.visible = fill > 0.01
	rill.scale.x = FLUME_LONG * maxf(0.01, fill)
	rill.position = FLUME + Vector3(13.0 * FLUME_LONG * (1.0 - fill), 0.26 * (1.0 - fill), 0.0).rotated(Vector3.UP, FLUME_TURN)
	var run := place.own["vale_run"] as Node3D
	run.visible = f > 2.0
	run.position.y = -0.14 * (1.0 - clampf(f - 2.0, 0.0, 1.0))
	var grown := clampf(f - 3.0, 0.0, 1.0)
	(place.own["vale_dry"] as Node3D).visible = grown < 0.5
	(place.own["vale_dry"] as Node3D).scale.y = maxf(0.05, 1.0 - grown * 1.6)
	(place.own["vale_green"] as Node3D).visible = grown > 0.0
	(place.own["vale_green"] as Node3D).scale.y = maxf(0.05, grown)
	(place.own["more"] as Node3D).visible = grown > 0.2
	(place.own["more"] as Node3D).scale.y = maxf(0.05, smoothstep(0.2, 1.0, grown))


static func _rainbow(place: Node3D, strong: float) -> void:
	var bow := MeshInstance3D.new()
	var card := QuadMesh.new()
	card.size = Vector2(24.0, 12.5)
	bow.mesh = card
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = load("res://assets/premium/ui/play/T_Rainbow.webp")
	paint.albedo_color = Color(1, 1, 1, strong)
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bow.material_override = paint
	bow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bow.position = Vector3(-6.0, 7.6, -13.4)
	place.add_child(bow)
	place.own["rainbow"] = paint


## Far away, as the end of 3.12 shows it: a town with a great clock.
static func _city(place: Node3D) -> void:
	place.put("town_hills", Vector3(40.0, -2.0, -78.0), 1.2, -0.4)
	place.put("gear_tower", Vector3(36.0, 3.0, -44.0), 1.5, -0.5)
	for one: Array in [[27.0, 7.6, -40.0, 1.3, 0.3], [46.5, 7.2, -47.0, 1.7, -0.25]]:
		var cog := place.put("gear_big", Vector3(one[0], one[1], one[2]), one[3], -0.5) as Node3D
		cog.rotation.z = one[4]


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("seen"):            # (no butterflies come to a garden without flowers)
		place.own["seen"] = true
		if float(place.own.get("water", 0.0)) < 3.0:
			place.send_away("butterfly")
	if place.own.has("hub") and float(place.own.get("water", 0.0)) >= 2.0:
		(place.own["hub"] as Node3D).rotation.z = t * 0.55


const GONE := [0.16, 0.36, 0.60, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
