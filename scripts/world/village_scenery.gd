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
## stack, banana plants, palms and (Medium/High) a cow.
##
## Cost is kept low for phones: every prop is one shared mesh with one shared
## material (VillageMeshes), all copies of a prop in a chunk are one MultiMesh
## draw, nothing here casts shadows on phones, and Low places fewer props, no
## cows and draws them only up to a shorter distance.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")

const RIVER_META: String = "village_river_zs"
const RIVER_DEPTH: float = 4.0            # same as ObstacleSpawner.RIVER_DEPTH
const ROAD_WATER_HALF_WIDTH: float = 5.0  # the river over the road is 10 m wide
const WATER_Y: float = 0.11
const BANK_COLOR: Color = Color(0.30, 0.25, 0.17)
const PLAIN_WATER_COLOR: Color = Color(0.30, 0.50, 0.46)
const RIVER_BED_COLOR: Color = Color(0.04, 0.12, 0.11)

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
	},
}

static var _plain_water_material: StandardMaterial3D = null
static var _river_bed_material: StandardMaterial3D = null
static var _bank_material: StandardMaterial3D = null
static var _plane_meshes: Dictionary = {}
static var _bank_meshes: Dictionary = {}
static var _cow_scene: PackedScene = null
static var _cow_load_failed: bool = false
static var _cow_fit: Dictionary = {}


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

	var plan: Dictionary = {"items": {}, "clear": []}
	var river_zs: Array = get_river_zs(chunk)
	if not river_zs.is_empty():
		for river_z in river_zs:
			_add_river_extension(chunk, root, float(river_z), profile)
			for side: float in [-1.0, 1.0]:
				_plan_riverbank(plan, side, float(river_z), chunk_length, profile)
			_spawn_boats(root, float(river_z), profile)
	else:
		for side: float in [-1.0, 1.0]:
			if PaddyFieldScript.has_field_for(chunk, side):
				_plan_field_side(plan, root, side, chunk_index, chunk_length, profile)
			else:
				_plan_grove_side(plan, root, side, chunk_length, profile)

	_build_instances(root, plan, chunk_length, profile)
	_clear_decorations(chunk, plan["clear"])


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

	# Sometimes a palm on the ridge between the two plots.
	if randf() < float(profile["ridge_palm_chance"]):
		_add_palm(plan, Vector3(side * randf_range(7.0, 13.5), 0.08, -chunk_length * 0.5), randf() * TAU)


static func _plan_grove_side(plan: Dictionary, root: Node3D, side: float, chunk_length: float, profile: Dictionary) -> void:
	if randf() < float(profile["grove_homestead_chance"]):
		_plan_homestead(plan, root, side, randf_range(13.0, 15.0), -chunk_length * 0.5 + randf_range(-1.5, 1.5), profile)
		return

	var palms: Vector2i = profile["grove_palms"]
	for i in randi_range(palms.x, palms.y):
		var pos := Vector3(side * randf_range(10.0, 17.0), 0.0, randf_range(-1.5, -chunk_length + 1.5))
		_add_palm(plan, pos, randf() * TAU)
		plan["clear"].append(_rect_around(pos, 1.6))

	var bananas: Vector2i = profile["grove_bananas"]
	for i in randi_range(bananas.x, bananas.y):
		var pos := Vector3(side * randf_range(7.0, 9.5), 0.0, randf_range(-1.5, -chunk_length + 1.5))
		_add(plan, "banana", pos, randf() * TAU, randf_range(0.85, 1.15), randf_range(0.88, 1.0))
		plan["clear"].append(_rect_around(pos, 1.2))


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

	if bool(profile["cow"]):
		_spawn_cow(root, Vector3(side * (cx - 2.6), 0.0, cz - house_side * 1.6), randf() * TAU, profile)

	plan["clear"].append(_rect(side * (cx - 4.6), side * (cx + 7.2), cz - 7.6, cz + 7.6))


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


static func _add_palm(plan: Dictionary, pos: Vector3, yaw: float) -> void:
	_add(plan, "coconut", pos, yaw, randf_range(0.85, 1.15), randf_range(0.86, 1.0))


static func _add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, shade: float) -> void:
	var items: Dictionary = plan["items"]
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

## One MultiMesh per prop kind for the whole chunk: one draw call each.
static func _build_instances(root: Node3D, plan: Dictionary, chunk_length: float, profile: Dictionary) -> void:
	var center := Vector3(0.0, 0.0, -chunk_length * 0.5)
	var shadows: bool = bool(profile["shadows"]) and not OS.has_feature("mobile")
	var view_range: float = float(profile["range"])
	var items: Dictionary = plan["items"]

	for kind in items.keys():
		var entries: Array = items[kind]
		if entries.is_empty():
			continue
		var mesh: ArrayMesh = VillageMeshes.get_mesh(String(kind))
		if mesh == null:
			continue

		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = mesh
		multimesh.instance_count = entries.size()
		for i in entries.size():
			var entry: Array = entries[i]
			var xform: Transform3D = entry[0]
			xform.origin -= center
			multimesh.set_instance_transform(i, xform)
			multimesh.set_instance_color(i, entry[1])

		var instance := MultiMeshInstance3D.new()
		instance.name = "Village_%s" % kind
		instance.multimesh = multimesh
		instance.position = center
		if shadows and kind != "yard":
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		else:
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view_range > 0.0:
			instance.visibility_range_end = view_range
		root.add_child(instance)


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
static func _add_river_extension(chunk: Node3D, root: Node3D, river_z: float, profile: Dictionary) -> void:
	var extent: float = float(profile["river_extent"])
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
	var view_range: float = float(profile["range"])
	var first_side: float = 1.0 if randf() < 0.5 else -1.0
	for i in count:
		var side: float = first_side if i % 2 == 0 else -first_side
		var boat := MeshInstance3D.new()
		boat.name = "Nouka"
		boat.mesh = VillageMeshes.get_mesh("boat")
		boat.position = Vector3(side * randf_range(8.5, maxf(8.6, extent - 3.5)), WATER_Y - 0.06, river_z + randf_range(-0.5, 0.5))
		boat.rotation.y = randf_range(-0.2, 0.2) + (PI if randf() < 0.5 else 0.0)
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
# COW
# =============================================================================

## Places the existing cow model (Quaternius animal, CC0), sized to about
## 1.35 m tall. Medium shows it frozen mid-graze; High plays the grazing loop.
static func _spawn_cow(root: Node3D, pos: Vector3, yaw: float, profile: Dictionary) -> void:
	if _cow_scene == null and not _cow_load_failed:
		if ResourceLoader.exists(COW_PATH):
			_cow_scene = load(COW_PATH) as PackedScene
		if _cow_scene == null:
			_cow_load_failed = true
	if _cow_scene == null:
		return

	var cow := _cow_scene.instantiate() as Node3D
	if cow == null:
		return
	cow.name = "Cow"
	root.add_child(cow)

	if _cow_fit.is_empty():
		_cow_fit = _measure_cow(cow)
	var fit_scale: float = float(_cow_fit["scale"])
	cow.scale = cow.scale * fit_scale
	cow.position = pos - Vector3(0.0, float(_cow_fit["bottom"]) * fit_scale, 0.0)
	cow.rotation.y = yaw

	var view_range: float = float(profile["range"])
	for node in cow.find_children("*", "GeometryInstance3D", true, false):
		var geometry := node as GeometryInstance3D
		geometry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if view_range > 0.0:
			geometry.visibility_range_end = view_range

	_pose_cow(cow, bool(profile["cow_animated"]))


static func _measure_cow(cow: Node3D) -> Dictionary:
	var to_local: Transform3D = cow.global_transform.affine_inverse()
	var box := AABB()
	var found: bool = false
	for node in cow.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var part: AABB = (to_local * mesh_instance.global_transform) * mesh_instance.mesh.get_aabb()
		box = part if not found else box.merge(part)
		found = true
	if not found or box.size.y < 0.001:
		return {"scale": 1.0, "bottom": 0.0}
	return {"scale": COW_HEIGHT / box.size.y, "bottom": box.position.y}


static func _pose_cow(cow: Node3D, animated: bool) -> void:
	var players: Array[Node] = cow.find_children("*", "AnimationPlayer", true, false)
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
