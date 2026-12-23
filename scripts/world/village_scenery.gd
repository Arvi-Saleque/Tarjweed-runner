extends RefCounted
## VillageScenery - Bangladesh village life beside the road (nature theme).
##
## Adds, per chunk:
## - beside rice fields: a row of taal palms on the far ridge now and then,
##   coconut palms behind the field, sometimes a palm on the ridge between
##   plots, and sometimes a homestead (bari) behind the field;
## - on the grove sides (no field): a homestead, or palms and banana plants;
## - where a river crosses the road: the river carries on into the fields on
##   both sides, with coconut palms on the banks and country boats (nouka).
##
## A homestead is a swept clay yard with one or two tin-roof houses, a straw
## stack, banana plants, palms, sometimes a bamboo clump behind it and
## (Medium/High) a cow.
##
## Behind everything stands a line of Bangladeshi trees (mango, jackfruit,
## bamboo, taal and coconut), sometimes a red krishnachura near the road, white
## egrets in the rice and, on grove sides, sometimes a pond with water lilies
## (shapla) and a brick ghat. These replace the generic round trees and rocks
## of the old nature decorations.
##
## In the Sundarbans stretch (SundarbansZone) the props come from Sundarbans
## instead: mud banks, a creek and the mangrove forest.
##
## Cost is kept low for phones: every prop is one shared mesh with one shared
## material (VillageMeshes), all copies of a prop in a chunk are one MultiMesh
## draw, nothing here casts shadows on phones, and Low places fewer props, no
## cows and draws them only up to a shorter distance.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const SundarbansScript = preload("res://scripts/world/sundarbans.gd")
const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const WaterPlaces = preload("res://scripts/world/water_places.gd")
const WaterMeshes = preload("res://scripts/world/water_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const BenchmarkScenery = preload("res://scripts/world/benchmark_scenery.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const DecorationSpawnerScript = preload("res://scripts/world/decoration_spawner.gd")

const RIVER_META: String = "village_river_zs"
const RIVER_DEPTH: float = 4.0            # same as ObstacleSpawner.RIVER_DEPTH
const ROAD_WATER_HALF_WIDTH: float = 5.0  # the river over the road is 10 m wide
const WATER_Y: float = 0.11
const BANK_COLOR: Color = Color(0.30, 0.25, 0.17)
const PLAIN_WATER_COLOR: Color = Color(0.30, 0.50, 0.46)
const RIVER_BED_COLOR: Color = Color(0.04, 0.12, 0.11)

const POND_WATER_Y: float = 0.035
const TREE_LINE_X_MAX: float = 33.0

## Tree kinds for the tree line, with how often each is picked and how wide
## its crown is (radius in metres, used to keep trees from overlapping houses,
## ponds and each other).
const TREE_WEIGHTS: Dictionary = {
	"mango": 3.0,
	"jackfruit": 2.0,
	"bamboo": 2.0,
	"taal": 1.0,
	"coconut": 1.0,
}
const TREE_RADIUS: Dictionary = {
	"mango": 3.0,
	"jackfruit": 2.4,
	"bamboo": 2.4,
	"taal": 1.6,
	"coconut": 1.6,
	"krishnachura": 3.4,
}
## Big trees use tree_range instead of range, so the horizon keeps its trees.
const TREE_KINDS: Array[String] = ["mango", "jackfruit", "bamboo", "taal", "krishnachura", "sundari", "keora"]
## Props flat on the ground or water, which never cast shadows.
const NO_SHADOW_KINDS: Array[String] = ["yard", "pond", "shapla", "egret", "roots", "crocodile"]

const COW_PATH: String = "res://assets/Environment/animals/Cow/Cow.fbx"
const COW_HEIGHT: float = 1.35

## range: props are hidden beyond this distance (0 = no limit).
## Vector2i values are (min, max) counts.
const PROFILES: Dictionary = {
	"low": {
		"range": 65.0,
		"shadows": false,
		"taal_every": 4,
		"taal_count": 2,
		"field_palms": Vector2i(0, 1),
		"ridge_palm_chance": 0.0,
		"field_homestead_chance": 0.10,
		"grove_homestead_chance": 0.30,
		"grove_palms": Vector2i(0, 1),
		"grove_bananas": Vector2i(0, 0),
		"second_house_chance": 0.0,
		"homestead_bananas": Vector2i(0, 1),
		"homestead_palms": 1,
		"cow": false,
		"cow_animated": false,
		"river_extent": 16.0,
		"river_shader": false,
		"bank_palms": Vector2i(0, 1),
		"boats": 1,
		"boat_bob": false,
		"tree_line": Vector2i(2, 3),
		"tree_range": 80.0,
		"krishnachura_chance": 0.12,
		"pond_chance": 0.25,
		"shapla": Vector2i(1, 2),
		"egrets": Vector2i(0, 1),
		"homestead_bamboo_chance": 0.0,
	},
	"medium": {
		"range": 90.0,
		"shadows": false,
		"taal_every": 3,
		"taal_count": 3,
		"field_palms": Vector2i(1, 2),
		"ridge_palm_chance": 0.2,
		"field_homestead_chance": 0.22,
		"grove_homestead_chance": 0.5,
		"grove_palms": Vector2i(1, 2),
		"grove_bananas": Vector2i(0, 1),
		"second_house_chance": 0.5,
		"homestead_bananas": Vector2i(1, 2),
		"homestead_palms": 2,
		"cow": true,
		"cow_animated": false,
		"river_extent": 22.0,
		"river_shader": true,
		"bank_palms": Vector2i(1, 2),
		"boats": 1,
		"boat_bob": true,
		"tree_line": Vector2i(3, 5),
		"tree_range": 0.0,
		"krishnachura_chance": 0.22,
		"pond_chance": 0.4,
		"shapla": Vector2i(2, 4),
		"egrets": Vector2i(1, 2),
		"homestead_bamboo_chance": 0.5,
	},
	"high": {
		"range": 0.0,
		"shadows": true,
		"taal_every": 2,
		"taal_count": 4,
		"field_palms": Vector2i(1, 3),
		"ridge_palm_chance": 0.3,
		"field_homestead_chance": 0.3,
		"grove_homestead_chance": 0.65,
		"grove_palms": Vector2i(1, 3),
		"grove_bananas": Vector2i(1, 2),
		"second_house_chance": 0.65,
		"homestead_bananas": Vector2i(2, 3),
		"homestead_palms": 2,
		"cow": true,
		"cow_animated": true,
		"river_extent": 30.0,
		"river_shader": true,
		"bank_palms": Vector2i(1, 3),
		"boats": 2,
		"boat_bob": true,
		"tree_line": Vector2i(5, 7),
		"tree_range": 0.0,
		"krishnachura_chance": 0.3,
		"pond_chance": 0.45,
		"shapla": Vector2i(3, 5),
		"egrets": Vector2i(1, 3),
		"homestead_bamboo_chance": 0.7,
	},
}

static var _plain_water_material: StandardMaterial3D = null
static var _river_bed_material: StandardMaterial3D = null
static var _bank_material: StandardMaterial3D = null
static var _plane_meshes: Dictionary = {}
static var _bank_meshes: Dictionary = {}
static var _animal_scenes: Dictionary = {}
static var _animal_failed: Dictionary = {}
static var _animal_fits: Dictionary = {}


# =============================================================================
# PUBLIC
# =============================================================================

## Notes where rivers cross this chunk. Call after obstacles are spawned and
## before the rice fields, so river chunks get no field.
static func mark_rivers(chunk: Node3D) -> void:
	var river_zs: Array[float] = []
	if GameManager.is_nature_theme():
		for child in chunk.get_children():
			if child is Node3D and child.is_in_group("river_crossings"):
				river_zs.append((child as Node3D).position.z)
	chunk.set_meta(RIVER_META, river_zs)


static func has_river(chunk: Node3D) -> bool:
	return not get_river_zs(chunk).is_empty()


static func get_river_zs(chunk: Node3D) -> Array:
	if chunk == null or not chunk.has_meta(RIVER_META):
		return []
	return chunk.get_meta(RIVER_META) as Array


## Adds the village props. Call after the decorations, so props can clear the
## grass, rocks and trees that would stand inside them.
static func spawn_for_chunk(chunk: Node3D, chunk_length: float) -> void:
	if not GameManager.is_nature_theme():
		return

	var level: String = GraphicsSettings.get_level()
	var profile: Dictionary = PROFILES.get(level, PROFILES["medium"])
	var chunk_index: int = int(chunk.get("chunk_index"))

	var root := Node3D.new()
	root.name = "Village"
	chunk.add_child(root)

	# occupied: spots taken by houses, ponds, rivers and trees, so the trees
	# planned later don't stand inside them.
	# boats and animals are filled by the Sundarbans planner.
	var plan: Dictionary = {"items": {}, "clear": [], "occupied": [], "boats": [], "animals": []}
	var river_zs: Array = get_river_zs(chunk)
	var place: String = ScenePlace.current_place()
	if SundarbansZone.is_zone(chunk_index):
		# A river over the road runs on into the creek beside it.
		for river_z in river_zs:
			_add_river_extension(chunk, root, float(river_z), profile, SundarbansScript.RIVER_EXTENT)
		SundarbansScript.plan_chunk(plan, root, chunk_index, chunk_length, level, river_zs, float(profile["range"]))
	elif place == ScenePlace.PLACE_GUAVA:
		var gate_zs: Array = []
		for child in chunk.get_children():
			if child is Node3D and child.is_in_group("listen_gate_rows"):
				gate_zs.append((child as Node3D).position.z)
		WaterPlaces.plan_guava(plan, root, chunk_index, chunk_length, level, gate_zs)
	elif place == ScenePlace.PLACE_HAOR:
		WaterPlaces.plan_haor(plan, root, chunk_index, chunk_length, level)
		BenchmarkScenery.plan_haor(plan, root, chunk_index, chunk_length, level)
	elif place == ScenePlace.PLACE_GHAT:
		# River on one side, a village grove (or a tea stall) on the other.
		PlaceScenery.plan_ghat(plan, root, chunk_index, chunk_length, level)
		var grove_side: float = -PlaceScenery.RIVER_SIDE
		if not PlaceScenery.plan_ghat_stall(plan, chunk_index, chunk_length):
			_plan_grove_side(plan, root, grove_side, chunk_length, profile)
		_plan_krishnachura(plan, grove_side, 9.5, 12.0, chunk_length, profile)
		_plan_tree_line(plan, grove_side, 11.0, chunk_length, profile)
	elif place == ScenePlace.PLACE_TEA:
		PlaceScenery.plan_tea(plan, root, chunk_index, chunk_length, level)
	elif place == ScenePlace.PLACE_BEACH:
		PlaceScenery.plan_beach(plan, root, chunk_index, chunk_length, level)
		if AdventureMode.paved_road() and posmod(chunk_index, 2) == 0:
			# Marine Drive: green hills rise behind the road on the land side.
			PlaceScenery._add(plan, "forest_hill", Vector3(-PlaceScenery.SEA_SIDE * randf_range(40.0, 48.0), -1.5, -chunk_length * 0.5), randf() * TAU, randf_range(0.9, 1.2))
		if AdventureMode.paved_road():
			BenchmarkScenery.plan_marine_drive(plan, chunk_index, chunk_length, level)
	elif place == ScenePlace.PLACE_FAIR:
		PlaceScenery.plan_fair(plan, root, chunk_index, chunk_length, level, float(profile["range"]))
		for side: float in [-1.0, 1.0]:
			_plan_tree_line(plan, side, PlaceScenery.fair_tree_line_x(), chunk_length, profile)
	elif not river_zs.is_empty():
		for river_z in river_zs:
			_add_river_extension(chunk, root, float(river_z), profile)
			for side: float in [-1.0, 1.0]:
				_plan_riverbank(plan, side, float(river_z), chunk_length, profile)
			_spawn_boats(root, float(river_z), profile)
		for side: float in [-1.0, 1.0]:
			_plan_tree_line(plan, side, 9.0, chunk_length, profile)
	else:
		for side: float in [-1.0, 1.0]:
			if PaddyFieldScript.has_field_for(chunk, side):
				_plan_field_side(plan, root, side, chunk_index, chunk_length, profile)
				_plan_egrets(plan, side, chunk_length, profile)
				_plan_krishnachura(plan, side, PaddyFieldScript.FIELD_X_MAX + 2.6, PaddyFieldScript.FIELD_X_MAX + 4.5, chunk_length, profile)
				_plan_tree_line(plan, side, PaddyFieldScript.FIELD_X_MAX + 2.2, chunk_length, profile)
			else:
				_plan_grove_side(plan, root, side, chunk_length, profile)
				_plan_krishnachura(plan, side, 9.5, 12.0, chunk_length, profile)
				_plan_tree_line(plan, side, 11.0, chunk_length, profile)

	if chunk_index == 2 and (PlaceScenery.SIGN_TEXTS.has(place) or AdventureMode.sign_text() != ""):
		PlaceScenery.add_sign(root, place, float(profile["range"]))

	_plan_verge(plan, "sundarbans" if SundarbansZone.is_zone(chunk_index) else place, chunk, chunk_index, chunk_length, level)
	_build_instances(root, plan, profile)
	for boat_info: Array in plan["boats"]:
		_add_boat(root, boat_info[0], float(boat_info[1]), profile)
	for animal: Array in plan["animals"]:
		if bool(profile["cow"]):
			_spawn_animal(root, String(animal[0]), float(animal[1]), animal[2], float(animal[3]), profile)
	_clear_decorations(chunk, plan["clear"])
	DecorationSpawnerScript.hand_over(chunk)


# =============================================================================
# PLANNING
# =============================================================================

static func _plan_field_side(plan: Dictionary, root: Node3D, side: float, chunk_index: int, chunk_length: float, profile: Dictionary) -> void:
	var field_back: float = PaddyFieldScript.FIELD_X_MAX

	# A row of taal palms standing on the far ridge of the field.
	var taal_every: int = int(profile["taal_every"])
	if taal_every > 0 and posmod(chunk_index + (0 if side < 0.0 else 1), taal_every) == 0:
		var count: int = int(profile["taal_count"])
		for i in count:
			var z: float = -chunk_length * (float(i) + 0.5) / float(count) + randf_range(-1.2, 1.2)
			_add(plan, "taal", Vector3(side * field_back, 0.08, z), randf() * TAU, randf_range(0.9, 1.12), randf_range(0.86, 1.0))
		plan["clear"].append(_rect(side * (field_back - 0.5), side * (field_back + 3.0), 0.0, -chunk_length))

	# A homestead behind the field.
	var homestead: bool = randf() < float(profile["field_homestead_chance"])
	if homestead:
		_plan_homestead(plan, root, side, randf_range(21.5, 23.5), -chunk_length * 0.5 + randf_range(-2.0, 2.0), profile)

	# Coconut palms just behind the field.
	var palms: Vector2i = profile["field_palms"]
	var palm_x_max: float = 17.2 if homestead else 19.0
	for i in randi_range(palms.x, palms.y):
		var pos := Vector3(side * randf_range(field_back + 1.0, palm_x_max), 0.0, randf_range(-1.5, -chunk_length + 1.5))
		_add_palm(plan, pos, randf() * TAU)
		plan["clear"].append(_rect_around(pos, 1.6))
		plan["occupied"].append(_rect_around(pos, 1.0))

	# Sometimes a palm on the ridge between the two plots.
	if randf() < float(profile["ridge_palm_chance"]):
		_add_palm(plan, Vector3(side * randf_range(7.0, 13.5), 0.08, -chunk_length * 0.5), randf() * TAU)


static func _plan_grove_side(plan: Dictionary, root: Node3D, side: float, chunk_length: float, profile: Dictionary) -> void:
	if randf() < float(profile["grove_homestead_chance"]):
		_plan_homestead(plan, root, side, randf_range(13.0, 15.0), -chunk_length * 0.5 + randf_range(-1.5, 1.5), profile)
		return

	if randf() < float(profile["pond_chance"]):
		_plan_pond(plan, root, side, randf_range(12.0, 13.5), -chunk_length * 0.5 + randf_range(-1.5, 1.5), profile)
		return

	var palms: Vector2i = profile["grove_palms"]
	for i in randi_range(palms.x, palms.y):
		var pos := Vector3(side * randf_range(10.0, 17.0), 0.0, randf_range(-1.5, -chunk_length + 1.5))
		_add_palm(plan, pos, randf() * TAU)
		plan["clear"].append(_rect_around(pos, 1.6))
		plan["occupied"].append(_rect_around(pos, 1.0))

	var bananas: Vector2i = profile["grove_bananas"]
	for i in randi_range(bananas.x, bananas.y):
		var pos := Vector3(side * randf_range(7.0, 9.5), 0.0, randf_range(-1.5, -chunk_length + 1.5))
		_add(plan, "banana", pos, randf() * TAU, randf_range(0.85, 1.15), randf_range(0.88, 1.0))
		plan["clear"].append(_rect_around(pos, 1.2))
		plan["occupied"].append(_rect_around(pos, 0.8))


## A homestead centred at distance cx from the road and depth cz in the chunk.
## The main house stands at the back of the yard with its door to the road.
static func _plan_homestead(plan: Dictionary, root: Node3D, side: float, cx: float, cz: float, profile: Dictionary) -> void:
	# Turns a house's door side (local +Z) toward the road.
	var face_road: float = -PI * 0.5 if side > 0.0 else PI * 0.5
	var kinds: Array[String] = ["house_mud", "house_tin"]
	kinds.shuffle()

	_add(plan, "yard", Vector3(side * (cx - 0.4), 0.0, cz), face_road + randf_range(-0.12, 0.12), 1.0, randf_range(0.93, 1.0))
	_add(plan, kinds[0], Vector3(side * (cx + 2.3), 0.0, cz + randf_range(-0.6, 0.6)), face_road + randf_range(-0.08, 0.08), randf_range(0.95, 1.08), randf_range(0.92, 1.0))

	# Second house on one side of the yard, door to the yard.
	var house_side: float = 1.0 if randf() < 0.5 else -1.0
	if randf() < float(profile["second_house_chance"]):
		var yaw: float = PI if house_side > 0.0 else 0.0
		_add(plan, kinds[1], Vector3(side * (cx - 0.2), 0.0, cz + house_side * 4.7), yaw + randf_range(-0.08, 0.08), randf_range(0.9, 1.0), randf_range(0.92, 1.0))

	# Straw stack on the other side of the yard, near the road.
	_add(plan, "haystack", Vector3(side * (cx - 1.6), 0.0, cz - house_side * 4.0), randf() * TAU, randf_range(0.85, 1.1), randf_range(0.9, 1.0))

	var bananas: Vector2i = profile["homestead_bananas"]
	for i in randi_range(bananas.x, bananas.y):
		_add(plan, "banana", Vector3(side * (cx + randf_range(5.0, 6.5)), 0.0, cz + randf_range(-4.0, 4.0)), randf() * TAU, randf_range(0.85, 1.15), randf_range(0.88, 1.0))

	for i in int(profile["homestead_palms"]):
		var dz: float = randf_range(4.8, 6.6) * (1.0 if i % 2 == 0 else -1.0)
		_add_palm(plan, Vector3(side * (cx + randf_range(3.0, 5.5)), 0.0, cz + dz), randf() * TAU)

	# Most homesteads keep a bamboo clump at the back.
	if randf() < float(profile["homestead_bamboo_chance"]):
		_add(plan, "bamboo", Vector3(side * (cx + randf_range(6.0, 7.0)), 0.0, cz - house_side * randf_range(1.5, 3.5)), randf() * TAU, randf_range(0.9, 1.1), randf_range(0.88, 1.0))

	if bool(profile["cow"]):
		_spawn_cow(root, Vector3(side * (cx - 2.6), 0.0, cz - house_side * 1.6), randf() * TAU, profile)

	plan["clear"].append(_rect(side * (cx - 4.6), side * (cx + 7.2), cz - 7.6, cz + 7.6))
	plan["occupied"].append(_rect(side * (cx - 4.6), side * (cx + 8.5), cz - 7.6, cz + 7.6))


static func _plan_riverbank(plan: Dictionary, side: float, river_z: float, chunk_length: float, profile: Dictionary) -> void:
	var extent: float = float(profile["river_extent"])
	var palms: Vector2i = profile["bank_palms"]
	for i in randi_range(palms.x, palms.y):
		var toward_river: float = 1.0 if randf() < 0.5 else -1.0
		var z: float = river_z - toward_river * (RIVER_DEPTH * 0.5 + randf_range(1.0, 2.6))
		if z > -0.6 or z < -chunk_length + 0.6:
			continue
		# Palms on a bank lean out over the water (the trunk leans to local +X).
		var yaw: float = -toward_river * PI * 0.5 + randf_range(-0.4, 0.4)
		_add_palm(plan, Vector3(side * randf_range(7.0, extent - 1.0), 0.0, z), yaw)

	plan["clear"].append(_rect(side * 4.4, side * (extent + 1.5), river_z - RIVER_DEPTH * 0.5 - 1.0, river_z + RIVER_DEPTH * 0.5 + 1.0))
	plan["occupied"].append(_rect(side * 4.4, side * (extent + 1.5), river_z - RIVER_DEPTH * 0.5 - 0.8, river_z + RIVER_DEPTH * 0.5 + 0.8))


## A village pond (pukur) centred at distance cx from the road: water, a bank
## with a brick ghat facing the road, water lilies and a palm leaning over it.
static func _plan_pond(plan: Dictionary, root: Node3D, side: float, cx: float, cz: float, profile: Dictionary) -> void:
	var center := Vector3(side * cx, 0.0, cz)
	# The ghat is built on the mesh's local -X side; turn it to the road.
	var yaw: float = 0.0 if side > 0.0 else PI
	_add(plan, "pond", center, yaw, 1.0, randf_range(0.94, 1.0))
	_add_pond_water(root, center)
	# The brick ghat on the road's side, reeds and wild taro round the shore.
	_add(plan, "ghat_steps", center + Vector3(-side * 3.9, -0.22, 0.3), side * PI * 0.5, 0.5, 1.0)
	for i in 5:
		var at: float = 0.9 + 1.02 * float(i) + (0.0 if side > 0.0 else PI)
		_add(plan, "reeds" if i % 2 == 0 else "taro", center + Vector3(sin(at) * 3.7, 0.0, cos(at) * 4.7), at * 3.0, 0.8 + 0.1 * float(i % 3), 1.0)

	var rx: float = VillageMeshes.POND_RX
	var rz: float = VillageMeshes.POND_RZ
	var lilies: Vector2i = profile["shapla"]
	for i in randi_range(lilies.x, lilies.y):
		# Keep the lilies off the ghat side.
		var a: float = randf_range(-PI * 0.6, PI * 0.6)
		var r: float = randf_range(0.25, 0.68)
		var offset := Vector3(cos(a) * rx * r * side, 0.0, sin(a) * rz * r)
		_add(plan, "shapla", center + offset + Vector3(0.0, POND_WATER_Y, 0.0), randf() * TAU, randf_range(0.8, 1.2), randf_range(0.92, 1.0))

	# A coconut palm on the far bank leans out over the water.
	var lean_yaw: float = PI if side > 0.0 else 0.0
	_add_palm(plan, center + Vector3(side * (rx + 0.7), 0.0, randf_range(-rz * 0.5, rz * 0.5)), lean_yaw + randf_range(-0.3, 0.3))

	plan["clear"].append(_rect(side * (cx - rx - 2.2), side * (cx + rx + 1.6), cz - rz - 1.5, cz + rz + 1.5))
	plan["occupied"].append(_rect(side * (cx - rx - 2.2), side * (cx + rx + 1.6), cz - rz - 1.5, cz + rz + 1.5))


## What grows and stands along the road in each place: [kind, nearest x,
## farthest x, how often, size]. Never on the road itself, and low, so the
## letters ahead stay free. Tufts by the paddy keep to the strip before it.
const VERGES: Dictionary = {
	"village": [["kit_grass", 4.4, 5.2, 9, 1.0], ["kit_flower_yellow", 4.4, 5.2, 3, 1.0], ["kit_flower_pink", 4.5, 5.2, 2, 1.0]],
	"ghat": [["kit_grass", 4.4, 8.2, 9, 1.1], ["kash", 6.6, 9.0, 3, 0.8], ["kit_flower_purple", 4.5, 7.0, 3, 1.0], ["taro", 7.6, 9.2, 2, 1.0]],
	"tea": [["kit_grass", 4.3, 5.0, 6, 0.8], ["fern", 4.4, 5.0, 5, 0.7]],
	"beach": [["pandan", 9.0, 18.0, 3, 1.3], ["shells", 4.8, 12.0, 3, 1.0]],
	"sundarbans": [["fern", 4.6, 7.4, 7, 1.0], ["kit_grass", 4.4, 6.6, 8, 1.0], ["roots", 5.6, 9.8, 3, 0.9], ["golpata", 8.2, 10.2, 2, 0.85], ["reeds", 9.6, 10.6, 3, 0.8], ["garan", 7.6, 9.6, 1, 0.9]],
	"fair": [["kit_grass", 4.4, 13.0, 9, 1.0], ["kit_flower_red", 4.5, 6.0, 3, 1.0], ["kit_flower_yellow", 4.5, 12.0, 4, 1.0], ["kit_bush_a", 11.0, 14.0, 2, 0.9]],
	"guava": [["taro", 6.7, 7.5, 5, 1.0], ["fern", 6.8, 7.6, 3, 0.9], ["reeds", 6.3, 6.9, 3, 0.7]],
}


## Its own dice (the chunk's number), so everything else stays where it was.
static func _plan_verge(plan: Dictionary, place: String, chunk: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7919 * (chunk_index + 3)
	if place == ScenePlace.PLACE_CLASSIC:
		place = ScenePlace.PLACE_VILLAGE
	var amount: float = 0.6 if level == "low" else (1.0 if level == "medium" else 1.6)
	var paved: bool = AdventureMode.paved_road()
	for side: float in [-1.0, 1.0]:
		if place == ScenePlace.PLACE_BEACH and side == PlaceScenery.SEA_SIDE and paved:
			continue
		var wide: bool = place == ScenePlace.PLACE_VILLAGE and not PaddyFieldScript.has_field_for(chunk, side)
		for entry: Array in VERGES.get(place, []):
			for i in maxi(1, roundi(float(entry[3]) * amount)):
				var x: float = rng.randf_range(entry[1], float(entry[2]) + (5.0 if wide else 0.0))
				if paved:
					x += 6.0   # beyond the kerb and its flower bed
				var shade: float = rng.randf_range(0.84, 1.0)
				_add(plan, entry[0], Vector3(side * x, 0.0, -rng.randf() * chunk_length), rng.randf() * TAU, float(entry[4]) * rng.randf_range(0.75, 1.25), shade)
	match place:
		ScenePlace.PLACE_FAIR:
			# Bamboo rails between the stalls, and a big tent now and then.
			for side: float in [-1.0, 1.0]:
				for z: float in [-0.5, -1.0]:
					_add(plan, "fence", Vector3(side * 6.9, 0.0, z * chunk_length + 0.1), PI * 0.5, 1.0, 1.0)
			if posmod(chunk_index, 3) == 1:
				var side: float = 1.0 if posmod(chunk_index, 6) == 1 else -1.0
				_add(plan, "fair_tent", Vector3(side * 15.5, 0.0, -chunk_length * 0.5), -side * PI * 0.5, 1.35, 1.0)
		ScenePlace.PLACE_GUAVA:
			# The floating market: a few boats of fruit lie side by side.
			if posmod(chunk_index, 4) == 2:
				var side: float = 1.0 if posmod(chunk_index, 8) == 2 else -1.0
				for i in 3:
					_add(plan, "market_boat", Vector3(side * (4.75 + 0.55 * float(i % 2)), -0.05, -3.0 - 5.6 * float(i)), rng.randf_range(-0.12, 0.12), rng.randf_range(0.88, 1.0), 1.0)
			for side: float in [-1.0, 1.0]:
				_add(plan, "hyacinth", Vector3(side * rng.randf_range(5.3, 6.0), 0.0, -rng.randf() * chunk_length), rng.randf() * TAU, 0.9, 1.0)
		ScenePlace.PLACE_BEACH:
			if posmod(chunk_index, 2) == 1 and paved:
				_add(plan, "forest_hill", Vector3(-PlaceScenery.SEA_SIDE * 46.0, -1.0, -chunk_length * 0.5), rng.randf() * TAU, rng.randf_range(0.9, 1.15), 1.0)


## Sometimes a flame-red krishnachura stands between x_min and x_max.
static func _plan_krishnachura(plan: Dictionary, side: float, x_min: float, x_max: float, chunk_length: float, profile: Dictionary) -> void:
	if randf() >= float(profile["krishnachura_chance"]):
		return
	for _attempt in 4:
		var pos := Vector3(side * randf_range(x_min, x_max), 0.0, randf_range(-2.0, -chunk_length + 2.0))
		if _try_add_tree(plan, "krishnachura", pos):
			return


## White egrets standing in the rice.
static func _plan_egrets(plan: Dictionary, side: float, chunk_length: float, profile: Dictionary) -> void:
	var count: Vector2i = profile["egrets"]
	for i in randi_range(count.x, count.y):
		var x: float = side * randf_range(PaddyFieldScript.FIELD_X_MIN + 1.0, PaddyFieldScript.FIELD_X_MAX - 1.0)
		var z: float = randf_range(-1.0, -chunk_length + 1.0)
		_add(plan, "egret", Vector3(x, 0.03, z), randf() * TAU, randf_range(0.95, 1.15), randf_range(0.95, 1.0))


## A loose line of Bangladeshi trees from x_min out to the edge of view.
static func _plan_tree_line(plan: Dictionary, side: float, x_min: float, chunk_length: float, profile: Dictionary) -> void:
	var count: Vector2i = profile["tree_line"]
	var wanted: int = randi_range(count.x, count.y)
	var placed: int = 0
	var attempts: int = 0
	while placed < wanted and attempts < wanted * 5:
		attempts += 1
		var kind: String = _pick_tree_kind()
		var pos := Vector3(side * randf_range(x_min, TREE_LINE_X_MAX), 0.0, randf_range(-0.6, -chunk_length + 0.6))
		if _try_add_tree(plan, kind, pos):
			placed += 1


static func _pick_tree_kind() -> String:
	var total: float = 0.0
	for kind in TREE_WEIGHTS.keys():
		total += float(TREE_WEIGHTS[kind])
	var roll: float = randf() * total
	for kind in TREE_WEIGHTS.keys():
		roll -= float(TREE_WEIGHTS[kind])
		if roll <= 0.0:
			return String(kind)
	return "mango"


## Adds a tree if its trunk is clear of everything taken so far, and marks its
## own spot as taken. Returns whether it was added.
static func _try_add_tree(plan: Dictionary, kind: String, pos: Vector3) -> bool:
	var radius: float = float(TREE_RADIUS.get(kind, 2.0))
	var point := Vector2(pos.x, pos.z)
	for rect in plan["occupied"]:
		if (rect as Rect2).grow(radius * 0.6).has_point(point):
			return false
	match kind:
		"coconut":
			_add_palm(plan, pos, randf() * TAU)
		"taal":
			_add(plan, "taal", pos, randf() * TAU, randf_range(0.9, 1.12), randf_range(0.86, 1.0))
		_:
			_add(plan, kind, pos, randf() * TAU, randf_range(0.85, 1.15), randf_range(0.85, 1.0))
	plan["occupied"].append(_rect_around(pos, radius * 0.7))
	plan["clear"].append(_rect_around(pos, 0.9))
	return true


static func _add_palm(plan: Dictionary, pos: Vector3, yaw: float) -> void:
	_add(plan, "coconut", pos, yaw, randf_range(0.85, 1.15), randf_range(0.86, 1.0))


static func _add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, shade: float) -> void:
	var items: Dictionary = plan["items"]
	kind = PremiumMeshes.variant(kind, pos)
	if not items.has(kind):
		items[kind] = []
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale))
	(items[kind] as Array).append([Transform3D(basis, pos), Color(shade, shade, shade)])


static func _rect(x_a: float, x_b: float, z_a: float, z_b: float) -> Rect2:
	return Rect2(minf(x_a, x_b), minf(z_a, z_b), absf(x_b - x_a), absf(z_b - z_a))


static func _rect_around(pos: Vector3, half: float) -> Rect2:
	return Rect2(pos.x - half, pos.z - half, half * 2.0, half * 2.0)


# =============================================================================
# BUILDING
# =============================================================================

## Hands every prop to the run's WorldBatch: one draw call per kind.
static func _build_instances(root: Node3D, plan: Dictionary, profile: Dictionary) -> void:
	var chunk := root.get_parent() as Node3D
	var batch: Node3D = (chunk.get("_generator") as Node3D).get("batch")
	var shadows: bool = bool(profile["shadows"]) and not OS.has_feature("mobile")
	var view_range: float = float(profile["range"])
	var items: Dictionary = plan["items"]

	for kind in items.keys():
		var entries: Array = items[kind]
		if entries.is_empty():
			continue
		# Ask only the builder that knows this kind: VillageMeshes writes
		# a warning for each name it does not know (30-50 ms per chunk).
		var name := String(kind)
		var mesh: ArrayMesh
		if KitMeshes.has_kind(name):
			mesh = KitMeshes.get_mesh(name)
		elif WaterMeshes.has_kind(name):
			mesh = WaterMeshes.get_mesh(name)
		elif PlaceMeshes.has_kind(name):
			mesh = PlaceMeshes.get_mesh(name)
		elif PremiumMeshes.has_kind(name):
			mesh = PremiumMeshes.get_mesh(name)
		else:
			mesh = VillageMeshes.get_mesh(name)
		if mesh == null:
			continue

		var places: Array = []
		var colors: Array = []
		for entry: Array in entries:
			places.append(entry[0])
			colors.append(entry[1])
		# Medium/High: wind and the hand-painted finish (NatureFX).
		# Bulbs and lanterns keep their own glowing material.
		var fx_material: Material = null if PlaceMeshes.GLOW_KINDS.has(String(kind)) else NatureFX.get_prop_material(String(kind))
		var cast: bool = shadows and not NO_SHADOW_KINDS.has(String(kind)) and not PlaceMeshes.NO_SHADOW_KINDS.has(String(kind)) and not WaterMeshes.NO_SHADOW_KINDS.has(String(kind)) and not KitMeshes.NO_SHADOW_KINDS.has(String(kind))
		var kind_range: float = view_range
		if TREE_KINDS.has(String(kind)) or PlaceMeshes.FAR_KINDS.has(String(kind)) or WaterMeshes.FAR_KINDS.has(String(kind)) or KitMeshes.FAR_KINDS.has(String(kind)):
			kind_range = float(profile.get("tree_range", view_range))
		batch.call("add", chunk, mesh, fx_material, cast, places, colors, kind_range)


## Removes the grass, rocks and trees that the decoration pass put inside the
## spots the village uses.
static func _clear_decorations(chunk: Node3D, rects: Array) -> void:
	if rects.is_empty():
		return
	var decorations: Node = chunk.get_node_or_null("Decorations")
	if decorations == null:
		return
	for child in decorations.get_children():
		if not (child is Node3D):
			continue
		var pos: Vector3 = (child as Node3D).position
		var point := Vector2(pos.x, pos.z)
		for rect in rects:
			if (rect as Rect2).has_point(point):
				decorations.remove_child(child)
				child.queue_free()
				break


# =============================================================================
# RIVER
# =============================================================================

## Carries the river on beyond the road into the fields on both sides. Medium
## and High reuse the road river's own water material (no new shader); Low
## uses a plain opaque water colour and a shorter stretch.
static func _add_river_extension(chunk: Node3D, root: Node3D, river_z: float, profile: Dictionary, extent_override: float = -1.0) -> void:
	var extent: float = extent_override if extent_override > 0.0 else float(profile["river_extent"])
	var length: float = extent - ROAD_WATER_HALF_WIDTH
	if length <= 0.0:
		return

	var shader_material: Material = null
	if bool(profile["river_shader"]):
		shader_material = _find_road_water_material(chunk, river_z)

	for side: float in [-1.0, 1.0]:
		var cx: float = side * (ROAD_WATER_HALF_WIDTH + length * 0.5)

		var water := MeshInstance3D.new()
		water.name = "RiverWater"
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if shader_material != null:
			water.mesh = _get_plane_mesh(length, RIVER_DEPTH, shader_material, "shader")
			water.position = Vector3(cx, WATER_Y, river_z)
			var bed := MeshInstance3D.new()
			bed.name = "RiverBed"
			bed.mesh = _get_plane_mesh(length + 0.2, RIVER_DEPTH + 0.5, _get_river_bed_material(), "bed")
			bed.position = Vector3(cx, 0.05, river_z)
			bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(bed)
		else:
			water.mesh = _get_plane_mesh(length, RIVER_DEPTH, _get_plain_water_material(), "plain")
			water.position = Vector3(cx, WATER_Y - 0.01, river_z)
		root.add_child(water)

		for bank_side: float in [-1.0, 1.0]:
			var bank := MeshInstance3D.new()
			bank.name = "RiverBank"
			bank.mesh = _get_bank_mesh(length)
			bank.position = Vector3(cx, 0.06, river_z + bank_side * (RIVER_DEPTH * 0.5 + 0.35))
			bank.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(bank)


static func _find_road_water_material(chunk: Node3D, river_z: float) -> Material:
	for child in chunk.get_children():
		if not (child is Node3D) or not child.is_in_group("river_crossings"):
			continue
		if absf((child as Node3D).position.z - river_z) > 0.01:
			continue
		for part in child.get_children():
			if part is MeshInstance3D:
				var mesh: Mesh = (part as MeshInstance3D).mesh
				if mesh is PrimitiveMesh and (mesh as PrimitiveMesh).material is ShaderMaterial:
					return (mesh as PrimitiveMesh).material
	return null


static func _spawn_boats(root: Node3D, river_z: float, profile: Dictionary) -> void:
	var count: int = int(profile["boats"])
	var extent: float = float(profile["river_extent"])
	var first_side: float = 1.0 if randf() < 0.5 else -1.0
	for i in count:
		var side: float = first_side if i % 2 == 0 else -first_side
		var pos := Vector3(side * randf_range(8.5, maxf(8.6, extent - 3.5)), WATER_Y - 0.06, river_z + randf_range(-0.5, 0.5))
		_add_boat(root, pos, randf_range(-0.2, 0.2) + (PI if randf() < 0.5 else 0.0), profile)


static func _add_boat(root: Node3D, pos: Vector3, yaw: float, profile: Dictionary) -> void:
	var view_range: float = float(profile["range"])
	var boat := MeshInstance3D.new()
	boat.name = "Nouka"
	boat.mesh = VillageMeshes.get_mesh("boat")
	var fx_material: Material = NatureFX.get_prop_material("boat")
	if fx_material != null:
		boat.material_override = fx_material
	boat.position = pos
	boat.rotation.y = yaw
	if bool(profile["shadows"]) and not OS.has_feature("mobile"):
		boat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	else:
		boat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if view_range > 0.0:
		boat.visibility_range_end = view_range
	root.add_child(boat)
	if bool(profile["boat_bob"]):
		_bob(boat)


## Gentle rocking on the water.
static func _bob(boat: Node3D) -> void:
	var base_y: float = boat.position.y
	var period: float = randf_range(1.4, 1.9)
	var lift := boat.create_tween().set_loops()
	lift.tween_property(boat, "position:y", base_y + 0.035, period).set_trans(Tween.TRANS_SINE)
	lift.tween_property(boat, "position:y", base_y - 0.02, period).set_trans(Tween.TRANS_SINE)
	var roll := boat.create_tween().set_loops()
	roll.tween_property(boat, "rotation:x", 0.025, period * 1.3).set_trans(Tween.TRANS_SINE)
	roll.tween_property(boat, "rotation:x", -0.025, period * 1.3).set_trans(Tween.TRANS_SINE)


static func _get_plane_mesh(width: float, depth: float, material: Material, tag: String) -> PlaneMesh:
	var key: String = "%s_%.2f_%.2f_%d" % [tag, width, depth, material.get_instance_id()]
	if _plane_meshes.has(key):
		return _plane_meshes[key]
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	plane.material = material
	_plane_meshes[key] = plane
	return plane


static func _get_bank_mesh(length: float) -> BoxMesh:
	var key: String = "%.2f" % length
	if _bank_meshes.has(key):
		return _bank_meshes[key]
	if _bank_material == null:
		_bank_material = StandardMaterial3D.new()
		_bank_material.albedo_color = BANK_COLOR
		_bank_material.roughness = 0.95
	var box := BoxMesh.new()
	box.size = Vector3(length, 0.22, 0.45)
	box.material = _bank_material
	_bank_meshes[key] = box
	return box


## The water of a pond, with a ragged shore (all ponds in one draw).
static func _add_pond_water(root: Node3D, center: Vector3) -> void:
	var chunk := root.get_parent() as Node3D
	((chunk.get("_generator") as Node3D).get("batch") as Node3D).call("add", chunk, _get_plane_mesh(7.6, 9.6, NatureMeshes.run_water("pond"), "pond"), null, false,
		[Transform3D(Basis.IDENTITY, center + Vector3(0.0, POND_WATER_Y, 0.0))])


static func _get_plain_water_material() -> StandardMaterial3D:
	if _plain_water_material == null:
		_plain_water_material = StandardMaterial3D.new()
		_plain_water_material.albedo_color = PLAIN_WATER_COLOR
		_plain_water_material.roughness = 0.12
	return _plain_water_material


static func _get_river_bed_material() -> StandardMaterial3D:
	if _river_bed_material == null:
		_river_bed_material = StandardMaterial3D.new()
		_river_bed_material.albedo_color = RIVER_BED_COLOR
		_river_bed_material.roughness = 0.9
	return _river_bed_material


# =============================================================================
# ANIMALS
# =============================================================================

## Places the existing cow model (Quaternius animal, CC0), sized to about
## 1.35 m tall.
static func _spawn_cow(root: Node3D, pos: Vector3, yaw: float, profile: Dictionary) -> void:
	_spawn_animal(root, COW_PATH, COW_HEIGHT, pos, yaw, profile)


## Places one of the Quaternius animal models (CC0), sized to the given
## height. Medium shows it frozen mid-graze; High plays the grazing loop.
static func _spawn_animal(root: Node3D, path: String, height: float, pos: Vector3, yaw: float, profile: Dictionary) -> void:
	if not _animal_scenes.has(path) and not _animal_failed.has(path):
		var scene: PackedScene = null
		if ResourceLoader.exists(path):
			scene = load(path) as PackedScene
		if scene == null:
			_animal_failed[path] = true
		else:
			_animal_scenes[path] = scene
	if not _animal_scenes.has(path):
		return

	var animal := (_animal_scenes[path] as PackedScene).instantiate() as Node3D
	if animal == null:
		return
	animal.name = path.get_file().get_basename()
	root.add_child(animal)

	if not _animal_fits.has(path):
		_animal_fits[path] = _measure_animal(animal, height)
	var fit: Dictionary = _animal_fits[path]
	var fit_scale: float = float(fit["scale"])
	animal.scale = animal.scale * fit_scale
	animal.position = pos - Vector3(0.0, float(fit["bottom"]) * fit_scale, 0.0)
	animal.rotation.y = yaw

	var view_range: float = float(profile["range"])
	for node in animal.find_children("*", "GeometryInstance3D", true, false):
		var geometry := node as GeometryInstance3D
		geometry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view_range > 0.0:
			geometry.visibility_range_end = view_range

	_pose_animal(animal, bool(profile["cow_animated"]))


static func _measure_animal(animal: Node3D, height: float) -> Dictionary:
	var to_local: Transform3D = animal.global_transform.affine_inverse()
	var box := AABB()
	var found: bool = false
	for node in animal.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var part: AABB = (to_local * mesh_instance.global_transform) * mesh_instance.mesh.get_aabb()
		box = part if not found else box.merge(part)
		found = true
	if not found or box.size.y < 0.001:
		return {"scale": 1.0, "bottom": 0.0}
	return {"scale": height / box.size.y, "bottom": box.position.y}


static func _pose_animal(animal: Node3D, animated: bool) -> void:
	var players: Array[Node] = animal.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		return
	var player := players[0] as AnimationPlayer
	var chosen: String = ""
	for wanted: String in ["eating", "idle_headlow", "idle"]:
		for anim_name in player.get_animation_list():
			# Imported names can carry the armature, e.g. "AnimalArmature|Eating".
			if String(anim_name).get_slice("|", String(anim_name).get_slice_count("|") - 1).to_lower() == wanted:
				chosen = String(anim_name)
				break
		if chosen != "":
			break
	if chosen == "":
		return
	var animation: Animation = player.get_animation(chosen)
	if animation == null:
		return
	if animated:
		animation.loop_mode = Animation.LOOP_LINEAR
		player.play(chosen)
		player.seek(randf() * animation.length, true)
	else:
		# One pose, then the player stops: no cost per frame.
		player.play(chosen)
		player.seek(randf() * animation.length, true)
		player.pause()
