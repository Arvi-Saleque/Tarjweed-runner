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
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Animals = preload("res://scripts/world/animals.gd")
const Critter = preload("res://scripts/world/critter.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const CANAL_X := -7.2
const RAIL_Z := 5.6
## The bamboo bridge over the canal: 3.5 m, its deck where the walkers step.
const BRIDGE_SCALE := Vector3(0.54, 0.44, 0.54)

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

## How wide each piece stands on the ground (for the ring and the dust), in metres.
const WIDTHS := {"hut": 4.2, "village_house": 4.4, "mango_tree": 3.0, "jackfruit_tree": 2.8, "banana": 2.0, "coconut": 1.6, "palm_tree": 1.8, "haystack": 2.4, "boat": 3.0,
	"flower_garden": 2.7, "lotus_pond": 3.7, "bamboo_bridge": 3.8, "bunting": 4.0, "nagordola": 3.0, "swing": 3.0, "cow": 2.2, "fence": 2.8, "tea_bush": 2.4,
	"hen": 1.2, "duck": 1.2, "pot": 1.6, "hero": 1.3, "firefly_jar": 1.1, "lantern_post": 1.2, "bird_house": 1.2, "tiger_cub": 1.5, "tubewell": 1.9}

var stage: Control
## Stars, dust and rings (one draw each), and the ring under a chosen thing.
var fx: Node3D
var _mark: MeshInstance3D
var _mark_on: float = 0.0
var _mark_to: float = 0.0
var pieces_root: Node3D
var hero: Node3D
var _hero_target: Vector3 = Vector3.ZERO
var _hero_wait: float = 1.0
var _hero_walking: bool = false
## The families, the farmer, the cattle and the birds of the village.
var life: Node3D
var _keeper: MultiMeshInstance3D
var _birds: Array = []        # [node, phase, perch, mode]
var _clouds: Array[Node3D] = []
var _glows: Array[MeshInstance3D] = []
var _fireflies: Array[MeshInstance3D] = []
var _swings: Array[Node3D] = []
var _rain: CPUParticles3D
var t: float = 0.0
var time_of_day: String = "day"
## Story areas the child can tap: [reward id, node, anchor, radius px].
var _areas: Array = []
var _crossers: Array = []     # [node, phase, speed] walking the lane over the bridge
var _chicks: Array[Node3D] = []
var _train: Node3D
var _train_x: float = -9.0
## The engine, its carriages and every pair of wheels: [node, radius].
const TRAIN_SIZE := 0.52
var _train_wheels: Array = []
var _train_dir: float = 1.0
var _train_boost: float = 0.0
var _smoke_wait: float = 0.0
var _lamp_lights: Array[OmniLight3D] = []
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
	stage.call("look", Vector3(0.0, 9.6, 15.0), Vector3(0.0, 0.1, -1.5), 40.0)
	_build_land()
	fx = PlaceStage.new()
	fx.name = "Effects"
	fx.set("stage", stage)
	fx.set("_low", GraphicsSettings.get_level() == "low")
	stage.world.add_child(fx)
	fx.call("add_effects")
	_build_mark()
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
	_build_life()
	_welcome(Rewards.fresh("village"))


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
	# One painted meadow: lanes, yards and garden earth (tools/blender/places, village_land.gd).
	var look := PlaceStage.made(NatureMeshes.GROUND_SHADER) as ShaderMaterial
	look.set_shader_parameter("map", load("res://assets/premium/myvillage/T_Land.png"))
	look.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	look.set_shader_parameter("box", PlaceStage.LAND_BOX)
	var land := MeshInstance3D.new()
	land.name = "Land"
	land.mesh = PlaceStage.model("place_land", "res://assets/premium/places/")
	land.material_override = look
	land.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.position.y = -0.01
	stage.world.add_child(land)
	# Paddy fields at the back, a lane across, trees all round.
	for k in 9:
		for row in 2:
			var x := -24.0 + 5.6 * float(k)
			if absf(x + 12.4) < 6.5 or absf(x - CANAL_X) < 2.4:
				continue   # the mosque and the canal
			for half in 2:
				stage.call("add_nature", ["rice_a", "rice_b", "mustard"][(k + row) % 3], Vector3(x + 2.4 * float(half), _hill(-15.8 - 2.6 * float(row)), -15.8 - 2.6 * float(row)), 1.0).rotation.y = 0.0
	var back := [["kit_round_tree_a", -18.0, -17.0], ["kit_tree_b", -11.0, -18.0], ["krishnachura", -4.0, -17.5], ["coconut", 2.0, -16.5],
		["kit_round_tree_b", 8.0, -17.5], ["taal", 13.0, -16.0], ["kit_tree_c", 19.0, -17.0], ["bamboo", -22.0, -10.0],
		["kit_round_tree_a", 22.0, -9.0], ["banana", -16.0, -8.6], ["kit_palm_bend", 17.0, -8.5]]
	for entry in back:
		var kind := str(entry[0])
		var pos := Vector3(float(entry[1]), _hill(float(entry[2])), float(entry[2]))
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
	stage.call("_add_woods")
	for k in 6:
		stage.call("add_nature", ["rock_a", "rock_b", "rock_c"][k % 3], Vector3(-3.5 + 1.1 * float(k), -0.12, 4.8 + 0.25 * sin(float(k) * 1.7)), 0.34, float(k))
	# The mosque by the paddy and two homes beyond the lane.
	stage.call("add_village", "mosque", Vector3(-12.4, _hill(-12.2), -12.2), 0.85, 0.3)
	stage.call("add_village", "house_mud_b_low", Vector3(4.6, _hill(-14.6), -14.6), 0.8, -0.1)
	stage.call("add_village", "house_tin_a_low", Vector3(14.6, _hill(-13.2), -13.2), 0.8, -0.35)
	# The canal behind the lane (the bamboo bridge goes over it).
	stage.call("add_water", Vector3(CANAL_X, 0.03, -8.3), Vector2(1.5, 4.6), false)
	for k in 7:
		stage.call("add_nature", ["reed", "kash", "taro"][k % 3], Vector3(CANAL_X - 1.2 + 0.4 * float(k), 0.0, -10.5 - 0.3 * float(k % 2)), 0.62, float(k) * 1.7)
	# The pond (always there) with a muddy bank.
	stage.call("add_water", POND_CENTER, POND_SIZE)
	for k in 9:
		var a := TAU * float(k) / 9.0 + 0.35
		var edge := POND_CENTER + Vector3(cos(a) * POND_SIZE.x * 0.56, 0, sin(a) * POND_SIZE.y * 0.62)
		if sin(a) > 0.25 and k % 2 == 0:
			continue   # the child looks in from here
		stage.call("add_nature", ["reed", "fern", "grass_b", "taro", "kash"][k % 5], edge, [0.55, 0.6, 1.1, 0.6, 0.5][k % 5], float(k) * 1.3)
	# Clouds that drift.
	for k in 5:
		var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4],
			Vector3(-30.0 + 15.0 * float(k), 13.0 + 2.0 * float(k % 2), -34.0 - 4.0 * float(k % 3)), 2.6) as Node3D
		if cloud:
			cloud.set_meta("speed", 0.5 + 0.2 * float(k % 3))
			_clouds.append(cloud)


## The meadow rises a little behind the lane (as PlaceStage.ground).
func _hill(z: float) -> float:
	return 0.9 * smoothstep(-9.0, -17.0, z)


## A thing of the village kit.
func _thing(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	return stage.call("add_village", kind, at, size, turn, parent) as MeshInstance3D


func _area(id: String, _node: Node3D, anchor: Vector3, radius: float = 90.0) -> void:
	# (The node itself is not kept: still things are joined into one mesh.)
	_areas.append([id, null, anchor, radius])


func _build_milestones() -> void:
	var has := func(id: String) -> bool: return Rewards.has(id)
	# 1. The bamboo bridge over the canal (broken until the first mission).
	var bridge := stage.call("add_village", "bridge_bamboo", Vector3(CANAL_X, 0.0, -7.6)) as Node3D
	bridge.scale = BRIDGE_SCALE
	if has.call("m_bridge"):
		_area("m_bridge", bridge, bridge.position + Vector3(0, 0.6, 0), 110.0)
		# A mother with her child by the hand, and a farmer coming the other way.
		var mother := _critter("mother", ["hand"], Vector3(-11.0, 0, -7.6))
		var child := Critter.new().setup("visitor_child", ["hand"])
		child.position = Vector3(-0.62, 0.0, 0.0)
		mother.add_child(child)
		_crossers.append([mother, 0.0, 0.10])
		_crossers.append([_critter("farmer", ["carry"], Vector3(-3.0, 0, -7.4)), 2.4, 0.10])
	else:
		bridge.scale = BRIDGE_SCALE * Vector3(0.35, 0.6, 1.0)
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
		for k in 4:
			var a := TAU * float(k) / 4.0
			stage.call("add_kit", "kit_lily_small", POND_CENTER + Vector3(cos(a) * 2.2, 0.03, sin(a) * 1.1), 1.0)
			if k % 2 == 0:
				stage.call("add_kit", "kit_shapla", POND_CENTER + Vector3(cos(a) * 2.2, 0.05, sin(a) * 1.1), 0.25)
		_area("m_pond", null, POND_CENTER + Vector3(0.8, 0.2, 0.2), 150.0)
	# 4. The treasure pot found on the mission.
	if has.call("m_treasure"):
		var pot := _thing("treasure_pot", Vector3(5.4, 0, -6.0), 0.95, 0.3)
		_area("m_treasure", pot, pot.position + Vector3(0, 0.6, 0))
	# 5. The child's own little house.
	if has.call("m_house"):
		var house := stage.call("add_village", "house_tin_b", Vector3(8.5, 0, -5.4), 1.0, -0.3) as Node3D
		_glow_window(house.transform * (PremiumMeshes.WINDOWS["house_tin_b"] as Vector3), null, -0.3)
		_area("m_house", house, Vector3(8.5, 1.4, -5.0), 120.0)
	# 6. The village shop on the lane.
	if has.call("m_shop"):
		stage.call("add_village", "shop_grocery", Vector3(2.4, 0, -10.2), 0.6, 0.0)
		_keeper = _critter("shopkeeper", ["give", "talk", "look", "idle"], Vector3(3.2, 0, -8.9), 0.85)
		_area("m_shop", _keeper, Vector3(2.4, 1.0, -9.0), 110.0)
	# 7. The ghat and the boat.
	if has.call("m_ghat"):
		stage.call("add_place", "ghat_steps", POND_CENTER + Vector3(0.6, 0, -POND_SIZE.y * 0.5 - 0.3), 0.35, PI * 0.5)
		_boat = stage.call("add_village", "boat", POND_CENTER + Vector3(1.4, 0, 0.6), 0.6, 0.2) as Node3D
		stage.call("bob", _boat, 0.04, 1.3)
		_area("m_ghat", _boat, _boat.position + Vector3(0, 0.4, 0), 90.0)
	# 8. The orchard.
	if has.call("m_orchard"):
		for k in 4:
			# Behind the school board, so its letters stay free.
			var tree_pos := Vector3(10.6 + 2.2 * float(k % 2), 0, -6.6 + 2.0 * float(k / 2))
			stage.call("add_village", "mango" if k % 2 == 0 else "jackfruit", tree_pos, 0.42, float(k))
			for f in 4:
				var a := TAU * float(f) / 4.0
				stage.call("add_mesh", Props3D.fruit("mango" if k % 2 == 0 else "jackfruit"), tree_pos + Vector3(cos(a) * 1.05, 1.35 + 0.25 * float(f % 2), sin(a) * 1.05), 1.2)
		_area("m_orchard", null, Vector3(11.7, 1.6, -4.2), 140.0)
	# 9. The little railway along the front and its train.
	if has.call("m_station"):
		for k in 14:
			_thing("track", Vector3(-13.0 + 2.0 * float(k), 0.0, RAIL_Z)).scale = Vector3(1.0, 0.45, 0.45)
		_train = Node3D.new()
		stage.world.add_child(_train)
		var rolling := Node3D.new()
		rolling.scale = Vector3.ONE * TRAIN_SIZE
		rolling.position.y = 0.10
		_train.add_child(rolling)
		_train_part("engine", Vector3.ZERO, rolling)
		for x: float in [-0.051, -0.467, -0.883]:
			_train_wheels.append([_train_part("wheel_big", Vector3(x, 0.194, 0.0), rolling), 0.194])
		for x: float in [0.716, 0.294]:
			_train_wheels.append([_train_part("wheel_small", Vector3(x, 0.134, 0.0), rolling), 0.134])
		for k in 2:
			var car_x := -2.16 - 1.57 * float(k)
			_thing(["car_coach_red", "car_mango"][k], Vector3(car_x, 0, 0), 1.0, 0.0, rolling)
			for x: float in [-0.42, 0.42]:
				_train_wheels.append([_train_part("wheel_small", Vector3(car_x + x, 0.134, 0.0), rolling), 0.134])
		stage.call("add_village", "station", Vector3(11.0, 0, 4.7), 0.34)
		_area("m_station", _train, Vector3.ZERO, 110.0)
	# 10. The playground.
	if has.call("m_playground"):
		var swing := _make_swing()
		swing.position = Vector3(-2.6, 0, 3.6)
		stage.call("add_village", "slide", Vector3(-0.6, 0, 3.8), 0.95, -0.4)
		stage.world.add_child(swing)
		_area("m_playground", swing, Vector3(-1.8, 1.2, 3.7), 120.0)
	# 11. After the storm: new fences and a mended shed.
	if has.call("m_repair"):
		for k in 4:
			stage.call("add_village", "fence", Vector3(4.6 + 2.4 * float(k), 0, -6.7))
		var shed := stage.call("add_village", "house_tin_c", Vector3(-11.4, 0, -4.4), 0.5, 0.5) as Node3D
		_thing("bamboo_tall", Vector3(-10.35, 0, -3.5), 0.62).rotation.z = 0.35
		_area("m_repair", shed, Vector3(-11.2, 1.0, -4.2), 110.0)
	# 12. Lamps along the lane (they light up in the evening and at night).
	if has.call("m_lamps"):
		for x: float in [-11.0, -4.2, 1.6, 7.4]:
			_thing("lantern_post", Vector3(x - 0.62, 0, -6.95), 1.15)
			var bulb := _glow_ball(Vector3(x, 2.07, -6.95), 0.10, Color("FFE3A0"))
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
		var island := _thing("islet", POND_CENTER + Vector3(-2.1, 0.02, -0.2), 0.85)
		_island_palm = stage.call("add_nature", "coconut", island.position + Vector3(0, 0.12, 0), 0.42, 0.6) as Node3D
		_area("m_island", island, island.position + Vector3(0, 0.6, 0), 80.0)
	# 14. The flower garden with butterflies.
	if has.call("m_garden"):
		for k in 3:
			_thing("flower_bed", Vector3(-1.75 + 1.75 * float(k), 0, -5.05 - 0.16 * float(k % 2)), 0.70, 0.06 * float(k - 1))
		for k in 10:
			stage.call("add_nature", ["flower_red", "flower_yellow", "flower_purple", "flower_pink"][k % 4], Vector3(-2.7 + 0.6 * float(k), 0, -4.2 - 0.12 * float(k % 3)), 0.95, float(k))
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
			var x := -11.0 + 0.95 * float(k)
			_glows.append(_glow_ball(Vector3(x, 2.5 - 0.35 * sin(fmod(x + 11.0, 5.6) / 5.6 * PI), -7.0), 0.085, colors[k % colors.size()]))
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
			star.mesh = PlaceStage.model("star", "res://assets/premium/places/")
			var mat := (stage.call("plain", Color("FFE27A"), 1.1) as StandardMaterial3D).duplicate() as StandardMaterial3D
			star.material_override = mat
			star.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			star.position = Vector3(-3.0 + 1.0 * float(k), 4.6 + 0.35 * sin(float(k) * 1.3), -5.0)
			stage.world.add_child(star)
			_w3_stars.append(star)
			if k > 0:
				var a := _w3_stars[k - 1].position
				var b := star.position
				var link := _bar(Vector3(a.distance_to(b), 0.022, 0.022), (a + b) * 0.5, Color("FFF3C4"))
				link.rotation.z = atan2(b.y - a.y, b.x - a.x)
				stage.world.add_child(link)
		_area("m3_stars", null, Vector3(0, 4.6, -5.0), 160.0)
	if has.call("m3_door"):
		var at := Vector3(4.6, 0, -4.2)
		_thing("secret_door", at, 1.0, -0.12)
		_w3_door = _thing("secret_leaf", at + Vector3(-0.47, 0.06, 0.12), 1.0, -0.12)
		_area("m3_door", _w3_door, at + Vector3(0, 1.0, 0), 100.0)
	if has.call("m3_tower"):
		var base := POND_CENTER + Vector3(3.2, 0, -2.0)
		_thing("light_tower", base)
		_w3_light = OmniLight3D.new()
		_w3_light.light_color = Color("FFD27A")
		_w3_light.omni_range = 6.0
		_w3_light.light_energy = 1.2
		_w3_light.position = base + Vector3(0, 3.1, 0)
		stage.world.add_child(_w3_light)
		var lamp := _glow_ball(base + Vector3(0, 3.08, 0), 0.17, Color("FFE9A8"), 2.0)
		_area("m3_tower", lamp, lamp.position, 110.0)
	if has.call("m4_flowers"):
		for k in 5:
			_thing("tall_flowers", Vector3(3.3 + 0.78 * float(k), 0, 6.62 + 0.22 * float(k % 2)), 0.95, 0.5 * float(k))
		_area("m4_flowers", null, Vector3(4.8, 0.6, 6.7), 110.0)
	if has.call("m4_swings"):
		_thing("swing_triple", Vector3(0.1, 0, 7.0), 0.92)
		for k in 3:
			var swing := Node3D.new()
			swing.position = Vector3(-1.45 + 1.55 * float(k), 2.17, 7.0)
			stage.world.add_child(swing)
			_thing("swing_seat", Vector3.ZERO, 0.92, 0.0, swing)
			_w4_swings.append(swing)
		_area("m4_swings", null, Vector3(0.1, 0.8, 7.0), 120.0)
	if has.call("m4_bells"):
		_thing("bell_frame", Vector3(8.2, 0, -2.4))
		for k in 3:
			_w4_bells.append(_thing(["bell_red", "bell_blue", "bell_green"][k], Vector3(7.4 + 0.8 * float(k), 2.32, -2.4)))
		_area("m4_bells", null, Vector3(8.2, 2.3, -2.4), 110.0)
	if has.call("m4_school"):
		var school := stage.call("add_village", "house_tin_d", Vector3(13.0, 0, -3.6), 0.6, -0.9) as Node3D
		_thing("board_stand", Vector3(11.0, 0, -2.62), 0.98)
		var board := Label3D.new()
		if UITheme.font_arabic:
			board.font = UITheme.font_arabic
		board.text = "بَ بِ بُ"
		board.font_size = 150
		board.pixel_size = 0.005
		board.outline_size = 0
		board.position = Vector3(11.0, 1.20, -2.55)
		stage.world.add_child(board)
		_area("m4_school", school, Vector3(11.2, 1.3, -2.6), 130.0)


## Worlds 5-7 (VillageStory.STORY5-7): pairs, words, tall things. Only
## shapes and the game's own village models, a few draw calls each.
func _build_world567(has: Callable) -> void:
	if has.call("m5_flags"):
		for k in 3:
			var at := Vector3(-10.0 + 1.4 * float(k), 0, 5.9 + 0.9)
			_thing("flag_pole", at)
			for j in 2:
				_w5_flags.append(_thing(["flag_violet", "flag_gold"][j], at + Vector3(0.03, 1.88 - 0.44 * float(j), 0)))
		_area("m5_flags", null, Vector3(-8.6, 1.5, 6.8), 120.0)
	if has.call("m5_drums"):
		for k in 2:
			_w5_drums.append(_thing(["dhol_red", "dhol_blue"][k], Vector3(6.1 + 1.05 * float(k), 0, 4.35), 0.95, 0.4 - 0.8 * float(k)))
		_area("m5_drums", null, Vector3(6.7, 0.5, 4.4), 100.0)
	if has.call("m5_hill"):
		_thing("little_hill", Vector3(-11.7, 0, 1.6))
		for k in 2:
			_w5_lamps.append(_glow_ball(Vector3(-12.04 + 0.68 * float(k), 1.54, 1.48), 0.11, Color("FFE9A8"), 1.8))
		_area("m5_hill", null, Vector3(-11.7, 0.5, 1.6), 110.0)
	if has.call("m6_sign"):
		var at := Vector3(2.0, 0, -5.4)
		_w6_sign = _thing("word_sign", at)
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
		var stall := stage.call("add_village", "stall_b", at + Vector3(-0.95, 0, 0.9), 0.5) as Node3D
		_thing("book_table", at + Vector3(-1.0, 0, 1.75), 0.72)
		_area("m6_stall", stall, at + Vector3(-0.8, 0.8, 1.0), 120.0)
	if has.call("m6_field"):
		for k in 3:
			var at := Vector3(-4.6 + 1.5 * float(k), 0.0, -4.0)
			stage.call("add_village", "haystack", at, 0.38)
			_thing("flag_pole", at + Vector3(0, 0.55, 0), 0.6)
			_w6_pennants.append(_thing("flag_gold" if k % 2 else "flag_violet", at + Vector3(0.02, 1.70, 0), 0.62))
		_area("m6_field", null, Vector3(-3.1, 1.0, -4.0), 130.0)
	if has.call("m7_poles"):
		for k in 3:
			_thing("bamboo_tall", Vector3(8.4 + 0.6 * float(k), 0, 3.0), 0.82)
			_w7_tops.append(_thing(["pole_top_red", "pole_top_blue", "pole_top_green"][k], Vector3(8.42 + 0.6 * float(k), 2.36, 3.05)))
		_area("m7_poles", null, Vector3(9.0, 1.5, 3.0), 110.0)
	if has.call("m7_kite"):
		_w7_kite = _thing("kite_gold", Vector3(1.2, 4.6, -2.4), 1.15, 0.0)
		var a := Vector3(3.6, 0.6, 1.2)
		var b := _w7_kite.position
		var string := _bar(Vector3(a.distance_to(b), 0.014, 0.014), (a + b) * 0.5, Color("F3E6C8"))
		string.look_at_from_position(string.position, b, Vector3.UP)
		string.rotate_object_local(Vector3.UP, PI * 0.5)
		stage.world.add_child(string)
		_area("m7_kite", _w7_kite, _w7_kite.position, 120.0)
	if has.call("m7_minaret"):
		var at := Vector3(-12.6, 0, -1.8)
		var dome := stage.call("add_village", "minaret", at, 0.85) as Node3D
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
		for k in 4:
			_kites.append(_thing(["kite_red", "kite_gold", "kite_blue", "kite_green"][k], Vector3(-9.0 + 1.8 * float(k), 3.8 + 0.3 * sin(float(k)), -3.5)))
			if k > 0:
				var a := _kites[k - 1].position
				var b := _kites[k].position
				var string := _bar(Vector3(a.distance_to(b), 0.012, 0.012), (a + b) * 0.5, Color("FFF6E0"))
				string.rotation.z = atan2(b.y - a.y, b.x - a.x)
				stage.world.add_child(string)
		_area("m2_kites", null, Vector3(-6.3, 3.8, -3.5), 150.0)
	# The little maktab, its board showing letters joined.
	if has.call("m2_maktab"):
		var school := stage.call("add_village", "maktab", Vector3(12.4, 0, 1.4), 0.6, -0.5) as Node3D
		_thing("board_stand", Vector3(10.4, 0, 2.6))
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
			var lantern := _glow_ball(Vector3(lerpf(3.0, 8.0, f), 2.9 - 0.4 * sin(f * PI), lerpf(-8.6, -6.2, f)), 0.15, [Color("FF8A3D"), Color("FFC24A"), Color("E2373E")][k % 3], 0.5)
			lantern.scale.y *= 1.25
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
		stage.call("add_village", "gate", Vector3(-1.0, 0, -6.45), 0.95)
		_thing("gate_board", Vector3(-1.0, 3.2, -6.3))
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


## A small round light (lamps, lanterns, coloured bulbs).
func _glow_ball(at: Vector3, radius: float, color: Color, shine: float = 0.4) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = PlaceStage.model("drop", "res://assets/premium/fishing/")
	node.scale = Vector3.ONE * radius
	node.position = at
	node.material_override = stage.call("plain", color, shine)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)
	return node


func _train_part(kind: String, at: Vector3, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = PlaceStage.model(kind, "res://assets/premium/train/")
	node.material_override = PlaceStage.plain()
	node.position = at
	parent.add_child(node)
	return node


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
				tw.tween_property(_w3_door, "rotation:y", -1.5, 0.5).set_trans(Tween.TRANS_SINE)
				tw.tween_interval(1.0)
				tw.tween_property(_w3_door, "rotation:y", -0.12, 0.6)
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
			if _keeper:
				_keeper.call("play", "salam")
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
	for one: Dictionary in life.get("list"):
		if one["kind"] == "fish":
			life.call("jump", one)


## A little burst of bright bits (a tap's answer).
func _burst(at: Vector3, color: Color, count: int = 10) -> void:
	for k in count:
		var a := TAU * float(k) / float(count) + randf() * 0.4
		fx.call("_drop", at, Vector3(cos(a) * randf_range(0.8, 1.9), 2.2 + randf() * 1.4, sin(a) * 1.4), 1.1, randf_range(0.10, 0.18), color if k % 3 else Color("FFF3B0"), true)


## The soft ring on the ground: where a thing stands, or would stand.
func _build_mark() -> void:
	_mark = MeshInstance3D.new()
	_mark.name = "Mark"
	_mark.mesh = NatureMeshes.shadow_mesh()
	_mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mark.set_meta("moves", true)
	_mark.material_override = PlaceStage.made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform vec4 color : source_color = vec4(1.0, 0.86, 0.36, 1.0);
uniform float on = 0.0;
varying vec2 p;
void vertex() { p = VERTEX.xz * 2.0; }
void fragment() {
	float r = length(p);
	float wide = 0.78 + 0.05 * sin(TIME * 4.0);
	float ring = smoothstep(0.075, 0.03, abs(r - wide)) * (0.65 + 0.35 * step(0.0, sin(atan(p.y, p.x) * 9.0 + TIME * 1.5)));
	ALBEDO = mix(color.rgb, vec3(1.0), 0.35 * ring);
	ALPHA = on * max(ring * 0.95, smoothstep(wide, 0.0, r) * 0.30);
}
""")
	(_mark.material_override as ShaderMaterial).render_priority = 1
	_mark.visible = false
	stage.world.add_child(_mark)


## Shows the ring under a thing of this width ("ok": green, it goes here; "away": red, over the basket).
func mark(at: Vector3, wide: float, kind: String = "chosen") -> void:
	_mark.position = Vector3(at.x, 0.045, at.z)
	_mark.scale = Vector3(wide, 1.0, wide * 0.86)
	(_mark.material_override as ShaderMaterial).set_shader_parameter("color", {"chosen": Color("FFD65A"), "ok": Color("8BE36B"), "away": Color("FF8A6B")}.get(kind, Color.WHITE))
	_mark_to = 1.0


func unmark() -> void:
	_mark_to = 0.0


## How wide a piece stands on the ground.
func piece_width(id: String) -> float:
	return float(WIDTHS.get(id, 1.9))


## A thing comes down on the grass: it gives a little, dust puffs out; a new one brings stars.
func land(node: Node3D, id: String, fresh: bool) -> void:
	if not is_instance_valid(node):
		return
	var full: Vector3 = node.get_meta("full", Vector3.ONE)
	var down := create_tween()
	down.tween_property(node, "position:y", 0.0, 0.10).set_ease(Tween.EASE_IN)
	down.tween_property(node, "scale", full * Vector3(1.10, 0.86, 1.10), 0.08)
	down.tween_property(node, "scale", full, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	var wide := piece_width(id) * 0.42
	for k in 6:
		var a := TAU * float(k) / 6.0 + 0.3
		fx.call("puff", node.position * Vector3(1, 0, 1) + Vector3(cos(a) * wide, 0.10, sin(a) * wide * 0.8), Vector3(cos(a) * 0.9, 0.30, sin(a) * 0.7), 0.30, 0.8, Color(0.93, 0.88, 0.72, 0.55))
	if fresh:
		_burst(node.position * Vector3(1, 0, 1) + Vector3(0, minf(1.4, piece_height(id) * 0.6), 0.3), Color("FFD54A"), 14)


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

## What the last missions brought is shown: stars over it, and it does its thing.
func _welcome(ids: Array) -> void:
	for k in mini(ids.size(), 4):
		await get_tree().create_timer(1.1 if k == 0 else 1.5).timeout
		for entry: Array in _areas:
			if entry[0] == str(ids[k]):
				var at: Vector3 = _train.position + Vector3(0, 0.6, 0) if entry[0] == "m_station" and _train else entry[2]
				_burst(at + Vector3(0, 0.4, 0), Color("FFD54A"), 20)
				for i in 5:
					fx.call("puff", at + Vector3(-0.8 + 0.4 * float(i), -0.2, 0.3), Vector3(-0.4 + 0.2 * float(i), 0.5, 0.2), 0.4, 1.0, Color(1.0, 0.97, 0.86, 0.6))
				AudioManager.play_coin_sound()
				poke(str(ids[k]))


func clear_pieces() -> void:
	for child in pieces_root.get_children():
		child.queue_free()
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
	node.set_meta("full", node.scale)
	if pop:
		# It grows out of the ground: first low and wide, then tall, then itself.
		var full := node.scale
		node.scale = full * Vector3(0.35, 0.05, 0.35)
		var up := create_tween()
		up.tween_property(node, "scale", full * Vector3(0.86, 1.16, 0.86), 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(node, "scale", full, 0.50).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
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
		var board := _thing("letter_board", Vector3.ZERO, 1.0, 0.0, root)
		var label := Label3D.new()
		var letter: Dictionary = ListenManager.get_letter(VillagePieces.letter_id_of(id))
		label.text = str(letter.get("letter", ""))
		if UITheme.font_arabic:
			label.font = UITheme.font_arabic
		label.font_size = 150
		label.pixel_size = 0.0042
		label.modulate = Color("1E5128")
		label.outline_size = 0
		label.position = Vector3(0, 1.10, 0.075)
		board.add_child(label)
		return root
	match id:
		"hut":
			stage.call("add_village", "house_mud_a", Vector3.ZERO, 0.75, 0.0, root)
			_glow_window((PremiumMeshes.WINDOWS["house_mud_a"] as Vector3) * 0.75, root)
		"village_house":
			stage.call("add_village", "house_tin_b", Vector3.ZERO, 0.7, 0.0, root)
			_glow_window((PremiumMeshes.WINDOWS["house_tin_b"] as Vector3) * 0.7, root)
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
			root.add_child(Critter.new().setup("duck", ["idle", "eat", "flap", "idle"], 1.7, 0.6))
		"hen":
			root.add_child(Critter.new().setup("hen", ["eat", "idle", "eat", "flap"], 1.9, 0.6))
		"flower_bush":
			stage.call("add_nature", "bush_hibiscus", Vector3.ZERO, 0.75, 0.0, root)
			stage.call("add_nature", "bush_pink", Vector3(0.55, 0, 0.25), 0.5, 1.0, root)
		"flower_garden":
			_thing("flower_bed", Vector3.ZERO, 0.95, 0.0, root)
		"tea_bush":
			_thing("tea_row", Vector3.ZERO, 1.0, 0.0, root)
		"lotus_pond":
			var shore := MeshInstance3D.new()
			shore.mesh = NatureMeshes.patch_mesh(Vector2(3.4, 2.4), true)
			root.add_child(shore)
			var small_pond := stage.call("add_water", Vector3(0, 0.035, 0), Vector2(2.6, 1.6), true, Color("17667A"), Color("8CC0A0"), false) as Node3D
			small_pond.reparent(root, false)
			for one: Array in [["lotus", Vector3(0.35, 0.05, 0.12), 0.62], ["lotus", Vector3(-0.55, 0.05, -0.18), 0.48]]:
				var flower := MeshInstance3D.new()
				flower.mesh = PlaceStage.model(one[0], "res://assets/premium/fishing/")
				flower.material_override = PlaceStage.plain()
				flower.position = one[1]
				flower.scale = Vector3.ONE * float(one[2])
				root.add_child(flower)
			for k in 5:
				var a := 2.6 + 0.9 * float(k)
				stage.call("add_nature", ["reed", "rock_a", "fern", "rock_b", "grass_b"][k], Vector3(cos(a) * 1.55, 0.0, sin(a) * 1.05), [0.42, 0.3, 0.45, 0.3, 0.8][k], a, root)
		"swing":
			var swing := _make_swing()
			root.add_child(swing)
		"nagordola":
			stage.call("add_place", "wheel_stand", Vector3.ZERO, 0.25, 0.0, root)
			var wheel := stage.call("add_place", "wheel", Vector3(0, PlaceMeshes.WHEEL_HUB_Y * 0.25, 0), 0.25, 0.0, root) as Node3D
			if wheel:
				stage.call("spin", wheel, Vector3(0, 0, 1), 0.5)
		"lantern_post":
			_thing("lantern_post", Vector3(-0.27, 0, 0), 1.0, 0.0, root)
			var glass := _thing("lamp_glass", Vector3(0.27, 1.79, 0), 0.8, 0.0, root)
			glass.material_override = stage.call("plain", Color("FFD27A"), 0.6)
			_glows.append(glass)
		"firefly_jar":
			_thing("firefly_jar", Vector3.ZERO, 1.25, 0.0, root)
			var inside := _thing("lamp_glass", Vector3(0, 0.30, 0), 1.35, 0.0, root)
			inside.material_override = stage.call("plain", Color(0.85, 1.0, 0.6), 0.5)
			_glows.append(inside)
		"bird_house":
			_thing("bird_house", Vector3.ZERO, 1.0, 0.0, root)
			stage.call("add_doel", Vector3(0.02, 1.90, 0.44), 1.2, 0.4, root)
		"bunting":
			stage.call("add_place", "flags", Vector3.ZERO, 0.6, 0.0, root)
		"bamboo_bridge":
			(stage.call("add_village", "bridge_bamboo", Vector3.ZERO, 1.0, 0.0, root) as Node3D).scale = BRIDGE_SCALE
		"tubewell":
			_thing("tubewell", Vector3.ZERO, 1.0, 0.0, root)
		"pot":
			_thing("clay_pots", Vector3.ZERO, 0.85, 0.0, root)
		"fence":
			stage.call("add_village", "fence", Vector3.ZERO, 1.0, 0.0, root)
		"cow":
			root.add_child(Critter.new().setup("cow", ["eat", "eat", "idle", "look"], 0.95, 0.35))
		"tiger_cub":
			_thing("tiger_cub", Vector3.ZERO, 1.15, 0.0, root)
		"hero":
			var model := stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], 1.35) as Node3D
			if model:
				model.reparent(root, false)
		_:
			stage.call("add_bush", Vector3.ZERO, 0.6, Color("3E8E41"), root)
	return root


## A warm window for evening and night: a lit pane in front of the wall,
## a soft light that spills onto the ground, and a thread of chimney smoke.
func _glow_window(at: Vector3, parent: Node3D = null, yaw: float = 0.0) -> void:
	var window := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.62, 0.46)
	window.mesh = quad
	window.position = at
	window.rotation.y = yaw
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
	stage.call("add_village", "swing_frame", Vector3.ZERO, 1.0, 0.0, root)
	var seat := Node3D.new()
	seat.position = Vector3(0, 2.36, 0)
	root.add_child(seat)
	stage.call("add_village", "swing_seat", Vector3.ZERO, 1.0, 0.0, seat)
	_swings.append(seat)
	return root


# =============================================================================
# Birds, rain, time of day
# =============================================================================

func _critter(kind: String, clips: Array, at: Vector3, size: float = 1.0, yaw: float = 0.0) -> MultiMeshInstance3D:
	var one := Critter.new().setup(kind, clips, size)
	one.position = at
	one.rotation.y = yaw
	stage.world.add_child(one)
	return one


## Who lives here from the first day, and who comes with each step of the
## story. Low has about half of them. The middle stays free for the child's
## own pieces.
func _build_life() -> void:
	var low: bool = GraphicsSettings.get_level() == "low"
	var has := func(id: String) -> bool: return Rewards.has(id)
	life = Animals.new()
	life.name = "Life"
	stage.world.add_child(life)
	var folk: Array = [
		# At work in the rice, on the way to the mosque, at the old houses.
		["farmer", Vector3(-1.6, 0, -13.9), "stay", {"face": 40, "clips": ["harvest", "harvest", "harvest", "look"]}, true],
		["farmer", Vector3(0.6, 0, -14.2), "stay", {"face": -60, "clips": ["plant", "plant", "look"]}, false],
		["mother", Vector3(5.6, 0, -12.2), "stay", {"face": -20, "clips": ["fold", "fold", "look"]}, true],
		["elder", Vector3(-9.6, 0, -9.7), "stay", {"face": 30, "clips": ["sit_talk", "sit", "sit"]}, true],
		["imam", Vector3(-10.7, 0, -9.6), "stay", {"face": -10, "clips": ["talk", "salam", "look", "idle"]}, false],
		# Cattle at the edge of the grass.
		["cow", Vector3(14.2, 0, -7.4), "roam", {"size": 0.95, "round": 0.7, "hungry": 0.9, "clips": ["look"]}, true],
		["calf", Vector3(15.6, 0, -6.2), "roam", {"round": 0.6, "clips": ["look"]}, false],
		["goat", Vector3(-14.2, 0, -6.6), "roam", {"size": 1.2, "round": 0.8, "hungry": 0.9}, true],
		["kid", Vector3(-13.4, 0, -7.2), "roam", {"size": 1.2, "round": 0.7, "clips": ["jump", "eat"]}, false],
		["egret", Vector3(-3.4, 0, 0.0), "perch", {"size": 1.2, "spots": [Vector3(-3.4, 0, 0.0), Vector3(2.6, 0, -13.2), Vector3(-11.2, 0, 2.4)], "rest": [9.0, 18.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, true],
		# A family out for a walk along the lane.
		["visitor_man", Vector3(14.0, 0, -7.3), "route", {"path": [Vector3(15.0, 0, -7.3), Vector3(-2.0, 0, -7.3)], "walk": "hand", "back": "look", "pause": [6.0, 6.0], "tempo": 0.87}, true],
		["visitor_child", Vector3(14.0, 0, -7.92), "route", {"path": [Vector3(15.0, 0, -7.92), Vector3(-2.0, 0, -7.92)], "walk": "hand", "back": "look", "pause": [6.0, 6.0], "tempo": 1.63}, true],
		# Another one nearer, on the free grass; a farmer comes past the pond with his load.
		["mother", Vector3(2.4, 0, 3.0), "route", {"path": [Vector3(2.4, 0, 3.0), Vector3(7.8, 0, 2.7)], "walk": "hand", "back": "talk", "pause": [5.0, 5.0], "tempo": 0.82}, true],
		["student_girl", Vector3(2.4, 0, 3.62), "route", {"path": [Vector3(2.4, 0, 3.62), Vector3(7.8, 0, 3.32)], "walk": "hand", "back": "look", "pause": [5.0, 5.0], "tempo": 1.29}, true],
		["farmer", Vector3(-11.8, 0, 4.3), "route", {"path": [Vector3(-11.8, 0, 4.3), Vector3(-5.4, 0, 4.4)], "walk": "carry", "back": "look", "pause": [4.0, 8.0]}, true],
		# Children at play in front.
		["student_boy", Vector3(-4.4, 0, 5.0), "route", {"path": [Vector3(-4.6, 0, 5.0), Vector3(-1.0, 0, 4.7), Vector3(1.4, 0, 5.0)], "back": "wave", "pause": [2.0, 4.0], "tempo": 2.1}, false],
		["student_girl", Vector3(1.9, 0, 4.7), "stay", {"face": -80, "clips": ["wave", "look", "talk", "wave"]}, true],
	]
	if has.call("m_station"):
		folk.append(["station_master", Vector3(9.7, 0.14, 4.75), "stay", {"size": 0.75, "face": 20, "clips": ["signal", "look", "idle", "look"]}, true])
		folk.append(["visitor_woman", Vector3(11.4, 0.14, 4.8), "stay", {"size": 0.75, "face": -20, "clips": ["look", "idle", "talk"]}, false])
	if has.call("m_ghat"):
		folk.append(["visitor_woman", Vector3(-6.0, 0, -1.4), "stay", {"face": 160, "clips": ["look", "idle"]}, false])
	if has.call("m_fair"):
		folk.append(["fruit_seller", Vector3(9.4, 0, -8.7), "stay", {"face": -10, "clips": ["give", "talk", "look"]}, true])
		folk.append(["visitor_child", Vector3(8.0, 0, -8.6), "stay", {"face": 170, "clips": ["look", "wave"]}, false])
	if has.call("m2_maktab"):
		folk.append(["student_boy", Vector3(9.4, 0, 1.8), "stay", {"face": 60, "clips": ["read", "sit", "read"]}, false])
	for entry: Array in folk:
		entry[1].y += _hill((entry[1] as Vector3).z)
		if not low or entry[4]:
			StageLife.add(life, entry)
	if has.call("m_pond"):
		# Between the island, the boats and the ghat.
		StageLife.ducks(life, POND_CENTER + Vector3(1.1, 0, -0.75), 1.2, 0.38, 2 if low else 3, 1.4)
		life.call("add", "fish", POND_CENTER, "leap", {"size": 1.1, "high": 1.0, "every": [7.0, 15.0], "wait": 5.0, "splash": func(at: Vector3) -> void: _burst(at, Color(0.8, 0.95, 1.0), 5),
			"spots": [[POND_CENTER + Vector3(1.2, 0, -0.8), POND_CENTER + Vector3(2.3, 0, 0.1)], [POND_CENTER + Vector3(-1.0, 0, 1.0), POND_CENTER + Vector3(0.3, 0, 1.2)]]})
	if has.call("m_garden"):
		var flowers: Array = []
		for k in 22:
			flowers.append(Vector3(-2.0 + 0.55 * float(k % 8), 0.36, -5.6 + 0.5 * float(k / 8)))
		for k in 2 if low else 4:
			life.call("add", "butterfly", flowers[k * 5], "flit", {"size": 1.5, "flowers": flowers, "tint": [Color("FF9A1F"), Color("F2609A"), Color("4FB6F2"), Color("FFE03A")][k]})
	life.call("ready_up")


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
	stage.call("set_mood", "clear" if kind == "day" else kind)
	# Clear colours, as in the learning places.
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0012
	stage.sun.light_energy *= 0.80
	if kind == "evening":
		stage.sun.light_color = Color("FFD6A4")
		stage.env.ambient_light_color = Color(0.76, 0.70, 0.72)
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
	_swing_boost = maxf(0.0, _swing_boost - delta)
	for seat in _swings:
		if is_instance_valid(seat):
			seat.rotation.x = sin(t * 1.6) * (0.45 + 0.35 * minf(1.0, _swing_boost))
	_tick_story(delta)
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
		c[2] = move_toward(float(c[2]), 0.10, delta * 0.1)
		var f := 0.5 + 0.5 * sin(float(c[1]))
		var x := lerpf(-11.0, -3.2, f)
		var going := cos(float(c[1])) > 0.0
		var on_bridge := clampf(1.0 - absf(x - CANAL_X) / 1.7, 0.0, 1.0)
		node.position = Vector3(x, 0.45 * sin(on_bridge * PI * 0.5), -7.6)
		node.rotation.y = lerp_angle(node.rotation.y, PI * 0.5 if going else -PI * 0.5, 1.0 - exp(-4.0 * delta))
	# The little train runs along the front, back and forth.
	_mark_on = move_toward(_mark_on, _mark_to, delta * 5.0)
	_mark.visible = _mark_on > 0.01
	if _mark.visible:
		(_mark.material_override as ShaderMaterial).set_shader_parameter("on", _mark_on)
	if _train:
		_train_boost = maxf(0.0, _train_boost - delta)
		_train_x += _train_dir * delta * (0.9 + 1.6 * minf(1.0, _train_boost))
		if _train_x > 9.5 or _train_x < -9.5:
			_train_dir = -_train_dir
			_train_x = clampf(_train_x, -9.5, 9.5)
		_train.position = Vector3(_train_x, 0.0, RAIL_Z)
		_train.rotation.y = 0.0 if _train_dir > 0.0 else PI
		var way := delta * (0.9 + 1.6 * minf(1.0, _train_boost)) / TRAIN_SIZE
		for wheel: Array in _train_wheels:
			(wheel[0] as Node3D).rotation.z -= way / float(wheel[1])
		_smoke_wait -= delta
		if _smoke_wait <= 0.0:
			_smoke_wait = 0.24 if _train_boost > 0.0 else 0.5
			fx.call("puff", _train.position + Vector3(0.27 * _train_dir, 0.98, 0.0), Vector3(-0.35 * _train_dir, 0.75, 0.0), 0.26, 1.2, Color(1, 1, 1, 0.75))
	if _wheel:
		_wheel_boost = maxf(0.0, _wheel_boost - delta)
		_wheel.rotate_object_local(Vector3(0, 0, 1), delta * (0.4 + 1.6 * minf(1.0, _wheel_boost)))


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
