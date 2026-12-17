extends RefCounted
## WaterPlaces - the boat's two places in the adventure modes.
##
## বরিশালের পেয়ারা বাগান (guava): the boat glides down a canal between the
## raised orchard beds of Barishal's guava gardens. Guava trees heavy with
## fruit, narrow ditches of water between the beds, tin-roofed houses,
## floating-market boats piled with guavas, shapla lilies and water
## hyacinth, ducks, egrets on the mud, and now and then a bamboo sanko
## (footbridge) arching over the canal.
##
## সুনামগঞ্জের টাঙ্গুয়ার হাওর (haor): wide open water everywhere, lines of
## hijol trees standing in it, reeds, lilies, duck flocks, a raised island
## (kanda) with a homestead now and then, country boats and sail boats, and
## the blue hills of Meghalaya along the far side.
##
## The canal itself (x from -4 to 4, where the lanes are) is the chunk's
## own ground, turned into water by Chunk. Nothing here stands in the lanes:
## everything is at |x| > 3.4, so the boat never meets scenery, only the
## floating bumps that ListenExtras puts in a lane.

const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const WaterMeshes = preload("res://scripts/world/water_meshes.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")

const CANAL_HALF: float = 4.0
## The guava canal is wider than the lanes: open water out to here.
const GUAVA_WATER_X: float = 6.2
const GUAVA_BED_XS: Array[float] = [9.0, 13.0, 17.0, 21.0]
const GUAVA_DITCH_XS: Array[float] = [11.0, 15.0, 19.0]
const HAOR_FAR_X: float = 44.0
const HAOR_HILL_X: float = 120.0
const WATER_COLOR_CANAL: Color = Color(0.26, 0.42, 0.34)
const WATER_COLOR_HAOR: Color = Color(0.20, 0.44, 0.50)


## The water the boat's lanes float on (also used beside them).
static func water_material(place: String) -> Material:
	# Extreme's own water maps (Sundarbans canal, St Martin, ...) have their own water.
	if (load("res://scripts/extreme/extreme_maps.gd") as GDScript).call("is_water_scene", place):
		return (load("res://scripts/extreme/extreme_map_dress.gd") as GDScript).call("water_material", place)
	var kind: String = "canal" if place == "guava" else "haor"
	var material: Material = NatureFX.get_water_material(kind)
	if material == null:
		material = PlaceScenery._plain_material("water_%s" % kind, WATER_COLOR_CANAL if kind == "canal" else WATER_COLOR_HAOR, 0.25)
	return material


## Plans a guava-canal chunk. gate_zs: where the letter cards stand, so a
## sanko never hangs right over them.
static func plan_guava(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String, gate_zs: Array) -> void:
	var rich: bool = level != "low"
	var water: Material = water_material("guava")
	plan["clear"].append(PlaceScenery._rect(-GUAVA_WATER_X - 1.2, GUAVA_WATER_X + 1.2, 0.0, -chunk_length))
	for side: float in [-1.0, 1.0]:
		# Open water beside the lanes, then a muddy bank.
		PlaceScenery._add_plane(root, "CanalSide", side * CANAL_HALF, side * GUAVA_WATER_X, chunk_length, 0.0, water)
		var to_land: float = 0.0 if side < 0.0 else PI
		for z: float in [-chunk_length * 0.25, -chunk_length * 0.75]:
			PlaceScenery._add(plan, "bank_mud", Vector3(side * (GUAVA_WATER_X + 0.5), 0.0, z), to_land, 1.0, 1.0)

		# A homestead on this bank every few chunks, else orchard beds.
		var house_here: bool = posmod(chunk_index + (0 if side < 0.0 else 2), 4) == 0
		for i in GUAVA_BED_XS.size():
			var bed_x: float = GUAVA_BED_XS[i]
			if house_here and bed_x < 15.0:
				continue
			for half in 2:
				var z: float = -chunk_length * (0.25 + 0.5 * float(half))
				PlaceScenery._add(plan, "guava_bed", Vector3(side * bed_x, 0.0, z), 0.0, 1.0, randf_range(0.92, 1.0))
				if randf() < (0.85 if rich else 0.6):
					var tree_z: float = z + randf_range(-2.4, 2.4)
					var kind: String = "guava_tree"
					var roll: float = randf()
					if roll < 0.08:
						kind = "banana"
					elif roll < 0.12 and bed_x > 14.0:
						kind = "coconut"
					PlaceScenery._add(plan, kind, Vector3(side * bed_x + randf_range(-0.3, 0.3), 0.33, tree_z), randf() * TAU, randf_range(0.85, 1.1))
		for ditch_x: float in GUAVA_DITCH_XS:
			if house_here and ditch_x < 15.0:
				continue
			PlaceScenery._add_plane(root, "Ditch", side * (ditch_x - 0.5), side * (ditch_x + 0.5), chunk_length, 0.02, water)
		if house_here:
			var house_z: float = -chunk_length * 0.5 + randf_range(-2.0, 2.0)
			PlaceScenery._add(plan, "yard", Vector3(side * 10.6, 0.0, house_z), 0.0, 1.0)
			PlaceScenery._add(plan, "house_tin", Vector3(side * 11.0, 0.0, house_z), PlaceScenery._face_road(side), 1.0)
			PlaceScenery._add(plan, "coconut", Vector3(side * 8.0, 0.0, house_z - 4.5), randf() * TAU, 1.0)
			PlaceScenery._add(plan, "banana", Vector3(side * 8.6, 0.0, house_z + 4.2), randf() * TAU, 1.0)
			PlaceScenery._add(plan, "guava_tree", Vector3(side * 13.6, 0.0, house_z + 3.5), randf() * TAU, 1.0)

		# The water's edge: lilies, hyacinth, reeds and egrets.
		for i in randi_range(2, 4 if rich else 2):
			PlaceScenery._add(plan, "shapla", Vector3(side * randf_range(3.6, 5.8), 0.02, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.2))
		for i in randi_range(1, 2):
			PlaceScenery._add(plan, "hyacinth", Vector3(side * randf_range(4.6, 5.9), 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.7, 1.1))
		if randf() < 0.5:
			PlaceScenery._add(plan, "reeds", Vector3(side * randf_range(6.4, 7.0), 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.1))
		if randf() < 0.35:
			PlaceScenery._add(plan, "egret", Vector3(side * randf_range(6.5, 6.9), 0.03, PlaceScenery._z(chunk_length)), randf() * TAU, 1.0)

	# On the water: a duck flock, a floating-market boat tied by the bank.
	if randf() < 0.55:
		var duck_side: float = -1.0 if randf() < 0.5 else 1.0
		PlaceScenery._add(plan, "duck_flock", Vector3(duck_side * randf_range(4.4, 5.4), 0.0, PlaceScenery._z(chunk_length)), PI if randf() < 0.5 else 0.0, 1.0, 1.0)
	if posmod(chunk_index, 2) == 1:
		var boat_side: float = -1.0 if posmod(chunk_index, 4) == 1 else 1.0
		PlaceScenery._add(plan, "market_boat", Vector3(boat_side * 5.2, -0.05, PlaceScenery._z(chunk_length)), randf_range(-0.08, 0.08), 1.0, 1.0)

	# A sanko over the canal every few chunks, clear of the letter cards.
	if posmod(chunk_index, 3) == 1:
		var best_z: float = 1.0
		for candidate: float in [-chunk_length * 0.5, -chunk_length * 0.25, -chunk_length * 0.75]:
			var clear: bool = true
			for gate_z in gate_zs:
				if absf(float(gate_z) - candidate) < 6.0:
					clear = false
			if clear:
				best_z = candidate
				break
		if best_z <= 0.0:
			PlaceScenery._add(plan, "sanko", Vector3(0.0, 0.0, best_z), 0.0, 1.0, 1.0)


## Plans a Tanguar Haor chunk. The side terrain is water already (Chunk).
static func plan_haor(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var rich: bool = level != "low"
	var water: Material = water_material("haor")
	plan["clear"].append(PlaceScenery._rect(-60.0, 60.0, 0.0, -chunk_length))
	for side: float in [-1.0, 1.0]:
		PlaceScenery._add_plane(root, "HaorFar", side * HAOR_FAR_X, side * 260.0, chunk_length, -0.02, water)

		# Hijol trees standing in the water, in loose lines.
		for i in randi_range(3, 6 if rich else 3):
			var x: float = randf_range(7.5, 36.0)
			PlaceScenery._try_add(plan, "hijol", Vector3(side * x, 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.25), 3.0)
		for i in randi_range(1, 3):
			PlaceScenery._try_add(plan, "reeds", Vector3(side * randf_range(5.0, 16.0), 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.2), 1.0)
		for i in randi_range(2, 4 if rich else 2):
			PlaceScenery._add(plan, "shapla", Vector3(side * randf_range(3.8, 18.0), 0.02, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.3))
		if randf() < 0.6:
			PlaceScenery._add(plan, "hyacinth", Vector3(side * randf_range(4.6, 20.0), 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, randf_range(0.8, 1.3))
		if randf() < 0.45:
			PlaceScenery._add(plan, "duck_flock", Vector3(side * randf_range(4.6, 12.0), 0.0, PlaceScenery._z(chunk_length)), randf() * TAU, 1.0, 1.0)

	# A homestead on a raised island now and then.
	if posmod(chunk_index, 3) == 2:
		var side: float = -1.0 if posmod(chunk_index, 6) == 2 else 1.0
		var center := Vector3(side * randf_range(22.0, 28.0), 0.0, -chunk_length * 0.5)
		PlaceScenery._add(plan, "kanda", center, randf_range(-0.2, 0.2), 1.0, 1.0)
		PlaceScenery._add(plan, "house_tin", center + Vector3(side * 1.0, 0.78, 0.0), PlaceScenery._face_road(side), 1.0)
		PlaceScenery._add(plan, "banana", center + Vector3(-side * 3.0, 0.78, -2.0), randf() * TAU, 1.0)
		PlaceScenery._add(plan, "bamboo", center + Vector3(side * 3.6, 0.78, 2.0), randf() * TAU, 1.0)
		PlaceScenery._add(plan, "coconut", center + Vector3(-side * 2.6, 0.78, 2.5), randf() * TAU, 1.0)
		plan["occupied"].append(PlaceScenery._rect(center.x - 8.0, center.x + 8.0, center.z - 6.0, center.z + 6.0))

	# Country boats and a sail boat out on the haor.
	if randf() < 0.5:
		var boat_side: float = -1.0 if randf() < 0.5 else 1.0
		plan["boats"].append([Vector3(boat_side * randf_range(9.0, 24.0), -0.05, PlaceScenery._z(chunk_length)), randf() * TAU])
	if randf() < 0.35:
		var sail_side: float = -1.0 if randf() < 0.5 else 1.0
		PlaceScenery._add(plan, "sail_boat", Vector3(sail_side * randf_range(30.0, 70.0), -0.08, PlaceScenery._z(chunk_length)), PI * 0.5, randf_range(1.0, 1.3))

	# The blue hills of Meghalaya, far across the water on the left.
	var hill := MeshInstance3D.new()
	hill.name = "BlueHills"
	hill.mesh = WaterMeshes.get_mesh("blue_hill")
	hill.position = Vector3(-HAOR_HILL_X, -0.5, -chunk_length * 0.5)
	hill.rotation.y = PI
	hill.scale = Vector3(1.0, randf_range(0.9, 1.1), chunk_length / 24.0 + 0.05)
	hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(hill)
