extends "res://scripts/learning/activities/place_stage.gd"
## GardenStage - a village garden with a path that parts and comes together again, four times
## (FORKS): by night with lanterns and fireflies (level 1.7), by day under mango trees
## (levels 1.10, 1.11 and 1.16). Land and soft shadows are painted: plan.py garden.

const DIR := "res://assets/premium/garden/"
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
## Where the path parts (z); it comes together at the next one, STEP further.
const FORKS: Array[float] = [11.0, 3.0, -5.0, -13.0]
const STEP := 8.0
const WIDE := 2.9

const PLACES := [
	["nature", "mango", -8.6, 9.6, 1.5, 0.4, 2.7], ["nature", "mango", 8.8, 8.0, 1.55, 1.9, 2.7], ["nature", "mango", -8.8, -0.6, 1.55, 2.4, 2.7], ["nature", "mango", 9.0, -2.2, 1.5, 0.9, 2.7],
	["nature", "mango", -8.4, -10.4, 1.6, 1.2, 2.7], ["nature", "mango", 8.6, -11.6, 1.55, 3.0, 2.7], ["nature", "krishnachura", -14.6, -16.4, 1.6, 2.4, 2.7], ["nature", "mango", 14.8, 3.4, 1.7, 0.2, 2.7], ["nature", "mango", -15.2, 4.4, 1.7, 1.7, 2.7],
	["nature", "banana", -5.9, 13.0, 1.15, 0.3, 1.4], ["nature", "banana", 6.2, 12.4, 1.1, 1.3, 1.4], ["nature", "banana", 13.2, -7.2, 1.25, 2.1, 1.4], ["nature", "banana", -13.0, -5.4, 1.25, 0.9, 1.4],
	["nature", "coconut", -11.8, -19.6, 1.25, 2.6, 1.5], ["nature", "coconut_b", 12.4, -18.6, 1.25, 0.2, 1.5], ["nature", "bamboo", 17.4, -12.6, 1.4, 0.5, 2.0],
	["nature", "bush_pink", -0.7, 7.3, 1.0, 0.7, 1.0], ["nature", "bush_hibiscus", 0.8, 6.4, 0.95, 1.2, 1.0], ["nature", "bush_hibiscus", -0.6, -1.4, 1.0, 1.9, 1.0], ["nature", "bush_pink", 0.8, -0.6, 0.9, 0.4, 1.0],
	["nature", "bush_pink", 0.0, -9.2, 1.05, 2.0, 1.0], ["nature", "bush", -0.9, -8.2, 0.8, 0.4, 0.9], ["nature", "bush_hibiscus", 0.2, -17.0, 1.0, 0.8, 1.0],
	["nature", "bush_pink", -5.4, 5.2, 0.95, 1.1, 1.0], ["nature", "bush_hibiscus", 5.5, 4.4, 0.95, 2.2, 1.0], ["nature", "bush_hibiscus", -5.4, -4.2, 0.95, 0.5, 1.0], ["nature", "bush_pink", 5.4, -5.6, 1.0, 1.5, 1.0], ["nature", "bush_pink", -5.2, -13.6, 0.95, 0.5, 1.0], ["nature", "bush", 5.4, -14.4, 1.0, 1.5, 1.0],
	["nature", "fern", -4.6, 12.0, 0.9, 0.4, 0.5], ["nature", "fern", 4.7, 3.2, 0.9, 1.4, 0.5], ["nature", "taro", 4.6, 11.4, 0.85, 0.3, 0.6], ["nature", "taro", -4.6, -4.4, 0.9, 1.3, 0.6],
	["village", "fence", -6.4, 7.6, 1.0, 1.50, 0.7], ["village", "fence", 6.6, 6.4, 1.0, 1.62, 0.7], ["village", "fence", -6.5, -1.6, 1.0, 1.55, 0.7], ["village", "fence", 6.6, -3.2, 1.0, 1.60, 0.7], ["village", "fence", -6.5, -11.0, 1.0, 1.55, 0.7], ["village", "fence", 6.5, -12.0, 1.0, 1.60, 0.7],
	["village", "lantern_post", -1.0, 6.2, 1.05, 0.0, 0.4], ["village", "lantern_post", 1.0, -2.2, 1.05, 3.1, 0.4], ["village", "lantern_post", -1.0, -10.4, 1.05, 0.0, 0.4], ["village", "lantern_post", 1.0, -18.2, 1.05, 3.1, 0.4],
	["village", "house_mud_a", -10.6, -22.8, 1.15, 0.45, 3.0], ["village", "house_tin_a", 9.6, -23.6, 1.15, -0.35, 3.0], ["village", "clay_pots", 4.9, -8.4, 0.95, 0.4, 0.8], ["village", "clay_pots", -4.9, 2.0, 0.9, 1.6, 0.8], ["village", "haystack", 14.6, -20.6, 1.2, 0.0, 1.5],
	["village", "flower_bed", -7.6, 3.2, 1.0, 1.5, 0.0], ["village", "flower_bed", 7.7, 1.8, 1.0, 1.6, 0.0],
]
const PATHS := [
	[[[0.0, 18.0], [0.0, 11.0]], 0.95],
	[[[0.0, 11.0], [-1.4, 9.9], [-2.7, 8.3], [-2.9, 7.0], [-2.7, 5.7], [-1.4, 4.1], [0.0, 3.0]], 0.80], [[[0.0, 11.0], [1.4, 9.9], [2.7, 8.3], [2.9, 7.0], [2.7, 5.7], [1.4, 4.1], [0.0, 3.0]], 0.80],
	[[[0.0, 3.0], [-1.4, 1.9], [-2.7, 0.3], [-2.9, -1.0], [-2.7, -2.3], [-1.4, -3.9], [0.0, -5.0]], 0.80], [[[0.0, 3.0], [1.4, 1.9], [2.7, 0.3], [2.9, -1.0], [2.7, -2.3], [1.4, -3.9], [0.0, -5.0]], 0.80],
	[[[0.0, -5.0], [-1.4, -6.1], [-2.7, -7.7], [-2.9, -9.0], [-2.7, -10.3], [-1.4, -11.9], [0.0, -13.0]], 0.80], [[[0.0, -5.0], [1.4, -6.1], [2.7, -7.7], [2.9, -9.0], [2.7, -10.3], [1.4, -11.9], [0.0, -13.0]], 0.80],
	[[[0.0, -13.0], [-1.4, -14.1], [-2.7, -15.7], [-2.9, -17.0], [-2.7, -18.3], [-1.4, -19.9], [0.0, -21.0]], 0.80], [[[0.0, -13.0], [1.4, -14.1], [2.7, -15.7], [2.9, -17.0], [2.7, -18.3], [1.4, -19.9], [0.0, -21.0]], 0.80],
	[[[0.0, -21.0], [0.0, -26.0]], 0.95],
]
const YARDS := [[0.0, 11.4, 1.7], [0.0, 3.2, 1.6], [0.0, -4.8, 1.6], [0.0, -12.8, 1.6], [0.0, -21.0, 1.9]]
const DAPPLE := [[-7.6, 8.4, 4.4], [8.0, 6.8, 4.4], [-7.8, -1.8, 4.6], [8.2, -3.4, 4.4], [-7.4, -11.6, 4.8]]

var by_night: bool = false
var fair: bool = false               # flags and tents far away (the way to the fair)


static func build(into: Control, night_: bool = false, fair_: bool = false) -> Node3D:
	var garden := new() as Node3D
	garden.name = "Garden"
	garden.set("stage", into)
	garden.set("by_night", night_)
	garden.set("fair", fair_)
	into.world.add_child(garden)
	garden.call("_fill")
	return garden


## The middle of the path from a fork to the next one, by the left (-1) or the right (1): 0..1.
static func way(fork: int, side: float, f: float) -> Vector3:
	return Vector3(side * WIDE * pow(sin(PI * clampf(f, 0.0, 1.0)), 0.72), 0.0, FORKS[fork] - STEP * f)


func ground(_x: float, z: float) -> float:
	return 0.9 * smoothstep(-9.0, -17.0, z)


func _fill() -> void:
	view = [Vector3(0.0, 2.9, 18.6), Vector3(0.0, 1.2, 6.0), 44.0]
	morning("morning")
	stage.sun.light_color = Color("FFEAC4")
	add_land(DIR + "T_Land.png")
	add_places(PLACES)
	_grass()
	stage.call("_add_woods")
	if not by_night:
		stage.call("add_clouds", 5, 13.0, -48.0)
		_mangoes()
	if fair:
		for k in 3:
			put("fair_tent", Vector3([-4.6, 1.2, 6.0][k], ground(0, -30.0), -31.0 - 2.0 * (k % 2)), 1.5, 0.3 * k)
		put("bunting", Vector3(-3.2, 0.9, -25.0), 1.15, 1.57)
		put("bunting", Vector3(4.4, 0.9, -26.0), 1.15, 1.45)
	stage.call("join_still")
	life = Animals.new()
	life.name = "Life"
	life.set("painted_shadows", true)
	add_child(life)
	if not by_night:
		for k in (1 if _low else 3):
			life.call("add", "butterfly", Vector3(-4.4, 1.0, 5.0 - 8.0 * k), "flit", {"size": 0.8, "tint": [Color("FFD25A"), Color("FF9FC4"), Color("8FD0FF")][k], "flowers": [Vector3(-0.7, 1.2, 7.3 - 8.0 * k), Vector3(4.8, 1.0, 4.4 - 8.0 * k), Vector3(-4.8, 1.0, 5.2 - 8.0 * k)]})
	life.call("ready_up")
	add_effects()
	if by_night:
		_night()


func _grass() -> void:
	var map := (load(DIR + "T_Land.png") as Texture2D).get_image()
	if map.is_compressed():
		map.decompress()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var kinds := ["grass_a", "grass_b", "grass_a", "flower_yellow", "grass_a", "flower_red", "grass_b", "flower_pink", "grass_a", "flower_purple"]
	var k := 0
	for i in 1500:
		var p := Vector3(rng.randf_range(-7.5, 7.5), 0.0, rng.randf_range(-22.0, 15.0))
		var at := Vector2((p.x - LAND_BOX.x) / LAND_BOX.z, (p.z - LAND_BOX.y) / LAND_BOX.z)
		if map.get_pixel(int(at.x * map.get_width()), int(at.y * map.get_height())).r > 0.08:
			continue
		p.y = ground(p.x, p.z) - 0.04
		(stage.call("add_nature", kinds[k % kinds.size()], p, rng.randf_range(0.6, 1.0), rng.randf() * TAU) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		k += 1
		if k >= (90 if _low else 210):
			return


## Ripe mangoes in the crowns by the path, all one draw.
func _mangoes() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = PremiumMeshes.get_mesh("fruit_mango")
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for one: Array in PLACES:
		if one[1] != "mango":
			continue
		for k in 9:
			var a := rng.randf() * TAU
			var r := rng.randf_range(1.0, 1.75) * float(one[4])
			spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.65, 0.95)), Vector3(float(one[2]) + cos(a) * r, ground(0, one[3]) + rng.randf_range(1.75, 2.5) * float(one[4]), float(one[3]) + sin(a) * r)))
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = PremiumMeshes.get_material()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _night() -> void:
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.46, 0.54, 0.80)
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0010
	stage.sun.light_energy = 0.42
	add_stars(self)
	(add_glow(Vector3(7.0, 13.0, -44.0), Vector2(9.0, 9.0), Color(1.0, 0.96, 0.80, 0.42)).material_override as ShaderMaterial).set_shader_parameter("disc", 1.0)
	var spots: Array = []
	for one: Array in PLACES:
		var at := Vector3(one[2], ground(one[2], one[3]), one[3])
		if one[1] == "lantern_post":
			var arm := Basis(Vector3.UP, one[5]) * Vector3(0.62, 0.0, 0.0)
			add_glow(at + arm + Vector3(0.0, 1.95, 0.0), Vector2(2.6, 2.6), Color(1.0, 0.72, 0.34, 0.85))
			add_glow(at + arm + Vector3(0.0, 0.05, 0.0), Vector2(6.0, 6.0), Color(1.0, 0.66, 0.30, 0.42), true)
		elif str(one[1]).begins_with("house"):
			add_glow(at + Vector3(0.0, 1.6, 2.4), Vector2(5.0, 3.4), Color(1.0, 0.62, 0.25, 0.5))
	for k in 22:
		spots.append(Vector3(5.2 * sin(k * 2.4), 0.8 + 1.3 * absf(sin(k * 1.7)), 12.0 - 1.5 * k))
	add_glows(spots, 0.30)


func _process(delta: float) -> void:
	super._process(delta)
