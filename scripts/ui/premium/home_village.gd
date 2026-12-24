extends Node
## HomeVillage - the living village behind the home screen. One calm 3D
## picture on a clear morning: a river winds round a green
## island with a cave; the maktab stands on the left bank, the mosque behind
## it, the fair and the playground on the right, paddy and far huts beyond.
## Small things always move: a duck with her ducklings, hens, a goat and her
## kid, a cow and her calf, birds, a leaping fish (_build_animals), ripples, a red sail, butterflies, the
## ferris wheel, pinwheels, swaying trees, drifting clouds, Doel, and the
## child's own hero waits on the near bank.
##
## Three places can be tapped (home_hub puts a round picture over each):
##   maktab  -> আমার কায়দা (the book)
##   field   -> খেলাঘর (the play corner)
##   road    -> the adventure map (the cave on the island)
## plus little surprises: a duck quacks and dives, Doel hops, the hero jumps.
##
## The land and the river's surface are models, painted by a map of the whole
## place (T_HomeMap). tools/blender/nature/home_plan.py holds the plan: move a
## building or a tree here and its soft shadow there. Cheap on purpose (2 GB
## phones): everything still is joined into a few meshes, grass and flowers
## are MultiMeshes, no lights but the sun, and Stage3D already draws at half
## size with no shadows on Low.

const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const Animals = preload("res://scripts/world/animals.gd")
const HOME_MAP := preload("res://assets/premium/nature/T_HomeMap.png")
## What the map covers: west edge, north edge, side (home_plan.py BOX).
const HOME_BOX := Vector3(-23.0, -29.0, 46.0)
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## Which way the hero faces (and turns back to after Doel spoke).
const HERO_YAW := -0.12

## Where the tappable places stand (their picture floats above).
const ANCHORS := {
	"maktab": Vector3(-6.1, 4.1, -3.0),
	"field": Vector3(9.05, 1.80, -7.0),
	"road": Vector3(-1.4, 3.1, -14.6),
}
## Where the camera stands, looks and how wide it sees: at home, and in front
## of a place before its page opens.
const HOME_VIEW := [Vector3(0.0, 5.7, 16.0), Vector3(0.15, 0.75, -4.0), 40.0]
const VISITS := {
	"maktab": [Vector3(-4.6, 2.9, 7.6), Vector3(-7.7, 1.9, -3.0), 38.0],
	"field": [Vector3(6.3, 3.0, 0.9), Vector3(9.7, 2.3, -8.0), 46.0],
	"road": [Vector3(0.6, 3.4, -1.8), Vector3(0.3, 2.1, -14.6), 38.0],
}
const WATER_Y := -0.26
## The ducks' bend of the river, and the way they swim round it.
const POND := Vector3(-4.9, WATER_Y, 5.6)
const POND_SIZE := Vector2(3.0, 2.8)
const DUCK_WAY := [Vector2(-5.0, 7.5), Vector2(-4.2, 6.7), Vector2(-3.4, 5.8), Vector2(-2.7, 5.0), Vector2(-2.1, 4.2), Vector2(-2.1, 3.4), Vector2(-2.9, 3.9), Vector2(-3.6, 4.7), Vector2(-4.3, 5.5), Vector2(-4.9, 6.3), Vector2(-5.3, 7.0)]
## Animals are drawn larger than life, like the child.
const ANIMAL_SCALE := 1.45
const PEOPLE_SCALE := 1.2
## From the cave over the bamboo bridge to the maktab's door.
const SCHOOL_WAY: Array[Vector3] = [Vector3(0.9, 1.30, -11.4), Vector3(0.1, 0.95, -10.45), Vector3(-0.35, 0.38, -10.0), Vector3(-1.15, 0.80, -9.4), Vector3(-1.95, 1.06, -8.8), Vector3(-2.75, 1.13, -8.2),
	Vector3(-3.55, 1.06, -7.6), Vector3(-4.35, 0.80, -7.0), Vector3(-5.15, 0.28, -6.4), Vector3(-5.45, 0.0, -5.6), Vector3(-5.2, 0.0, -3.2), Vector3(-6.0, 0.0, -0.4), Vector3(-6.85, 0.0, 0.05), Vector3(-7.25, 0.55, -0.85), Vector3(-7.9, 0.6, -2.3)]
## Doel on its rock looks at the child on the screen, half toward the hero.
const DOEL_YAW := -1.05
const HERO_AT := Vector3(3.6, 0.0, 5.4)
const HERO_SCALE := 1.7
## The rice (home_plan.py PADDY): x, z, 0 green, 1 golden, 2 young.
const PADDY := [[12.4, 0.2, 1], [15.2, -0.1, 0], [9.5, 3.0, 1], [12.7, 2.5, 2], [15.5, 2.2, 1], [10.4, 5.1, 0], [13.2, 4.8, 1], [16.0, 4.5, 0]]
const WHEEL_AT := Vector3(13.4, 0.0, -9.6)
const WHEEL_SCALE := 0.62

var stage: Control
var hero: Node3D
var doel: Node3D
var t: float = 0.0
var _at: String = ""        # the place the camera is at or goes to
var _near: float = 0.0      # 0 at home, 1 at that place
var _walk: Tween
var animals: Node3D
var _swimmers: Array[Dictionary] = []   # the duck and her ducklings
var _flowers: Array[Vector3] = []       # where butterflies may land
var _fish: Dictionary = {}
var _ripples: Array = []      # [node, age]
var _clouds: Array[Node3D] = []
var _ripple_wait: float = 0.6
var _doel_from: Vector3
var _doel_to: Vector3
var _doel_f: float = 1.0
var _doel_rest: float = 9.0
var _doel_spot: int = 0
var _hero_busy: float = 0.0
var _swing: Node3D
var _ball: Node3D
var _ball_v: Vector3 = Vector3.ZERO
var _sail: Node3D
var _smoke: Array[MeshInstance3D] = []
var _tops: Array[Node3D] = []   # pinwheels
var _nouka: Node3D
var _wakes: MultiMeshInstance3D   # rings and wakes: the swimmers, then 2 boats
const DOEL_SPOTS: Array[Vector3] = [
	Vector3(-3.6, 1.42, -5.9),    # the bridge's post
	Vector3(-6.7, 1.45, -0.55),   # by the maktab's steps
	Vector3(2.0, 0.56, 6.3),      # the rock near the hero
	Vector3(9.2, 4.75, -8.3),     # the tent's top
]


func setup(target: Control) -> void:
	stage = target
	stage.callv("look", HOME_VIEW)
	stage.call("set_mood", "clear")
	# Morning sun from the left, over the child's shoulder.
	stage.sun.rotation_degrees = Vector3(-44.0, -42.0, 0.0)
	stage.sun.directional_shadow_max_distance = 46.0
	_build_land()
	_build_far()
	_build_left_bank()
	_build_island()
	_build_fair()
	_build_playground()
	_build_river()
	_build_trees()
	_build_meadow()
	_build_life()
	_build_animals()
	stage.call("join_still", self)


# =============================================================================
# Building
# =============================================================================

func _put(kind: String, pos: Vector3, s: float = 1.0, yaw: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	return stage.call("add_village", kind, pos, s, yaw, parent) as MeshInstance3D


func _plant(kind: String, pos: Vector3, s: float = 1.0) -> MeshInstance3D:
	return stage.call("add_nature", kind, pos, s, pos.x * 1.7 + pos.z) as MeshInstance3D


## Banks, island and hills are one model, painted by the map; the water another.
func _build_land() -> void:
	for part: Array in [["home_land", NatureMeshes.ground_material(HOME_MAP, HOME_BOX)],
			["home_water", NatureMeshes.water_material(HOME_MAP, HOME_BOX, stage.env.fog_light_color)]]:
		var node := MeshInstance3D.new()
		node.mesh = NatureMeshes.get_mesh(part[0])
		node.material_override = part[1]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.world.add_child(node)


## The far bank: huts, trees, two rows of woods in the haze, clouds.
func _build_far() -> void:
	_put("mosque_low", Vector3(-8.6, 0, -27.4), 1.25, 0.3)
	_put("house_mud_b_low", Vector3(8.5, 0, -27.0), 1.0, -0.3)
	_put("house_tin_a_low", Vector3(17.5, 0, -30.5), 1.0, -0.45)
	_put("haystack", Vector3(-15.4, 0, -26.8), 0.9)
	_put("haystack", Vector3(12.8, 0, -28.4), 0.8)
	for entry in [["coconut", -15.6, -29.6], ["taal", 4.4, -29.0], ["mango", -2.4, -30.0], ["tree_round", 13.5, -33.0],
			["krishnachura", 22.5, -31.0], ["bamboo", -20.0, -29.0], ["coconut_b", 6.0, -31.0], ["coconut", 25.5, -33.0],
			["tree_round", -25.0, -34.0], ["coconut", -12.2, -33.0], ["mango", 29.0, -34.0], ["tree_tall", -31.0, -36.0], ["tree_tall", 1.6, -35.0]]:
		_plant(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), 1.15)
	for k in 14:
		var far := k % 2
		var line := _plant("treeline", Vector3(-52.0 + 8.0 * float(k), 0.6 + 1.6 * float(far), -42.0 - 9.0 * float(far)), 1.25 + 0.2 * float(far))
		line.rotation.y = 0.0
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 4:
		var puff := stage.call("add_mesh", PlaceStage.model("soft_cloud", "res://assets/premium/games/"), Vector3(8.5, 3.0, -27.3), 0.4, 0.0) as MeshInstance3D
		puff.material_override = stage.call("plain", Color(1, 1, 1, 0.55))
		puff.set_meta("k", k)
		_smoke.append(puff)
	for k in 6:
		var cloud := MeshInstance3D.new()
		cloud.mesh = NatureMeshes.cloud_mesh(k)
		cloud.position = Vector3(-46.0 + 18.0 * float(k), 9.0 + 4.0 * float(k % 3), -70.0 - 2.0 * float(k))
		cloud.scale = Vector3(3.2, 3.2, 1.0) * (0.8 + 0.25 * float((k * 2) % 3))
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cloud.set_meta("speed", 0.35 + 0.15 * float(k % 3))
		stage.world.add_child(cloud)
		_clouds.append(cloud)


## The maktab with its veranda, two homes behind it, the dock.
func _build_left_bank() -> void:
	_put("maktab", Vector3(-8.2, 0, -3.0), 1.0, 0.42)
	_put("house_mud_a_low", Vector3(-13.4, 0, -12.6), 1.0, 0.45)
	_put("house_tin_d_low", Vector3(-19.5, 0, -4.0), 1.0, 0.9)
	_put("well", Vector3(-12.6, 0, -4.6), 0.75, 0.5)
	# The board by the steps: the first letters of the Qaida.
	var board := _put("letter_board", Vector3(-10.7, 0, 0.9), 0.95, 0.5) as Node3D
	var label := Label3D.new()
	label.text = "ا ب ت"
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
	label.font_size = 112
	label.pixel_size = 0.004
	label.modulate = Color("1E3A2A")
	label.outline_size = 0
	label.position = Vector3(0, 1.11, 0.075)
	board.add_child(label)
	_put("dock", Vector3(-6.3, 0.0, 3.2), 0.8, 0.95)


## The island: a bamboo bridge, the winding path, the cave with its flag.
func _build_island() -> void:
	_put("bridge_bamboo", Vector3(-2.75, 0.05, -8.2), 1.0, 0.64)
	_put("cave_hill", Vector3(0.4, 1.2, -17.4), 1.0)
	for spot in [[-2.2, 0.5, -12.4, 1.1], [3.0, 0.5, -11.6, 1.0], [-3.4, 0.6, -15.0, 1.3], [4.2, 0.6, -14.6, 1.2], [1.9, 0.1, -7.6, 1.0]]:
		_plant(["rock_a", "rock_b", "rock_c"][int(float(spot[3]) * 10.0) % 3], Vector3(float(spot[0]), float(spot[1]), float(spot[2])), float(spot[3]))
	for spot in [["fern", -1.5, 1.35, -13.6, 0.8], ["bush_pink", 2.6, 1.25, -12.4, 0.8], ["bush", -1.9, 1.3, -15.6, 1.0], ["taro", 1.4, 0.5, -9.0, 0.9], ["bush", 3.2, 1.3, -15.6, 0.9], ["fern", -0.9, 0.9, -11.2, 0.7]]:
		_plant(str(spot[0]), Vector3(float(spot[1]), float(spot[2]), float(spot[3])), float(spot[4]))


## The fair on its sandy yard: wheel, striped tent, stalls, pinwheels.
func _build_fair() -> void:
	_put("wheel_stand", WHEEL_AT, WHEEL_SCALE, -0.3)
	var wheel := _put("wheel", WHEEL_AT + Vector3(0, 7.2 * WHEEL_SCALE, 0), WHEEL_SCALE, -0.3)
	stage.call("spin", wheel, Vector3.FORWARD, 0.22)
	_put("fair_tent", Vector3(9.2, 0, -8.3), 1.0, -0.15)
	_put("stall", Vector3(6.9, 0, -5.6), 0.62, 0.3)
	_put("stall_c", Vector3(13.4, 0, -5.0), 0.62, -0.5)
	for spot: Vector3 in [Vector3(9.2, 0, -4.5), Vector3(10.9, 0, -4.4)]:
		_put("pinwheel_pot", spot, 1.15)
		var top := _put("pinwheel", spot + Vector3(0, 1.55, 0.06), 1.3)
		stage.call("spin", top, Vector3.FORWARD, 1.6 + 0.5 * float(_tops.size()))
		_tops.append(top)
	_put("flags", Vector3(6.6, 0, -10.9), 0.95, -PI * 0.5)
	for k in 5:
		if k != 1:
			_put("fence", Vector3(5.6 + 2.3 * float(k), 0, -2.5 - 0.10 * float(k * k)), 0.95, 0.02 + 0.08 * float(k))


## The playground (মাঠ) by the road: a swing, a slide, a seesaw and a ball.
func _build_playground() -> void:
	var frame := _put("swing_frame", Vector3(17.2, 0, -7.4), 1.0, -0.4)
	_swing = Node3D.new()
	_swing.position = Vector3(0, 2.36, 0)
	frame.add_child(_swing)
	_put("swing_seat", Vector3.ZERO, 1.0, 0.0, _swing)
	_put("slide", Vector3(17.6, 0, -3.8), 1.0, -2.6)
	var ball_st := SurfaceTool.new()
	ball_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props3D._ball(ball_st, Vector3(0, 0.22, 0), Vector3(0.22, 0.22, 0.22), Color("FAFAFA"), 10, 6)
	Props3D._ball(ball_st, Vector3(0, 0.43, 0), Vector3(0.07, 0.03, 0.07), Color("E2373E"), 5, 2)
	ball_st.generate_normals()
	_ball = stage.call("add_mesh", ball_st.commit(), Vector3(11.4, 0, -3.6), 1.0) as Node3D


## Boats, ducks, lilies with shapla, rocks along the banks.
func _build_river() -> void:
	_sail = _put("sail_boat", Vector3(-0.9, WATER_Y + 0.12, 0.6), 0.62, 0.75)
	stage.call("bob", _sail, 0.04, 1.2)
	_nouka = _put("boat", Vector3(4.5, WATER_Y + 0.14, -10.2), 0.5, 2.1)
	stage.call("bob", _nouka, 0.03, 1.4, 1.0)
	_plant("lily", Vector3(-8.4, WATER_Y + 0.02, 9.6), 1.5)
	_plant("lily", Vector3(-6.6, WATER_Y + 0.02, 8.6), 1.1)
	_plant("lily", Vector3(2.9, WATER_Y + 0.02, -4.4), 1.0)
	for spot in [[-2.6, 9.2, 1.3], [-2.0, 6.0, 0.9], [0.4, 3.4, 0.9], [-9.9, 5.0, 1.0], [-11.6, 6.6, 1.3], [3.4, -1.6, 1.0], [4.6, -5.4, 0.9], [-1.9, -2.6, 0.9], [-4.2, -0.2, 0.8], [7.4, -11.6, 1.2]]:
		_plant(["rock_a", "rock_b", "rock_c"][absi(int(float(spot[0]) * 10.0)) % 3], Vector3(float(spot[0]), -0.1, float(spot[1])), float(spot[2]))
	# Doel's rock, beside the child.
	_plant("rock_b", Vector3(2.0, 0.0, 6.3), 0.85)
	# Reeds, wild taro, ferns and kash along the water.
	for spot in [["taro", -9.4, 6.9, 1.0], ["fern", -1.3, 6.6, 1.0], ["reed", -10.6, 4.4, 1.0], ["reed", -9.2, 3.9, 0.85], ["taro", -8.6, 4.6, 1.0], ["reed", 1.6, 3.0, 0.9], ["taro", 1.0, 3.9, 1.1], ["taro", 4.4, -2.2, 0.9], ["fern", 3.6, -0.7, 0.9],
			["reed", 5.7, -7.6, 0.9], ["taro", -2.7, -1.6, 0.9], ["fern", -3.5, -0.6, 0.8], ["reed", -2.3, -3.2, 0.8], ["kash", -6.4, -9.8, 0.9], ["kash", 8.2, -12.6, 1.0], ["reed", -1.6, 8.4, 1.0], ["fern", -0.6, 7.7, 0.9], ["reed", -8.6, -12.0, 0.9]]:
		_plant(str(spot[0]), Vector3(float(spot[1]), 0.0, float(spot[2])), float(spot[3]))


## Trees and bushes round the edges, framing the picture; the rice.
func _build_trees() -> void:
	for entry in [["banana", -4.7, -5.0, 0.8], ["mango", -14.2, 0.8, 1.05], ["krishnachura", -11.8, -7.6, 0.95],
			["coconut", -18.0, -12.0, 1.1], ["bamboo", -18.6, -8.0, 1.0], ["banana", 11.2, 9.0, 0.95], ["jackfruit", 17.6, -12.6, 1.1],
			["mango", 21.0, -7.6, 1.05], ["coconut", 11.8, -14.6, 0.9], ["coconut_b", 3.6, -13.2, 0.75], ["banana", -2.9, -16.6, 0.7],
			["jackfruit", 19.5, 1.5, 1.1], ["tree_round", -16.8, -3.0, 1.0], ["coconut_b", -14.5, -17.5, 1.0], ["taal", 15.4, -15.6, 1.0]]:
		_plant(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), float(entry[3]))
	for entry in [["bush_hibiscus", -11.4, 2.9, 1.2], ["bush_pink", -5.0, -7.7, 0.9], ["bush", 7.6, -13.4, 1.1], ["bush_pink", -10.6, -5.2, 1.0], ["bush", 16.0, -11.0, 1.2],
			["bush_hibiscus", 5.9, 9.6, 1.0], ["bush", 7.4, -9.9, 1.0], ["bush_pink", 7.9, 7.6, 0.8], ["bush_pink", -4.6, 1.2, 0.8], ["bush_hibiscus", 4.9, 0.9, 0.9], ["fern", 9.0, 8.4, 1.1], ["bush", -13.2, -2.0, 1.1]]:
		_plant(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), float(entry[3]))
	for field: Array in PADDY:
		var rice := _plant("rice_b" if int(field[2]) == 1 else "rice_a", Vector3(float(field[0]), 0.0, float(field[1])))
		rice.rotation.y = 0.0
		rice.scale = Vector3(1.0, 0.45 if int(field[2]) == 2 else 0.95, 1.0)


## Grass tufts and flowers all over, one MultiMesh each.
func _build_meadow() -> void:
	var low: bool = GraphicsSettings.get_level() == "low"
	_scatter("grass_a", 170 if low else 420, Rect2(-15, -9, 33, 22), 0.75, 1.25, 5)
	_scatter("grass_b", 60 if low else 150, Rect2(-14, -8, 30, 20), 0.7, 1.1, 6)
	var flowers := ["flower_red", "flower_yellow", "flower_purple", "flower_pink"]
	for i in flowers.size():
		_scatter(str(flowers[i]), 14 if low else 24, Rect2(-13, -5, 27, 15), 0.8, 1.15, 40 + i)


func _scatter(kind: String, count: int, area: Rect2, s_min: float, s_max: float, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = NatureMeshes.get_mesh(kind)
	var spots: Array[Transform3D] = []
	var family := Vector3.ZERO
	for k in count * 3:
		if spots.size() >= count:
			break
		# In little families of five, as grass grows.
		if k % 5 == 0:
			family = Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		var p := family + Vector3(rng.randf_range(-0.7, 0.7), 0, rng.randf_range(-0.6, 0.6))
		if _is_taken(p):
			continue
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, rng.randf_range(0.70, 1.45), 1.0) * rng.randf_range(s_min, s_max))
		spots.append(Transform3D(basis, p))
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		# From cool green to sun-dried, family by family.
		var dry := 0.5 + 0.5 * sin(spots[i].origin.x * 0.55 + 1.3 * sin(spots[i].origin.z * 0.4))
		mm.set_instance_color(i, Color(0.80, 0.90, 0.72).lerp(Color(1.0, 0.98, 0.80), dry) if kind.begins_with("grass") else Color.WHITE)
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)
	if kind.begins_with("flower"):
		for spot in spots:
			# The near ones, where a child sees who lands there.
			if spot.origin.z > 0.5 and absf(spot.origin.x) < 9.0:
				_flowers.append(spot.origin + Vector3(0, 0.40 * spot.basis.y.length(), 0))


## Keeps the scattered grass out of the river, off the paths, the buildings,
## the fair and the paddy ([x, z, radius] rounds along each; see land.py).
const TAKEN := [
	[-10.0, 11.5, 4.2], [-7.4, 8.2, 3.6], [-5.0, 5.4, 3.3], [-2.6, 2.6, 3.0], [-0.8, 0.0, 2.9], [0.9, -2.6, 2.9], [1.9, -5.1, 2.9], [2.9, -7.6, 3.0], [-0.9, -5.7, 2.5], [-2.7, -8.2, 2.5],
	[7.5, 11.0, 1.3], [6.8, 8.6, 1.3], [6.4, 6.2, 1.3], [7.0, 3.6, 1.3], [7.1, 1.0, 1.3], [7.2, -1.8, 1.4],
	[-8.6, 3.2, 1.0], [-7.2, 1.0, 1.0], [-5.7, -1.4, 1.0], [-5.0, -4.2, 1.0], [-8.2, -3.0, 3.6],
	[10.2, -6.3, 5.4], [6.6, -6.0, 2.2], [14.0, -6.3, 3.0], [9.7, 3.0, 1.7], [13.0, 0.2, 2.0], [15.6, 0.0, 2.0], [13.0, 2.6, 2.0], [15.8, 2.4, 2.0], [10.8, 5.2, 1.9], [13.4, 4.9, 2.0], [16.2, 4.6, 2.0],
	[3.6, 5.4, 0.9], [2.0, 6.3, 0.9],
]


func _is_taken(p: Vector3) -> bool:
	for round: Array in TAKEN:
		if Vector2(p.x - float(round[0]), p.z - float(round[1])).length() < float(round[2]):
			return true
	return false


## Who lives here. Low has the same families, with fewer little ones.
func _build_animals() -> void:
	var low: bool = GraphicsSettings.get_level() == "low"
	var k := ANIMAL_SCALE
	animals = Animals.new()
	animals.name = "Animals"
	stage.world.add_child(animals)
	# The duck leads her ducklings round the bend of the river.
	var way: Array[Vector3] = []
	for p: Vector2 in DUCK_WAY:
		way.append(Vector3(p.x, WATER_Y - 0.20 * k, p.y))
	var duck: Dictionary = animals.add("duck", way[0], "swim", {"size": k, "path": way, "pace": 0.42, "wait": 9.0, "along": 4.0})
	_swimmers.append(duck)
	for i in 2 if low else 4:
		_swimmers.append(animals.add("duckling", way[0] + Vector3(0, 0.12 * k, 0), "follow", {"size": k * (0.98 - 0.05 * float(i % 3)), "who": duck, "gap": 0.75 + 0.42 * float(i), "leads": i == 0,
			"aside": 0.13 * (1.0 if i % 2 == 0 else -1.0), "wet": true, "first": "swim"}))
	# A hen with chicks on the path, the rooster by the maktab.
	var hen: Dictionary = animals.add("hen", Vector3(6.2, 0.0, 5.5), "roam", {"size": k, "round": 0.8, "hungry": 0.8, "clips": ["flap", "eat"]})
	for i in 2 if low else 4:
		animals.add("chick", hen["pos"] + Vector3(0.5 - 0.35 * float(i), 0, 0.5), "follow", {"size": k * 0.95, "who": hen, "gap": 0.62 + 0.42 * float(i), "aside": 0.32 * (1.0 if i % 2 == 0 else -1.0), "leads": i == 0})
	animals.add("rooster", Vector3(-6.2, 0.0, 0.5), "roam", {"size": k, "round": 0.5, "clips": ["crow", "crow", "flap"], "yaw": 0.6})
	# The goat and her kid on the grass, the cow and her calf on the meadow by the rice.
	animals.add("goat", Vector3(-7.7, 0.0, 1.7), "roam", {"size": k, "round": 0.45, "hungry": 0.85, "yaw": 1.2})
	animals.add("kid", Vector3(-8.5, 0.0, 2.9), "roam", {"size": k, "round": 0.5, "clips": ["jump", "jump", "eat"], "yaw": 2.0})
	animals.add("cow", Vector3(9.3, 0.0, 0.0), "roam", {"size": k * 0.82, "round": 0.55, "hungry": 0.8, "clips": ["look"], "yaw": -1.0})
	animals.add("calf", Vector3(8.0, 0.0, 0.6), "roam", {"size": k * 0.85, "round": 0.35, "clips": ["look"], "yaw": -0.5})
	animals.add("cat", Vector3(-5.9, 0.36, 4.3), "stay", {"size": k, "clips": ["sit", "sit", "sit", "stretch"], "first": "sit", "yaw": 0.9})
	# Egrets by the water and in the rice; sparrows on the fence, the ground and the roofs.
	var egret_spots := [Vector3(3.7, -0.12, -2.3), Vector3(9.9, 0.05, 2.9), Vector3(-2.0, -0.1, -2.4), Vector3(12.6, 0.05, 0.4), Vector3(2.3, 0.0, 2.7)]
	for i in 1 if low else 2:
		animals.add("egret", egret_spots[i], "perch", {"size": k * 0.95, "spots": egret_spots, "rest": [9.0, 18.0], "glides": 0.7, "beat": 0.55, "pace": 2.6, "clips": ["idle", "idle", "eat"], "left": 6.0 + 7.0 * float(i)})
	var sparrow_spots := [Vector3(7.9, 0.95, -2.6), Vector3(9.2, 0.98, -2.65), Vector3(4.9, 0.0, 6.9), Vector3(5.4, 0.0, 7.5), Vector3(-10.7, 1.75, 0.9), Vector3(5.4, 0.0, 3.6), Vector3(12.5, 0.98, -3.2), Vector3(-4.3, 0.0, 0.4)]
	for i in 2 if low else 3:
		animals.add("sparrow", sparrow_spots[i], "perch", {"size": k * 0.85, "spots": sparrow_spots, "rest": [5.0, 12.0], "beat": 1.7, "pace": 4.2, "left": 3.0 + 2.3 * float(i), "clips": ["idle", "eat"]})
	# Butterflies land on the flowers, a fish leaps in the river.
	var colors := [Color("FF9A1F"), Color("F2609A"), Color("4FB6F2"), Color("FFE03A"), Color("B768D6")]
	for i in 3 if low else 4:
		animals.add("butterfly", _flowers[i * 3 % _flowers.size()], "flit", {"size": 1.1, "flowers": _flowers, "tint": colors[i]})
	_fish = animals.add("fish", Vector3(1.0, WATER_Y, -1.6), "leap", {"size": 1.25, "high": 1.15, "every": [6.0, 13.0], "wait": 3.0, "splash": _ring.bind(0.9),
		"spots": [[Vector3(0.7, WATER_Y, -1.2), Vector3(2.1, WATER_Y, -3.2)], [Vector3(2.6, WATER_Y, -4.2), Vector3(1.4, WATER_Y, -2.6)], [Vector3(-7.6, WATER_Y, 6.9), Vector3(-6.4, WATER_Y, 5.6)]]})
	_build_people(low)
	animals.ready_up()
	_wakes = NatureMeshes.ripples(_swimmers.size() + 2)
	stage.world.add_child(_wakes)


## A few people at their work, each in a place of their own. Low has one pupil instead of two.
func _build_people(low: bool) -> void:
	var k := PEOPLE_SCALE
	animals.add("boatman", Vector3.ZERO, "ride", {"size": k, "on": _sail, "at": Vector3(-1.75, 0.16, 0.0), "face": -42.0, "clips": ["row"], "first": "row"})
	animals.add("farmer", Vector3(8.55, 0.0, 2.75), "stay", {"size": k, "yaw": 0.1, "clips": ["harvest", "harvest", "harvest", "idle", "look"], "first": "harvest"})
	animals.add("shopkeeper", Vector3(8.15, 0.0, -4.5), "stay", {"size": k, "far": true, "yaw": 0.15, "clips": ["give", "talk", "look", "salam", "give"], "first": "give"})
	animals.add("student_girl", SCHOOL_WAY[0], "route", {"size": k, "far": true, "path": SCHOOL_WAY, "walk": "walk_book", "lag": 1.0, "tempo": 1.0})
	if not low:
		var beside: Array[Vector3] = []
		for p in SCHOOL_WAY:
			beside.append(p + Vector3(0.10, 0.0, 0.16))
		animals.add("student_boy", SCHOOL_WAY[0], "route", {"size": k, "far": true, "path": beside, "walk": "walk_book", "lag": 2.6, "tempo": 1.0})


## The hero on the near bank, Doel.
func _build_life() -> void:
	hero = stage.call("add_hero", HERO_AT, HERO_YAW, ["Wave", "Idle"] as Array[String], HERO_SCALE) as Node3D
	_hero_busy = 2.6  # waves hello, then the idle
	doel = stage.call("add_doel", DOEL_SPOTS[2], 3.15, DOEL_YAW) as Node3D
	_doel_from = DOEL_SPOTS[2]
	_doel_to = DOEL_SPOTS[2]
	_doel_spot = 2


# =============================================================================
# Life
# =============================================================================

func _process(delta: float) -> void:
	if stage == null:
		return
	t += delta
	_tick_ripples(delta)
	_tick_doel(delta)
	_tick_listening(delta)
	for cloud in _clouds:
		if is_instance_valid(cloud):
			cloud.position.x += float(cloud.get_meta("speed", 0.4)) * delta
			if cloud.position.x > 60.0:
				cloud.position.x = -60.0
	if _swing:
		_swing.rotation.x = 0.28 * sin(t * 1.6)
	if _sail:
		# The red sail goes slowly up and down the river.
		var f := 0.5 - 0.5 * cos(t * 0.09)
		_sail.position.x = lerpf(-1.7, 1.0, f)
		_sail.position.z = lerpf(1.5, -2.6, f)
		_sail.rotation.y = 0.99 + PI * (1.0 - smoothstep(-0.22, 0.22, sin(t * 0.09)))
	if _wakes:
		var ducks := _swimmers.size()
		for k in ducks + 2:
			var boat: Node3D = null if k < ducks else ([_sail, _nouka] as Array)[k - ducks]
			var pos: Vector3 = boat.position if boat else _swimmers[k]["pos"]
			# A model of a boat looks along +X, an animal along +Z.
			var yaw: float = boat.rotation.y if boat else float(_swimmers[k]["yaw"]) - PI * 0.5
			var size := (1.9 if k == 0 else 0.85) if k < ducks else (5.2 if k == ducks else 3.0)
			_wakes.multimesh.set_instance_transform(k, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(size, 1.0, size)), Vector3(pos.x, WATER_Y + 0.012 + 0.001 * float(k), pos.z)))
			_wakes.multimesh.set_instance_custom_data(k, Color(0.37 * float(k), 1.0 if k == ducks or k == 0 else 0.0, 0, 0))
	for puff in _smoke:
		var k := int(puff.get_meta("k"))
		var f := fmod(t * 0.18 + float(k) * 0.25, 1.0)
		puff.position = Vector3(8.5 + f * 1.4, 3.4 + f * 3.4, -27.3)
		puff.scale = Vector3.ONE * (0.16 + f * 0.48)
		(puff.material_override as StandardMaterial3D).albedo_color.a = 0.5 * (1.0 - f)
	if _ball and _ball_v.length() > 0.01:
		_ball.position += _ball_v * delta
		_ball.rotate_x(_ball_v.z * delta * 4.0)
		_ball_v = _ball_v.lerp(Vector3.ZERO, delta * 1.4)
	if _hero_busy > 0.0:
		_hero_busy -= delta
		if _hero_busy <= 0.0 and hero:
			stage.call("play_anim", hero, ["Idle"] as Array[String])


## While Doel speaks, its beak moves and the hero turns to look at it.
func _tick_listening(delta: float) -> void:
	var talking := VoiceLines.is_playing()
	if doel and doel.has_method("set_talking"):
		doel.call("set_talking", talking and _doel_f >= 1.0)
	if hero == null or not is_instance_valid(hero):
		return
	var want := HERO_YAW
	if talking and doel and _hero_busy <= 0.0:
		var to := doel.global_position - hero.global_position
		want = atan2(to.x, to.z)  # the model faces +Z
	hero.rotation.y = lerp_angle(hero.rotation.y, want, 1.0 - exp(-4.0 * delta))


func _tick_ripples(delta: float) -> void:
	_ripple_wait -= delta
	if _ripple_wait <= 0.0:
		_ripple_wait = randf_range(0.7, 1.6)
		var a := randf() * TAU
		_ring(POND + Vector3(cos(a) * POND_SIZE.x * 0.3 * randf(), 0.05, sin(a) * POND_SIZE.y * 0.3 * randf()), 0.5)
	for i in range(_ripples.size() - 1, -1, -1):
		var entry: Array = _ripples[i]
		var node: MeshInstance3D = entry[0]
		entry[1] = float(entry[1]) + delta
		var f := float(entry[1]) / 1.8
		if f >= 1.0 or not is_instance_valid(node):
			if is_instance_valid(node):
				node.queue_free()
			_ripples.remove_at(i)
			continue
		node.scale = Vector3.ONE * float(node.get_meta("s")) * lerpf(0.4, 2.4, f)
		(node.material_override as StandardMaterial3D).albedo_color.a = 0.6 * (1.0 - f)


func _ring(at: Vector3, s: float) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = Props3D.splash_ring()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 1, 1, 0.6)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = material
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = at
	ring.set_meta("s", s)
	stage.world.add_child(ring)
	_ripples.append([ring, 0.0])


## Doel rests a while, then flies (a hop in an arc) to another spot.
func _tick_doel(delta: float) -> void:
	if doel == null:
		return
	doel.set_meta("in_air", _doel_f < 1.0)
	if _doel_f < 1.0:
		_doel_f = minf(1.0, _doel_f + delta / 1.6)
		var f := _doel_f * _doel_f * (3.0 - 2.0 * _doel_f)
		var p := _doel_from.lerp(_doel_to, f)
		p.y += sin(f * PI) * (1.2 + 0.1 * _doel_from.distance_to(_doel_to))
		doel.position = p
		doel.rotation.y = atan2(_doel_to.x - _doel_from.x, _doel_to.z - _doel_from.z) - PI * 0.5
		doel.rotation.z = 0.2 * sin(t * 22.0)
		return
	doel.rotation.z = 0.0
	# Little head-bobs and tail flicks while resting.
	doel.position.y = _doel_to.y + 0.03 * maxf(0.0, sin(t * 5.0))
	if _doel_spot == 2:
		doel.rotation.y = lerp_angle(doel.rotation.y, DOEL_YAW + 0.18 * sin(t * 0.7), 1.0 - exp(-5.0 * delta))
	elif fmod(t, 3.0) <= 0.2:
		doel.rotation.y += 0.04
	_doel_rest -= delta
	if _doel_rest <= 0.0:
		fly_doel(2 if _doel_spot != 2 else [0, 1, 3][randi() % 3])


func fly_doel(spot: int) -> void:
	_doel_spot = spot
	_doel_from = doel.position
	_doel_to = DOEL_SPOTS[spot]
	_doel_f = 0.0
	# Longest beside the child, where it is easy to see.
	_doel_rest = randf_range(9.0, 14.0) if spot == 2 else randf_range(3.5, 5.5)


# =============================================================================
# Taps
# =============================================================================

## A point of the village on home_hub's 1600x900 board of buttons (KidUI
## fits that board into the screen, the 3D picture fills all of it).
func _on_board(pos: Vector3) -> Vector2:
	var full: Vector2 = stage.size
	var k := minf(full.x / KidUI.BASE_SIZE.x, full.y / KidUI.BASE_SIZE.y)
	if k <= 0.0:
		return Vector2(-999, -999)
	return ((stage.call("project", pos) as Vector2) - (full - KidUI.BASE_SIZE * k) * 0.5) / k


## Screen point of a place's picture (home_hub keeps its badge there).
func anchor_screen(place: String) -> Vector2:
	return _on_board(ANCHORS.get(place, Vector3.ZERO))


func hero_screen() -> Vector2:
	return _on_board(HERO_AT + Vector3(0, 1.3, 0))


func doel_screen() -> Vector2:
	return _on_board(doel.position + Vector3(0, 0.4, 0)) if doel else Vector2(-999, -999)


func pond_screen() -> Vector2:
	return _on_board(POND)


## The camera goes up to a place; the tween ends when it is there.
func visit(place: String) -> Tween:
	_at = place
	return _go(1.0, 0.55)


func come_home() -> void:
	_go(0.0, 0.6)


func _go(to: float, time: float) -> Tween:
	if _walk and _walk.is_valid():
		_walk.kill()
	_walk = create_tween()
	_walk.tween_method(_look_near, _near, to, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT if to > 0.5 else Tween.EASE_OUT)
	return _walk


func _look_near(f: float) -> void:
	_near = f
	var goal: Array = VISITS.get(_at, HOME_VIEW)
	stage.call("look", (HOME_VIEW[0] as Vector3).lerp(goal[0], f), (HOME_VIEW[1] as Vector3).lerp(goal[1], f), lerpf(HOME_VIEW[2], goal[2], f))


## The hero came back in other clothes: the one on the bank wears them too.
func dress_hero() -> void:
	if hero:
		hero.queue_free()
	hero = stage.call("add_hero", HERO_AT, HERO_YAW, ["Happy", "Idle"] as Array[String], HERO_SCALE) as Node3D
	_hero_busy = 1.6


## A small reaction where the child tapped (before the place opens).
func react(place: String) -> void:
	match place:
		"field":
			if _ball:
				_ball_v = Vector3(randf_range(-1.5, 1.5), 0, -2.5)
		"pond":
			var duck := _swimmers[0]
			if duck["clip"] == "swim":
				animals.play(duck, "dabble")
				duck["wait"] = animals.clip_length(duck)
				var at: Vector3 = duck["pos"]
				_ring(Vector3(at.x, WATER_Y + 0.05, at.z), 0.8)
			animals.jump(_fish)
		"hero":
			if hero:
				stage.call("play_anim", hero, ["Jump"] as Array[String], 1.1)
				_hero_busy = 0.9
		"doel":
			fly_doel(2 if _doel_spot != 2 else 0)
		"play":
			if hero:
				stage.call("play_anim", hero, ["Victory", "Jump"] as Array[String], 1.2)
				_hero_busy = 1.2
			fly_doel(2)
