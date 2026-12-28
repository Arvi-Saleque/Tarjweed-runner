extends RefCounted
## CoralIsle - the first island of stage 3, as a quarter of TownArea ("coral"): one place for everything that happens there. The map of the
## levels, the way in by boat, the jetty and the shed of Hakim Chacha are the same island seen from other sides, so what one has seen
## from the boat is what one walks to. Models: tools/blender/village/coral.py. The island is made up.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const WATER := -0.55
const DEEP := Color("0A86A6")
const SHALLOW := Color("52D6CF")
## How the map looks at the island: eye, at, angle.
const EYE := [Vector3(-1.2, 14.6, 23.8), Vector3(-1.2, 0.0, -0.9), 42.5]
## The jetty: where it leaves the shore, its deck, and its six missing pieces, from the land outwards.
const JETTY := Vector3(-7.4, 0.0, 4.6)
const DECK := 0.33
const PIECES := 6
## The way past the levels (as painted in the sand).
const WAY: Array[Vector2] = [Vector2(-7.4, 5.4), Vector2(-5.4, 4.4), Vector2(-2.6, 3.4), Vector2(0.6, 3.0), Vector2(3.6, 2.6), Vector2(6.4, 1.4), Vector2(8.8, -0.6), Vector2(10.8, -2.8)]
## [set, model, x, z, size, turn, (height)]
const THINGS := [
	["village", "isle_land", 0.0, 0.0, 1.0, 0.0],
	["village", "isle_jetty", -7.4, 4.6, 1.0, 0.0],
	["village", "isle_shed", -1.6, -1.4, 1.0, 0.0],
	["village", "lighthouse", -16.6, -3.4, 0.86, 0.0, 1.42],
	["village", "isle_arches", -34.0, -40.0, 1.5, 0.35, -0.6],
	["village", "isle_arches", -50.0, 22.0, 1.4, 1.45, -0.6],
	["village", "isle_misty", 27.0, -36.0, 1.25, -0.25, -0.5],
	["village", "isle_wreck", 9.4, 2.0, 0.92, -0.35, -0.05],
	["village", "isle_span", 13.2, -4.6, 1.0, 0.16, -0.05], ["village", "isle_farshore", 27.4, -6.9, 1.0, 0.16, -0.02],
	["nature", "bamboo", 30.6, -10.6, 1.5, 0.0, 0.5], ["nature", "bamboo", 33.4, -9.4, 1.7, 1.0, 0.5], ["nature", "bamboo", 31.2, -4.2, 1.5, 2.0, 0.5], ["nature", "bamboo", 34.6, -5.2, 1.8, 3.0, 0.6], ["nature", "bamboo", 36.0, -8.6, 1.9, 4.0, 0.6],
	["nature", "bush", 29.4, -9.2, 1.5, 0.0, 0.3], ["nature", "bush_pink", 29.8, -4.6, 1.5, 1.0, 0.3], ["nature", "fern", 28.8, -5.2, 1.4, 1.0, 0.2], ["nature", "fern", 28.6, -8.6, 1.4, 2.0, 0.2],
	["village", "town_timber", -7.0, -2.2, 0.8, 0.5],
	["village", "isle_reef", 5.4, 9.4, 1.15, 0.0, -0.62], ["village", "isle_reef_b", 8.6, 8.2, 1.0, 1.0, -0.62], ["village", "isle_reef", 12.4, 7.2, 1.1, 2.2, -0.62], ["village", "isle_reef_b", 1.6, 10.2, 0.95, 2.0, -0.62],
	["village", "isle_reef_b", -12.4, 7.2, 0.95, 0.6, -0.62], ["village", "isle_reef", -3.4, 9.6, 0.8, 1.2, -0.62], ["village", "isle_reef", -11.0, 12.6, 1.0, 2.6, -0.62],
	["village", "isle_star", -0.2, 5.2, 1.1, 0.4], ["village", "isle_star", 12.2, 3.2, 1.0, 2.0],
	["nature", "coconut", -10.4, 2.0, 1.10, 0.4], ["nature", "coconut_b", -8.2, -3.8, 1.25, 2.0], ["nature", "coconut", 3.9, -3.2, 1.30, 1.2], ["nature", "coconut_b", 5.8, -5.0, 1.20, 3.0], ["nature", "coconut", 9.4, -6.0, 1.25, 4.1],
	["nature", "coconut", -12.2, -6.4, 1.25, 5.0], ["nature", "coconut_b", 1.6, -9.4, 1.35, 0.8, 0.6], ["nature", "coconut", -4.0, -9.8, 1.35, 2.6, 0.8], ["nature", "coconut_b", 8.6, -3.4, 1.05, 1.9],
	["nature", "tree_round", -7.4, -8.4, 1.15, 0.0, 0.3], ["nature", "tree_round", 6.4, -9.0, 1.2, 1.4], ["nature", "tree_round", 2.0, -12.0, 1.1, 2.0], ["nature", "mango", -1.6, -11.6, 0.85, 0.0, 1.0],
	["nature", "bush_pink", -8.8, 2.4, 1.5, 0.0], ["nature", "bush_pink", 3.6, 0.4, 1.5, 1.0], ["nature", "bush_pink", 4.8, -1.8, 1.8, 2.0], ["nature", "bush_pink", -12.8, -1.0, 1.7, 3.0], ["nature", "bush_pink", 8.0, -3.2, 1.6, 0.6],
	["nature", "bush_pink", -13.6, -4.4, 1.6, 0.2, 0.5], ["nature", "bush_pink", 13.0, -7.4, 1.6, 1.8], ["nature", "bush", -11.0, -0.8, 1.5, 0.0], ["nature", "bush", 6.8, -2.8, 1.6, 1.0], ["nature", "bush", 11.0, -6.8, 1.6, 2.0],
	["nature", "bush", -9.4, -5.8, 1.7, 0.6], ["nature", "fern", 2.9, 1.6, 1.4, 0.0], ["nature", "fern", -9.6, 3.2, 1.3, 1.0], ["nature", "fern", 7.6, -4.6, 1.5, 2.0], ["nature", "flower_yellow", 11.6, -0.4, 1.4, 0.0], ["nature", "flower_yellow", -11.6, 1.4, 1.4, 1.0],
	["nature", "rock_a", 4.4, -0.6, 1.1, 0.0], ["nature", "rock_c", -11.4, 2.6, 1.0, 1.0], ["nature", "rock_b", 9.8, 4.5, 0.9, 0.4, -0.2],
]
const SPOTS := [[Vector3(-6.9, 0, 4.0), 1.0], [Vector3(-0.9, 0, 1.9), -1.0], [Vector3(5.9, 0, 2.3), -1.0], [Vector3(11.4, 0, -2.4), 1.0]]
const FOLK := [
	["hakim", Vector3(0.4, 0.1, -1.9), "stay", {"face": 10, "size": 1.72, "clips": ["look", "fold", "talk", "idle"]}, true],
	["seagull", Vector3(-8.72, 1.30, 13.8), "stay", {"size": 1.3, "clips": ["idle"]}, false],
	["crab", Vector3(2.6, 0, 5.0), "stay", {"size": 1.5, "clips": ["idle", "walk"]}, false],
]
## The crane in the cove (3.3), where its rope hangs, and the cart beside it.
const CRANE := Vector3(6.3, -0.14, 4.9)
const HOOK := Vector3(6.3, 3.2, 8.24)
const CART := Vector3(3.3, 0.0, 3.9)
## The first bridge: where it begins, its turn, its six sections; and the crane there (3.4).
const BRIDGE := Vector3(13.2, -0.05, -4.6)
const BRIDGE_TURN := 0.16
const BRIDGE_CRANE := Vector3(15.0, 0.0, -2.1)
const BRIDGE_HOOK := Vector3(18.2, 4.0, -2.9)
const DECKS := 6
const NO_SHADOW := ["isle_land", "isle_farshore", "isle_arches", "isle_misty", "isle_reef", "isle_reef_b", "isle_star"]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
	stage.sun.light_color = Color("FFF0D2")
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -10.0), Vector2(190.0, 150.0), false, DEEP, SHALLOW, false) as MeshInstance3D).material_override
	_shallows(place)
	if place.pieces < 0:
		place.pieces = PIECES if Journey.is_passed("s3_l01") else 0
	for k in place.pieces:
		place.put("isle_plank", piece_at(k), 1.0)
	if place.decks < 0:
		place.decks = DECKS if Journey.is_passed("s3_l04") else 0
	for k in place.decks:
		place.put("isle_deck", deck_at(k), 1.0, BRIDGE_TURN)
	if place.decks < DECKS or place.mist:  # (beyond the broken bridge everything lies in the mist)
		for one: Array in [[29.0, 2.2, -2.6, 13.0, 7.5], [32.0, 3.2, -1.6, 15.0, 9.0], [26.0, 1.4, -3.4, 9.0, 4.6]]:
			place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(one[3], one[4]), Color("E4F1F4"), false, null, 0.62).add_to_group("isle_mist")
	if place.timber < 0:
		place.timber = 1 if Journey.is_passed("s3_l03") else 0
	if place.timber == 0:
		place.put("isle_boards", Vector3(5.4, 0.0, 0.2), 0.85, 0.3)
		for one: Array in [[8.6, 7.0, 0.4], [5.0, 7.7, -0.5], [10.9, 6.2, 1.1]]:
			stage.call("bob", place.put("isle_plank", Vector3(one[0], WATER - 0.03, one[1]), 0.72, one[2]), 0.04, 0.8, one[0])
	elif place.decks < DECKS:              # what was saved waits in the cart beside the bridge
		loaded_cart(place, Vector3(12.0, 0.0, -1.0), 2.5)
	var fish := MultiMeshInstance3D.new()     # small bright fish near the reefs: one draw
	fish.multimesh = MultiMesh.new()
	fish.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	fish.multimesh.use_colors = true
	var body := PrismMesh.new()
	body.size = Vector3(0.16, 0.46, 0.05)
	fish.multimesh.mesh = body
	fish.multimesh.instance_count = 10
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fish.material_override = paint
	fish.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fish.custom_aabb = AABB(Vector3(-20, -2, 0), Vector3(40, 4, 20))
	for k in 10:
		fish.multimesh.set_instance_color(k, [Color("FFC93A"), Color("FF8A3C"), Color("FFE27A")][k % 3])
	place.add_child(fish)
	place.fish = fish
	place.dolphin = place.put("isle_dolphin", Vector3(13.0, -4.0, 10.5), 0.95)


## Under the roof of the shed it is shady: warm light from its lanterns, so that faces are clear.
static func indoors(place: Node3D) -> void:
	var env: Environment = place.stage.env
	env.ambient_light_color = Color(1.0, 0.93, 0.84)
	env.ambient_light_energy = 1.45
	for x: float in [-3.6, -1.2]:
		place.add_glow(Vector3(x, 2.45, -1.9), Vector2(1.5, 1.5), Color("FFC65A"), false, null, 0.8)


## The middle of missing piece k of the jetty (0 = nearest to the land).
static func piece_at(k: int) -> Vector3:
	return JETTY + Vector3(0.0, 0.225, 2.76 + 0.766 * k)


## The middle of section k of the bridge, its deck.
static func deck_at(k: int) -> Vector3:
	return BRIDGE + Vector3(4.45 + 0.95 * (k + 0.5), 1.07, 0.0).rotated(Vector3.UP, BRIDGE_TURN)


## The cart with six boards in it.
static func loaded_cart(place: Node3D, at: Vector3, turn: float) -> Node3D:
	var cart := place.put("isle_cart", at, 0.9, turn) as Node3D
	for k in 6:
		place.put("isle_plank", Vector3(-0.1 + 0.05 * (k % 3), 0.70 + 0.12 * (k / 2), 0.28 if k % 2 else -0.28), 0.72, 0.06 * (k % 3 - 1), cart)
	return cart


## The wooden crane stands there, with its drum ("crank" is its meta).
static func crane(place: Node3D, at_bridge: bool) -> void:
	var at := BRIDGE_CRANE if at_bridge else CRANE
	var turn := PI * 0.5 + 0.14 if at_bridge else 0.0
	place.put("isle_crane", at, 1.0, turn)
	var pivot := Node3D.new()
	pivot.position = at
	pivot.rotation.y = turn
	place.add_child(pivot)
	place.set_meta("crank", place.put("isle_crank", Vector3(0.0, 1.05, -0.15), 1.0, 0.0, pivot))
	if not at_bridge:
		place.put("isle_cart", CART, 0.9, 0.0)


static func rope(place: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var line := CylinderMesh.new()
	line.top_radius = 0.035
	line.bottom_radius = 0.035
	line.height = 1.0
	line.radial_segments = 6
	line.rings = 0
	node.mesh = line
	node.material_override = place.stage.call("plain", Color("D9B26A"))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	place.add_child(node)
	return node


## The rope runs from here to there.
static func stretch(node: MeshInstance3D, from: Vector3, to: Vector3) -> void:
	var way := to - from
	node.visible = way.length() > 0.05
	if not node.visible:
		return
	var up := way.normalized()
	var side := up.cross(Vector3.FORWARD if absf(up.z) < 0.9 else Vector3.RIGHT).normalized()
	node.transform = Transform3D(Basis(side, up * way.length(), side.cross(up)), (from + to) * 0.5)


## Light water over the sand all round the shore, going out into the deep: one soft ring.
static func _shallows(place: Node3D) -> void:
	var shore: Array[Vector2] = [Vector2(-9.6, 4.9), Vector2(-6.0, 5.6), Vector2(-2.0, 6.3), Vector2(2.2, 6.4), Vector2(5.0, 5.0), Vector2(7.4, 3.9), Vector2(10.2, 4.6), Vector2(13.6, 4.2), Vector2(16.0, 1.0), Vector2(16.4, -4.0), Vector2(14.0, -8.6), Vector2(9.0, -12.0),
		Vector2(2.0, -14.0), Vector2(-5.0, -14.0), Vector2(-11.0, -11.6), Vector2(-15.0, -8.0), Vector2(-19.6, -7.2), Vector2(-22.0, -3.8), Vector2(-20.6, -0.2), Vector2(-16.0, 1.2), Vector2(-12.6, 3.0)]
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [[-0.4, 0.95, Color("FFFFFF")], [0.75, 0.70, Color("D8FFF4")], [2.3, 0.62, Color("8FF0E2")], [6.4, 0.0, Color("52D6CF")]]
	var n := shore.size()
	var out := func(i: int, far: float) -> Vector3:
		var a := shore[posmod(i - 1, n)]
		var b := shore[posmod(i + 1, n)]
		var side := (b - a).normalized().orthogonal()
		var p := shore[posmod(i, n)] - side * far * (1.0 if (shore[posmod(i, n)] - side - Vector2(-2.0, -4.0)).length() > (shore[posmod(i, n)] + side - Vector2(-2.0, -4.0)).length() else -1.0)
		return Vector3(p.x, 0.0, p.y)
	for r in rings.size() - 1:
		for i in n:
			var corner := [out.call(i, rings[r][0]), out.call(i + 1, rings[r][0]), out.call(i + 1, rings[r + 1][0]), out.call(i, rings[r + 1][0])]
			for k: int in [0, 1, 2, 0, 2, 3]:
				var one: Array = rings[r] if k < 2 else rings[r + 1]
				tool.set_color(Color(one[2], one[1]))
				tool.add_vertex(corner[k])
	var ring := MeshInstance3D.new()
	ring.mesh = tool.commit()
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	ring.material_override = paint
	ring.position.y = WATER + 0.03
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	place.add_child(ring)


## Fish go round the reefs; the dolphin leaps every nine seconds.
static func live(place: Node3D, t: float) -> void:
	if place.fish and place.fish.visible:
		for k in 10:
			var a := t * (0.35 + 0.03 * (k % 3)) + k * 0.63 + (3.0 if k > 5 else 0.0)
			var c := Vector3(7.4, WATER + 0.05, 9.6) if k < 6 else Vector3(-1.0, WATER + 0.05, 10.6)
			var r := 1.5 + 0.28 * (k % 4)
			var turn := Basis(Vector3.UP, -a) * Basis(Vector3.RIGHT, PI * 0.5)
			place.fish.multimesh.set_instance_transform(k, Transform3D(turn, c + Vector3(cos(a) * r * 1.5, 0.0, sin(a) * r * 0.7)))
	if place.dolphin:
		var u := fposmod(t + 5.0, 9.0) / 1.7
		var was: bool = place.dolphin.visible
		place.dolphin.visible = u < 1.0
		if u < 1.0:
			place.dolphin.position = place.leap + Vector3(4.6 * (u - 0.5), WATER - 0.5 + 2.7 * sin(PI * u), 0.0)
			place.dolphin.rotation = Vector3(0.0, 0.0, lerpf(0.9, -0.9, u))
		if was != (u < 1.0) and place.is_inside_tree():
			place.splash(place.dolphin.position * Vector3(1, 0, 1) + Vector3(0.0, WATER, 0.0))


## The way from level to level as a row of round stones: gold as far as one has come.
const GONE := [0.0, 0.42, 0.72, 0.99, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	lay_dots(place, WAY, gone)


static func lay_dots(place: Node3D, way: Array, gone: float) -> void:
	var curve := Curve3D.new()
	for p: Variant in way:                 # (on flat ground two numbers are enough)
		curve.add_point(p if p is Vector3 else Vector3(p.x, 0.03, p.y))
	var many := 34
	var row := MultiMeshInstance3D.new()
	row.multimesh = MultiMesh.new()
	row.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	row.multimesh.use_colors = true
	var dot := CylinderMesh.new()
	dot.top_radius = 0.13
	dot.bottom_radius = 0.16
	dot.height = 0.07
	dot.radial_segments = 12
	dot.rings = 0
	row.multimesh.mesh = dot
	row.multimesh.instance_count = many
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.roughness = 0.7
	row.material_override = paint
	row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in many:
		var at := curve.sample_baked(curve.get_baked_length() * (k + 0.5) / many)
		row.multimesh.set_instance_transform(k, Transform3D(Basis(), at))
		row.multimesh.set_instance_color(k, Color("FFC52E") if float(k) / many < gone else Color("FFF8E2"))
	place.add_child(row)
