extends Node
## VillageWorld - "আমার গ্রাম" itself: one land with a river, roads, fields, a maktab and a mosque, in which the
## child walks about (inside a Stage3D).
##
##   VillageMap     what stands where
##   VillageChunks  the still scenery, built square by square round the child
##   VillageSpot    a thing the child has won (39 steps of the story), or the folk of a corner
##   VillageWalk    where one can walk and the way there
##   VillageHero    the child's hero, and Doel at its side
##
## What has not been won yet is simply not there: grass, flowers and trees. The child's own pieces
## (scripts/story/village_pieces.gd) stand on the meadow in the middle, at the places of the older saves.
## The time of day follows the clock (or the child's choice).

const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Critter = preload("res://scripts/world/critter.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const Map = preload("res://scripts/learning/village/village_map.gd")
const Walk = preload("res://scripts/learning/village/village_walk.gd")
const Chunks = preload("res://scripts/learning/village/village_chunks.gd")
const Spot = preload("res://scripts/learning/village/village_spot.gd")
const Hero = preload("res://scripts/learning/village/village_hero.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
## The bamboo bridge a child may put down: 3.5 m.
const BRIDGE_SCALE := Vector3(0.54, 0.44, 0.54)

## The 2D save space of my_village (x 0..1480, y 232..548) <-> the meadow.
const SAVE_W := Map.SAVE_W
const SAVE_TOP := Map.SAVE_TOP
const SAVE_BOTTOM := Map.SAVE_BOTTOM
const X_SPAN := Map.X_SPAN
const Z_FAR := Map.Z_FAR
const Z_NEAR := Map.Z_NEAR
const MILESTONES: Array = VillageStory.STORY
## Metres from the child within which a spot is alive, and within which its things are seen at all.
const ALIVE := {"low": [24.0, 42.0], "medium": [32.0, 58.0], "high": [38.0, 74.0]}
## How tall each piece is (for taps), in metres.
const HEIGHTS := {"hut": 2.6, "mango_tree": 4.5, "banana": 3.0, "coconut": 5.5, "palm_tree": 6.0, "jackfruit_tree": 4.5,
	"village_house": 3.0, "nagordola": 4.0, "swing": 2.4, "cow": 1.4, "boat": 1.0, "haystack": 2.2, "tubewell": 1.6,
	"lantern_post": 2.4, "bird_house": 2.4, "bunting": 2.6, "bamboo_bridge": 1.4, "hero": 1.6}

## How wide each piece stands on the ground (for the ring and the dust), in metres.
const WIDTHS := {"hut": 4.2, "village_house": 4.4, "mango_tree": 3.0, "jackfruit_tree": 2.8, "banana": 2.0, "coconut": 1.6, "palm_tree": 1.8, "haystack": 2.4, "boat": 3.0,
	"flower_garden": 2.7, "lotus_pond": 3.7, "bamboo_bridge": 3.8, "bunting": 4.0, "nagordola": 3.0, "swing": 3.0, "cow": 2.2, "fence": 2.8, "tea_bush": 2.4,
	"hen": 1.2, "duck": 1.2, "pot": 1.6, "hero": 1.3, "firefly_jar": 1.1, "lantern_post": 1.2, "bird_house": 1.2, "tiger_cub": 1.5, "tubewell": 1.9}

const ReadingRoom = preload("res://scripts/learning/stage/reading_room.gd")
signal woke(id: String)

var stage: Control
var fx: Node3D                    # stars, drops, rings, puffs (one draw each)
var walk: RefCounted
var chunks: Node3D
var hero: Node3D                  # VillageHero
var pieces_root: Node3D
var spots: Dictionary = {}        # id -> VillageSpot
var folk: Dictionary = {}         # corner -> VillageSpot
var _later: Array[String] = []    # won, but not built yet
var time_of_day: String = "day"
var t: float = 0.0
var won: int = 0
var _low: bool = false
var _mark: MeshInstance3D
var _mark_on: float = 0.0
var _mark_to: float = 0.0
var _clouds: Array[Node3D] = []
var _glows: Array[MeshInstance3D] = []
var _fireflies: MultiMeshInstance3D
var _swings: Array[Node3D] = []
var _rain: CPUParticles3D
var _lamp: OmniLight3D            # the one real light at night: it goes with the child
var library: Node3D                    # the reading room the child has built, when it has
var _trees: Array = []            # [place, model] of what drops something when it is touched
var _look: float = 0.0
var _water: MeshInstance3D
var _land: MeshInstance3D


func setup(target_stage: Control) -> void:
	stage = target_stage
	_low = GraphicsSettings.get_level() == "low"
	walk = Walk.new()
	_build_land()
	fx = PlaceStage.new()
	fx.name = "Effects"
	fx.set("stage", stage)
	fx.set("_low", _low)
	stage.world.add_child(fx)
	fx.call("add_effects")
	_build_mark()
	pieces_root = Node3D.new()
	pieces_root.name = "Pieces"
	stage.world.add_child(pieces_root)
	chunks = Chunks.new()
	chunks.name = "Chunks"
	stage.world.add_child(chunks)
	chunks.call("setup", stage)
	for id: String in Map.SPOTS:
		if Rewards.has(id):
			won += 1
	_build_still()
	_build_spots()
	hero = Hero.new()
	hero.name = "HeroWalks"
	stage.world.add_child(hero)
	hero.call("setup", self)
	_build_rain()
	_build_night()
	set_time(clock_time())
	chunks.call("follow", hero.position, 1.0, 40.0)
	_watch()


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
	stage.call("set_mood", "clear")
	var map := load(Map.DIR + "T_VillageMap.png") as Texture2D
	_land = _ground_part("village_land", NatureMeshes.ground_material(map, Map.BOX))
	_water = _ground_part("village_water", NatureMeshes.water_material(map, Map.BOX, stage.env.fog_light_color))
	# Woods and hills all round, where the land ends.
	var ring := func(kind: String, count: int, wide: float, deep: float, size: float, lift: float) -> void:
		for k in count:
			var a := TAU * float(k) / float(count) + 0.13 * float(k % 3)
			var at := Vector3(2.0 + cos(a) * wide, lift, -14.0 + sin(a) * deep)
			var node := stage.call("add_nature", kind, at, size * (0.9 + 0.25 * float(k % 3)), atan2(2.0 - at.x, -14.0 - at.z)) as Node3D
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.call("treeline", 44, 62.0, 56.0, 1.55, 0.2)
	ring.call("treeline", 34, 78.0, 70.0, 2.2, 2.4)
	if not _low:
		ring.call("blue_hill", 9, 128.0, 118.0, 1.0, -1.0)
	for k in 7:
		var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4], Vector3(-66.0 + 21.0 * float(k), 23.0 + 4.0 * float(k % 3), -86.0 - 5.0 * float(k % 2)), 4.6) as Node3D
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cloud.set_meta("speed", 0.5 + 0.2 * float(k % 3))
		_clouds.append(cloud)
	# The railway at the far end is there from the start; its station and its train are won.
	for k in 46:
		var rail := stage.call("add_village", "track", Vector3(-45.0 + 2.0 * float(k), 0.02, Map.RAIL_Z), 1.0) as Node3D
		rail.scale = Vector3(1.0, 0.55, 0.70)
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("join_still", self)


func _ground_part(kind: String, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = kind.capitalize()
	node.mesh = PlaceStage.model(kind, Map.DIR)
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)
	return node


## Trees, homes, stones, rice, grass and flowers. The more has been won, the more flowers there are.
func _build_still() -> void:
	var shadows: Array[Transform3D] = []
	for row: Array in Map.STILL:
		var at := Vector3(row[2], -0.25 if row[0] == "water" else 0.0, row[3])
		if row[1] == "nouka":
			at.y = -0.12
		chunks.call("add", "nature" if row[0] == "water" else row[0], row[1], at, row[4], row[5], row[6] == 0.0)
		if float(row[6]) > 0.0:
			walk.call("block_box", at, Vector2(row[6], row[6]) * (0.9 if float(row[6]) > 2.0 else 1.0), row[5])
			shadows.append(Transform3D(Basis.from_scale(Vector3(1, 1, 0.85) * (2.2 * float(row[6]) if float(row[6]) > 2.0 else 3.4 * float(row[4]))), at + Vector3(0.1, 0.025, -0.1)))
		if row[1] in ["mango", "coconut", "coconut_b", "banana", "jackfruit", "krishnachura", "taal", "tree_round"]:
			_trees.append([at, row[1]])
		if row[1] in ["house_mud_b", "house_mud_a", "house_tin_a", "house_tin_b"]:
			_glow_window(at + Basis(Vector3.UP, row[5]) * ((PremiumMeshes.WINDOWS[row[1]] as Vector3) * float(row[4])), null, row[5])
	for row: Array in Map.FENCES:
		chunks.call("add", "village", "fence", Vector3(row[0], 0, row[1]), 0.95, row[2])
		walk.call("block_box", Vector3(row[0], 0, row[1]), Vector2(1.2, 0.05), row[2])
	for field in Map.PADDY:
		for k in 12:
			var at := Vector3(field.x - 1.8 + 1.2 * float(k % 4), -0.05, field.y - 1.25 + 1.25 * float(k / 4))
			chunks.call("add", "nature", ["rice_a", "rice_b", "mustard"][int(field.z)] if k % 5 else "rice_a", at, 0.92 if field.z != 2.0 else 0.72, 0.0, k % 2 == 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	var kinds := ["grass_a", "grass_b", "flower_yellow", "grass_a", "flower_pink", "grass_b", "flower_red", "grass_a", "flower_purple"]
	var rich := 0.55 + 0.45 * float(won) / float(Map.SPOTS.size())
	for k in int((300.0 if _low else 760.0) * rich):
		var at := Vector3(rng.randf_range(-37.0, 47.0), -0.03, rng.randf_range(-48.0, 25.0))
		if walk.call("is_free", at) and walk.grid.get_point_weight_scale(walk.call("cell_of", at)) > 1.1 and not _on_meadow(at, -1.0):
			chunks.call("add", "nature", kinds[k % kinds.size()], at, rng.randf_range(0.9, 1.35), rng.randf() * TAU, true)
	for k in int((26.0 if _low else 60.0) * rich):
		var at := Vector3(rng.randf_range(-36.0, 46.0), -0.02, rng.randf_range(-47.0, 24.0))
		if walk.call("is_free", at) and walk.grid.get_point_weight_scale(walk.call("cell_of", at)) > 1.1 and not _on_meadow(at, 1.0) and not _near_spot(at, 5.0):
			chunks.call("add", "nature", ["bush", "bush_pink", "bush_hibiscus", "fern"][k % 4], at, rng.randf_range(0.7, 1.05), rng.randf() * TAU)
			walk.call("block_box", at, Vector2(0.45, 0.45))
	# Where something is still to come, wild flowers grow for now.
	for id: String in Map.SPOTS:
		if not Rewards.has(id) and id not in ["m_lamps", "m_bridge", "m_pond", "m_island", "m_ghat", "m2_boats", "m2_boatrace"]:
			var middle: Vector3 = Map.SPOTS[id][0]
			for k in (4 if _low else 8):
				var at := middle + Vector3(cos(float(k) * 2.4), 0, sin(float(k) * 2.4)) * (0.5 + 0.32 * float(k))
				if walk.call("is_free", at):
					chunks.call("add", "nature", ["flower_yellow", "grass_b", "flower_purple", "bush_pink", "flower_pink", "grass_b", "flower_red", "fern"][k], at, 1.25 if k != 3 else 0.8, float(k), true)
	if _low:
		# No sun shadows on Low: soft spots under what is large, all in one draw.
		var spots_node := MultiMeshInstance3D.new()
		spots_node.name = "Shadows"
		spots_node.multimesh = MultiMesh.new()
		spots_node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		spots_node.multimesh.mesh = NatureMeshes.shadow_mesh()
		spots_node.multimesh.instance_count = shadows.size()
		for k in shadows.size():
			spots_node.multimesh.set_instance_transform(k, shadows[k])
		stage.world.add_child(spots_node)


func _on_meadow(at: Vector3, more: float) -> bool:
	return absf(at.x) < X_SPAN * 0.5 + more and at.z > Z_FAR - more and at.z < Z_NEAR + more


func _near_spot(at: Vector3, far: float) -> bool:
	for id: String in Map.SPOTS:
		if (Map.SPOTS[id][0] as Vector3).distance_to(at) < far:
			return true
	return false


## What the child has won, each at its own place, and the people and animals of every corner.
func _build_spots() -> void:
	for id: String in Map.SPOTS:
		if Rewards.has(id):
			_stand_in_the_way(id)
			_later.append(id)
	_later.sort_custom(func(a: String, b: String) -> bool: return (Map.SPOTS[a][0] as Vector3).distance_to(Map.START) < (Map.SPOTS[b][0] as Vector3).distance_to(Map.START))
	for id in _later.duplicate():
		if (Map.SPOTS[id][0] as Vector3).distance_to(Map.START) < 21.0:
			spot(id)
	_build_library()
	for corner: String in Map.ALWAYS:
		var one: Node3D = Spot.place(stage, fx, "", [corner, Map.ALWAYS[corner][2]])
		one.call("rest")
		folk[corner] = one


## The reading room the child built in level 1.19, small, with its own carpet, curtains and lamp.
func _build_library() -> void:
	if not ReadingRoom.is_built():
		return
	library = ReadingRoom.house(stage, stage.world)
	library.position = Map.LIBRARY[0]
	library.rotation.y = Map.LIBRARY[1]
	library.scale = Vector3.ONE * float(Map.LIBRARY[2])
	walk.call("block_box", Map.LIBRARY[0], Vector2(5.6, 2.8) * float(Map.LIBRARY[2]), Map.LIBRARY[1])


## The thing itself (null: not won). Those far off are built one by one in the first moments, or when asked for.
func spot(id: String) -> Node3D:
	if _later.has(id):
		_later.erase(id)
		var made: Node3D = Spot.place(stage, fx, id)
		made.call("rest")
		made.call("set_dark", time_of_day in ["evening", "night"])
		spots[id] = made
		if id == "m_playground" and not (SaveManager.get_setting("my_kite", []) as Array).is_empty():
			_fly_my_kite(made)
	return spots.get(id)


## The kite the child made for itself (level 1.12) stands over the playground that came with it.
func _fly_my_kite(over: Node3D) -> void:
	var at := Vector3(1.0, 3.3, 0.4)
	var kite := Kite.mine(over, 0.95)
	kite.position = at
	kite.rotation = Vector3(-0.15, 0.2, 0.12)
	Kite.draw_string(Kite.string(over), Vector3(2.3, 0.3, 1.6), at + Vector3(0.0, -0.1, 0.0), at + Vector3(0.0, 0.0, 9.0), 0.4)


func has_won(id: String) -> bool:
	return spots.has(id) or _later.has(id)


func _stand_in_the_way(id: String) -> void:
	var turn := Basis(Vector3.UP, Map.SPOTS[id][1])
	var size: float = Map.SPOTS[id][2]
	for box: Array in Map.SOLID.get(id, []):
		walk.call("block_box", (Map.SPOTS[id][0] as Vector3) + turn * Vector3(box[0], 0, box[1]) * size, Vector2(box[2], box[3]) * size, Map.SPOTS[id][1])
	if id == "m_bridge":
		walk.call("open_bridge")
	if id == "m_lamps":
		for lamp in Map.LAMPS:
			walk.call("block_box", lamp, Vector2(0.1, 0.1))


## A thing of the village kit.
func _thing(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0, parent: Node3D = null) -> MeshInstance3D:
	return stage.call("add_village", kind, at, size, turn, parent) as MeshInstance3D


# =============================================================================
# Near and far
# =============================================================================

## Whoever is far away sleeps; the squares of scenery follow the child.
func _watch() -> void:
	var eye: Vector3 = hero.position
	var camera: Camera3D = stage.camera
	var ahead := -camera.global_basis.z
	ahead = Vector3(ahead.x, 0.0, ahead.z).normalized()
	var far: Array = ALIVE.get(GraphicsSettings.get_level(), ALIVE["high"])
	for one: Node3D in spots.values() + folk.values():
		if one.what == "m_lamps":
			continue
		var from: Vector3 = (one.call("centre") as Vector3) - camera.position
		from.y = 0.0
		var away: float = (one.call("centre") as Vector3).distance_to(eye) - (2.0 if one.awake else 0.0)
		# What lies behind the view need not be there (a large thing may still reach into it).
		var behind := from.dot(ahead) < -4.0 or from.length() > 14.0 and from.normalized().dot(ahead) < 0.42
		one.call("rest_deep", 2 if behind or away > float(far[1]) else (1 if away > float(far[0]) else 0))


## How many spots are awake (for the tests).
func awake() -> int:
	return (spots.values() + folk.values()).filter(func(one: Node3D) -> bool: return one.awake).size()


# =============================================================================
# Touch
# =============================================================================

## What the finger met: {"kind": "spot|creature|tree|water|doel|hero|ground", "id", "at", ...}.
## `finger` is on the stage's own board, `unit` how large a metre one metre away is there.
func touched(finger: Vector2) -> Dictionary:
	var camera: Camera3D = stage.camera
	var near := {"d": 1.0, "what": {}}   # (a dictionary: a lambda cannot change plain variables outside it)
	var try := func(at: Vector3, wide: float, found: Dictionary) -> void:
		if camera.is_position_behind(at):
			return
		var middle: Vector2 = stage.call("project", at)
		var reach := maxf(42.0, middle.distance_to(stage.call("project", at + camera.global_basis.x * wide)))
		var d := middle.distance_to(finger) / reach
		if d < near["d"]:
			near["d"] = d
			near["what"] = found
			found["at"] = at
	if hero.doel and is_instance_valid(hero.doel):
		try.call(hero.doel.global_position + Vector3(0, 0.3, 0), 0.5, {"kind": "doel"})
	try.call(hero.position + Vector3(0, 0.8, 0), 0.5, {"kind": "hero"})
	for one: Node3D in spots.values() + folk.values():
		if not one.awake:
			continue
		for creature: Dictionary in one.life.list:
			if float(creature.get("grown", 1.0)) > 0.5 and creature["kind"] != "boat" and creature["kind"] != "butterfly" and creature["kind"] != "fish":
				var person: bool = one.life.PEOPLE.has(creature["kind"])
				try.call(one.transform * ((creature["pos"] as Vector3) + Vector3(0, 0.8 if person else 0.4, 0)), 0.6 if person else 0.7, {"kind": "creature", "spot": one, "one": creature})
	if not (near["what"] as Dictionary).is_empty() and near["d"] < 0.75:
		return near["what"]
	for id: String in spots:
		var one: Node3D = spots[id]
		if one.awake and id != "m_lamps":
			try.call((one.call("centre") as Vector3) + Vector3(0, 1.3 if id != "m_festival" else 2.6, 0), 2.7 if id != "m_bridge" else 1.6, {"kind": "spot", "id": id})
	if library:
		try.call((Map.LIBRARY[0] as Vector3) + Vector3(0, 1.0, 0), 2.2, {"kind": "library"})
	for tree: Array in _trees:
		if (tree[0] as Vector3).distance_to(hero.position) < 30.0:
			try.call((tree[0] as Vector3) + Vector3(0, 3.2, 0), 1.9, {"kind": "tree", "id": tree[1], "foot": tree[0]})
	if not (near["what"] as Dictionary).is_empty():
		return near["what"]
	var ground: Vector3 = stage.call("ground_point", finger)
	if ground.distance_to(hero.position) > 70.0:
		return {}
	return {"kind": "ground" if walk.call("is_land", ground) else "water", "at": ground}


## It answers. Gives back where the hero may go to look at it (INF: nowhere).
func answer(found: Dictionary) -> Vector3:
	var at: Vector3 = found.get("at", Vector3.INF)
	match str(found.get("kind", "")):
		"doel":
			hero.call("doel_plays")
			return Vector3.INF
		"hero":
			hero.call("wave")
			return Vector3.INF
		"creature":
			var spot: Node3D = found["spot"]
			var one: Dictionary = found["one"]
			if one["do"] == "swim" or one["do"] == "follow":
				spot.call("_ducks_go")
			else:
				spot.call("greet", one)
				if spot == spots.get("m_station"):   # (the station master waves his flag: the train comes)
					poke("m_station")
				if one["do"] == "stay":
					var way := hero.position - at
					one["yaw"] = atan2(way.x, way.z) - spot.rotation.y
			_burst(at + Vector3(0, 0.7, 0), Color("FFE27A"), 6)
		"spot":
			poke(found["id"])
			at = Map.SPOTS[found["id"]][0]
		"library":
			fx.call("sparkle", at + Vector3(0, 0.8, 1.0), 16)
			at = Map.LIBRARY[0]
		"tree":
			_shake_tree(found["foot"], found["id"])
			at = found["foot"]
		"water":
			_splash_at(at)
			return Vector3.INF
	return at


## Something the child has won does its thing.
func poke(id: String) -> void:
	if has_won(id):
		spot(id).call("poke")


const FRUIT := {"mango": "fruit_mango", "jackfruit": "fruit_jackfruit", "banana": "fruit_lichi", "coconut": "fruit_jackfruit", "coconut_b": "fruit_jackfruit", "taal": "fruit_jackfruit"}


## Leaves come down, and from a fruit tree a fruit.
func _shake_tree(foot: Vector3, kind: String) -> void:
	var colour := Color("E8452E") if kind == "krishnachura" else Color("6DB33F")
	var side := (hero.position - foot).normalized() * 1.1
	for k in 12:
		fx.call("_drop", foot + Vector3(randf_range(-1.6, 1.6), randf_range(2.6, 3.8), randf_range(-1.2, 1.2)), Vector3(randf_range(-0.5, 0.5), randf_range(0.2, 1.0), randf_range(-0.4, 0.4)), 1.5, randf_range(0.07, 0.13), colour.lightened(randf() * 0.25))
	if not FRUIT.has(kind):
		return
	var fruit := _thing(FRUIT[kind], foot + Vector3(side.x, 2.9, side.z), 1.5 if kind != "coconut" else 0.9)
	fruit.set_meta("moves", true)
	var fall := fruit.create_tween()
	fall.tween_property(fruit, "position:y", 0.12, 0.65).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.tween_interval(6.0)
	fall.tween_property(fruit, "scale", Vector3.ONE * 0.01, 0.3)
	fall.tween_callback(fruit.queue_free)


## Rings, drops, and a fish that leaps where the finger was.
func _splash_at(at: Vector3) -> void:
	fx.set("surface", -0.24)
	fx.call("splash", Vector3(at.x, -0.24, at.z), 0.8)
	AudioManager.play_sfx(Spot.SPLASH, 0.12)
	if _low and get_tree().get_nodes_in_group("village_fish").size() > 0:
		return
	var fish := Critter.new().setup("fish", ["leap"], 1.5)
	fish.add_to_group("village_fish")
	fish.position = Vector3(at.x - 0.7, -0.5, at.z)
	fish.rotation.y = PI * 0.5
	stage.world.add_child(fish)
	var leap := fish.create_tween()
	leap.tween_method(func(f: float) -> void:
		fish.position = Vector3(at.x - 0.7 + 1.4 * f, -0.5 + 1.25 * sin(PI * f), at.z)
		fish.rotation.x = lerpf(-0.9, 0.9, f), 0.0, 1.0, 0.75)
	leap.tween_callback(func() -> void: fx.call("splash", Vector3(at.x + 0.7, -0.24, at.z), 0.5))
	leap.tween_callback(fish.queue_free)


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
	var steps := VillageStory.story_of(world)
	for entry: Array in steps:
		if not Rewards.has(str(entry[0])) and int(entry[1]) > done:
			return [str(entry[2]), maxi(1, int(entry[1]) - done)]
	if world == "letters":
		for entry: Array in steps:
			if not Rewards.has(str(entry[0])):
				return [str(entry[2]), 1]
	return []


# =============================================================================
# Pieces
# =============================================================================

func clear_pieces() -> void:
	for child in pieces_root.get_children():
		child.queue_free()
	for i in range(_swings.size() - 1, -1, -1):
		if not is_instance_valid(_swings[i]) or pieces_root.is_ancestor_of(_swings[i]):
			_swings.remove_at(i)


func add_piece(id: String, x: float, y: float, pop: bool = false) -> Node3D:
	var node := build_piece(id)
	node.set_meta("id", id)
	node.position = to_world(x, y)
	node.rotation.y = 0.3 * sin(x * 0.7 + y)
	pieces_root.add_child(node)
	node.set_meta("full", node.scale)
	if pop:
		# It grows out of the ground: first low and wide, then tall, then itself.
		var full := node.scale
		node.scale = full * Vector3(0.35, 0.05, 0.35)
		var up := create_tween()
		up.tween_property(node, "scale", full * Vector3(0.86, 1.16, 0.86), 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(node, "scale", full, 0.50).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	return node


## Nobody walks through what the child has put down.
func block_pieces(pieces: Array) -> void:
	var things: Array = []
	for one: Array in pieces:
		if str(one[0]) not in ["hero", "bunting", "flower_bush", "lotus_pond", "bamboo_bridge", "swing"]:
			things.append([to_world(float(one[1]), float(one[2])), clampf(piece_width(str(one[0])) * 0.30, 0.25, 1.3)])
	walk.call("set_own", things)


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
		"pot":                         # (the jar the child has made itself, once there is one)
			if OwnThings.pot().has("glaze"):
				root.add_child(OwnThings.pot_node(1.15))
			else:
				_thing("clay_pots", Vector3.ZERO, 0.85, 0.0, root)
		"fence":
			stage.call("add_village", "fence", Vector3.ZERO, 1.0, 0.0, root)
		"cow":
			root.add_child(Critter.new().setup("cow", ["eat", "eat", "idle", "look"], 0.95, 0.35))
		"tiger_cub":
			_thing("tiger_cub", Vector3.ZERO, 1.15, 0.0, root)
		"hero":
			var model := stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], 1.2) as Node3D
			if model:
				model.reparent(root, false)
		_:
			stage.call("add_bush", Vector3.ZERO, 0.6, Color("3E8E41"), root)
	return root


## A warm window for evening and night: a lit pane in front of the wall.
func _glow_window(at: Vector3, parent: Node3D = null, yaw: float = 0.0) -> void:
	var window := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.62, 0.46)
	window.mesh = quad
	window.position = at
	window.rotation.y = yaw
	window.material_override = stage.call("plain", Color("FFD27A"), 0.0)
	window.visible = false
	window.visibility_range_end = 60.0
	(parent if parent != null else stage.world).add_child(window)
	window.set_meta("window", true)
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
# Time of day
# =============================================================================

func _build_rain() -> void:
	_rain = CPUParticles3D.new()
	_rain.amount = 260
	_rain.lifetime = 0.9
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(13, 0.5, 11)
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


## Fireflies (one draw) and the one light that goes with the child.
func _build_night() -> void:
	_fireflies = MultiMeshInstance3D.new()
	_fireflies.multimesh = MultiMesh.new()
	_fireflies.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_fireflies.multimesh.mesh = PlaceStage.model("drop", "res://assets/premium/fishing/")
	_fireflies.multimesh.instance_count = 14 if _low else 34
	_fireflies.material_override = stage.call("plain", Color(0.85, 1.0, 0.45), 3.0)
	_fireflies.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_fireflies.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 8, 40))
	_fireflies.visible = false
	stage.world.add_child(_fireflies)
	_lamp = OmniLight3D.new()
	_lamp.light_color = Color("FFC98A")
	_lamp.light_energy = 1.5
	_lamp.light_specular = 0.0
	_lamp.omni_range = 9.0
	_lamp.visible = false
	stage.world.add_child(_lamp)


## "morning", "day", "evening", "night", "cloudy" or "rain".
func set_time(kind: String) -> void:
	if _own_sky:
		_own_sky.queue_free()
		_own_sky = null
	if kind == "own_night":                # a night with the sky the child has painted in the town of books (2.14)
		set_time("night")
		if OwnThings.has_sky():
			_own_sky = MeshInstance3D.new()
			var sheet := QuadMesh.new()
			sheet.size = Vector2(150.0, 62.4)
			_own_sky.mesh = sheet
			var look := StandardMaterial3D.new()
			look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			look.disable_fog = true
			look.albedo_texture = OwnThings.sky(self, Vector2i(1024, 426), Vector2i(1024, 426))
			_own_sky.material_override = look
			_own_sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			stage.world.add_child(_own_sky)
		return
	time_of_day = kind
	stage.call("set_mood", {"day": "clear", "cloudy": "rain"}.get(kind, kind))
	# Clear colours, as in the learning places.
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0012
	stage.sun.light_energy *= 0.88 if _low else 0.70
	stage.sun.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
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
	for one: Node3D in spots.values():
		one.call("set_dark", dark)
	_fireflies.visible = dark
	_rain.emitting = kind == "rain"
	if kind == "night":
		# A clear moonlit night: dark enough to feel like night, bright
		# enough for small eyes to see the village.
		stage.sun.light_energy = 0.50
		stage.sun.light_color = Color("B8C8FF")
		stage.env.ambient_light_color = Color(0.36, 0.42, 0.64)
	_lamp.visible = kind == "night"
	if _water:
		(_water.material_override as ShaderMaterial).set_shader_parameter("sky", stage.env.fog_light_color)


var _own_sky: MeshInstance3D


func _process(delta: float) -> void:
	if _own_sky:                           # (far behind everything, wherever the eye goes)
		var eye: Camera3D = stage.camera
		var ahead := -eye.global_basis.z
		ahead.y = 0.0
		_own_sky.global_position = eye.global_position + ahead.normalized() * 92.0 + Vector3(0.0, 16.0, 0.0)
		_own_sky.global_basis = Basis.looking_at(ahead.normalized())
	t += delta
	for i in range(_glows.size() - 1, -1, -1):
		if not is_instance_valid(_glows[i]):
			_glows.remove_at(i)
	for cloud in _clouds:
		cloud.position.x += float(cloud.get_meta("speed", 0.5)) * delta
		if cloud.position.x > 90.0:
			cloud.position.x = -90.0
	for seat in _swings:
		if is_instance_valid(seat):
			seat.rotation.x = sin(t * 1.6) * 0.45
	_mark_on = move_toward(_mark_on, _mark_to, delta * 5.0)
	_mark.visible = _mark_on > 0.01
	if _mark.visible:
		(_mark.material_override as ShaderMaterial).set_shader_parameter("on", _mark_on)
	var eye: Vector3 = hero.position
	chunks.call("follow", eye, delta, 3.0 if _low else 5.0)
	if not _later.is_empty():
		spot(_later[0])
		_look = 0.0
	_look -= delta
	if _look <= 0.0:
		_look = 0.5
		_watch()
	_rain.position = eye + Vector3(0.0, 9.0, -4.0)
	_lamp.position = eye + Vector3(-0.6, 2.8, 1.4)
	if _fireflies.visible:
		for k in _fireflies.multimesh.instance_count:
			var s := float(k) * 1.37
			var at := eye + Vector3(sin(t * 0.3 + s) * 8.0 + cos(s * 3.0) * 4.0, 0.9 + 0.6 * sin(t * 0.9 + s * 2.0), -4.0 + cos(t * 0.25 + s) * 8.0)
			_fireflies.multimesh.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3.ONE * 0.05 * (0.6 + 0.4 * sin(t * 4.0 + s * 5.0))), at))
