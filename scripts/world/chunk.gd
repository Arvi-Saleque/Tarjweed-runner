extends Node3D
## Chunk — A single segment of the endless runner world.
## Creates its own ground, obstacles, decorations, and coins.

const ObstacleSpawnerScript = preload("res://scripts/world/obstacle_spawner.gd")
const DecorationSpawnerScript = preload("res://scripts/world/decoration_spawner.gd")
const CoinPatternScript = preload("res://scripts/world/coin_pattern.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const VillageSceneryScript = preload("res://scripts/world/village_scenery.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const WaterPlaces = preload("res://scripts/world/water_places.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const RoadFX = preload("res://scripts/world/road_fx.gd")
const TownRun = preload("res://scripts/world/town_run.gd")

## Marine Drive's paved road (the car's place).
const ASPHALT_COLOR: Color = Color(0.30, 0.31, 0.33)
const ROAD_LINE_WHITE: Color = Color(0.95, 0.95, 0.92)
const ROAD_LINE_YELLOW: Color = Color(0.98, 0.80, 0.22)
static var _road_materials: Dictionary = {}
static var _shared_meshes: Dictionary = {}

var chunk_index: int = 0
var chunk_length: float = 20.0
## Where the grass takes over from the earth road (|x|, metres).
const ROAD_EDGE: float = 3.9
var path_width: float = 8.0
var is_safe: bool = false
var _generator: Node3D = null  # Reference to WorldGenerator for shared resources


func setup(p_index: int, p_length: float, p_width: float, p_safe: bool, generator: Node3D) -> void:
	chunk_index = p_index
	chunk_length = p_length
	path_width = p_width
	is_safe = p_safe
	_generator = generator
	name = "Chunk_%d" % chunk_index

	_create_ground()
	_create_side_terrain()
	_create_path_edges()

	if not is_safe:
		_spawn_obstacles()

	VillageSceneryScript.mark_rivers(self)
	PaddyFieldScript.spawn_for_chunk(self, chunk_length)
	_spawn_decorations()
	VillageSceneryScript.spawn_for_chunk(self, chunk_length)
	_spawn_coins()


# --- Ground ---

func _create_ground() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1  # Ground layer
	ground.collision_mask = 0
	ground.name = "Ground"
	add_child(ground)

	# Collision shape
	var col_shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(path_width, 0.2, chunk_length)
	col_shape.shape = box_shape
	col_shape.position = Vector3(0, -0.1, -chunk_length / 2.0)
	ground.add_child(col_shape)

	# Visual mesh
	var road := _get_box(Vector3(path_width, 0.2, chunk_length))
	var road_at := Vector3(0, -0.1, -chunk_length / 2.0)
	# The earth road of this place; it melts into the land beside it.
	var road_material: Material = NatureMeshes.land_material(_land(), ROAD_EDGE) if not _is_cyber_theme() else _get_chunk_ground_material()

	# Adventure modes: the boat floats on a canal or the haor, the car
	# drives Marine Drive's paved road (AdventureMode).
	if ScenePlace.is_water_place():
		# (A little wider and higher than its place, or the seam to the bank shows as a line.)
		_put(_get_box(Vector3(path_width + 0.12, 0.2, chunk_length)), WaterPlaces.water_material(ScenePlace.current_place()), [road_at + Vector3(0, -0.015, 0)])
		return
	if ScenePlace.is_town() and not TownRun.on_coast():
		_put(road, RoadFX.street(), [road_at])
		return
	if AdventureMode.paved_road():
		_put(road, RoadFX.asphalt(), [road_at])
		_create_paved_lines()
		_create_kerbs_and_verge()
		return

	_put(road, road_material, [road_at])
	# Add layered visual details so the road reads as a custom authored runner track.
	_create_road_surface_details()
	_create_lane_markers()
	if _is_cyber_theme():
		_create_cyber_track_accents()


## White dashes between the lanes and a yellow line along each edge.
func _create_paved_lines() -> void:
	var white := _road_material("white", ROAD_LINE_WHITE)
	var yellow := _road_material("yellow", ROAD_LINE_YELLOW)
	var dashes: Array = []
	for x: float in [-1.0, 1.0]:
		var z := -1.5
		while z > -chunk_length:
			dashes.append(Vector3(x, 0.006, z))
			z -= 5.0
	_put(_get_box(Vector3(0.12, 0.01, 2.0)), white, dashes)
	_put(_get_box(Vector3(0.14, 0.01, chunk_length)), yellow,
		[Vector3(-3.55, 0.006, -chunk_length / 2.0), Vector3(3.55, 0.006, -chunk_length / 2.0)])


## Marine Drive: red-and-white kerbs on both edges and a grass verge with
## flower beds on the hill side (BenchmarkScenery dresses it).
func _create_kerbs_and_verge() -> void:
	var kerb_x := path_width * 0.5 + 0.12
	_put(_get_box(Vector3(0.32, 0.18, chunk_length)), RoadFX.kerb(),
		[Vector3(-kerb_x, 0.0, -chunk_length / 2.0), Vector3(kerb_x, 0.0, -chunk_length / 2.0)])
	if not _shared_meshes.has("verge"):
		var plane := PlaneMesh.new()
		plane.size = Vector2(11.0, chunk_length)
		_shared_meshes["verge"] = plane
	_put(_shared_meshes["verge"], RoadFX.verge(), [Vector3(-(path_width * 0.5 + 0.28 + 5.5), 0.012, -chunk_length / 2.0)])


## Copies of a road piece at `spots`, drawn together with every other
## chunk's (WorldBatch).
func _put(mesh: Mesh, material: Material, spots: Array) -> void:
	var places: Array = []
	for spot: Vector3 in spots:
		places.append(Transform3D(Basis.IDENTITY, spot))
	(_generator.get("batch") as Node3D).call("add", self, mesh, material, false, places)


## One box mesh per size, shared by every chunk.
static func _get_box(box_size: Vector3) -> BoxMesh:
	if not _shared_meshes.has(box_size):
		var box := BoxMesh.new()
		box.size = box_size
		_shared_meshes[box_size] = box
	return _shared_meshes[box_size]


static func _road_material(key: String, color: Color) -> StandardMaterial3D:
	if _road_materials.has(key):
		return _road_materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	_road_materials[key] = material
	return material


## Pale dashes between the three lanes, worn into the earth.
func _create_lane_markers() -> void:
	var marker_material: StandardMaterial3D = null
	if _generator and _generator.get("lane_marker_material"):
		marker_material = _generator.lane_marker_material
	var dashes: Array = []
	for x: float in [-1.0, 1.0]:
		for k in int(chunk_length / 4.0):
			dashes.append(Vector3(x, 0.005, -1.4 - 4.0 * float(k)))
	_put(_get_box(Vector3(0.12, 0.01, 1.5)), marker_material, dashes)


func _create_road_surface_details() -> void:
	var detail_material: StandardMaterial3D = null
	var patch_material: StandardMaterial3D = null
	if _generator:
		detail_material = _generator.get("road_detail_material")
		patch_material = _generator.get("road_patch_material")

	if _uses_single_full_road():
		return

	# Central worn strip keeps the track feeling intentional and helps camera framing.
	var center_strip := MeshInstance3D.new()
	var center_mesh := BoxMesh.new()
	center_mesh.size = Vector3(path_width * 0.42, 0.02, chunk_length)
	if detail_material:
		center_mesh.material = detail_material
	center_strip.mesh = center_mesh
	center_strip.position = Vector3(0.0, 0.01, -chunk_length / 2.0)
	center_strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(center_strip)

	# Shoulder strips make the custom road feel finished and more readable.
	for side in [-1.0, 1.0]:
		var shoulder := MeshInstance3D.new()
		var shoulder_mesh := BoxMesh.new()
		shoulder_mesh.size = Vector3(0.55, 0.03, chunk_length)
		if patch_material:
			shoulder_mesh.material = patch_material
		shoulder.mesh = shoulder_mesh
		shoulder.position = Vector3(side * (path_width * 0.5 - 0.4), 0.012, -chunk_length / 2.0)
		shoulder.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shoulder)

	# Rotate between a few subtle chunk accents so the road is controlled but not flat.
	match chunk_index % 3:
		1:
			_create_road_patch(Vector3(0.0, 0.014, -chunk_length * 0.28), Vector3(path_width * 0.34, 0.028, 2.8), patch_material)
			_create_road_patch(Vector3(path_width * 0.18, 0.014, -chunk_length * 0.66), Vector3(1.2, 0.028, 2.2), detail_material)
		2:
			_create_road_patch(Vector3(-path_width * 0.18, 0.014, -chunk_length * 0.46), Vector3(1.4, 0.028, 3.0), patch_material)
			_create_road_patch(Vector3(path_width * 0.16, 0.014, -chunk_length * 0.78), Vector3(1.0, 0.028, 1.8), detail_material)
		_:
			_create_road_patch(Vector3(0.0, 0.014, -chunk_length * 0.54), Vector3(path_width * 0.26, 0.028, 1.9), detail_material)


func _create_road_patch(pos: Vector3, size: Vector3, material: StandardMaterial3D) -> void:
	var patch := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	if material:
		mesh.material = material
	patch.mesh = mesh
	patch.position = pos
	patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(patch)


func _create_cyber_track_accents() -> void:
	var rail_material := StandardMaterial3D.new()
	rail_material.albedo_color = Color(0.05, 0.12, 0.18, 1.0)
	rail_material.roughness = 0.18
	rail_material.metallic = 0.55
	rail_material.emission_enabled = true
	rail_material.emission = Color(0.12, 0.86, 1.0, 1.0)
	rail_material.emission_energy_multiplier = 1.2

	var pulse_material := StandardMaterial3D.new()
	pulse_material.albedo_color = Color(0.14, 0.24, 0.36, 0.96)
	pulse_material.roughness = 0.08
	pulse_material.metallic = 0.4
	pulse_material.emission_enabled = true
	pulse_material.emission = Color(0.86, 0.22, 1.0, 1.0)
	pulse_material.emission_energy_multiplier = 1.6

	var guide_material := StandardMaterial3D.new()
	guide_material.albedo_color = Color(0.08, 0.16, 0.26, 0.96)
	guide_material.roughness = 0.06
	guide_material.metallic = 0.45
	guide_material.emission_enabled = true
	guide_material.emission = Color(0.16, 0.94, 1.0, 1.0)
	guide_material.emission_energy_multiplier = 0.9

	var magenta_material := StandardMaterial3D.new()
	magenta_material.albedo_color = Color(0.18, 0.10, 0.26, 0.96)
	magenta_material.roughness = 0.05
	magenta_material.metallic = 0.42
	magenta_material.emission_enabled = true
	magenta_material.emission = Color(0.92, 0.24, 1.0, 1.0)
	magenta_material.emission_energy_multiplier = 1.85

	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(0.10, 0.05, chunk_length)
		rail_mesh.material = rail_material
		rail.mesh = rail_mesh
		rail.position = Vector3(side * (path_width * 0.5 - 0.18), 0.06, -chunk_length / 2.0)
		rail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rail)

		var outer_guard := MeshInstance3D.new()
		var outer_mesh := BoxMesh.new()
		outer_mesh.size = Vector3(0.18, 0.10, chunk_length)
		outer_mesh.material = guide_material
		outer_guard.mesh = outer_mesh
		outer_guard.position = Vector3(side * (path_width * 0.5 + 0.42), -0.01, -chunk_length / 2.0)
		outer_guard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(outer_guard)

	var pulse_count: int = int(chunk_length / 4.0)
	for idx in pulse_count:
		var pulse := MeshInstance3D.new()
		var pulse_mesh := BoxMesh.new()
		pulse_mesh.size = Vector3(path_width * 0.18, 0.028, 0.55)
		pulse_mesh.material = pulse_material
		pulse.mesh = pulse_mesh
		pulse.position = Vector3(0.0, 0.03, -(idx * 4.0) - 2.0)
		pulse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(pulse)

		var side_pad := MeshInstance3D.new()
		var side_mesh := BoxMesh.new()
		side_mesh.size = Vector3(0.42, 0.024, 0.65)
		side_mesh.material = rail_material
		side_pad.mesh = side_mesh
		side_pad.position = Vector3(path_width * 0.24 * (-1.0 if idx % 2 == 0 else 1.0), 0.026, -(idx * 4.0) - 2.0)
		side_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(side_pad)

	for lane_idx in GameManager.LANE_COUNT:
		var lane_x: float = GameManager.LANE_POSITIONS[lane_idx]
		for seg in 4:
			var lane_flow := MeshInstance3D.new()
			var flow_mesh := BoxMesh.new()
			flow_mesh.size = Vector3(0.18, 0.018, 1.3)
			flow_mesh.material = guide_material if (seg + lane_idx + chunk_index) % 2 == 0 else pulse_material
			lane_flow.mesh = flow_mesh
			lane_flow.position = Vector3(lane_x, 0.016, -(seg * 4.4) - 2.6)
			lane_flow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(lane_flow)

	if chunk_index % 2 == 0:
		for z_sign in [-1.0, 1.0]:
			var gate := MeshInstance3D.new()
			var gate_mesh := BoxMesh.new()
			gate_mesh.size = Vector3(path_width - 0.6, 0.04, 0.24)
			gate_mesh.material = magenta_material if z_sign > 0.0 else guide_material
			gate.mesh = gate_mesh
			gate.position = Vector3(0.0, 0.042, -chunk_length * (0.28 if z_sign > 0.0 else 0.74))
			gate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(gate)

	if chunk_index % 3 == 0:
		for side in [-1.0, 1.0]:
			for z_idx in 3:
				var node := MeshInstance3D.new()
				var node_mesh := BoxMesh.new()
				node_mesh.size = Vector3(0.22, 0.10, 0.22)
				node_mesh.material = magenta_material if z_idx == 1 else guide_material
				node.mesh = node_mesh
				node.position = Vector3(side * (path_width * 0.5 - 0.46), 0.10, -(z_idx * 5.0) - 4.0)
				node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(node)


## Whose earth this chunk has (NatureMeshes.LANDS).
func _land() -> String:
	if SundarbansZone.is_zone(chunk_index):
		return "sundarbans"
	var place: String = ScenePlace.current_place()
	if ScenePlace.is_town():
		return "town_green" if TownRun.look(AdventureMode.town()).get("green", false) else "town"
	return place if NatureMeshes.LANDS.has(place) else "village"


func _create_side_terrain() -> void:
	if not _generator:
		return
	var terrain_width: float = 40.0
	var material: Material = NatureMeshes.land_material(_land(), 0.0 if AdventureMode.paved_road() else ROAD_EDGE)
	if ScenePlace.is_water_place() or ScenePlace.is_town():
		material = NatureMeshes.land_material(_land())
	if ScenePlace.current_place() == ScenePlace.PLACE_HAOR or ScenePlace.is_water_place() and ScenePlace.is_town() and TownRun.on_coast():
		material = WaterPlaces.water_material(ScenePlace.current_place())
	var x := path_width / 2.0 + terrain_width / 2.0
	_put(_get_box(Vector3(terrain_width, 0.18, chunk_length)), material,
		[Vector3(-x, -0.11, -chunk_length / 2.0), Vector3(x, -0.11, -chunk_length / 2.0)])


func _create_path_edges() -> void:
	if not _generator:
		return
	if ScenePlace.is_town() and TownRun.on_coast():
		return   # (sand on both sides, or open water)
	if ScenePlace.is_town():
		# The kerb of the street, or the edge of the quay (its foot in the water).
		var quay := ScenePlace.is_water_place()
		var x := TownRun.WATER_X + 0.35 if quay else path_width * 0.5 + 0.18
		_put(_get_box(Vector3(0.7 if quay else 0.36, 0.5, chunk_length)), RoadFX.kerbstone(),
			[Vector3(-x, 0.02 if quay else -0.13, -chunk_length / 2.0), Vector3(x, 0.02 if quay else -0.13, -chunk_length / 2.0)])
		return
	if not _is_cyber_theme() and not AdventureMode.paved_road():
		return   # no hard line: the road ends in ragged grass
	_put(_get_box(Vector3(0.15, 0.24, chunk_length)), _generator.get("path_edge_material"),
		[Vector3(-path_width / 2.0, -0.08, -chunk_length / 2.0), Vector3(path_width / 2.0, -0.08, -chunk_length / 2.0)])


func _is_cyber_theme() -> bool:
	return _generator != null and _generator.get("theme_id") == "cyberprank"


func _uses_single_full_road() -> bool:
	return _generator != null and _generator.get("theme_id") == "nature"


func _get_chunk_ground_material() -> StandardMaterial3D:
	if _generator and _generator.get("ground_material"):
		return _generator.ground_material
	return null


# --- Obstacles ---

func _spawn_obstacles() -> void:
	var ObstacleSpawner: GDScript = ObstacleSpawnerScript
	if ObstacleSpawner:
		ObstacleSpawner.call("spawn_obstacles", self, chunk_length, _generator)


# --- Decorations ---

func _spawn_decorations() -> void:
	var DecorationSpawner: GDScript = DecorationSpawnerScript
	if DecorationSpawner:
		DecorationSpawner.call("spawn_decorations", self, chunk_length, path_width, _generator)


# --- Coins ---

func _spawn_coins() -> void:
	if is_safe and chunk_index == 0:
		return  # No coins on the very first chunk

	# No coins on chunks with a river
	if _has_river():
		return

	# 45% chance this chunk gets coins
	if randf() > 0.45:
		return

	var CoinPattern: GDScript = CoinPatternScript
	if not CoinPattern:
		return

	# Gather obstacle Z positions on this chunk (local space)
	var obstacle_zs: Array[float] = _get_obstacle_z_positions()

	# Pick a random lane for the coin pattern
	var lane_idx: int = randi() % GameManager.LANE_COUNT

	# Pick a pattern based on difficulty
	var pattern: int = CoinPattern.call("pick_random_pattern", GameManager.difficulty_multiplier)

	# Start position within chunk — must be at least 20m from any obstacle
	var start_z: float = randf_range(-3.0, -(chunk_length - 6.0))

	# Check if start_z is within 20m of any obstacle on this chunk
	for obs_z: float in obstacle_zs:
		if absf(start_z - obs_z) < 20.0:
			return  # Too close to an obstacle, skip coins entirely

	var start_pos := Vector3(0, 0, start_z)
	CoinPattern.call("spawn_pattern", self, pattern, start_pos, lane_idx, _generator)


func _is_coin_line_clear(start_z: float, count: int, spacing: float, blocked_zs: Array[float], clearance: float) -> bool:
	for i in count:
		var coin_z := start_z - float(i) * spacing
		for blocked_z: float in blocked_zs:
			if absf(coin_z - blocked_z) < clearance:
				return false
	return true


func _get_obstacle_z_positions() -> Array[float]:
	## Collect the local Z positions of all obstacles and quiz obstacles on this chunk.
	var positions: Array[float] = []
	for child in get_children():
		if child.is_in_group("river_crossings") or child.is_in_group("listen_gate_rows"):
			positions.append(child.position.z)
	return positions


func _has_river() -> bool:
	for child in get_children():
		if child.is_in_group("river_crossings"):
			return true
	return false
