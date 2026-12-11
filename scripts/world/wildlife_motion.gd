extends Node3D
## WildlifeMotion - Birds and butterflies that make the village feel alive
## (nature theme, Medium and High).
##
## Birds: every few seconds a small flock of shaliks (mynas) is pecking on the
## grass beside the road ahead. When the runner comes close they take off one
## after another, flapping, and fly up and away from the road.
##
## Butterflies: a few yellow, orange, white, blue and pink butterflies flutter
## low beside the road ahead. Ones the runner has passed come back further
## ahead, so the same few are reused.
##
## Cost: two MultiMeshes (one draw call each, no shadows), a few dozen
## transforms set on the CPU per frame. The wing beat itself is done in
## NatureFX's flap shader.

const NatureFX = preload("res://scripts/world/nature_fx.gd")

const MAX_BIRDS: int = 8
const BIRD_BODY_HALF_WIDTH: float = 0.05
const BIRD_GROUND_Y: float = 0.06
const BIRD_TAKEOFF_DISTANCE: float = 16.0
const BUTTERFLY_BODY_HALF_WIDTH: float = 0.01
const BUTTERFLY_SCALE: float = 1.5
const HIDDEN: Transform3D = Transform3D(Basis(), Vector3(0.0, -1000.0, 0.0))
## Never cull: the flocks move with the runner the whole run.
const ALWAYS_VISIBLE_AABB: AABB = AABB(Vector3(-200.0, -50.0, -1.0e6), Vector3(400.0, 200.0, 2.0e6))

const BIRD_BROWN: Color = Color(0.26, 0.19, 0.14)
const BIRD_DARK: Color = Color(0.09, 0.08, 0.08)
const BIRD_WING_PATCH: Color = Color(0.92, 0.91, 0.86)
const BIRD_BEAK: Color = Color(0.97, 0.76, 0.16)

const BUTTERFLY_COLORS: Array[Color] = [
	Color(0.98, 0.86, 0.20),  # grass yellow
	Color(0.99, 0.58, 0.16),  # plain tiger orange
	Color(0.97, 0.97, 0.94),  # white
	Color(0.55, 0.78, 0.99),  # blue
	Color(0.99, 0.70, 0.80),  # pink
]

var _bird_multimesh: MultiMesh = null
var _birds: Array[Dictionary] = []
var _next_flock: float = 3.0

var _butterfly_multimesh: MultiMesh = null
var _butterflies: Array[Dictionary] = []

var _time: float = 0.0


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	if NatureFX.birds_enabled():
		_setup_birds()
	var count: int = NatureFX.butterfly_count()
	if count > 0:
		_setup_butterflies(count)


func _process(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	_time += delta
	var cam_z: float = camera.global_position.z
	if _bird_multimesh != null:
		_update_birds(delta, cam_z)
	if _butterfly_multimesh != null:
		_update_butterflies(delta, cam_z)


# =============================================================================
# BIRDS
# =============================================================================

func _setup_birds() -> void:
	_bird_multimesh = _make_multimesh(_build_bird_mesh(), MAX_BIRDS)
	_add_instance("Birds", _bird_multimesh, NatureFX.get_flap_material(BIRD_BODY_HALF_WIDTH))
	for i in MAX_BIRDS:
		_birds.append({"active": false})
		_bird_multimesh.set_instance_transform(i, HIDDEN)


func _update_birds(delta: float, cam_z: float) -> void:
	var any_active: bool = false
	for i in _birds.size():
		var bird: Dictionary = _birds[i]
		if not bool(bird["active"]):
			continue
		any_active = true
		var pos: Vector3 = bird["pos"]
		var fold: float = bird["fold"]
		var custom := Color(0.0, 0.0, bird["phase"], 0.0)

		if not bool(bird["flying"]):
			if pos.z - cam_z > -BIRD_TAKEOFF_DISTANCE:
				bird["delay"] = float(bird["delay"]) - delta
				if float(bird["delay"]) <= 0.0:
					bird["flying"] = true
			# Pecking: little dips and turns.
			var peck: float = maxf(0.0, sin(_time * 7.0 + float(bird["phase"])))
			pos.y = BIRD_GROUND_Y + peck * 0.012
			var pitch: float = -peck * 0.35
			var xform := Transform3D(Basis(Vector3.UP, bird["yaw"]) * Basis(Vector3.RIGHT, pitch) * Basis.from_scale(Vector3(fold, 1.0, 1.0)), pos)
			_bird_multimesh.set_instance_transform(i, xform)
		else:
			var vel: Vector3 = bird["vel"]
			vel.y += 1.2 * delta
			pos += vel * delta
			bird["vel"] = vel
			fold = minf(1.0, fold + delta * 4.0)
			bird["fold"] = fold
			var yaw: float = atan2(-vel.x, -vel.z)
			var pitch: float = clampf(atan2(vel.y, Vector2(vel.x, vel.z).length()) * 0.6, -0.3, 0.7)
			var xform := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Basis.from_scale(Vector3(fold, 1.0, 1.0)), pos)
			_bird_multimesh.set_instance_transform(i, xform)
			custom = Color(bird["beat"], 1.1, bird["phase"], 0.0)
			if pos.y > 30.0 or pos.z > cam_z + 8.0:
				bird["active"] = false
				_bird_multimesh.set_instance_transform(i, HIDDEN)
		bird["pos"] = pos
		_bird_multimesh.set_instance_custom_data(i, custom)

	if not any_active:
		_next_flock -= delta
		if _next_flock <= 0.0:
			_spawn_flock(cam_z)
			_next_flock = randf_range(4.0, 8.0)


func _spawn_flock(cam_z: float) -> void:
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var center_z: float = cam_z - randf_range(42.0, 55.0)
	var count: int = randi_range(4, MAX_BIRDS - 1)
	for i in count:
		var bird: Dictionary = _birds[i]
		bird["active"] = true
		bird["flying"] = false
		bird["fold"] = 0.42
		bird["pos"] = Vector3(side * randf_range(4.4, 5.2), BIRD_GROUND_Y, center_z + randf_range(-1.8, 1.8))
		bird["yaw"] = randf() * TAU
		bird["phase"] = randf() * TAU
		bird["beat"] = randf_range(20.0, 26.0)
		bird["delay"] = randf_range(0.0, 0.45)
		bird["vel"] = Vector3(side * randf_range(1.5, 3.2), randf_range(2.6, 4.0), randf_range(-3.0, -0.5))


## A shalik about 0.35 m long with 0.5 m wings: brown body, black head,
## yellow beak and white patches near the wing tips. Faces -Z.
func _build_bird_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	_octahedron(st, Vector3(0.0, 0.0, 0.0), Vector3(BIRD_BODY_HALF_WIDTH, 0.05, 0.13), BIRD_BROWN)
	_octahedron(st, Vector3(0.0, 0.03, -0.14), Vector3(0.04, 0.04, 0.05), BIRD_DARK)
	_tri(st, Vector3(-0.015, 0.03, -0.18), Vector3(0.015, 0.03, -0.18), Vector3(0.0, 0.025, -0.24), BIRD_BEAK)
	_tri(st, Vector3(-0.04, 0.0, 0.10), Vector3(0.04, 0.0, 0.10), Vector3(0.0, 0.01, 0.25), BIRD_DARK)
	for s: float in [-1.0, 1.0]:
		var root_a := Vector3(s * BIRD_BODY_HALF_WIDTH, 0.01, -0.06)
		var root_b := Vector3(s * BIRD_BODY_HALF_WIDTH, 0.01, 0.07)
		var mid_a := Vector3(s * 0.18, 0.01, -0.04)
		var mid_b := Vector3(s * 0.18, 0.01, 0.06)
		var tip_a := Vector3(s * 0.27, 0.01, -0.01)
		var tip_b := Vector3(s * 0.26, 0.01, 0.05)
		_quad(st, root_a, mid_a, mid_b, root_b, BIRD_BROWN)
		_quad(st, mid_a, tip_a, tip_b, mid_b, BIRD_WING_PATCH)
	st.generate_normals()
	return st.commit()


# =============================================================================
# BUTTERFLIES
# =============================================================================

func _setup_butterflies(count: int) -> void:
	_butterfly_multimesh = _make_multimesh(_build_butterfly_mesh(), count)
	_add_instance("Butterflies", _butterfly_multimesh, NatureFX.get_flap_material(BUTTERFLY_BODY_HALF_WIDTH))
	for i in count:
		var butterfly: Dictionary = {}
		butterfly["color"] = BUTTERFLY_COLORS[i % BUTTERFLY_COLORS.size()]
		_butterflies.append(butterfly)
		_respawn_butterfly(butterfly, 0.0, true)
		_butterfly_multimesh.set_instance_color(i, butterfly["color"])
		_butterfly_multimesh.set_instance_custom_data(i, Color(butterfly["beat"], 1.5, butterfly["phase"], 0.0))


func _respawn_butterfly(butterfly: Dictionary, cam_z: float, first: bool) -> void:
	var side: float = 1.0 if randf() < 0.5 else -1.0
	var ahead: float = randf_range(10.0, 55.0) if first else randf_range(35.0, 55.0)
	butterfly["anchor"] = Vector3(side * randf_range(4.3, 7.5), randf_range(0.45, 1.3), cam_z - ahead)
	butterfly["wander"] = Vector3(randf_range(-0.3, 0.3), 0.0, randf_range(-0.3, 0.3))
	butterfly["freq"] = Vector3(randf_range(0.8, 1.4), randf_range(1.6, 2.6), randf_range(0.7, 1.3))
	butterfly["phase"] = randf() * TAU
	butterfly["beat"] = randf_range(15.0, 20.0)
	butterfly["prev"] = butterfly["anchor"]


func _update_butterflies(delta: float, cam_z: float) -> void:
	for i in _butterflies.size():
		var butterfly: Dictionary = _butterflies[i]
		var anchor: Vector3 = butterfly["anchor"]
		if anchor.z > cam_z + 4.0:
			_respawn_butterfly(butterfly, cam_z, false)
			_butterfly_multimesh.set_instance_custom_data(i, Color(butterfly["beat"], 1.5, butterfly["phase"], 0.0))
			anchor = butterfly["anchor"]
		anchor += (butterfly["wander"] as Vector3) * delta
		# Keep them off the road and out of the sky.
		anchor.x = signf(anchor.x) * clampf(absf(anchor.x), 4.3, 8.0)
		butterfly["anchor"] = anchor
		var f: Vector3 = butterfly["freq"]
		var ph: float = butterfly["phase"]
		var pos: Vector3 = anchor + Vector3(
			sin(_time * f.x + ph) * 0.5,
			sin(_time * f.y + ph * 1.7) * 0.18 + absf(sin(_time * f.y * 2.0 + ph)) * 0.06,
			cos(_time * f.z + ph) * 0.5
		)
		var prev: Vector3 = butterfly["prev"]
		var move: Vector3 = pos - prev
		butterfly["prev"] = pos
		var yaw: float = atan2(-move.x, -move.z) if Vector2(move.x, move.z).length() > 0.0005 else ph
		var basis := Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * BUTTERFLY_SCALE)
		_butterfly_multimesh.set_instance_transform(i, Transform3D(basis, pos))


## A small butterfly, 0.18 m across (drawn 1.5x): fore and hind wings, pale
## at the root and darker at the edges, tinted by the instance colour.
func _build_butterfly_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var body := Color(0.14, 0.11, 0.09)
	var root := Color(1.0, 1.0, 1.0)
	var edge := Color(0.45, 0.40, 0.36)
	_octahedron(st, Vector3(0.0, 0.0, 0.0), Vector3(BUTTERFLY_BODY_HALF_WIDTH, 0.01, 0.045), body)
	for s: float in [-1.0, 1.0]:
		var ra := Vector3(s * BUTTERFLY_BODY_HALF_WIDTH, 0.0, -0.015)
		var rb := Vector3(s * BUTTERFLY_BODY_HALF_WIDTH, 0.0, 0.015)
		# Forewing.
		_tri_colors(st, ra, Vector3(s * 0.095, 0.0, -0.055), Vector3(s * 0.085, 0.0, 0.015), root, edge, edge.lerp(root, 0.4))
		_tri_colors(st, ra, Vector3(s * 0.085, 0.0, 0.015), rb, root, edge.lerp(root, 0.4), root)
		# Hindwing.
		_tri_colors(st, rb, Vector3(s * 0.07, 0.0, 0.03), Vector3(s * 0.035, 0.0, 0.075), root, edge.lerp(root, 0.3), edge)
	st.generate_normals()
	return st.commit()


# =============================================================================
# HELPERS
# =============================================================================

func _make_multimesh(mesh: Mesh, count: int) -> MultiMesh:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = true
	multimesh.mesh = mesh
	multimesh.instance_count = count
	multimesh.custom_aabb = ALWAYS_VISIBLE_AABB
	for i in count:
		multimesh.set_instance_color(i, Color.WHITE)
		multimesh.set_instance_custom_data(i, Color(0.0, 0.0, 0.0, 0.0))
	return multimesh


func _add_instance(node_name: String, multimesh: MultiMesh, material: Material) -> void:
	var instance := MultiMeshInstance3D.new()
	instance.name = node_name
	instance.multimesh = multimesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


static func _octahedron(st: SurfaceTool, center: Vector3, radii: Vector3, color: Color) -> void:
	var top := center + Vector3(0.0, radii.y, 0.0)
	var bottom := center - Vector3(0.0, radii.y, 0.0)
	var around: Array[Vector3] = [
		center + Vector3(radii.x, 0.0, 0.0),
		center + Vector3(0.0, 0.0, radii.z),
		center - Vector3(radii.x, 0.0, 0.0),
		center - Vector3(0.0, 0.0, radii.z),
	]
	for i in 4:
		var a: Vector3 = around[i]
		var b: Vector3 = around[(i + 1) % 4]
		_tri(st, a, b, top, color)
		_tri(st, b, a, bottom, color.darkened(0.2))


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	_tri_colors(st, a, b, c, color, color, color)


static func _tri_colors(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.add_vertex(a)
	st.set_color(cb)
	st.add_vertex(b)
	st.set_color(cc)
	st.add_vertex(c)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_tri(st, a, b, c, color)
	_tri(st, a, c, d, color)
