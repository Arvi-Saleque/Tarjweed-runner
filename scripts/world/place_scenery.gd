extends RefCounted
## PlaceScenery - plans the new Letters places beside the road, one chunk at
## a time: the river ghat, the tea garden, the sea beach and the village fair.
##
## Each planner fills VillageScenery's plan (one MultiMesh per prop kind per
## chunk) and adds only a few plain nodes of its own (water, sand and the
## turning nagordola), so a chunk costs about what a village chunk costs.
## The village, the Sundarbans and the classic run stay in VillageScenery and
## Sundarbans.

const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const UiThemeAssets = preload("res://scripts/ui/ui_theme_assets.gd")
const SpinnerScript = preload("res://scripts/world/spinner.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

## River ghat: the river is on the left (x < 0).
const RIVER_SIDE: float = -1.0
const RIVER_BANK_X: float = 9.6
const RIVER_FAR_X: float = 112.0
const RIVER_Y: float = 0.05
const RIVER_COLOR: Color = Color(0.22, 0.42, 0.46)
const BANK_MUD_COLOR: Color = Color(0.42, 0.34, 0.24)

## Sea beach: the sea is on the right (x > 0).
const SEA_SIDE: float = 1.0
const SEA_X: float = 21.0
const SEA_FAR_X: float = 190.0
const SEA_Y: float = 0.03
const SEA_COLOR: Color = Color(0.14, 0.40, 0.54)
const WET_SAND_COLOR: Color = Color(0.70, 0.60, 0.44)

const TERRACE_X: float = 5.2

const SIGN_TEXTS: Dictionary = {
	"ghat": "নদীর ঘাট",
	"tea": "চা বাগান",
	"beach": "সমুদ্র সৈকত",
	"fair": "অক্ষর মেলা",
	"guava": "পেয়ারা বাগান",
	"haor": "টাঙ্গুয়ার হাওর",
}

## Vector2i values are (min, max) counts per chunk.
const PROFILES: Dictionary = {
	"low": {
		"kash": Vector2i(1, 2), "hyacinth": Vector2i(1, 2), "sail_boats": Vector2i(0, 1), "boats": Vector2i(0, 1),
		"far_bank": Vector2i(2, 3), "shade_trees": Vector2i(0, 1), "hills": 1,
		"jhau": Vector2i(2, 3), "umbrellas": Vector2i(0, 1), "crabs": Vector2i(1, 2), "shells": Vector2i(1, 2),
		"fair_trees": Vector2i(1, 2), "balloons": 0.2, "wheel_every": 4, "wheel_spin": false,
	},
	"medium": {
		"kash": Vector2i(2, 4), "hyacinth": Vector2i(2, 3), "sail_boats": Vector2i(0, 1), "boats": Vector2i(1, 1),
		"far_bank": Vector2i(3, 5), "shade_trees": Vector2i(1, 2), "hills": 1,
		"jhau": Vector2i(3, 5), "umbrellas": Vector2i(1, 2), "crabs": Vector2i(2, 4), "shells": Vector2i(2, 3),
		"fair_trees": Vector2i(2, 3), "balloons": 0.4, "wheel_every": 3, "wheel_spin": true,
	},
	"high": {
		"kash": Vector2i(3, 5), "hyacinth": Vector2i(2, 4), "sail_boats": Vector2i(1, 2), "boats": Vector2i(1, 2),
		"far_bank": Vector2i(5, 7), "shade_trees": Vector2i(1, 3), "hills": 2,
		"jhau": Vector2i(4, 6), "umbrellas": Vector2i(1, 3), "crabs": Vector2i(3, 5), "shells": Vector2i(3, 4),
		"fair_trees": Vector2i(2, 4), "balloons": 0.5, "wheel_every": 3, "wheel_spin": true,
	},
}

static var _planes: Dictionary = {}
static var _materials: Dictionary = {}
static var _sign_font: Font = null


static func profile_for(level: String) -> Dictionary:
	return PROFILES.get(level, PROFILES["medium"])


# =============================================================================
# RIVER GHAT (নদীর ঘাট)
# =============================================================================

## Plans the river side of a ghat chunk. The other side is an ordinary
## village grove, which VillageScenery plans itself.
static func plan_ghat(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var p: Dictionary = profile_for(level)
	var side: float = RIVER_SIDE
	var to_water: float = -PI * 0.5 if side < 0.0 else PI * 0.5

	_add_plane(root, "RiverBank", side * (RIVER_BANK_X - 0.6), side * (RIVER_BANK_X + 1.2), chunk_length, 0.012, _plain_material("bank", BANK_MUD_COLOR, 0.8))
	var water_mat: Material = NatureFX.get_water_material("river")
	if water_mat == null:
		water_mat = _plain_material("river", RIVER_COLOR, 0.55)
	_add_plane(root, "River", side * (RIVER_BANK_X + 0.6), side * RIVER_FAR_X, chunk_length, RIVER_Y, water_mat)
	plan["clear"].append(_rect(side * (RIVER_BANK_X - 1.5), side * 60.0, 0.0, -chunk_length))

	# Something at the water's edge in most chunks: a ghat, a jetty or a lift net.
	match posmod(chunk_index, 4):
		0:
			_add(plan, "ghat_steps", Vector3(side * (RIVER_BANK_X - 1.0), 0.0, -chunk_length * 0.5), to_water, 1.0)
			plan["clear"].append(_rect(side * 5.0, side * (RIVER_BANK_X + 1.0), -chunk_length * 0.5 + 2.5, -chunk_length * 0.5 - 2.5))
		1:
			_add(plan, "jetty", Vector3(side * (RIVER_BANK_X - 0.4), 0.0, -randf_range(5.0, 15.0)), to_water, 1.0)
		2:
			_add(plan, "lift_net", Vector3(side * (RIVER_BANK_X + 0.2), 0.0, -randf_range(5.0, 15.0)), to_water, 1.0)

	# Kash flowers along the bank.
	for i in _count(p["kash"]):
		_add(plan, "kash", Vector3(side * randf_range(6.0, RIVER_BANK_X - 0.3), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.8, 1.2))

	# On the water: hyacinth, country boats and sail boats further out.
	for i in _count(p["hyacinth"]):
		_add(plan, "hyacinth", Vector3(side * randf_range(RIVER_BANK_X + 2.0, 30.0), RIVER_Y, _z(chunk_length)), randf() * TAU, randf_range(0.8, 1.6))
	for i in _count(p["boats"]):
		plan["boats"].append([Vector3(side * randf_range(RIVER_BANK_X + 5.0, 30.0), RIVER_Y - 0.08, _z(chunk_length)), PI * 0.5 + randf_range(-0.3, 0.3)])
	for i in _count(p["sail_boats"]):
		_add(plan, "sail_boat", Vector3(side * randf_range(35.0, 80.0), RIVER_Y - 0.08, _z(chunk_length)), PI * 0.5 + randf_range(-0.2, 0.2), randf_range(1.0, 1.3))

	# The far bank: a line of trees and now and then a house.
	for i in _count(p["far_bank"]):
		var kinds: Array[String] = ["coconut", "mango", "taal", "bamboo", "coconut", "house_tin"]
		var kind: String = kinds[randi() % kinds.size()]
		var x: float = side * randf_range(RIVER_FAR_X - 6.0, RIVER_FAR_X + 6.0)
		_add(plan, kind, Vector3(x, 0.0, _z(chunk_length)), randf() * TAU if kind != "house_tin" else -to_water, randf_range(1.1, 1.5))
	_add_plane(root, "FarBank", side * RIVER_FAR_X, side * (RIVER_FAR_X + 30.0), chunk_length, 0.0, _plain_material("far_bank", Color(0.32, 0.48, 0.20), 1.0))


## A tea stall now and then on the grove side of the ghat.
static func plan_ghat_stall(plan: Dictionary, chunk_index: int, chunk_length: float) -> bool:
	if posmod(chunk_index, 5) != 3:
		return false
	var side: float = -RIVER_SIDE
	_add(plan, "tea_stall", Vector3(side * 6.8, 0.0, -chunk_length * 0.5), _face_road(side), 1.0)
	plan["clear"].append(_rect(side * 4.6, side * 9.5, -chunk_length * 0.5 + 2.5, -chunk_length * 0.5 - 3.0))
	plan["occupied"].append(_rect(side * 4.6, side * 9.5, -chunk_length * 0.5 + 2.5, -chunk_length * 0.5 - 3.0))
	return true


# =============================================================================
# TEA GARDEN (চা বাগান)
# =============================================================================

static func plan_tea(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var p: Dictionary = profile_for(level)
	var halves: int = int(round(chunk_length / PlaceMeshes.TERRACE_LENGTH))
	for side: float in [-1.0, 1.0]:
		plan["clear"].append(_rect(side * (TERRACE_X - 0.3), side * 80.0, 0.0, -chunk_length))
		# Terraces: the mesh runs from z 0 to -TERRACE_LENGTH and rises along
		# its +X. Turned around on the left, so its z then runs the other way.
		for h in halves:
			var kind: String = "tea_terrace_a" if posmod(chunk_index + h + (1 if side < 0.0 else 0), 2) == 0 else "tea_terrace_b"
			var z: float = -PlaceMeshes.TERRACE_LENGTH * float(h)
			var yaw: float = 0.0
			if side < 0.0:
				z -= PlaceMeshes.TERRACE_LENGTH
				yaw = PI
			_add(plan, kind, Vector3(side * TERRACE_X, 0.0, z), yaw, 1.0, randf_range(0.92, 1.0))

		# Shade trees standing on the front edge of a step.
		for i in _count(p["shade_trees"]):
			var row: int = randi_range(1, PlaceMeshes.TERRACE_ROWS - 2)
			var x: float = TERRACE_X + float(row) * PlaceMeshes.TERRACE_STEP_X + 0.15
			var y: float = float(row) * PlaceMeshes.TERRACE_STEP_Y
			_add(plan, "shade_tree", Vector3(side * x, y, _z(chunk_length)), randf() * TAU, randf_range(0.85, 1.15))

		_add_plane(root, "FarGround", side * 43.5, side * 130.0, chunk_length, -0.03, _plain_material("tea_far", Color(0.26, 0.44, 0.17), 1.0))
		# Far tea hills, some with a shade tree on top.
		for i in int(p["hills"]):
			var hx: float = side * randf_range(50.0, 85.0)
			var hz: float = _z(chunk_length) - randf_range(0.0, 6.0)
			var hs: float = randf_range(0.8, 1.25)
			_add(plan, "tea_hill", Vector3(hx, -1.0, hz), randf() * TAU, hs, randf_range(0.88, 1.0))
			if randf() < 0.5:
				_add(plan, "shade_tree", Vector3(hx + randf_range(-4.0, 4.0), 14.0 * hs - 1.6, hz + randf_range(-3.0, 3.0)), randf() * TAU, 1.2)


# =============================================================================
# SEA BEACH (সমুদ্র সৈকত)
# =============================================================================

static func plan_beach(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String) -> void:
	var p: Dictionary = profile_for(level)
	var sea: float = SEA_SIDE
	var land: float = -SEA_SIDE
	plan["clear"].append(_rect(-60.0, 60.0, 0.0, -chunk_length))

	_add_plane(root, "WetSand", sea * (SEA_X - 4.0), sea * (SEA_X + 0.6), chunk_length, 0.012, _plain_material("wet_sand", WET_SAND_COLOR, 0.35))
	var sea_mat: Material = NatureFX.get_water_material("sea")
	if sea_mat == null:
		sea_mat = _plain_material("sea", SEA_COLOR, 0.55)
	_add_plane(root, "Sea", sea * SEA_X, sea * SEA_FAR_X, chunk_length, SEA_Y, sea_mat)

	# Surf: white foam lines along the shore and a little out at sea.
	for x: float in [SEA_X + 0.6, SEA_X + 4.0, SEA_X + 8.5]:
		_add(plan, "surf", Vector3(sea * (x + randf_range(-0.4, 0.4)), SEA_Y + 0.015, 0.0), 0.0, 1.0)

	# A painted fishing boat drawn up on the sand, now and then.
	if posmod(chunk_index, 3) == 1:
		_add(plan, "sea_boat", Vector3(sea * randf_range(13.0, 17.0), 0.0, _z(chunk_length)), PI * 0.5 + randf_range(-0.5, 0.5), 1.0)
	if randf() < 0.35:
		_add(plan, "sail_boat", Vector3(sea * randf_range(50.0, 110.0), SEA_Y - 0.08, _z(chunk_length)), PI * 0.5, randf_range(1.2, 1.5))

	for side: float in [-1.0, 1.0]:
		for i in _count(p["umbrellas"]):
			var x: float = randf_range(7.0, 12.0)
			_try_add(plan, "umbrella", Vector3(side * x, 0.0, _z(chunk_length)), _face_road(side) + randf_range(-0.4, 0.4), 1.0, 1.8)
		for i in _count(p["crabs"]):
			_add(plan, "crab", Vector3(side * randf_range(4.8, 16.0), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.9, 1.3))
		for i in _count(p["shells"]):
			_add(plan, "shells", Vector3(side * randf_range(4.8, 14.0), 0.0, _z(chunk_length)), randf() * TAU, 1.0)

	# Jhau forest and coconut palms on the land side.
	for i in _count(p["jhau"]):
		_try_add(plan, "jhau", Vector3(land * randf_range(13.0, 34.0), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.85, 1.2), 1.4)
	# Marine Drive has its own palm avenue (BenchmarkScenery).
	if randf() < 0.6 and not AdventureMode.paved_road():
		_try_add(plan, "coconut", Vector3(land * randf_range(9.0, 12.0), 0.0, _z(chunk_length)), randf() * TAU, randf_range(0.9, 1.1), 1.2)


# =============================================================================
# VILLAGE FAIR (অক্ষর মেলা)
# =============================================================================

static func plan_fair(plan: Dictionary, root: Node3D, chunk_index: int, chunk_length: float, level: String, view_range: float) -> void:
	var p: Dictionary = profile_for(level)
	var stall_kinds: Array[String] = ["stall", "stall_b", "stall_c"]
	for side: float in [-1.0, 1.0]:
		plan["clear"].append(_rect(side * 4.5, side * 13.0, 0.0, -chunk_length))
		var face: float = _face_road(side)
		# Two stalls per side, lit by a row of bulbs, a lantern at a corner.
		for k in 2:
			var z: float = -chunk_length * (float(k) + 0.5) * 0.5 + randf_range(-0.6, 0.6)
			var pos := Vector3(side * 8.2, 0.0, z)
			var kind: String = stall_kinds[posmod(chunk_index * 2 + k + (1 if side > 0.0 else 0), stall_kinds.size())]
			_add(plan, kind, pos, face, 1.0)
			_add(plan, "stall_lights", pos, face, 1.0)
			plan["occupied"].append(_rect(side * 6.0, side * 10.0, z + 2.0, z - 2.0))
		# Paper flags behind the stalls and a string of bulbs over them.
		_add(plan, "flags", Vector3(side * 10.8, 0.0, -2.0 - randf_range(0.0, 2.0)), 0.0, 1.0)
		_add(plan, "bulbs", Vector3(side * 5.6, 0.0, -6.0), 0.0, 1.0)
		_add(plan, "lantern", Vector3(side * 5.7, 0.0, -6.0), 0.0, 1.0)
		_add(plan, "lantern", Vector3(side * 5.7, 0.0, -14.0), 0.0, 1.0)
		if randf() < float(p["balloons"]):
			_add(plan, "balloons", Vector3(side * randf_range(5.0, 5.6), 0.0, _z(chunk_length)), randf() * TAU, 1.0)

	# A nagordola every few chunks, on alternating sides.
	var every: int = int(p["wheel_every"])
	if every > 0 and posmod(chunk_index, every) == 0:
		var side: float = 1.0 if posmod(chunk_index / every, 2) == 0 else -1.0
		var z: float = -chunk_length * 0.5
		var x: float = side * randf_range(17.0, 20.0)
		_add(plan, "wheel_stand", Vector3(x, 0.0, z), PI * 0.5, 1.0)
		plan["occupied"].append(_rect(x - 5.0, x + 5.0, z - 5.0, z + 5.0))
		_add_wheel(root, Vector3(x, PlaceMeshes.WHEEL_HUB_Y, z), bool(p["wheel_spin"]), view_range)


## Trees behind the fair come from VillageScenery's tree line.
static func fair_tree_line_x() -> float:
	return 15.0


## The turning nagordola wheel: its own node, spun slowly by Spinner.
static func _add_wheel(root: Node3D, hub: Vector3, spin: bool, view_range: float) -> void:
	var holder := Node3D.new()
	holder.name = "Nagordola"
	holder.position = hub
	holder.rotation.y = PI * 0.5
	root.add_child(holder)
	var wheel := MeshInstance3D.new()
	wheel.name = "Wheel"
	wheel.mesh = PlaceMeshes.get_mesh("wheel")
	wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fx: Material = NatureFX.get_prop_material("wheel")
	if fx != null:
		wheel.material_override = fx
	if view_range > 0.0:
		wheel.visibility_range_end = view_range + 20.0
	if spin:
		wheel.set_script(SpinnerScript)
		wheel.set("speed", 0.35)
	holder.add_child(wheel)


# =============================================================================
# SIGNBOARD
# =============================================================================

## The place's name on a green signboard beside the road, like the
## Sundarbans sign.
static func add_sign(root: Node3D, place: String, view_range: float) -> void:
	var text: String = String(SIGN_TEXTS.get(place, ""))
	# The adventure modes name the real place: "সিলেটের চা বাগান".
	var adventure_text: String = AdventureMode.sign_text()
	if adventure_text != "":
		text = adventure_text
	if text == "":
		return
	# The beach sign stands on the land side, the ghat sign on the village side.
	var side: float = 1.0
	if place == "beach":
		side = -SEA_SIDE
	elif place == "ghat":
		side = -RIVER_SIDE
	var sign_root := Node3D.new()
	sign_root.name = "PlaceSign"
	sign_root.position = Vector3(side * 5.4, 0.0, -3.0)
	if place == "guava":
		sign_root.position = Vector3(side * 7.6, 0.0, -3.0)
	elif place == "haor":
		# On a bamboo post standing in the water.
		sign_root.position = Vector3(side * 5.6, -0.25, -3.0)
	sign_root.rotation.y = -side * 0.35
	root.add_child(sign_root)
	var board := MeshInstance3D.new()
	board.name = "Board"
	board.mesh = VillageMeshes.get_mesh("sign")
	board.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sign_root.add_child(board)
	var label := Label3D.new()
	label.name = "Text"
	label.text = text
	if _sign_font == null and ResourceLoader.exists(UiThemeAssets.FONT_BANGLA):
		_sign_font = load(UiThemeAssets.FONT_BANGLA) as Font
	label.font = _sign_font
	label.font_size = 96 if text.length() <= 8 else (72 if text.length() <= 14 else 54)
	label.pixel_size = 0.0042
	label.outline_size = 0
	label.modulate = Color(1.0, 0.92, 0.62)
	label.double_sided = false
	label.position = Vector3(0.0, 1.6, 0.12)
	sign_root.add_child(label)
	if view_range > 0.0:
		board.visibility_range_end = view_range
		label.visibility_range_end = view_range


# =============================================================================
# HELPERS
# =============================================================================

static func _face_road(side: float) -> float:
	return -PI * 0.5 if side > 0.0 else PI * 0.5


static func _add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, shade: float = -1.0) -> void:
	if shade < 0.0:
		shade = randf_range(0.88, 1.0)
	var items: Dictionary = plan["items"]
	if not items.has(kind):
		items[kind] = []
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale))
	(items[kind] as Array).append([Transform3D(basis, pos), Color(shade, shade, shade)])


static func _try_add(plan: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float, half: float) -> bool:
	var point := Vector2(pos.x, pos.z)
	for rect in plan["occupied"]:
		if (rect as Rect2).grow(half * 0.6).has_point(point):
			return false
	_add(plan, kind, pos, yaw, scale)
	plan["occupied"].append(Rect2(pos.x - half * 0.7, pos.z - half * 0.7, half * 1.4, half * 1.4))
	return true


static func _count(range_value: Vector2i) -> int:
	return randi_range(range_value.x, range_value.y)


static func _z(chunk_length: float) -> float:
	return randf_range(-1.0, -chunk_length + 1.0)


static func _rect(x_a: float, x_b: float, z_a: float, z_b: float) -> Rect2:
	return Rect2(minf(x_a, x_b), minf(z_a, z_b), absf(x_b - x_a), absf(z_b - z_a))


## A flat plane between x_a and x_b over the whole chunk.
static func _add_plane(root: Node3D, node_name: String, x_a: float, x_b: float, chunk_length: float, y: float, material: Material) -> void:
	var width: float = absf(x_b - x_a)
	var key: String = "%.2f_%.2f" % [width, chunk_length]
	var plane: PlaneMesh = _planes.get(key)
	if plane == null:
		plane = PlaneMesh.new()
		plane.size = Vector2(width, chunk_length)
		_planes[key] = plane
	var mesh := MeshInstance3D.new()
	mesh.name = node_name
	mesh.mesh = plane
	mesh.material_override = material
	mesh.position = Vector3((x_a + x_b) * 0.5, y, -chunk_length * 0.5)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mesh)


static func _plain_material(key: String, color: Color, roughness: float) -> StandardMaterial3D:
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if roughness < 0.3:
		material.metallic_specular = 0.7
	_materials[key] = material
	return material
