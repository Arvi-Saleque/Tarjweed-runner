extends RefCounted
## BenchmarkScenery - the art-kit dressing for the two visual benchmark
## places: Cox's Bazar Marine Drive (car) and Tanguar Haor (boat).
##
## Only these two places use it for now, so an unfinished look never spreads
## to the rest of the game (docs/art-direction.md). Everything here is a plan
## item, so it is drawn with one MultiMesh per kind per chunk.

const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const JumpingFish = preload("res://scripts/world/jumping_fish.gd")

## Marine Drive keeps the sea on the right, the hills on the left.
const KERB_X: float = 3.95


static func plan_marine_drive(plan: Dictionary, chunk_index: int, chunk_length: float, level: String) -> void:
	var land: float = -PlaceScenery.SEA_SIDE
	var sea: float = PlaceScenery.SEA_SIDE
	var rich: bool = level != "low"

	# The palm avenue: tall coconut palms in a steady row on the land side,
	# a looser row on the sand side, the way the real road looks.
	var z: float = -randf_range(0.5, 3.0)
	while z > -chunk_length:
		var kind: String = ["kit_palm_tall", "kit_palm_bend", "kit_palm_tall", "kit_palm_short"][randi() % 4]
		PlaceScenery._add(plan, kind, Vector3(land * randf_range(6.8, 7.6), 0.0, z), randf() * TAU, randf_range(0.85, 1.05))
		z -= randf_range(7.5, 9.5)
	z = -randf_range(2.0, 6.0)
	while z > -chunk_length:
		PlaceScenery._try_add(plan, ["kit_palm_bend", "kit_palm_short"][randi() % 2], Vector3(sea * randf_range(6.0, 8.5), 0.0, z), randf() * TAU, randf_range(0.85, 1.05), 1.2)
		z -= randf_range(8.0, 12.0)

	# Flower bed along the land kerb: bushes with flowers between them.
	z = -randf_range(0.0, 1.5)
	while z > -chunk_length:
		var bush: String = ["kit_bush_b", "kit_bush_leafy", "kit_bush_leafy"][randi() % 3]
		PlaceScenery._add(plan, bush, Vector3(land * randf_range(4.9, 5.5), 0.0, z), randf() * TAU, randf_range(0.65, 0.95))
		if rich:
			var flower: String = ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple", "kit_flower_b"][randi() % 4]
			for i in 3:
				PlaceScenery._add(plan, flower, Vector3(land * randf_range(4.5, 5.9), 0.0, z - randf_range(0.6, 2.0)), randf() * TAU, randf_range(0.8, 1.2))
		z -= randf_range(2.4, 3.4)
	if rich:
		for i in 6:
			PlaceScenery._add(plan, "kit_grass", Vector3(land * randf_range(4.4, 9.0), 0.0, -randf() * chunk_length), randf() * TAU, randf_range(0.8, 1.4))

	# Behind the palms: a green slope with round trees, a flame-red
	# krishnachura now and then, and rocks where the hill meets the road.
	for i in (5 if rich else 3):
		var tree: String = ["kit_round_tree_a", "kit_round_tree_b", "kit_round_tree_a", "kit_tree_small"][randi() % 4]
		PlaceScenery._try_add(plan, tree, Vector3(land * randf_range(10.0, 22.0), 0.0, -randf() * chunk_length), randf() * TAU, randf_range(0.85, 1.15), 3.0)
	if posmod(chunk_index, 2) == 0:
		var bloom: String = "kit_krishnachura" if posmod(chunk_index, 4) == 0 else "kit_radhachura"
		PlaceScenery._try_add(plan, bloom, Vector3(land * randf_range(9.5, 12.0), 0.0, -randf_range(4.0, chunk_length - 4.0)), randf() * TAU, randf_range(0.9, 1.05), 3.0)
	for i in 2:
		var rock: String = ["kit_rock_large_a", "kit_rock_large_c", "kit_rock_small", "kit_rock_5"][randi() % 4]
		PlaceScenery._try_add(plan, rock, Vector3(land * randf_range(8.0, 14.0), 0.0, -randf() * chunk_length), randf() * TAU, randf_range(0.8, 1.3), 1.0)
	if posmod(chunk_index, 3) == 1:
		# A cliff of the Himchari hills, far back.
		PlaceScenery._add(plan, ["kit_rock_1", "kit_rock_3"][randi() % 2], Vector3(land * randf_range(30.0, 38.0), -0.6, -randf() * chunk_length), randf() * TAU, randf_range(1.4, 2.0))

	# Sand side: a driftwood log and small rocks.
	if randf() < 0.5:
		PlaceScenery._try_add(plan, "kit_log", Vector3(sea * randf_range(9.0, 15.0), 0.0, -randf() * chunk_length), randf() * TAU, randf_range(1.2, 1.6), 1.0)
	add_clouds(plan, chunk_index, chunk_length)


## Big soft clouds, high and far, a couple per chunk.
static func add_clouds(plan: Dictionary, chunk_index: int, chunk_length: float) -> void:
	if posmod(chunk_index, 2) != 0:
		return
	for side: float in [-1.0, 1.0]:
		var kind: String = ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][randi() % 4]
		var x: float = side * randf_range(45.0, 120.0)
		var y: float = randf_range(26.0, 42.0)
		PlaceScenery._add(plan, kind, Vector3(x, y, -randf() * chunk_length), randf_range(-0.4, 0.4), randf_range(2.2, 3.6), 1.0)


## Tanguar Haor: water lilies with pink shapla on the open water, reeds and
## hijal trees on the little islands, the Meghalaya hills far behind.
static func plan_haor(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var rich: bool = level != "low"
	# A fish or two leaping out of the water beside the boat.
	for i in (randi_range(1, 2) if rich else randi_range(0, 1)):
		var fish := Node3D.new()
		fish.name = "JumpingFish"
		fish.set_script(JumpingFish)
		var side: float = -1.0 if randf() < 0.5 else 1.0
		fish.position = Vector3(side * randf_range(4.2, 10.0), 0.0, -randf() * chunk_length)
		fish.rotation.y = randf_range(-0.6, 0.6) + (PI if randf() < 0.5 else 0.0)
		root.add_child(fish)
	# Lily pads on both sides of the boat lanes, in loose clusters.
	for side: float in [-1.0, 1.0]:
		for c in (3 if rich else 2):
			var cx: float = side * randf_range(4.6, 14.0)
			var cz: float = -randf() * chunk_length
			for i in (6 if rich else 4):
				var kind: String = "kit_lily_large" if randf() < 0.55 else "kit_lily_small"
				PlaceScenery._add(plan, kind, Vector3(cx + randf_range(-1.6, 1.6), 0.0, cz + randf_range(-1.6, 1.6)), randf() * TAU, randf_range(0.8, 1.3))
			# An open pink shapla (water lily) in most clusters.
			if randf() < 0.75:
				PlaceScenery._add(plan, "kit_shapla", Vector3(cx + randf_range(-1.0, 1.0), 0.02, cz + randf_range(-1.0, 1.0)), randf() * TAU, randf_range(0.22, 0.3))
	add_clouds(plan, chunk_index, chunk_length)
