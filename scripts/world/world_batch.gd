extends Node3D
## WorldBatch - every copy of the same thing along the run in one draw call.
##
## The road is made of chunks, and each chunk used to draw its own palms,
## grass, field ridges and road pieces: the same mango tree cost one draw
## call per chunk, and every grass tuft one of its own. Here a mesh has one
## MultiMesh for the whole road ahead. A chunk hands over its copies when it
## is made; when it is gone (or lies behind the camera, or beyond the view
## range of that thing) its copies leave the list.
##
## Lives in the chunk container, so it slides along with the chunks.

const CHECK_EVERY := 0.1
## Chunks ending this far behind the runner are out of the camera's sight.
const BEHIND_Z := 9.0


class Kind:
	var node: MultiMeshInstance3D
	var colored := false
	var dirty := false
	var parts: Dictionary = {}   # chunk -> Part


class Part:
	var buffer := PackedFloat32Array()
	var count := 0
	var box := AABB()
	var view_range := 0.0
	var shown := true


var _kinds: Dictionary = {}   # "mesh|material|cast" -> Kind
var _wait := 0.0
static var _scene_parts: Dictionary = {}


func _init() -> void:
	# The new-letters card pauses the run just after the first road is made:
	# the village behind it has to appear all the same.
	process_mode = Node.PROCESS_MODE_ALWAYS


## Adds copies of `mesh` for one chunk. `places` are in the chunk's space;
## `colors` (one each) or empty; `view_range` 0 = always drawn.
func add(chunk: Node3D, mesh: Mesh, material: Material, cast: bool, places: Array, colors: Array = [], view_range: float = 0.0) -> void:
	if mesh == null or places.is_empty():
		return
	var colored := not colors.is_empty()
	var key := "%d|%d|%d%d" % [mesh.get_instance_id(), material.get_instance_id() if material else 0, int(cast), int(colored)]
	var kind: Kind = _kinds.get(key)
	if kind == null:
		kind = _make_kind(mesh, material, cast, colored)
		_kinds[key] = kind
	var part: Part = kind.parts.get(chunk)
	if part == null:
		part = Part.new()
		part.shown = _is_ahead(chunk)
		kind.parts[chunk] = part
	part.view_range = view_range
	var mesh_box := mesh.get_aabb()
	for i in places.size():
		var x: Transform3D = chunk.transform * (places[i] as Transform3D)
		var b := x.basis
		var o := x.origin
		part.buffer.append_array(PackedFloat32Array([b.x.x, b.y.x, b.z.x, o.x, b.x.y, b.y.y, b.z.y, o.y, b.x.z, b.y.z, b.z.z, o.z]))
		if colored:
			var c: Color = colors[i]
			part.buffer.append_array(PackedFloat32Array([c.r, c.g, c.b, c.a]))
		var box := x * mesh_box
		part.box = box if part.count == 0 else part.box.merge(box)
		part.count += 1
	kind.dirty = true


## Adds copies of an imported model (its meshes with their own materials).
func add_scene(chunk: Node3D, scene: PackedScene, cast: bool, places: Array) -> void:
	for piece: Array in _pieces_of(scene):
		var moved: Array = []
		for place: Transform3D in places:
			moved.append(place * (piece[1] as Transform3D))
		add(chunk, piece[0], null, cast, moved)


func remove_chunk(chunk: Node3D) -> void:
	for key in _kinds:
		var kind: Kind = _kinds[key]
		if kind.parts.erase(chunk):
			kind.dirty = true


func clear() -> void:
	for key in _kinds:
		(_kinds[key] as Kind).node.queue_free()
	_kinds.clear()


func _process(delta: float) -> void:
	_wait -= delta
	if _wait <= 0.0:
		_wait = CHECK_EVERY
		_check_range()
	for key in _kinds:
		var kind: Kind = _kinds[key]
		if kind.dirty:
			_rebuild(kind)


func _is_ahead(chunk: Node3D) -> bool:
	return chunk.global_position.z - float(chunk.get("chunk_length")) < BEHIND_Z


func _check_range() -> void:
	var camera := get_viewport().get_camera_3d()
	var eye := to_local(camera.global_position) if camera else Vector3.ZERO
	var ahead := {}
	for key in _kinds:
		var kind: Kind = _kinds[key]
		for chunk: Node3D in kind.parts:
			if not ahead.has(chunk):
				ahead[chunk] = is_instance_valid(chunk) and _is_ahead(chunk)
			var part: Part = kind.parts[chunk]
			var show: bool = ahead[chunk] and (part.view_range <= 0.0 or eye.distance_to(part.box.get_center()) <= part.view_range)
			if show != part.shown:
				part.shown = show
				kind.dirty = true


func _rebuild(kind: Kind) -> void:
	kind.dirty = false
	var buffer := PackedFloat32Array()
	var count := 0
	var box := AABB()
	for chunk in kind.parts:
		var part: Part = kind.parts[chunk]
		if part.shown:
			buffer.append_array(part.buffer)
			box = part.box if count == 0 else box.merge(part.box)
			count += part.count
	kind.node.visible = count > 0
	if count == 0:
		return
	var mm := kind.node.multimesh
	# Room for a few more, so most changes only refill the list.
	if count > mm.instance_count:
		mm.instance_count = count + count / 4 + 1
	buffer.resize(mm.instance_count * (16 if kind.colored else 12))
	mm.buffer = buffer
	mm.visible_instance_count = count
	kind.node.custom_aabb = box


func _make_kind(mesh: Mesh, material: Material, cast: bool, colored: bool) -> Kind:
	var kind := Kind.new()
	kind.colored = colored
	kind.node = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colored
	mm.mesh = mesh
	kind.node.multimesh = mm
	kind.node.material_override = material
	kind.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kind.node)
	return kind


## The meshes inside an imported model: [[mesh, place], ...].
static func _pieces_of(scene: PackedScene) -> Array:
	if not _scene_parts.has(scene):
		var out: Array = []
		var root := scene.instantiate()
		_walk(root, Transform3D.IDENTITY, out)
		root.free()
		_scene_parts[scene] = out
	return _scene_parts[scene]


static func _walk(node: Node, at: Transform3D, out: Array) -> void:
	var here := at * (node as Node3D).transform if node is Node3D else at
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append([(node as MeshInstance3D).mesh, here])
	for child in node.get_children():
		_walk(child, here, out)
