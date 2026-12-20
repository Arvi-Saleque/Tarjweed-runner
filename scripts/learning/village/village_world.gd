extends Node
## VillageWorld - the living 3D village of "আমার গ্রাম" (inside a Stage3D).
##
## Fixed scenery (sky, fields, far trees, the pond) plus the village's
## growth areas, which open with learning milestones (Rewards "m_*": a
## flower garden after the first mission, ducks on the pond after three,
## a new house, an orchard, a boat ghat, a playground and the festival).
## The child's own pieces (scripts/story/village_pieces.gd) stand on the
## ground as 3D models and can be moved. Life: trees sway, ducks swim, hens
## peck, doels fly and perch, the child's hero strolls, clouds drift; the
## time of day follows the clock (or the child's chip): morning, day,
## evening, night (windows and lanterns glow, fireflies), and rain.

const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const VM = preload("res://scripts/world/village_meshes.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")

## The 2D save space of my_village (x 0..1480, y 232..548) <-> the ground.
const SAVE_W := 1480.0
const SAVE_TOP := 232.0
const SAVE_BOTTOM := 548.0
const X_SPAN := 24.0
const Z_FAR := -6.5
const Z_NEAR := 4.5
const POND_CENTER := Vector3(-7.2, 0.02, 1.6)
const POND_SIZE := Vector2(6.4, 3.6)

## Milestones: [reward id, missions done, Bangla name, the 2D piece its card shows].
const MILESTONES: Array = [
	["m_garden", 1, "ফুলের বাগান", "flower_garden"],
	["m_pond", 3, "পুকুরে হাঁস", "duck"],
	["m_house", 5, "নতুন বাড়ি", "village_house"],
	["m_orchard", 8, "ফলের বাগান", "mango_tree"],
	["m_ghat", 10, "নৌকার ঘাট", "boat"],
	["m_playground", 13, "খেলার মাঠ", "swing"],
	["m_festival", 17, "গ্রামের উৎসব", "nagordola"],
]
## How tall each piece is (for taps), in metres.
const HEIGHTS := {"hut": 2.6, "mango_tree": 4.5, "banana": 3.0, "coconut": 5.5, "palm_tree": 6.0, "jackfruit_tree": 4.5,
	"village_house": 3.0, "nagordola": 4.0, "swing": 2.4, "cow": 1.4, "boat": 1.0, "haystack": 2.2, "tubewell": 1.6,
	"lantern_post": 2.4, "bird_house": 2.4, "bunting": 2.6, "bamboo_bridge": 1.4, "hero": 1.6}

var stage: Control
var pieces_root: Node3D
var hero: Node3D
var _hero_target: Vector3 = Vector3.ZERO
var _hero_wait: float = 1.0
var _hero_walking: bool = false
var _ducks: Array = []        # [node, center, radius, speed, phase]
var _walkers: Array = []      # [node, home, kind, phase]
var _birds: Array = []        # [node, phase, perch, mode]
var _clouds: Array[Node3D] = []
var _glows: Array[MeshInstance3D] = []
var _fireflies: Array[MeshInstance3D] = []
var _swings: Array[Node3D] = []
var _rain: CPUParticles3D
var _butterflies: Array = []
var t: float = 0.0
var time_of_day: String = "day"


func setup(target_stage: Control) -> void:
	stage = target_stage
	stage.call("look", Vector3(0.0, 8.8, 13.6), Vector3(0.0, 0.0, -1.6), 40.0)
	_build_land()
	pieces_root = Node3D.new()
	pieces_root.name = "Pieces"
	stage.world.add_child(pieces_root)
	_build_milestones()
	_build_birds()
	_build_rain()
	set_time(clock_time())


# =============================================================================
# Space conversions (the save keeps the old 2D coordinates)
# =============================================================================

static func to_world(x: float, y: float) -> Vector3:
	var fx := clampf(x / SAVE_W, 0.0, 1.0)
	var fz := clampf((y - SAVE_TOP) / (SAVE_BOTTOM - SAVE_TOP), 0.0, 1.0)
	return Vector3((fx - 0.5) * X_SPAN, 0.0, lerpf(Z_FAR, Z_NEAR, fz))


static func to_save(p: Vector3) -> Vector2:
	var fx := clampf(p.x / X_SPAN + 0.5, 0.0, 1.0)
	var fz := clampf((p.z - Z_FAR) / (Z_NEAR - Z_FAR), 0.0, 1.0)
	return Vector2(fx * SAVE_W, lerpf(SAVE_TOP, SAVE_BOTTOM, fz))


static func clamp_ground(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -X_SPAN * 0.5, X_SPAN * 0.5), 0.0, clampf(p.z, Z_FAR, Z_NEAR))


## The time the device clock says (children see the village as it is now).
static func clock_time() -> String:
	var hour := int(Time.get_datetime_dict_from_system().get("hour", 12))
	if hour >= 5 and hour < 8:
		return "morning"
	if hour >= 8 and hour < 17:
		return "day"
	if hour >= 17 and hour < 19:
		return "evening"
	return "night"


# =============================================================================
# Land
# =============================================================================

func _build_land() -> void:
	stage.call("add_ground", Color("7DBE55"), Vector2(140, 140))
	# Paddy fields at the back, a lane across, trees all round.
	var paddy := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 9)
	paddy.mesh = plane
	paddy.position = Vector3(0, 0.02, -12.5)
	paddy.material_override = stage.call("plain", Color("B9D65A"))
	stage.world.add_child(paddy)
	for k in 26:
		for r in 3:
			stage.call("add_kit", "kit_grass", Vector3(-26.0 + 2.0 * float(k) + float(r % 2), 0.02, -9.5 - 2.4 * float(r)), 0.55, float(k + r))
	var lane := MeshInstance3D.new()
	var lane_plane := PlaneMesh.new()
	lane_plane.size = Vector2(60, 1.6)
	lane.mesh = lane_plane
	lane.position = Vector3(0, 0.015, -7.6)
	lane.material_override = stage.call("plain", Color("C9A272"))
	stage.world.add_child(lane)
	var back := [["kit_round_tree_a", -18.0, -17.0], ["kit_tree_b", -11.0, -18.0], ["krishnachura", -4.0, -17.5], ["coconut", 2.0, -16.5],
		["kit_round_tree_b", 8.0, -17.5], ["taal", 13.0, -16.0], ["kit_tree_c", 19.0, -17.0], ["bamboo", -22.0, -10.0],
		["kit_round_tree_a", 22.0, -9.0], ["banana", -16.0, -8.6], ["kit_palm_bend", 17.0, -8.5]]
	for entry in back:
		var kind := str(entry[0])
		var pos := Vector3(float(entry[1]), 0, float(entry[2]))
		if kind.begins_with("kit_"):
			stage.call("add_kit", kind, pos, 1.1, randf() * TAU)
		else:
			stage.call("add_village", kind, pos, 1.0, randf() * TAU)
	for k in 7:
		stage.call("add_bush", Vector3(-20.0 + 6.5 * float(k), 0, -8.8 - 0.4 * float(k % 2)), 1.2)
	# Near the camera: tufts, flowers, stepping stones and a dirt yard.
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for k in 46:
		var p := Vector3(rng.randf_range(-13.0, 13.0), 0, rng.randf_range(-6.0, 7.5))
		if p.distance_to(POND_CENTER) < 4.2:
			continue
		stage.call("add_kit", ["kit_grass", "kit_grass", "kit_grass", "kit_flower_yellow", "kit_flower_red", "kit_flower_purple"][k % 6], p, rng.randf_range(0.4, 0.7), rng.randf() * TAU)
	var yard := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.5
	disc.bottom_radius = 0.5
	disc.height = 0.02
	disc.radial_segments = 28
	yard.mesh = disc
	yard.scale = Vector3(9.0, 1.0, 5.0)
	yard.position = Vector3(3.0, 0.005, 0.6)
	yard.material_override = stage.call("plain", Color("D8BE8A"))
	stage.world.add_child(yard)
	for k in 6:
		var stone := stage.call("add_kit", "kit_rock_flat", Vector3(-3.5 + 1.1 * float(k), 0.0, 4.8 + 0.25 * sin(float(k) * 1.7)), 0.5, float(k)) as MeshInstance3D
		stone.material_override = stage.call("plain", Color("B8B2A6"))
	# The pond (always there) with a muddy bank.
	stage.call("add_water", POND_CENTER, POND_SIZE)
	for k in 5:
		var a := TAU * float(k) / 5.0 + 0.4
		stage.call("add_kit", "kit_grass", POND_CENTER + Vector3(cos(a) * POND_SIZE.x * 0.55, 0, sin(a) * POND_SIZE.y * 0.6), 0.7)
	# Clouds that drift.
	for k in 5:
		var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4],
			Vector3(-30.0 + 15.0 * float(k), 13.0 + 2.0 * float(k % 2), -34.0 - 4.0 * float(k % 3)), 2.6) as Node3D
		if cloud:
			cloud.set_meta("speed", 0.5 + 0.2 * float(k % 3))
			_clouds.append(cloud)


func _build_milestones() -> void:
	if Rewards.has("m_garden"):
		for k in 22:
			var p := Vector3(-2.0 + 0.55 * float(k % 8), 0, -5.6 + 0.5 * float(k / 8))
			stage.call("add_kit", ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple", "kit_flower_a"][k % 4], p, 0.75, float(k))
		for k in 3:
			_butterflies.append([_make_butterfly([Color("F2B233"), Color("E85A71"), Color("8E5BB5")][k]), Vector3(0.0, 0.9, -4.8), float(k) * 2.1])
	if Rewards.has("m_pond"):
		for k in 3:
			var duck := stage.call("add_mesh", Props3D.duck(), POND_CENTER, 1.6) as Node3D
			_ducks.append([duck, POND_CENTER, Vector2(POND_SIZE.x * 0.28, POND_SIZE.y * 0.25), 0.35 + 0.08 * float(k), TAU * float(k) / 3.0])
		for k in 4:
			var a := TAU * float(k) / 4.0
			stage.call("add_kit", "kit_lily_small", POND_CENTER + Vector3(cos(a) * 2.2, 0.03, sin(a) * 1.1), 1.0)
			if k % 2 == 0:
				stage.call("add_kit", "kit_shapla", POND_CENTER + Vector3(cos(a) * 2.2, 0.05, sin(a) * 1.1), 0.25)
	if Rewards.has("m_house"):
		stage.call("add_village", "house_tin", Vector3(8.5, 0, -5.4), 1.0, -0.3)
		_glow_window(Vector3(8.5, 1.3, -4.0))
	if Rewards.has("m_orchard"):
		for k in 4:
			var tree_pos := Vector3(10.6 + 2.2 * float(k % 2), 0, -5.2 + 2.0 * float(k / 2))
			stage.call("add_village", "mango" if k % 2 == 0 else "jackfruit", tree_pos, 0.55, float(k))
			for f in 4:
				var a := TAU * float(f) / 4.0
				stage.call("add_mesh", Props3D.fruit("mango" if k % 2 == 0 else "jackfruit"), tree_pos + Vector3(cos(a) * 0.7, 1.6 + 0.25 * float(f % 2), sin(a) * 0.7), 1.2)
	if Rewards.has("m_ghat"):
		stage.call("add_place", "ghat_steps", POND_CENTER + Vector3(0.6, 0, -POND_SIZE.y * 0.5 - 0.3), 0.35, PI * 0.5)
		var boat := stage.call("add_village", "boat", POND_CENTER + Vector3(1.4, 0, 0.6), 0.6, 0.2) as Node3D
		stage.call("bob", boat, 0.04, 1.3)
	if Rewards.has("m_playground"):
		var swing := _make_swing()
		swing.position = Vector3(-2.6, 0, 3.6)
		var slide := _mesh_node(_slide_mesh())
		slide.position = Vector3(-0.6, 0, 3.8)
		slide.rotation.y = -0.4
		stage.world.add_child(slide)
		stage.world.add_child(swing)
	if Rewards.has("m_festival"):
		for k in 6:
			stage.call("add_place", "flags", Vector3(-9.0 + 3.6 * float(k), 0, -6.4), 0.8)
		var wheel_s := 0.32
		stage.call("add_place", "wheel_stand", Vector3(-12.5, 0, -4.5), wheel_s, 0.5)
		var wheel := stage.call("add_place", "wheel", Vector3(-12.5, PlaceMeshes.WHEEL_HUB_Y * wheel_s, -4.5), wheel_s, 0.5) as Node3D
		if wheel:
			stage.call("spin", wheel, Vector3(0, 0, 1), 0.4)
		for k in 4:
			var lantern := stage.call("add_place", "lantern", Vector3(-6.0 + 4.0 * float(k), 0, -6.0), 0.8) as MeshInstance3D
			if lantern:
				_glows.append(lantern)


## The next village area not opened yet: [name, missions still to go], or [].
static func next_milestone(done: int) -> Array:
	for entry: Array in MILESTONES:
		if not Rewards.has(str(entry[0])):
			return [str(entry[2]), maxi(1, int(entry[1]) - done)]
	return []


# =============================================================================
# Pieces
# =============================================================================

func clear_pieces() -> void:
	for child in pieces_root.get_children():
		child.queue_free()
	_walkers.clear()
	for i in range(_swings.size() - 1, -1, -1):
		if not is_instance_valid(_swings[i]) or pieces_root.is_ancestor_of(_swings[i]):
			_swings.remove_at(i)
	hero = null


func add_piece(id: String, x: float, y: float, pop: bool = false) -> Node3D:
	var node := build_piece(id)
	node.set_meta("id", id)
	node.position = to_world(x, y)
	node.rotation.y = randf_range(-0.3, 0.3)
	pieces_root.add_child(node)
	if pop:
		var target := node.scale
		node.scale = target * 0.2
		create_tween().tween_property(node, "scale", target, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if id in ["duck", "hen", "cow"]:
		_walkers.append([node, node.position, id, randf() * TAU])
	if id == "hero":
		hero = node.get_child(0) as Node3D if node.get_child_count() > 0 else null
		_hero_target = Vector3.ZERO
	return node


func piece_height(id: String) -> float:
	if VillagePieces.is_letter(id):
		return 1.5
	return float(HEIGHTS.get(id, 1.2))


func build_piece(id: String) -> Node3D:
	var root := Node3D.new()
	if VillagePieces.is_letter(id):
		var board := stage.call("add_mesh", Props3D.board(), Vector3.ZERO, 1.6, 0.0, root) as Node3D
		var label := Label3D.new()
		var letter: Dictionary = ListenManager.get_letter(VillagePieces.letter_id_of(id))
		label.text = str(letter.get("letter", ""))
		if UITheme.font_arabic:
			label.font = UITheme.font_arabic
		label.font_size = 128
		label.pixel_size = 0.0035
		label.modulate = Color("1E5128")
		label.outline_size = 0
		label.position = Vector3(0, 1.07, 0.07)
		board.add_child(label)
		return root
	match id:
		"hut":
			stage.call("add_village", "house_mud", Vector3.ZERO, 0.75, 0.0, root)
			_glow_window(Vector3(0, 0.9, 1.0), root)
		"village_house":
			stage.call("add_village", "house_tin", Vector3.ZERO, 0.7, 0.0, root)
			_glow_window(Vector3(0, 0.9, 1.0), root)
		"mango_tree":
			stage.call("add_village", "mango", Vector3.ZERO, 0.8, 0.0, root)
		"jackfruit_tree":
			stage.call("add_village", "jackfruit", Vector3.ZERO, 0.8, 0.0, root)
		"banana":
			stage.call("add_village", "banana", Vector3.ZERO, 0.8, 0.0, root)
		"coconut":
			stage.call("add_village", "coconut", Vector3.ZERO, 0.7, 0.0, root)
		"palm_tree":
			stage.call("add_village", "taal", Vector3.ZERO, 0.7, 0.0, root)
		"haystack":
			stage.call("add_village", "haystack", Vector3.ZERO, 0.8, 0.0, root)
		"boat":
			stage.call("add_village", "boat", Vector3.ZERO, 0.6, 0.0, root)
		"duck":
			stage.call("add_mesh", Props3D.duck(), Vector3.ZERO, 1.8, 0.0, root)
		"hen":
			stage.call("add_mesh", Props3D.hen(), Vector3.ZERO, 1.8, 0.0, root)
		"flower_bush":
			stage.call("add_bush", Vector3.ZERO, 0.7, Color("3E8E41"), root)
			for k in 5:
				var a := TAU * float(k) / 5.0
				stage.call("add_kit", ["kit_flower_red", "kit_flower_yellow"][k % 2], Vector3(cos(a) * 0.4, 0.2, sin(a) * 0.4), 0.6, 0.0, root)
		"flower_garden":
			for k in 9:
				stage.call("add_kit", ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"][k % 3], Vector3(-0.8 + 0.8 * float(k % 3), 0, -0.6 + 0.6 * float(k / 3)), 0.7, float(k), root)
		"tea_bush":
			stage.call("add_bush", Vector3.ZERO, 0.9, Color("2F7D3B"), root)
		"lotus_pond":
			stage.call("add_water", Vector3(0, 0.02, 0), Vector2(2.6, 1.6))
			var small_pond: Node3D = stage.world.get_child(stage.world.get_child_count() - 1)
			var bank: Node3D = stage.world.get_child(stage.world.get_child_count() - 2)
			for n: Node3D in [bank, small_pond]:
				var keep_scale := n.scale
				n.reparent(root, false)
				n.scale = keep_scale
			stage.call("add_kit", "kit_shapla", Vector3(0.3, 0.05, 0.1), 0.25, 0.0, root)
			stage.call("add_kit", "kit_lily_small", Vector3(-0.5, 0.03, -0.1), 0.9, 0.0, root)
		"swing":
			var swing := _make_swing()
			root.add_child(swing)
		"nagordola":
			stage.call("add_place", "wheel_stand", Vector3.ZERO, 0.25, 0.0, root)
			var wheel := stage.call("add_place", "wheel", Vector3(0, PlaceMeshes.WHEEL_HUB_Y * 0.25, 0), 0.25, 0.0, root) as Node3D
			if wheel:
				stage.call("spin", wheel, Vector3(0, 0, 1), 0.5)
		"lantern_post":
			stage.call("add_mesh", _post_mesh(), Vector3.ZERO, 1.0, 0.0, root)
			var glass := stage.call("add_mesh", Props3D.jar(), Vector3(0, 1.9, 0), 0.6, 0.0, root) as MeshInstance3D
			glass.material_override = stage.call("plain", Color("FFD27A"), 0.6)
			_glows.append(glass)
		"firefly_jar":
			var jar := stage.call("add_mesh", Props3D.jar(), Vector3.ZERO, 0.8, 0.0, root) as MeshInstance3D
			jar.material_override = stage.call("plain", Color(0.85, 1.0, 0.6), 0.5)
			_glows.append(jar)
		"bird_house":
			stage.call("add_mesh", _post_mesh(), Vector3.ZERO, 1.0, 0.0, root)
			var box := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.5, 0.45, 0.45)
			box.mesh = bm
			box.material_override = stage.call("plain", Color("C2553A"))
			box.position = Vector3(0, 2.0, 0)
			root.add_child(box)
			stage.call("add_mesh", Props3D.doel(), Vector3(0.05, 2.22, 0.1), 1.2, 0.4, root)
		"bunting":
			stage.call("add_place", "flags", Vector3.ZERO, 0.6, 0.0, root)
		"bamboo_bridge":
			stage.call("add_mesh", _bridge_mesh(), Vector3.ZERO, 1.0, 0.0, root)
		"tubewell":
			stage.call("add_mesh", _tubewell_mesh(), Vector3.ZERO, 1.0, 0.0, root)
		"pot":
			stage.call("add_mesh", _pot_mesh(), Vector3.ZERO, 1.0, 0.0, root)
		"fence":
			stage.call("add_mesh", _fence_mesh(), Vector3.ZERO, 1.0, 0.0, root)
		"cow":
			var cow := stage.call("add_model", "res://assets/Environment/animals/Cow/Cow.fbx", Vector3.ZERO, 0.35, 0.0, root) as Node3D
			if cow:
				stage.call("play_anim", cow, ["Eating", "Idle", "Walk"] as Array[String], 0.6)
			else:
				stage.call("add_mesh", Props3D.hen(), Vector3.ZERO, 2.4, 0.0, root)
		"tiger_cub":
			stage.call("add_mesh", _cub_mesh(), Vector3.ZERO, 1.0, 0.0, root)
		"hero":
			var model := stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], 1.35) as Node3D
			if model:
				model.reparent(root, false)
		_:
			stage.call("add_bush", Vector3.ZERO, 0.6, Color("3E8E41"), root)
	return root


func _glow_window(at: Vector3, parent: Node3D = null) -> void:
	var window := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.45, 0.35)
	window.mesh = quad
	window.position = at
	window.material_override = stage.call("plain", Color("FFD27A"), 0.0)
	window.visible = false
	(parent if parent != null else stage.world).add_child(window)
	window.set_meta("window", true)
	_glows.append(window)


func _make_swing() -> Node3D:
	var root := Node3D.new()
	root.add_child(_mesh_node(_swing_frame_mesh()))
	var seat := Node3D.new()
	seat.position = Vector3(0, 2.2, 0)
	root.add_child(seat)
	seat.add_child(_mesh_node(_swing_seat_mesh()))
	_swings.append(seat)
	return root


func _mesh_node(mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = Stage3DScript.KitMeshes.plain_material()
	return node


func _make_butterfly(color: Color) -> Node3D:
	var root := Node3D.new()
	for side: float in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.22, 0.16)
		wing.mesh = quad
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		wing.material_override = material
		wing.position = Vector3(side * 0.11, 0, 0)
		wing.rotation.x = -PI * 0.5
		wing.name = "WingL" if side < 0.0 else "WingR"
		root.add_child(wing)
	stage.world.add_child(root)
	return root


# --- Small built meshes ------------------------------------------------------

static func _st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st


static func _done(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


static func _post_mesh() -> ArrayMesh:
	var st := _st()
	VM._stick(st, Vector3.ZERO, Vector3(0, 1.8, 0), 0.06, Color("6E4A2A"))
	return _done(st)


static func _swing_frame_mesh() -> ArrayMesh:
	var st := _st()
	var wood := Color("8A5E36")
	for x: float in [-0.9, 0.9]:
		VM._stick(st, Vector3(x, 0, -0.5), Vector3(x, 2.3, 0), 0.06, wood)
		VM._stick(st, Vector3(x, 0, 0.5), Vector3(x, 2.3, 0), 0.06, wood)
	VM._stick(st, Vector3(-1.0, 2.3, 0), Vector3(1.0, 2.3, 0), 0.07, wood)
	return _done(st)


static func _swing_seat_mesh() -> ArrayMesh:
	var st := _st()
	for x: float in [-0.35, 0.35]:
		VM._stick(st, Vector3(x, 0, 0), Vector3(x, -1.6, 0), 0.015, Color("D8C7A0"))
	VM._box(st, Vector3(0, -1.65, 0), Vector3(0.9, 0.08, 0.36), Color("C2553A"), Color("E06A4A"))
	return _done(st)


static func _slide_mesh() -> ArrayMesh:
	var st := _st()
	var red := Color("E2373E")
	for z: float in [-0.3, 0.3]:
		VM._stick(st, Vector3(-0.8, 0, z), Vector3(-0.8, 1.5, z), 0.05, Color("2F8FD9"))
	VM._box(st, Vector3(-0.8, 1.5, 0), Vector3(0.6, 0.08, 0.7), Color("F2B233"), Color("F2C94C"))
	VM._quad(st, Vector3(-0.5, 1.5, -0.3), Vector3(-0.5, 1.5, 0.3), Vector3(1.0, 0.1, 0.3), Vector3(1.0, 0.1, -0.3), red)
	for k in 4:
		VM._stick(st, Vector3(-1.1, 0.35 * float(k), -0.3), Vector3(-1.1, 0.35 * float(k), 0.3), 0.03, Color("2F8FD9"))
	return _done(st)


static func _bridge_mesh() -> ArrayMesh:
	var st := _st()
	var bamboo := Color("C9B460")
	for k in 9:
		VM._stick(st, Vector3(-1.6 + 0.4 * float(k), 0.45, -0.45), Vector3(-1.6 + 0.4 * float(k), 0.45, 0.45), 0.05, bamboo)
	for z: float in [-0.5, 0.5]:
		VM._stick(st, Vector3(-1.7, 0.95, z), Vector3(1.7, 0.95, z), 0.04, bamboo.darkened(0.1))
		for x: float in [-1.6, 0.0, 1.6]:
			VM._stick(st, Vector3(x, 0, z), Vector3(x, 1.0, z), 0.05, bamboo.darkened(0.2))
	return _done(st)


static func _tubewell_mesh() -> ArrayMesh:
	var st := _st()
	VM._box(st, Vector3(0, 0.1, 0), Vector3(0.9, 0.2, 0.9), Color("9AA0A6"), Color("B5BBC0"))
	VM._stick(st, Vector3(0, 0.2, 0), Vector3(0, 1.2, 0), 0.08, Color("3E7D5A"))
	VM._stick(st, Vector3(0, 1.1, 0), Vector3(0.5, 0.9, 0), 0.05, Color("3E7D5A"))
	VM._stick(st, Vector3(0, 1.0, 0), Vector3(-0.25, 0.85, 0), 0.04, Color("3E7D5A"))
	return _done(st)


static func _pot_mesh() -> ArrayMesh:
	var st := _st()
	var clay := Color("B8653A")
	var rings := [[0.0, 0.18], [0.18, 0.34], [0.38, 0.38], [0.58, 0.30], [0.70, 0.16], [0.76, 0.19]]
	for i in rings.size() - 1:
		VM._tube(st, VM._ring(Vector3(0, float(rings[i][0]), 0), float(rings[i][1]), 10), VM._ring(Vector3(0, float(rings[i + 1][0]), 0), float(rings[i + 1][1]), 10), clay.lightened(0.04 * float(i)))
	return _done(st)


static func _fence_mesh() -> ArrayMesh:
	var st := _st()
	var bamboo := Color("C9B460")
	for k in 6:
		VM._stick(st, Vector3(-1.1 + 0.44 * float(k), 0, 0), Vector3(-1.1 + 0.44 * float(k), 0.9, 0), 0.04, bamboo)
	for y: float in [0.35, 0.7]:
		VM._stick(st, Vector3(-1.2, y, 0.04), Vector3(1.2, y, 0.04), 0.03, bamboo.darkened(0.15))
	return _done(st)


static func _cub_mesh() -> ArrayMesh:
	var st := _st()
	var orange := Color("E98A2C")
	VM._box(st, Vector3(0, 0.38, 0), Vector3(0.8, 0.36, 0.36), orange, orange.lightened(0.1))
	VM._box(st, Vector3(0.48, 0.55, 0), Vector3(0.34, 0.32, 0.34), orange, orange.lightened(0.1))
	for x: float in [-0.25, 0.25]:
		for z: float in [-0.12, 0.12]:
			VM._box(st, Vector3(x, 0.12, z), Vector3(0.1, 0.24, 0.1), orange.darkened(0.1), orange)
	for k in 3:
		VM._box(st, Vector3(-0.2 + 0.2 * float(k), 0.57, 0), Vector3(0.05, 0.02, 0.37), Color("3A2412"), Color("3A2412"))
	VM._stick(st, Vector3(-0.4, 0.45, 0), Vector3(-0.75, 0.75, 0), 0.04, orange)
	for z: float in [-0.1, 0.1]:
		VM._box(st, Vector3(0.48, 0.75, z), Vector3(0.08, 0.1, 0.08), orange, orange)
	return _done(st)


# =============================================================================
# Birds, rain, time of day
# =============================================================================

func _build_birds() -> void:
	for k in 3:
		var bird := stage.call("add_mesh", Props3D.doel(), Vector3(0, 6, -6), 2.2) as Node3D
		_birds.append([bird, float(k) * 2.4, Vector3(-3.0 + 6.0 * float(k), 0, -9.0), "fly", 0.0])


func _build_rain() -> void:
	_rain = CPUParticles3D.new()
	_rain.amount = 260
	_rain.lifetime = 0.9
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(16, 0.5, 9)
	_rain.position = Vector3(0, 9, -1)
	_rain.direction = Vector3(0.1, -1, 0)
	_rain.spread = 2.0
	_rain.gravity = Vector3(0, -9, 0)
	_rain.initial_velocity_min = 11.0
	_rain.initial_velocity_max = 14.0
	var drop := QuadMesh.new()
	drop.size = Vector2(0.02, 0.4)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.8, 0.9, 1.0, 0.6)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	drop.material = material
	_rain.mesh = drop
	_rain.emitting = false
	stage.world.add_child(_rain)
	for k in 14:
		var fly := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.06
		sphere.height = 0.12
		sphere.radial_segments = 6
		sphere.rings = 3
		fly.mesh = sphere
		fly.material_override = stage.call("plain", Color(0.85, 1.0, 0.45), 3.0)
		fly.visible = false
		fly.set_meta("seed", float(k) * 1.37)
		stage.world.add_child(fly)
		_fireflies.append(fly)


## "morning", "day", "evening", "night" or "rain".
func set_time(kind: String) -> void:
	time_of_day = kind
	stage.call("set_mood", kind)
	var dark := kind == "night" or kind == "evening"
	for glow in _glows:
		if not is_instance_valid(glow):
			continue
		if glow.has_meta("window"):
			glow.visible = dark
			glow.material_override = stage.call("plain", Color("FFD27A"), 2.5 if dark else 0.0)
		else:
			var base_color := (glow.material_override as StandardMaterial3D).albedo_color if glow.material_override is StandardMaterial3D else Color("FFD27A")
			glow.material_override = stage.call("plain", base_color, 3.0 if dark else 0.4)
	for fly in _fireflies:
		fly.visible = kind == "night"
	_rain.emitting = kind == "rain"


func _process(delta: float) -> void:
	t += delta
	for i in range(_glows.size() - 1, -1, -1):
		if not is_instance_valid(_glows[i]):
			_glows.remove_at(i)
	for cloud in _clouds:
		cloud.position.x += float(cloud.get_meta("speed", 0.5)) * delta
		if cloud.position.x > 40.0:
			cloud.position.x = -40.0
	for entry in _ducks:
		var duck: Node3D = entry[0]
		var a := t * float(entry[3]) + float(entry[4])
		var r: Vector2 = entry[2]
		duck.position = (entry[1] as Vector3) + Vector3(cos(a) * r.x, 0.02 + sin(t * 3.0 + a) * 0.015, sin(a) * r.y)
		duck.rotation.y = -a - PI * 0.5 + PI * 0.5
		duck.rotation.y = atan2(-sin(a) * r.x, cos(a) * r.y) - PI * 0.5
	for i in range(_walkers.size() - 1, -1, -1):
		var w: Array = _walkers[i]
		if not is_instance_valid(w[0]):
			_walkers.remove_at(i)
			continue
		var node: Node3D = w[0]
		if node.has_meta("dragging"):
			continue
		var phase := t * 0.4 + float(w[3])
		match str(w[2]):
			"hen":
				var peck := maxf(0.0, sin(t * 5.0 + float(w[3])))
				node.rotation.z = -peck * 0.35
				node.position = (w[1] as Vector3) + Vector3(cos(phase) * 0.5, 0, sin(phase * 1.3) * 0.4)
			"duck":
				node.position = (w[1] as Vector3) + Vector3(cos(phase) * 0.6, 0, sin(phase) * 0.35)
				node.rotation.y = atan2(-sin(phase) * 0.6, cos(phase) * 0.35) - PI * 0.5
				node.rotation.z = sin(t * 9.0) * 0.08
			"cow":
				node.rotation.y = sin(t * 0.2 + float(w[3])) * 0.4
	for seat in _swings:
		if is_instance_valid(seat):
			seat.rotation.x = sin(t * 1.6) * 0.45
	for entry in _butterflies:
		var fly_node: Node3D = entry[0]
		var ph := t * 0.8 + float(entry[2])
		fly_node.position = (entry[1] as Vector3) + Vector3(sin(ph) * 2.2, 0.4 + 0.3 * sin(ph * 2.3), cos(ph * 0.7) * 0.8)
		var flap := sin(t * 18.0 + float(entry[2])) * 0.9
		(fly_node.get_node("WingL") as Node3D).rotation.z = flap
		(fly_node.get_node("WingR") as Node3D).rotation.z = -flap
	for entry in _birds:
		_tick_bird(entry, delta)
	if time_of_day == "night":
		for fly in _fireflies:
			var s := float(fly.get_meta("seed"))
			fly.position = Vector3(sin(t * 0.3 + s) * 9.0 + cos(s * 3.0) * 3.0, 0.6 + 0.5 * sin(t * 0.9 + s * 2.0), -2.0 + cos(t * 0.25 + s) * 4.0)
			fly.scale = Vector3.ONE * (0.6 + 0.4 * sin(t * 4.0 + s * 5.0))
	_tick_hero(delta)


## A doel flies a slow loop over the village, then perches on the back
## trees for a while, then flies again.
func _tick_bird(entry: Array, delta: float) -> void:
	var bird: Node3D = entry[0]
	entry[4] = float(entry[4]) + delta
	if str(entry[3]) == "fly":
		var ph := t * 0.25 + float(entry[1])
		bird.position = Vector3(sin(ph) * 11.0, 5.5 + sin(ph * 2.0) * 0.8, -3.0 + cos(ph) * 5.0)
		bird.rotation.y = atan2(cos(ph) * 11.0, -sin(ph) * 5.0) - PI * 0.5
		bird.scale = Vector3(2.2, 2.2 + sin(t * 14.0) * 0.4, 2.2)
		if float(entry[4]) > 14.0 + float(entry[1]) * 2.0:
			entry[3] = "land"
			entry[4] = 0.0
	elif str(entry[3]) == "land":
		var perch: Vector3 = entry[2] + Vector3(0, 3.2, 0)
		bird.position = bird.position.move_toward(perch, delta * 4.0)
		if bird.position.distance_to(perch) < 0.05:
			entry[3] = "sit"
			entry[4] = 0.0
	else:
		bird.scale = Vector3.ONE * 2.2
		bird.position.y = (entry[2] as Vector3).y + 3.2 + absf(sin(t * 3.0 + float(entry[1]))) * 0.05
		if float(entry[4]) > 8.0:
			entry[3] = "fly"
			entry[4] = 0.0


## The hero strolls round home, or walks where the child tapped. The hero
## walks inside its piece (the piece itself stays where it was put).
func walk_hero_to(p: Vector3) -> void:
	if hero == null or not is_instance_valid(hero):
		return
	var holder := hero.get_parent() as Node3D
	var local := clamp_ground(p) - holder.position
	_hero_target = Vector3(clampf(local.x, -6.0, 6.0), 0.0, clampf(local.z, -4.0, 4.0))
	_hero_wait = 2.0


func _tick_hero(delta: float) -> void:
	if hero == null or not is_instance_valid(hero):
		return
	var holder := hero.get_parent() as Node3D
	if holder == null or holder.has_meta("dragging"):
		return
	var to := _hero_target - hero.position
	to.y = 0.0
	if to.length() > 0.08:
		if not _hero_walking:
			_hero_walking = true
			stage.call("play_anim", hero, ["Walking_A", "Walk", "Walking_B", "Running_A"] as Array[String])
		hero.position += to.normalized() * minf(to.length(), 1.4 * delta)
		hero.rotation.y = atan2(to.x, to.z)
	else:
		if _hero_walking:
			_hero_walking = false
			stage.call("play_anim", hero, ["Idle"] as Array[String])
		_hero_wait -= delta
		if _hero_wait <= 0.0:
			_hero_wait = randf_range(3.0, 6.0)
			_hero_target = Vector3(randf_range(-2.0, 2.0), 0, randf_range(-1.2, 1.2))
