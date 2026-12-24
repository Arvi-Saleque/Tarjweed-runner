extends RefCounted
## PaddyField - Bangladesh village rice fields beside the road (nature theme).
##
## Each side of a chunk gets two plots (half a chunk long each) between the road
## and the tree line, framed by raised earth ridges ("ail") with a grassy top.
## Some plots are flooded with young rice, others green or ripening gold.
##
## Cost is kept low for phones:
## - every mesh, material and rice MultiMesh is built once and shared by all chunks,
## - one ridge mesh per side (vertex colours, one draw call),
## - rice stands in rows (NatureMeshes), one draw per crop for all fields,
##   hidden beyond a short distance,
## - nothing here casts shadows or has collision.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

const FIELD_X_MIN: float = 5.4
const FIELD_X_MAX: float = 14.8
const PLOTS_PER_CHUNK: int = 2
const RIDGE_WIDTH: float = 0.42
const RIDGE_HEIGHT: float = 0.20
const RIDGE_SINK: float = 0.06
const BASE_TOP_Y: float = 0.03
const BASE_THICKNESS: float = 0.06

## Crop colours: young green, deep green, ripening gold.
const CROP_COLORS: Array[Color] = [
	Color(0.47, 0.79, 0.23),
	Color(0.31, 0.63, 0.17),
	Color(0.86, 0.74, 0.30),
]
const CROP_WEIGHTS: Array[float] = [0.30, 0.42, 0.28]
const FLOODED_CHANCE: float = 0.24
const WATER_COLOR: Color = Color(0.36, 0.52, 0.49)
const RIDGE_SIDE_COLOR: Color = Color(0.60, 0.46, 0.31)
const RIDGE_TOP_COLOR: Color = Color(0.40, 0.60, 0.22)

## The model of each crop, and how far away it is still drawn.
const CROP_MODELS: Array[String] = ["rice_a", "rice_a", "rice_b"]
const RICE_DENSITY: Dictionary = {
	"low": {"range": 48.0},
	"medium": {"range": 65.0},
	"high": {"range": 85.0},
}

static var _ridge_mesh: ArrayMesh = null
static var _ridge_material: StandardMaterial3D = null
static var _rice_material: StandardMaterial3D = null
static var _base_meshes: Dictionary = {}


## Whether this side of this chunk is a rice field. Every few chunks one side
## keeps the old grove look so the road doesn't feel like one endless field.
## The Sundarbans stretch has no fields at all.
static func has_field(chunk_index: int, side: float) -> bool:
	if not GameManager.is_nature_theme():
		return false
	if SundarbansZone.is_zone(chunk_index):
		return false
	if not ScenePlace.has_paddy():
		return false
	var cycle: int = posmod(chunk_index, 7)
	if side < 0.0:
		return cycle != 3
	return cycle != 5


## Same as has_field, but a chunk with a river crossing gets no field: the
## river carries on through the land beside the road instead (VillageScenery).
static func has_field_for(chunk: Node3D, side: float) -> bool:
	if chunk.has_meta("village_river_zs") and not (chunk.get_meta("village_river_zs") as Array).is_empty():
		return false
	return has_field(int(chunk.get("chunk_index")), side)


static func spawn_for_chunk(chunk: Node3D, chunk_length: float) -> void:
	var chunk_index: int = int(chunk.get("chunk_index"))
	var level: String = GraphicsSettings.get_level()
	var density: Dictionary = RICE_DENSITY.get(level, RICE_DENSITY["medium"])
	var plot_length: float = chunk_length / float(PLOTS_PER_CHUNK)

	for side in [-1.0, 1.0]:
		if not has_field_for(chunk, side):
			continue
		# Everything is laid out for the right-hand side (+x, z from 0 to
		# -chunk_length). The left side is the same layout turned half a turn.
		var root := Node3D.new()
		root.name = "PaddyFieldLeft" if side < 0.0 else "PaddyFieldRight"
		if side < 0.0:
			root.rotation.y = PI
			root.position.z = -chunk_length
		chunk.add_child(root)

		var batch: Node3D = (chunk.get("_generator") as Node3D).get("batch")
		batch.call("add", chunk, _get_ridge_mesh(chunk_length), null, false, [root.transform])

		for plot_idx in PLOTS_PER_CHUNK:
			var center_z: float = -(float(plot_idx) + 0.5) * plot_length
			var flooded: bool = randf() < FLOODED_CHANCE
			var crop_idx: int = 0 if flooded else _pick_crop()
			_add_plot(root, center_z, plot_length, crop_idx, flooded, level, density)


static func _pick_crop() -> int:
	var roll: float = randf()
	var total: float = 0.0
	for idx in CROP_WEIGHTS.size():
		total += CROP_WEIGHTS[idx]
		if roll <= total:
			return idx
	return CROP_COLORS.size() - 1


static func _add_plot(root: Node3D, center_z: float, plot_length: float, crop_idx: int, flooded: bool, level: String, density: Dictionary) -> void:
	var center_x: float = (FIELD_X_MIN + FIELD_X_MAX) * 0.5
	var plot_size := Vector2(FIELD_X_MAX - FIELD_X_MIN - RIDGE_WIDTH, plot_length - RIDGE_WIDTH)

	# Medium/High: rippling water between the young rice (NatureFX).
	var water_material: Material = NatureFX.get_water_material("paddy") if flooded else null
	var chunk := root.get_parent() as Node3D
	var batch: Node3D = (chunk.get("_generator") as Node3D).get("batch")
	batch.call("add", chunk, _get_base_mesh(plot_size, crop_idx, flooded, level), water_material, false,
		[root.transform * Transform3D(Basis.IDENTITY, Vector3(center_x, BASE_TOP_Y - BASE_THICKNESS * 0.5, center_z))])

	# Rows of rice, the same few models for every field in sight (WorldBatch).
	var crop: String = CROP_MODELS[crop_idx]
	if crop_idx == 1 and posmod(int(chunk.get("chunk_index")) * 3 + int(center_z), 4) == 0:
		crop = "mustard"
	var places: Array = []
	var colors: Array = []
	var height: float = 0.55 if flooded else (0.8 if crop_idx == 0 else 1.05)
	for i in 4:
		for k in 5:
			var at := Vector3(center_x + (float(i) - 1.5) * plot_size.x / 4.0, BASE_TOP_Y, center_z + (float(k) - 2.0) * plot_size.y / 5.0)
			# Rows look across the road; every other bed is turned round.
			places.append(root.transform * Transform3D(Basis(Vector3.UP, PI * float((i + k) % 2)).scaled(Vector3(0.94, height, 1.0)), at))
			var shade: float = 0.90 + 0.10 * float((i * 5 + k * 3) % 4) / 3.0
			colors.append(Color(shade, shade, shade))
	batch.call("add", chunk, NatureMeshes.scaled(crop, 1.0), null, false, places, colors, float(density.get("range", 60.0)))


# --- Shared resources ---

static func _get_ridge_mesh(chunk_length: float) -> ArrayMesh:
	if _ridge_mesh != null:
		return _ridge_mesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var y: float = BASE_TOP_Y + RIDGE_HEIGHT * 0.5 - RIDGE_SINK
	var field_width: float = FIELD_X_MAX - FIELD_X_MIN
	# Long ridges beside the road and at the back of the field.
	for x: float in [FIELD_X_MIN, FIELD_X_MAX]:
		_add_box(st, Vector3(x, y, -chunk_length * 0.5), Vector3(RIDGE_WIDTH, RIDGE_HEIGHT, chunk_length))
	# Cross ridges at both ends and between the plots.
	var plot_length: float = chunk_length / float(PLOTS_PER_CHUNK)
	for idx in PLOTS_PER_CHUNK + 1:
		var z: float = -float(idx) * plot_length
		_add_box(st, Vector3(FIELD_X_MIN + field_width * 0.5, y, z), Vector3(field_width, RIDGE_HEIGHT * 0.9, RIDGE_WIDTH))

	_ridge_mesh = st.commit()
	_ridge_mesh.surface_set_material(0, _get_ridge_material())
	return _ridge_mesh


## Adds a box with a grassy top face and earth-coloured sides.
static func _add_box(st: SurfaceTool, center: Vector3, size: Vector3) -> void:
	var h: Vector3 = size * 0.5
	var faces: Array = [
		# normal, four corners (counter-clockwise seen from outside)
		[Vector3.UP, [Vector3(-h.x, h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(h.x, h.y, h.z), Vector3(-h.x, h.y, h.z)]],
		[Vector3.RIGHT, [Vector3(h.x, -h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, h.y, -h.z), Vector3(h.x, -h.y, -h.z)]],
		[Vector3.LEFT, [Vector3(-h.x, -h.y, -h.z), Vector3(-h.x, h.y, -h.z), Vector3(-h.x, h.y, h.z), Vector3(-h.x, -h.y, h.z)]],
		[Vector3.BACK, [Vector3(-h.x, -h.y, h.z), Vector3(-h.x, h.y, h.z), Vector3(h.x, h.y, h.z), Vector3(h.x, -h.y, h.z)]],
		[Vector3.FORWARD, [Vector3(h.x, -h.y, -h.z), Vector3(h.x, h.y, -h.z), Vector3(-h.x, h.y, -h.z), Vector3(-h.x, -h.y, -h.z)]],
	]
	for face: Array in faces:
		var normal: Vector3 = face[0]
		var corners: Array = face[1]
		var color: Color = RIDGE_TOP_COLOR if normal == Vector3.UP else RIDGE_SIDE_COLOR
		for idx: int in [0, 1, 2, 0, 2, 3]:
			st.set_color(color)
			st.set_normal(normal)
			st.add_vertex(center + (corners[idx] as Vector3))


static func _get_ridge_material() -> StandardMaterial3D:
	if _ridge_material != null:
		return _ridge_material
	_ridge_material = StandardMaterial3D.new()
	_ridge_material.vertex_color_use_as_albedo = true
	_ridge_material.vertex_color_is_srgb = true
	_ridge_material.roughness = 1.0
	_ridge_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _ridge_material


static func _get_base_mesh(size: Vector2, crop_idx: int, flooded: bool, level: String) -> BoxMesh:
	var key: String = "%s_%d_%s" % ["water" if flooded else "dry", crop_idx, level]
	if _base_meshes.has(key):
		return _base_meshes[key]

	var material := StandardMaterial3D.new()
	if flooded:
		material.albedo_color = WATER_COLOR
		material.roughness = 0.12
	else:
		# The earth shows only between the rows.
		material.albedo_color = CROP_COLORS[crop_idx].darkened(0.45)
		material.roughness = 0.95

	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, BASE_THICKNESS, size.y)
	mesh.material = material
	_base_meshes[key] = mesh
	return mesh


static func _get_rice_material() -> StandardMaterial3D:
	if _rice_material != null:
		return _rice_material
	_rice_material = StandardMaterial3D.new()
	# The MultiMesh instance colour (the crop colour) multiplies the vertex
	# colour (darker at the base, full at the tip).
	_rice_material.vertex_color_use_as_albedo = true
	_rice_material.vertex_color_is_srgb = true
	_rice_material.roughness = 1.0
	_rice_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _rice_material
