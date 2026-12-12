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
## - one rice MultiMesh per plot, hidden beyond a short distance,
## - Low graphics draws flat coloured plots with no rice at all,
## - nothing here casts shadows or has collision.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

const FIELD_X_MIN: float = 5.4
const FIELD_X_MAX: float = 14.8
const PLOTS_PER_CHUNK: int = 2
const RIDGE_WIDTH: float = 0.42
const RIDGE_HEIGHT: float = 0.20
const RIDGE_SINK: float = 0.06
const BASE_TOP_Y: float = 0.03
const BASE_THICKNESS: float = 0.06
const RICE_VARIANTS: int = 2

## Crop colours: young green, deep green, ripening gold.
const CROP_COLORS: Array[Color] = [
	Color(0.47, 0.79, 0.23),
	Color(0.31, 0.63, 0.17),
	Color(0.86, 0.74, 0.30),
]
const CROP_WEIGHTS: Array[float] = [0.30, 0.42, 0.28]
const FLOODED_CHANCE: float = 0.24
const WATER_COLOR: Color = Color(0.36, 0.52, 0.49)
const RIDGE_SIDE_COLOR: Color = Color(0.46, 0.34, 0.22)
const RIDGE_TOP_COLOR: Color = Color(0.40, 0.60, 0.22)

## Rice spacing (x, z) in metres and how far away rice is still drawn.
const RICE_DENSITY: Dictionary = {
	"low": {"spacing": Vector2.ZERO, "range": 0.0},
	"medium": {"spacing": Vector2(0.80, 0.72), "range": 55.0},
	"high": {"spacing": Vector2(0.54, 0.50), "range": 75.0},
}

static var _ridge_mesh: ArrayMesh = null
static var _ridge_material: StandardMaterial3D = null
static var _rice_tuft_mesh: ArrayMesh = null
static var _rice_material: StandardMaterial3D = null
static var _base_meshes: Dictionary = {}
static var _rice_multimeshes: Dictionary = {}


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

		var ridges := MeshInstance3D.new()
		ridges.name = "Ridges"
		ridges.mesh = _get_ridge_mesh(chunk_length)
		ridges.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ridges)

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

	var base := MeshInstance3D.new()
	base.name = "Plot"
	base.mesh = _get_base_mesh(plot_size, crop_idx, flooded, level)
	base.position = Vector3(center_x, BASE_TOP_Y - BASE_THICKNESS * 0.5, center_z)
	base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if flooded:
		# Medium/High: rippling water between the young rice (NatureFX).
		var water_material: Material = NatureFX.get_water_material("paddy")
		if water_material != null:
			base.material_override = water_material
	root.add_child(base)

	var spacing: Vector2 = density.get("spacing", Vector2.ZERO)
	if spacing == Vector2.ZERO:
		return

	var rice := MultiMeshInstance3D.new()
	rice.name = "Rice"
	rice.multimesh = _get_rice_multimesh(plot_size, spacing, crop_idx, flooded, randi() % RICE_VARIANTS)
	rice.position = Vector3(center_x, BASE_TOP_Y, center_z)
	rice.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rice.visibility_range_end = float(density.get("range", 60.0))
	# Medium/High: the rice sways and gusts roll across the field (NatureFX).
	var rice_material: Material = NatureFX.get_rice_material()
	if rice_material != null:
		rice.material_override = rice_material
	root.add_child(rice)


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
		# With rice on top the ground shows only between the plants, so it is
		# darker; on Low the plot itself carries the crop colour.
		var darken: float = 0.12 if level == "low" else 0.40
		material.albedo_color = CROP_COLORS[crop_idx].darkened(darken)
		material.roughness = 0.95

	var mesh := BoxMesh.new()
	mesh.size = Vector3(size.x, BASE_THICKNESS, size.y)
	mesh.material = material
	_base_meshes[key] = mesh
	return mesh


static func _get_rice_multimesh(size: Vector2, spacing: Vector2, crop_idx: int, flooded: bool, variant: int) -> MultiMesh:
	var key: String = "%d_%s_%.2f_%d" % [crop_idx, "water" if flooded else "dry", spacing.x, variant]
	if _rice_multimeshes.has(key):
		return _rice_multimeshes[key]

	# Young rice in flooded plots is planted wider apart and is shorter.
	var step: Vector2 = spacing * (1.35 if flooded else 1.0)
	var height_scale: float = 0.62 if flooded else (1.12 if crop_idx == 2 else 1.0)
	var cols: int = maxi(1, int(floor((size.x - 0.3) / step.x)))
	var rows: int = maxi(1, int(floor((size.y - 0.3) / step.y)))

	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = _get_rice_tuft_mesh()
	multimesh.instance_count = cols * rows

	var start := Vector2(-float(cols - 1) * step.x * 0.5, -float(rows - 1) * step.y * 0.5)
	var base_color: Color = CROP_COLORS[crop_idx]
	var idx: int = 0
	for row in rows:
		for col in cols:
			var pos := Vector3(
				start.x + float(col) * step.x + rng.randf_range(-0.08, 0.08),
				0.0,
				start.y + float(row) * step.y + rng.randf_range(-0.06, 0.06)
			)
			var s: float = rng.randf_range(0.85, 1.15)
			var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * height_scale * rng.randf_range(0.9, 1.12), s))
			multimesh.set_instance_transform(idx, Transform3D(basis, pos))
			var shade: float = rng.randf_range(-0.07, 0.07)
			multimesh.set_instance_color(idx, Color(
				clampf(base_color.r + shade, 0.0, 1.0),
				clampf(base_color.g + shade, 0.0, 1.0),
				clampf(base_color.b + shade * 0.5, 0.0, 1.0)
			))
			idx += 1

	_rice_multimeshes[key] = multimesh
	return multimesh


## One rice clump: seven thin blades fanning out from the centre.
static func _get_rice_tuft_mesh() -> ArrayMesh:
	if _rice_tuft_mesh != null:
		return _rice_tuft_mesh

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blade_count: int = 7
	for blade in blade_count:
		var angle: float = float(blade) / float(blade_count) * TAU + 0.35 * float(blade % 2)
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var lean: float = 0.10 + 0.06 * float(blade % 3)
		var height: float = 0.40 + 0.05 * float((blade * 5) % 3)
		var base_width: float = 0.035
		var tip := dir * lean + Vector3(0.0, height, 0.0)
		# Soft upward normals make the clump read as one shape in the light.
		var normal := (Vector3.UP * 0.8 + dir * 0.2).normalized()
		st.set_normal(normal)
		st.set_color(Color(0.62, 0.62, 0.62))
		st.add_vertex(side * base_width)
		st.set_normal(normal)
		st.set_color(Color(0.62, 0.62, 0.62))
		st.add_vertex(-side * base_width)
		st.set_normal(normal)
		st.set_color(Color(1.0, 1.0, 1.0))
		st.add_vertex(tip)

	_rice_tuft_mesh = st.commit()
	_rice_tuft_mesh.surface_set_material(0, _get_rice_material())
	return _rice_tuft_mesh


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
