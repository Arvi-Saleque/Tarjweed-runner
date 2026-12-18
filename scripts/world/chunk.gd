extends Node3D
## Chunk — A single segment of the endless runner world.
## Creates its own ground, obstacles, decorations, and coins.

const ObstacleSpawnerScript = preload("res://scripts/world/obstacle_spawner.gd")
const DecorationSpawnerScript = preload("res://scripts/world/decoration_spawner.gd")
const CoinPatternScript = preload("res://scripts/world/coin_pattern.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const VillageSceneryScript = preload("res://scripts/world/village_scenery.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const WaterPlaces = preload("res://scripts/world/water_places.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const RoadFX = preload("res://scripts/world/road_fx.gd")
const ExtremeMapDress = preload("res://scripts/extreme/extreme_map_dress.gd")

## Marine Drive's paved road (the car's place).
const ASPHALT_COLOR: Color = Color(0.30, 0.31, 0.33)
const ROAD_LINE_WHITE: Color = Color(0.95, 0.95, 0.92)
const ROAD_LINE_YELLOW: Color = Color(0.98, 0.80, 0.22)
static var _road_materials: Dictionary = {}

var chunk_index: int = 0
var chunk_length: float = 20.0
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

	# Extreme's own maps (padma, sajek...) dress themselves (ExtremeMapDress).
	var place: String = ScenePlace.current_place()
	if GameManager.is_extreme_mode() and ExtremeMapDress.handles(place):
		if not ExtremeMapDress.is_sky(place):
			_create_ground()
			_create_path_edges()
		ExtremeMapDress.ground(self, place, chunk_length, path_width)
		if not is_safe:
			_spawn_obstacles()
		ExtremeMapDress.dress(self, place, chunk_length)
		return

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
	var mesh_inst := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = Vector3(path_width, 0.2, chunk_length)
	var ground_material: StandardMaterial3D = _get_chunk_ground_material()
	if ground_material:
		box_mesh.material = ground_material
	mesh_inst.mesh = box_mesh
	# Medium/High nature: a hand-painted earth village road (NatureFX).
	var road_fx: Material = NatureFX.get_road_material()
	if road_fx != null:
		mesh_inst.material_override = road_fx
	mesh_inst.position = Vector3(0, -0.1, -chunk_length / 2.0)
	mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground.add_child(mesh_inst)

	# Adventure modes: the boat floats on a canal or the haor, the car
	# drives Marine Drive's paved road (AdventureMode).
	if ScenePlace.is_water_place():
		mesh_inst.material_override = WaterPlaces.water_material(ScenePlace.current_place())
		mesh_inst.position.y = -0.12
		return
	if AdventureMode.paved_road():
		mesh_inst.material_override = RoadFX.asphalt()
		_create_paved_lines()
		_create_kerbs_and_verge()
		return

	# Add layered visual details so the road reads as a custom authored runner track.
	_create_road_surface_details()
	_create_lane_markers()
	if _is_cyber_theme():
		_create_cyber_track_accents()


## White dashes between the lanes and a yellow line along each edge.
func _create_paved_lines() -> void:
	var white := _road_material("white", ROAD_LINE_WHITE)
	var yellow := _road_material("yellow", ROAD_LINE_YELLOW)
	var dash := BoxMesh.new()
	dash.size = Vector3(0.12, 0.01, 2.0)
	dash.material = white
	for x: float in [-1.0, 1.0]:
		var z := -1.5
		while z > -chunk_length:
			var piece := MeshInstance3D.new()
			piece.mesh = dash
			piece.position = Vector3(x, 0.006, z)
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(piece)
			z -= 5.0
	var edge := BoxMesh.new()
	edge.size = Vector3(0.14, 0.01, chunk_length)
	edge.material = yellow
	for x: float in [-3.55, 3.55]:
		var line := MeshInstance3D.new()
		line.mesh = edge
		line.position = Vector3(x, 0.006, -chunk_length / 2.0)
		line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(line)


## Marine Drive: red-and-white kerbs on both edges and a grass verge with
## flower beds on the hill side (BenchmarkScenery dresses it).
func _create_kerbs_and_verge() -> void:
	var kerb_mesh := BoxMesh.new()
	kerb_mesh.size = Vector3(0.32, 0.18, chunk_length)
	kerb_mesh.material = RoadFX.kerb()
	for x: float in [-path_width * 0.5 - 0.12, path_width * 0.5 + 0.12]:
		var kerb := MeshInstance3D.new()
		kerb.name = "Kerb"
		kerb.mesh = kerb_mesh
		kerb.position = Vector3(x, 0.0, -chunk_length / 2.0)
		kerb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(kerb)
	var verge_mesh := PlaneMesh.new()
	verge_mesh.size = Vector2(11.0, chunk_length)
	verge_mesh.material = RoadFX.verge()
	var verge := MeshInstance3D.new()
	verge.name = "Verge"
	verge.mesh = verge_mesh
	verge.position = Vector3(-(path_width * 0.5 + 0.28 + 5.5), 0.012, -chunk_length / 2.0)
	verge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(verge)


static func _road_material(key: String, color: Color) -> StandardMaterial3D:
	if _road_materials.has(key):
		return _road_materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	_road_materials[key] = material
	return material


func _create_lane_markers() -> void:
	var marker_material: StandardMaterial3D = null
	if _generator and _generator.get("lane_marker_material"):
		marker_material = _generator.lane_marker_material

	for lane_x: float in GameManager.LANE_POSITIONS:
		var marker := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.06, 0.01, chunk_length)
		if marker_material:
			mesh.material = marker_material
		marker.mesh = mesh
		marker.position = Vector3(lane_x, 0.005, -chunk_length / 2.0)
		marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(marker)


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


func _create_side_terrain() -> void:
	if not _generator:
		return
	var terrain_width: float = 40.0
	for side in [-1.0, 1.0]:
		var terrain := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(terrain_width, 0.18, chunk_length)
		if _generator.get("grass_material"):
			mesh.material = _generator.grass_material
		terrain.mesh = mesh
		# Medium/High nature: hand-painted grass (NatureFX).
		var grass_fx: Material = NatureFX.get_grass_material()
		# Letters places: sand at the beach, earth at the fair (ScenePlace).
		var place_ground: Material = NatureFX.get_place_ground_material(ScenePlace.current_place())
		if place_ground != null:
			grass_fx = place_ground
		if ScenePlace.current_place() == ScenePlace.PLACE_HAOR:
			grass_fx = WaterPlaces.water_material(ScenePlace.PLACE_HAOR)
		if grass_fx != null:
			terrain.material_override = grass_fx
		terrain.position = Vector3(side * (path_width / 2.0 + terrain_width / 2.0), -0.11, -chunk_length / 2.0)
		terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(terrain)


func _create_path_edges() -> void:
	if not _generator:
		return
	if ScenePlace.is_water_place():
		return
	for side in [-1.0, 1.0]:
		var edge := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.15, 0.24, chunk_length)
		if _generator.get("path_edge_material"):
			mesh.material = _generator.path_edge_material
		edge.mesh = mesh
		edge.position = Vector3(side * path_width / 2.0, -0.08, -chunk_length / 2.0)
		edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(edge)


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

	if GameManager.is_pronunciation_mode():
		_spawn_pronunciation_ground_coins()
		return

	# Extreme places its own coins in the free lanes, clear of the hazards.
	if GameManager.is_extreme_mode():
		return

	# No coins on chunks with a giant rock
	if _has_giant_rock():
		return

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


func _spawn_pronunciation_ground_coins() -> void:
	if randf() > 0.85:
		return

	var CoinPattern: GDScript = CoinPatternScript
	if not CoinPattern:
		return

	var obstacle_zs: Array[float] = _get_obstacle_z_positions()
	var used_zs: Array[float] = []
	var line_count: int = 2 if randf() < 0.45 else 1

	for line_idx in line_count:
		var coin_count: int = randi_range(5, 6)
		var spacing: float = 2.0
		var latest_start_z: float = -3.0
		var earliest_start_z: float = -(chunk_length - 2.0 - float(coin_count - 1) * spacing)
		var placed := false

		for attempt in 8:
			var start_z: float = randf_range(earliest_start_z, latest_start_z)
			if not _is_coin_line_clear(start_z, coin_count, spacing, obstacle_zs, 8.0):
				continue
			if not _is_coin_line_clear(start_z, coin_count, spacing, used_zs, 4.0):
				continue

			var lane_idx: int = randi() % GameManager.LANE_COUNT
			CoinPattern.call(
				"spawn_ground_line",
				self,
				Vector3(0.0, 0.0, start_z),
				lane_idx,
				_generator,
				coin_count,
				spacing
			)
			used_zs.append(start_z)
			placed = true
			break

		if not placed:
			continue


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
		if child.is_in_group("obstacles") or child.is_in_group("quiz_obstacles") or child.is_in_group("pronunciation_target_rows") or child.is_in_group("giant_rocks") or child.is_in_group("river_crossings") or child.is_in_group("listen_gate_rows"):
			positions.append(child.position.z)
	return positions


func _has_giant_rock() -> bool:
	for child in get_children():
		if child.is_in_group("giant_rocks"):
			return true
	return false


func _has_river() -> bool:
	for child in get_children():
		if child.is_in_group("river_crossings"):
			return true
	return false
