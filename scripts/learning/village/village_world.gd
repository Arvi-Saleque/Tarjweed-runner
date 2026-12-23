extends Node
## VillageWorld - the living 3D village of "আমার গ্রাম" (inside a Stage3D).
##
## Fixed scenery (sky, fields, far trees, the pond, the canal) plus the
## village story (VillageStory): each of the 17 missions passed changes the
## village for good: the bamboo bridge over the canal (villagers cross it),
## Doel's nest, fish and ducks, the treasure pot, the child's own house, the
## shop, the ghat, the orchard, the little railway, the playground, the
## repairs after the storm, lamps on the lane, the island, the flower
## garden, the fair stalls, coloured lights and the great festival. A tap
## on any of them makes it do something (poke).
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
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const CANAL_X := -7.2
const RAIL_Z := 5.6

## The 2D save space of my_village (x 0..1480, y 232..548) <-> the ground.
const SAVE_W := 1480.0
const SAVE_TOP := 232.0
const SAVE_BOTTOM := 548.0
const X_SPAN := 24.0
const Z_FAR := -6.5
const Z_NEAR := 4.5
const POND_CENTER := Vector3(-7.2, 0.02, 1.6)
const POND_SIZE := Vector2(6.4, 3.6)

## The village story's steps (see VillageStory).
const MILESTONES: Array = VillageStory.STORY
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
## Story areas the child can tap: [reward id, node, anchor, radius px].
var _areas: Array = []
var _crossers: Array = []     # [node, phase, speed] walking the lane over the bridge
var _chicks: Array[Node3D] = []
var _train: Node3D
var _train_x: float = -9.0
var _train_dir: float = 1.0
var _train_boost: float = 0.0
var _lamp_lights: Array[OmniLight3D] = []
var _fx: Array = []           # [node, age, life, velocity]
var _wheel: Node3D
var _wheel_boost: float = 0.0
var _swing_boost: float = 0.0
var _boat: Node3D
## World 2 (হরফের বন্ধুত্ব) additions: tied boats, kites on one string,
## the maktab's board, the lantern string, the boat race, the gate.
var _tied_boats: Array[Node3D] = []
var _kites: Array[Node3D] = []
var _kite_boost: float = 0.0
var _race_boats: Array = []   # [node, phase]
var _race_boost: float = 0.0
var _w2_lanterns: Array[MeshInstance3D] = []
var _w3_stars: Array[MeshInstance3D] = []
var _w3_door: MeshInstance3D
var _w3_light: OmniLight3D
var _w4_swings: Array[Node3D] = []
var _w4_bells: Array[MeshInstance3D] = []
var _w5_flags: Array[MeshInstance3D] = []
var _w5_drums: Array[MeshInstance3D] = []
var _w5_lamps: Array[MeshInstance3D] = []
var _w6_sign: MeshInstance3D
var _w6_pennants: Array[MeshInstance3D] = []
var _w7_tops: Array[MeshInstance3D] = []
var _w7_kite: MeshInstance3D
var _w7_light: OmniLight3D
var _maktab_board: Label3D
var _gate_label: Label3D
var _island_palm: Node3D
var _night_glow: OmniLight3D


func setup(target_stage: Control) -> void:
	stage = target_stage
	stage.call("look", Vector3(0.0, 8.8, 13.6), Vector3(0.0, 0.0, -1.6), 40.0)
	_build_land()
	pieces_root = Node3D.new()
	pieces_root.name = "Pieces"
	stage.world.add_child(pieces_root)
	_build_milestones()
	# A warm glow over the middle of the village in the evening and at night.
	_night_glow = OmniLight3D.new()
	_night_glow.position = Vector3(1.0, 5.0, -1.0)
	_night_glow.light_color = Color("FFB870")
	_night_glow.light_energy = 1.6
	_night_glow.omni_range = 18.0
	_night_glow.visible = false
	stage.world.add_child(_night_glow)
	_build_birds()
	_build_rain()
	set_time(clock_time())
	stage.call("join_still", self)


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
	# The canal behind the lane (the bamboo bridge goes over it).
	stage.call("add_water", Vector3(CANAL_X, 0.02, -10.6), Vector2(1.5, 7.6), false, Color("2A7FA3"), Color("6CBFD0"))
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


func _area(id: String, _node: Node3D, anchor: Vector3, radius: float = 90.0) -> void:
	# (The node itself is not kept: still things are joined into one mesh.)
	_areas.append([id, null, anchor, radius])


func _build_milestones() -> void:
	var has := func(id: String) -> bool: return Rewards.has(id)
	# 1. The bamboo bridge over the canal (broken until the first mission).
	var bridge := _mesh_node(_bridge_mesh())
	bridge.position = Vector3(CANAL_X, 0.0, -7.6)
	stage.world.add_child(bridge)
	if has.call("m_bridge"):
		_area("m_bridge", bridge, bridge.position + Vector3(0, 0.6, 0), 110.0)
		var walker := stage.call("add_hero", Vector3(-11.0, 0, -7.6), PI * 0.5, ["Walk", "Run"] as Array[String], 0.8) as Node3D
		_crossers.append([walker, 0.0, 0.22])
		var hen := stage.call("add_mesh", Props3D.hen(), Vector3(-3.0, 0, -7.4), 1.4) as Node3D
		_crossers.append([hen, 2.4, 0.16])
	else:
		bridge.scale = Vector3(0.35, 0.6, 1.0)
		bridge.position.x = CANAL_X - 1.2
	# 2. Doel's nest in the mango tree behind the lane.
	if has.call("m_nest"):
		var tree := stage.call("add_village", "mango", Vector3(-3.6, 0, -9.8), 0.75, 0.3) as Node3D
		var nest_at := Vector3(-2.9, 2.6, -9.2)
		stage.call("add_mesh", Props3D.nest(6), nest_at, 1.0)
		for k in 2:
			var chick := stage.call("add_doel", nest_at + Vector3(-0.15 + 0.3 * float(k), 0.2, 0.1), 1.1, 0.4) as Node3D
			_chicks.append(chick)
		_area("m_nest", tree, nest_at, 100.0)
	# 3. Fish and ducks in the pond.
	if has.call("m_pond"):
		for k in 3:
			var duck := stage.call("add_mesh", Props3D.duck(), POND_CENTER, 1.6) as Node3D
			_ducks.append([duck, POND_CENTER, Vector2(POND_SIZE.x * 0.28, POND_SIZE.y * 0.25), 0.35 + 0.08 * float(k), TAU * float(k) / 3.0])
		for k in 4:
			var a := TAU * float(k) / 4.0
			stage.call("add_kit", "kit_lily_small", POND_CENTER + Vector3(cos(a) * 2.2, 0.03, sin(a) * 1.1), 1.0)
			if k % 2 == 0:
				stage.call("add_kit", "kit_shapla", POND_CENTER + Vector3(cos(a) * 2.2, 0.05, sin(a) * 1.1), 0.25)
		_area("m_pond", null, POND_CENTER + Vector3(0.8, 0.2, 0.2), 150.0)
	# 4. The treasure pot found on the mission.
	if has.call("m_treasure"):
		var pot := _mesh_node(_pot_mesh())
		pot.position = Vector3(5.4, 0, -6.0)
		pot.scale = Vector3.ONE * 1.3
		stage.world.add_child(pot)
		for k in 6:
			var coin := MeshInstance3D.new()
			var disc := CylinderMesh.new()
			disc.top_radius = 0.12
			disc.bottom_radius = 0.12
			disc.height = 0.04
			disc.radial_segments = 10
			coin.mesh = disc
			coin.position = Vector3(-0.2 + 0.08 * float(k), 1.0 + 0.04 * float(k % 3), -0.1 + 0.05 * float(k % 2))
			coin.rotation.x = 0.4 * float(k % 3)
			coin.material_override = stage.call("plain", Color("F2C94C"), 0.8)
			pot.add_child(coin)
		_area("m_treasure", pot, pot.position + Vector3(0, 0.6, 0))
	# 5. The child's own little house.
	if has.call("m_house"):
		var house := stage.call("add_village", "house_tin", Vector3(8.5, 0, -5.4), 1.0, -0.3) as Node3D
		_glow_window(Vector3(8.5, 1.3, -4.0))
		_area("m_house", house, Vector3(8.5, 1.4, -5.0), 120.0)
	# 6. The village shop on the lane.
	if has.call("m_shop"):
		var stall := stage.call("add_place", "stall_b", Vector3(2.4, 0, -9.4), 0.5, 0.0) as Node3D
		var keeper := stage.call("add_mesh", Props3D.hen(), Vector3(2.4, 0, -8.5), 1.6, 0.0) as Node3D
		_area("m_shop", keeper, Vector3(2.4, 1.0, -9.0), 110.0)
		if stall:
			stall.set_meta("keeper", keeper)
	# 7. The ghat and the boat.
	if has.call("m_ghat"):
		stage.call("add_place", "ghat_steps", POND_CENTER + Vector3(0.6, 0, -POND_SIZE.y * 0.5 - 0.3), 0.35, PI * 0.5)
		_boat = stage.call("add_village", "boat", POND_CENTER + Vector3(1.4, 0, 0.6), 0.6, 0.2) as Node3D
		stage.call("bob", _boat, 0.04, 1.3)
		_area("m_ghat", _boat, _boat.position + Vector3(0, 0.4, 0), 90.0)
	# 8. The orchard.
	if has.call("m_orchard"):
		for k in 4:
			var tree_pos := Vector3(10.6 + 2.2 * float(k % 2), 0, -5.2 + 2.0 * float(k / 2))
			stage.call("add_village", "mango" if k % 2 == 0 else "jackfruit", tree_pos, 0.55, float(k))
			for f in 4:
				var a := TAU * float(f) / 4.0
				stage.call("add_mesh", Props3D.fruit("mango" if k % 2 == 0 else "jackfruit"), tree_pos + Vector3(cos(a) * 0.7, 1.6 + 0.25 * float(f % 2), sin(a) * 0.7), 1.2)
		_area("m_orchard", null, Vector3(11.7, 1.6, -4.2), 140.0)
	# 9. The little railway along the front and its train.
	if has.call("m_station"):
		for z: float in [-0.25, 0.25]:
			var rail := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(26, 0.05, 0.06)
			rail.mesh = box
			rail.position = Vector3(0, 0.04, RAIL_Z + z)
			rail.material_override = stage.call("plain", Color("6E6E78"))
			stage.world.add_child(rail)
		_train = Node3D.new()
		stage.world.add_child(_train)
		stage.call("add_mesh", Props3D.train_engine(Color("2E7D4F")), Vector3.ZERO, 0.45, 0.0, _train)
		stage.call("add_mesh", Props3D.train_car(Color("E2373E")), Vector3(-0.75, 0, 0), 0.45, 0.0, _train)
		stage.call("add_mesh", Props3D.train_car(Color("2F8FD9")), Vector3(-1.4, 0, 0), 0.45, 0.0, _train)
		stage.call("add_village", "house_tin", Vector3(11.2, 0, 4.4), 0.4, -0.2)
		_area("m_station", _train, Vector3.ZERO, 110.0)
	# 10. The playground.
	if has.call("m_playground"):
		var swing := _make_swing()
		swing.position = Vector3(-2.6, 0, 3.6)
		var slide := _mesh_node(_slide_mesh())
		slide.position = Vector3(-0.6, 0, 3.8)
		slide.rotation.y = -0.4
		stage.world.add_child(slide)
		stage.world.add_child(swing)
		_area("m_playground", swing, Vector3(-1.8, 1.2, 3.7), 120.0)
	# 11. After the storm: new fences and a mended shed.
	if has.call("m_repair"):
		for k in 4:
			var fence := _mesh_node(_fence_mesh())
			fence.position = Vector3(4.6 + 2.4 * float(k), 0, -6.7)
			stage.world.add_child(fence)
		var shed := stage.call("add_village", "house_tin", Vector3(-11.4, 0, -4.4), 0.55, 0.5) as Node3D
		var ladder := _mesh_node(_post_mesh())
		ladder.position = Vector3(-10.6, 0, -3.6)
		ladder.rotation.z = 0.35
		stage.world.add_child(ladder)
		_area("m_repair", shed, Vector3(-11.2, 1.0, -4.2), 110.0)
	# 12. Lamps along the lane (they light up in the evening and at night).
	if has.call("m_lamps"):
		for x: float in [-11.0, -4.2, 1.6, 7.4]:
			var post := _mesh_node(_post_mesh())
			post.position = Vector3(x, 0, -6.95)
			post.scale = Vector3.ONE * 1.3
			stage.world.add_child(post)
			var bulb := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.16
			sphere.height = 0.32
			bulb.mesh = sphere
			bulb.position = Vector3(x, 2.4, -6.95)
			bulb.material_override = stage.call("plain", Color("FFE3A0"), 0.4)
			stage.world.add_child(bulb)
			_glows.append(bulb)
			var light := OmniLight3D.new()
			light.position = bulb.position
			light.light_color = Color("FFC873")
			light.light_energy = 0.0
			light.omni_range = 5.0
			stage.world.add_child(light)
			_lamp_lights.append(light)
		_area("m_lamps", null, Vector3(1.6, 2.2, -6.95), 90.0)
	# 13. The little island in the pond.
	if has.call("m_island"):
		var island := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.7
		cyl.bottom_radius = 0.85
		cyl.height = 0.3
		cyl.radial_segments = 14
		island.mesh = cyl
		island.position = POND_CENTER + Vector3(-2.1, 0.08, -0.2)
		island.material_override = stage.call("plain", Color("6DAA45"))
		stage.world.add_child(island)
		_island_palm = stage.call("add_kit", "kit_palm_short", island.position + Vector3(0, 0.15, 0), 0.5) as Node3D
		_area("m_island", island, island.position + Vector3(0, 0.6, 0), 80.0)
	# 14. The flower garden with butterflies.
	if has.call("m_garden"):
		for k in 22:
			var p := Vector3(-2.0 + 0.55 * float(k % 8), 0, -5.6 + 0.5 * float(k / 8))
			stage.call("add_kit", ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple", "kit_flower_a"][k % 4], p, 0.75, float(k))
		for k in 3:
			_butterflies.append([_make_butterfly([Color("F2B233"), Color("E85A71"), Color("8E5BB5")][k]), Vector3(0.0, 0.9, -4.8), float(k) * 2.1])
		_area("m_garden", null, Vector3(0.0, 0.5, -5.1), 120.0)
	# 15. The fair is coming: stalls and flags.
	if has.call("m_fair"):
		stage.call("add_place", "stall", Vector3(8.4, 0, -9.6), 0.5, 0.0)
		stage.call("add_place", "stall_c", Vector3(11.4, 0, -9.4), 0.5, 0.0)
		for k in 3:
			stage.call("add_place", "flags", Vector3(7.0 + 2.6 * float(k), 0, -8.4), 0.6)
		_area("m_fair", null, Vector3(9.9, 1.2, -9.2), 130.0)
	# 16. Coloured lights over the lane.
	if has.call("m_lights"):
		var colors := [Color("FF5C5C"), Color("FFD54A"), Color("5CC8FF"), Color("8DE07A"), Color("E07AE0")]
		for k in 24:
			var bulb := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.09
			sphere.height = 0.18
			sphere.radial_segments = 6
			sphere.rings = 3
			bulb.mesh = sphere
			var x := -11.0 + 0.95 * float(k)
			bulb.position = Vector3(x, 2.5 - 0.35 * sin(fmod(x + 11.0, 5.6) / 5.6 * PI), -7.0)
			bulb.material_override = stage.call("plain", colors[k % colors.size()], 0.4)
			stage.world.add_child(bulb)
			_glows.append(bulb)
		_area("m_lights", null, Vector3(-2.0, 2.3, -7.0), 110.0)
	# 17. The great festival of the letters' kingdom.
	if has.call("m_festival"):
		for k in 6:
			stage.call("add_place", "flags", Vector3(-9.0 + 3.6 * float(k), 0, -6.4), 0.8)
		var wheel_s := 0.32
		stage.call("add_place", "wheel_stand", Vector3(-12.5, 0, -4.5), wheel_s, 0.5)
		_wheel = stage.call("add_place", "wheel", Vector3(-12.5, PlaceMeshes.WHEEL_HUB_Y * wheel_s, -4.5), wheel_s, 0.5) as Node3D
		for k in 4:
			var lantern := stage.call("add_place", "lantern", Vector3(-6.0 + 4.0 * float(k), 0, -6.0), 0.8) as MeshInstance3D
			if lantern:
				_glows.append(lantern)
		_area("m_festival", _wheel, Vector3(-12.5, 2.0, -4.5), 120.0)

	_build_world2(has)
	_build_world34(has)
	_build_world567(has)


## Worlds 3 and 4 (VillageStory.STORY3, STORY4): lights, a secret door, and
## things in threes. Only shapes and the game's own village models.
func _build_world34(has: Callable) -> void:
	if has.call("m3_stars"):
		for k in 7:
			var star := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.16
			sphere.height = 0.32
			star.mesh = sphere
			var mat := stage.call("plain", Color("FFE27A")) as StandardMaterial3D
			mat.emission_enabled = true
			mat.emission = Color("FFD54A")
			mat.emission_energy_multiplier = 1.6
			star.material_override = mat
			star.position = Vector3(-3.0 + 1.0 * float(k), 4.6 + 0.35 * sin(float(k) * 1.3), -5.0)
			stage.world.add_child(star)
			_w3_stars.append(star)
			if k > 0:
				var a := _w3_stars[k - 1].position
				var b := star.position
				var link := _bar(Vector3(a.distance_to(b), 0.03, 0.03), (a + b) * 0.5, Color("FFF3C4"))
				link.rotation.z = atan2(b.y - a.y, b.x - a.x)
				stage.world.add_child(link)
		_area("m3_stars", null, Vector3(0, 4.6, -5.0), 160.0)
	if has.call("m3_door"):
		var at := Vector3(4.6, 0, -4.2)
		for x: float in [-0.55, 0.55]:
			stage.world.add_child(_bar(Vector3(0.14, 1.9, 0.14), at + Vector3(x, 0.95, 0), Color("6E4A2A")))
		stage.world.add_child(_bar(Vector3(1.4, 0.18, 0.16), at + Vector3(0, 1.95, 0), Color("6E4A2A")))
		_w3_door = _bar(Vector3(0.96, 1.8, 0.06), at + Vector3(0, 0.9, 0), Color("6A4C9C"))
		stage.world.add_child(_w3_door)
		_area("m3_door", _w3_door, at + Vector3(0, 1.0, 0), 100.0)
	if has.call("m3_tower"):
		var base := POND_CENTER + Vector3(3.2, 0, -2.0)
		stage.world.add_child(_bar(Vector3(0.5, 3.0, 0.5), base + Vector3(0, 1.5, 0), Color("E8DCC4")))
		_w3_light = OmniLight3D.new()
		_w3_light.light_color = Color("FFD27A")
		_w3_light.omni_range = 6.0
		_w3_light.light_energy = 1.2
		_w3_light.position = base + Vector3(0, 3.3, 0)
		stage.world.add_child(_w3_light)
		var lamp := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.3
		sphere.height = 0.6
		lamp.mesh = sphere
		var lmat := stage.call("plain", Color("FFE9A8")) as StandardMaterial3D
		lmat.emission_enabled = true
		lmat.emission = Color("FFC94A")
		lmat.emission_energy_multiplier = 2.0
		lamp.material_override = lmat
		lamp.position = base + Vector3(0, 3.25, 0)
		stage.world.add_child(lamp)
		_area("m3_tower", lamp, lamp.position, 110.0)
	if has.call("m4_flowers"):
		var colors := [Color("E2373E"), Color("F2B233"), Color("E86FB0")]
		for k in 9:
			var at := Vector3(2.0 + 0.7 * float(k % 3), 0, 5.2 + 0.7 * float(k / 3))
			stage.world.add_child(_bar(Vector3(0.05, 0.5, 0.05), at + Vector3(0, 0.25, 0), Color("3E8E3A")))
			var bloom := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.17
			sphere.height = 0.26
			bloom.mesh = sphere
			bloom.material_override = stage.call("plain", colors[k % 3])
			bloom.position = at + Vector3(0, 0.55, 0)
			stage.world.add_child(bloom)
		_area("m4_flowers", null, Vector3(2.7, 0.5, 5.9), 110.0)
	if has.call("m4_swings"):
		var colors := [Color("E2373E"), Color("2F8FD9"), Color("3FB36B")]
		stage.world.add_child(_bar(Vector3(5.0, 0.12, 0.12), Vector3(0.1, 1.9, 7.0), Color("6E4A2A")))
		for x: float in [-2.4, 2.6]:
			stage.world.add_child(_bar(Vector3(0.14, 1.9, 0.14), Vector3(x, 0.95, 7.0), Color("6E4A2A")))
		for k in 3:
			var swing := Node3D.new()
			swing.position = Vector3(-1.5 + 1.6 * float(k), 1.85, 7.0)
			stage.world.add_child(swing)
			for dx: float in [-0.3, 0.3]:
				var rope := _bar(Vector3(0.03, 1.3, 0.03), Vector3(dx, -0.65, 0), Color("C9A26A"))
				swing.add_child(rope)
			swing.add_child(_bar(Vector3(0.7, 0.07, 0.3), Vector3(0, -1.3, 0), colors[k]))
			_w4_swings.append(swing)
		_area("m4_swings", null, Vector3(0.1, 0.8, 7.0), 120.0)
	if has.call("m4_bells"):
		var colors := [Color("E2373E"), Color("2F8FD9"), Color("3FB36B")]
		stage.world.add_child(_bar(Vector3(2.6, 0.12, 0.12), Vector3(8.2, 2.6, -2.4), Color("6E4A2A")))
		for x: float in [-1.2, 1.2]:
			stage.world.add_child(_bar(Vector3(0.12, 2.6, 0.12), Vector3(8.2 + x, 1.3, -2.4), Color("6E4A2A")))
		for k in 3:
			var bell := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.08
			cyl.bottom_radius = 0.28
			cyl.height = 0.4
			bell.mesh = cyl
			bell.material_override = stage.call("plain", colors[k])
			bell.position = Vector3(7.4 + 0.8 * float(k), 2.25, -2.4)
			stage.world.add_child(bell)
			_w4_bells.append(bell)
		_area("m4_bells", null, Vector3(8.2, 2.3, -2.4), 110.0)
	if has.call("m4_school"):
		var school := stage.call("add_village", "house_tin", Vector3(13.0, 0, -3.6), 0.55, -0.9) as Node3D
		stage.world.add_child(_bar(Vector3(1.8, 1.0, 0.08), Vector3(11.0, 1.2, -2.6), Color("2F5A3A")))
		var board := Label3D.new()
		if UITheme.font_arabic:
			board.font = UITheme.font_arabic
		board.text = "بَ بِ بُ"
		board.font_size = 150
		board.pixel_size = 0.005
		board.outline_size = 0
		board.position = Vector3(11.0, 1.22, -2.55)
		stage.world.add_child(board)
		_area("m4_school", school, Vector3(11.2, 1.3, -2.6), 130.0)


## Worlds 5-7 (VillageStory.STORY5-7): pairs, words, tall things. Only
## shapes and the game's own village models, a few draw calls each.
func _build_world567(has: Callable) -> void:
	if has.call("m5_flags"):
		var colors := [Color("8E5BB5"), Color("F2B233")]
		for k in 3:
			var at := Vector3(-10.0 + 1.4 * float(k), 0, 5.9)
			stage.world.add_child(_bar(Vector3(0.08, 2.0, 0.08), at + Vector3(0, 1.0, 0), Color("6E4A2A")))
			for j in 2:
				var flag := _bar(Vector3(0.55, 0.32, 0.03), at + Vector3(0.3, 1.8 - 0.42 * float(j), 0), colors[j])
				stage.world.add_child(flag)
				_w5_flags.append(flag)
		_area("m5_flags", null, Vector3(-8.6, 1.5, 5.9), 120.0)
	if has.call("m5_drums"):
		for k in 2:
			var drum := MeshInstance3D.new()
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.38
			cyl.bottom_radius = 0.38
			cyl.height = 0.55
			drum.mesh = cyl
			drum.material_override = stage.call("plain", Color("C2553A") if k == 0 else Color("2F8FD9"))
			drum.position = Vector3(6.2 + 0.95 * float(k), 0.3, 4.4)
			stage.world.add_child(drum)
			var skin := _bar(Vector3(0.62, 0.03, 0.62), drum.position + Vector3(0, 0.29, 0), Color("F3E6C8"))
			stage.world.add_child(skin)
			_w5_drums.append(drum)
		_area("m5_drums", null, Vector3(6.7, 0.5, 4.4), 100.0)
	if has.call("m5_hill"):
		var hill := MeshInstance3D.new()
		var dome := SphereMesh.new()
		dome.radius = 1.3
		dome.height = 1.6
		hill.mesh = dome
		hill.material_override = stage.call("plain", Color("6FAF4F"))
		hill.position = Vector3(-11.7, -0.2, 1.6)
		stage.world.add_child(hill)
		for k in 2:
			var lamp := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = 0.18
			s.height = 0.36
			lamp.mesh = s
			var mat := stage.call("plain", Color("FFE9A8")) as StandardMaterial3D
			mat.emission_enabled = true
			mat.emission = Color("FFC94A")
			mat.emission_energy_multiplier = 1.8
			lamp.material_override = mat
			lamp.position = Vector3(-12.0 + 0.6 * float(k), 0.75, 1.6)
			stage.world.add_child(lamp)
			_w5_lamps.append(lamp)
		_area("m5_hill", null, Vector3(-11.7, 0.5, 1.6), 110.0)
	if has.call("m6_sign"):
		var at := Vector3(2.0, 0, -5.4)
		stage.world.add_child(_bar(Vector3(0.1, 1.3, 0.1), at + Vector3(0, 0.65, 0), Color("6E4A2A")))
		_w6_sign = _bar(Vector3(1.3, 0.6, 0.06), at + Vector3(0, 1.35, 0), Color("C9A26A"))
		stage.world.add_child(_w6_sign)
		var word := Label3D.new()
		if UITheme.font_arabic:
			word.font = UITheme.font_arabic
		word.text = "اَحَدٌ"
		word.font_size = 120
		word.pixel_size = 0.004
		word.outline_size = 0
		word.modulate = Color("3A2614")
		word.position = at + Vector3(0, 1.36, 0.05)
		stage.world.add_child(word)
		_area("m6_sign", _w6_sign, at + Vector3(0, 1.3, 0), 100.0)
	if has.call("m6_stall"):
		var at := Vector3(9.6, 0, 5.4)
		var stall := stage.call("add_village", "hut", at, 0.5, -0.4) as Node3D
		var book_colors := [Color("C2553A"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233")]
		for k in 4:
			stage.world.add_child(_bar(Vector3(0.22, 0.3, 0.1), at + Vector3(-1.4 + 0.28 * float(k), 0.55, 1.1), book_colors[k]))
		stage.world.add_child(_bar(Vector3(1.3, 0.08, 0.4), at + Vector3(-1.0, 0.38, 1.1), Color("8A5A2B")))
		_area("m6_stall", stall, at + Vector3(-0.8, 0.8, 1.0), 120.0)
	if has.call("m6_field"):
		for k in 3:
			var stack := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.05
			cone.bottom_radius = 0.6
			cone.height = 1.2
			stack.mesh = cone
			stack.material_override = stage.call("plain", Color("D9B44A"))
			stack.position = Vector3(-4.6 + 1.5 * float(k), 0.6, -4.0)
			stage.world.add_child(stack)
			stage.world.add_child(_bar(Vector3(0.04, 0.6, 0.04), stack.position + Vector3(0, 0.85, 0), Color("6E4A2A")))
			var pennant := _bar(Vector3(0.36, 0.22, 0.02), stack.position + Vector3(0.2, 1.05, 0), Color("3E7CB1"))
			stage.world.add_child(pennant)
			_w6_pennants.append(pennant)
		_area("m6_field", null, Vector3(-3.1, 1.0, -4.0), 130.0)
	if has.call("m7_poles"):
		var colors := [Color("E2373E"), Color("2F8FD9"), Color("3FB36B")]
		for k in 3:
			var pole := _bar(Vector3(0.1, 2.2, 0.1), Vector3(8.4 + 0.6 * float(k), 1.1, 3.0), Color("B8A06A"))
			stage.world.add_child(pole)
			var top := _bar(Vector3(0.24, 0.24, 0.24), Vector3(8.4 + 0.6 * float(k), 2.3, 3.0), colors[k])
			stage.world.add_child(top)
			_w7_tops.append(top)
		_area("m7_poles", null, Vector3(9.0, 1.5, 3.0), 110.0)
	if has.call("m7_kite"):
		_w7_kite = _bar(Vector3(0.7, 0.7, 0.03), Vector3(1.2, 4.6, -2.4), Color("C9772B"))
		_w7_kite.rotation.z = PI * 0.25
		stage.world.add_child(_w7_kite)
		var a := Vector3(3.6, 0.6, 1.2)
		var b := _w7_kite.position
		var string := _bar(Vector3(a.distance_to(b), 0.02, 0.02), (a + b) * 0.5, Color("F3E6C8"))
		string.look_at_from_position(string.position, b, Vector3.UP)
		string.rotate_object_local(Vector3.UP, PI * 0.5)
		stage.world.add_child(string)
		_area("m7_kite", _w7_kite, _w7_kite.position, 120.0)
	if has.call("m7_minaret"):
		var at := Vector3(-12.6, 0, -1.8)
		stage.world.add_child(_bar(Vector3(0.8, 4.2, 0.8), at + Vector3(0, 2.1, 0), Color("F0E6D2")))
		stage.world.add_child(_bar(Vector3(1.1, 0.16, 1.1), at + Vector3(0, 3.5, 0), Color("C9A26A")))
		var dome := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.5
		s.height = 0.8
		dome.mesh = s
		dome.material_override = stage.call("plain", Color("3E8E6A"))
		dome.position = at + Vector3(0, 4.45, 0)
		stage.world.add_child(dome)
		_w7_light = OmniLight3D.new()
		_w7_light.light_color = Color("FFE2A0")
		_w7_light.omni_range = 5.0
		_w7_light.light_energy = 0.9
		_w7_light.position = at + Vector3(0, 4.0, 0.6)
		stage.world.add_child(_w7_light)
		_area("m7_minaret", dome, at + Vector3(0, 3.0, 0), 130.0)


## World 2's village story (VillageStory.STORY2): things that hold hands.
func _build_world2(has: Callable) -> void:
	# Two boats tied together on the canal.
	if has.call("m2_boats"):
		for k in 2:
			var boat := stage.call("add_village", "boat", POND_CENTER + Vector3(-0.2 + 1.1 * float(k), 0.02, 1.2), 0.32, 0.1) as Node3D
			if boat:
				stage.call("bob", boat, 0.03, 1.1, 0.0)
				_tied_boats.append(boat)
		var rope := _bar(Vector3(0.5, 0.03, 0.03), POND_CENTER + Vector3(0.35, 0.28, 1.2), Color("C9A26A"))
		stage.world.add_child(rope)
		_area("m2_boats", null, POND_CENTER + Vector3(0.35, 0.5, 1.2), 90.0)
	# Kites on one long string over the back field.
	if has.call("m2_kites"):
		var colors := [Color("E2373E"), Color("F2B233"), Color("2F8FD9"), Color("3FB36B")]
		for k in 4:
			var kite := MeshInstance3D.new()
			var quad := QuadMesh.new()
			quad.size = Vector2(0.8, 0.8)
			kite.mesh = quad
			kite.rotation = Vector3(0, 0, PI * 0.25)
			kite.position = Vector3(-9.0 + 1.8 * float(k), 3.8 + 0.3 * sin(float(k)), -3.5)
			var mat := stage.call("plain", colors[k]) as StandardMaterial3D
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
			kite.material_override = mat
			stage.world.add_child(kite)
			_kites.append(kite)
		_area("m2_kites", null, Vector3(-6.3, 3.8, -3.5), 150.0)
	# The little maktab, its board showing letters joined.
	if has.call("m2_maktab"):
		var school := stage.call("add_village", "house_tin", Vector3(12.4, 0, 1.4), 0.55, -0.5) as Node3D
		var stand := _bar(Vector3(2.0, 1.1, 0.08), Vector3(10.4, 1.2, 2.6), Color("2F5A3A"))
		stage.world.add_child(stand)
		for x: float in [-0.6, 0.6]:
			stage.world.add_child(_bar(Vector3(0.08, 1.2, 0.08), Vector3(10.4 + x * 1.4, 0.6, 2.62), Color("6E4A2A")))
		_maktab_board = Label3D.new()
		if UITheme.font_arabic:
			_maktab_board.font = UITheme.font_arabic
		_maktab_board.text = ListenManager.joined_text(["02_ba", "03_ta"]) + "  " + ListenManager.joined_text(["24_mim", "23_lam"])
		_maktab_board.font_size = 150
		_maktab_board.pixel_size = 0.005
		_maktab_board.modulate = Color(1, 1, 1)
		_maktab_board.outline_size = 0
		_maktab_board.position = Vector3(10.4, 1.22, 2.66)
		stage.world.add_child(_maktab_board)
		_area("m2_maktab", school, Vector3(10.6, 1.3, 2.4), 130.0)
	# A string of paper lanterns from the house to the shop.
	if has.call("m2_lanterns"):
		for k in 9:
			var f := float(k) / 8.0
			var lantern := MeshInstance3D.new()
			var shape := SphereMesh.new()
			shape.radius = 0.16
			shape.height = 0.4
			shape.radial_segments = 8
			shape.rings = 4
			lantern.mesh = shape
			lantern.position = Vector3(lerpf(3.0, 8.0, f), 2.9 - 0.4 * sin(f * PI), lerpf(-8.6, -6.2, f))
			lantern.material_override = stage.call("plain", [Color("FF8A3D"), Color("FFC24A"), Color("E2373E")][k % 3], 0.5)
			stage.world.add_child(lantern)
			_glows.append(lantern)
			_w2_lanterns.append(lantern)
		_area("m2_lanterns", null, Vector3(5.5, 2.7, -7.4), 110.0)
	# The boat race on the canal.
	if has.call("m2_boatrace"):
		for k in 3:
			var racer := stage.call("add_village", "boat", POND_CENTER, 0.26, 0.0) as Node3D
			if racer:
				_race_boats.append([racer, float(k) * 1.3])
		_area("m2_boatrace", null, POND_CENTER + Vector3(0, 0.4, 0), 110.0)
	# The friendship gate over the lane, letters joined along its top.
	if has.call("m2_gate"):
		for x: float in [-2.6, 0.6]:
			stage.world.add_child(_bar(Vector3(0.22, 3.0, 0.22), Vector3(x, 1.5, -6.3), Color("C2553A")))
		stage.world.add_child(_bar(Vector3(3.8, 0.8, 0.25), Vector3(-1.0, 3.2, -6.3), Color("F2E2B8")))
		_gate_label = Label3D.new()
		if UITheme.font_arabic:
			_gate_label.font = UITheme.font_arabic
		_gate_label.text = ListenManager.joined_text(["02_ba", "25_nun", "03_ta"])
		_gate_label.font_size = 160
		_gate_label.pixel_size = 0.006
		_gate_label.modulate = Color("1E5128")
		_gate_label.outline_size = 0
		_gate_label.position = Vector3(-1.0, 3.2, -6.15)
		stage.world.add_child(_gate_label)
		_area("m2_gate", null, Vector3(-1.0, 3.0, -6.3), 110.0)


func _bar(size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	node.mesh = box
	node.position = pos
	node.material_override = stage.call("plain", color)
	return node


## Which story area is under a point of the board ("" for none).
func hit_area(screen: Vector2) -> String:
	var best := ""
	var best_d := INF
	for entry: Array in _areas:
		var anchor: Vector3 = entry[2]
		if entry[0] == "m_station" and _train:
			anchor = _train.position + Vector3(-0.6, 0.4, 0)
		var d: float = (stage.call("project", anchor) as Vector2).distance_to(screen)
		if d < float(entry[3]) and d < best_d:
			best_d = d
			best = str(entry[0])
	return best


## Something the child earned does its thing when tapped.
func poke(id: String) -> void:
	match id:
		"m3_stars":
			for k in _w3_stars.size():
				var tw := create_tween()
				tw.tween_interval(0.12 * float(k))
				tw.tween_property(_w3_stars[k], "scale", Vector3(1.8, 1.8, 1.8), 0.15)
				tw.tween_property(_w3_stars[k], "scale", Vector3.ONE, 0.3)
		"m3_door":
			if _w3_door:
				var tw := create_tween()
				tw.tween_property(_w3_door, "rotation:y", -1.2, 0.5).set_trans(Tween.TRANS_SINE)
				tw.tween_interval(1.0)
				tw.tween_property(_w3_door, "rotation:y", 0.0, 0.6)
		"m3_tower":
			if _w3_light:
				var tw := create_tween()
				tw.tween_property(_w3_light, "light_energy", 3.5, 0.3)
				tw.tween_property(_w3_light, "light_energy", 1.2, 0.8)
		"m4_swings":
			for k in _w4_swings.size():
				var tw := create_tween()
				tw.tween_property(_w4_swings[k], "rotation:x", 0.25, 0.3 + 0.1 * float(k)).set_trans(Tween.TRANS_SINE)
				tw.tween_property(_w4_swings[k], "rotation:x", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		"m4_bells":
			for k in _w4_bells.size():
				var tw := create_tween()
				tw.tween_interval(0.25 * float(k))
				tw.tween_property(_w4_bells[k], "rotation:z", 0.4, 0.12)
				tw.tween_property(_w4_bells[k], "rotation:z", -0.3, 0.16)
				tw.tween_property(_w4_bells[k], "rotation:z", 0.0, 0.2)
		"m5_flags", "m6_field":
			for flag in (_w5_flags if id == "m5_flags" else _w6_pennants):
				var tw := create_tween()
				tw.tween_property(flag, "rotation:y", 0.6, 0.2)
				tw.tween_property(flag, "rotation:y", -0.4, 0.25)
				tw.tween_property(flag, "rotation:y", 0.0, 0.3)
		"m5_drums":
			for k in _w5_drums.size():
				var tw := create_tween()
				tw.tween_interval(0.2 * float(k))
				tw.tween_property(_w5_drums[k], "scale", Vector3(1.15, 0.85, 1.15), 0.08)
				tw.tween_property(_w5_drums[k], "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BOUNCE)
		"m5_hill":
			for lamp in _w5_lamps:
				var tw := create_tween()
				tw.tween_property(lamp, "scale", Vector3(1.8, 1.8, 1.8), 0.2)
				tw.tween_property(lamp, "scale", Vector3.ONE, 0.4)
		"m6_sign", "m6_stall":
			_burst(Vector3(2.0, 1.6, -5.4) if id == "m6_sign" else Vector3(8.8, 1.0, 6.4), Color("F2B233"))
		"m7_poles":
			for k in _w7_tops.size():
				var tw := create_tween()
				tw.tween_interval(0.15 * float(k))
				tw.tween_property(_w7_tops[k], "position:y", 2.9, 0.3).set_trans(Tween.TRANS_SINE)
				tw.tween_property(_w7_tops[k], "position:y", 2.3, 0.4).set_trans(Tween.TRANS_BOUNCE)
		"m7_kite":
			if _w7_kite:
				var tw := create_tween()
				tw.tween_property(_w7_kite, "position:y", 5.4, 0.5).set_trans(Tween.TRANS_SINE)
				tw.tween_property(_w7_kite, "position:y", 4.6, 0.7).set_trans(Tween.TRANS_SINE)
		"m7_minaret":
			if _w7_light:
				var tw := create_tween()
				tw.tween_property(_w7_light, "light_energy", 3.0, 0.3)
				tw.tween_property(_w7_light, "light_energy", 0.9, 0.8)
		"m2_boats":
			for boat in _tied_boats:
				var hop := create_tween()
				hop.tween_property(boat, "position:y", 0.35, 0.18)
				hop.tween_property(boat, "position:y", 0.02, 0.3).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			_burst(Vector3(CANAL_X, 0.5, -10.9), Color("7FC9DD"))
		"m2_kites":
			_kite_boost = 2.5
		"m2_maktab":
			# The board's letters say their names (the approved recordings).
			if _maktab_board:
				var flash := create_tween()
				flash.tween_property(_maktab_board, "modulate", Color("FFE27A"), 0.2)
				flash.tween_property(_maktab_board, "modulate", Color.WHITE, 0.6)
			ListenManager.play_letter_sound("02_ba")
			get_tree().create_timer(1.1).timeout.connect(func() -> void: ListenManager.play_letter_sound("03_ta"))
		"m2_lanterns":
			for k in _w2_lanterns.size():
				var lantern := _w2_lanterns[k]
				var glow := create_tween()
				glow.tween_interval(0.08 * float(k))
				glow.tween_property(lantern, "scale", Vector3.ONE * 1.5, 0.15)
				glow.tween_property(lantern, "scale", Vector3.ONE, 0.3)
		"m2_boatrace":
			_race_boost = 3.0
		"m2_gate":
			_burst(Vector3(-1.0, 3.2, -6.0), Color("FFD54A"), 14)
		"m_bridge":
			for c: Array in _crossers:
				c[2] = float(c[2]) * 2.0
			_burst(Vector3(CANAL_X, 1.0, -7.6), Color("FFE27A"))
		"m_nest":
			for chick in _chicks:
				var hop := create_tween()
				hop.tween_property(chick, "position:y", chick.position.y + 0.35, 0.12)
				hop.tween_property(chick, "position:y", chick.position.y, 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			_burst(Vector3(-2.9, 3.0, -9.2), Color("FFFFFF"))
		"m_pond":
			_fish_jump()
		"m_treasure":
			_burst(Vector3(5.4, 1.4, -6.0), Color("F2C94C"), 16)
		"m_house":
			for glow in _glows:
				if is_instance_valid(glow) and glow.has_meta("window"):
					glow.visible = true
					glow.material_override = stage.call("plain", Color("FFD27A"), 2.5)
			_burst(Vector3(8.5, 3.2, -5.4), Color("DDDDDD"), 8)
		"m_shop":
			_burst(Vector3(2.4, 1.6, -8.6), Color("FF7F50"), 10)
		"m_ghat":
			if _boat:
				var row := create_tween()
				row.tween_property(_boat, "position:x", _boat.position.x - 2.0, 1.2).set_trans(Tween.TRANS_SINE)
				row.tween_property(_boat, "position:x", _boat.position.x, 1.2).set_trans(Tween.TRANS_SINE)
		"m_orchard":
			var mango := stage.call("add_mesh", Props3D.fruit("mango"), Vector3(10.6, 2.0, -4.4), 1.4) as Node3D
			var fall := create_tween()
			fall.tween_property(mango, "position:y", 0.12, 0.5).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			fall.tween_interval(2.0)
			fall.tween_callback(mango.queue_free)
		"m_station":
			_train_boost = 3.0
			_burst(_train.position + Vector3(0.3, 1.0, 0), Color("FFFFFF"), 8)
		"m_playground":
			_swing_boost = 3.0
		"m_repair":
			_burst(Vector3(-10.8, 1.8, -4.0), Color("FFD54A"), 8)
		"m_lamps":
			for bulb in _glows:
				if is_instance_valid(bulb) and not bulb.has_meta("window"):
					bulb.material_override = stage.call("plain", (bulb.material_override as StandardMaterial3D).albedo_color, 3.0)
		"m_island":
			if _island_palm:
				var sway := create_tween()
				sway.tween_property(_island_palm, "rotation:z", 0.25, 0.3)
				sway.tween_property(_island_palm, "rotation:z", -0.2, 0.4)
				sway.tween_property(_island_palm, "rotation:z", 0.0, 0.3)
			_burst(POND_CENTER + Vector3(-2.1, 1.0, -0.2), Color("7FE0FF"), 8)
		"m_garden":
			_burst(Vector3(0.0, 1.0, -5.1), Color("E85A71"), 14)
		"m_fair":
			_burst(Vector3(9.9, 2.0, -9.0), Color("5CC8FF"), 14)
		"m_lights":
			_burst(Vector3(-2.0, 2.6, -7.0), Color("FFD54A"), 14)
		"m_festival":
			_wheel_boost = 3.0
			_burst(Vector3(-12.5, 3.0, -4.5), Color("FF5C5C"), 18)


func _fish_jump() -> void:
	var fish := stage.call("add_model", "res://assets/Kit/fish/fish1.glb", POND_CENTER, 0.8) as Node3D
	if fish == null:
		return
	var start := POND_CENTER + Vector3(randf_range(-1.5, 1.5), 0.0, randf_range(-0.6, 0.6))
	var jump := create_tween()
	jump.tween_method(func(f: float) -> void:
		if is_instance_valid(fish):
			fish.position = start + Vector3(f * 1.2, sin(f * PI) * 1.4, 0)
			fish.rotation.z = -PI * f, 0.0, 1.0, 0.8)
	jump.tween_callback(fish.queue_free)
	_burst(start, Color(0.8, 0.95, 1.0), 6)


## A little burst of bright bits (a tap's answer).
func _burst(at: Vector3, color: Color, count: int = 10) -> void:
	for k in count:
		var bit := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.08, 0.08, 0.08)
		bit.mesh = box
		bit.material_override = stage.call("plain", color, 1.4)
		bit.position = at
		stage.world.add_child(bit)
		var a := TAU * float(k) / float(count)
		_fx.append([bit, 0.0, 0.9, Vector3(cos(a) * 1.6, 2.4 + randf() * 1.2, sin(a) * 1.6)])


## The next village area not opened yet: [name, missions still to go], or [].
static func next_milestone(done: int, world: String = "letters") -> Array:
	if world != "letters":
		for entry: Array in VillageStory.story_of(world):
			if not Rewards.has(str(entry[0])) and int(entry[1]) > done:
				return [str(entry[2]), maxi(1, int(entry[1]) - done)]
		return []
	for entry: Array in MILESTONES:
		if not Rewards.has(str(entry[0])) and int(entry[1]) > done:
			return [str(entry[2]), maxi(1, int(entry[1]) - done)]
	for entry: Array in MILESTONES:
		if not Rewards.has(str(entry[0])):
			return [str(entry[2]), 1]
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
			stage.call("add_doel", Vector3(0.05, 2.22, 0.1), 1.2, 0.4, root)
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


## A warm window for evening and night: a lit pane in front of the wall,
## a soft light that spills onto the ground, and a thread of chimney smoke.
func _glow_window(at: Vector3, parent: Node3D = null) -> void:
	var window := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.62, 0.46)
	window.mesh = quad
	window.position = at + Vector3(0, 0, 0.32)
	window.material_override = stage.call("plain", Color("FFD27A"), 0.0)
	window.visible = false
	(parent if parent != null else stage.world).add_child(window)
	window.set_meta("window", true)
	# A few real lights only (phones): later windows glow without one.
	var lit := 0
	for g in _glows:
		if is_instance_valid(g) and g.has_meta("window") and g.get_child_count() > 0 and g.get_child(0) is OmniLight3D:
			lit += 1
	if lit < 4:
		var spill := OmniLight3D.new()
		spill.light_color = Color("FFB45E")
		spill.light_energy = 1.3
		spill.omni_range = 3.2
		spill.position = Vector3(0, -0.2, 0.7)
		window.add_child(spill)
	var smoke := CPUParticles3D.new()
	smoke.amount = 10
	smoke.lifetime = 3.2
	smoke.position = Vector3(0.5, 1.9, -0.8)
	smoke.direction = Vector3(0.15, 1, 0)
	smoke.spread = 8.0
	smoke.gravity = Vector3(0.1, 0.25, 0)
	smoke.initial_velocity_min = 0.25
	smoke.initial_velocity_max = 0.45
	smoke.scale_amount_min = 0.6
	smoke.scale_amount_max = 1.3
	var puff := SphereMesh.new()
	puff.radius = 0.14
	puff.height = 0.28
	puff.radial_segments = 6
	puff.rings = 3
	smoke.mesh = puff
	var grey := StandardMaterial3D.new()
	grey.albedo_color = Color(0.82, 0.82, 0.88, 0.45)
	grey.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	grey.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smoke.material_override = grey
	window.add_child(smoke)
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
		var bird := stage.call("add_doel", Vector3(0, 6, -6), 2.2) as Node3D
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
	for light in _lamp_lights:
		light.light_energy = (2.6 if kind == "night" else 1.4) if dark else 0.0
	if kind == "night":
		# A clear moonlit night: dark enough to feel like night, bright
		# enough for small eyes to see the village.
		stage.sun.light_energy = 0.45
		stage.sun.light_color = Color("B8C8FF")
		stage.env.ambient_light_color = Color(0.34, 0.40, 0.62)
	_night_glow.visible = dark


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
	_swing_boost = maxf(0.0, _swing_boost - delta)
	for seat in _swings:
		if is_instance_valid(seat):
			seat.rotation.x = sin(t * 1.6) * (0.45 + 0.35 * minf(1.0, _swing_boost))
	_tick_story(delta)
	for entry in _butterflies:
		var fly_node: Node3D = entry[0]
		var ph := t * 0.8 + float(entry[2])
		fly_node.position = (entry[1] as Vector3) + Vector3(sin(ph) * 2.2, 0.4 + 0.3 * sin(ph * 2.3), cos(ph * 0.7) * 0.8)
		var flap := sin(t * 18.0 + float(entry[2])) * 0.9
		(fly_node.get_node("WingL") as Node3D).rotation.z = flap
		(fly_node.get_node("WingR") as Node3D).rotation.z = -flap
	for entry in _birds:
		_tick_bird(entry, delta)
	if time_of_day == "night" or time_of_day == "evening":
		# Lamps flicker softly, like a flame.
		var base := 2.6 if time_of_day == "night" else 1.4
		for i in _lamp_lights.size():
			_lamp_lights[i].light_energy = base * (0.9 + 0.1 * sin(t * 7.0 + float(i) * 1.7) * sin(t * 3.1 + float(i)))
	if time_of_day == "night":
		for fly in _fireflies:
			var s := float(fly.get_meta("seed"))
			fly.position = Vector3(sin(t * 0.3 + s) * 9.0 + cos(s * 3.0) * 3.0, 0.6 + 0.5 * sin(t * 0.9 + s * 2.0), -2.0 + cos(t * 0.25 + s) * 4.0)
			fly.scale = Vector3.ONE * (0.6 + 0.4 * sin(t * 4.0 + s * 5.0))
	_tick_hero(delta)


func _tick_world2(delta: float) -> void:
	_kite_boost = maxf(0.0, _kite_boost - delta)
	for k in _kites.size():
		var kite := _kites[k]
		kite.position.y = 3.8 + 0.3 * sin(t * (1.1 + _kite_boost) + float(k)) + _kite_boost * 0.15
		kite.rotation.y = 0.3 * sin(t * 0.8 + float(k))
	_race_boost = maxf(0.0, _race_boost - delta)
	for entry: Array in _race_boats:
		var racer: Node3D = entry[0]
		if not is_instance_valid(racer):
			continue
		entry[1] = float(entry[1]) + delta * (0.3 + 0.6 * minf(1.0, _race_boost))
		var a := float(entry[1])
		racer.position = POND_CENTER + Vector3(cos(a) * 1.9, 0.02, sin(a) * 1.1)
		racer.rotation.y = -a


func _tick_story(delta: float) -> void:
	_tick_world2(delta)
	# Villagers walk the lane and over the bridge, back and forth.
	for c: Array in _crossers:
		var node: Node3D = c[0]
		if not is_instance_valid(node):
			continue
		c[1] = float(c[1]) + delta * float(c[2])
		c[2] = move_toward(float(c[2]), 0.2, delta * 0.2)
		var f := 0.5 + 0.5 * sin(float(c[1]))
		var x := lerpf(-11.0, -3.2, f)
		var going := cos(float(c[1])) > 0.0
		var on_bridge := clampf(1.0 - absf(x - CANAL_X) / 1.7, 0.0, 1.0)
		node.position = Vector3(x, 0.45 * sin(on_bridge * PI * 0.5), -7.6)
		node.rotation.y = PI * 0.5 if going else -PI * 0.5
	# The little train runs along the front, back and forth.
	if _train:
		_train_boost = maxf(0.0, _train_boost - delta)
		_train_x += _train_dir * delta * (0.9 + 1.6 * minf(1.0, _train_boost))
		if _train_x > 9.5 or _train_x < -9.5:
			_train_dir = -_train_dir
			_train_x = clampf(_train_x, -9.5, 9.5)
		_train.position = Vector3(_train_x, 0.06, RAIL_Z)
		_train.rotation.y = 0.0 if _train_dir > 0.0 else PI
	if _wheel:
		_wheel_boost = maxf(0.0, _wheel_boost - delta)
		_wheel.rotate_object_local(Vector3(0, 0, 1), delta * (0.4 + 1.6 * minf(1.0, _wheel_boost)))
	for i in range(_fx.size() - 1, -1, -1):
		var e: Array = _fx[i]
		var bit: Node3D = e[0]
		e[1] = float(e[1]) + delta
		if not is_instance_valid(bit) or float(e[1]) >= float(e[2]):
			if is_instance_valid(bit):
				bit.queue_free()
			_fx.remove_at(i)
			continue
		var v: Vector3 = e[3]
		v.y -= 9.0 * delta
		e[3] = v
		bit.position += v * delta


## A doel flies a slow loop over the village, then perches on the back
## trees for a while, then flies again.
func _tick_bird(entry: Array, delta: float) -> void:
	var bird: Node3D = entry[0]
	entry[4] = float(entry[4]) + delta
	if str(entry[3]) == "fly":
		var ph := t * 0.25 + float(entry[1])
		bird.position = Vector3(sin(ph) * 11.0, 5.5 + sin(ph * 2.0) * 0.8, -3.0 + cos(ph) * 5.0)
		bird.rotation.y = atan2(cos(ph) * 11.0, -sin(ph) * 5.0) - PI * 0.5
		bird.scale = Vector3.ONE * 2.2  # the model flaps its own wings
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
