extends RefCounted
## ExtremeSections - the set pieces of an Extreme track (ExtremeTrack.pieces)
## built into the chunks they cross: a mountain tunnel with lights along the
## walls, and a steel truss bridge over a river. The scenery that would
## stand inside them (trees, houses, posts near the road) is hidden in that
## stretch. The boat's bridges are its pillar rows (ExtremeSpawner).
##
## Looks only: the game itself (lanes, hazards, hits) is not changed here.

const ExtremeTrack = preload("res://scripts/extreme/extreme_track.gd")

static var _mats: Dictionary = {}
static var _meshes: Dictionary = {}


static func decorate(chunk: Node3D, chunk_length: float, ride: String) -> void:
	if ride == "boat":
		return
	var s0: float = -chunk.position.z
	var s1: float = s0 + chunk_length
	for p in ExtremeTrack.pieces:
		var a: float = p["start"]
		var b: float = p["end"]
		if b <= s0 or a >= s1:
			if a >= s1:
				break
			continue
		var from_s := maxf(a, s0)
		var to_s := minf(b, s1)
		# Chunk-local z of track metre s: -s - chunk.position.z.
		var z_near := -from_s - chunk.position.z
		var z_far := -to_s - chunk.position.z
		var kind: String = p["kind"]
		var band := 9.5 if kind == "tunnel" else 30.0
		_clear_band(chunk, z_far, z_near, band)
		var root := Node3D.new()
		root.name = "Section_%s" % kind
		chunk.add_child(root)
		if kind == "tunnel":
			_tunnel(root, z_far, z_near, is_equal_approx(from_s, a), is_equal_approx(to_s, b), from_s)
		else:
			_bridge(root, z_far, z_near, is_equal_approx(from_s, a), is_equal_approx(to_s, b), from_s)


## Hides small scenery inside |x| < band between z_far and z_near (chunk
## local), and folds away MultiMesh instances there.
static func _clear_band(chunk: Node3D, z_far: float, z_near: float, band: float) -> void:
	var inv := chunk.global_transform.affine_inverse()
	for node in _visuals(chunk):
		if node.get_parent() is Node3D and str((node.get_parent() as Node).name).begins_with("Section_"):
			continue
		if _is_gameplay(node, chunk):
			continue
		if node is MultiMeshInstance3D:
			_fold_instances(node as MultiMeshInstance3D, inv, z_far, z_near, band)
			continue
		var vi := node as VisualInstance3D
		var box: AABB = vi.global_transform * vi.get_aabb()
		box = inv * box
		if box.size.x > 14.0 or box.size.z > 14.0:
			continue
		var c := box.get_center()
		if absf(c.x) < band and c.z > z_far - 1.0 and c.z < z_near + 1.0:
			vi.visible = false


static func _visuals(root: Node) -> Array[Node]:
	var out: Array[Node] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is VisualInstance3D:
			out.append(n)
		for child in n.get_children():
			stack.append(child)
	return out


static func _is_gameplay(node: Node, chunk: Node3D) -> bool:
	var n := node
	while n != null and n != chunk:
		if n.is_in_group("extreme_hazards") or n is Area3D or str(n.name).begins_with("Extreme_"):
			return true
		n = n.get_parent()
	return false


static func _fold_instances(mmi: MultiMeshInstance3D, inv: Transform3D, z_far: float, z_near: float, band: float) -> void:
	var mm := mmi.multimesh
	if mm == null or mm.transform_format != MultiMesh.TRANSFORM_3D:
		return
	var to_chunk := inv * mmi.global_transform
	for i in mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count:
		var t := mm.get_instance_transform(i)
		var p := to_chunk * t.origin
		if absf(p.x) < band and p.z > z_far and p.z < z_near:
			mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.0001), t.origin))


# =============================================================================
# Tunnel
# =============================================================================

static func _tunnel(root: Node3D, z_far: float, z_near: float, entrance: bool, exit_end: bool, from_s: float) -> void:
	var length := z_near - z_far
	var mid := (z_near + z_far) * 0.5
	var wall := _mat("tunnel_wall", Color("4A4640"), 0.95)
	var road_dark := _mat("tunnel_floor", Color("2B2A28"), 0.9)
	var rock := _mat("tunnel_rock", Color("6B6258"), 1.0)
	var grass := _mat("tunnel_grass", Color("4F7A35"), 1.0)
	var lamp := _glow("tunnel_lamp", Color(1.0, 0.78, 0.45), 3.2)
	var strip := _glow("tunnel_strip", Color(0.35, 0.85, 1.0), 2.0)
	var warn := _glow("tunnel_warn", Color(1.0, 0.55, 0.1), 2.2)
	# Walls and roof.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(1.0, 6.8, length), wall, Vector3(5.0 * side, 3.4, mid))
		_box(root, Vector3(0.12, 0.12, length), strip, Vector3(4.45 * side, 1.0, mid))
		_box(root, Vector3(0.6, 0.25, length), _mat("tunnel_kerb", Color("8C877E"), 0.9), Vector3(4.2 * side, 0.12, mid))
		# The mountain the tunnel goes through.
		_box(root, Vector3(18.0, 16.0, length + 0.2), rock, Vector3(14.5 * side, 7.0, mid))
	_box(root, Vector3(11.0, 1.0, length), wall, Vector3(0.0, 7.0, mid))
	_box(root, Vector3(40.0, 9.0, length + 0.2), rock, Vector3(0.0, 12.0, mid))
	_box(root, Vector3(40.0, 0.6, length + 0.2), grass, Vector3(0.0, 16.6, mid))
	_box(root, Vector3(8.2, 0.02, length), road_dark, Vector3(0.0, 0.015, mid))
	# A lamp on the roof every 8 m of track (lined up across chunks).
	var first := ceilf(from_s / 8.0) * 8.0
	var s := first
	while s < from_s + length:
		var z := z_near - (s - from_s)
		_box(root, Vector3(2.4, 0.12, 0.5), lamp, Vector3(0.0, 6.42, z))
		for side in [-1.0, 1.0]:
			_box(root, Vector3(0.1, 0.5, 0.9), lamp, Vector3(4.46 * side, 5.2, z))
		s += 8.0
	if entrance:
		# The portal: a stone face around the mouth, with warning stripes.
		var face := _mat("tunnel_face", Color("8A7F70"), 0.95)
		for side in [-1.0, 1.0]:
			_box(root, Vector3(22.0, 18.0, 2.0), face, Vector3(16.5 * side, 8.0, z_near - 1.0))
		_box(root, Vector3(11.0, 11.0, 2.0), face, Vector3(0.0, 13.0, z_near - 1.0))
		for i in 6:
			_box(root, Vector3(1.6, 0.5, 0.1), warn if i % 2 == 0 else _mat("tunnel_black", Color("1E1E1E"), 0.6), Vector3(-4.0 + i * 1.6, 7.3, z_near + 0.02))
		var sign := _box(root, Vector3(3.2, 0.9, 0.12), _glow("tunnel_sign", Color(0.1, 0.55, 0.25), 0.9), Vector3(0.0, 8.6, z_near + 0.05))
		sign.name = "TunnelSign"
	if exit_end:
		for side in [-1.0, 1.0]:
			_box(root, Vector3(22.0, 18.0, 2.0), _mat("tunnel_face", Color("8A7F70"), 0.95), Vector3(16.5 * side, 8.0, z_far + 1.0))
		_box(root, Vector3(11.0, 11.0, 2.0), _mat("tunnel_face", Color("8A7F70"), 0.95), Vector3(0.0, 13.0, z_far + 1.0))


# =============================================================================
# Bridge
# =============================================================================

static func _bridge(root: Node3D, z_far: float, z_near: float, start: bool, end: bool, from_s: float) -> void:
	var length := z_near - z_far
	var mid := (z_near + z_far) * 0.5
	var water := _mat("bridge_river", Color(0.20, 0.42, 0.50, 1.0), 0.15)
	water.metallic = 0.2
	var steel := _mat("bridge_steel", Color("C0392B"), 0.5)
	steel.metallic = 0.4
	var concrete := _mat("bridge_concrete", Color("A39E94"), 0.9)
	var rail := _mat("bridge_rail", Color("E8E4DA"), 0.6)
	var light := _glow("bridge_light", Color(1.0, 0.85, 0.55), 2.6)
	# The river on both sides, and the deck's edge.
	for side in [-1.0, 1.0]:
		_box(root, Vector3(42.0, 0.04, length + 0.1), water, Vector3(25.5 * side, 0.05, mid))
		_box(root, Vector3(0.5, 0.55, length), concrete, Vector3(4.35 * side, 0.27, mid))
		_box(root, Vector3(0.08, 0.08, length), rail, Vector3(4.35 * side, 1.15, mid))
		# Steel truss: a bottom chord, a top chord.
		_box(root, Vector3(0.35, 0.45, length), steel, Vector3(4.9 * side, 0.8, mid))
		_box(root, Vector3(0.35, 0.45, length), steel, Vector3(4.9 * side, 6.6, mid))
	# Uprights, diagonals, roof beams and lamps every 6 m (lined up).
	var s := ceilf(from_s / 6.0) * 6.0
	var n := int(s / 6.0)
	while s < from_s + length:
		var z := z_near - (s - from_s)
		for side in [-1.0, 1.0]:
			_box(root, Vector3(0.3, 6.0, 0.3), steel, Vector3(4.9 * side, 3.7, z))
			var diag := _box(root, Vector3(0.22, 8.4, 0.22), steel, Vector3(4.9 * side, 3.7, z - 3.0))
			diag.rotation.x = (0.62 if n % 2 == 0 else -0.62)
			_box(root, Vector3(0.12, 1.1, 0.12), rail, Vector3(4.35 * side, 0.6, z))
			# A pillar down into the river.
			_box(root, Vector3(1.2, 1.0, 1.2), concrete, Vector3(6.2 * side, 0.4, z))
		_box(root, Vector3(10.1, 0.3, 0.3), steel, Vector3(0.0, 6.8, z))
		if n % 2 == 0:
			_box(root, Vector3(0.5, 0.12, 0.3), light, Vector3(0.0, 6.6, z))
		s += 6.0
		n += 1
	if start or end:
		var z_end := z_near if start else z_far
		for side in [-1.0, 1.0]:
			_box(root, Vector3(1.0, 8.0, 1.0), concrete, Vector3(5.2 * side, 4.0, z_end))
		_box(root, Vector3(11.4, 1.0, 1.0), concrete, Vector3(0.0, 7.6, z_end))


# =============================================================================
# Helpers
# =============================================================================

static func _box(root: Node3D, size: Vector3, mat: Material, pos: Vector3) -> MeshInstance3D:
	var key := str(size)
	var mesh: BoxMesh = _meshes.get(key)
	if mesh == null:
		mesh = BoxMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)
	return mi


static func _mat(key: String, color: Color, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.get(key)
	if m == null:
		m = StandardMaterial3D.new()
		m.albedo_color = color
		m.roughness = rough
		_mats[key] = m
	return m


static func _glow(key: String, color: Color, energy: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.get(key)
	if m == null:
		m = StandardMaterial3D.new()
		m.albedo_color = color
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = energy
		_mats[key] = m
	return m
