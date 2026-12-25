extends RefCounted
## VehicleBuilder - a vehicle of the adventure modes as the child has made it: the premium model (VehicleModel) in the
## chosen colour, with the chosen wheels (a star or a flower on the hubs), sticker and, on the sailing boat, the sail.
##
## build(info) returns a Node3D whose front is -Z and whose ground (or waterline) is y = 0, with the metadata
## VehicleRig reads: "wheels" (spin round X), "steer" (turn a little), "seat", "pose", "pedals", "paddle", "sail",
## "grips", "feet", "wheel_radius" and so on (see VehicleModel).

const VehicleModel = preload("res://scripts/adventure/vehicle_model.gd")
const BAMBOO := Color("D9B25C")
## How far from a wheel's middle its star or flower sits (metres), and how large a sticker is.
const TRIM_AT := {"bicycle": 0.052, "rickshaw": 0.052, "motorbike": 0.052, "scooter": 0.062, "mini": 0.125, "pickup": 0.140, "cng": 0.105, "sports": 0.150}
const STICKER_SIZE := {"jeep": 0.55, "bicycle": 0.4, "mini": 0.62, "sports": 0.5, "pickup": 0.75, "cng": 0.55, "scooter": 0.45, "motorbike": 0.32, "rickshaw": 0.5}

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}


static func build(info: Dictionary) -> Node3D:
	var kind := str(info.get("kind", "jeep"))
	var root := Node3D.new()
	root.name = "Vehicle"
	for part: String in ["wheels", "steer"]:
		root.set_meta(part, [])
	for part: String in ["pedals", "paddle", "sail"]:
		root.set_meta(part, null)
	var color: Color = info.get("color", Color("D94B3D"))
	var trim := int(info.get("trim", 0))
	VehicleModel.build(root, kind, color, info.get("second", Color.WHITE))
	for wheel: Node3D in root.get_meta("wheels"):
		_hub_trim(wheel, float(root.get_meta("wheel_radius")), TRIM_AT.get(kind, 0.135), trim, color)
	if root.get_meta("sticker_at") != Vector3.ZERO:
		_sticker(root, str(info.get("sticker", "none")), root.get_meta("sticker_at"), color, float(STICKER_SIZE.get(kind, 0.42)))
	if kind == "sail":
		_sail(root, color, trim, root.get_meta("mast"))
	return root


## The cloth on its two yards, turned to the wind.
static func _sail(root: Node3D, color: Color, trim: int, mast: Vector3) -> void:
	var cloth := Node3D.new()
	cloth.position = mast + Vector3(0, 0.98, 0)
	cloth.rotation.y = deg_to_rad(62)
	root.add_child(cloth)
	var wood := _mat("bamboo", BAMBOO)
	_tube(cloth, Vector3(-0.10, 1.34, 0), Vector3(1.14, 1.34, 0), 0.024, wood)
	_tube(cloth, Vector3(-0.06, 0.03, 0), Vector3(1.12, 0.03, 0), 0.020, wood)
	var sail := MeshInstance3D.new()
	sail.mesh = _sail_mesh(trim, color)
	sail.material_override = _mat("sail_vc", Color.WHITE, 0.9, 0.0, false, true, true)
	sail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloth.add_child(sail)
	root.set_meta("sail", cloth)


## The garage's wheels on a premium model: a star or a flower over the hub.
static func _hub_trim(wheel: Node3D, radius: float, face_x: float, trim: int, color: Color) -> void:
	if trim <= 0:
		return
	var r := radius * (0.34 if face_x < 0.06 else 0.52)
	for s: float in [-1.0, 1.0]:
		if trim == 1:
			_part(wheel, _star_mesh(r, r * 0.45, 0.02), _mat("hub_yellow", Color("F2B632")), Vector3(s * face_x, 0, 0))
			_part(wheel, _sphere(r * 0.24), _paint(color), Vector3(s * (face_x + 0.008), 0, 0))
			continue
		for i in 6:
			var a := TAU * float(i) / 6.0
			_part(wheel, _sphere(r * 0.34), _paint(color.lightened(0.25)), Vector3(s * face_x, sin(a) * r * 0.62, cos(a) * r * 0.62)).scale.x = 0.35
		_part(wheel, _sphere(r * 0.32), _mat("hub_yellow", Color("F2B632")), Vector3(s * face_x, 0, 0)).scale.x = 0.5


## A sticker on the right side (and the left): a star, a moon, a flower or
## the letter alif.
static func _sticker(root: Node3D, sticker: String, at: Vector3, body: Color, scale: float = 1.0) -> void:
	if sticker == "none" or sticker.is_empty():
		return
	var ink := Color("F6EBD2") if body.get_luminance() < 0.6 else Color("C23B2F")
	for s in [-1.0, 1.0]:
		var pos := Vector3(at.x * s, at.y, at.z)
		var yaw := PI * 0.5 if s > 0 else -PI * 0.5
		if sticker == "alif":
			var label := Label3D.new()
			label.text = "ا"
			if UITheme and UITheme.font_arabic:
				label.font = UITheme.font_arabic
			label.font_size = 96
			label.pixel_size = 0.004 * scale
			label.modulate = ink
			label.outline_size = 0
			label.double_sided = false
			label.position = pos + Vector3(0.012 * s, 0, 0)
			label.rotation.y = yaw
			root.add_child(label)
			continue
		var mesh: Mesh
		match sticker:
			"star":
				mesh = _star_mesh(0.16 * scale, 0.07 * scale, 0.012)
			"moon":
				mesh = _moon_mesh(0.15 * scale, 0.012)
			_:
				mesh = _flower_mesh(0.15 * scale, 0.012)
		var part := _part(root, mesh, _mat("ink_%s" % ink.to_html(), ink, 0.6), pos + Vector3(0.008 * s, 0, 0))
		# (These flat shapes look along X already; the letter does not.)
		part.rotation.y = 0.0 if s > 0 else PI


static func _sail_mesh(trim: int, color: Color) -> ArrayMesh:
	var key := "sail_%d_%s" % [trim, color.to_html()]
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 6
	var rows := 6
	var patches: Array[Color] = [Color("F6EBD2"), color, Color("F2B632"), Color("E9DFC8"), Color("2E86AB"), Color("D94B3D")]
	for r in rows:
		for c in cols:
			var corners: Array = []
			for corner: Vector2 in [Vector2(c, r), Vector2(c + 1, r), Vector2(c + 1, r + 1), Vector2(c, r + 1)]:
				var u: float = corner.x / float(cols)
				var v: float = corner.y / float(rows)
				var billow := sin(u * PI) * sin(v * PI) * 0.16
				corners.append(Vector3(0.05 + u * 1.0, 1.30 - v * 1.25, billow))
			var col := Color("F6EBD2")
			match trim:
				1:
					col = color if r % 2 == 0 else Color("F6EBD2")
				2:
					col = patches[(r * 3 + c * 5 + r * c) % patches.size()]
			for idx in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.add_vertex(corners[idx])
	st.generate_normals()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


## A tube between two points.
static func _tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var length := a.distance_to(b)
	var tube := MeshInstance3D.new()
	tube.mesh = _cyl(radius, 1.0, 10)
	tube.material_override = material
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(tube)
	var dir := (b - a).normalized()
	var basis := Basis()
	var up := Vector3.UP
	if absf(dir.dot(up)) < 0.999:
		var axis := up.cross(dir).normalized()
		basis = Basis(axis, up.angle_to(dir))
	elif dir.y < 0.0:
		basis = Basis(Vector3.RIGHT, PI)
	tube.transform = Transform3D(basis.scaled(Vector3(1, length, 1)), (a + b) * 0.5)
	return tube


static func _part(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = pos
	part.rotation = rot
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part


static func _sphere(radius: float) -> SphereMesh:
	var key := "sph_%.3f" % radius
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 14
		mesh.rings = 8
		_meshes[key] = mesh
	return _meshes[key]


static func _cyl(radius: float, height: float, segments: int = 14) -> CylinderMesh:
	var key := "cyl_%.3f_%.3f_%d" % [radius, height, segments]
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = segments
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


## A flat shape extruded along +X... built in the YZ plane, facing +X.
static func _extrude(points: PackedVector2Array, depth: float, key: String) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(points)
	for i in range(0, tris.size(), 3):
		for k in [0, 1, 2]:
			var p := points[tris[i + k]]
			st.set_normal(Vector3(1, 0, 0))
			st.add_vertex(Vector3(depth * 0.5, p.y, p.x))
		for k in [2, 1, 0]:
			var p := points[tris[i + k]]
			st.set_normal(Vector3(-1, 0, 0))
			st.add_vertex(Vector3(-depth * 0.5, p.y, p.x))
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var nrm := Vector3(0, -(b.x - a.x), b.y - a.y).normalized()
		for v in [Vector3(depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, b.y, b.x),
				Vector3(depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, b.y, b.x), Vector3(depth * 0.5, b.y, b.x)]:
			st.set_normal(nrm)
			st.add_vertex(v)
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _star_mesh(outer: float, inner: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 10:
		var r := outer if i % 2 == 0 else inner
		var a := PI * 0.5 + TAU * float(i) / 10.0
		points.append(Vector2(cos(a), sin(a)) * r)
	return _extrude(points, depth, "star_%.3f_%.3f" % [outer, inner])


static func _moon_mesh(radius: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 17:
		var a := -PI * 0.5 + PI * float(i) / 16.0
		points.append(Vector2(cos(a), sin(a)) * radius)
	for i in range(16, -1, -1):
		var a := -PI * 0.5 + PI * float(i) / 16.0
		points.append(Vector2(cos(a) * radius * 0.45, sin(a) * radius * 0.86))
	return _extrude(points, depth, "moon_%.3f" % radius)


static func _flower_mesh(radius: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		var r := radius * (0.62 + 0.38 * absf(cos(a * 2.5)))
		points.append(Vector2(cos(a), sin(a)) * r)
	return _extrude(points, depth, "flower_%.3f" % radius)


static func _paint(color: Color) -> StandardMaterial3D:
	return _mat("paint_%s" % color.to_html(), color, 0.38, 0.05)


static func _mat(key: String, color: Color, roughness: float = 0.7, metallic: float = 0.0, glow: bool = false, vertex_color: bool = false, two_sided: bool = false) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = roughness
		mat.metallic = metallic
		if glow:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 0.6
		if vertex_color:
			mat.vertex_color_use_as_albedo = true
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if two_sided:
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials[key] = mat
	return _materials[key]
