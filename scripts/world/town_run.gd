extends RefCounted
## The run of stage 2: the streets and the canal of the town of books, so a
## child who runs stays in the story. Each quarter (TownPlan) has its own
## shops, light and ground; lanes, letter cards and speed stay as everywhere.
## Real models only (assets/premium/village/town_*): this file says where.

const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

const WATER_X := 6.2
## The last level of a quarter comes into the next one from this piece of road on.
const NEXT_FROM := 12
## Quarter (TownPlan's ids) -> time of day, shops by the street, small things
## between them.
const QUARTERS := {
	"port": {"time": "morning", "shops": ["town_stall", "town_stall", "town_ink_stall"], "small": ["town_vases", "town_blooms", "town_pot"]},
	"market": {"time": "noon", "shops": ["town_stall", "town_ink_stall", "town_binder_stall"], "small": ["town_book_pile", "town_blooms", "town_scrolls"], "flags": true},
	"crafts": {"time": "afternoon", "shops": ["town_wood_stall", "town_seal_stall", "town_wood_stall"], "small": ["town_timber", "town_vases", "town_toys", "town_pot", "town_kiln", "town_pot_rack"]},
	"garden": {"time": "morning", "shops": ["town_pavilion", "town_fountain", "town_bloom_arch"], "small": ["town_blooms", "town_blooms", "town_pot"], "green": true},
	"stars": {"time": "evening", "shops": ["town_star_globe", "town_astrolabe", "town_star_globe"], "small": ["town_starlamp", "town_star_desk", "town_blooms"]},
	"library": {"time": "afternoon", "shops": ["town_binder_stall", "town_scrolls", "town_ink_stall"], "small": ["town_book_pile", "town_open_book", "town_blooms"]},
	# (stage 3, the first island: no street but a sandy way along the sea; for the boat the open water)
	"coral": {"time": "morning", "shops": [], "small": [], "coast": true},
	"cloud": {"time": "morning", "shops": [], "small": [], "coast": true, "wood": true, "green": true, "mountain": true},
	"invent": {"time": "evening", "shops": ["town_star_globe", "town_astrolabe", "town_star_globe"], "small": ["town_blooms", "town_starlamp"]},
	"glow": {"time": "evening", "shops": [], "small": [], "coast": true},
	"sails": {"time": "morning", "shops": [], "small": [], "coast": true},
	# (the second one: a path through the bamboo)
	"falls": {"time": "morning", "shops": [], "small": [], "coast": true, "wood": true, "green": true, "open": true},
	"bamboo": {"time": "morning", "shops": [], "small": [], "coast": true, "wood": true, "green": true},
	# (stage 3, the fourth island: the streets of the town of machines)
	"gears": {"time": "noon", "shops": ["town_wood_stall", "town_fountain", "town_wood_stall"], "small": ["town_pot", "town_blooms", "town_vases"]},
	"feast": {"time": "evening", "shops": ["town_stall", "town_wood_stall", "town_ink_stall"], "small": ["town_starlamp", "town_blooms", "town_book_pile"], "flags": true},
}
## Who keeps which shop.
const KEEPERS := {"town_stall": "fruit_seller", "town_ink_stall": "elder", "town_binder_stall": "shopkeeper", "town_wood_stall": "shopkeeper", "town_seal_stall": "elder"}
const HOUSES: Array[String] = ["town_house_c", "town_house_a", "town_house_b", "town_house_a", "town_house_c", "town_house_b", "town_house_a"]


## The path through the bamboo wood: canes close by the way, ferns and flowers under them, here and there timber, a squirrel, a basket.
static func _wood(plan_of: Dictionary, rng: RandomNumberGenerator, chunk_index: int, chunk_length: float, level: String, open_: bool = false) -> void:
	var many := 4 if level == "low" else 6
	for side: float in [-1.0, 1.0]:
		if open_:                              # (the valley: rocks, trees and falls that come down beside the way)
			if posmod(chunk_index + (1 if side > 0.0 else 0), 2) == 0:
				_add(plan_of, "wood_falls", Vector3(side * 17.0, -0.6, -chunk_length * 0.5), -side * PI * 0.5, 1.0)
			else:
				_add(plan_of, "kit_tree_a" if side > 0.0 else "kit_tree_c", Vector3(side * 11.0, 0.0, -chunk_length * 0.4), rng.randf() * TAU, 1.0)
			_add(plan_of, "kit_rock_large_a", Vector3(side * 8.8, -0.2, -chunk_length * rng.randf()), rng.randf() * TAU, rng.randf_range(0.6, 0.9))
		for i in many:
			var z := -chunk_length * (i + rng.randf_range(0.2, 0.8)) / many
			if not open_:
				_add(plan_of, "bamboo", Vector3(side * rng.randf_range(7.4, 9.0), 0.0, z), rng.randf() * TAU, rng.randf_range(1.1, 1.4))
			if level != "low" and not open_:
				_add(plan_of, "bamboo", Vector3(side * rng.randf_range(11.5, 14.5), 0.0, z - 1.5), rng.randf() * TAU, rng.randf_range(1.4, 1.8))
			if i % 2 == 0:
				_add(plan_of, "fern", Vector3(side * rng.randf_range(5.0, 5.9), 0.0, z - 1.0), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
			else:
				_add(plan_of, "kit_bush_a" if (i + chunk_index) % 4 == 1 else "kit_bush_b", Vector3(side * rng.randf_range(5.6, 6.6), 0.0, z), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
		match posmod(chunk_index + (2 if side > 0.0 else 0), 4):
			0:
				_add(plan_of, "wood_logs", Vector3(side * 5.8, 0.0, -chunk_length * 0.35), rng.randf_range(-0.4, 0.4), 0.9)
				_add(plan_of, "wood_squirrel", Vector3(side * 5.0, 0.0, -chunk_length * 0.35 + 1.6), -side * 1.2, 1.3)
			1:
				_add(plan_of, "kit_rock_large_a", Vector3(side * 6.0, -0.1, -chunk_length * 0.6), rng.randf() * TAU, 0.6)
				_add(plan_of, "banana", Vector3(side * 7.0, 0.0, -chunk_length * 0.2), rng.randf() * TAU, 1.2)
			2:
				_add(plan_of, "wood_fruit", Vector3(side * 5.2, 0.0, -chunk_length * 0.5), rng.randf() * TAU, 1.2)


## The road up the mountain of clouds (3.25): on the left the rock wall with ledges, pines and pink flowers, here and there a fall; on the right a railing, and behind it nothing but
## clouds and far peaks. On Low it has half of the small things.
static var _white: StandardMaterial3D


static func _mountain(plan_of: Dictionary, root: Node3D, rng: RandomNumberGenerator, chunk_index: int, chunk_length: float, level: String) -> void:
	var low := level == "low"
	if _white == null:
		_white = StandardMaterial3D.new()
		_white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_white.albedo_color = Color("E3EBF5")
	PlaceScenery._add_plane(root, "Clouds", 7.4, 48.0, chunk_length, 0.03, _white)      # (the meadow ends at the rail: there the sea of clouds begins)
	for i in 3:                                # the wall: big rocks close together, of changing height
		var z := -chunk_length * (i + 0.5) / 3.0
		_add(plan_of, "kit_rock_large_c" if (i + chunk_index) % 2 else "kit_rock_large_a", Vector3(-rng.randf_range(11.0, 12.4), -0.6, z), rng.randf() * TAU, rng.randf_range(2.3, 3.2))
		if i % 2 == chunk_index % 2 or not low:
			_add(plan_of, "kit_bush_a" if (i + chunk_index) % 3 else "fern", Vector3(-rng.randf_range(6.6, 7.6), 0.0, z + 2.0), rng.randf() * TAU, rng.randf_range(1.1, 1.5))
	_add(plan_of, "cloud_pine", Vector3(-rng.randf_range(7.6, 8.8), 0.0, -chunk_length * 0.30), rng.randf() * TAU, rng.randf_range(1.2, 1.6))
	if posmod(chunk_index, 3) == 1:
		_add(plan_of, "wood_falls", Vector3(-16.5, -0.6, -chunk_length * 0.6), PI * 0.5, 0.9)
	elif posmod(chunk_index, 3) == 2:
		_add(plan_of, "cloud_sign", Vector3(-5.6, 0.0, -chunk_length * 0.7), 0.5, 0.85)
	var rails := 6 if low else 9               # the open side: a rail along the edge
	for i in rails:
		_add(plan_of, "fence", Vector3(6.4, 0.0, -chunk_length * (i + 0.5) / rails), PI * 0.5, 1.1)
	for i in 1 if low else 2:                  # and below it the clouds
		_add(plan_of, ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][(i + chunk_index) % 4], Vector3(rng.randf_range(12.0, 19.0), rng.randf_range(-1.0, -0.2), -chunk_length * (i + rng.randf()) / 2.0), rng.randf() * TAU, rng.randf_range(1.4, 2.0))
	if posmod(chunk_index, 2) == 0:
		_add(plan_of, "cloud_spire", Vector3(rng.randf_range(30.0, 36.0), -3.0, -chunk_length * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
	else:
		_add(plan_of, "kit_bush_a", Vector3(5.8, 0.0, -chunk_length * 0.4), rng.randf() * TAU, 1.0)
	_add(plan_of, "kit_flower_pink" if chunk_index % 2 else "kit_flower_purple", Vector3(4.9, 0.0, -chunk_length * rng.randf()), 0.0, 1.6 / 1.25)      # (1.25: what these names add to the size)


## The run goes along the coast of an island now, or through its wood, not through the town.
static func on_coast() -> bool:
	return bool(look(preload("res://scripts/adventure/adventure_mode.gd").town()).get("coast", false))


## What the storm and the people have left along the beach: every level of the coral island has its own things, and no two pieces of the way are alike. Only one or two of them stand
## in a piece (a kind is one draw). [model, away from the way, turn, size, height]; on foot they stand on the sand at the left, by boat in the shallow water on both sides.
const SHORE := {
	1: [["isle_wreck", 13.0, 0.5, 0.8, -0.7], ["isle_plank", 7.6, 0.4, 1.1, -0.06], ["isle_arches", 24.0, 1.3, 0.55, -0.6], ["fishing_macha", 12.5, 0.6, 1.0, -0.4]],
	2: [["town_rowboat", 7.6, 0.5, 0.75, -0.05], ["fish_basket", 5.6, 0.0, 1.3, 0.0], ["isle_toolbox", 5.4, 0.7, 0.7, 0.0], ["fish_trap", 6.0, 0.4, 1.2, 0.0]],
	3: [["isle_wreck", 11.6, 0.9, 0.75, -0.1], ["isle_boards", 6.6, 0.6, 0.8, 0.0], ["wood_logs", 6.2, -0.4, 0.8, 0.0], ["isle_plank", 5.4, 1.1, 0.9, 0.05]],
	4: [["isle_cart", 6.6, 0.5, 0.85, 0.0], ["town_timber", 6.6, 0.4, 0.9, 0.0], ["bamboo", 8.4, 0.0, 1.2, 0.0], ["isle_boards", 6.4, -0.5, 0.8, 0.0]],
}


static func _shore(plan_of: Dictionary, rng: RandomNumberGenerator, chunk_index: int, chunk_length: float, boat: bool) -> void:
	var id := str(preload("res://scripts/learning/mission_session.gd").active.get("id", ""))
	var things: Array = SHORE.get(int(id.get_slice("_l", 1)) if id.begins_with("s3_l") else 0, [])
	if things.is_empty():
		return
	var one: Array = things[posmod(chunk_index, things.size())]
	var side := -1.0 if not boat or posmod(chunk_index, 2) == 0 else 1.0
	_add(plan_of, one[0], Vector3(side * float(one[1]), float(one[4]), -chunk_length * 0.72), float(one[2]) * side, float(one[3]))
	if boat:
		return
	match posmod(chunk_index, 4):              # (and the green beside it changes: flowers, stones, an open place, a grove)
		0:
			for k in 3:
				_add(plan_of, "kit_flower_yellow" if chunk_index % 8 else "kit_flower_pink", Vector3(-5.6 - 0.5 * k, 0.0, -chunk_length * (0.16 + 0.05 * k)), k * 2.0, 1.3 / 1.25)
		1:
			_add(plan_of, "kit_rock_large_a", Vector3(-6.4, -0.15, -chunk_length * 0.22), rng.randf() * TAU, 0.7)
		2:
			_add(plan_of, "banana", Vector3(-7.4, 0.0, -chunk_length * 0.2), rng.randf() * TAU, 1.2)
		3:
			_add(plan_of, "kit_palm_bend", Vector3(-6.6, 0.0, -chunk_length * 0.2), 1.4, 1.05)


static func _coast(plan_of: Dictionary, rng: RandomNumberGenerator, chunk_index: int, chunk_length: float, level: String, boat: bool) -> void:
	var palms: Array[String] = ["kit_palm_tall", "kit_palm_bend"]
	_shore(plan_of, rng, chunk_index, chunk_length, boat)
	for side: float in [-1.0, 1.0]:
		var sea := boat or side > 0.0           # (on foot the land is on the left, the water on the right)
		if not sea:
			for i in 2 if level == "low" else 4:
				var z := -chunk_length * (i + 0.5) / (2.0 if level == "low" else 4.0) + rng.randf_range(-2.0, 2.0)
				_add(plan_of, palms[(i + chunk_index) % 2], Vector3(-rng.randf_range(8.0, 10.5), 0.0, z), rng.randf() * TAU, rng.randf_range(1.0, 1.3))
				_add(plan_of, "kit_bush_a" if i % 2 else "kit_bush_b", Vector3(-rng.randf_range(6.4, 7.4), 0.0, z - 3.0), rng.randf() * TAU, rng.randf_range(1.3, 1.8))
			if posmod(chunk_index, 3) == 1:
				_add(plan_of, "isle_shed", Vector3(-13.6, 0.0, -chunk_length * 0.5), PI * 0.5, 0.9)
			elif posmod(chunk_index, 3) == 2:
				_add(plan_of, "town_timber", Vector3(-7.4, 0.0, -chunk_length * 0.3), 0.6, 0.9)
			_add(plan_of, "isle_star", Vector3(-4.9, 0.0, -chunk_length * rng.randf()), rng.randf() * TAU, 1.0)
			continue
		var from := 7.0 if boat else 8.6
		for i in 1 if level == "low" else 2:
			_add(plan_of, "isle_reef" if (i + chunk_index) % 2 else "isle_reef_b", Vector3(side * rng.randf_range(from, from + 5.0), -0.12, -chunk_length * (i + rng.randf()) / 2.0), rng.randf() * TAU, rng.randf_range(0.9, 1.3))
		if posmod(chunk_index + (1 if side > 0.0 else 0), 3) == 0:
			for spot: Array in [[13.6, 0.4, 1.3], [16.4, 0.5, 1.7], [14.8, 0.6, 1.0]]:      # an islet of rocks with a palm on it
				_add(plan_of, "kit_rock_large_a" if spot[2] < 1.5 else "kit_rock_large_c", Vector3(side * float(spot[0]), -0.2, -chunk_length * float(spot[1])), rng.randf() * TAU, float(spot[2]) * 0.8)
			_add(plan_of, palms[chunk_index % 2], Vector3(side * 15.4, 0.2, -chunk_length * 0.5), rng.randf() * TAU, 1.1)
		elif posmod(chunk_index, 4) == 2 and side > 0.0:
			_add(plan_of, "town_boat", Vector3(side * 17.0, -0.1, -chunk_length * 0.5), rng.randf_range(-0.6, 0.6), 1.2)


static func look(quarter: String) -> Dictionary:
	return QUARTERS.get(quarter, QUARTERS["port"])


## One piece of street, or of the canal with a quay on both sides.
static func plan(plan_of: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String, gate_zs: Array, quarter: String, canal: bool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5381 * (chunk_index + 7)
	var it := look(quarter)
	var next := str(ListenManager.mission_run.get("town_next", ""))
	if chunk_index >= NEXT_FROM and not next.is_empty():
		it = look(next)
	plan_of["clear"].append(PlaceScenery._rect(-44.0, 44.0, 1.0, -chunk_length - 1.0))
	if it.get("coast", false):
		if it.get("mountain", false):
			_mountain(plan_of, root, rng, chunk_index, chunk_length, level)
			return
		if it.get("wood", false):
			_wood(plan_of, rng, chunk_index, chunk_length, level, it.get("open", false))
			return
		if not canal:
			PlaceScenery._add_plane(root, "Sea", 8.0, 48.0, chunk_length, 0.02, NatureFX.get_water_material("town"))
		_coast(plan_of, rng, chunk_index, chunk_length, level, canal)
		return
	# On the canal everything stands further out, behind the quay's edge.
	var out: float = 2.6 if canal else 0.0
	var arch_z := _free_z(gate_zs, chunk_length) if posmod(chunk_index, 4) == 2 else 1.0
	if arch_z < 0.0:
		_add(plan_of, "town_bridge" if canal else "town_passage", Vector3(0.0, 0.0, arch_z), 0.0)
	elif it.get("flags", false) and posmod(chunk_index, 2) == 1:
		_add(plan_of, "town_flags", Vector3(0.0, 9.6 if canal else 7.8, -chunk_length * 0.5), 0.0, 2.2 + out * 0.2)
	for side: float in [-1.0, 1.0]:
		var face := PlaceScenery._face_road(side)
		var turn := chunk_index * 3 + (3 if side > 0.0 else 0)
		if canal:
			PlaceScenery._add_plane(root, "CanalSide", side * 4.0, side * WATER_X, chunk_length, 0.0, NatureFX.get_water_material("town"))
		# The row of houses, close together and never of one height.
		for i in 3:
			var at := Vector3(side * (12.9 + out + rng.randf_range(-0.3, 0.5)), 0.0, -chunk_length * (float(i) + 0.5) / 3.0)
			if it.get("green", false) and i == 1:
				_add(plan_of, "town_cypress", at + Vector3(-side * 1.2, 0.0, 1.0), 0.0, rng.randf_range(1.0, 1.3))
				_add(plan_of, "town_cypress", at + Vector3(side * 0.6, 0.0, -1.2), 0.0, rng.randf_range(1.1, 1.5))
				continue
			_add(plan_of, HOUSES[posmod(turn + i, HOUSES.size())], at, face, rng.randf_range(0.96, 1.08), rng.randf_range(0.90, 1.0))
		# Shops in front of them, a small thing beside each, a lamp and a cypress.
		var shops: Array = it["shops"]
		var small: Array = it["small"]
		for i in (1 if level == "low" else 2):
			var z := -chunk_length * (0.28 + 0.5 * float(i)) + (2.0 if side > 0.0 else 0.0)
			if arch_z < 0.0 and absf(z - arch_z) < 4.6:
				continue
			_add(plan_of, shops[posmod(turn + i, shops.size())], Vector3(side * (8.2 + out), 0.0, z), face)
			_add(plan_of, small[posmod(turn / 3 + i, small.size())], Vector3(side * (6.9 + out), 0.0, z - 3.5), face, 0.9)
		if arch_z >= 0.0 or absf(arch_z + 15.0) > 2.5:
			_add(plan_of, "town_lamp", Vector3(side * (5.0 + out), 0.0, -15.0), face, 1.15)
		_add(plan_of, "town_cypress", Vector3(side * (9.8 + out), 0.0, -chunk_length * 0.02), 0.0, rng.randf_range(0.9, 1.15))
		# The garden's canal drives its water wheels.
		if canal and it.get("green", false) and posmod(chunk_index + (2 if side > 0.0 else 0), 4) == 1:
			_add(plan_of, "town_wheel", Vector3(side * 7.0, 2.3, -chunk_length * 0.86), face, 0.95)
		if canal:
			_add(plan_of, "shapla", Vector3(side * rng.randf_range(4.6, 5.7), 0.02, -rng.randf() * chunk_length), rng.randf() * TAU)
			if posmod(chunk_index + (1 if side > 0.0 else 0), 3) == 0 and arch_z >= 0.0:
				_add(plan_of, "town_rowboat", Vector3(side * 5.5, -0.1, -chunk_length * 0.5), 0.0 if side > 0.0 else PI, 0.62)


## Where an arch may stand: never right over a letter card.
static func _free_z(gate_zs: Array, chunk_length: float) -> float:
	for z: float in [-chunk_length * 0.5, -chunk_length * 0.25, -chunk_length * 0.75]:
		if gate_zs.all(func(gate: float) -> bool: return absf(gate - z) >= 6.0):
			return z
	return 1.0


static func _add(plan_of: Dictionary, kind: String, at: Vector3, yaw: float, size: float = 1.0, shade: float = 1.0) -> void:
	PlaceScenery._add(plan_of, kind, at, yaw, size, shade)
