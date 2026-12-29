extends RefCounted
## CloudIsle - the seventh island of stage 3, as a quarter of TownArea ("cloud"): from the dock at the foot of green cliffs up over the clouds. What the child gives back: the way through
## the mist (3.25), the water wheel that winds the lift (3.26), the red cable car (3.27), the great compass on the summit (3.28). Models: tools/blender/village/cloud.py. Made up.

const Journey = preload("res://scripts/learning/journey.gd")
const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const WATER := -0.55
const EYE := [Vector3(1.4, 15.6, 36.0), Vector3(1.4, 5.0, -4.0), 44.5]
const DOCK := Vector3(-13.0, 0.0, 6.0)
const SIGN := Vector3(-9.4, 0.0, 4.6)
const HUB := Vector3(7.6, 2.60, -0.4)
const FLUME := Vector3(7.7, 0.12, -0.5)
const FLUME_TURN := 0.93
const FLUME_LONG := 0.42
const HOIST := Vector3(4.4, 0.0, -0.7)
const PULLEY := Vector3(4.4, 5.75, 0.8)
const LIFT := Vector3(1.2, 0.06, -0.9)
const UP := 8.0
const STATION := Vector3(-5.0, 8.0, -6.4)
## The cable: from the station to the mast on the summit; the car hangs from it (its floor 4 m lower).
const CABLE := [Vector3(-0.2, 12.35, -6.4), Vector3(9.9, 17.0, -10.6)]
## The five signal lamps along the edge of its roof.
const SIGNALS: Array[Vector3] = [Vector3(-7.6, 11.5, -3.3), Vector3(-6.3, 11.5, -3.3), Vector3(-5.0, 11.5, -3.3), Vector3(-3.7, 11.5, -3.3), Vector3(-2.4, 11.5, -3.3)]
const HALL := Vector3(15.0, 13.3, -14.0)
const COMPASS := Vector3(15.0, 13.3, -14.2)
const TILT := -0.22
## How far each ring of the compass is turned away until the child sets it right (3.28), in eighths.
const OFF: Array[int] = [2, -3, 1]
## Where the mark for the eighth island stands on the rim.
const GOAL := -0.95
const PUFF := preload("res://assets/premium/ui/play/T_CloudPuff.webp")
## The mist over the path (3.25), from the dock on: x, y, z, width, height.
const MIST := [[-7.4, 1.5, 4.4, 5.6, 3.2], [-5.0, 2.6, 3.0, 7.6, 4.4], [-2.6, 1.4, 4.2, 6.4, 3.4], [-0.6, 3.0, 2.6, 8.4, 5.0], [2.0, 1.5, 4.0, 6.6, 3.6], [3.6, 4.4, 2.4, 9.0, 5.2], [5.8, 1.8, 3.6, 7.0, 4.0], [7.6, 4.0, 2.2, 8.6, 5.6], [10.2, 2.0, 3.0, 8.0, 4.6]]
const WAY: Array = [Vector3(-13.0, 0.40, 10.4), Vector3(-12.8, 0.03, 5.2), Vector3(-9.4, 0.03, 3.4), Vector3(-5.0, 0.03, 2.4), Vector3(-1.0, 0.03, 2.2), Vector3(1.4, 0.03, 1.6), Vector3(1.4, 4.0, 0.2), Vector3(1.0, 8.1, -3.2), Vector3(-1.6, 8.1, -4.0), Vector3(-0.6, 8.8, -6.0), Vector3(4.6, 10.8, -8.0),
	Vector3(9.6, 12.7, -10.0), Vector3(11.8, 12.6, -10.0), Vector3(14.0, 12.7, -9.4)]
const THINGS := [
	["village", "cloud_land", 0.0, 0.0, 1.0, 0.0], ["village", "isle_jetty", -13.0, 6.0, 1.0, 0.0], ["village", "cloud_sign", -9.4, 4.6, 1.0, 0.25],
	["village", "wood_falls", 11.4, -5.6, 1.0, -0.12, -0.3], ["village", "wood_falls", 5.6, -9.4, 0.9, 0.0, 1.2], ["village", "cloud_axle", 7.6, -0.4, 1.0, 0.0], ["village", "cloud_hoist", 4.4, -0.7, 1.0, 0.0],
	["village", "cloud_rails", 1.2, -0.9, 1.0, 0.0, 0.06], ["village", "cloud_station", -5.0, -6.4, 1.0, 0.0, 8.0], ["village", "cloud_panel", -3.4, -3.4, 0.9, 0.2, 8.0],
	["village", "cloud_mast", 10.6, -10.9, 1.0, 0.42, 12.4], ["village", "cloud_hall", 15.0, -14.0, 0.88, 0.0, 13.3], ["village", "cloud_book", 12.6, -11.6, 1.0, 0.5, 13.28],
	["village", "cloud_spire", -27.0, -10.0, 1.1, 0.3, -1.2], ["village", "cloud_spire", 33.0, -16.0, 1.3, 1.2, -1.2], ["village", "cloud_spire", -18.0, -34.0, 1.6, 2.2, -1.2], ["village", "cloud_spire", 12.0, -46.0, 2.0, 0.8, -1.2], ["village", "cloud_spire", 46.0, -44.0, 2.1, 3.0, -1.2],
	["village", "cloud_pine", -13.0, -3.6, 1.0, 1.6, 7.7], ["village", "cloud_pine", 2.2, -11.4, 1.5, 0.8, 7.9], ["village", "cloud_pine", -4.6, -13.2, 1.6, 2.6, 7.9], ["village", "cloud_pine", 18.4, -3.4, 1.5, 1.2, 0.0], ["village", "cloud_pine", 19.8, -15.4, 1.3, 0.6, 12.4], ["village", "cloud_pine", 12.6, -17.6, 1.4, 2.2, 12.4],
	["village", "wood_falls", -16.6, -8.4, 0.62, 0.9, 0.2], ["village", "wood_falls", 21.6, -9.6, 0.60, -0.8, 0.0], ["village", "wood_falls", 14.4, -5.2, 0.42, -0.1, 0.1],
	["village", "town_hills", 6.0, -96.0, 2.3, 0.0, -1.0], ["village", "town_hills", -58.0, -74.0, 1.6, 0.5, -1.0], ["village", "town_hills", 74.0, -78.0, 1.7, -0.5, -1.0],
	["village", "glow_tree", -62.0, -56.0, 1.0, 0.0, -1.0],
	["village", "cloud_pine", -11.4, -4.4, 1.2, 0.4, 7.9], ["village", "cloud_pine", 0.6, -9.6, 1.3, 2.4, 7.9], ["village", "cloud_pine", -9.0, -11.4, 1.4, 1.0, 7.9], ["village", "cloud_pine", 19.6, -11.6, 1.1, 3.2, 12.4], ["village", "cloud_pine", 10.0, -14.2, 1.2, 0.2, 12.4], ["village", "cloud_pine", -16.0, 1.2, 1.3, 0.0, 0.0], ["village", "cloud_pine", 15.4, -0.4, 1.4, 2.0, 0.0],
	["nature", "bush_pink", -7.4, 0.2, 1.4, 0.0], ["nature", "bush_pink", -14.6, 3.4, 1.2, 1.0], ["nature", "bush_pink", 12.6, 0.8, 1.4, 2.0], ["nature", "bush_pink", -2.6, 0.2, 1.2, 3.0], ["nature", "bush_pink", -8.6, -3.8, 1.3, 4.0, 7.9], ["nature", "bush_pink", 1.8, -5.6, 1.2, 5.0, 7.9],
	["nature", "fern", -11.0, 1.6, 1.4, 0.0], ["nature", "fern", -5.4, 0.4, 1.4, 1.0], ["nature", "fern", 10.0, 2.0, 1.3, 2.0], ["nature", "fern", -0.4, 0.6, 1.2, 3.0], ["nature", "bush", -15.4, 0.0, 1.5, 0.0], ["nature", "bush", 13.8, -1.8, 1.6, 1.0],
]
## What grows on the cliffs, [model, x, z, size, turn, height]: on the ledge half way up, hanging over the edge of the plateau and of the summit, flowers along the path (places reckoned
## from the height of cloud_land, tools/blender/village/cloud.py). They are joined into a few meshes with everything else that stands still.
const GREEN := [
	["bush_pink", -11.0, -1.9, 1.0, 0.0, 3.0], ["fern", -9.4, -1.6, 1.4, 1.0, 3.2], ["bush", -8.0, -1.5, 0.9, 2.0, 3.0], ["bush_pink", -6.2, -1.45, 1.1, 3.0, 3.0], ["fern", -4.8, -1.5, 1.4, 4.0, 3.2], ["bush_pink", -3.0, -1.4, 0.95, 5.0, 3.0], ["bush", -1.2, -1.7, 0.9, 0.4, 3.0],
	["bush", -11.6, -2.7, 1.1, 0.0, 6.9], ["bush_pink", -9.8, -2.4, 1.0, 1.0, 6.9], ["fern", -8.4, -2.2, 1.6, 2.0, 7.1], ["bush", -5.9, -2.0, 0.9, 3.0, 6.9], ["bush_pink", -4.4, -2.0, 0.9, 4.0, 6.8], ["fern", -2.8, -2.0, 1.6, 5.0, 7.1], ["bush_pink", -0.6, -2.3, 0.9, 0.5, 6.9],
	["bush_pink", 11.4, -8.3, 1.2, 0.0, 7.4], ["fern", 13.0, -8.0, 1.6, 1.0, 8.2], ["bush", 14.6, -8.2, 1.1, 2.0, 7.6], ["bush_pink", 16.6, -8.6, 1.3, 3.0, 7.4], ["bush", 18.2, -9.0, 1.2, 4.0, 7.6], ["bush_pink", 13.4, -8.3, 0.9, 5.0, 11.0], ["fern", 15.6, -8.7, 1.5, 0.0, 11.5], ["bush", 17.4, -9.1, 1.0, 1.0, 11.2], ["bush_pink", 19.2, -10.4, 1.1, 2.0, 11.2],
	["flower_pink", -6.4, 0.6, 1.8, 0.0, 0.0], ["flower_purple", -4.2, 0.3, 1.8, 1.0, 0.0], ["flower_pink", -0.8, 0.9, 1.6, 2.0, 0.0], ["flower_yellow", -13.4, 2.4, 1.8, 3.0, 0.0], ["flower_purple", 11.4, 1.8, 1.8, 4.0, 0.0], ["flower_pink", 13.8, 0.6, 1.8, 5.0, 0.0],
	["flower_pink", -9.4, -3.9, 1.8, 0.0, 8.0], ["flower_purple", -0.2, -5.2, 1.8, 1.0, 8.0], ["flower_yellow", 1.6, -6.8, 1.8, 2.0, 8.0], ["flower_pink", 18.6, -11.6, 1.8, 3.0, 12.5], ["flower_purple", 11.2, -12.4, 1.8, 4.0, 12.5],
]
const SPOTS := [[Vector3(-10.6, 0, 4.0), 1.0], [Vector3(2.8, 0, 2.2), 1.0], [Vector3(-2.2, 8.0, -4.2), 1.0], [Vector3(13.2, 12.6, -9.4), 1.0]]
## The way of the egrets: behind the mountains, so that they never fly close before the eye.
const BEHIND := [Vector3(28.0, 17.0, -28.0), Vector3(20.0, 17.0, -23.0), Vector3(4.0, 17.0, -21.0), Vector3(-12.0, 17.0, -23.0), Vector3(-20.0, 17.0, -28.0), Vector3(-12.0, 17.0, -33.0), Vector3(4.0, 17.0, -35.0), Vector3(20.0, 17.0, -33.0)]
const FOLK := [
	["butterfly", Vector3(-7.4, 1.4, 0.4), "flit", {"size": 1.6, "flowers": [Vector3(-7.4, 1.4, 0.4), Vector3(-2.6, 1.2, 0.4), Vector3(-14.6, 1.2, 3.4)]}, false],
	["egret", Vector3(28, 17.0, -28), "soar", {"path": BEHIND, "along": 20.0, "pace": 3.4, "size": 1.5, "aside": Vector3(0.0, 0.2, -0.0)}, false],
	["egret", Vector3(28, 17.0, -28), "soar", {"path": BEHIND, "along": 22.0, "pace": 3.4, "size": 1.5, "aside": Vector3(1.6, 0.2, -1.2)}, false],
	["egret", Vector3(28, 17.0, -28), "soar", {"path": BEHIND, "along": 18.0, "pace": 3.4, "size": 1.5, "aside": Vector3(-1.6, 0.2, 1.2)}, false],
]
const NO_SHADOW := ["cloud_land", "cloud_spire", "wood_falls", "cloud_hall", "glow_tree"]
## [place, size, turn]
const CLOUDS := [[Vector3(4.6, 4.2, -5.0), 1.5, 0.0], [Vector3(-13.0, 5.0, -4.0), 1.5, 1.0], [Vector3(20.0, 6.4, -6.0), 1.9, 2.0], [Vector3(8.0, 8.4, -14.0), 2.4, 0.5], [Vector3(-20.0, 4.4, -18.0), 2.6, 1.5], [Vector3(25.0, 4.0, -22.0), 3.0, 0.3], [Vector3(4.0, 3.0, -30.0), 3.6, 0.0], [Vector3(-34.0, 5.6, -36.0), 4.0, 1.0], [Vector3(36.0, 8.0, -40.0), 4.2, 0.6]]


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	hour(place, float(place.state.get("hour", 0.0)))
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(260.0, 180.0), false, Color("1E8FB8"), Color("6FE0DC"), false) as MeshInstance3D).material_override
	for k in 6:
		place.put("isle_plank", DOCK + Vector3(0.0, 0.225, 2.76 + 0.766 * k), 1.0)
	if not place.state.has("arrive"):
		stage.call("bob", place.put("town_rowboat", DOCK + Vector3(2.8, -0.42, 5.4), 0.95, 1.4), 0.05, 0.9)
	for one: Array in CLOUDS:
		(stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][CLOUDS.find(one) % 4], one[0], one[1], one[2], place) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in GREEN.size():
		if place._low and k % 2 == 1:         # (a weak phone: every second one)
			continue
		var one: Array = GREEN[k]
		(stage.call("add_nature", one[0], Vector3(one[1], one[5], one[2]), one[3], one[4], place) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for one: Array in [[-30.0, 5.0, -48.0, 46.0, 13.0], [34.0, 6.0, -56.0, 52.0, 15.0], [2.0, 4.0, -66.0, 70.0, 15.0]]:      # (thin mist between the rows of mountains: that is what makes them far)
		puff(place, Vector3(one[0], one[1], one[2]), Vector2(one[3], one[4]), 0.42)
	place.add_glow(Vector3(-62.0, 9.0, -50.0), Vector2(14.0, 14.0), Color("FFD36E"), false, null, 0.8)      # (the great lantern of the island before)
	# the guide post and the mist (3.25)
	place.own["arrow"] = place.put("cloud_arrow", SIGN + Vector3(0.0, 2.72, 0.0), 1.0, 0.0)
	var clear := _done(place, "path", "s3_l25")
	(place.own["arrow"] as Node3D).rotation.y = 0.0 if clear else 2.4
	place.own["mist"] = []
	if not clear:
		for one: Array in MIST:
			place.own["mist"].append(puff(place, Vector3(one[0], one[1], one[2]), Vector2(one[3], one[4])))
	mist(place, 0.0 if clear else 1.0)
	# the wheel with its drum, the flume, the crane with its crate, the lift (3.26)
	var stand := Node3D.new()
	stand.position = HUB
	place.add_child(stand)
	var hub := Node3D.new()
	stand.add_child(hub)
	place.put("vale_rim", Vector3.ZERO, 0.92, 0.0, hub)
	place.own["hub"] = hub
	place.own["scoops"] = 0
	for k in 12:
		FallsIsle.add_scoop(place)
	place.put("cloud_drum", Vector3(0.0, 0.0, 0.62), 1.0, 0.0, hub)
	var flume := place.put("vale_flume", FLUME, 1.0, FLUME_TURN) as Node3D
	flume.scale.x *= FLUME_LONG
	place.own["rill"] = place.put("vale_rill", FLUME, 1.0, FLUME_TURN)
	place.own["pulley"] = place.put("wood_wheel", PULLEY, 0.62)
	place.own["crate"] = place.put("cloud_crate", PULLEY, 0.9)
	place.own["ropes"] = []
	for k in 3:
		place.own["ropes"].append(rope(place, 0.035))
	var cage := Node3D.new()
	place.add_child(cage)
	place.put("cloud_lift", Vector3.ZERO, 1.0, 0.0, cage)
	place.own["gate"] = place.put("cloud_gate", Vector3(-0.9, 0.0, 0.84), 1.0, 0.0, cage)
	place.own["cage"] = cage
	var lifted := _done(place, "lift", "s3_l26")
	water(place, 1.0 if lifted else float(place.state.get("water", 0.0)))
	crate(place, 1.0 if lifted else 0.0)
	lift(place, float(place.state.get("cage", 1.0 if lifted else 0.0)))
	gate(place, 0.0)
	# the cable car (3.27)
	var cable := rope(place, 0.05, Color("5C5660"))
	place.CoralIsle.stretch(cable, STATION + Vector3(-0.2, 4.0, 0.0), CABLE[0])
	place.CoralIsle.stretch(rope(place, 0.05, Color("5C5660")), CABLE[0], CABLE[1])
	place.own["car"] = Node3D.new()
	place.add_child(place.own["car"])
	place.put("cloud_gondola", Vector3.ZERO, 1.0, 0.4, place.own["car"])
	car(place, float(place.state.get("ride", 1.0 if _done(place, "car", "s3_l27") else 0.0)))
	# the compass (3.28)
	place.own["signals"] = []
	place.own["cheer"] = func() -> void:       # (the signals of the station, while the car still stands: one for every right answer of 3.27)
		var k := (place.own["signals"] as Array).size()
		if lifted and not _done(place, "car", "s3_l27") and k < SIGNALS.size():
			place.own["signals"].append(place.add_glow(SIGNALS[k], Vector2(1.7, 1.7), [Color("FF8A6A"), Color("FFD75E"), Color("8FE07A"), Color("7FD0FF"), Color("FFC65A")][k], false, null, 1.0))
			AudioManager.play_ui_sound(AudioManager.ui_open)
	compass(place, COMPASS, 0.92)
	var works := _done(place, "compass", "s3_l28")
	place.own["awake"] = 1.0 if works else 0.0
	for k in 3:
		ring(place, k, 0.0 if works or place.state.has("rings") else OFF[k] * PI / 4.0)
	if works:
		mark(place)


## The time of day: 0 sunrise .. 0.5 a clear day .. 1 the golden late afternoon (the cable car and the summit).
static func hour(place: Node3D, f: float) -> void:
	var stage: Control = place.stage
	stage.call("set_mood", "morning")
	stage.sun.rotation_degrees = Vector3(-38.0, 38.0, 0.0).lerp(Vector3(-30.0, 46.0, 0.0), clampf(f * 2.0 - 1.0, 0.0, 1.0))
	var of := func(dawn: String, day: String, gold: String) -> Color:
		return Color(dawn).lerp(Color(day), f * 2.0) if f < 0.5 else Color(day).lerp(Color(gold), f * 2.0 - 1.0)
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = of.call("8E9BE0", "5A98E0", "5E86D2")
	sky.sky_horizon_color = of.call("FFC9BE", "E6EEF0", "FFD9A6")
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = of.call("C9C4DC", "BFDCE8", "E8CDB4")
	stage.sun.light_color = of.call("FFE0C0", "FFF6E0", "FFD49A")
	stage.sun.light_energy = lerpf(1.0, 1.22, f)
	var env: Environment = stage.env
	env.ambient_light_color = of.call("DBC7E0", "CBD8EA", "E6D2CC")
	env.ambient_light_energy = 0.82
	env.fog_light_color = of.call("F6CFCB", "DDEBF2", "FFDDB8")


static func rope(place: Node3D, thick: float, hue: Color = Color("D9B679")) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = thick
	mesh.bottom_radius = thick
	mesh.height = 1.0
	mesh.radial_segments = 6
	mesh.rings = 0
	node.mesh = mesh
	node.material_override = place.stage.call("plain", hue)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	place.add_child(node)
	return node


## The mist over the path: 1 as thick as on arriving .. 0 gone. Its patches go one after the other from the dock on.
static func mist(place: Node3D, f: float) -> void:
	var all: Array = place.own["mist"]
	for k in all.size():
		var one := all[k] as MeshInstance3D
		var here := clampf(f * all.size() - (all.size() - 1 - k), 0.0, 1.0)
		(one.material_override as StandardMaterial3D).albedo_color.a = 0.80 * here
		one.position.y = float(one.get_meta("y")) + 1.4 * (1.0 - here)
		one.visible = here > 0.01


## A soft patch of mist that looks to the front.
static func puff(place: Node3D, at: Vector3, size: Vector2, thick: float = 0.94) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var card := QuadMesh.new()
	card.size = size
	node.mesh = card
	var paint := StandardMaterial3D.new()
	paint.albedo_texture = PUFF
	paint.albedo_color.a = thick
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.disable_fog = true
	paint.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	node.material_override = paint
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.position = at
	node.set_meta("y", at.y)
	place.add_child(node)
	return node


## The water in the flume: 0 shut .. 1 it falls on the wheel, and that turns (live).
static func water(place: Node3D, f: float) -> void:
	place.own["water"] = f
	var rill := place.own["rill"] as Node3D
	rill.visible = f > 0.01
	rill.scale.x = FLUME_LONG * maxf(0.01, f)
	rill.position = FLUME + Vector3(13.0 * FLUME_LONG * (1.0 - f), 0.0, 0.0).rotated(Vector3.UP, FLUME_TURN)


## The crate on its rope: 0 on the ground .. 1 up.
static func crate(place: Node3D, f: float) -> void:
	place.own["crate_f"] = f
	var hook := Vector3(PULLEY.x - 0.28, lerpf(1.80, 4.9, f), PULLEY.z)
	(place.own["crate"] as Node3D).position = hook
	place.CoralIsle.stretch(place.own["ropes"][0], hook, Vector3(PULLEY.x - 0.28, PULLEY.y, PULLEY.z))
	place.CoralIsle.stretch(place.own["ropes"][1], PULLEY + Vector3(0.2, 0.22, 0.0), HUB + Vector3(-0.1, 0.44, 1.1))
	(place.own["pulley"] as Node3D).rotation.z = f * 9.0


## The lift: 0 below .. 1 at the station.
static func lift(place: Node3D, f: float) -> void:
	place.own["cage_f"] = f
	(place.own["cage"] as Node3D).position = LIFT + Vector3(0.0, UP * f, 0.0)
	place.CoralIsle.stretch(place.own["ropes"][2], (place.own["cage"] as Node3D).position + Vector3(0.0, 3.3, 0.0), LIFT + Vector3(0.0, 11.3, 0.0))


## Its gate: 0 open .. 1 shut.
static func gate(place: Node3D, f: float) -> void:
	(place.own["gate"] as Node3D).position.x = lerpf(-2.6, -0.9, f)
	(place.own["gate"] as Node3D).visible = f > 0.02


## The cable car: 0 at the station .. 1 on the summit.
static func car(place: Node3D, f: float) -> void:
	(place.own["car"] as Node3D).position = (CABLE[0] as Vector3).lerp(CABLE[1], f)


## The great compass, leaning back a little: its face, three rings, the needle.
static func compass(place: Node3D, at: Vector3, size: float) -> void:
	place.put("cloud_stand", at, size)
	var face := Node3D.new()
	face.position = at + Vector3(0.0, 2.05 * size, 0.0)
	face.rotation.x = TILT
	face.scale = Vector3.ONE * size
	place.add_child(face)
	place.put("cloud_dial", Vector3.ZERO, 1.0, 0.0, face)
	place.own["face"] = face
	place.own["rings"] = []
	for k in 3:
		var one := Node3D.new()
		face.add_child(one)
		place.put(["cloud_ring_a", "cloud_ring_b", "cloud_ring_c"][k], Vector3(0.0, 0.0, 0.0), 1.0, 0.0, one)
		place.own["rings"].append(one)
	var needle := Node3D.new()
	needle.position.z = 0.06
	face.add_child(needle)
	place.put("cloud_needle", Vector3.ZERO, 1.0, 0.0, needle)
	place.own["needle"] = needle


static func ring(place: Node3D, k: int, angle: float) -> void:
	(place.own["rings"][k] as Node3D).rotation.z = angle


## The mark for the way to the eighth island lights up on the rim.
static func mark(place: Node3D) -> void:
	if place.own.has("mark"):
		return
	var on := Node3D.new()
	on.rotation.z = GOAL
	(place.own["face"] as Node3D).add_child(on)
	place.put("cloud_marker", Vector3.ZERO, 1.0, 0.0, on)
	place.own["mark"] = on
	place.add_glow(Vector3(0.0, 1.85, 0.2), Vector2(1.5, 1.5), Color("6FD8FF"), false, on, 1.0)


static func live(place: Node3D, t: float) -> void:
	if not place.own.has("needle"):
		return
	var last := float(place.own.get("last", t))
	place.own["last"] = t
	if float(place.own["water"]) >= 0.98:
		place.own["angle"] = float(place.own.get("angle", 0.0)) + (t - last) * 0.6 * float(place.own.get("pace", 1.0))
		(place.own["hub"] as Node3D).rotation.z = float(place.own["angle"])
	# (until it is mended the needle cannot make up its mind; then it stays with the red mark, whatever the rings do)
	var awake := float(place.own["awake"])
	(place.own["needle"] as Node3D).rotation.z = lerpf(1.5 * sin(t * 0.5) + 0.5 * sin(t * 1.3), 0.03 * sin(t * 1.6), awake)


const GONE := [0.12, 0.36, 0.62, 0.90, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
