extends Node
## HomeVillage - the living village behind the home screen. One calm 3D
## picture in the warm light before sunset: a river winds round a green
## island with a cave; the maktab stands on the left bank, the mosque behind
## it, the fair and the playground on the right, paddy and far huts beyond.
## Small things always move: ducks, ripples, a red sail, butterflies, the
## ferris wheel, pinwheels, swaying trees, drifting clouds, Doel, and the
## child's own hero waits on the near bank.
##
## Three places can be tapped (home_hub puts a round picture over each):
##   maktab  -> আমার কায়দা (the book)
##   field   -> খেলাঘর (the play corner)
##   road    -> the adventure map (the cave on the island)
## plus little surprises: a duck quacks and dives, Doel hops, the hero jumps.
##
## The land and the river's surface are models (tools/blender/village/land.py
## holds the plan: move a building here and its soft shadow there). Cheap on
## purpose (2 GB phones): everything still is joined into a few meshes, grass
## and flowers are MultiMeshes, no lights but the sun, and Stage3D already
## draws at half size with no shadows on Low.

const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## Which way the hero faces (and turns back to after Doel spoke).
const HERO_YAW := -0.12

## Where the tappable places stand (their picture floats above).
const ANCHORS := {
	"maktab": Vector3(-6.1, 4.1, -3.0),
	"field": Vector3(8.7, 2.9, -7.0),
	"road": Vector3(-1.4, 3.1, -14.6),
}
const WATER_Y := -0.26
## The ducks' bend of the river.
const POND := Vector3(-4.3, WATER_Y, 5.3)
const POND_SIZE := Vector2(3.0, 2.8)
const HERO_AT := Vector3(3.5, 0.0, 6.4)
const HERO_SCALE := 1.7
const WHEEL_AT := Vector3(13.4, 0.0, -9.6)
const WHEEL_SCALE := 0.62

var stage: Control
var hero: Node3D
var doel: Node3D
var t: float = 0.0
var _ducks: Array = []        # [node, phase, speed, radius, dive]
var _butterflies: Array = []  # [node, center, phase, speed, color]
var _ripples: Array = []      # [node, age]
var _clouds: Array[Node3D] = []
var _ripple_wait: float = 0.6
var _doel_from: Vector3
var _doel_to: Vector3
var _doel_f: float = 1.0
var _doel_rest: float = 2.0
var _doel_spot: int = 0
var _hero_busy: float = 0.0
var _swing: Node3D
var _ball: Node3D
var _ball_v: Vector3 = Vector3.ZERO
var _sail: Node3D
var _smoke: Array[MeshInstance3D] = []
var _tops: Array[Node3D] = []   # pinwheels
const DOEL_SPOTS: Array[Vector3] = [
	Vector3(-3.6, 1.42, -5.9),    # the bridge's post
	Vector3(-6.7, 1.45, -0.55),   # by the maktab's steps
	Vector3(1.75, 0.0, 6.7),      # near the hero
	Vector3(9.2, 4.75, -8.3),     # the tent's top
]


func setup(target: Control) -> void:
	stage = target
	stage.call("look", Vector3(0.0, 7.4, 15.4), Vector3(0.2, 0.2, -4.4), 42.0)
	stage.call("set_mood", "golden")
	# Low sun from the left, over the child's shoulder: long soft shadows.
	stage.sun.rotation_degrees = Vector3(-34.0, -48.0, 0.0)
	stage.sun.directional_shadow_max_distance = 46.0
	if GraphicsSettings.get_level() == "low":
		stage.env.ambient_light_energy = 0.8  # no glow there to lift the shade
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
	stage.call("join_still", self)


# =============================================================================
# Building
# =============================================================================

func _put(kind: String, pos: Vector3, s: float = 1.0, yaw: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	return stage.call("add_village", kind, pos, s, yaw, parent) as MeshInstance3D


## Banks, island, paths, paddy and hills are one model, the water another.
func _build_land() -> void:
	var land := _put("home_land", Vector3.ZERO)
	land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_river", PremiumMeshes.get_mesh("home_water"))


## The far bank: huts, trees, smoke from a kitchen, clouds.
func _build_far() -> void:
	_put("mosque_low", Vector3(-8.6, 0, -27.4), 1.25, 0.3)
	_put("house_mud_b_low", Vector3(8.5, 0, -27.0), 1.0, -0.3)
	_put("house_tin_a_low", Vector3(17.5, 0, -30.5), 1.0, -0.45)
	_put("haystack", Vector3(-15.4, 0, -26.8), 0.9)
	_put("haystack", Vector3(12.8, 0, -28.4), 0.8)
	for entry in [["coconut", -15.0, -29.0], ["taal", 4.6, -29.0], ["kit_round_tree_a", -2.6, -29.5], ["kit_round_tree_b", 13.5, -33.0],
			["krishnachura", 22.5, -31.0], ["bamboo", -20.0, -29.0], ["coconut", 6.0, -31.0], ["coconut", 25.5, -33.0],
			["kit_round_tree_a", -25.0, -34.0], ["kit_palm_tall", -11.0, -33.0], ["mango", 29.0, -34.0], ["kit_round_tree_b", -31.0, -36.0]]:
		_add_tree(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), 1.15)
	for k in 4:
		var puff := stage.call("add_mesh", Props3D.puff(Color(1, 1, 1)), Vector3(8.5, 3.0, -27.3), 0.4, 0.0) as MeshInstance3D
		puff.material_override = stage.call("plain", Color(1, 1, 1, 0.55))
		puff.set_meta("k", k)
		_smoke.append(puff)
	for k in 5:
		var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4],
			Vector3(-34.0 + 17.0 * float(k), 13.0 + 2.5 * float(k % 2), -56.0 - 5.0 * float(k % 3)), 2.8) as Node3D
		if cloud:
			cloud.set_meta("speed", 0.35 + 0.15 * float(k % 3))
			_clouds.append(cloud)


## The maktab with its veranda, two homes behind it, the dock.
func _build_left_bank() -> void:
	_put("maktab", Vector3(-8.2, 0, -3.0), 1.0, 0.42)
	_put("house_mud_a_low", Vector3(-13.4, 0, -12.6), 1.0, 0.45)
	_put("house_tin_d_low", Vector3(-19.5, 0, -4.0), 1.0, 0.9)
	_put("well", Vector3(-12.6, 0, -4.6), 0.75, 0.5)
	# The board by the steps: the first letters of the Qaida.
	var board := stage.call("add_mesh", Props3D.board(), Vector3(-10.7, 0, 0.9), 1.15, 0.5) as Node3D
	var label := Label3D.new()
	label.text = "ا ب ت"
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
	label.font_size = 96
	label.pixel_size = 0.004
	label.modulate = Color("1E3A2A")
	label.outline_size = 0
	label.position = Vector3(0, 1.07, 0.07)
	board.add_child(label)
	_put("dock", Vector3(-6.3, 0.0, 3.2), 0.8, 0.95)


## The island: a bamboo bridge, the winding path, the cave with its flag.
func _build_island() -> void:
	_put("bridge_bamboo", Vector3(-2.75, 0.05, -8.2), 1.0, 0.64)
	_put("cave_hill", Vector3(0.4, 1.2, -17.4), 1.0)
	for spot in [[-2.2, 0.5, -12.4, 1.1], [3.0, 0.5, -11.6, 1.0], [-3.4, 0.6, -15.0, 1.3], [4.2, 0.6, -14.6, 1.2], [1.9, 0.1, -7.6, 1.0]]:
		_put("rocks_a" if float(spot[3]) > 1.05 else "rocks_b", Vector3(float(spot[0]), float(spot[1]), float(spot[2])), float(spot[3]), float(spot[0]) * 2.0)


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
	var nouka := _put("boat", Vector3(4.5, WATER_Y + 0.14, -10.2), 0.5, 2.1)
	stage.call("bob", nouka, 0.03, 1.4, 1.0)
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.3
		var p := Vector3(-8.6 + cos(a) * 1.5, WATER_Y + 0.02, 9.0 + sin(a) * 1.0)
		stage.call("add_kit", "kit_lily_large" if i % 2 == 0 else "kit_lily_small", p, 0.9, float(i))
		if i % 2 == 0:
			stage.call("add_kit", "kit_shapla", p + Vector3(0.2, 0.03, 0.1), 0.3)
	for k in 3:
		var duck := stage.call("add_mesh", Props3D.duck(), POND, 1.4) as Node3D
		_ducks.append([duck, TAU * float(k) / 3.0, 0.32 + 0.06 * float(k), 0.55 + 0.12 * float(k), 0.0])
	for spot in [[-2.0, 6.0, 0.9], [-2.6, 9.2, 1.3], [0.4, 3.4, 0.9], [-9.9, 5.0, 1.0], [-11.6, 6.6, 1.3], [3.4, -1.6, 1.0], [4.6, -5.4, 0.9], [-1.9, -2.6, 0.9], [-4.2, -0.2, 0.8], [7.4, -11.6, 1.2]]:
		_put("rocks_a" if float(spot[2]) > 1.0 else "rocks_b", Vector3(float(spot[0]), -0.1, float(spot[1])), float(spot[2]), float(spot[0]) * 1.9)


## Trees round the edges, framing the picture (they sway in the wind).
func _build_trees() -> void:
	var trees := [["banana", -4.6, -5.2, 0.9], ["mango", -13.6, 0.4, 1.05], ["krishnachura", -17.0, -8.0, 0.95],
		["coconut", -18.0, -12.0, 1.1], ["kit_palm_bend", -14.5, -17.5, 1.0], ["bamboo", -19.6, -9.0, 1.0],
		["banana", 13.4, 8.2, 0.95], ["kit_round_tree_a", 17.6, -12.6, 1.2], ["jackfruit", 21.0, -9.0, 1.0],
		["coconut", 11.6, -14.6, 0.9], ["kit_palm_short", 3.3, -13.0, 0.7], ["kit_palm_bend", 4.6, -19.2, 0.9],
		["banana", -2.9, -17.4, 0.85], ["kit_round_tree_b", 20.5, -3.0, 1.1], ["kit_tree_small", -15.8, -5.0, 1.1]]
	for entry in trees:
		_add_tree(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), float(entry[3]))
	for p: Vector3 in [Vector3(-11.6, 0, 2.8), Vector3(5.6, 0, 8.9), Vector3(-5.2, 0, -7.9), Vector3(5.2, 0, -10.4), Vector3(-10.8, 0, -5.6), Vector3(16.0, 0, -11.0), Vector3(-1.2, 0, 8.0)]:
		stage.call("add_bush", p, 0.9 + 0.2 * float(int(p.x) % 2), Color("4E9A3A"))


func _add_tree(kind: String, pos: Vector3, s: float) -> void:
	if kind.begins_with("kit_"):
		stage.call("add_kit", kind, pos, s, pos.x * 1.7)
	else:
		_put(kind, pos, s, pos.x * 1.7)


## Grass tufts and flowers all over, one MultiMesh each.
func _build_meadow() -> void:
	_scatter("kit_grass", 130, Rect2(-15, -9, 32, 22), 0.45, 0.8, 5)
	var flowers := ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"]
	for i in flowers.size():
		_scatter(str(flowers[i]), 18, Rect2(-13, -5, 26, 15), 0.5, 0.75, 40 + i)


func _scatter(kind: String, count: int, area: Rect2, s_min: float, s_max: float, seed_value: int) -> void:
	if not KitMeshes.has_kind(kind):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = KitMeshes.get_mesh(kind)
	var spots: Array[Transform3D] = []
	for k in count * 3:
		if spots.size() >= count:
			break
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if _is_taken(p):
			continue
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(s_min, s_max))
		spots.append(Transform3D(basis, p))
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = stage.call("prop_material", kind)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)


## Keeps the scattered grass out of the river, off the paths, the buildings,
## the fair and the paddy ([x, z, radius] rounds along each; see land.py).
const TAKEN := [
	[-10.0, 11.5, 4.2], [-7.4, 8.2, 3.6], [-5.0, 5.4, 3.3], [-2.6, 2.6, 3.0], [-0.8, 0.0, 2.9], [0.9, -2.6, 2.9], [1.9, -5.1, 2.9], [2.9, -7.6, 3.0], [-0.9, -5.7, 2.5], [-2.7, -8.2, 2.5],
	[7.5, 11.0, 1.3], [6.8, 8.6, 1.3], [6.4, 6.2, 1.3], [7.0, 3.6, 1.3], [7.1, 1.0, 1.3], [7.2, -1.8, 1.4],
	[-8.6, 3.2, 1.0], [-7.2, 1.0, 1.0], [-5.7, -1.4, 1.0], [-5.0, -4.2, 1.0], [-8.2, -3.0, 3.6],
	[10.2, -6.3, 5.4], [6.6, -6.0, 2.2], [14.0, -6.3, 3.0], [10.4, 0.4, 2.6], [10.4, 3.0, 2.8], [11.2, 5.6, 3.0], [14.0, 0.4, 3.0], [14.0, 3.4, 3.2], [14.4, 5.6, 2.8], [17.0, 3.0, 3.6],
]


func _is_taken(p: Vector3) -> bool:
	for round: Array in TAKEN:
		if Vector2(p.x - float(round[0]), p.z - float(round[1])).length() < float(round[2]):
			return true
	return false


## The hero on the near bank, Doel, butterflies.
func _build_life() -> void:
	hero = stage.call("add_hero", HERO_AT, HERO_YAW, ["Wave", "Idle"] as Array[String], HERO_SCALE) as Node3D
	_hero_busy = 2.6  # waves hello, then the idle
	doel = stage.call("add_doel", DOEL_SPOTS[2], 3.6, 0.0) as Node3D
	_doel_from = DOEL_SPOTS[2]
	_doel_to = DOEL_SPOTS[2]
	_doel_spot = 2
	var colors := [Color("FFB238"), Color("F06292"), Color("7EC8F2"), Color("FFF176"), Color("BA68C8")]
	for k in 5:
		var fly := _butterfly(colors[k])
		var center := Vector3([-1.5, 5.4, 4.5, 8.5, -10.0][k], 0.8, [7.0, 7.5, 0.5, 4.0, 1.5][k])
		_butterflies.append([fly, center, randf() * TAU, 0.8 + 0.25 * float(k % 3)])


func _butterfly(color: Color) -> Node3D:
	var root := Node3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.name = "L" if side < 0.0 else "R"
		root.add_child(hinge)
		var wing := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.26, 0.2)
		wing.mesh = quad
		wing.material_override = material
		wing.position = Vector3(side * 0.13, 0, 0)
		wing.rotation.x = -PI * 0.5
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinge.add_child(wing)
	stage.world.add_child(root)
	return root


# =============================================================================
# Life
# =============================================================================

func _process(delta: float) -> void:
	if stage == null:
		return
	t += delta
	_tick_ducks(delta)
	_tick_butterflies()
	_tick_ripples(delta)
	_tick_doel(delta)
	_tick_listening(delta)
	for cloud in _clouds:
		if is_instance_valid(cloud):
			cloud.position.x += float(cloud.get_meta("speed", 0.4)) * delta
			if cloud.position.x > 48.0:
				cloud.position.x = -48.0
	if _swing:
		_swing.rotation.x = 0.28 * sin(t * 1.6)
	if _sail:
		# The red sail goes slowly up and down the river.
		var f := 0.5 - 0.5 * cos(t * 0.09)
		_sail.position.x = lerpf(-1.7, 1.0, f)
		_sail.position.z = lerpf(1.5, -2.6, f)
	for puff in _smoke:
		var k := int(puff.get_meta("k"))
		var f := fmod(t * 0.18 + float(k) * 0.25, 1.0)
		puff.position = Vector3(8.5 + f * 1.4, 3.4 + f * 3.4, -27.3)
		puff.scale = Vector3.ONE * (0.3 + f * 0.9)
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


func _tick_ducks(delta: float) -> void:
	for entry in _ducks:
		var duck: Node3D = entry[0]
		if not is_instance_valid(duck):
			continue
		var a := float(entry[1]) + t * float(entry[2])
		var r := float(entry[3])
		var p := POND + Vector3(cos(a) * POND_SIZE.x * 0.5 * r, 0.0, sin(a) * POND_SIZE.y * 0.5 * r)
		entry[4] = move_toward(float(entry[4]), 0.0, delta * 0.7)
		var dive := float(entry[4])
		p.y = WATER_Y - 0.02 + 0.03 * sin(t * 3.0 + a) - (0.35 * sin(dive * PI) if dive > 0.0 else 0.0)
		duck.position = p
		duck.rotation.y = -a
		duck.rotation.z = 0.9 * sin(dive * PI) if dive > 0.0 else 0.0


func _tick_butterflies() -> void:
	for entry in _butterflies:
		var fly: Node3D = entry[0]
		var c: Vector3 = entry[1]
		var ph := float(entry[2]) + t * float(entry[3])
		var p := c + Vector3(cos(ph) * 1.6, 0.6 + 0.35 * sin(ph * 2.3), sin(ph * 1.3) * 1.2)
		var ahead := c + Vector3(cos(ph + 0.1) * 1.6, 0, sin((ph + 0.1) * 1.3) * 1.2)
		fly.position = p
		fly.rotation.y = atan2(ahead.x - p.x, ahead.z - p.z)
		var flap := 0.9 * sin(t * 18.0 + ph)
		fly.get_node("L").rotation.z = flap
		fly.get_node("R").rotation.z = -flap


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
	doel.rotation.y += 0.0 if fmod(t, 3.0) > 0.2 else 0.04
	_doel_rest -= delta
	if _doel_rest <= 0.0:
		fly_doel((_doel_spot + 1 + randi() % (DOEL_SPOTS.size() - 1)) % DOEL_SPOTS.size())


func fly_doel(spot: int) -> void:
	_doel_spot = spot
	_doel_from = doel.position
	_doel_to = DOEL_SPOTS[spot]
	_doel_f = 0.0
	_doel_rest = randf_range(4.0, 7.0)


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


## A small reaction where the child tapped (before the place opens).
func react(place: String) -> void:
	match place:
		"field":
			if _ball:
				_ball_v = Vector3(randf_range(-1.5, 1.5), 0, -2.5)
		"pond":
			for entry in _ducks:
				if float(entry[4]) <= 0.0:
					entry[4] = 1.0
					var duck: Node3D = entry[0]
					_ring(duck.position + Vector3(0, 0.05, 0), 0.8)
					break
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
