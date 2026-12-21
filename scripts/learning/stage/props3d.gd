extends RefCounted
## Props3D - small low-poly things built in code for the learning stages
## (same faceted, vertex-coloured look as VillageMeshes): a treasure chest
## with a lid that opens, ducks, a hen, balloons, a toy train, a doel's
## nest, a hut door, a glowing jar. Meshes are made once and shared.

const VM = preload("res://scripts/world/village_meshes.gd")

static var _cache: Dictionary = {}


static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	return st


static func _end(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()


static func _cached(key: String, builder: Callable) -> ArrayMesh:
	if not _cache.has(key):
		_cache[key] = builder.call()
	return _cache[key]


## A ball made of a low-poly ring stack (for heads, balloons, fruit).
static func _ball(st: SurfaceTool, center: Vector3, radius: Vector3, color: Color, sides: int = 8, rings: int = 5) -> void:
	var prev: Array[Vector3] = []
	for r in range(rings + 1):
		var a := PI * float(r) / float(rings)
		var y := cos(a) * radius.y
		var rr := sin(a)
		var ring: Array[Vector3] = []
		for k in sides:
			var b := TAU * float(k) / float(sides)
			ring.append(center + Vector3(cos(b) * rr * radius.x, y, sin(b) * rr * radius.z))
		if r > 0:
			var shade := color.darkened(0.10 * float(r) / float(rings))
			for k in sides:
				var a0: Vector3 = prev[k]
				var a1: Vector3 = prev[(k + 1) % sides]
				var b0: Vector3 = ring[k]
				var b1: Vector3 = ring[(k + 1) % sides]
				VM._tri(st, a0, b0, a1, shade)
				VM._tri(st, a1, b0, b1, shade)
		prev = ring


# =============================================================================
# Treasure chest: base and lid are separate meshes, the lid hinges at the back
# =============================================================================

static func chest_base() -> ArrayMesh:
	return _cached("chest_base", func() -> ArrayMesh:
		var st := _begin()
		var wood := Color("9A5B2C")
		var wood_top := Color("B56E36")
		var band := Color("E3B23C")
		VM._box(st, Vector3(0, 0.30, 0), Vector3(1.10, 0.60, 0.72), wood, wood_top)
		for x: float in [-0.40, 0.40]:
			VM._box(st, Vector3(x, 0.30, 0), Vector3(0.10, 0.62, 0.74), band, band)
		VM._box(st, Vector3(0, 0.58, 0.37), Vector3(0.18, 0.18, 0.04), band, band)
		# Gold inside (seen when the lid is up).
		VM._box(st, Vector3(0, 0.58, 0), Vector3(0.96, 0.06, 0.60), Color("F2C94C"), Color("FFE27A"))
		for k in 6:
			_ball(st, Vector3(-0.35 + 0.14 * float(k), 0.64, -0.12 + 0.05 * float(k % 3)), Vector3(0.07, 0.04, 0.07), Color("FFD54A"), 6, 3)
		return _end(st))


static func chest_lid() -> ArrayMesh:
	return _cached("chest_lid", func() -> ArrayMesh:
		var st := _begin()
		var wood := Color("A8642F")
		var band := Color("E3B23C")
		# Built with the hinge (back top edge) at the origin.
		var steps := 5
		for i in steps:
			var a0 := PI * float(i) / float(steps)
			var a1 := PI * float(i + 1) / float(steps)
			var z0 := 0.36 - cos(a0) * 0.36
			var z1 := 0.36 - cos(a1) * 0.36
			var y0 := sin(a0) * 0.26
			var y1 := sin(a1) * 0.26
			VM._quad(st, Vector3(-0.55, y0, z0), Vector3(0.55, y0, z0), Vector3(0.55, y1, z1), Vector3(-0.55, y1, z1), wood.lightened(0.05 * float(i % 2)))
			for x: float in [-0.40, 0.40]:
				VM._quad(st, Vector3(x - 0.05, y0 + 0.01, z0), Vector3(x + 0.05, y0 + 0.01, z0), Vector3(x + 0.05, y1 + 0.01, z1), Vector3(x - 0.05, y1 + 0.01, z1), band)
		# The two curved ends.
		for x: float in [-0.55, 0.55]:
			for i in steps:
				var a0 := PI * float(i) / float(steps)
				var a1 := PI * float(i + 1) / float(steps)
				VM._tri(st, Vector3(x, 0, 0.36), Vector3(x, sin(a0) * 0.26, 0.36 - cos(a0) * 0.36), Vector3(x, sin(a1) * 0.26, 0.36 - cos(a1) * 0.36), wood.darkened(0.15))
		return _end(st))


## A chest Node3D: "lid" child hinges open with rotation.x = -1.9.
static func make_chest() -> Node3D:
	var root := Node3D.new()
	var base := MeshInstance3D.new()
	base.mesh = chest_base()
	root.add_child(base)
	var hinge := Node3D.new()
	hinge.name = "Lid"
	hinge.position = Vector3(0, 0.60, -0.36)
	root.add_child(hinge)
	var lid := MeshInstance3D.new()
	lid.mesh = chest_lid()
	hinge.add_child(lid)
	return root


# =============================================================================
# Animals
# =============================================================================

static func duck() -> ArrayMesh:
	return _cached("duck", func() -> ArrayMesh:
		var st := _begin()
		var white := Color("F7F4EA")
		_ball(st, Vector3(0, 0.22, 0), Vector3(0.26, 0.17, 0.18), white)
		VM._cap(st, VM._ring(Vector3(-0.22, 0.26, 0), 0.08, 4), Vector3(-0.38, 0.34, 0), white.darkened(0.05))
		_ball(st, Vector3(0.20, 0.46, 0), Vector3(0.11, 0.11, 0.10), white)
		VM._cap(st, VM._ring(Vector3(0.30, 0.45, 0), 0.04, 4), Vector3(0.42, 0.43, 0), Color("F2A33A"))
		for z: float in [-0.06, 0.06]:
			_ball(st, Vector3(0.27, 0.49, z), Vector3(0.018, 0.018, 0.018), Color("1A1A1A"), 4, 2)
		return _end(st))


static func hen() -> ArrayMesh:
	return _cached("hen", func() -> ArrayMesh:
		var st := _begin()
		var brown := Color("B5673A")
		_ball(st, Vector3(0, 0.30, 0), Vector3(0.22, 0.20, 0.16), brown)
		VM._cap(st, VM._ring(Vector3(-0.18, 0.36, 0), 0.08, 4), Vector3(-0.34, 0.52, 0), Color("5B3A22"))
		_ball(st, Vector3(0.18, 0.52, 0), Vector3(0.09, 0.10, 0.08), brown.lightened(0.1))
		VM._box(st, Vector3(0.18, 0.64, 0), Vector3(0.10, 0.06, 0.03), Color("D63A2F"), Color("E3473B"))
		VM._cap(st, VM._ring(Vector3(0.26, 0.52, 0), 0.03, 4), Vector3(0.34, 0.51, 0), Color("F2A33A"))
		for z: float in [-0.06, 0.06]:
			VM._stick(st, Vector3(0, 0.12, z), Vector3(0, 0.0, z), 0.015, Color("E8A23A"))
		return _end(st))


## A doel (magpie-robin) sitting: black back, white belly.
static func doel() -> ArrayMesh:
	return _cached("doel", func() -> ArrayMesh:
		var st := _begin()
		var black := Color("1D2230")
		_ball(st, Vector3(0, 0.16, 0), Vector3(0.16, 0.12, 0.11), black)
		_ball(st, Vector3(0.04, 0.11, 0), Vector3(0.12, 0.08, 0.10), Color("F2F2EC"))
		_ball(st, Vector3(0.13, 0.27, 0), Vector3(0.08, 0.08, 0.075), black)
		VM._cap(st, VM._ring(Vector3(0.20, 0.27, 0), 0.02, 4), Vector3(0.27, 0.26, 0), Color("111111"))
		VM._quad(st, Vector3(-0.12, 0.17, -0.02), Vector3(-0.12, 0.17, 0.02), Vector3(-0.32, 0.30, 0.03), Vector3(-0.32, 0.30, -0.03), black)
		for z: float in [-0.05, 0.05]:
			_ball(st, Vector3(0.18, 0.29, z), Vector3(0.012, 0.012, 0.012), Color("FFFFFF"), 4, 2)
		return _end(st))


# =============================================================================
# Things
# =============================================================================

static func balloon(color: Color) -> ArrayMesh:
	return _cached("balloon_%s" % color.to_html(), func() -> ArrayMesh:
		var st := _begin()
		_ball(st, Vector3(0, 0.55, 0), Vector3(0.40, 0.50, 0.40), color, 10, 7)
		VM._cap(st, VM._ring(Vector3(0, 0.06, 0), 0.06, 4), Vector3(0, 0.0, 0), color.darkened(0.2))
		VM._stick(st, Vector3(0, 0.02, 0), Vector3(0.05, -0.9, 0), 0.008, Color("EEEEEE"))
		_ball(st, Vector3(-0.15, 0.78, 0.30), Vector3(0.07, 0.10, 0.03), color.lightened(0.55), 5, 3)
		return _end(st))


static func train_engine(color: Color) -> ArrayMesh:
	return _cached("engine_%s" % color.to_html(), func() -> ArrayMesh:
		var st := _begin()
		var dark := Color("2B2B33")
		VM._box(st, Vector3(0, 0.55, 0), Vector3(1.4, 0.55, 0.8), color, color.lightened(0.15))
		VM._box(st, Vector3(-0.35, 1.05, 0), Vector3(0.7, 0.55, 0.82), color.darkened(0.1), Color("D9483B"))
		VM._box(st, Vector3(0.45, 1.05, 0), Vector3(0.18, 0.45, 0.18), dark, dark)
		VM._box(st, Vector3(0.75, 0.35, 0), Vector3(0.12, 0.25, 0.86), Color("E3B23C"), Color("E3B23C"))
		for x: float in [-0.45, 0.0, 0.45]:
			for z: float in [-0.42, 0.42]:
				_wheel(st, Vector3(x, 0.20, z), 0.20, dark)
		VM._box(st, Vector3(-0.35, 1.12, 0.42), Vector3(0.40, 0.26, 0.02), Color("BFE6F5"), Color("BFE6F5"))
		return _end(st))


static func train_car(color: Color) -> ArrayMesh:
	return _cached("car_%s" % color.to_html(), func() -> ArrayMesh:
		var st := _begin()
		var dark := Color("2B2B33")
		VM._box(st, Vector3(0, 0.55, 0), Vector3(1.2, 0.60, 0.78), color, color.lightened(0.2))
		VM._box(st, Vector3(0, 0.88, 0), Vector3(1.24, 0.06, 0.82), Color("FFF4D6"), Color("FFF4D6"))
		for x: float in [-0.38, 0.38]:
			for z: float in [-0.41, 0.41]:
				_wheel(st, Vector3(x, 0.18, z), 0.18, dark)
		VM._box(st, Vector3(-0.70, 0.35, 0), Vector3(0.22, 0.06, 0.06), dark, dark)
		return _end(st))


static func _wheel(st: SurfaceTool, center: Vector3, radius: float, color: Color) -> void:
	var sides := 8
	var front: Array[Vector3] = []
	var back: Array[Vector3] = []
	var dz := 0.05 * signf(center.z)
	for k in sides:
		var a := TAU * float(k) / float(sides)
		front.append(center + Vector3(cos(a) * radius, sin(a) * radius, dz))
		back.append(center + Vector3(cos(a) * radius, sin(a) * radius, -dz))
	VM._tube(st, back, front, color)
	VM._cap(st, front, center + Vector3(0, 0, dz), Color("C9C9C9"))


## Doel's nest at stage 0..6 (twigs, leaves, a feather lining as it grows).
static func nest(stage: int) -> ArrayMesh:
	return _cached("nest_%d" % stage, func() -> ArrayMesh:
		var st := _begin()
		var twig := Color("8A5E36")
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		var count := 6 + stage * 6
		for i in count:
			var layer := float(i) / 12.0
			var a := rng.randf() * TAU
			var r := 0.36 + 0.06 * sin(float(i))
			var h := 0.02 + 0.045 * minf(layer, 3.0)
			var p0 := Vector3(cos(a) * r, h, sin(a) * r)
			var p1 := Vector3(cos(a + 1.4) * r, h + 0.02, sin(a + 1.4) * r)
			VM._stick(st, p0, p1, 0.022, twig.lightened(rng.randf() * 0.25))
		if stage >= 3:
			for i in 7:
				var a := TAU * float(i) / 7.0
				VM._quad(st, Vector3(cos(a) * 0.42, 0.10, sin(a) * 0.42), Vector3(cos(a + 0.4) * 0.42, 0.10, sin(a + 0.4) * 0.42),
					Vector3(cos(a + 0.2) * 0.62, 0.16, sin(a + 0.2) * 0.62), Vector3(cos(a + 0.2) * 0.56, 0.22, sin(a + 0.2) * 0.56), Color("4E9A3A"))
		if stage >= 5:
			_ball(st, Vector3(0, 0.10, 0), Vector3(0.26, 0.05, 0.26), Color("F4E6C8"), 8, 3)
		if stage >= 6:
			for k in 3:
				_ball(st, Vector3(-0.08 + 0.08 * float(k), 0.16, 0.03 * float(k % 2)), Vector3(0.055, 0.07, 0.055), Color("BFE3E8"), 6, 4)
		return _end(st))


## A small hut front with a door that opens (door is a separate mesh).
static func door_frame(wall: Color) -> ArrayMesh:
	return _cached("door_frame_%s" % wall.to_html(), func() -> ArrayMesh:
		var st := _begin()
		VM._box(st, Vector3(-0.85, 1.0, 0), Vector3(0.7, 2.0, 0.3), wall, wall)
		VM._box(st, Vector3(0.85, 1.0, 0), Vector3(0.7, 2.0, 0.3), wall, wall)
		VM._box(st, Vector3(0, 1.85, 0), Vector3(1.0, 0.3, 0.3), wall, wall)
		VM._box(st, Vector3(0, 0.9, -0.20), Vector3(1.0, 1.8, 0.05), Color("2A1E16"), Color("2A1E16"))
		# Thatch roof.
		VM._quad(st, Vector3(-1.35, 2.0, 0.45), Vector3(1.35, 2.0, 0.45), Vector3(1.1, 2.75, -0.2), Vector3(-1.1, 2.75, -0.2), Color("C9A55A"))
		VM._quad(st, Vector3(-1.35, 2.0, 0.45), Vector3(-1.1, 2.75, -0.2), Vector3(-1.1, 2.75, -0.2), Vector3(-1.35, 2.0, -0.4), Color("B89348"))
		return _end(st))


static func door_leaf(color: Color) -> ArrayMesh:
	return _cached("door_leaf_%s" % color.to_html(), func() -> ArrayMesh:
		var st := _begin()
		# Hinge on the left edge at the origin.
		VM._box(st, Vector3(0.5, 0.9, 0), Vector3(1.0, 1.8, 0.08), color, color.lightened(0.1))
		for y: float in [0.45, 1.35]:
			VM._box(st, Vector3(0.5, y, 0.05), Vector3(0.9, 0.08, 0.04), color.darkened(0.25), color.darkened(0.25))
		_ball(st, Vector3(0.85, 0.9, 0.07), Vector3(0.05, 0.05, 0.05), Color("E3B23C"), 5, 3)
		return _end(st))


static func jar() -> ArrayMesh:
	return _cached("jar", func() -> ArrayMesh:
		var st := _begin()
		var glass := Color(0.82, 0.93, 0.95)
		var lower := VM._ring(Vector3(0, 0, 0), 0.22, 10)
		var upper := VM._ring(Vector3(0, 0.55, 0), 0.24, 10)
		VM._tube(st, lower, upper, glass)
		var neck := VM._ring(Vector3(0, 0.66, 0), 0.16, 10)
		VM._tube(st, upper, neck, glass)
		VM._box(st, Vector3(0, 0.70, 0), Vector3(0.34, 0.08, 0.34), Color("8A5E36"), Color("A06E40"))
		return _end(st))


## A wooden sign on a post (for a letter's board in the village).
static func board() -> ArrayMesh:
	return _cached("board", func() -> ArrayMesh:
		var st := _begin()
		VM._stick(st, Vector3(0, 0, 0), Vector3(0, 0.9, 0), 0.05, Color("6E4A2A"))
		VM._box(st, Vector3(0, 1.05, 0), Vector3(0.9, 0.62, 0.08), Color("C79A5E"), Color("D8AD72"))
		VM._box(st, Vector3(0, 1.05, 0.045), Vector3(0.78, 0.50, 0.02), Color("FFF6DE"), Color("FFF6DE"))
		return _end(st))


static func fruit(kind: String) -> ArrayMesh:
	return _cached("fruit_%s" % kind, func() -> ArrayMesh:
		var st := _begin()
		match kind:
			"mango":
				_ball(st, Vector3(0, 0, 0), Vector3(0.16, 0.20, 0.14), Color("F2B233"), 7, 5)
			"jackfruit":
				_ball(st, Vector3(0, 0, 0), Vector3(0.18, 0.26, 0.18), Color("9BB83C"), 7, 5)
			"lichi":
				_ball(st, Vector3(0, 0, 0), Vector3(0.12, 0.12, 0.12), Color("D8434A"), 6, 4)
			_:
				_ball(st, Vector3(0, 0, 0), Vector3(0.15, 0.15, 0.15), Color("E35D3A"), 7, 5)
		VM._stick(st, Vector3(0, 0.12, 0), Vector3(0.02, 0.26, 0), 0.015, Color("5E3B1A"))
		VM._quad(st, Vector3(0.02, 0.22, 0), Vector3(0.14, 0.28, 0.02), Vector3(0.22, 0.24, 0), Vector3(0.12, 0.20, -0.02), Color("3E8E41"))
		return _end(st))


static func basket() -> ArrayMesh:
	return _cached("basket", func() -> ArrayMesh:
		var st := _begin()
		var cane := Color("C79A5E")
		var lower := VM._ring(Vector3(0, 0, 0), 0.40, 10)
		var upper := VM._ring(Vector3(0, 0.40, 0), 0.55, 10)
		VM._tube(st, lower, upper, cane)
		VM._cap(st, lower, Vector3(0, 0.01, 0), cane.darkened(0.2))
		for k in 3:
			var ring_a := VM._ring(Vector3(0, 0.10 + 0.12 * float(k), 0), 0.44 + 0.04 * float(k), 10)
			var ring_b := VM._ring(Vector3(0, 0.13 + 0.12 * float(k), 0), 0.45 + 0.04 * float(k), 10)
			VM._tube(st, ring_a, ring_b, cane.darkened(0.18))
		return _end(st))


## A small cloud puff (for the cloud and plane games).
static func puff(color: Color = Color(1, 1, 1)) -> ArrayMesh:
	return _cached("puff_%s" % color.to_html(), func() -> ArrayMesh:
		var st := _begin()
		_ball(st, Vector3(0, 0, 0), Vector3(0.9, 0.55, 0.6), color, 9, 5)
		_ball(st, Vector3(-0.75, -0.12, 0.05), Vector3(0.6, 0.40, 0.5), color.darkened(0.02), 8, 4)
		_ball(st, Vector3(0.78, -0.10, -0.05), Vector3(0.65, 0.42, 0.5), color.darkened(0.03), 8, 4)
		_ball(st, Vector3(0.2, 0.35, 0.1), Vector3(0.55, 0.42, 0.45), color.lightened(0.05), 8, 4)
		return _end(st))


## A soft round bush (tea bush, garden hedge): two leafy clumps.
static func round_bush(color: Color = Color("3E8E41"), seed_value: int = 3) -> ArrayMesh:
	return _cached("bush_%s_%d" % [color.to_html(), seed_value], func() -> ArrayMesh:
		var st := _begin()
		VM._clump(st, Vector3(0, 0.42, 0), Vector3(0.62, 0.42, 0.55), color.lightened(0.12), color.darkened(0.18), seed_value, 8, 5)
		VM._clump(st, Vector3(0.28, 0.62, 0.1), Vector3(0.36, 0.30, 0.34), color.lightened(0.2), color, seed_value + 1, 7, 4)
		return _end(st))


## A splash ring that grows and fades (returns the node; caller frees it).
static func splash_ring() -> TorusMesh:
	if not _cache.has("splash"):
		var torus := TorusMesh.new()
		torus.inner_radius = 0.18
		torus.outer_radius = 0.24
		torus.rings = 16
		torus.ring_segments = 4
		_cache["splash"] = torus
	return _cache["splash"]
