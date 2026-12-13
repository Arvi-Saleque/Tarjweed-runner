extends Node3D
## FestivalDecor - the road dressed for a festival (scripts/family/festival.gd).
##
##   ramadan  - glowing lanterns on bamboo poles on both sides, a crescent
##              moon in the sky
##   eid_*    - the poles carry paper-flag strings across the road, with
##              lanterns too, and the moon
##
## Built from simple shapes, nothing to catch. The poles scroll toward the
## runner and loop back. Added by ListenHUD only on festival days.

const StoryArt = preload("res://scripts/story/story_art.gd")

const PAIRS := 6
const SPACING := 16.0
const SIDE_X := 5.0
const END_Z := 14.0
const LANTERN_COLORS: Array[Color] = [Color("F2C94C"), Color("E86A8A"), Color("6FCF97"), Color("F2994A")]
const FLAG_COLORS: Array[Color] = [Color("E53935"), Color("FDD835"), Color("43A047"), Color("1E88E5"), Color("FB8C00")]

var kind: String = ""

var _pairs: Array[Node3D] = []
var _lanterns: Array[Node3D] = []
var _time: float = 0.0


func _ready() -> void:
	if kind.is_empty():
		queue_free()
		return
	for i in PAIRS:
		var pair := _build_pair(i)
		pair.position.z = END_Z - SPACING * float(i + 1)
		add_child(pair)
		_pairs.append(pair)
	add_child(_build_moon())


func _process(delta: float) -> void:
	_time += delta
	var speed := GameManager.current_speed if GameManager.is_playing() else 0.0
	for pair in _pairs:
		pair.position.z += speed * delta
		if pair.position.z > END_Z:
			pair.position.z -= SPACING * float(PAIRS)
	for i in _lanterns.size():
		_lanterns[i].rotation.z = 0.12 * sin(_time * 2.0 + float(i))


# =============================================================================
# Shapes
# =============================================================================

func _material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	return material


func _part(mesh: Mesh, material: Material, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _build_pair(index: int) -> Node3D:
	var pair := Node3D.new()
	var bamboo := _material(Color("B8934A"))
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 4.2
	for side in [-1.0, 1.0]:
		_part(pole_mesh, bamboo, Vector3(SIDE_X * side, 2.1, 0.0), pair)
		var color: Color = LANTERN_COLORS[(index * 2 + int(side > 0.0)) % LANTERN_COLORS.size()]
		var holder := Node3D.new()
		holder.position = Vector3(SIDE_X * side - 0.35 * side, 4.0, 0.0)
		pair.add_child(holder)
		_build_lantern(holder, color)
		_lanterns.append(holder)
	if kind != "ramadan":
		_build_flags(pair, index)
	return pair


## A hanging lantern: a string, a cap and a glowing body.
func _build_lantern(holder: Node3D, color: Color) -> void:
	var string_mesh := BoxMesh.new()
	string_mesh.size = Vector3(0.02, 0.35, 0.02)
	_part(string_mesh, _material(Color("5E3B1A")), Vector3(0, -0.17, 0), holder)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.06
	cap.bottom_radius = 0.18
	cap.height = 0.12
	_part(cap, _material(Color("8A5A12")), Vector3(0, -0.4, 0), holder)
	var body := CylinderMesh.new()
	body.top_radius = 0.18
	body.bottom_radius = 0.14
	body.height = 0.42
	body.radial_segments = 8
	_part(body, _material(color, 1.6), Vector3(0, -0.67, 0), holder)


## Paper flags on a string across the road (Eid).
func _build_flags(pair: Node3D, index: int) -> void:
	var rope := BoxMesh.new()
	rope.size = Vector3(SIDE_X * 2.0, 0.03, 0.03)
	_part(rope, _material(Color("F4F1E6")), Vector3(0, 3.7, 0), pair)
	var flag := PrismMesh.new()
	flag.size = Vector3(0.36, 0.42, 0.02)
	var count := 11
	for i in count:
		var x := -SIDE_X + 0.45 + (SIDE_X * 2.0 - 0.9) * float(i) / float(count - 1)
		var color: Color = FLAG_COLORS[(i + index) % FLAG_COLORS.size()]
		var node := _part(flag, _material(color), Vector3(x, 3.45 - 0.08 * sin(PI * float(i) / float(count - 1)), 0), pair)
		node.rotation.z = PI   # point down


## A crescent moon high on the left, always far ahead.
func _build_moon() -> Node3D:
	var outline := StoryArt.crescent_points(Vector2.ZERO, 1.0)
	var indices := Geometry2D.triangulate_polygon(outline)
	var vertices := PackedVector3Array()
	for i in indices:
		var p: Vector2 = outline[i]
		vertices.append(Vector3(p.x, -p.y, 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new()
	if not vertices.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("FFE08A")
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.disable_fog = true
	var moon := MeshInstance3D.new()
	moon.mesh = mesh
	moon.material_override = material
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon.position = Vector3(-26.0, 30.0, -150.0)
	moon.scale = Vector3.ONE * 6.0
	moon.rotation.z = 0.5
	return moon
