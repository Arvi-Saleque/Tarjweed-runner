extends "res://scripts/learning/activities/place_stage.gd"
## FairStage - the village fair (mela) under the child's balloon: a turning
## wheel, a merry-go-round with wooden horses, stalls, a striped tent,
## pinwheels, flags, families. A bright day.
##
## PLACES, PATHS and YARDS are read by tools/blender/places/plan.py.

const DIR := "res://assets/premium/fair/"
const PLACES := [
	["village", "ferris_stand", -3.4, -21.0, 1.05, 0.12, 3.2],
	["village", "merry_base", -1.9, -8.8, 1.25, 0.0, 3.4],
	["village", "stall", 3.2, -9.0, 1.15, -0.10, 1.9],
	["village", "stall_b", 8.0, -9.8, 1.15, -0.25, 1.9],
	["village", "stall_c", 12.6, -11.6, 1.15, -0.45, 1.9],
	["village", "fair_tent", -12.0, -13.6, 1.30, 0.35, 3.2],
	["village", "shop_tea", 9.6, -18.4, 1.10, -0.20, 2.6],
	["village", "toy_rack", 5.7, -7.2, 1.0, -0.15, 1.0],
	["village", "balloon_bunch", -6.4, -6.4, 1.15, 0.0, 0.7],
	["village", "gift_boxes", 1.6, -6.4, 0.95, 0.3, 0.7],
	["village", "haystack", -20.0, -17.0, 1.2, 0.0, 1.5],
	["village", "fence", -9.4, -5.4, 1.0, 0.25, 0.7],
	["village", "fence", -11.9, -4.7, 1.0, 0.30, 0.7],
	["nature", "mango", 17.5, -17.0, 1.6, 0.4, 2.7],
	["nature", "krishnachura", -9.0, -21.0, 1.6, 2.4, 2.7],
	["nature", "mango", -19.6, -10.0, 1.5, 1.9, 2.7],
	["nature", "jackfruit", 5.6, -22.0, 1.5, 1.0, 2.4],
	["nature", "coconut", 14.8, -8.0, 1.2, 2.6, 1.5],
	["nature", "coconut_b", -16.8, -6.8, 1.2, 0.2, 1.5],
	["nature", "bush_pink", -10.0, -5.4, 1.0, 0.7, 1.0],
	["nature", "bush_hibiscus", 10.8, -6.8, 1.0, 1.2, 1.0],
]
const PATHS := [
	[[[-14.0, -1.0], [-8.0, -4.4], [0.0, -5.6], [8.0, -6.4], [16.0, -7.6]], 1.5],
	[[[-5.6, -5.4], [-6.4, -11.0], [-4.0, -18.0]], 1.2],
]
const YARDS := [
	[-1.9, -8.8, 4.2],
	[5.6, -8.2, 5.0],
	[-3.4, -19.0, 4.0],
]
const FLAGS := [[-13.0, -5.6, 2.2], [-3.4, -6.2, 1.72], [4.6, -6.6, 1.80]]   # x, z, turn
const FOLK := [
	["shopkeeper", Vector3(3.3, 0.0, -9.5), "stay", {"face": 0, "size": 1.15, "clips": ["give", "talk", "look"]}, true],
	["fruit_seller", Vector3(8.2, 0.05, -10.2), "stay", {"face": -10, "size": 1.15, "clips": ["talk", "give", "look"]}, true],
	["mother", Vector3(2.4, 0.0, -7.7), "stay", {"face": 165, "size": 1.12, "clips": ["look", "talk"]}, false],
	["visitor_child", Vector3(-5.2, 0.0, -5.8), "stay", {"face": 20, "size": 1.15, "clips": ["wave", "look", "wave"]}, true],
	["student_boy", Vector3(-4.6, 0.0, -6.3), "stay", {"face": -20, "size": 1.12, "clips": ["look", "wave", "talk"]}, false],
	["elder", Vector3(-10.4, 0.0, -6.8), "stay", {"face": 60, "size": 1.12, "clips": ["look", "idle"]}, false],
	["visitor_man", Vector3(12.8, 0.0, -6.8), "route", {"size": 1.12, "path": [Vector3(15.0, 0, -7.0), Vector3(-15.0, 0, -4.6)], "walk": "hand", "pause": [10.0, 16.0], "tempo": 0.86}, true],
	["student_girl", Vector3(12.8, 0.0, -7.4), "route", {"size": 1.12, "path": [Vector3(15.0, 0, -7.62), Vector3(-15.0, 0, -5.22)], "walk": "hand", "pause": [10.0, 16.0], "tempo": 1.44}, false],
]


static func build(into: Control) -> Node3D:
	var fair := new() as Node3D
	fair.name = "Fair"
	fair.set("stage", into)
	into.world.add_child(fair)
	fair.call("_fill")
	return fair


func _fill() -> void:
	view = [Vector3(0.0, 5.0, 12.0), Vector3(0.0, 3.2, -4.0), 52.0]
	view_in = [Vector3(-3.0, 2.2, 1.6), Vector3(-6.0, 2.4, -9.0), 50.0]
	doel_home = Vector3(-8.35, 5.1, 0.6)
	morning()
	add_land(DIR + "T_Land.png")
	add_places(PLACES)
	for one: Array in FLAGS:
		put("bunting", Vector3(one[0], 0.0, one[1]), 1.05, one[2])
	for k in 5:
		put("pinwheel_pot", Vector3(-12.4 + 1.1 * float(k % 2) + 5.4 * float(k), 0.0, -4.9 - 0.5 * float(k)), 1.0)
	add_grass(80, Vector2(-3.4, 2.0), Vector2(-24.0, -12.0), 14.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 6, 15.0, -48.0)
	stage.call("join_still")
	stage.call("spin", put("ferris_wheel", Vector3(-3.4, 6.55 * 1.05 + ground(0.0, -21.0), -21.0), 1.05, 0.12, self), Vector3.FORWARD, 0.22)
	stage.call("spin", put("merry_top", Vector3(-1.9, 0.0, -8.8), 1.25, 0.0, self), Vector3.UP, 0.5)
	for k in 5:
		stage.call("spin", put("pinwheel", Vector3(-12.4 + 1.1 * float(k % 2) + 5.4 * float(k), 1.35, -4.86 - 0.5 * float(k)), 1.0, 0.0, self), Vector3.BACK, 2.2 + 0.5 * float(k))
	add_folk(FOLK)
	life.call("ready_up")
	add_effects()


## Evening over the fair: 0 the sun is low, 1 night.
func evening(k: float) -> void:
	stage.call("set_mood", "evening")
	stage.call("set_mood", "night", k)
	stage.env.ambient_light_color = stage.env.ambient_light_color.lerp(Color(0.55, 0.56, 0.78), k)
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0010
	stage.sun.light_energy = lerpf(0.85, 0.45, k)
	for one: Array in stage.get("_drifters"):
		(one[0] as Node3D).visible = k < 0.35
	if k >= 0.35 and _stars_up == null:
		_stars_up = Node3D.new()
		add_child(_stars_up)
		add_stars(_stars_up)


## The lamps of the fair in six parts (stalls, merry-go-round, tent, tea, wheel, the string over the lane); dark
## until light_up.
const LAMPS := [["stall", "stall_b", "stall_c"], ["merry_base"], ["fair_tent"], ["shop_tea"], ["ferris_stand"], []]
var _lamps: Array = []
var _stars_up: Node3D


func hang_lamps() -> void:
	for part: Array in LAMPS:
		var glows: Array[MeshInstance3D] = []
		for one: Array in PLACES:
			if not part.has(one[1]):
				continue
			var at := Vector3(one[2], ground(one[2], one[3]), one[3])
			var high: float = {"ferris_stand": 6.0, "merry_base": 3.2, "fair_tent": 3.0}.get(one[1], 2.0)
			var wide: float = {"ferris_stand": 13.0, "merry_base": 8.0, "fair_tent": 7.0}.get(one[1], 4.6)
			glows.append(add_glow(at + Vector3(0.0, high, 1.4), Vector2(wide, wide), Color(1.0, 0.70, 0.32, 0.55), false, null, 0.0))
			glows.append(add_glow(at + Vector3(0.0, 0.08, 2.0), Vector2(wide, wide * 0.8), Color(1.0, 0.64, 0.28, 0.45), true, null, 0.0))
		if part.is_empty():
			for k in range(0, 22, 2 if _low else 1):
				glows.append(add_glow(Vector3(-8.4 + 0.8 * k, 4.1 + 0.55 * cos(k * 0.6), -4.6), Vector2(0.8, 0.8), [Color("FFD25A"), Color("FF8A5A"), Color("8FE3C2"), Color("8FD0FF")][(k / 2 if _low else k) % 4], false, null, 0.0))
		_lamps.append(glows)


func light_up(part: int, seconds: float = 0.6) -> void:
	var glows: Array = _lamps[part]
	for k in glows.size():
		var look := (glows[k] as MeshInstance3D).material_override as ShaderMaterial
		create_tween().tween_method(func(s: float) -> void: look.set_shader_parameter("strong", s), 0.0, 1.0, seconds).set_delay(0.05 * k)
