extends RefCounted
## GlowIsle - the sixth island of stage 3, as a quarter of TownArea ("glow"): a lagoon with water lilies and fire flies. With every level it grows darker around it and lighter in it:
## the lamps of the walk (3.21), the lilies and the lamps before the cave (3.22), the crystals in the cave (3.23), the great lantern in the giant tree (3.24).
## Models: tools/blender/village/glow.py. The island is made up; its mirrors are nobody's invention here.

const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DECK := 0.43
const EYE := [Vector3(0.6, 16.0, 26.4), Vector3(0.8, 2.6, -3.0), 45.0]
const DOCK := Vector3(-13.2, 0.0, 6.0)
const HOUSE := Vector3(8.6, 0.0, 4.4)
const CAVE := Vector3(-5.5, 0.0, -5.2)
const MIRROR := Vector3(-2.7, 0.30, -3.2)
const TREE := Vector3(10.0, 2.6, -9.4)
const LANTERN := Vector3(10.0, 7.8, -6.7)
## The middle of the wooden walk, and the heads of its seven lamps (as glow_walk has them).
const WALK: Array[Vector2] = [Vector2(-9.6, 4.4), Vector2(-7.2, 5.4), Vector2(-3.8, 5.6), Vector2(-0.6, 4.6), Vector2(2.4, 4.2), Vector2(5.4, 4.4)]
const LAMPS: Array[Vector3] = [Vector3(-8.54, 1.36, 6.01), Vector3(-6.28, 1.36, 4.54), Vector3(-4.16, 1.36, 6.64), Vector3(-2.75, 1.36, 4.28), Vector3(-0.36, 1.36, 5.57), Vector3(1.46, 1.36, 3.26), Vector3(3.29, 1.36, 5.22)]
## The lamps before the cave, on the bank to both sides of it.
const SHORE: Array[Vector3] = [Vector3(-9.2, 0.1, -3.4), Vector3(-7.7, 0.3, -2.0), Vector3(-3.3, 0.3, -2.0), Vector3(-1.4, 0.1, -3.4)]
## Lilies on the lagoon: where, how large, whether they are buds until the lake is done (3.22).
const LILIES := [[Vector2(-7.4, 2.4), 0.9, true], [Vector2(-3.6, 3.2), 0.8, true], [Vector2(-1.4, 0.4), 1.0, true], [Vector2(1.8, 2.2), 0.8, true], [Vector2(3.6, -0.8), 1.0, true], [Vector2(6.4, 0.6), 0.9, true], [Vector2(-9.6, -0.6), 0.9, true], [Vector2(12.6, 1.4), 1.1, true],
	[Vector2(-5.6, 7.4), 0.9, false], [Vector2(-1.0, 7.0), 0.8, false], [Vector2(3.4, 7.2), 1.0, false], [Vector2(-10.6, 8.4), 0.8, false], [Vector2(6.2, 8.6), 0.9, false], [Vector2(13.6, 6.8), 1.0, false], [Vector2(0.8, 9.6), 0.9, false], [Vector2(15.6, 1.0), 0.8, false]]
const WAY: Array = [Vector3(-13.2, 0.40, 10.4), Vector3(-13.0, 0.03, 5.2), Vector3(-10.4, 0.2, 4.2), Vector3(-7.2, 0.45, 5.4), Vector3(-3.8, 0.45, 5.6), Vector3(-0.6, 0.45, 4.6), Vector3(2.4, 0.45, 4.2), Vector3(5.6, 0.45, 4.4), Vector3(6.4, -0.5, 1.4), Vector3(2.4, -0.5, 0.6), Vector3(-2.4, -0.5, 0.4), Vector3(-5.5, 0.35, -2.4),
	Vector3(-1.0, 0.2, -4.6), Vector3(2.4, 0.2, -5.0), Vector3(5.6, 0.3, -4.6), Vector3(8.0, 0.6, -5.4)]
const THINGS := [
	["village", "glow_land", 0.0, 0.0, 1.0, 0.0], ["village", "glow_walk", 0.0, 0.0, 1.0, 0.0], ["village", "glow_house", 8.6, 4.4, 1.0, 0.0],
	["village", "isle_jetty", -13.2, 6.0, 1.0, 0.0], ["village", "glow_cave", -5.5, -5.2, 1.0, 0.0], ["village", "glow_tree", 10.0, -9.4, 1.0, 0.0, 2.6], ["village", "glow_mirror", -2.7, -3.2, 1.0, 0.5, 0.05],
	["village", "sail_mill", -46.0, -44.0, 1.2, 0.5, 2.0],
	["village", "lantern_post", -9.2, -3.4, 0.8, 0.0], ["village", "lantern_post", -7.7, -2.0, 0.6, 0.0, 0.0], ["village", "lantern_post", -3.3, -2.0, 0.6, 0.0, 0.0], ["village", "lantern_post", -1.4, -3.4, 0.8, 0.0],
	["nature", "coconut", -16.6, 4.2, 1.3, 0.0], ["nature", "coconut_b", -16.0, 2.4, 1.3, 1.0], ["nature", "coconut", -13.6, -5.8, 1.4, 2.0], ["nature", "coconut_b", 16.4, -5.0, 1.4, 3.0], ["nature", "coconut", 2.6, -8.8, 1.4, 4.0, 1.0], ["nature", "coconut", 17.6, -10.0, 1.3, 5.0, 2.4],
	["nature", "bush_hibiscus", -14.6, 3.0, 1.3, 0.0], ["nature", "bush_hibiscus", -11.6, -4.6, 1.3, 1.0], ["nature", "bush_hibiscus", 0.4, -4.4, 1.2, 2.0], ["nature", "bush_hibiscus", 4.4, -3.8, 1.0, 3.0], ["nature", "bush_hibiscus", 13.8, -4.4, 1.4, 4.0], ["nature", "bush_hibiscus", 5.8, -7.4, 1.2, 0.5, 1.6],
	["nature", "bush", -15.6, -6.0, 1.6, 0.0], ["nature", "bush", 17.0, -7.4, 1.6, 1.0], ["nature", "bush", 0.8, -7.4, 1.6, 2.0], ["nature", "bush", 3.4, -11.0, 1.5, 3.0, 2.4],
	["nature", "fern", -10.6, 2.4, 1.2, 0.0], ["nature", "fern", -10.4, -3.6, 1.4, 1.0], ["nature", "fern", 2.8, -4.0, 1.3, 2.0], ["nature", "fern", 11.4, -4.0, 1.5, 3.0], ["nature", "fern", 7.2, -4.2, 1.3, 4.0],
]
const SPOTS := [[Vector3(-11.4, 0, 4.4), 1.0], [Vector3(6.6, 0.45, 5.6), 1.0], [Vector3(-5.5, 0.30, -2.6), 1.0], [Vector3(8.0, 0.4, -4.6), 1.0]]
const FOLK := []
const NO_SHADOW := ["glow_land", "glow_cave", "town_hills", "sail_mill"]
const GOLDEN := Color("FFC65A")


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-34.0, -40.0, 0.0)
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(240.0, 160.0), false, Color("2B5C9E"), Color("4FC0C8"), false) as MeshInstance3D).material_override
	var walk := _done(place, "walk", "s3_l21")
	var lake := _done(place, "lake", "s3_l22")
	var cave := _done(place, "crystals", "s3_l23")
	var great := _done(place, "lantern", "s3_l24")
	hour(place, float(place.state.get("hour", [0.0, 0.34, 0.6, 0.82, 1.0][int(walk) + int(lake) + int(cave) + int(great)])))
	for k in 6:
		place.put("isle_plank", DOCK + Vector3(0.0, 0.225, 2.76 + 0.766 * k), 1.0)
	if not place.state.has("arrive"):
		stage.call("bob", place.put("town_rowboat", DOCK + Vector3(2.8, -0.42, 5.4), 0.95, 1.4), 0.05, 0.9)
	place.own["lamps"] = []
	place.own["shore"] = []
	place.own["lilies"] = []
	for one: Array in LILIES:
		var shut: bool = one[2] and not lake
		if one[2] and place.state.has("rows"):     # (the ways of the boat lie there)
			continue
		var node := place.put("glow_bud" if shut else "glow_lily", Vector3(one[0].x, WATER + 0.02, one[0].y), one[1], one[0].x) as Node3D
		place.own["lilies"].append([node, shut])
	for k in LAMPS.size() if walk else 0:
		lamp(place, k)
	for k in SHORE.size() if lake else 0:
		shore(place, k)
	if cave:
		place.add_glow(CAVE + Vector3(0.0, 1.4, -1.4), Vector2(6.4, 5.0), Color("58C8FF"), false, null, 0.75)
	# the boat with flowers of 3.22: by the pavilion, then before the cave
	if not place.state.has("rows"):
		var mine := CAVE + Vector3(-2.7, 0.0, 4.4) if lake else HOUSE + Vector3(-1.2, 0.0, -3.6)
		place.own["skiff"] = skiff(place, Vector3(mine.x, -0.42, mine.z), 0.3)
		stage.call("bob", place.own["skiff"], 0.04, 0.8)
	for one: Vector3 in [HOUSE + Vector3(0.0, 2.2, 0.6), HOUSE + Vector3(-1.5, 2.2, -0.2), HOUSE + Vector3(1.5, 2.2, -0.2)] if walk else []:
		place.add_glow(one, Vector2(2.2, 2.2), GOLDEN, false, null, 0.7)
	place.put("glow_lantern", LANTERN, 1.0)
	place.own["prism"] = place.put("glow_prism", LANTERN + Vector3(0.0, 1.25, 0.0), 0.9)
	place.own["shine"] = []
	great_light(place, 1.0 if great else 0.0)
	flies(place, 26)
	place.own["cheer"] = func() -> void:       # (a right answer in the great revision of 3.22 lights the next lamp before the cave)
		if walk and not lake and (place.own["shore"] as Array).size() < SHORE.size():
			shore(place, (place.own["shore"] as Array).size())
			AudioManager.play_ui_sound(AudioManager.ui_open)


## Fire flies: many small lights that come and go, and five one sees near.
static func flies(place: Node3D, many: int) -> void:
	var spots: Array = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for k in many:
		spots.append(Vector3(rng.randf_range(-15.0, 16.0), rng.randf_range(0.6, 3.6), rng.randf_range(-5.0, 8.0)))
	for k in 12:
		spots.append(TREE + Vector3(rng.randf_range(-5.0, 5.0), rng.randf_range(3.0, 9.0), rng.randf_range(2.4, 5.0)))
	place.own["swarm"] = place.add_glows(spots, 0.6)


## One fire fly with its light; whoever makes it moves it.
static func fly(place: Node3D, at: Vector3, size: float = 1.0) -> Node3D:
	var one := Node3D.new()
	one.position = at
	place.add_child(one)
	place.put("glow_fly", Vector3.ZERO, size, 0.4, one)
	place.add_glow(Vector3.ZERO, Vector2.ONE * 1.5 * size, Color("FFE27A"), false, one, 0.8)
	return one


## The time of day: 0 sunset .. 1 night (never quite dark).
static func hour(place: Node3D, f: float) -> void:
	var stage: Control = place.stage
	place.own["hour"] = f
	stage.call("set_mood", "evening")
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("6E58B8").lerp(Color("1C2260"), f)
	sky.sky_horizon_color = Color("FFB08A").lerp(Color("6A55B4"), f)
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("5B5A8E").lerp(Color("23285C"), f)
	stage.sun.light_color = Color("FFC593").lerp(Color("B8BEFF"), f)
	stage.sun.light_energy = lerpf(0.95, 0.55, f)
	var env: Environment = stage.env
	env.ambient_light_color = Color(0.86, 0.74, 0.86).lerp(Color(0.56, 0.60, 0.94), f)
	env.ambient_light_energy = lerpf(0.85, 0.90, f)
	env.fog_light_color = Color("E9A6A0").lerp(Color("5A50A0"), f)
	(place.sea as ShaderMaterial).set_shader_parameter("deep", Color("3A5CA4").lerp(Color("16205E"), f))
	(place.sea as ShaderMaterial).set_shader_parameter("middle", Color("4C84B4").lerp(Color("204A8C"), f))
	(place.sea as ShaderMaterial).set_shader_parameter("shallow", Color("6CC4D0").lerp(Color("2F6FB0"), f))


static func lamp(place: Node3D, k: int) -> void:
	place.own["lamps"].append(place.add_glow(LAMPS[k] + Vector3(0.0, 0.0, 0.12), Vector2(2.2, 2.2), GOLDEN, false, null, 0.95))
	place.add_glow(Vector3(LAMPS[k].x, WATER + 0.07, LAMPS[k].z + 0.6), Vector2(1.3, 2.4), GOLDEN, true, null, 0.35)      # (it lies on the water)


static func shore(place: Node3D, k: int) -> void:
	place.own["shore"].append(place.add_glow(SHORE[k] + Vector3(0.0, 1.55 if k in [0, 3] else 1.2, 0.15), Vector2(2.2, 2.2), GOLDEN, false, null, 0.95))


## Lily k opens.
static func bloom(place: Node3D, k: int) -> void:
	var one: Array = place.own["lilies"][k]
	if not one[1]:
		return
	one[1] = false
	var old := one[0] as Node3D
	var fresh := place.put("glow_lily", old.position, old.scale.x, old.rotation.y) as Node3D
	var full := fresh.scale
	fresh.scale = Vector3(full.x * 0.3, full.y * 1.6, full.z * 0.3)
	fresh.create_tween().tween_property(fresh, "scale", full, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	place.add_glow(old.position + Vector3(0.0, 0.4, 0.1), Vector2(1.6, 1.6), Color("FFD98A"), false, null, 0.5)
	place.sparkle(old.position + Vector3(0.0, 0.6, 0.0), 8)
	old.queue_free()
	one[0] = fresh


## The small boat painted with flowers.
static func skiff(place: Node3D, at: Vector3, turn: float) -> Node3D:
	var boat := Node3D.new()
	boat.position = at
	boat.rotation.y = turn
	place.add_child(boat)
	place.put("town_rowboat", Vector3.ZERO, 0.72, 0.0, boat)
	for one: Array in [[-0.5, 0.5], [0.5, 0.5], [-0.5, -0.4], [0.5, -0.4]]:
		place.put("glow_lily", Vector3(one[0], 0.42, one[1]), 0.24, one[0], boat)
	return boat


## The great lantern in the tree: 0 dark .. 1 it shines over the whole lagoon.
static func great_light(place: Node3D, f: float) -> void:
	var lights: Array = place.own["shine"]
	if lights.is_empty() and f > 0.0:
		lights.append(place.put("glow_glass", LANTERN, 1.0))
		(lights[0] as Node3D).visible = f > 0.3
		lights.append(place.add_glow(LANTERN + Vector3(0.0, 1.2, 0.5), Vector2(5.0, 5.0), Color("FFD36E"), false, null, 1.0))
		lights.append(place.add_glow(LANTERN + Vector3(0.0, 1.2, 0.4), Vector2(13.0, 13.0), Color("FFB84A"), false, null, 0.55))
		lights.append(place.add_glow(LANTERN + Vector3(0.0, 1.25, 0.7), Vector2(1.8, 1.8), Color("8FE0FF"), false, null, 1.0))
		lights.append(place.add_glow(Vector3(6.0, WATER + 0.06, 0.6), Vector2(7.0, 9.0), Color("FFB84A"), true, null, 0.45))
	for k in range(1, lights.size()):
		((lights[k] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("strong", float((lights[k] as Node).get_meta("strong")) * f)
	if lights.size() > 0:
		(lights[0] as Node3D).visible = f > 0.3
	if f > 0.0:                            # (and all grows a little lighter with it)
		(place.stage.env as Environment).ambient_light_color = Color(0.56, 0.60, 0.94).lerp(Color(0.92, 0.80, 0.84), 0.7 * f)


## Where one stands on the wooden walk: f 0 at the bank .. 1 at the pavilion.
static func on_walk(f: float) -> Vector3:
	var at := clampf(f, 0.0, 1.0) * (WALK.size() - 1)
	var k := mini(int(at), WALK.size() - 2)
	var p := WALK[k].cubic_interpolate(WALK[k + 1], WALK[maxi(0, k - 1)], WALK[mini(WALK.size() - 1, k + 2)], at - k)
	return Vector3(p.x, DECK, p.y)


## On the stair round the tree: f 0 below .. 1 on the deck.
static func on_stair(f: float) -> Vector3:
	var a := deg_to_rad(-120.0 - 296.0 * f)
	return TREE + Vector3(3.25 * cos(a), 5.2 * f, -3.25 * sin(a))


static func live(place: Node3D, t: float) -> void:
	if place.own.has("swarm"):
		(place.own["swarm"] as Node3D).position = Vector3(0.5 * sin(t * 0.31), 0.28 * sin(t * 0.53), 0.4 * cos(t * 0.27))


const GONE := [0.08, 0.47, 0.73, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
