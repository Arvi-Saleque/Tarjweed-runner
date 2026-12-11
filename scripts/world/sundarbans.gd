extends RefCounted
## Sundarbans - the mangrove forest stretch of a nature run.
##
## In the chunks SundarbansZone picks, the rice fields give way to the
## Sundarbans on both sides of the road:
## - a grey mud bank by the road with breathing roots (shwasmul), golpata
##   palms, garan shrubs, sometimes a keora leaning over the water, an egret
##   at the water's edge or a crocodile sunning itself;
## - a tidal creek (khal) running beside the road, sometimes with a boat;
## - beyond the creek, a dense forest of sundari and keora trees, sometimes
##   with a spotted deer (horin) at the edge;
## - at the first forest chunk, a green forest signboard reading "সুন্দরবন".
##
## The planner fills the same plan VillageScenery uses (one MultiMesh per prop
## kind per chunk) and lists boats and deer for VillageScenery to place, so the
## forest costs about what a village chunk costs.

const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const UiThemeAssets = preload("res://scripts/ui/ui_theme_assets.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

const MUD_COLOR: Color = Color(0.32, 0.27, 0.20)
const CREEK_COLOR: Color = Color(0.25, 0.34, 0.27)
const MUD_X_MIN: float = 4.15
const MUD_X_MAX: float = 44.0
const MUD_Y: float = 0.006
const CREEK_X_MIN: float = 10.8
const CREEK_X_MAX: float = 19.6
const CREEK_Y: float = 0.05
const FOREST_X_MIN: float = 21.5
const FOREST_X_MAX: float = 34.0
## How far a road river carries on in the forest: just into the creek.
const RIVER_EXTENT: float = CREEK_X_MIN + 0.6
const DEER_PATH: String = "res://assets/Environment/animals/Stag.glb"
const DEER_HEIGHT: float = 1.45
const SIGN_TEXT: String = "সুন্দরবন"

## Vector2i values are (min, max) counts per side of a chunk.
const PROFILES: Dictionary = {
	"low": {
		"forest": Vector2i(4, 6),
		"keora_share": 0.25,
		"bank_golpata": Vector2i(1, 2),
		"far_golpata": Vector2i(1, 2),
		"roots": Vector2i(1, 2),
		"garan": Vector2i(0, 1),
		"leaning_keora_chance": 0.3,
		"crocodile_chance": 0.08,
		"egrets": Vector2i(0, 1),
		"deer_chance": 0.0,
		"boat_chance": 0.2,
	},
	"medium": {
		"forest": Vector2i(7, 10),
		"keora_share": 0.25,
		"bank_golpata": Vector2i(2, 3),
		"far_golpata": Vector2i(2, 3),
		"roots": Vector2i(2, 3),
		"garan": Vector2i(1, 2),
		"leaning_keora_chance": 0.45,
		"crocodile_chance": 0.12,
		"egrets": Vector2i(0, 2),
		"deer_chance": 0.3,
		"boat_chance": 0.3,
	},
	"high": {
		"forest": Vector2i(10, 14),
		"keora_share": 0.25,
		"bank_golpata": Vector2i(3, 4),
		"far_golpata": Vector2i(3, 4),
		"roots": Vector2i(3, 4),
		"garan": Vector2i(1, 3),
		"leaning_keora_chance": 0.55,
		"crocodile_chance": 0.15,
		"egrets": Vector2i(1, 2),
		"deer_chance": 0.45,
		"boat_chance": 0.4,
	},
}

## Crown radius in metres, to keep forest trees apart.
const TREE_RADIUS: Dictionary = {
	"sundari": 1.5,
	"keora": 2.0,
}

static var _mud_material: StandardMaterial3D = null
static var _creek_material: StandardMaterial3D = null
static var _planes: Dictionary = {}
static var _sign_font: Font = null


## Plans the forest for one chunk. plan is VillageScenery's plan: its items,
## clear and occupied lists, plus "boats" ([position, yaw]) and "animals"
## ([path, height, position, yaw]) for VillageScenery to place.
static func plan_chunk(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String, river_zs: Array, view_range: float) -> void:
	var profile: Dictionary = PROFILES.get(level, PROFILES["medium"])

	# Keep the bank props clear of a river that crosses the road here.
	for river_z in river_zs:
		plan["occupied"].append(Rect2(-CREEK_X_MIN, float(river_z) - 3.2, CREEK_X_MIN * 2.0, 6.4))

	for side: float in [-1.0, 1.0]:
		_add_ground(root, side, chunk_length)
		plan["clear"].append(_rect(side * MUD_X_MIN, side * (MUD_X_MAX + 16.0), 0.0, -chunk_length))
		_plan_near_bank(plan, side, chunk_length, profile)
		_plan_far_bank(plan, side, chunk_length, profile)
		if randf() < float(profile["boat_chance"]):
			var x: float = side * randf_range(CREEK_X_MIN + 2.2, CREEK_X_MAX - 2.2)
			plan["boats"].append([Vector3(x, CREEK_Y - 0.06, randf_range(-3.0, -chunk_length + 3.0)), PI * 0.5 + randf_range(-0.25, 0.25)])

	if SundarbansZone.is_entry(chunk_index):
		_add_sign(root, view_range)


# =============================================================================
# PLANNING
# =============================================================================

## The mud bank between the road and the creek.
static func _plan_near_bank(plan: Dictionary, side: float, chunk_length: float, profile: Dictionary) -> void:
	var water_edge: float = CREEK_X_MIN - 0.4

	for i in _count(profile["roots"]):
		_try_add(plan, "roots", Vector3(side * randf_range(5.6, water_edge - 0.4), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.8, 1.2), 0.8)

	for i in _count(profile["bank_golpata"]):
		_try_add(plan, "golpata", Vector3(side * randf_range(7.0, water_edge + 0.2), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.85, 1.15), 1.1)

	for i in _count(profile["garan"]):
		_try_add(plan, "garan", Vector3(side * randf_range(6.4, water_edge - 0.8), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.85, 1.2), 1.1)

	# A keora by the water, leaning out over the creek (its lean is local +X).
	if randf() < float(profile["leaning_keora_chance"]):
		var yaw: float = (0.0 if side > 0.0 else PI) + randf_range(-0.35, 0.35)
		_try_add(plan, "keora", Vector3(side * randf_range(water_edge - 0.6, water_edge + 0.1), 0.0, _z(chunk_length)), yaw, randf_range(0.9, 1.1), 1.4)

	# A crocodile on the mud, head toward the water.
	if randf() < float(profile["crocodile_chance"]):
		var yaw: float = (0.0 if side > 0.0 else PI) + randf_range(-0.7, 0.7)
		_try_add(plan, "crocodile", Vector3(side * randf_range(8.2, water_edge - 0.8), 0.0, _z(chunk_length)), yaw, randf_range(0.9, 1.1), 1.8)

	for i in _count(profile["egrets"]):
		_add(plan, "egret", Vector3(side * randf_range(water_edge - 0.3, water_edge + 0.5), MUD_Y, _z(chunk_length)), randf() * TAU, randf_range(0.95, 1.15), randf_range(0.95, 1.0))


## Beyond the creek: golpata and roots along the water, then the forest.
static func _plan_far_bank(plan: Dictionary, side: float, chunk_length: float, profile: Dictionary) -> void:
	for i in _count(profile["far_golpata"]):
		_add(plan, "golpata", Vector3(side * randf_range(CREEK_X_MAX + 0.1, FOREST_X_MIN + 0.4), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.9, 1.2), randf_range(0.85, 1.0))
	for i in _count(profile["roots"]):
		_add(plan, "roots", Vector3(side * randf_range(CREEK_X_MAX + 0.6, FOREST_X_MIN + 2.0), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.9, 1.3), randf_range(0.85, 1.0))

	var wanted: int = _count(profile["forest"])
	var placed: int = 0
	var attempts: int = 0
	var taken: Array[Rect2] = []
	while placed < wanted and attempts < wanted * 5:
		attempts += 1
		var kind: String = "keora" if randf() < float(profile["keora_share"]) else "sundari"
		var radius: float = float(TREE_RADIUS[kind])
		var pos := Vector3(side * randf_range(FOREST_X_MIN, FOREST_X_MAX), 0.0, randf_range(-0.5, -chunk_length + 0.5))
		var point := Vector2(pos.x, pos.z)
		var free: bool = true
		for rect in taken:
			if rect.grow(radius * 0.6).has_point(point):
				free = false
				break
		if not free:
			continue
		# Sundari trees vary a lot in height; keora lean every which way.
		var scale: float = randf_range(0.8, 1.2) if kind == "sundari" else randf_range(0.85, 1.1)
		_add(plan, kind, pos, randf() * TAU, scale, randf_range(0.82, 1.0))
		taken.append(Rect2(pos.x - radius * 0.7, pos.z - radius * 0.7, radius * 1.4, radius * 1.4))
		placed += 1

	# A spotted deer at the edge of the forest.
	if randf() < float(profile["deer_chance"]):
		var pos := Vector3(side * randf_range(CREEK_X_MAX + 1.0, FOREST_X_MIN + 1.0), 0.0, _z(chunk_length))
		plan["animals"].append([DEER_PATH, DEER_HEIGHT, pos, randf() * TAU])


## Adds a prop unless its spot is taken (a river, another bank prop), and
## marks its own spot as taken.
static func _try_add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, half: float) -> bool:
	var point := Vector2(pos.x, pos.z)
	for rect in plan["occupied"]:
		if (rect as Rect2).grow(half * 0.6).has_point(point):
			return false
	_add(plan, kind, pos, yaw, scale, randf_range(0.85, 1.0))
	plan["occupied"].append(Rect2(pos.x - half * 0.7, pos.z - half * 0.7, half * 1.4, half * 1.4))
	return true


static func _add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, shade: float) -> void:
	var items: Dictionary = plan["items"]
	if not items.has(kind):
		items[kind] = []
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale))
	(items[kind] as Array).append([Transform3D(basis, pos), Color(shade, shade, shade)])


static func _count(range_value: Vector2i) -> int:
	return randi_range(range_value.x, range_value.y)


static func _z(chunk_length: float) -> float:
	return randf_range(-1.0, -chunk_length + 1.0)


static func _rect(x_a: float, x_b: float, z_a: float, z_b: float) -> Rect2:
	return Rect2(minf(x_a, x_b), minf(z_a, z_b), absf(x_b - x_a), absf(z_b - z_a))


# =============================================================================
# GROUND, WATER AND SIGN
# =============================================================================

## Wet grey-brown mud over the grass, and the creek on top of it.
static func _add_ground(root: Node3D, side: float, chunk_length: float) -> void:
	var mud := MeshInstance3D.new()
	mud.name = "Mud"
	mud.mesh = _get_plane(MUD_X_MAX - MUD_X_MIN, chunk_length, _get_mud_material(), "mud")
	mud.position = Vector3(side * (MUD_X_MIN + MUD_X_MAX) * 0.5, MUD_Y, -chunk_length * 0.5)
	mud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Medium/High: painted wet mud with shiny puddles (NatureFX).
	var mud_fx: Material = NatureFX.get_mud_material()
	if mud_fx != null:
		mud.material_override = mud_fx
	root.add_child(mud)

	var creek := MeshInstance3D.new()
	creek.name = "Creek"
	creek.mesh = _get_plane(CREEK_X_MAX - CREEK_X_MIN, chunk_length, _get_creek_material(), "creek")
	creek.position = Vector3(side * (CREEK_X_MIN + CREEK_X_MAX) * 0.5, CREEK_Y, -chunk_length * 0.5)
	creek.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Medium/High: slowly flowing, rippling creek water (NatureFX).
	var creek_fx: Material = NatureFX.get_water_material("creek")
	if creek_fx != null:
		creek.material_override = creek_fx
	root.add_child(creek)


## The green forest signboard at the start of the forest, on a random side,
## turned a little toward the road so the runner can read it.
static func _add_sign(root: Node3D, view_range: float) -> void:
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var sign_root := Node3D.new()
	sign_root.name = "SundarbansSign"
	sign_root.position = Vector3(side * 5.7, 0.0, -3.0)
	sign_root.rotation.y = -side * 0.35
	root.add_child(sign_root)

	var board := MeshInstance3D.new()
	board.name = "Board"
	board.mesh = VillageMeshes.get_mesh("sign")
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_root.add_child(board)

	var label := Label3D.new()
	label.name = "Text"
	label.text = SIGN_TEXT
	label.font = _get_sign_font()
	label.font_size = 96
	label.pixel_size = 0.0042
	label.outline_size = 0
	label.modulate = Color(1.0, 0.92, 0.62)
	label.double_sided = false
	label.position = Vector3(0.0, 1.6, 0.12)
	sign_root.add_child(label)

	if view_range > 0.0:
		board.visibility_range_end = view_range
		label.visibility_range_end = view_range


static func _get_sign_font() -> Font:
	if _sign_font == null and ResourceLoader.exists(UiThemeAssets.FONT_BANGLA):
		_sign_font = load(UiThemeAssets.FONT_BANGLA) as Font
	return _sign_font


static func _get_plane(width: float, depth: float, material: Material, tag: String) -> PlaneMesh:
	var key: String = "%s_%.2f_%.2f" % [tag, width, depth]
	if _planes.has(key):
		return _planes[key]
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, depth)
	plane.material = material
	_planes[key] = plane
	return plane


static func _get_mud_material() -> StandardMaterial3D:
	if _mud_material == null:
		_mud_material = StandardMaterial3D.new()
		_mud_material.albedo_color = MUD_COLOR
		_mud_material.roughness = 0.55
	return _mud_material


static func _get_creek_material() -> StandardMaterial3D:
	if _creek_material == null:
		_creek_material = StandardMaterial3D.new()
		_creek_material.albedo_color = CREEK_COLOR
		_creek_material.roughness = 0.08
		_creek_material.metallic_specular = 0.7
	return _creek_material
